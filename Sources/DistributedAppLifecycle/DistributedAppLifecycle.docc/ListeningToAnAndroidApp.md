# Listening to an Android app

Hear an Android app's activities and the application itself from any module, with listeners of
each activity's own.

## Overview

On Android the lifecycle callbacks arrive in Kotlin: `Application.ActivityLifecycleCallbacks`
for every activity, and `onCreate` and `ComponentCallbacks2` for the application. A small Kotlin
shim registers those callbacks and passes each one through JNI to Swift. There, every listener a
module marked hears it, found through LinkerSets, so a module adds lifecycle behaviour by writing
a listener, as it does on Apple platforms.

Android listeners live in their own module, `AndroidListeners`, which `import
DistributedAppLifecycle` leaves out. Add its product to the app's Swift library and to each module
that listens:

```swift
.target(name: "Analytics", dependencies: [
    .product(name: "AndroidListeners", package: "DistributedAppLifecycle"),
]),
```

The module builds on every platform, so a feature module that also builds for iOS or the Mac can
hold its Android listeners without `#if`. Only the JNI functions are limited to Android.

### Install the shim

Copy `DistributedAppLifecycle.kt` from the repository's Android example
(`Android/app/src/main/kotlin/io/github/tylerkeiththompson/distributedapplifecycle/`) into the app,
keeping its package: the JNI functions in `AndroidListeners` are named after it. Then load the
app's Swift library and install the shim when the application is created:

```kotlin
class MyApplication : Application() {
    override fun onCreate() {
        super.onCreate()
        System.loadLibrary("MyAppSwift")
        DistributedAppLifecycle.install(this)
    }
}
```

The library has to link `AndroidListeners` and every module whose listeners should be heard. The
shim talks to Swift through plain JNI calls, so the app needs no other bridging library.

### Listen to each activity

Mark a struct or a final class with ``/AndroidListeners/DistributedActivityDelegate()`` and
implement the callbacks it needs. They take the names of `ActivityLifecycleCallbacks`, and each
has an empty default:

```swift
import AndroidListeners

@DistributedActivityDelegate
final class ScreenTimer {
    private var resumed: ContinuousClock.Instant?

    func onActivityResumed(_ activity: Activity) {
        resumed = .now
    }

    func onActivityPaused(_ activity: Activity) {
        if let resumed { Analytics.record(screen: activity.className, time: resumed.duration(to: .now)) }
    }
}
```

Each activity gets listeners of its own, the way each UIKit scene does. As an activity is created,
one listener of each marked type is created with `init()`, before any of them hears
``/AndroidListeners/DistributedActivityDelegate/onActivityCreated(_:savedInstanceState:)``. Once
every one has heard
``/AndroidListeners/DistributedActivityDelegate/onActivityDestroyed(_:)``, they are released. So a
listener can keep the activity's state in its own properties, and two activities never share a
listener. The ``/AndroidListeners/Activity`` each callback passes names the activity's Java class
and a number that no other activity in the process has.

### Save instance state

Before Android may destroy an activity, it asks for the state the activity replacing it will
need. Each listener writes its own keys into the
``/AndroidListeners/InstanceState`` it gets in
``/AndroidListeners/DistributedActivityDelegate/onActivitySaveInstanceState(_:outState:)``. The
replacing activity's listener of the same type gets those keys back in `onActivityCreated`:

```swift
@DistributedActivityDelegate
final class ScrollMemory {
    private var offset: Int64 = 0

    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {
        outState["offset"] = .long(offset)
    }

    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        if case .long(let saved) = savedInstanceState?["offset"] { offset = saved }
    }
}
```

A listener starts from an empty state, sees only its own keys, and never another listener's, so
two listeners can use the same key. In the activity's `Bundle` each key is stored under a prefix
naming the listener's type. A value is a string, a 64-bit integer, a double or a Boolean, the
kinds `Bundle.putString`, `putLong`, `putDouble` and `putBoolean` store. `savedInstanceState` is
`nil` when Android passed none, and empty when it passed one but the listener saved nothing.

### Listen to the application

Mark a struct or a final class with ``/AndroidListeners/DistributedAndroidApplicationDelegate()``
to hear the application:

```swift
@DistributedAndroidApplicationDelegate
struct ImageCacheTrimmer {
    func onTrimMemory(_ level: TrimMemoryLevel) {
        if level >= .background { ImageCache.shared.removeAll() }
    }
}
```

One listener of each marked type is created when the shim is installed, before any of them hears
``/AndroidListeners/DistributedAndroidApplicationDelegate/onCreate()``, and kept for the rest of the
process's life. They also hear
``/AndroidListeners/DistributedAndroidApplicationDelegate/onTrimMemory(_:)``,
``/AndroidListeners/DistributedAndroidApplicationDelegate/onLowMemory()`` and
``/AndroidListeners/DistributedAndroidApplicationDelegate/onConfigurationChanged(_:)``, whose
``/AndroidListeners/Configuration`` holds the orientation, screen size, density, UI mode and
locales.

### Isolation and order

Android calls every lifecycle callback on the main thread, and the listener protocols are
isolated to the main actor. A listener marked `@MainActor` can hold main-actor state; one that
isn't still has its callbacks called there. In a module built with `-default-isolation MainActor`,
a marked listener is isolated to the main actor like the module's other types, `static var`s
included.

The order in which an activity's listeners, or the application's, hear one event is unspecified.
None of the callbacks answers Android, so no answers combine. Saved instance state is the one thing
the listeners give back, and each listener's keys are kept apart from the others'.

### The macros' rules

The macros refuse an enum, an actor, a protocol, a class that isn't `final`, a type that declares
initializers but no `init()` (a failable, throwing or async one doesn't count), a generic type, and
a type declared inside a function.

### Linking

A listener's record is in the object file that declares it, and nothing refers to it, so its
module must be linked whole into the app's library. SwiftPM always links whole;
<doc:LinkingListenerModules> covers the other build systems.
