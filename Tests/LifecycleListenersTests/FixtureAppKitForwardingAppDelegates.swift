// App delegates marked @DistributeAppDelegates, and listeners marked @DistributedAppDelegate that
// they reach, on macOS. Both macros use the production kind, LifecycleKind.macAppDelegate, as they
// take none, so these fixtures can't have one of their own: the logging listener writes what it
// sees to `LifecycleLog`, and tests read the log rather than the whole family.

#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners

/// What the forwarding fixtures saw, in the order they saw it.
@MainActor
enum LifecycleLog {
    static var events: [String] = []
}

// Replies to applicationShouldTerminate(_:) with `terminateReply`, which a test sets before it asks
// and puts back after.
@MainActor
@DistributedAppDelegate
final class LoggingAppKitListener: NSObject, NSApplicationDelegate {
    static var terminateReply: NSApplication.TerminateReply = .terminateNow
    static var initializations = 0

    override init() {
        Self.initializations += 1
        super.init()
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        LifecycleLog.events.append("listener: willFinishLaunching")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        LifecycleLog.events.append("listener: didFinishLaunching")
    }

    func applicationWillBecomeActive(_ notification: Notification) {
        LifecycleLog.events.append("listener: willBecomeActive")
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        LifecycleLog.events.append("listener: didBecomeActive")
    }

    func applicationWillResignActive(_ notification: Notification) {
        LifecycleLog.events.append("listener: willResignActive")
    }

    func applicationDidResignActive(_ notification: Notification) {
        LifecycleLog.events.append("listener: didResignActive")
    }

    func applicationWillHide(_ notification: Notification) {
        LifecycleLog.events.append("listener: willHide")
    }

    func applicationDidHide(_ notification: Notification) {
        LifecycleLog.events.append("listener: didHide")
    }

    func applicationWillUnhide(_ notification: Notification) {
        LifecycleLog.events.append("listener: willUnhide")
    }

    func applicationDidUnhide(_ notification: Notification) {
        LifecycleLog.events.append("listener: didUnhide")
    }

    func applicationWillTerminate(_ notification: Notification) {
        LifecycleLog.events.append("listener: willTerminate")
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        LifecycleLog.events.append("listener: shouldTerminate")
        return Self.terminateReply
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        LifecycleLog.events.append("listener: open \(urls.count)")
    }
}

// A second listener under the production kind, for did-finish-launching alone. It counts rather
// than logging, so the log's order stays the logging listener's and the app's.
@MainActor
@DistributedAppDelegate
final class CountingAppKitListener: NSObject, NSApplicationDelegate {
    static var didFinishLaunchingCalls = 0

    func applicationDidFinishLaunching(_ notification: Notification) {
        Self.didFinishLaunchingCalls += 1
    }
}

/// An app delegate that declares every forwarded method, each logging its name; it replies to
/// applicationShouldTerminate(_:) with `terminateReply`.
@DistributeAppDelegates
final class DeclaringAppKitAppDelegate: NSObject, NSApplicationDelegate {
    var terminateReply: NSApplication.TerminateReply = .terminateNow

    func applicationWillFinishLaunching(_ notification: Notification) {
        LifecycleLog.events.append("app: willFinishLaunching")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        LifecycleLog.events.append("app: didFinishLaunching")
    }

    func applicationWillBecomeActive(_ notification: Notification) {
        LifecycleLog.events.append("app: willBecomeActive")
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        LifecycleLog.events.append("app: didBecomeActive")
    }

    func applicationWillResignActive(_ notification: Notification) {
        LifecycleLog.events.append("app: willResignActive")
    }

    func applicationDidResignActive(_ notification: Notification) {
        LifecycleLog.events.append("app: didResignActive")
    }

    func applicationWillHide(_ notification: Notification) {
        LifecycleLog.events.append("app: willHide")
    }

    func applicationDidHide(_ notification: Notification) {
        LifecycleLog.events.append("app: didHide")
    }

    func applicationWillUnhide(_ notification: Notification) {
        LifecycleLog.events.append("app: willUnhide")
    }

    func applicationDidUnhide(_ notification: Notification) {
        LifecycleLog.events.append("app: didUnhide")
    }

    func applicationWillTerminate(_ notification: Notification) {
        LifecycleLog.events.append("app: willTerminate")
    }

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        LifecycleLog.events.append("app: shouldTerminate")
        return terminateReply
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        LifecycleLog.events.append("app: open \(urls.count)")
    }
}

/// An app delegate that declares no forwarded method.
@DistributeAppDelegates
final class EmptyAppKitAppDelegate: NSObject, NSApplicationDelegate {}
#endif
