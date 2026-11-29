#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

// The listeners under "dtaw" read their results from the payload, one under "handler" and one
// under "async", so a test gives each its own without depending on the order they're called in.

@Suite("ListenerFamily: forwarding the async spellings of methods that take a completion handler", .timeLimit(.minutes(1)))
@MainActor
struct ApplicationAsyncForwardingTests {
    @Test(
        "The async fetch result is the strongest the app and both listeners report: new data over a failure over no data",
        arguments: [UIBackgroundFetchResult.newData, .failed, .noData], [[UIBackgroundFetchResult.newData, .newData], [.newData, .failed], [.newData, .noData], [.failed, .newData], [.failed, .failed], [.failed, .noData], [.noData, .newData], [.noData, .failed], [.noData, .noData]]
    )
    func strongestFetchResult(app: UIBackgroundFetchResult, listenerResults: [UIBackgroundFetchResult]) async {
        // The reference: each result's rank, highest first, as a lookup rather than a comparison.
        let rank: [UIBackgroundFetchResult: Int] = [.newData: 2, .failed: 1, .noData: 0]
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6177))  // "dtaw"
        let payload: [AnyHashable: Any] = ["handler": listenerResults[0].rawValue, "async": listenerResults[1].rawValue]
        let expected = ([app] + listenerResults).max { rank[$0, default: 0] < rank[$1, default: 0] }

        let actual = await sut.application(UIApplication.shared, didReceiveRemoteNotification: payload) {
            await Task.yield()
            return app
        }

        #expect(actual == expected)
    }

    @Test("The async background session forwarding awaits the app's body, then returns once both listeners are done")
    func sessionAwaitsEveryone() async {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6177))  // "dtaw"
        let identifier = "sessionAwaitsEveryone"
        HandlerAwaitedListener.sessions[identifier] = []
        let expectedFirst = "app"
        let expected = ["app", "async listener", "handler listener"]

        await sut.application(UIApplication.shared, handleEventsForBackgroundURLSession: identifier) {
            await Task.yield()
            HandlerAwaitedListener.sessions[identifier, default: []].append("app")
        }
        let actual = HandlerAwaitedListener.sessions[identifier, default: []]

        #expect(actual.first == expectedFirst)
        #expect(actual.sorted() == expected)
    }

    @Test("Listeners that implement neither spelling leave the async background session forwarding to the app's body")
    func sessionWithoutListeners() async {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        var actual = 0
        let expected = 1

        await sut.application(UIApplication.shared, handleEventsForBackgroundURLSession: "fixture") {
            actual += 1
        }

        #expect(actual == expected)
    }

    // tvOS has no home screen quick actions: UIApplicationShortcutItem is unavailable there.
    #if !os(tvOS)
    @Test(
        "The async quick action answer is true if the app or either listener performed it",
        arguments: [true, false], [[true, true], [true, false], [false, true], [false, false]]
    )
    func shortcutAnyTrue(app: Bool, listenerResults: [Bool]) async {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6177))  // "dtaw"
        let shortcut = UIApplicationShortcutItem(
            type: "fixture",
            localizedTitle: "Fixture",
            localizedSubtitle: nil,
            icon: nil,
            userInfo: ["handler": listenerResults[0] as NSNumber, "async": listenerResults[1] as NSNumber]
        )
        let expected = app || listenerResults.contains(true)

        let actual = await sut.application(UIApplication.shared, performActionFor: shortcut) {
            await Task.yield()
            return app
        }

        #expect(actual == expected)
    }
    #endif

    @Test("Listeners that implement neither spelling leave the app's async fetch result as it is", arguments: [UIBackgroundFetchResult.newData, .failed, .noData])
    func fetchWithoutListeners(app: UIBackgroundFetchResult) async {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        let expected = app

        let actual = await sut.application(UIApplication.shared, didReceiveRemoteNotification: [:]) { app }

        #expect(actual == expected)
    }

    // tvOS has no home screen quick actions: UIApplicationShortcutItem is unavailable there.
    #if !os(tvOS)
    @Test("Listeners that implement neither spelling leave the app's async quick action answer as it is", arguments: [true, false])
    func shortcutWithoutListeners(app: Bool) async {
        // "dtad": listeners that implement no method at all.
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6164))
        let expected = app

        let actual = await sut.application(UIApplication.shared, performActionFor: UIApplicationShortcutItem(type: "fixture", localizedTitle: "Fixture")) { app }

        #expect(actual == expected)
    }
    #endif
}

