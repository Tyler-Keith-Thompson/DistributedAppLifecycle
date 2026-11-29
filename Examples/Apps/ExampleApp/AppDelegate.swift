// The app's delegate, one class per platform's application delegate. `@DistributeAppDelegates`
// forwards every event the system sends it to each `@DistributedAppDelegate` listener linked into
// the app, such as the feature module's, which this file never names.

#if os(iOS) || os(visionOS)
import DistributedAppLifecycle
import UIKit

/// The app's delegate, which forwards its events to every application delegate listener.
@DistributeAppDelegates
final class AppDelegate: NSObject, UIApplicationDelegate {
    // SwiftUI asks the app's delegate for each scene's configuration. Naming the forwarding scene
    // delegate here is what sends scene events to the scene delegate listeners.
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
#elseif os(watchOS)
import DistributedAppLifecycle
import WatchKit

/// The app's delegate, which forwards its events to every application delegate listener.
@DistributeAppDelegates
final class AppDelegate: NSObject, WKApplicationDelegate {}
#elseif os(macOS)
import AppKit
import DistributedAppLifecycle

/// The app's delegate, which forwards its events to every application delegate listener.
@DistributeAppDelegates
final class AppDelegate: NSObject, NSApplicationDelegate {}
#endif
