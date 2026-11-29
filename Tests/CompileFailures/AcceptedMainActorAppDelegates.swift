// Application and scene delegate listeners in a module built with `-default-isolation MainActor`,
// type-checked as such a module is. Each marked class stays isolated to the main actor, as the
// module's other types are, so it can hold a `static var`.
import LifecycleListeners
import UIKit

@DistributedAppDelegate
final class LaunchCounter: NSObject {
    static var launches = 0

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.launches += 1
        return true
    }
}

@DistributedAppDelegate
final class ForegroundTracker: NSObject, UIApplicationDelegate {
    static var foregrounds = 0

    func applicationWillEnterForeground(_ application: UIApplication) {
        Self.foregrounds += 1
    }
}

@DistributedSceneDelegate
final class SceneCounter: NSObject {
    static var connected = 0

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        Self.connected += 1
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        Self.connected -= 1
    }
}
