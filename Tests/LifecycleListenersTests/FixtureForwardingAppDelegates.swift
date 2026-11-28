// App delegates marked @DistributeAppDelegates, and a listener marked @DistributedAppDelegate that
// they reach. Both macros use the production kind, LifecycleKind.appDelegate, as they take none, so
// these fixtures can't have one of their own: the listener writes what it sees to `LaunchLog`, and
// tests read the log rather than the whole family.

#if canImport(UIKit)
import LifecycleListeners
import UIKit

/// What the launch fixtures saw, in the order they saw it.
@MainActor
enum LaunchLog {
    static var events: [String] = []
}

@MainActor
@DistributedAppDelegate
final class LoggingLaunchListener: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LaunchLog.events.append("listener: will finish")
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LaunchLog.events.append("listener: did finish")
        return true
    }
}

/// An app delegate that declares both launch methods, each logging and answering `answer`.
@DistributeAppDelegates
final class LaunchingFixtureAppDelegate: NSObject, UIApplicationDelegate {
    var answer = true

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LaunchLog.events.append("app: will finish")
        return answer
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LaunchLog.events.append("app: did finish")
        return answer
    }
}

/// An app delegate that declares neither launch method.
@DistributeAppDelegates
final class EmptyFixtureAppDelegate: NSObject, UIApplicationDelegate {}
#endif
