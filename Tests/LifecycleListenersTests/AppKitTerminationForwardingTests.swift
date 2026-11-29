#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners
import LinkerSetsRuntime
import Testing

// The listeners' replies are static, so each test sets them, asks, and puts them back before it
// returns. Each test is synchronous on the main actor, so no other test sees a reply it set.

@Suite("ListenerFamily: forwarding applicationShouldTerminate(_:) to application delegates")
@MainActor
struct AppKitTerminationForwardingTests {
    /// The app's reply and the two listeners' replies.
    struct Replies: Sendable, CustomTestStringConvertible {
        let app: NSApplication.TerminateReply
        let first: NSApplication.TerminateReply
        let second: NSApplication.TerminateReply

        var testDescription: String { "app \(app.rawValue), first \(first.rawValue), second \(second.rawValue)" }
    }

    nonisolated static let allReplies: [NSApplication.TerminateReply] = [.terminateNow, .terminateLater, .terminateCancel]

    nonisolated static let combinations: [Replies] = allReplies.flatMap { app in
        allReplies.flatMap { first in
            allReplies.map { second in Replies(app: app, first: first, second: second) }
        }
    }

    @Test("The reply is the strongest of the app's and both listeners', and both listeners are asked once", arguments: combinations)
    func strongestReplyWins(replies: Replies) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74))  // "dtmt"
        // The naive reference: each reply's rank, a cancel over a later over a now.
        let rank: [NSApplication.TerminateReply: Int] = [.terminateNow: 0, .terminateLater: 1, .terminateCancel: 2]
        let expected = [replies.app, replies.first, replies.second].max { rank[$0, default: 0] < rank[$1, default: 0] }
        let expectedCalls = 1
        FirstTerminatingListener.reply = replies.first
        SecondTerminatingListener.reply = replies.second
        defer {
            FirstTerminatingListener.reply = .terminateNow
            SecondTerminatingListener.reply = .terminateNow
        }
        let firstBefore = FirstTerminatingListener.calls
        let secondBefore = SecondTerminatingListener.calls

        let actual = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: replies.app, from: NSObject())

        #expect(actual == expected)
        #expect(FirstTerminatingListener.calls - firstBefore == expectedCalls)
        #expect(SecondTerminatingListener.calls - secondBefore == expectedCalls)
    }

    @Test("One listener's cancel cancels, though the app and the other listener say now")
    func anyCancelCancels() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74))  // "dtmt"
        let appAnswer: NSApplication.TerminateReply = .terminateNow
        let expected: NSApplication.TerminateReply = .terminateCancel
        FirstTerminatingListener.reply = .terminateCancel
        SecondTerminatingListener.reply = .terminateNow
        defer { FirstTerminatingListener.reply = .terminateNow }

        let actual = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: appAnswer, from: NSObject())

        #expect(actual == expected)
    }

    @Test("The app's cancel cancels, and every listener is still asked")
    func appCancelStillAsksListeners() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74))  // "dtmt"
        let appAnswer: NSApplication.TerminateReply = .terminateCancel
        let expected: NSApplication.TerminateReply = .terminateCancel
        let expectedCalls = 1
        let firstBefore = FirstTerminatingListener.calls
        let secondBefore = SecondTerminatingListener.calls

        let actual = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: appAnswer, from: NSObject())

        #expect(actual == expected)
        #expect(FirstTerminatingListener.calls - firstBefore == expectedCalls)
        #expect(SecondTerminatingListener.calls - secondBefore == expectedCalls)
    }

    @Test("Listeners that don't implement it count as now, so the app's reply is the answer", arguments: allReplies)
    func unimplementedListenersCountAsNow(appAnswer: NSApplication.TerminateReply) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D64))  // "dtmd"
        let expected = appAnswer

        let actual = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: appAnswer, from: NSObject())

        #expect(actual == expected)
    }
}

@Suite("@DistributeAppDelegates: forwarding applicationShouldTerminate(_:) at run time")
@MainActor
struct DistributeAppKitDelegatesTerminationTests {
    // The listener these reach is recorded under the production kind, so each test reads only the
    // log entries the fixtures write.

    @Test("A declared should-terminate runs the app's body, then the listener's, and the app's cancel is the answer")
    func declaredAppCancels() {
        let delegate = DeclaringAppKitAppDelegate()
        delegate.terminateReply = .terminateCancel
        let sut: any NSApplicationDelegate = delegate
        LifecycleLog.events = []
        let expectedEvents = ["app: shouldTerminate", "listener: shouldTerminate"]
        let expected: NSApplication.TerminateReply = .terminateCancel

        let actual = sut.applicationShouldTerminate?(NSApplication.shared)

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }

    @Test("An added should-terminate answers now for the app, so the listener's later is the answer")
    func addedListenerLater() {
        let sut: any NSApplicationDelegate = EmptyAppKitAppDelegate()
        LoggingAppKitListener.terminateReply = .terminateLater
        defer { LoggingAppKitListener.terminateReply = .terminateNow }
        LifecycleLog.events = []
        let expectedEvents = ["listener: shouldTerminate"]
        let expected: NSApplication.TerminateReply = .terminateLater

        let actual = sut.applicationShouldTerminate?(NSApplication.shared)

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }

    @Test("An added should-terminate answers now when every listener does")
    func addedAnswersNow() {
        let sut: any NSApplicationDelegate = EmptyAppKitAppDelegate()
        LifecycleLog.events = []
        let expected: NSApplication.TerminateReply = .terminateNow

        let actual = sut.applicationShouldTerminate?(NSApplication.shared)

        #expect(actual == expected)
    }
}
#endif
