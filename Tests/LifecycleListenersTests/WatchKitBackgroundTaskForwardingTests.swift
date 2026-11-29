#if os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import WatchKit

// Each test makes tasks of its own, whose records only it reads; the listeners' handled sets are
// shared, so a test reads only what was added while it ran.

@Suite("ListenerFamily: forwarding WatchKit background tasks to application delegates")
@MainActor
struct WatchKitBackgroundTaskForwardingTests {
    @Test("A background task is completed exactly once with two listeners, after both have handled it")
    func taskIsCompletedOnceAfterBothListeners() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let task = RecordedApplicationRefreshTask()
        let expectedCompletion = TaskCompletion.withSnapshot(false)
        let expectedHandlers: Set = ["first", "second"]
        let expectedCount = 1

        sut.handle([task], from: appDelegate)

        let actual = task.record.completions
        #expect(actual.count == expectedCount)
        #expect(actual.first?.completion == expectedCompletion)
        #expect(actual.first.map { Set($0.handlers) } == expectedHandlers)
        #expect(actual.first?.handlers.count == expectedHandlers.count)
    }

    @Test("Every task of a set is completed exactly once, each in the way its kind needs")
    func everyTaskIsCompletedOnce() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let refresh = RecordedApplicationRefreshTask()
        let otherRefresh = RecordedApplicationRefreshTask()
        let snapshot = RecordedSnapshotRefreshTask()
        let expectedRefresh = [TaskCompletion.withSnapshot(false)]
        let expectedSnapshot = [TaskCompletion.snapshot(restoredDefaultState: true, estimatedSnapshotExpiration: .distantFuture, hasUserInfo: false)]

        sut.handle([refresh, otherRefresh, snapshot], from: appDelegate)

        #expect(refresh.record.completions.map(\.completion) == expectedRefresh)
        #expect(otherRefresh.record.completions.map(\.completion) == expectedRefresh)
        #expect(snapshot.record.completions.map(\.completion) == expectedSnapshot)
    }

    @Test("A snapshot task is completed as restored to its default state, with a snapshot that never expires and no user info")
    func snapshotTaskGetsSnapshotCompletion() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let task = RecordedSnapshotRefreshTask()
        let expected = [TaskCompletion.snapshot(restoredDefaultState: true, estimatedSnapshotExpiration: .distantFuture, hasUserInfo: false)]

        sut.handle([task], from: appDelegate)

        let actual = task.record.completions.map(\.completion)
        #expect(actual == expected)
    }

    @Test("Both listeners get the whole set once")
    func bothListenersGetTheSet() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let tasks: Set<WKRefreshBackgroundTask> = [RecordedApplicationRefreshTask(), RecordedSnapshotRefreshTask()]
        let firstBefore = FirstWatchKitNoticeListener.handledTaskSets.count
        let secondBefore = SecondWatchKitNoticeListener.handledTaskSets.count
        let expected = [tasks]

        sut.handle(tasks, from: appDelegate)

        #expect(Array(FirstWatchKitNoticeListener.handledTaskSets.dropFirst(firstBefore)) == expected)
        #expect(Array(SecondWatchKitNoticeListener.handledTaskSets.dropFirst(secondBefore)) == expected)
    }

    @Test("An empty set reaches both listeners and completes nothing")
    func emptySet() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let tasks: Set<WKRefreshBackgroundTask> = []
        let firstBefore = FirstWatchKitNoticeListener.handledTaskSets.count
        let secondBefore = SecondWatchKitNoticeListener.handledTaskSets.count
        let expected = [tasks]

        sut.handle(tasks, from: appDelegate)

        #expect(Array(FirstWatchKitNoticeListener.handledTaskSets.dropFirst(firstBefore)) == expected)
        #expect(Array(SecondWatchKitNoticeListener.handledTaskSets.dropFirst(secondBefore)) == expected)
    }

    @Test("Tasks are completed once when no listener implements handle(_:)")
    func unimplementedHandle() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7764))  // "dtwd"
        let appDelegate = NSObject()
        let task = RecordedApplicationRefreshTask()
        let expected = [CompletedTask(completion: .withSnapshot(false), handlers: [])]

        sut.handle([task], from: appDelegate)

        let actual = task.record.completions
        #expect(actual == expected)
    }

    @Test("A URL-session task isn't completed by the forwarding, as it stays open for its session's events")
    func urlSessionTaskIsLeftOpen() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let task = RecordedURLSessionRefreshTask()
        let expectedHandlers: Set = ["first", "second"]

        sut.handle([task], from: appDelegate)

        #expect(task.record.completions.isEmpty)
        #expect(Set(task.record.handlers) == expectedHandlers)
    }

    @Test("A Watch Connectivity task isn't completed by the forwarding, as it stays open for its session's events")
    func watchConnectivityTaskIsLeftOpen() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let task = RecordedWatchConnectivityRefreshTask()
        let expectedHandlers: Set = ["first", "second"]

        sut.handle([task], from: appDelegate)

        #expect(task.record.completions.isEmpty)
        #expect(Set(task.record.handlers) == expectedHandlers)
    }

    @Test("A set mixing session tasks with others completes each of the others once and leaves the session tasks open")
    func mixedSetCompletesTheOthersOnce() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_776E))  // "dtwn"
        let appDelegate = NSObject()
        let refresh = RecordedApplicationRefreshTask()
        let snapshot = RecordedSnapshotRefreshTask()
        let urlSession = RecordedURLSessionRefreshTask()
        let connectivity = RecordedWatchConnectivityRefreshTask()
        let expectedRefresh = [TaskCompletion.withSnapshot(false)]
        let expectedSnapshot = [TaskCompletion.snapshot(restoredDefaultState: true, estimatedSnapshotExpiration: .distantFuture, hasUserInfo: false)]
        let expectedHandlerCount = 2

        sut.handle([refresh, snapshot, urlSession, connectivity], from: appDelegate)

        #expect(refresh.record.completions.map(\.completion) == expectedRefresh)
        #expect(refresh.record.completions.first?.handlers.count == expectedHandlerCount)
        #expect(snapshot.record.completions.map(\.completion) == expectedSnapshot)
        #expect(snapshot.record.completions.first?.handlers.count == expectedHandlerCount)
        #expect(urlSession.record.completions.isEmpty)
        #expect(connectivity.record.completions.isEmpty)
    }

    @Test("A session task is completed once, by the listener that owns the session, and the others once by the forwarding")
    func sessionOwnerCompletesItsTasks() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7775))  // "dtwu"
        let appDelegate = NSObject()
        let refresh = RecordedApplicationRefreshTask()
        let urlSession = RecordedURLSessionRefreshTask()
        let connectivity = RecordedWatchConnectivityRefreshTask()
        let expected = [CompletedTask(completion: .withSnapshot(false), handlers: ["session owner"])]

        sut.handle([refresh, urlSession, connectivity], from: appDelegate)

        #expect(refresh.record.completions == expected)
        #expect(urlSession.record.completions == expected)
        #expect(connectivity.record.completions == expected)
    }

    @Test("Tasks are completed once by a family with no listeners")
    func noListeners() {
        let sut = ListenerFamily<any DistributedApplicationDelegate>(applicationDelegatesOf: LinkerSetKind(rawValue: 0x6474_7765))  // "dtwe": no records
        let appDelegate = NSObject()
        let task = RecordedApplicationRefreshTask()
        let expected = [CompletedTask(completion: .withSnapshot(false), handlers: [])]

        sut.handle([task], from: appDelegate)

        let actual = task.record.completions
        #expect(actual == expected)
    }
}

