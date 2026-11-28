// The control: what @DistributeAppDelegates accepts, in a file that imports LifecycleListeners and
// UIKit and nothing else, as an app would.
import LifecycleListeners
import UIKit

// Declares neither launch method: the macro adds both.
@DistributeAppDelegates
final class EmptyAppDelegate: UIResponder, UIApplicationDelegate {}

// Declares both, with bodies that return early and that are a single expression.
@DistributeAppDelegates
final class LaunchingAppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        guard launchOptions?[.url] == nil else { return false }
        window = UIWindow()
        return true
    }

    func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        window != nil
    }
}

// Declares one; public, so the method the macro adds is public too.
@DistributeAppDelegates
public final class PublicAppDelegate: UIResponder, UIApplicationDelegate {
    public func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        true
    }
}

// Not final, and a subclass of NSObject directly.
@DistributeAppDelegates
class OpenAppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        true
    }
}
