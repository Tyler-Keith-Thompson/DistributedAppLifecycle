#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners
import LinkerSetsRuntime
import Testing

// The listeners' answers are static, so each test sets them, asks, and puts them back before it
// returns. Each test is synchronous on the main actor, so no other test sees an answer it set, and
// each has a replier of its own, so no other test sees what it leaves waiting. The listeners'
// order is the linker's: each test finds the one it means by its type, and the tests that reply
// in turn take both orders.

@Suite("ListenerFamily: replying to applicationShouldTerminate(_:) after .terminateLater")
@MainActor
struct AppKitTerminationReplyTests {
    /// Which of two parties replies first.
    enum ReplyOrder: String, Sendable, CaseIterable, CustomTestStringConvertible {
        case firstThenSecond
        case secondThenFirst

        var testDescription: String { rawValue }
    }

    @Test("Two listeners answering later get AppKit one reply, true, only after both reply true", arguments: ReplyOrder.allCases)
    func bothLaterBothTrue(order: ReplyOrder) throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        FirstTerminatingListener.reply = .terminateLater
        SecondTerminatingListener.reply = .terminateLater
        defer {
            FirstTerminatingListener.reply = .terminateNow
            SecondTerminatingListener.reply = .terminateNow
        }
        let first = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let second = try #require(sut.listeners.first { $0 is SecondTerminatingListener })
        let (earlier, later) = order == .firstThenSecond ? (first, second) : (second, first)
        let expectedAnswer: NSApplication.TerminateReply = .terminateLater
        let expectedAfterOne: [Bool] = []
        let expected = [true]