@Suite("@DistributeAppDelegates: forwarding WatchKit background tasks at run time")
@MainActor
struct DistributeWatchKitDelegatesBackgroundTaskTests {
    // The listeners these reach are recorded under the production kind: the logging and counting
    // listeners. Each test reads only the log entries the fixtures write while it runs.

    @Test("Background tasks the app delegate declares run the app's body, then the listeners', then complete each task once")
    func declaredHandle() {
        let sut: any WKApplicationDelegate = DeclaringWatchKitAppDelegate()
        let task = RecordedApplicationRefreshTask()
        LifecycleLog.events = []
        let expectedEvents = ["app: handle 1", "listener: handle 1"]
        let expectedFirstHandler = "app"
        let expectedListeners: Set = ["logging listener", "counting listener"]
        let expectedCompletion = TaskCompletion.withSnapshot(false)
        let expectedCount = 1

        sut.handle?([task] as Set<WKRefreshBackgroundTask>)

        let actual = task.record.completions
        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual.count == expectedCount)
        #expect(actual.first?.completion == expectedCompletion)
        #expect(actual.first?.handlers.first == expectedFirstHandler)
        #expect(actual.first.map { Set($0.handlers.dropFirst()) } == expectedListeners)
        #expect(actual.first?.handlers.count == expectedListeners.count + 1)
    }

    @Test("Background tasks are added to an app delegate that doesn't declare them, and each is completed once after the listeners")
    func addedHandle() {
        let sut: any WKApplicationDelegate = EmptyWatchKitAppDelegate()
        let task = RecordedSnapshotRefreshTask()
        LifecycleLog.events = []
        let expectedEvents = ["listener: handle 1"]
        let expectedCompletion = TaskCompletion.snapshot(restoredDefaultState: true, estimatedSnapshotExpiration: .distantFuture, hasUserInfo: false)
        let expectedHandlers: Set = ["logging listener", "counting listener"]
        let expectedCount = 1

        sut.handle?([task] as Set<WKRefreshBackgroundTask>)

        let actual = task.record.completions
        #expect(LifecycleLog.events == expectedEvents)
        #expect(actual.count == expectedCount)
        #expect(actual.first?.completion == expectedCompletion)
        #expect(actual.first.map { Set($0.handlers) } == expectedHandlers)
    }

    @Test("A URL-session task reaches the app's body and the listeners, and the forwarding leaves it open")
    func declaredHandleLeavesURLSessionTaskOpen() {
        let sut: any WKApplicationDelegate = DeclaringWatchKitAppDelegate()
        let urlSession = RecordedURLSessionRefreshTask()
        let refresh = RecordedApplicationRefreshTask()
        LifecycleLog.events = []
        let expectedEvents = ["app: handle 2", "listener: handle 2"]
        let expectedRefresh = [TaskCompletion.withSnapshot(false)]
        let expectedHandlers: Set = ["app", "logging listener", "counting listener"]

        sut.handle?([urlSession, refresh] as Set<WKRefreshBackgroundTask>)

        #expect(LifecycleLog.events == expectedEvents)
        #expect(urlSession.record.completions.isEmpty)
        #expect(Set(urlSession.record.handlers) == expectedHandlers)
        #expect(refresh.record.completions.map(\.completion) == expectedRefresh)
    }

    @Test("handle(_:) for a user activity isn't forwarded, and background tasks are added beside it")
    func userActivityIsNotForwarded() {
        let sut: any WKApplicationDelegate = UserActivityWatchKitAppDelegate()
        let activity = NSUserActivity(activityType: "com.example.fixture")
        let task = RecordedApplicationRefreshTask()
        LifecycleLog.events = []
        let expectedEvents = ["app: userActivity", "listener: handle 1"]
        let expectedCompletions = [TaskCompletion.withSnapshot(false)]

        sut.handle?(activity)
        sut.handle?([task] as Set<WKRefreshBackgroundTask>)

        #expect(LifecycleLog.events == expectedEvents)
        #expect(task.record.completions.map(\.completion) == expectedCompletions)
    }
}
#endif
