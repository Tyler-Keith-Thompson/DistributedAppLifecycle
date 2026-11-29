// App delegates marked @DistributeAppDelegates, and listeners marked @DistributedAppDelegate that
// they reach, on watchOS. Both macros use the production kind, LifecycleKind.watchAppDelegate, as
// they take none, so these fixtures can't have one of their own: the logging listener writes what
// it sees to `LifecycleLog`, and tests read the log rather than the whole family. None of these
// listeners conforms to DistributedBackgroundTaskHandler: one under the production kind would hold
// every watch test's tasks open, and a test awaiting their completion would wait out its time limit.

#if os(watchOS)
import LifecycleListeners
import WatchKit

/// What the forwarding fixtures saw, in the order they saw it.
@MainActor
enum LifecycleLog {
    static var events: [String] = []
}

@MainActor
@DistributedAppDelegate
final class LoggingWatchKitListener: NSObject, WKApplicationDelegate {
    static var initializations = 0

    override init() {
        Self.initializations += 1
        super.init()
    }

    func applicationDidFinishLaunching() {
        LifecycleLog.events.append("listener: didFinishLaunching")
    }

    func applicationDidBecomeActive() {
        LifecycleLog.events.append("listener: didBecomeActive")
    }

    func applicationWillResignActive() {
        LifecycleLog.events.append("listener: willResignActive")
    }

    func applicationDidEnterBackground() {
        LifecycleLog.events.append("listener: didEnterBackground")
    }

    func applicationWillEnterForeground() {
        LifecycleLog.events.append("listener: willEnterForeground")
    }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        LifecycleLog.events.append("listener: handle \(backgroundTasks.count)")
        backgroundTasks.record(handledBy: "logging listener")
    }

    func handle(_ userActivity: NSUserActivity) {
        LifecycleLog.events.append("listener: userActivity")
    }
}

// A second listener under the production kind, for did-finish-launching and background tasks. It
// counts rather than logging, so the log's order stays the logging listener's and the app's.
@MainActor
@DistributedAppDelegate
final class CountingWatchKitListener: NSObject, WKApplicationDelegate {
    static var didFinishLaunchingCalls = 0

    func applicationDidFinishLaunching() {
        Self.didFinishLaunchingCalls += 1
    }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        backgroundTasks.record(handledBy: "counting listener")
    }
}

/// An app delegate that declares every forwarded method, each logging its name.
@DistributeAppDelegates
final class DeclaringWatchKitAppDelegate: NSObject, WKApplicationDelegate {
    func applicationDidFinishLaunching() {
        LifecycleLog.events.append("app: didFinishLaunching")
    }

    func applicationDidBecomeActive() {
        LifecycleLog.events.append("app: didBecomeActive")
    }

    func applicationWillResignActive() {
        LifecycleLog.events.append("app: willResignActive")
    }

    func applicationDidEnterBackground() {
        LifecycleLog.events.append("app: didEnterBackground")
    }

    func applicationWillEnterForeground() {
        LifecycleLog.events.append("app: willEnterForeground")
    }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        LifecycleLog.events.append("app: handle \(backgroundTasks.count)")
        backgroundTasks.record(handledBy: "app")
    }
}

/// An app delegate that declares no forwarded method.
@DistributeAppDelegates
final class EmptyWatchKitAppDelegate: NSObject, WKApplicationDelegate {}

/// An app delegate that declares `handle(_:)` and holds each task open until the test opens its
/// gate on it.
@DistributeAppDelegates
final class HoldingWatchKitAppDelegate: NSObject, WKApplicationDelegate, DistributedBackgroundTaskHandler {
    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        backgroundTasks.record(handledBy: "app")
    }

    func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        await backgroundTasks.hold(as: "app holding")
    }
}

/// An app delegate that declares `handle(_:)` for a user activity alone, which isn't forwarded.
@DistributeAppDelegates
final class UserActivityWatchKitAppDelegate: NSObject, WKApplicationDelegate {
    func handle(_ userActivity: NSUserActivity) {
        LifecycleLog.events.append("app: userActivity")
    }
}
#endif
