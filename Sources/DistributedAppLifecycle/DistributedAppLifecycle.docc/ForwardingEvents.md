# Forwarding events

Send the events the system gives the app's delegate on to every listener, from a UIKit or AppKit
app's delegate or from a SwiftUI app.

## Overview

Listeners get events only from a delegate marked to forward them. Mark the app's real delegate
with ``/LifecycleListeners/DistributeAppDelegates()``, and in a UIKit app that uses scenes, its
scene delegate with ``/LifecycleListeners/DistributeSceneDelegates()``. The delegates keep their own code: each forwarded
method runs the delegate's body first, then every listener's. The macro adds each forwarded method
the delegate doesn't declare, so the listeners get it either way. <doc:ForwardedMethods> lists the
methods and how their answers combine.

### From the app's delegate

In an app whose delegate is its entry point, add the macro beside `@main`:

```swift
import DistributedAppLifecycle
import UIKit

@main
@DistributeAppDelegates
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        true
    }
}
```

A Mac app's delegate takes the same mark:

```swift
@main
@DistributeAppDelegates
final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        window.makeKeyAndOrderFront(nil)
    }
}
```

### From a SwiftUI app

A SwiftUI app hands the system its delegate through the platform's adaptor:
`UIApplicationDelegateAdaptor`, `NSApplicationDelegateAdaptor` or `WKApplicationDelegateAdaptor`.
Mark the class the adaptor creates:

```swift
@main
struct ExampleApp: App {
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

@DistributeAppDelegates
final class AppDelegate: NSObject, UIApplicationDelegate {}
```

On iOS and visionOS, SwiftUI's scenes have no scene delegate of the app's unless the app's
delegate names one, and without one, scene events never reach a scene listener. Name the
forwarding scene delegate in each scene's configuration:

```swift
@DistributeAppDelegates
final class AppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        configurationForConnecting connectingSceneSession: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        let configuration = UISceneConfiguration(name: nil, sessionRole: connectingSceneSession.role)
        configuration.delegateClass = SceneDelegate.self
        return configuration
    }
}

@DistributeSceneDelegates
final class SceneDelegate: NSObject, UIWindowSceneDelegate {}
```

SwiftUI creates the scene delegate and keeps making the scene's window from the app's
`WindowGroup`. The example apps in the repository's `Examples` directory are built this way on
every Apple platform.

### From a scene delegate

In a UIKit app with scenes, the app's delegate stops getting the state changes, URLs and user
activities; the scene delegate gets them. Mark the scene delegate the app's scene configuration
names:

```swift
@DistributeSceneDelegates
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        window = UIWindow(windowScene: windowScene)
    }
}
```

UIKit makes one scene delegate per scene, and each one marked this way creates its scene's
listeners as the scene connects and releases them once it has disconnected.

### What the delegate must do

- Declare the forwarded methods in the class's body, not in an extension. The macro sees only the
  body and adds each method it doesn't find there, so a method declared in an extension ends up
  declared twice.
- Name every parameter of a forwarded method, since the listeners get the arguments too.
- Declare a method that takes a completion handler, such as
  `application(_:didReceiveRemoteNotification:fetchCompletionHandler:)`, or its async spelling,
  `application(_:didReceiveRemoteNotification:) async -> UIBackgroundFetchResult`, to have it
  forwarded. Declaring one changes what the system does, so the macro never adds either spelling.
- On watchOS, take out the delegate's own calls that complete background tasks in `handle(_:)`.
  The forwarding completes each task once every listener has handled it, and a task completed
  twice is reported to WatchKit twice. URL-session and Watch Connectivity tasks are the exception:
  whoever owns the session completes them once the session's events have arrived. A delegate whose
  work outlasts `handle(_:)` conforms to ``/LifecycleListeners/DistributedBackgroundTaskHandler`` and does it in
  ``/LifecycleListeners/DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)``, which holds the tasks open until it returns.
- On macOS, declare `application(_:open:)` to have it forwarded. Adding it would change how AppKit
  opens files and URLs, so the macro doesn't.
