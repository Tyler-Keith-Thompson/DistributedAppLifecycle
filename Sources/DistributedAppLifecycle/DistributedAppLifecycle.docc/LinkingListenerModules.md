# Linking a listener's module

Make sure the linker keeps a module whose listeners nothing names.

## Overview

An app or an executable finds its listeners at run time, by reading the LinkerSets records the
listener macros write: ``/LifecycleListeners/DistributedAppDelegate()`` and ``/LifecycleListeners/DistributedSceneDelegate()`` for an app's
listeners, `@DistributedProcessDelegate` for a process's, `@DistributedActivityDelegate` and
`@DistributedAndroidApplicationDelegate` for an Android app's, `@DistributedWindowsSessionDelegate`
for a Windows app's. Each record sits in the object
file of the source that declares the listener. If the linker leaves that object file out of the program,
the record goes with it, and the listener never gets an event. Nothing fails to build: the program
runs with one listener fewer.

A linker leaves out an object file from a static library when nothing in the program refers to a
symbol in it. A module whose only job is a listener is that case, because the program never
names its listener. So the module has to be linked whole. A module that the program also calls
into isn't safe either: the unit the linker keeps is the object file, not the module, and a
listener in a file nothing calls into can still be dropped.

### SwiftPM

SwiftPM links every object file of every target a product depends on, so a listener's module is
linked whole with nothing to set, for an app and an executable alike.

### Bazel

`swift_library` links its object files whole when its `alwayslink` attribute is `True`, which is
the default in rules_swift. Write it out on a module that holds listeners, so a later change to
the default or a copied target without it can't drop them:

```python
swift_library(
    name = "AnalyticsFeature",
    srcs = glob(["**/*.swift"]),
    # The listeners' files are needed only for their LinkerSets records, which nothing references
    # by name.
    alwayslink = True,
    module_name = "AnalyticsFeature",
    deps = ["@swiftpkg_distributedapplifecycle//:LifecycleListeners"],
)
```

A module of process listeners is the same target, depending on `ProcessListeners` instead:

```python
swift_library(
    name = "Metrics",
    srcs = glob(["**/*.swift"]),
    alwayslink = True,
    module_name = "Metrics",
    deps = ["@swiftpkg_distributedapplifecycle//:ProcessListeners"],
)
```

`cc_library` and `objc_library` default to `alwayslink = False`, so a listener in a mixed-language
target built with either needs the attribute set.

### Static libraries and frameworks

A static library linked on demand, such as a static framework, a static XCFramework, a CocoaPods
pod built statically or a static archive on Linux, keeps only the object files the program refers
to. Link it whole with `-force_load <path>` (or `-all_load`) on Apple platforms, or
`--whole-archive` with GNU-style linkers, as on Linux.

On Apple platforms, `-ObjC` also keeps every object file that defines an Objective-C class, Swift
type metadata or a protocol conformance. An app listener's file defines all three, since every app
listener subclasses `NSObject`. A process listener's file defines the struct's, actor's or class's
type metadata and the conformance the macro adds. Linux has no `-ObjC`, so a process listener in a
static archive there needs `--whole-archive`.

A dynamic framework or shared library built from the module's own sources links all of them, so
the listeners in it are found once the program loads it.

### Checking that a listener is found

Read the listeners from the program's tests, which link the same modules the program does, and
check that the module's listener is among them. For an app's listeners:

```swift
@Test("The program's application delegates include the analytics listener")
@MainActor
func applicationDelegatesIncludeTheAnalyticsListener() {
    let expected = ObjectIdentifier(AnalyticsLifecycle.self)
    let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates

    let actual = sut.listeners.map { ObjectIdentifier(type(of: $0)) }

    #expect(actual.contains(expected))
}
```

For a process's listeners, read the types the lifecycle creates, without running it:

```swift
@Test("The program's process listeners include the metrics listener")
func processListenersIncludeTheMetricsListener() {
    let expected = ObjectIdentifier(MetricsLifecycle.self)

    let actual = DistributedProcessLifecycle.listenerTypes.map(ObjectIdentifier.init)

    #expect(actual.contains(expected))
}
```

For an Android app's listeners, read the types that each activity's listeners and the
application's are created from, in a test target that depends on the modules the app's JNI
library links:

```swift
@Test("The app's Android listeners include the screen timer and the cache trimmer")
func androidListenersIncludeTheScreenTimerAndTheCacheTrimmer() {
    let expectedActivityListener = ObjectIdentifier(ScreenTimer.self)
    let expectedApplicationListener = ObjectIdentifier(CacheTrimmer.self)

    let actualActivityListeners = ActivityListeners.listenerTypes.map(ObjectIdentifier.init)
    let actualApplicationListeners = ApplicationListeners.listenerTypes.map(ObjectIdentifier.init)

    #expect(actualActivityListeners.contains(expectedActivityListener))
    #expect(actualApplicationListeners.contains(expectedApplicationListener))
}
```

For a Windows app's session listeners, read ``/WindowsListeners/SessionListeners/listenerTypes``
the same way: `SessionListeners.listenerTypes.map(ObjectIdentifier.init)`.

Check with `contains`, not by comparing the whole list: every listener in the program is in
it, and its order is the linker's.

Release builds strip code nothing refers to, and the records survive it: LinkerSets marks each one
as used.