@Suite("@DistributeAppDelegates: forwarding the async spellings at run time", .timeLimit(.minutes(1)))
@MainActor
struct DistributeAppDelegatesAsyncTests {
    // The listener these reach is recorded under the production kind and reports the result under
    // the payload's "listener" key, so the answer shows both the app's body and the listener ran.
    // Each calls the delegate as UIKit does, through the selector that takes a completion handler.
    // Not the async requirement itself: calling it (`await (delegate as any UIApplicationDelegate)
    // .application?(app, didReceiveRemoteNotification: payload)`) trips SILGen's isLegalSILType
    // assertion in Swift 6.4.2 (DAL-22). Switch once a release compiles it.

    @Test(
        "A declared async fetch method awaits the app's body and returns the strongest of its result and the listener's",
        arguments: [UIBackgroundFetchResult.newData, .failed, .noData], [UIBackgroundFetchResult.newData, .failed, .noData]
    )
    func declaredFetch(app: UIBackgroundFetchResult, listener: UIBackgroundFetchResult) async {
        // The reference: each result's rank, highest first, as a lookup rather than a comparison.
        let rank: [UIBackgroundFetchResult: Int] = [.newData: 2, .failed: 1, .noData: 0]
        let fixture = AwaitingFixtureAppDelegate(fetchResult: app, performs: false)
        let sut: any UIApplicationDelegate = fixture
        let expectedEvents = ["app: fetch"]
        let expected = [app, listener].max { rank[$0, default: 0] < rank[$1, default: 0] }

        let actual = await withCheckedContinuation { continuation in
            sut.application?(UIApplication.shared, didReceiveRemoteNotification: ["listener": listener.rawValue], fetchCompletionHandler: { continuation.resume(returning: $0) })
        }

        #expect(fixture.events == expectedEvents)
        #expect(actual == expected)
    }

    @Test("A declared async background session method awaits the app's body and returns")
    func declaredSession() async {
        let fixture = AwaitingFixtureAppDelegate(fetchResult: .noData, performs: false)
        let sut: any UIApplicationDelegate = fixture
        let expectedEvents = ["app: session"]

        await withCheckedContinuation { continuation in
            sut.application?(UIApplication.shared, handleEventsForBackgroundURLSession: "fixture", completionHandler: { continuation.resume() })
        }
        let actual = fixture.events

        #expect(actual == expectedEvents)
    }

    // tvOS has no home screen quick actions: UIApplicationShortcutItem is unavailable there.
    #if !os(tvOS)
    @Test("A declared async quick action method awaits the app's body and returns true if it or the listener performed the action", arguments: [true, false], [true, false])
    func declaredShortcut(app: Bool, listener: Bool) async {
        let fixture = AwaitingFixtureAppDelegate(fetchResult: .noData, performs: app)
        let sut: any UIApplicationDelegate = fixture
        let shortcut = UIApplicationShortcutItem(type: "fixture", localizedTitle: "Fixture", localizedSubtitle: nil, icon: nil, userInfo: ["listener": listener as NSNumber])
        let expectedEvents = ["app: shortcut"]
        let expected = app || listener

        let actual = await withCheckedContinuation { continuation in
            sut.application?(UIApplication.shared, performActionFor: shortcut, completionHandler: { continuation.resume(returning: $0) })
        }

        #expect(fixture.events == expectedEvents)
        #expect(actual == expected)
    }
    #endif
}
#endif
