// Property tests against a naive reference: a model that reads each kind's records straight from
// LinkerSets and remembers the first instances each family handed out.

import DistributedAppLifecycleTestSupport
import LifecycleListeners
import LinkerSetsRuntime
import PropertyBased
import Testing

@Suite("ListenerFamily: properties", .timeLimit(.minutes(1)))
@MainActor
struct ListenerFamilyPropertyTests {
    @Test("Any sequence of reads across families gives each family the recorded types, as the same instances every time", .tags(.randomized))
    func readsMatchTheReference() async {
        let kinds: [LinkerSetKind] = [
            LinkerSetKind(rawValue: 0x6474_6C31),  // "dtl1"
            LinkerSetKind(rawValue: 0x6474_6C32),  // "dtl2"
            LinkerSetKind(rawValue: 0x6474_6C65),  // "dtle"
        ]
        let reads = Gen.int(in: 0 ..< kinds.count).array(of: 1 ... 30)
        // The first read of each family, in any order, is the reference every later read must match.
        let firstInstances = kinds.map { kind in
            ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
                .listeners.map(ObjectIdentifier.init).sorted()
        }
        let expectedInitializations = 1

        await propertyCheck(count: 200, input: reads) { reads in
            for index in reads {
                let kind = kinds[index]
                let sut = ListenerFamily<any FixtureListener>(kind: kind, reading: (any FixtureListener.Type).self) { $0.init() }
                let expectedTypes = LinkerSet<any FixtureListener.Type>(kind: kind).values.map(ObjectIdentifier.init).sorted()

                let actual = sut.listeners

                let actualInstances = actual.map(ObjectIdentifier.init).sorted()
                #expect(actual.map { ObjectIdentifier(type(of: $0)) }.sorted() == expectedTypes)
                #expect(actualInstances == firstInstances[index])
                #expect(FirstFixtureListener.initializations == expectedInitializations)
                #expect(SecondFixtureListener.initializations == expectedInitializations)
                #expect(ThirdFixtureListener.initializations == expectedInitializations)
            }
        }
    }
}
