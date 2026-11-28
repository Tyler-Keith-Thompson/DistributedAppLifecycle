#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

// Other tests call the same fixtures, so each test calls only the handlers its own call added
// (`.last`) rather than every one the fixtures kept. The tests run on the main actor one call at a
// time, so the last handler a listener kept is the one this test's call gave it.

@Suite("ListenerFamily: forwarding methods that take a completion handler")
@MainActor
struct ApplicationCompletionForwardingTests {
    @Test("The system's fetch handler is called once, only after the app and both listeners call theirs")
    func fetchCalledOnceAfterEveryone() throws {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        var actual: [UIBackgroundFetchResult] = []
        let expectedBeforeListeners: [UIBackgroundFetchResult] = []
        let expectedAfterFirst: [UIBackgroundFetchResult] = []
        let expected: [UIBackgroundFetchResult] = [.noData]

        sut.application(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { actual.append($0) }) { completionHandler in
            completionHandler(.noData)
        }
        #expect(actual == expectedBeforeListeners)
        let first = try #require(CompletingListener.fetchHandlers.last)
        let second = try #require(OtherCompletingListener.fetchHandlers.last)
        first(.noData)
        #expect(actual == expectedAfterFirst)
        second(.noData)
        first(.newData)
        second(.newData)

        #expect(actual == expected)
    }

    @Test("A listener that reports new data and another that reports no data give new data")
    func newDataOverNoData() throws {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        var actual: [UIBackgroundFetchResult] = []
        let expected: [UIBackgroundFetchResult] = [.newData]

        sut.application(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { actual.append($0) }) { completionHandler in
            completionHandler(.noData)
        }
        let firstHandler = try #require(CompletingListener.fetchHandlers.last)
        firstHandler(.newData)
        let secondHandler = try #require(OtherCompletingListener.fetchHandlers.last)
        secondHandler(.noData)

        #expect(actual == expected)
    }

    @Test(
        "The fetch result is the strongest reported: new data over a failure over no data",
        arguments: [UIBackgroundFetchResult.newData, .failed, .noData], [[UIBackgroundFetchResult.newData, .newData], [.newData, .failed], [.newData, .noData], [.failed, .newData], [.failed, .failed], [.failed, .noData], [.noData, .newData], [.noData, .failed], [.noData, .noData]]
    )
    func strongestFetchResult(app: UIBackgroundFetchResult, listenerResults: [UIBackgroundFetchResult]) throws {
        // The reference: each result's rank, highest first, as a lookup rather than a comparison.
        let rank: [UIBackgroundFetchResult: Int] = [.newData: 2, .failed: 1, .noData: 0]
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        var actual: [UIBackgroundFetchResult] = []
        let expected = [([app] + listenerResults).max { rank[$0, default: 0] < rank[$1, default: 0] }]

        sut.application(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { actual.append($0) }) { completionHandler in
            completionHandler(app)
        }
        let firstHandler = try #require(CompletingListener.fetchHandlers.last)
        firstHandler(listenerResults[0])
        let secondHandler = try #require(OtherCompletingListener.fetchHandlers.last)
        secondHandler(listenerResults[1])

        #expect(actual == expected)
    }

    @Test("Listeners that don't implement the fetch method count as reporting no data, so the app's result is the system's", arguments: [UIBackgroundFetchResult.newData, .failed, .noData])
    func fetchWithoutListeners(app: UIBackgroundFetchResult) {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        var actual: [UIBackgroundFetchResult] = []
        let expected = [app]

        sut.application(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { actual.append($0) }) { completionHandler in
            completionHandler(app)
        }

        #expect(actual == expected)
    }

    @Test("The system's fetch handler isn't called while the app hasn't called its own")
    func fetchWaitsForApp() throws {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        var appHandler: ((UIBackgroundFetchResult) -> Void)?
        var actual: [UIBackgroundFetchResult] = []
        let expectedBeforeApp: [UIBackgroundFetchResult] = []
        let expected: [UIBackgroundFetchResult] = [.failed]

        sut.application(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { actual.append($0) }) { completionHandler in
            appHandler = completionHandler
        }
        let firstHandler = try #require(CompletingListener.fetchHandlers.last)
        firstHandler(.noData)
        let secondHandler = try #require(OtherCompletingListener.fetchHandlers.last)
        secondHandler(.noData)
        #expect(actual == expectedBeforeApp)
        let requiredAppHandler = try #require(appHandler)
        requiredAppHandler(.failed)

        #expect(actual == expected)
    }

    @Test("The system's background session handler is called once, only after the app and both listeners call theirs")
    func sessionCalledOnceAfterEveryone() throws {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        var actual = 0
        let expectedBeforeListeners = 0
        let expectedAfterFirst = 0
        let expected = 1

        sut.application(UIApplication.shared, handleEventsForBackgroundURLSession: "fixture", completionHandler: { actual += 1 }) { completionHandler in
            completionHandler()
        }
        #expect(actual == expectedBeforeListeners)
        let first = try #require(CompletingListener.sessionHandlers.last)
        let second = try #require(OtherCompletingListener.sessionHandlers.last)
        first()
        #expect(actual == expectedAfterFirst)
        second()
        first()
        second()

        #expect(actual == expected)
    }

