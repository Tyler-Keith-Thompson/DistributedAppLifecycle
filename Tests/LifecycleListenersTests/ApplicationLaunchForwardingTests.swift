#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

// Other tests call the same fixtures, so each test counts the calls it makes rather than reading
// the totals.

@Suite("ListenerFamily: forwarding launch to application delegates")
@MainActor
struct ApplicationLaunchForwardingTests {
    @Test("Will-finish-launching is false when one listener answers false, and every listener is still called")
    func willFinishOneRefusal() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6166))  // "dtaf"
        let refusingBefore = RefusingLaunchListener.willFinishCalls
        let acceptingBefore = AcceptingLaunchListener.willFinishCalls
        let expected = false
        let expectedCalls = 1

        let actual = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil, appAnswer: true)

        #expect(actual == expected)
        #expect(RefusingLaunchListener.willFinishCalls - refusingBefore == expectedCalls)
        #expect(AcceptingLaunchListener.willFinishCalls - acceptingBefore == expectedCalls)
    }

    @Test("Did-finish-launching is false when one listener answers false, and every listener is still called")
    func didFinishOneRefusal() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6166))  // "dtaf"
        let refusingBefore = RefusingLaunchListener.didFinishCalls
        let acceptingBefore = AcceptingLaunchListener.didFinishCalls
        let expected = false
        let expectedCalls = 1

        let actual = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil, appAnswer: true)

        #expect(actual == expected)
        #expect(RefusingLaunchListener.didFinishCalls - refusingBefore == expectedCalls)
        #expect(AcceptingLaunchListener.didFinishCalls - acceptingBefore == expectedCalls)
    }

    @Test("Will-finish-launching is true when the app and every listener answer true, each listener called once")
    func willFinishAllAccept() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6174))  // "dtat"
        let firstBefore = FirstAcceptingLaunchListener.willFinishCalls
        let secondBefore = SecondAcceptingLaunchListener.willFinishCalls
        let expected = true
        let expectedCalls = 1

        let actual = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil, appAnswer: true)

        #expect(actual == expected)
        #expect(FirstAcceptingLaunchListener.willFinishCalls - firstBefore == expectedCalls)
        #expect(SecondAcceptingLaunchListener.willFinishCalls - secondBefore == expectedCalls)
    }

    @Test("Did-finish-launching is true when the app and every listener answer true, each listener called once")
    func didFinishAllAccept() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6174))  // "dtat"
        let firstBefore = FirstAcceptingLaunchListener.didFinishCalls
        let secondBefore = SecondAcceptingLaunchListener.didFinishCalls
        let expected = true
        let expectedCalls = 1

        let actual = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil, appAnswer: true)

        #expect(actual == expected)
        #expect(FirstAcceptingLaunchListener.didFinishCalls - firstBefore == expectedCalls)
        #expect(SecondAcceptingLaunchListener.didFinishCalls - secondBefore == expectedCalls)
    }

    @Test("Will-finish-launching is false when the app answers false, and every listener is still called")
    func willFinishAppRefuses() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6174))  // "dtat"
        let firstBefore = FirstAcceptingLaunchListener.willFinishCalls
        let secondBefore = SecondAcceptingLaunchListener.willFinishCalls
        let expected = false
        let expectedCalls = 1

        let actual = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil, appAnswer: false)

        #expect(actual == expected)
        #expect(FirstAcceptingLaunchListener.willFinishCalls - firstBefore == expectedCalls)
        #expect(SecondAcceptingLaunchListener.willFinishCalls - secondBefore == expectedCalls)
    }

    @Test("Did-finish-launching is false when the app answers false, and every listener is still called")
    func didFinishAppRefuses() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6174))  // "dtat"
        let firstBefore = FirstAcceptingLaunchListener.didFinishCalls
        let secondBefore = SecondAcceptingLaunchListener.didFinishCalls
        let expected = false
        let expectedCalls = 1

        let actual = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil, appAnswer: false)

        #expect(actual == expected)
        #expect(FirstAcceptingLaunchListener.didFinishCalls - firstBefore == expectedCalls)
        #expect(SecondAcceptingLaunchListener.didFinishCalls - secondBefore == expectedCalls)
    }

    @Test("Listeners that don't implement the launch methods count as true, leaving the app's answer", arguments: [true, false])
    func unimplementedCountsAsTrue(appAnswer: Bool) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))  // "dtad"
        let expected = appAnswer

        let willFinish = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil, appAnswer: appAnswer)
        let didFinish = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil, appAnswer: appAnswer)

        #expect(willFinish == expected)
        #expect(didFinish == expected)
    }

    @Test("With no listeners, the answer is the app's", arguments: [true, false])
    func noListeners(appAnswer: Bool) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6165))  // "dtae"
        let expected = appAnswer

        let willFinish = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil, appAnswer: appAnswer)
        let didFinish = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil, appAnswer: appAnswer)

        #expect(willFinish == expected)
        #expect(didFinish == expected)
    }
}
#endif
