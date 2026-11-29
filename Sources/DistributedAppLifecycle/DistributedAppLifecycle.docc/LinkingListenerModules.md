# Linking a listener's module

Make sure the linker keeps a module whose listeners nothing names.

## Overview

The app finds its listeners at run time, by reading the LinkerSets records the listener macros
write. Each record sits in the object file of the source that declares the listener. If the linker
leaves that object file out of the app, the record goes with it, and the listener never gets an
event. Nothing fails to build: the app runs with one listener fewer.

A linker leaves out an object file from a static library when nothing in the program refers to a
symbol in it. A module whose only job is a listener is that case, because the app never
names its listener. So the module has to be linked whole. A module that the app also calls into
isn't safe either: the unit the linker keeps is the object file, not the module, and a listener in
a file nothing calls into can still be dropped.

### SwiftPM

SwiftPM links every object file of every target a product depends on, so a listener's module is
linked whole with nothing to set.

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

### Static libraries and frameworks

A static library linked on demand, such as a static framework, a static XCFramework or a CocoaPods
pod built statically, keeps only the object files the program refers to. Link it whole with
`-force_load <path>` (or `-all_load`) on Apple platforms, or `--whole-archive` with GNU-style
linkers. `-ObjC` also keeps every object file that defines an Objective-C class, which a listener's
file does, since every listener subclasses `NSObject`.

A dynamic framework built from the module's own sources links all of them, so the listeners in it
are found once the app loads it.

### Checking that a listener is found

Read the listeners from the app's tests, which link the same modules the app does, and check that
the module's listener is among them:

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

Check with `contains`, not by comparing the whole list: every listener in the program is in
it, and its order is the linker's.

Release builds strip code nothing refers to, and the records survive it: LinkerSets marks each one
as used.
