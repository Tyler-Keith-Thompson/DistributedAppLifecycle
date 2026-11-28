#if os(watchOS)
import LifecycleListeners
import Testing
import WatchKit

@Suite("@DistributedAppDelegate: the recorded WatchKit listener at run time")
@MainActor
struct DistributedWatchKitDelegateMacroTests {
    // The macro records under the production kind, which other modules' listeners may share, so
    // these tests check that the set contains the fixtures rather than pinning the whole set.

    @Test("Classes marked @DistributedAppDelegate are among the program's application delegates")
    func markedClassesAreFound() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let expected: Set = [ObjectIdentifier(LoggingWatchKitListener.self), ObjectIdentifier(CountingWatchKitListener.self)]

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

        let first = sut.listeners.filter { $0 is LoggingWatchKitListener }
        let second = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.listeners
            .filter { $0 is LoggingWatchKitListener }

        #expect(first.count == expectedCount)
        #expect(Set(first.map(ObjectIdentifier.init)) == Set(second.map(ObjectIdentifier.init)))
        #expect(LoggingWatchKitListener.initializations == expectedInitializations)
    }

    @Test("A hand-recorded listener under a test kind isn't among the production application delegates")
    func testKindsStayApart() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates

        let actual = sut.listeners.contains { $0 is FirstWatchKitNoticeListener }

        #expect(!actual)
    }

    @Test("The production family reads the watchOS kind, \"dwkd\"")
    func productionKind() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let expected: UInt32 = 0x6477_6B64  // "dwkd"

        let actual = sut.kind.rawValue

        #expect(actual == expected)
    }
}
#endif
