// What a family that waited on a should-terminate replies to in place of NSApplication, so the
// tests count AppKit's one reply without touching the app.

#if !canImport(UIKit) && canImport(AppKit)
import LifecycleListeners

@MainActor
final class RecordingTerminationReplier: TerminationReplier {
    /// Every reply the family gave, in order.
    var replies: [Bool] = []

    func reply(toApplicationShouldTerminate shouldTerminate: Bool) {
        replies.append(shouldTerminate)
    }
}
#endif
