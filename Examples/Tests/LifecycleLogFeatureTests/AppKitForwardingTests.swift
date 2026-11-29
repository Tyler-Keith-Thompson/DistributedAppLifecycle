#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import DistributedAppLifecycle
import LifecycleLogFeature
import Testing

// Every test shares the process's one log, so each compares the events it adds, not the whole log.

@Suite("The app's delegate forwards AppKit events to the feature module's log")
@MainActor
struct AppKitForwardingTests {
    @Test("An event the app's delegate receives is the log's next event, from the application listener")
    func forwardedEventIsLogged() throws {
        let log = try #require(ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.lifecycleLog)
        let sut = FixtureAppDelegate()
        let notification = Notification(name: NSApplication.didHideNotification)
        let first = log.events.count
        let expected = [LifecycleEvent(id: first, listener: .application, method: "applicationDidHide(_:)")]

        sut.applicationDidHide(notification)

        let actual = Array(log.events.dropFirst(first))
        #expect(actual == expected)
    }

    @Test("Events reach the log in the order the app's delegate receives them")
    func forwardedEventsKeepTheirOrder() throws {
        let log = try #require(ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.lifecycleLog)
        let sut = FixtureAppDelegate()
        let notification = Notification(name: NSApplication.willFinishLaunchingNotification)
        let first = log.events.count
        let expected = [
            LifecycleEvent(id: first, listener: .application, method: "applicationWillFinishLaunching(_:)"),
            LifecycleEvent(id: first + 1, listener: .application, method: "applicationDidFinishLaunching(_:)"),
            LifecycleEvent(id: first + 2, listener: .application, method: "applicationWillTerminate(_:)"),
        ]

        sut.applicationWillFinishLaunching(notification)
        sut.applicationDidFinishLaunching(notification)
        sut.applicationWillTerminate(notification)

        let actual = Array(log.events.dropFirst(first))
        #expect(actual == expected)
    }
}
#endif
