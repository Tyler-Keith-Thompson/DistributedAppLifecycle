#if canImport(UIKit) && !os(watchOS)
import LifecycleKinds
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

@Suite("ListenerFamily: application delegates")
@MainActor
struct ApplicationDelegateListenersTests {
    @Test("The application delegates of a kind are every type recorded under it, in any order")
    func findsEveryRecordedDelegate() {
        let kind = LinkerSetKind(rawValue: 0x6474_6164)  // "dtad"
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: kind)
        let expected: Set<ObjectIdentifier> = [
            ObjectIdentifier(FirstFixtureApplicationDelegate.self),
            ObjectIdentifier(SecondFixtureApplicationDelegate.self),
        ]
        let expectedCount = 2

        let actual = sut.listeners

        #expect(actual.count == expectedCount)
        #expect(Set(actual.map { ObjectIdentifier(type(of: $0)) }) == expected)
    }

    @Test("Reading the application delegates twice returns the same instances, each created once")
    func createsEachDelegateOnce() {
        let kind = LinkerSetKind(rawValue: 0x6474_6164)  // "dtad"
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: kind)
        let expectedInitializations = 1

        let first = sut.listeners
        let second = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: kind).listeners

        #expect(Set(first.map(ObjectIdentifier.init)) == Set(second.map(ObjectIdentifier.init)))
        #expect(second.count == first.count)
        #expect(FirstFixtureApplicationDelegate.initializations == expectedInitializations)
        #expect(SecondFixtureApplicationDelegate.initializations == expectedInitializations)
    }

    @Test("The program's application delegates are those recorded under LifecycleKind.appDelegate")
    func productionKind() {
        let expected = LinkerSetKind(rawValue: LifecycleKind.appDelegate)
        let fixtures: Set<ObjectIdentifier> = [
            ObjectIdentifier(FirstFixtureApplicationDelegate.self),
            ObjectIdentifier(SecondFixtureApplicationDelegate.self),
        ]
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates

        let actual = sut.kind
        let found = Set(sut.listeners.map { ObjectIdentifier(type(of: $0)) })

        #expect(actual == expected)
        #expect(found.isDisjoint(with: fixtures))
    }
}
#endif
