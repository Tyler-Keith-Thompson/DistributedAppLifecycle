#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners
import Testing

@Suite("@DistributedAppDelegate: the recorded AppKit listener at run time")
@MainActor
struct DistributedAppKitDelegateMacroTests {
    // The macro records under the production kind, which other modules' listeners may share, so
    // these tests check that the set contains the fixtures rather than pinning the whole set.

    @Test("Classes marked @DistributedAppDelegate are among the program's application delegates")
    func markedClassesAreFound() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let expected: Set = [ObjectIdentifier(LoggingAppKitListener.self), ObjectIdentifier(CountingAppKitListener.self)]

        let actual = Set(sut.listeners.map { ObjectIdentifier(type(of: $0)) })

        #expect(actual.isSuperset(of: expected))
    }

    @Test("A class marked @DistributedAppDelegate is created once, however often the family is read")
    func markedClassIsCreatedOnce() {
        // Another test may read the family first; the listener is created once either way, so the
        // count is exactly one after any number of reads.
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let expectedCount = 1
        let expectedInitializations = 1

        let first = sut.listeners.filter { $0 is LoggingAppKitListener }
        let second = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.listeners
            .filter { $0 is LoggingAppKitListener }

        #expect(first.count == expectedCount)
        #expect(Set(first.map(ObjectIdentifier.init)) == Set(second.map(ObjectIdentifier.init)))
        #expect(LoggingAppKitListener.initializations == expectedInitializations)
    }

    @Test("A hand-recorded listener under a test kind isn't among the production application delegates")
    func testKindsStayApart() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates

        let actual = sut.listeners.contains { $0 is FirstAppKitNoticeListener }

        #expect(!actual)
    }
}
#endif
