// Each test reads a kind no other test reads, so its first forwarding is the first read of that
// family in the process, and the creation-order log holds only what the test caused. The order of
// two listeners is the linker's, so each step's entries are compared as a set.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

@Suite("ListenerFamily: when application delegate listeners are created")
@MainActor
struct ApplicationDelegateCreationOrderTests {
    @Test("Every listener is created before any listener gets the first event, and a later event creates none")
    func everyListenerCreatedBeforeTheFirstEvent() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6169))  // "dtai"
        let expectedCreations: Set<String> = ["init FirstCreationOrderListener", "init SecondCreationOrderListener"]
        let expectedFirstEvents: Set<String> = ["willFinishLaunching FirstCreationOrderListener", "willFinishLaunching SecondCreationOrderListener"]
        let expectedSecondEvents: Set<String> = ["didFinishLaunching FirstCreationOrderListener", "didFinishLaunching SecondCreationOrderListener"]
        let expectedCountAfterFirstEvent = 4
        let expectedCountAfterSecondEvent = 6

        _ = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil, appAnswer: true)
        let afterFirstEvent = CreationOrderLog.entries
        _ = sut.application(UIApplication.shared, didFinishLaunchingWithOptions: nil, appAnswer: true)
        let actual = CreationOrderLog.entries

        #expect(Set(afterFirstEvent.prefix(2)) == expectedCreations)
        #expect(Set(afterFirstEvent.dropFirst(2)) == expectedFirstEvents)
        #expect(afterFirstEvent.count == expectedCountAfterFirstEvent)
        #expect(Set(actual.dropFirst(expectedCountAfterFirstEvent)) == expectedSecondEvents)
        #expect(actual.count == expectedCountAfterSecondEvent)
    }
}
#elseif os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import WatchKit

@Suite("ListenerFamily: when application delegate listeners are created")
@MainActor
struct ApplicationDelegateCreationOrderTests {
    @Test("Every listener is created before any listener gets the first event, and a later event creates none")
    func everyListenerCreatedBeforeTheFirstEvent() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7769))  // "dtwi"
        let expectedCreations: Set<String> = ["init FirstCreationOrderListener", "init SecondCreationOrderListener"]
        let expectedFirstEvents: Set<String> = ["didFinishLaunching FirstCreationOrderListener", "didFinishLaunching SecondCreationOrderListener"]
        let expectedSecondEvents: Set<String> = ["didBecomeActive FirstCreationOrderListener", "didBecomeActive SecondCreationOrderListener"]
        let expectedCountAfterFirstEvent = 4
        let expectedCountAfterSecondEvent = 6

        sut.applicationDidFinishLaunching()
        let afterFirstEvent = CreationOrderLog.entries
        sut.applicationDidBecomeActive()
        let actual = CreationOrderLog.entries

        #expect(Set(afterFirstEvent.prefix(2)) == expectedCreations)
        #expect(Set(afterFirstEvent.dropFirst(2)) == expectedFirstEvents)
        #expect(afterFirstEvent.count == expectedCountAfterFirstEvent)
        #expect(Set(actual.dropFirst(expectedCountAfterFirstEvent)) == expectedSecondEvents)
        #expect(actual.count == expectedCountAfterSecondEvent)
    }
}
#elseif canImport(AppKit)
import AppKit
import LifecycleListeners
import LinkerSetsRuntime
import Testing

@Suite("ListenerFamily: when application delegate listeners are created")
@MainActor
struct ApplicationDelegateCreationOrderTests {
    @Test("Every listener is created before any listener gets the first event, and a later event creates none")
    func everyListenerCreatedBeforeTheFirstEvent() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_6D69))  // "dtmi"
        let expectedCreations: Set<String> = ["init FirstCreationOrderListener", "init SecondCreationOrderListener"]
        let expectedFirstEvents: Set<String> = ["willFinishLaunching FirstCreationOrderListener", "willFinishLaunching SecondCreationOrderListener"]
        let expectedSecondEvents: Set<String> = ["didFinishLaunching FirstCreationOrderListener", "didFinishLaunching SecondCreationOrderListener"]
        let expectedCountAfterFirstEvent = 4
        let expectedCountAfterSecondEvent = 6

        sut.applicationWillFinishLaunching(Notification(name: NSApplication.willFinishLaunchingNotification))
        let afterFirstEvent = CreationOrderLog.entries
        sut.applicationDidFinishLaunching(Notification(name: NSApplication.didFinishLaunchingNotification))
        let actual = CreationOrderLog.entries

        #expect(Set(afterFirstEvent.prefix(2)) == expectedCreations)
        #expect(Set(afterFirstEvent.dropFirst(2)) == expectedFirstEvents)
        #expect(afterFirstEvent.count == expectedCountAfterFirstEvent)
        #expect(Set(actual.dropFirst(expectedCountAfterFirstEvent)) == expectedSecondEvents)
        #expect(actual.count == expectedCountAfterSecondEvent)
    }
}
#endif
