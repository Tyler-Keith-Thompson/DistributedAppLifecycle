# ``DistributedAppLifecycle``

Spread an app's lifecycle events across the modules that need them.

## Overview

A feature module marks its own delegate as a listener, and the app's delegate forwards every event
the system sends it to every listener. Listeners are found at run time through LinkerSets, so no
central list names them, and a module adds lifecycle behaviour by writing it.

```swift
import DistributedAppLifecycle
import UIKit

// In a feature module
@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Analytics.start()
        return true
    }
}

// In the app
@main
@DistributeAppDelegates
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // The app's own delegate code, unchanged.
}
```

`import DistributedAppLifecycle` imports every module but `ProcessListeners`, the lifecycle of
executables on Linux, Windows and WASI, `AndroidListeners`, the lifecycle of Android apps, and
`WindowsListeners`, a Windows session's end, which are imported on their own. Each module also has its own
documentation and can be imported on its own.

## Topics

### Essentials

- <doc:WritingAListener>
- <doc:ForwardingEvents>
- <doc:LinkingListenerModules>

### Forwarding

- <doc:ForwardedMethods>

### Processes

- <doc:ListeningToAProcess>

### Android

- <doc:ListeningToAnAndroidApp>

### Windows

- <doc:ListeningToAWindowsSession>

### Modules

- ``/LifecycleKinds``
- ``/LifecycleListeners``

### Process listeners

Executables on Linux, Windows and WASI import this module on its own; `import DistributedAppLifecycle`
leaves it out.

- ``/ProcessListeners``

### Android listeners

Android apps import this module on its own; `import DistributedAppLifecycle` leaves it out.

- ``/AndroidListeners``

### Windows listeners

Windows apps import this module on its own; `import DistributedAppLifecycle` leaves it out.

- ``/WindowsListeners``
