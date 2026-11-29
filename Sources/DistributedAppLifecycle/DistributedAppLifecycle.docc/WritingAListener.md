# Writing a listener

Give a feature module lifecycle behaviour of its own with a delegate the app never names.

## Overview

A listener is a delegate class in a feature module. It implements the lifecycle methods the module
cares about and leaves out the rest. The app's delegate forwards each event it gets to every
listener in the program, so the module only has to be linked into the app. See
<doc:LinkingListenerModules> for what that takes.

### An application delegate listener

Mark the class with ``/LifecycleListeners/DistributedAppDelegate()`` and adopt the platform's
application delegate protocol. On iOS, iPadOS, tvOS, visionOS and Mac Catalyst that is
`UIApplicationDelegate`:

```swift
import DistributedAppLifecycle
import UIKit

@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Analytics.start()
        return true
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        Analytics.flush()
    }
}
```

On macOS the class adopts `NSApplicationDelegate`, and on watchOS `WKApplicationDelegate`:

```swift
@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        Analytics.start()
    }
}
```

The macro conforms the class to ``/LifecycleListeners/DistributedApplicationDelegate`` and writes a
LinkerSets record holding its type. The first time the app's delegate forwards an event, it reads
every such record and creates one listener of each type with `init()`. That listener gets every
later event and lives for the rest of the process, so it can hold state from one event to the next.
``/LifecycleListeners/ListenerFamily/applicationDelegates`` returns the same instances.

Each listener's `init()` runs once per process, before that listener or any other gets its first
event. Setup that the lifecycle methods depend on can go there, in an
`override init()`, since the class subclasses `NSObject`:

```swift
@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    override init() {
        Analytics.start()
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        Analytics.flush()
    }
}
```

On watchOS a listener's `handle(_:)` doesn't complete the background tasks it's given. The app's
delegate completes each one after every listener has handled it, except a URL-session or Watch
Connectivity task, which the listener that owns the session completes once its events are in.
A listener whose work for a task outlasts `handle(_:)` conforms to
``/LifecycleListeners/DistributedBackgroundTaskHandler`` as well, and does that work in
``/LifecycleListeners/DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)``. The
tasks stay open until it and every other such listener have returned:

```swift
@DistributedAppDelegate
final class SyncListener: NSObject, WKApplicationDelegate, DistributedBackgroundTaskHandler {
    func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        if backgroundTasks.contains(where: { $0 is WKApplicationRefreshBackgroundTask }) {
            await store.sync()
        }
    }
}
```

### A scene delegate listener

In a UIKit app that uses scenes, the state changes, URLs and user activities go to the scene
delegate rather than the app's. A module that needs them writes a scene delegate listener, marked
``/LifecycleListeners/DistributedSceneDelegate()``, adopting `UIWindowSceneDelegate`:

```swift
@DistributedSceneDelegate
final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {
    func sceneDidBecomeActive(_ scene: UIScene) {
        Analytics.sceneBecameActive(scene.session.persistentIdentifier)
    }
}
```

Each scene gets listeners of its own. When a scene connects, its delegate creates one listener of
each marked type, before any of them gets `scene(_:willConnectTo:options:)`, and releases them
once they've all had `sceneDidDisconnect(_:)`. Two windows of one app have two listeners of each
type, each seeing only its own scene's events.

### What a listener class must be

The macros refuse anything else at compile time, each case with its own error. A listener is:

- a final class that subclasses `NSObject`, directly or not;
- one with an `init()` that takes no arguments, which the listener is created with;
- not generic, and not declared inside a function, in a generic type's body, or in an extension of
  a generic type that names its arguments (`extension Feature<Int>`) or has a `where` clause.

A class declared in a plain extension of a generic type (`extension Feature`) fails too, inside
the expansion, because that extension's syntax doesn't say its type is generic.

### Order and answers

Listeners are called in the order the linker put their records in, which no one chooses. A listener
that needs another to have run first can't rely on it. Every listener gets every event it
implements, whatever another one answered. When a method answers the system (a `Bool` from a launch
method, a reply to quit), the answers combine by the rule <doc:ForwardedMethods> gives for that
method.
