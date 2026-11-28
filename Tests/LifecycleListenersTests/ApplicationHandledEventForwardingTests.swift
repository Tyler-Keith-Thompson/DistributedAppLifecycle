#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

// Other tests call the same fixtures, so each test counts the calls it makes rather than reading
// the totals.

@Suite("ListenerFamily: forwarding handled events to application delegates")
@MainActor
struct ApplicationHandledEventForwardingTests {
    @Test("An event is handled when one of two listeners handles it, and both get it once", arguments: HandledEvent.allCases)
    func oneListenerHandles(event: HandledEvent) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6168))  // "dtah"
        let handlingBefore = HandlingListener.calls[event, default: 0]
        let decliningBefore = DecliningListener.calls[event, default: 0]
        let expected = true
        let expectedCalls = 1

        let actual = event.send(to: sut, appAnswer: false)

        #expect(actual == expected)
        #expect(HandlingListener.calls[event, default: 0] - handlingBefore == expectedCalls)
        #expect(DecliningListener.calls[event, default: 0] - decliningBefore == expectedCalls)
    }

    @Test("An event is not handled when neither listener nor the app handles it, and both listeners get it once", arguments: HandledEvent.allCases)
    func noListenerHandles(event: HandledEvent) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6175))  // "dtau"
        let firstBefore = DecliningListener.calls[event, default: 0]
        let secondBefore = OtherDecliningListener.calls[event, default: 0]
        let expected = false
        let expectedCalls = 1

        let actual = event.send(to: sut, appAnswer: false)

        #expect(actual == expected)
        #expect(DecliningListener.calls[event, default: 0] - firstBefore == expectedCalls)
        #expect(OtherDecliningListener.calls[event, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Every listener gets an event that another has already handled, whatever their order", arguments: HandledEvent.allCases)
    func everyListenerGetsHandledEvent(event: HandledEvent) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        let firstBefore = HandlingListener.calls[event, default: 0]
        let secondBefore = OtherHandlingListener.calls[event, default: 0]
        let expected = true
        let expectedCalls = 1

        let actual = event.send(to: sut, appAnswer: true)

        #expect(actual == expected)
        #expect(HandlingListener.calls[event, default: 0] - firstBefore == expectedCalls)
        #expect(OtherHandlingListener.calls[event, default: 0] - secondBefore == expectedCalls)
    }

    @Test("An event the app handles is handled though no listener handles it", arguments: HandledEvent.allCases)
    func appHandles(event: HandledEvent) {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6175))  // "dtau"
        let expected = true

        let actual = event.send(to: sut, appAnswer: true)

        #expect(actual == expected)
    }

    @Test("Listeners that don't implement the method count as not handling it", arguments: HandledEvent.allCases, [true, false])
    func unimplementedCountsAsNotHandled(event: HandledEvent, appAnswer: Bool) {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        let expected = appAnswer

        let actual = event.send(to: sut, appAnswer: appAnswer)

        #expect(actual == expected)
    }
}

@Suite("@DistributeAppDelegates: forwarding handled events at run time")
@MainActor
struct DistributeAppDelegatesHandledEventTests {
    // The listener these reach is recorded under the production kind and handles nothing, so the
    // answer is the app's; each test reads only the log entries the fixtures write.

    @Test("A handled event the app delegate declares runs the app's body, then the listener's, and answers as the app did", arguments: HandledEvent.allCases, [true, false])
    func declaredEvent(event: HandledEvent, appAnswer: Bool) {
        let sut = HandlingFixtureAppDelegate()
        sut.answer = appAnswer
        LifecycleLog.events = []
        let expectedEvents = ["app: \(event.rawValue)", "listener: \(event.rawValue)"]
        let expected = appAnswer

        let actual = event.send(to: sut)

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }

    @Test("A handled event the app delegate doesn't declare is added, reaches the listener once, and isn't handled", arguments: HandledEvent.allCases)
    func addedEvent(event: HandledEvent) {
        let sut = EmptyFixtureAppDelegate()
        LifecycleLog.events = []
        let expectedEvents = ["listener: \(event.rawValue)"]
        let expected = false

        let actual = event.send(to: sut)

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }
}
#endif
