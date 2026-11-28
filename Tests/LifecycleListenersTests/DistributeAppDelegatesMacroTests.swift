#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import Testing
import UIKit

@Suite("@DistributeAppDelegates: forwarding launch at run time")
@MainActor
struct DistributeAppDelegatesMacroTests {
    // The listener these reach is recorded under the production kind, which other modules'
    // listeners may share, so each test reads only the log entries the fixtures write. Each test
    // is synchronous on the main actor, so no other test writes to the log while it runs.

    @Test("Calling the app delegate's will-finish-launching runs the app's body, then the listener's")
    func willFinishRunsAppThenListener() {
        let sut = LaunchingFixtureAppDelegate()
        LifecycleLog.events = []
        let expected = ["app: will finish", "listener: will finish"]

        let answer = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil)

        let actual = LifecycleLog.events
        #expect(actual == expected)
        #expect(answer)
    }

    @Test("Calling the app delegate's did-finish-launching runs the app's body, then the listener's")
    func didFinishRunsAppThenListener() {
        let sut = LaunchingFixtureAppDelegate()
        LifecycleLog.events = []
        let expected = ["app: did finish", "listener: did finish"]

        let answer = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil)

        let actual = LifecycleLog.events
        #expect(actual == expected)
        #expect(answer)
    }

    @Test("The app's false is the answer, and the listener still runs")
    func appRefusalIsTheAnswer() {
        let sut = LaunchingFixtureAppDelegate()
        sut.answer = false
        LifecycleLog.events = []
        let expectedEvents = ["app: will finish", "listener: will finish", "app: did finish", "listener: did finish"]

        let willFinish = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil)
        let didFinish = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil)

        let actual = LifecycleLog.events
        #expect(actual == expectedEvents)
        #expect(!willFinish)
        #expect(!didFinish)
    }

    @Test("An app delegate that declares neither launch method gets both, and they reach the listener once each")
    func synthesizedMethodsForward() {
        let sut = EmptyFixtureAppDelegate()
        LifecycleLog.events = []
        let expected = ["listener: will finish", "listener: did finish"]

        let willFinish = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil)
        let didFinish = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil)

        let actual = LifecycleLog.events
        #expect(actual == expected)
        #expect(willFinish)
        #expect(didFinish)
    }

    @Test("The added launch methods are the ones the system calls through UIApplicationDelegate")
    func synthesizedMethodsWitnessTheProtocol() {
        let sut: any UIApplicationDelegate = EmptyFixtureAppDelegate()
        LifecycleLog.events = []
        let expected = ["listener: will finish"]

        let answer = sut.application?(UIApplication.shared, willFinishLaunchingWithOptions: nil)

        let actual = LifecycleLog.events
        #expect(actual == expected)
        #expect(answer == true)
    }
}
#endif