    @Test("Listeners that don't implement the background session method count as done")
    func sessionWithoutListeners() {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        var actual = 0
        let expected = 1

        sut.application(UIApplication.shared, handleEventsForBackgroundURLSession: "fixture", completionHandler: { actual += 1 }) { completionHandler in
            completionHandler()
        }

        #expect(actual == expected)
    }

    // tvOS has no home screen quick actions: UIApplicationShortcutItem is unavailable there.
    #if !os(tvOS)
    @Test(
        "The system's quick action handler is called once, after everyone, with true if any of them succeeded",
        arguments: [true, false], [[true, true], [true, false], [false, true], [false, false]]
    )
    func shortcutAnyTrue(app: Bool, listenerResults: [Bool]) throws {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let shortcut = UIApplicationShortcutItem(type: "fixture", localizedTitle: "Fixture")
        var actual: [Bool] = []
        let expectedAfterFirst: [Bool] = []
        let expected = [app || listenerResults.contains(true)]

        sut.application(UIApplication.shared, performActionFor: shortcut, completionHandler: { actual.append($0) }) { completionHandler in
            completionHandler(app)
        }
        let firstHandler = try #require(CompletingListener.shortcutHandlers.last)
        firstHandler(listenerResults[0])
        #expect(actual == expectedAfterFirst)
        let secondHandler = try #require(OtherCompletingListener.shortcutHandlers.last)
        secondHandler(listenerResults[1])

        #expect(actual == expected)
    }

    @Test("Listeners that don't implement the quick action method count as failing, so the app's result is the system's", arguments: [true, false])
    func shortcutWithoutListeners(app: Bool) {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        let shortcut = UIApplicationShortcutItem(type: "fixture", localizedTitle: "Fixture")
        var actual: [Bool] = []
        let expected = [app]

        sut.application(UIApplication.shared, performActionFor: shortcut, completionHandler: { actual.append($0) }) { completionHandler in
            completionHandler(app)
        }

        #expect(actual == expected)
    }
    #endif
}

@Suite("@DistributeAppDelegates: forwarding methods that take a completion handler at run time")
@MainActor
struct DistributeAppDelegatesCompletionTests {
    // The listener these reach is recorded under the production kind and calls its handlers at
    // once with the weakest result, so the system's result is the app's; each test reads only the
    // log entries the fixtures write.

    @Test("A declared fetch method runs the app's body, then the listener's, and the system's handler gets the app's result once both are done", arguments: [UIBackgroundFetchResult.newData, .failed, .noData])
    func declaredFetch(app: UIBackgroundFetchResult) {
        let sut: any UIApplicationDelegate = CompletingFixtureAppDelegate(fetchResult: app)
        LifecycleLog.events = []
        var actual: [UIBackgroundFetchResult] = []
        let expectedEvents = ["app: fetch", "listener: fetch"]
        let expected = [app]

        sut.application?(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { actual.append($0) })

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }

    @Test("A declared background session method runs the app's body, then the listener's, and calls the system's handler once")
    func declaredSession() {
        let sut: any UIApplicationDelegate = CompletingFixtureAppDelegate(fetchResult: .noData)
        LifecycleLog.events = []
        var actual = 0
        let expectedEvents = ["app: session", "listener: session"]
        let expected = 1

        sut.application?(UIApplication.shared, handleEventsForBackgroundURLSession: "fixture", completionHandler: { actual += 1 })

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }

    // tvOS has no home screen quick actions: UIApplicationShortcutItem is unavailable there.
    #if !os(tvOS)
    @Test("A declared quick action method runs the app's body, then the listener's, and the system's handler gets the app's result")
    func declaredShortcut() {
        let sut: any UIApplicationDelegate = CompletingFixtureAppDelegate(fetchResult: .noData)
        LifecycleLog.events = []
        var actual: [Bool] = []
        let expectedEvents = ["app: shortcut", "listener: shortcut"]
        let expected = [true]

        sut.application?(UIApplication.shared, performActionFor: UIApplicationShortcutItem(type: "fixture", localizedTitle: "Fixture"), completionHandler: { actual.append($0) })

        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual == expected)
    }

    @Test("A delegate that doesn't declare the quick action method isn't given one")
    func undeclaredShortcutNotAdded() {
        let sut: any UIApplicationDelegate = EmptyFixtureAppDelegate()
        LifecycleLog.events = []
        let expectedEvents: [String] = []

        let shortcut: Void? = sut.application?(UIApplication.shared, performActionFor: UIApplicationShortcutItem(type: "fixture", localizedTitle: "Fixture"), completionHandler: { _ in })

        #expect(shortcut == nil)
        #expect(LifecycleLog.events == expectedEvents)
    }
    #endif

    @Test("A delegate that doesn't declare a fetch or background session method isn't given one")
    func undeclaredNotAdded() {
        let sut: any UIApplicationDelegate = EmptyFixtureAppDelegate()
        LifecycleLog.events = []
        let expectedEvents: [String] = []

        let fetch: Void? = sut.application?(UIApplication.shared, didReceiveRemoteNotification: [:], fetchCompletionHandler: { _ in })
        let session: Void? = sut.application?(UIApplication.shared, handleEventsForBackgroundURLSession: "fixture", completionHandler: {})

        #expect(fetch == nil)
        #expect(session == nil)
        #expect(LifecycleLog.events == expectedEvents)
    }
}
#endif
