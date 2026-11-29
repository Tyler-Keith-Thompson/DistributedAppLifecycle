// Property tests against a naive reference: a model in which every listener starts, then each
// finishes the stop request when the test releases it, and only then does any hear the exit.

import DistributedAppLifecycleTestSupport
import LinkerSetsRuntime
import ProcessListeners
import PropertyBased
import ServiceLifecycleTestKit
import Testing

@Suite("DistributedProcessLifecycle: properties", .timeLimit(.minutes(1)))
struct DistributedProcessLifecyclePropertyTests {
    @Test("Whatever order three listeners finish the stop request in, every one starts first and every exit comes after the last", .tags(.randomized))
    func anyReleaseOrderMatchesTheReference() async {
        let names = ["first", "second", "third"]
        let releaseOrders = Gen.shuffled(names)

        await propertyCheck(count: 50, input: releaseOrders) { releaseOrder in
            let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7033), stopSignals: [])  // "dtp3"
            let log = ProcessEventLog()
            let expectedStarts = Set(names.map { "\($0) start" })
            let expectedStops = Set(names.map { "\($0) stop gracefulShutdown" })
            let expectedStopped = releaseOrder.map { "\($0) stopped" }
            let expectedExits = Set(names.map { "\($0) exit" })

            await testGracefulShutdown { trigger in
                await ProcessEventLog.$current.withValue(log) {
                    async let run: Void = sut.run()
                    for name in names { await log.awaitEntry("\(name) start") }
                    trigger.triggerGracefulShutdown()
                    for name in releaseOrder {
                        log.release(name)
                        await log.awaitEntry("\(name) stopped")
                    }
                    await run
                }
            }

            let actual = log.entries
            #expect(Set(actual.prefix(names.count)) == expectedStarts)
            #expect(Set(actual.filter { $0.contains(" stop ") }) == expectedStops)
            #expect(actual.filter { $0.hasSuffix(" stopped") } == expectedStopped)
            #expect(Set(actual.suffix(names.count)) == expectedExits)
            #expect(actual.count == names.count * 4)
        }
    }
}
