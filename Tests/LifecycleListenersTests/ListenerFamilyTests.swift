import LifecycleListeners
import LinkerSetsRuntime
import Synchronization
import Testing

@Suite("ListenerFamily")
@MainActor
struct ListenerFamilyTests {
    @Test("A family finds every listener type recorded under its kind, in any order")
    func findsEveryRecordedType() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        let sut = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
        let expected: Set<ObjectIdentifier> = [ObjectIdentifier(FirstFixtureListener.self), ObjectIdentifier(SecondFixtureListener.self)]
        let expectedCount = 2

        let actual = sut.listeners

        #expect(actual.count == expectedCount)
        #expect(Set(actual.map { ObjectIdentifier(type(of: $0)) }) == expected)
    }

    @Test("Reading the listeners twice returns the same instances, each created once")
    func createsEachListenerOnce() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        let sut = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
        let expectedInitializations = 1

        let first = sut.listeners
        let second = sut.listeners

        #expect(Set(first.map(ObjectIdentifier.init)) == Set(second.map(ObjectIdentifier.init)))
        #expect(second.count == first.count)
        #expect(FirstFixtureListener.initializations == expectedInitializations)
        #expect(SecondFixtureListener.initializations == expectedInitializations)
    }

    @Test("A read after the first goes back to no record already read and creates no listener")
    func laterReadsReadNoRecordAgain() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C72)  // "dtlr"
        @MainActor final class Creations {
            var count = 0
        }
        let creations = Creations()
        let sut = ListenerFamily<String>(kind: kind, reading: String.self) { name in
            creations.count += 1
            return name
        }
        let expected = ["counted"]
        let expectedCreations = 1
        let first = sut.listeners
        let expectedReads = countedRecordReads.load(ordering: .relaxed)

        let actual = sut.listeners

        #expect(first == expected)
        #expect(actual == expected)
        #expect(countedRecordReads.load(ordering: .relaxed) == expectedReads)
        #expect(creations.count == expectedCreations)
    }

    @Test("A listener's init that reads its own family gets the listeners before it, and no listener is created twice")
    func readInsideAnInitCreatesNoneAgain() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C32)  // "dtl2"
        @MainActor final class NestedRead {
            var family: ListenerFamily<NestedRead>?
            var creations = 0
            var nested: [Int] = []
        }
        let state = NestedRead()
        let sut = ListenerFamily<NestedRead>(kind: kind, reading: (any FixtureListener.Type).self) { _ in
            state.creations += 1
            // Once, so a family that created the listeners again would not recurse for ever.
            if state.creations == 1, let family = state.family {
                state.nested.append(family.listeners.count)
            }
            return state
        }
        state.family = sut
        let expectedNested = [0]
        let expectedCreations = 1
        let expectedCount = 1

        let actual = sut.listeners

        #expect(state.nested == expectedNested)
        #expect(state.creations == expectedCreations)
        #expect(actual.count == expectedCount)
    }

    @Test("Two families of the same kind and types share their listeners")
    func equalFamiliesShareListeners() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        let first = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
        let sut = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
        let expected = Set(first.listeners.map(ObjectIdentifier.init))

        let actual = Set(sut.listeners.map(ObjectIdentifier.init))

        #expect(actual == expected)
    }

    @Test("A kind with one record gives a family of one listener")
    func oneRecord() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C32)  // "dtl2"
        let sut = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
        let expected = [ObjectIdentifier(ThirdFixtureListener.self)]
        let expectedInitializations = 1

        let actual = sut.listeners.map { ObjectIdentifier(type(of: $0)) }

        #expect(actual == expected)
        #expect(ThirdFixtureListener.initializations == expectedInitializations)
    }

    @Test("A kind with no records gives an empty family")
    func noRecords() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C65)  // "dtle"
        let sut = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }

        let actual = sut.listeners

        #expect(actual.isEmpty)
    }

    @Test("Families of different kinds keep their own listeners")
    func kindsKeepTheirOwnListeners() {
        let firstKind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        let secondKind = LinkerSetKind(rawValue: 0x6474_6C32)  // "dtl2"
        let first = ListenerFamily<any FixtureListener>(kind: firstKind, reading: (any FixtureListener.Type).self) { $0.init() }
        let sut = ListenerFamily<any FixtureListener>(kind: secondKind, reading: (any FixtureListener.Type).self) { $0.init() }
        let expected = [ObjectIdentifier(ThirdFixtureListener.self)]
        _ = first.listeners

        let actual = sut.listeners.map { ObjectIdentifier(type(of: $0)) }

        #expect(actual == expected)
    }

    @Test("A kind's records read as a type they don't store give an empty family, apart from the family that reads them as they are")
    func otherRecordTypeIsLeftOut() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        // Names rather than instances, so this test creates no fixture listener of its own.
        let recorded = ListenerFamily<String>(kind: kind, reading: (any FixtureListener.Type).self) { String(describing: $0) }
        let sut = ListenerFamily<String>(kind: kind, reading: (any UnrecordedFixtureListener.Type).self) { String(describing: $0) }
        let expectedRecorded: Set<String> = ["FirstFixtureListener", "SecondFixtureListener"]

        let recordedListeners = Set(recorded.listeners)
        let actual = sut.listeners

        #expect(actual.isEmpty)
        #expect(recordedListeners == expectedRecorded)
    }

    @Test("Reading a kind's records as a type they don't store creates none of the listeners of the family that reads them as they are again")
    func otherRecordTypeKeepsTheRecordedFamilysListeners() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        @MainActor final class Creations {
            var count = 0
        }
        let creations = Creations()
        let sut = ListenerFamily<String>(kind: kind, reading: (any FixtureListener.Type).self) { type in
            creations.count += 1
            return String(describing: type)
        }
        let other = ListenerFamily<String>(kind: kind, reading: (any UnrecordedFixtureListener.Type).self) { String(describing: $0) }
        let expectedListeners = Set(sut.listeners)
        // Another test's family of the same kind, record type and listener type may have created
        // them first, so the count to keep is the one after this family's first read.
        let expectedCreations = creations.count
        _ = other.listeners

        let actual = Set(sut.listeners)

        #expect(actual == expectedListeners)
        #expect(creations.count == expectedCreations)
    }

    @Test("Families of one kind and record type but different listener types keep their own listeners")
    func listenerTypesKeepTheirOwnListeners() {
        let kind = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        let instances = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
        let sut = ListenerFamily<String>(kind: kind, reading: (any FixtureListener.Type).self) { String(describing: $0) }
        let expectedNames: Set<String> = ["FirstFixtureListener", "SecondFixtureListener"]
        let expectedInstances = Set(instances.listeners.map(ObjectIdentifier.init))

        let actual = Set(sut.listeners)
        let instancesAfter = Set(instances.listeners.map(ObjectIdentifier.init))

        #expect(actual == expectedNames)
        #expect(instancesAfter == expectedInstances)
    }

    @Test("A family's kind is the one it was created with")
    func kind() {
        let expected = LinkerSetKind(rawValue: 0x6474_6C31)  // "dtl1"
        let sut = ListenerFamily<any FixtureListener>(kind: expected, reading: (any FixtureListener.Type).self) { $0.init() }

        let actual = sut.kind

        #expect(actual == expected)
    }
}
