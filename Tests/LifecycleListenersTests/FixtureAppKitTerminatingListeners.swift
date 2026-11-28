// Listeners that answer applicationShouldTerminate(_:), recorded by hand under the tests' own
// kind, "dtmt" (0x6474_6D74), never `LifecycleKind.macAppDelegate`. Each replies with its static
// `reply`, which a test sets before it asks and puts back after.

#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners
import LinkerSets

final class FirstTerminatingListener: NSObject, DistributedApplicationDelegate {
    static var reply: NSApplication.TerminateReply = .terminateNow
    static var calls = 0

    override init() {}

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        Self.calls += 1
        return Self.reply
    }
}

final class SecondTerminatingListener: NSObject, DistributedApplicationDelegate {
    static var reply: NSApplication.TerminateReply = .terminateNow
    static var calls = 0

    override init() {}

    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        Self.calls += 1
        return Self.reply
    }
}

enum FixtureTerminatingListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6D74)  // "dtmt"
    static let first: any DistributedApplicationDelegate.Type = FirstTerminatingListener.self

    @LinkerSetEntry(kind: 0x6474_6D74)  // "dtmt"
    static let second: any DistributedApplicationDelegate.Type = SecondTerminatingListener.self
}
#endif
