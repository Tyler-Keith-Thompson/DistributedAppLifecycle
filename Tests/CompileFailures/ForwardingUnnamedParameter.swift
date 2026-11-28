import LifecycleListeners
import UIKit

// The launch options have no name, so the forwarding can't pass them to the listeners.
@DistributeAppDelegates
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        true
    }
}