        let actualAnswer = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: .terminateNow, from: NSObject())
        sut.reply(toApplicationShouldTerminate: true, from: earlier)
        let actualAfterOne = replier.replies
        sut.reply(toApplicationShouldTerminate: true, from: later)
        let actual = replier.replies

        #expect(actualAnswer == expectedAnswer)
        #expect(actualAfterOne == expectedAfterOne)
        #expect(actual == expected)
    }

    @Test("Either listener's false replies false at once, and the other listener's reply does nothing", arguments: ReplyOrder.allCases)
    func anyFalseRepliesFalseOnce(order: ReplyOrder) throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        FirstTerminatingListener.reply = .terminateLater
        SecondTerminatingListener.reply = .terminateLater
        defer {
            FirstTerminatingListener.reply = .terminateNow
            SecondTerminatingListener.reply = .terminateNow
        }
        let first = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let second = try #require(sut.listeners.first { $0 is SecondTerminatingListener })
        let (refusing, other) = order == .firstThenSecond ? (first, second) : (second, first)
        let expectedAfterFalse = [false]
        let expected = [false]

        _ = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: .terminateNow, from: NSObject())
        sut.reply(toApplicationShouldTerminate: false, from: refusing)
        let actualAfterFalse = replier.replies
        sut.reply(toApplicationShouldTerminate: true, from: other)
        let actual = replier.replies

        #expect(actualAfterFalse == expectedAfterFalse)
        #expect(actual == expected)
    }

    @Test("The app delegate's later joins a listener's: AppKit gets true once both reply", arguments: ReplyOrder.allCases)
    func appLaterJoinsListenerLater(order: ReplyOrder) throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        FirstTerminatingListener.reply = .terminateLater
        defer { FirstTerminatingListener.reply = .terminateNow }
        let appDelegate = NSObject()
        let listener: AnyObject = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let (earlier, later) = order == .firstThenSecond ? (appDelegate, listener) : (listener, appDelegate)
        let expectedAnswer: NSApplication.TerminateReply = .terminateLater
        let expectedAfterOne: [Bool] = []
        let expected = [true]

        let actualAnswer = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: .terminateLater, from: appDelegate)
        sut.reply(toApplicationShouldTerminate: true, from: earlier)
        let actualAfterOne = replier.replies
        sut.reply(toApplicationShouldTerminate: true, from: later)
        let actual = replier.replies

        #expect(actualAnswer == expectedAnswer)
        #expect(actualAfterOne == expectedAfterOne)
        #expect(actual == expected)
    }

    @Test("A cancel beside a later answers cancel and leaves nothing waiting, so the later listener's reply does nothing", arguments: [true, false])
    func cancelLeavesNothingWaiting(firstAnswersLater: Bool) throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        FirstTerminatingListener.reply = firstAnswersLater ? .terminateLater : .terminateCancel
        SecondTerminatingListener.reply = firstAnswersLater ? .terminateCancel : .terminateLater
        defer {
            FirstTerminatingListener.reply = .terminateNow
            SecondTerminatingListener.reply = .terminateNow
        }
        let first = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let second = try #require(sut.listeners.first { $0 is SecondTerminatingListener })
        let deferring = firstAnswersLater ? first : second
        let expectedAnswer: NSApplication.TerminateReply = .terminateCancel
        let expected: [Bool] = []

        let actualAnswer = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: .terminateNow, from: NSObject())
        sut.reply(toApplicationShouldTerminate: true, from: deferring)
        let actual = replier.replies

        #expect(actualAnswer == expectedAnswer)
        #expect(actual == expected)
    }

    @Test("A reply when no termination is waiting does nothing", arguments: [true, false])
    func replyWithNothingWaiting(shouldTerminate: Bool) throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        let listener = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let expected: [Bool] = []

        sut.reply(toApplicationShouldTerminate: shouldTerminate, from: listener)
        let actual = replier.replies

        #expect(actual == expected)
    }

    @Test("A reply from a party that answered now does nothing, and the termination still waits for the later one")
    func replyFromPartyNotWaitedFor() throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        FirstTerminatingListener.reply = .terminateLater
        defer { FirstTerminatingListener.reply = .terminateNow }
        let appDelegate = NSObject()
        let listener = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let expectedAfterApp: [Bool] = []
        let expected = [true]

        _ = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: .terminateNow, from: appDelegate)
        sut.reply(toApplicationShouldTerminate: false, from: appDelegate)
        let actualAfterApp = replier.replies
        sut.reply(toApplicationShouldTerminate: true, from: listener)
        let actual = replier.replies

        #expect(actualAfterApp == expectedAfterApp)
        #expect(actual == expected)
    }

    @Test("A party's second reply does nothing, though it says false, and the termination still waits for the other party", arguments: ReplyOrder.allCases)
    func secondReplyFromOnePartyDoesNothing(order: ReplyOrder) throws {
        let replier = RecordingTerminationReplier()
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D74), replyingTo: replier)  // "dtmt"
        FirstTerminatingListener.reply = .terminateLater
        SecondTerminatingListener.reply = .terminateLater
        defer {
            FirstTerminatingListener.reply = .terminateNow
            SecondTerminatingListener.reply = .terminateNow
        }
        let first = try #require(sut.listeners.first { $0 is FirstTerminatingListener })
        let second = try #require(sut.listeners.first { $0 is SecondTerminatingListener })
        let (repeating, other) = order == .firstThenSecond ? (first, second) : (second, first)
        let expectedAfterRepeats: [Bool] = []
        let expected = [true]

        _ = sut.applicationShouldTerminate(NSApplication.shared, appAnswer: .terminateNow, from: NSObject())
        sut.reply(toApplicationShouldTerminate: true, from: repeating)
        sut.reply(toApplicationShouldTerminate: true, from: repeating)
        sut.reply(toApplicationShouldTerminate: false, from: repeating)
        let actualAfterRepeats = replier.replies
        sut.reply(toApplicationShouldTerminate: true, from: other)
        let actual = replier.replies

        #expect(actualAfterRepeats == expectedAfterRepeats)
        #expect(actual == expected)
    }
}
#endif
