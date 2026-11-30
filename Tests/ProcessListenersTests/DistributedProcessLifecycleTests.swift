import LifecycleKinds
import LinkerSetsRuntime
import ProcessListeners
import ServiceLifecycleTestKit
import Synchronization
import Testing

// Every lifecycle here traps no signals: a signal sent to the test runner would reach every test
// running at once. ProcessSignalTests sends them to a process of their own.

@Suite("DistributedProcessLifecycle", .timeLimit(.minutes(1)))
struct DistributedProcessLifecycleTests {
    @Test("A listener hears start, the group's graceful shutdown and exit, once each and in that order")
    func gracefulShutdownInOrder() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [])  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop gracefulShutdown", "exit"]

        await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("start")
                trigger.triggerGracefulShutdown()
                await run
            }
        }

        let actual = log.entries
        #expect(actual == expected)
    }

    @Test("A cancelled run is a stop request: the listener hears cancellation, then exit")
    func cancellationIsAStopRequest() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [])  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop cancellation", "exit"]

        let run = Task {
            await ProcessEventLog.$current.withValue(log) { await sut.run() }
        }
        await log.awaitEntry("start")
        run.cancel()
        await run.value

        let actual = log.entries
        #expect(actual == expected)
    }

    @Test("A run cancelled before it starts still tells the listener start, cancellation and exit")
    func cancelledBeforeStarting() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [])  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop cancellation", "exit"]

        await withTaskGroup(of: Void.self) { group in
            group.cancelAll()
            group.addTask {
                await ProcessEventLog.$current.withValue(log) { await sut.run() }
            }
        }

        let actual = log.entries
        #expect(actual == expected)
    }

    @Test(
        "A stop request completes once, after both listeners have finished it, whichever finishes last",
        arguments: [["first", "second"], ["second", "first"]]
    )
    func stopCompletesAfterBothListeners(releaseOrder: [String]) async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7032), stopSignals: [])  // "dtp2"
        let log = ProcessEventLog()
        let expectedStarts: Set = ["first start", "second start"]
        let expectedStops: Set = ["first stop gracefulShutdown", "second stop gracefulShutdown"]
        let expectedStopped = releaseOrder.map { "\($0) stopped" }
        let expectedExits: Set = ["first exit", "second exit"]
        let expectedCount = 8

        let afterEarlier = await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("first start")
                await log.awaitEntry("second start")
                trigger.triggerGracefulShutdown()
                log.release(releaseOrder[0])
                await log.awaitEntry("\(releaseOrder[0]) stopped")
                let afterEarlier = log.entries
                log.release(releaseOrder[1])
                await run
                return afterEarlier
            }
        }

        let actual = log.entries
        #expect(!afterEarlier.contains { $0.hasSuffix(" exit") })
        #expect(Set(actual.prefix(2)) == expectedStarts)
        #expect(Set(actual.filter { $0.contains(" stop ") }) == expectedStops)
        #expect(actual.filter { $0.hasSuffix(" stopped") } == expectedStopped)
        #expect(Set(actual.suffix(2)) == expectedExits)
        #expect(actual.count == expectedCount)
    }

    @Test("The events after the start go back to no record already read, and create no listener again")
    func laterEventsReadNoRecordAgain() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7072), stopSignals: [])  // "dtpr"
        let log = ProcessEventLog()
        let expected = ["counted init", "counted start", "counted stop gracefulShutdown", "counted exit"]

        let readsAtStart = await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("counted start")
                let reads = countedProcessRecordReads.load(ordering: .relaxed)
                trigger.triggerGracefulShutdown()
                await run
                return reads
            }
        }

        let actual = log.entries
        #expect(actual == expected)
        #expect(countedProcessRecordReads.load(ordering: .relaxed) == readsAtStart)
    }

    @Test("Every listener's init() runs before any listener hears the start, a main-actor or async one too")
    func everyInitBeforeAnyEvent() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7069), stopSignals: [])  // "dtpi"
        let log = ProcessEventLog()
        let expectedInits: Set = ["first init", "second init", "third init"]
        let expectedStarts: Set = ["first start", "second start", "third start"]
        let expectedCount = 12

        await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("first start")
                await log.awaitEntry("second start")
                await log.awaitEntry("third start")
                trigger.triggerGracefulShutdown()
                await run
            }
        }

        let actual = log.entries
        #expect(Set(actual.prefix(3)) == expectedInits)
        #expect(Set(actual.dropFirst(3).prefix(3)) == expectedStarts)
        #expect(actual.count == expectedCount)
    }

    @Test("A listener that implements no method hears every event through the defaults, beside one that does")
    func emptyListenerUsesTheDefaults() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7064), stopSignals: [])  // "dtpd"
        let log = ProcessEventLog()
        let expected = ["start", "stop gracefulShutdown", "exit"]

        await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("start")
                trigger.triggerGracefulShutdown()
                await run
            }
        }

        let actual = log.entries
        #expect(actual == expected)
    }

    @Test("A kind with no records runs until the graceful shutdown and returns")
    func noListeners() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7065), stopSignals: [])  // "dtpe"
        let log = ProcessEventLog()

        await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                trigger.triggerGracefulShutdown()
                await sut.run()
            }
        }

        let actual = log.entries
        #expect(actual.isEmpty)
    }

    @Test("A graceful shutdown already under way when the run starts is its stop request")
    func gracefulShutdownBeforeTheRun() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [])  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop gracefulShutdown", "exit"]

        await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                trigger.triggerGracefulShutdown()
                await sut.run()
            }
        }

        let actual = log.entries
        #expect(actual == expected)
    }

    @Test("Every type marked @DistributedProcessDelegate is recorded under the production kind, dprc")
    func markedTypesAreRecorded() {
        let sut = LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.processDelegate))
        let expected: Set = [
            ObjectIdentifier(MarkedProcessListener.self),
            ObjectIdentifier(MarkedProcessActorListener.self),
            ObjectIdentifier(MarkedProcessClassListener.self),
        ]

        let actual = Set(sut.values.map(ObjectIdentifier.init))

        // isSuperset: the production kind's set holds whatever else this program links.
        #expect(actual.isSuperset(of: expected))
    }

    @Test("listenerTypes holds every type marked @DistributedProcessDelegate in the program, and no test kind's")
    func listenerTypesHoldsTheMarkedTypes() {
        let expected: Set = [
            ObjectIdentifier(MarkedProcessListener.self),
            ObjectIdentifier(MarkedProcessActorListener.self),
            ObjectIdentifier(MarkedProcessClassListener.self),
        ]
        let unexpected = ObjectIdentifier(RecordingProcessListener.self)

        let actual = Set(DistributedProcessLifecycle.listenerTypes.map(ObjectIdentifier.init))

        // isSuperset: the production kind's set holds whatever else this program links.
        #expect(actual.isSuperset(of: expected))
        #expect(!actual.contains(unexpected))
    }
}
