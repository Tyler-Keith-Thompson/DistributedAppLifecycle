#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners
import LinkerSetsRuntime
import Testing

// Other tests call the same fixtures, so each test counts the calls it makes rather than reading
// the totals.

@Suite("ListenerFamily: forwarding AppKit notices to application delegates")
@MainActor
struct AppKitNoticeForwardingTests {
    @Test("Did-finish-launching reaches both listeners once")
    func didFinishLaunchingReachesBothListeners() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D6E))  // "dtmn"
        let notification = Notification(name: NSApplication.didFinishLaunchingNotification)
        let firstBefore = FirstAppKitNoticeListener.calls[.didFinishLaunching, default: 0]
        let secondBefore = SecondAppKitNoticeListener.calls[.didFinishLaunching, default: 0]
        let expectedCalls = 1

        sut.applicationDidFinishLaunching(notification)

        #expect(FirstAppKitNoticeListener.calls[.didFinishLaunching, default: 0] - firstBefore == expectedCalls)
        #expect(SecondAppKitNoticeListener.calls[.didFinishLaunching, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Each notice reaches both listeners once, and no other notice does", arguments: AppKitNotice.allCases)
    func eachNoticeReachesEveryListener(notice: AppKitNotice) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D6E))  // "dtmn"
        let firstBefore = FirstAppKitNoticeListener.calls
        let secondBefore = SecondAppKitNoticeListener.calls
        let expectedCalls = 1
        let expectedOtherCalls = 0

        notice.send(to: sut)

        for other in AppKitNotice.allCases {
            let expected = other == notice ? expectedCalls : expectedOtherCalls
            #expect(FirstAppKitNoticeListener.calls[other, default: 0] - firstBefore[other, default: 0] == expected)
            #expect(SecondAppKitNoticeListener.calls[other, default: 0] - secondBefore[other, default: 0] == expected)
        }
    }

    @Test("A notice reaches listeners that don't implement it without failing", arguments: AppKitNotice.allCases)
    func unimplementedNotice(notice: AppKitNotice) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D64))  // "dtmd"
        let expectedCount = 2

        notice.send(to: sut)

        #expect(sut.listeners.count == expectedCount)
    }

    @Test("Opening URLs reaches both listeners once, with the URLs the system passed")
    func openURLsReachesEveryListener() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D6E))  // "dtmn"
        let urls: [URL] = [URL(fileURLWithPath: "/fixture/first"), URL(fileURLWithPath: "/fixture/second")]
        let firstBefore = FirstAppKitNoticeListener.openedURLs.count
        let secondBefore = SecondAppKitNoticeListener.openedURLs.count
        let expected: [[URL]] = [urls]

        sut.application(NSApplication.shared, open: urls)

        #expect(Array(FirstAppKitNoticeListener.openedURLs.dropFirst(firstBefore)) == expected)
        #expect(Array(SecondAppKitNoticeListener.openedURLs.dropFirst(secondBefore)) == expected)
    }

    @Test("Opening URLs reaches listeners that don't implement it without failing")
    func unimplementedOpenURLs() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D64))  // "dtmd"
        let urls: [URL] = [URL(fileURLWithPath: "/fixture")]
        let expectedCount = 2

        sut.application(NSApplication.shared, open: urls)

        #expect(sut.listeners.count == expectedCount)
    }
}

@Suite("@DistributeAppDelegates: forwarding AppKit notices at run time")
@MainActor
struct DistributeAppKitDelegatesNoticeTests {
    // The listeners these reach are recorded under the production kind, so each test reads only
    // the log entries the fixtures write. Each test is synchronous on the main actor, so no other
    // test writes to the log while it runs.

    @Test("A notice the app delegate declares runs the app's body, then the listener's", arguments: AppKitNotice.allCases)
    func declaredNotice(notice: AppKitNotice) {
        let sut = DeclaringAppKitAppDelegate()
        LifecycleLog.events = []
        let expected = ["app: \(notice.rawValue)", "listener: \(notice.rawValue)"]

        notice.send(to: sut)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("A notice the app delegate doesn't declare is added, and reaches the listener once", arguments: AppKitNotice.allCases)
    func addedNotice(notice: AppKitNotice) {
        let sut = EmptyAppKitAppDelegate()
        LifecycleLog.events = []
        let expected = ["listener: \(notice.rawValue)"]

        notice.send(to: sut)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("Did-finish-launching through the system's call reaches both marked listeners once")
    func didFinishLaunchingReachesBothMarkedListeners() {
        let sut: any NSApplicationDelegate = EmptyAppKitAppDelegate()
        let notification = Notification(name: NSApplication.didFinishLaunchingNotification)
        LifecycleLog.events = []
        let countingBefore = CountingAppKitListener.didFinishLaunchingCalls
        let expectedEvents = ["listener: didFinishLaunching"]
        let expectedCalls = 1

        sut.applicationDidFinishLaunching?(notification)

        let actual = LifecycleLog.events
        #expect(actual == expectedEvents)
        #expect(CountingAppKitListener.didFinishLaunchingCalls - countingBefore == expectedCalls)
    }

    @Test("Opening URLs the app delegate declares runs the app's body, then the listener's")
    func declaredOpenURLs() {
        let sut: any NSApplicationDelegate = DeclaringAppKitAppDelegate()
        let urls: [URL] = [URL(fileURLWithPath: "/fixture/first"), URL(fileURLWithPath: "/fixture/second")]
        LifecycleLog.events = []
        let expected = ["app: open 2", "listener: open 2"]

        sut.application?(NSApplication.shared, open: urls)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("Opening URLs isn't added to an app delegate that doesn't declare it, so no listener gets it")
    func openURLsIsNotAdded() {
        let sut: any NSApplicationDelegate = EmptyAppKitAppDelegate()
        let urls: [URL] = [URL(fileURLWithPath: "/fixture")]
        LifecycleLog.events = []
        let expectedEvents: [String] = []

        let actual: Void? = sut.application?(NSApplication.shared, open: urls)

        #expect(actual == nil)
        #expect(LifecycleLog.events == expectedEvents)
    }
}
#endif
