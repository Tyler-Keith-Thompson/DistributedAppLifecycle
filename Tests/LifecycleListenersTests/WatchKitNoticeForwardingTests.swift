#if os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import WatchKit

// Other tests call the same fixtures, so each test counts the calls it makes rather than reading
// the totals.

@Suite("ListenerFamily: forwarding WatchKit notices to application delegates")
@MainActor
struct WatchKitNoticeForwardingTests {
    @Test("Did-finish-launching reaches both listeners once")
    func didFinishLaunchingReachesBothListeners() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let firstBefore = FirstWatchKitNoticeListener.calls[.didFinishLaunching, default: 0]
        let secondBefore = SecondWatchKitNoticeListener.calls[.didFinishLaunching, default: 0]
        let expectedCalls = 1

        sut.applicationDidFinishLaunching()

        #expect(FirstWatchKitNoticeListener.calls[.didFinishLaunching, default: 0] - firstBefore == expectedCalls)
        #expect(SecondWatchKitNoticeListener.calls[.didFinishLaunching, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Each notice reaches both listeners once, and no other notice does", arguments: WatchKitNotice.allCases)
    func eachNoticeReachesEveryListener(notice: WatchKitNotice) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let firstBefore = FirstWatchKitNoticeListener.calls
        let secondBefore = SecondWatchKitNoticeListener.calls
        let expectedCalls = 1
        let expectedOtherCalls = 0

        notice.send(to: sut)

        for other in WatchKitNotice.allCases {
            let expected = other == notice ? expectedCalls : expectedOtherCalls
            #expect(FirstWatchKitNoticeListener.calls[other, default: 0] - firstBefore[other, default: 0] == expected)
            #expect(SecondWatchKitNoticeListener.calls[other, default: 0] - secondBefore[other, default: 0] == expected)
        }
    }

    @Test("A notice reaches listeners that don't implement it without failing", arguments: WatchKitNotice.allCases)
    func unimplementedNotice(notice: WatchKitNotice) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7764))  // "dtwd"
        let expectedCount = 2

        notice.send(to: sut)

        #expect(sut.listeners.count == expectedCount)
    }
}

@Suite("@DistributeAppDelegates: forwarding WatchKit notices at run time")
@MainActor
struct DistributeWatchKitDelegatesNoticeTests {
    // The listeners these reach are recorded under the production kind, so each test reads only
    // the log entries the fixtures write. Each test is synchronous on the main actor, so no other
    // test writes to the log while it runs.

    @Test("A notice the app delegate declares runs the app's body, then the listener's", arguments: WatchKitNotice.allCases)
    func declaredNotice(notice: WatchKitNotice) {
        let sut = DeclaringWatchKitAppDelegate()
        LifecycleLog.events = []
        let expected = ["app: \(notice.rawValue)", "listener: \(notice.rawValue)"]

        notice.send(to: sut)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("A notice the app delegate doesn't declare is added, and reaches the listener once", arguments: WatchKitNotice.allCases)
    func addedNotice(notice: WatchKitNotice) {
        let sut = EmptyWatchKitAppDelegate()
        LifecycleLog.events = []
        let expected = ["listener: \(notice.rawValue)"]

        notice.send(to: sut)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("Did-finish-launching through the system's call reaches both marked listeners once")
    func didFinishLaunchingReachesBothMarkedListeners() {
        let sut: any WKApplicationDelegate = EmptyWatchKitAppDelegate()
        LifecycleLog.events = []
        let countingBefore = CountingWatchKitListener.didFinishLaunchingCalls
        let expectedEvents = ["listener: didFinishLaunching"]
        let expectedCalls = 1

        sut.applicationDidFinishLaunching?()

        let actual = LifecycleLog.events
        #expect(actual == expectedEvents)
        #expect(CountingWatchKitListener.didFinishLaunchingCalls - countingBefore == expectedCalls)
    }
}
#endif
