// The control on macOS: a file that imports the umbrella and Cocoa alone, as a Mac app would. The
// names the expansions qualify with their modules (AppKit, Foundation, LifecycleListeners,
// LinkerSetsRuntime) resolve through those imports' re-exports.
import Cocoa
import DistributedAppLifecycle

@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {}
}

// A listener isolated to the main actor, as AppKit code often is.
@MainActor
@DistributedAppDelegate
final class MainActorLifecycle: NSObject, NSApplicationDelegate {
    var launched = false

    func applicationDidFinishLaunching(_ notification: Notification) {
        launched = true
    }
}

// Declares no forwarded method: the macro adds every one but application(_:open:).
@DistributeAppDelegates
final class EmptyAppDelegate: NSObject, NSApplicationDelegate {}

// Declares should-terminate with an early return, and application(_:open:).
@DistributeAppDelegates
final class DeclaringAppDelegate: NSObject, NSApplicationDelegate {
    var hasUnsavedChanges = false

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        guard hasUnsavedChanges else { return .terminateNow }
        return .terminateCancel
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        _ = urls
    }
}
