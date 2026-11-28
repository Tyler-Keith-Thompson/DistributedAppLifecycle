#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import Testing
import UIKit

@Suite("@DistributedAppDelegate: the recorded listener at run time")
@MainActor
struct DistributedAppDelegateMacroTests {
    // The macro records under the production kind, which other modules' listeners may share, so
    // these tests check that the set contains the fixture rather than pinning the whole set.

    @Test("A class marked @DistributedAppDelegate is among the program's application delegates")
    func markedClassIsFound() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let expected = ObjectIdentifier(MarkedFixtureApplicationDelegate.self)

        let actual = Set(sut.listeners.map { ObjectIdentifier(type(of: $0)) })

        #expect(actual.contains(expected))
    }

    @Test("A class marked @DistributedAppDelegate is created once, however often the family is read")
    func markedClassIsCreatedOnce() {
        // Another test may read the family first; the listener is created once either way, so the
        // count is exactly one after any number of reads.
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let expectedCount = 1
        let expectedInitializations = 1

        let first = sut.listeners.filter { $0 is MarkedFixtureApplicationDelegate }
        let second = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.listeners
            .filter { $0 is MarkedFixtureApplicationDelegate }

        #expect(first.count == expectedCount)
        #expect(Set(first.map(ObjectIdentifier.init)) == Set(second.map(ObjectIdentifier.init)))
        #expect(MarkedFixtureApplicationDelegate.initializations == expectedInitializations)
    }
}
#endif
