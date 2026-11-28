#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

// Other tests call the same fixtures, so each test counts the calls it makes rather than reading
// the totals.

@Suite("ListenerFamily: forwarding notices to application delegates")
@MainActor
struct ApplicationNoticeForwardingTests {
    @Test("Each notice reaches both listeners once", arguments: Notice.allCases)
    func eachNoticeReachesEveryListener(notice: Notice) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_616E))  // "dtan"
        let firstBefore = FirstNoticeListener.calls
        let secondBefore = SecondNoticeListener.calls
        let expectedCalls = 1
        let expectedOtherCalls = 0

        notice.send(to: sut)

        for other in Notice.allCases {
            let expected = other == notice ? expectedCalls : expectedOtherCalls
            #expect(FirstNoticeListener.calls[other, default: 0] - firstBefore[other, default: 0] == expected)
            #expect(SecondNoticeListener.calls[other, default: 0] - secondBefore[other, default: 0] == expected)
        }
    }

    @Test("A notice reaches listeners that don't implement it without failing", arguments: Notice.allCases)
    func unimplementedNotice(notice: Notice) {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        let expectedCount = 2

        notice.send(to: sut)

        #expect(sut.listeners.count == expectedCount)
    }
}

@Suite("@DistributeAppDelegates: forwarding notices at run time")
@MainActor
struct DistributeAppDelegatesNoticeTests {
    // The listener these reach is recorded under the production kind, so each test reads only the
    // log entries the fixtures write. Each test is synchronous on the main actor, so no other test
    // writes to the log while it runs.

    @Test("A notice the app delegate declares runs the app's body, then the listener's", arguments: Notice.allCases)
    func declaredNotice(notice: Notice) {
        let sut = NoticingFixtureAppDelegate()
        LifecycleLog.events = []
        let expected = ["app: \(notice.rawValue)", "listener: \(notice.rawValue)"]

        notice.send(to: sut)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("A notice the app delegate doesn't declare is added, and reaches the listener once", arguments: Notice.allCases)
    func addedNotice(notice: Notice) {
        let sut = EmptyFixtureAppDelegate()
        LifecycleLog.events = []
        let expected = ["listener: \(notice.rawValue)"]

        notice.send(to: sut)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }
}
#endif
