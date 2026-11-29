#if os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import WatchKit

// Each test makes tasks of its own, and the holding handlers wait on gates those tasks carry, so
// tests that run at once open only their own gates.

@Suite("ListenerFamily: WatchKit background tasks held open by DistributedBackgroundTaskHandler", .timeLimit(.minutes(1)))
@MainActor
struct WatchKitHeldBackgroundTaskTests {
    @Test(
        "A task is completed once, only after both holding listeners have finished, whichever finishes last",
        arguments: [["first holding", "second holding"], ["second holding", "first holding"]]
    )
    func taskIsCompletedAfterTheLaterListener(releaseOrder: [String]) async {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7761))  // "dtwa"
        let appDelegate = NSObject()
        let task = RecordedApplicationRefreshTask()
        let earlier = task.record.gates(for: releaseOrder[0])
        let later = task.record.gates(for: releaseOrder[1])
        let expected = [CompletedTask(completion: .withSnapshot(false), handlers: ["plain"] + releaseOrder)]

        sut.handle([task], from: appDelegate)
        let afterHandle = task.record.completions
        earlier.release.open()
        await earlier.finished.wait()
        let afterEarlier = task.record.completions
        later.release.open()
        await task.record.awaitCompletion()

        let actual = task.record.completions
        #expect(afterHandle.isEmpty)
        #expect(afterEarlier.isEmpty)
        #expect(actual == expected)
    }

    @Test("Every task of a held set is completed once, each in the way its kind needs, after both holding listeners")
    func heldSetCompletesEachTaskOnce() async {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7761))  // "dtwa"
        let appDelegate = NSObject()
        let refresh = RecordedApplicationRefreshTask()
        let snapshot = RecordedSnapshotRefreshTask()
        let expectedRefresh = [CompletedTask(completion: .withSnapshot(false), handlers: ["plain", "first holding", "second holding"])]
        let expectedSnapshot = [
            CompletedTask(
                completion: .snapshot(restoredDefaultState: true, estimatedSnapshotExpiration: .distantFuture, hasUserInfo: false),
                handlers: ["plain", "first holding", "second holding"]
            )
        ]

        sut.handle([refresh, snapshot], from: appDelegate)
        // Each listener waits on the tasks in the set's order, so every gate opens before any wait.
        for record in [refresh.record, snapshot.record] { record.gates(for: "first holding").release.open() }
        for record in [refresh.record, snapshot.record] { await record.gates(for: "first holding").finished.wait() }
        for record in [refresh.record, snapshot.record] { record.gates(for: "second holding").release.open() }
        await refresh.record.awaitCompletion()
        await snapshot.record.awaitCompletion()

        #expect(refresh.record.completions == expectedRefresh)
        #expect(snapshot.record.completions == expectedSnapshot)
    }

    @Test("A URL-session task handed to holding listeners is left open after they finish, while the others are completed")
    func heldURLSessionTaskIsLeftOpen() async {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7761))  // "dtwa"
        let appDelegate = NSObject()
        let refresh = RecordedApplicationRefreshTask()
        let urlSession = RecordedURLSessionRefreshTask()
        let expectedRefresh = [TaskCompletion.withSnapshot(false)]

        sut.handle([refresh, urlSession], from: appDelegate)
        for record in [refresh.record, urlSession.record] {
            record.gates(for: "first holding").release.open()
            record.gates(for: "second holding").release.open()
        }
        await refresh.record.awaitCompletion()
        await urlSession.record.gates(for: "first holding").finished.wait()
        await urlSession.record.gates(for: "second holding").finished.wait()

        #expect(refresh.record.completions.map(\.completion) == expectedRefresh)
        #expect(urlSession.record.completions.isEmpty)
    }

    @Test("An app delegate that holds the tasks keeps them open until it finishes, with listeners that don't")
    func appDelegateHoldsTheTasks() async {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = HoldingAppDelegate()
        let task = RecordedApplicationRefreshTask()
        let gates = task.record.gates(for: "app")
        let expectedCompletion = TaskCompletion.withSnapshot(false)
        let expectedLastHandler = "app"
        let expectedHandlerCount = 3
        let expectedCount = 1

        sut.handle([task], from: appDelegate)
        let afterHandle = task.record.completions
        gates.release.open()
        await task.record.awaitCompletion()

        let actual = task.record.completions
        #expect(afterHandle.isEmpty)
        #expect(actual.count == expectedCount)
        #expect(actual.first?.completion == expectedCompletion)
        #expect(actual.first?.handlers.last == expectedLastHandler)
        #expect(actual.first?.handlers.count == expectedHandlerCount)
    }
}

@Suite("@DistributeAppDelegates: WatchKit background tasks held open by the app's delegate", .timeLimit(.minutes(1)))
@MainActor
struct DistributeWatchKitDelegatesHeldBackgroundTaskTests {
    // The listeners these reach are recorded under the production kind: the logging and counting
    // listeners, neither of which holds tasks.

    @Test("An app delegate that conforms to DistributedBackgroundTaskHandler holds each task open until it finishes, after its body and the listeners")
    func appDelegateHoldsTheTasks() async {
        let sut: any WKApplicationDelegate = HoldingWatchKitAppDelegate()
        let task = RecordedApplicationRefreshTask()
        let gates = task.record.gates(for: "app holding")
        let expectedFirstHandler = "app"
        let expectedListeners: Set = ["logging listener", "counting listener"]
        let expectedLastHandler = "app holding"
        let expectedCompletion = TaskCompletion.withSnapshot(false)
        let expectedCount = 1

        sut.handle?([task] as Set<WKRefreshBackgroundTask>)
        let afterHandle = task.record.completions
        gates.release.open()
        await task.record.awaitCompletion()

        let actual = task.record.completions
        #expect(afterHandle.isEmpty)
        #expect(actual.count == expectedCount)
        #expect(actual.first?.completion == expectedCompletion)
        #expect(actual.first?.handlers.first == expectedFirstHandler)
        #expect(actual.first.map { Set($0.handlers.dropFirst().dropLast()) } == expectedListeners)
        #expect(actual.first?.handlers.last == expectedLastHandler)
        #expect(actual.first?.handlers.count == expectedListeners.count + 2)
    }
}
#endif
