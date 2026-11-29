// WatchKit listeners recorded by hand under the tests' own kinds, never
// `LifecycleKind.watchAppDelegate`; the notices themselves as a value tests can take as arguments;
// and background tasks that record who handled them and how WatchKit was told they were done.
//
// "dtwn" (0x6474_776E): FirstWatchKitNoticeListener and SecondWatchKitNoticeListener, each
// implementing every notice and handling background tasks.
// "dtwd" (0x6474_7764): FirstEmptyWatchKitListener and SecondEmptyWatchKitListener, implementing no
// method at all.
// "dtwu" (0x6474_7775): SessionOwningWatchKitListener, which owns the URL sessions and Watch
// Connectivity session and so completes their tasks itself.
// "dtwa" (0x6474_7761): FirstHoldingWatchKitListener and SecondHoldingWatchKitListener, which hold
// each task open until the test opens their gate on it, and PlainWatchKitListener, which handles
// tasks synchronously alone.

#if os(watchOS)
import LifecycleListeners
import LinkerSets
import Synchronization
import WatchKit

/// The application delegate notices WatchKit sends, each with the call that sends it.
enum WatchKitNotice: String, CaseIterable, Sendable {
    case didFinishLaunching
    case didBecomeActive
    case willResignActive
    case didEnterBackground
    case willEnterForeground

    /// Sends the notice through `family`'s forwarding.
    @MainActor
    func send(to family: ListenerFamily<any DistributedApplicationDelegate>) {
        switch self {
        case .didFinishLaunching: family.applicationDidFinishLaunching()
        case .didBecomeActive: family.applicationDidBecomeActive()
        case .willResignActive: family.applicationWillResignActive()
        case .didEnterBackground: family.applicationDidEnterBackground()
        case .willEnterForeground: family.applicationWillEnterForeground()
        }
    }

    /// Sends the notice to `delegate` through `WKApplicationDelegate`, as the system does.
    @MainActor
    func send(to delegate: any WKApplicationDelegate) {
        switch self {
        case .didFinishLaunching: delegate.applicationDidFinishLaunching?()
        case .didBecomeActive: delegate.applicationDidBecomeActive?()
        case .willResignActive: delegate.applicationWillResignActive?()
        case .didEnterBackground: delegate.applicationDidEnterBackground?()
        case .willEnterForeground: delegate.applicationWillEnterForeground?()
        }
    }
}

/// How WatchKit was told a background task was done.
enum TaskCompletion: Equatable, Sendable {
    /// `setTaskCompletedWithSnapshot(_:)`, asking for a snapshot or not.
    case withSnapshot(Bool)
    /// `setTaskCompleted(restoredDefaultState:estimatedSnapshotExpiration:userInfo:)` on a snapshot
    /// task, whether it passed any user info.
    case snapshot(restoredDefaultState: Bool, estimatedSnapshotExpiration: Date?, hasUserInfo: Bool)
}

/// One completion of a task, with every handler that had seen the task by then, in order.
struct CompletedTask: Equatable, Sendable {
    let completion: TaskCompletion
    let handlers: [String]
}

/// A gate a test opens: whoever waits on it waits until it is open, and anyone who waits after it
/// opened goes straight through.
///
/// Behind a Mutex rather than on the main actor, as a task's completion may open one from any
/// thread.
final class Gate: Sendable {
    private struct State {
        var isOpen = false
        var waiters: [CheckedContinuation<Void, Never>] = []
    }

    private let state = Mutex(State())

    /// Opens the gate, resuming everyone waiting on it.
    func open() {
        let waiters = state.withLock { state in
            state.isOpen = true
            defer { state.waiters = [] }
            return state.waiters
        }
        for waiter in waiters { waiter.resume() }
    }

    /// Returns once the gate is open.
    func wait() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let isOpen = state.withLock { state in
                if !state.isOpen { state.waiters.append(continuation) }
                return state.isOpen
            }
            if isOpen { continuation.resume() }
        }
    }
}

/// The two gates of a holding handler on one task: the one the test opens to let it finish, and
/// the one the handler opens once it has.
struct HandlerGates: Sendable {
    let release = Gate()
    let finished = Gate()
}

/// What a fixture task saw: who handled it, and each completion WatchKit was given.
///
/// A task is Sendable and WatchKit may complete one from any thread, so the record sits behind a
/// Mutex rather than on the main actor.
final class TaskRecord: Sendable {
    private struct State {
        var handlers: [String] = []
        var completions: [CompletedTask] = []
        var gates: [String: HandlerGates] = [:]
    }

    private let state = Mutex(State())
    private let firstCompletion = Gate()

    /// The gates holding `handler` on this task, made the first time anyone asks, so each test's
    /// task holds gates of its own.
    func gates(for handler: String) -> HandlerGates {
        state.withLock { state in
            let gates = state.gates[handler, default: HandlerGates()]
            state.gates[handler] = gates
            return gates
        }
    }

    /// Returns once the task has been completed at least once.
    func awaitCompletion() async {
        await firstCompletion.wait()
    }

    /// Every completion so far, in order.
    var completions: [CompletedTask] { state.withLock { $0.completions } }

    /// Every handler the task was handed to so far, in order.
    var handlers: [String] { state.withLock { $0.handlers } }

    /// Notes that `handler` was handed the task.
    func handled(by handler: String) {
        state.withLock { $0.handlers.append(handler) }
    }

    /// Notes a completion, with the handlers that had seen the task.
    func completed(_ completion: TaskCompletion) {
        state.withLock { $0.completions.append(CompletedTask(completion: completion, handlers: $0.handlers)) }
        firstCompletion.open()
    }
}

/// A background task whose handling and completions a test reads.
protocol RecordedTask {
    var record: TaskRecord { get }
}

extension Set<WKRefreshBackgroundTask> {
    /// Notes on every recorded task in the set that `handler` was handed it.
    func record(handledBy handler: String) {
        for task in self { (task as? any RecordedTask)?.record.handled(by: handler) }
    }

    /// Waits on each recorded task until the test releases `handler` on it, then notes that
    /// `handler` handled it and tells the test it has finished.
    func hold(as handler: String) async {
        for record in compactMap({ ($0 as? any RecordedTask)?.record }) {
            let gates = record.gates(for: handler)
            await gates.release.wait()
            record.handled(by: handler)
            gates.finished.open()
        }
    }
}

// Unchecked: WKRefreshBackgroundTask is an unchecked Sendable open class, and a subclass can't be
// checked; the only state it adds is the record, which is Sendable.
final class RecordedApplicationRefreshTask: WKApplicationRefreshBackgroundTask, RecordedTask, @unchecked Sendable {
    let record = TaskRecord()

    // Never calls super: there is no task in WatchKit's books to complete.
    override func setTaskCompletedWithSnapshot(_ refreshSnapshot: Bool) {
        record.completed(.withSnapshot(refreshSnapshot))
    }
}

// Unchecked for the reason RecordedApplicationRefreshTask gives.
final class RecordedSnapshotRefreshTask: WKSnapshotRefreshBackgroundTask, RecordedTask, @unchecked Sendable {
    let record = TaskRecord()

    // Neither calls super: there is no task in WatchKit's books to complete.
    override func setTaskCompletedWithSnapshot(_ refreshSnapshot: Bool) {
        record.completed(.withSnapshot(refreshSnapshot))
    }

    override func setTaskCompleted(
        restoredDefaultState: Bool,
        estimatedSnapshotExpiration: Date?,
        userInfo: (any NSSecureCoding & NSObjectProtocol)?
    ) {
        record.completed(.snapshot(restoredDefaultState: restoredDefaultState, estimatedSnapshotExpiration: estimatedSnapshotExpiration, hasUserInfo: userInfo != nil))
    }
}

// Unchecked for the reason RecordedApplicationRefreshTask gives.
final class RecordedURLSessionRefreshTask: WKURLSessionRefreshBackgroundTask, RecordedTask, @unchecked Sendable {
    let record = TaskRecord()

    // Never calls super: there is no task in WatchKit's books to complete.
    override func setTaskCompletedWithSnapshot(_ refreshSnapshot: Bool) {
        record.completed(.withSnapshot(refreshSnapshot))
    }
}

// Unchecked for the reason RecordedApplicationRefreshTask gives.
final class RecordedWatchConnectivityRefreshTask: WKWatchConnectivityRefreshBackgroundTask, RecordedTask, @unchecked Sendable {
    let record = TaskRecord()

    // Never calls super: there is no task in WatchKit's books to complete.
    override func setTaskCompletedWithSnapshot(_ refreshSnapshot: Bool) {
        record.completed(.withSnapshot(refreshSnapshot))
    }
}

final class FirstWatchKitNoticeListener: NSObject, DistributedApplicationDelegate {
    static var calls: [WatchKitNotice: Int] = [:]
    static var handledTaskSets: [Set<WKRefreshBackgroundTask>] = []

    override init() {}

    func applicationDidFinishLaunching() { Self.calls[.didFinishLaunching, default: 0] += 1 }
    func applicationDidBecomeActive() { Self.calls[.didBecomeActive, default: 0] += 1 }
    func applicationWillResignActive() { Self.calls[.willResignActive, default: 0] += 1 }
    func applicationDidEnterBackground() { Self.calls[.didEnterBackground, default: 0] += 1 }
    func applicationWillEnterForeground() { Self.calls[.willEnterForeground, default: 0] += 1 }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        Self.handledTaskSets.append(backgroundTasks)
        backgroundTasks.record(handledBy: "first")
    }
}

final class SecondWatchKitNoticeListener: NSObject, DistributedApplicationDelegate {
    static var calls: [WatchKitNotice: Int] = [:]
    static var handledTaskSets: [Set<WKRefreshBackgroundTask>] = []

    override init() {}

    func applicationDidFinishLaunching() { Self.calls[.didFinishLaunching, default: 0] += 1 }
    func applicationDidBecomeActive() { Self.calls[.didBecomeActive, default: 0] += 1 }
    func applicationWillResignActive() { Self.calls[.willResignActive, default: 0] += 1 }
    func applicationDidEnterBackground() { Self.calls[.didEnterBackground, default: 0] += 1 }
    func applicationWillEnterForeground() { Self.calls[.willEnterForeground, default: 0] += 1 }

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        Self.handledTaskSets.append(backgroundTasks)
        backgroundTasks.record(handledBy: "second")
    }
}

final class FirstEmptyWatchKitListener: NSObject, DistributedApplicationDelegate {
    override init() {}
}

final class SecondEmptyWatchKitListener: NSObject, DistributedApplicationDelegate {
    override init() {}
}

/// A listener that owns the app's sessions: it completes their tasks itself, as soon as it is
/// handed them, standing in for the session's events having arrived.
final class SessionOwningWatchKitListener: NSObject, DistributedApplicationDelegate {
    override init() {}

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        backgroundTasks.record(handledBy: "session owner")
        for task in backgroundTasks where task is WKURLSessionRefreshBackgroundTask || task is WKWatchConnectivityRefreshBackgroundTask {
            task.setTaskCompletedWithSnapshot(false)
        }
    }
}

final class FirstHoldingWatchKitListener: NSObject, DistributedApplicationDelegate, DistributedBackgroundTaskHandler {
    override init() {}

    func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        await backgroundTasks.hold(as: "first holding")
    }
}

final class SecondHoldingWatchKitListener: NSObject, DistributedApplicationDelegate, DistributedBackgroundTaskHandler {
    override init() {}

    func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        await backgroundTasks.hold(as: "second holding")
    }
}

final class PlainWatchKitListener: NSObject, DistributedApplicationDelegate {
    override init() {}

    func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        backgroundTasks.record(handledBy: "plain")
    }
}

/// An app's delegate, handed to a family by hand, that holds each task open until the test opens
/// its gate on it.
@MainActor
final class HoldingAppDelegate: NSObject, DistributedBackgroundTaskHandler {
    func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        await backgroundTasks.hold(as: "app")
    }
}

enum FixtureWatchKitListenerRecords {
    @LinkerSetEntry(kind: 0x6474_776E)  // "dtwn"
    static let first: any DistributedApplicationDelegate.Type = FirstWatchKitNoticeListener.self

    @LinkerSetEntry(kind: 0x6474_776E)  // "dtwn"
    static let second: any DistributedApplicationDelegate.Type = SecondWatchKitNoticeListener.self

    @LinkerSetEntry(kind: 0x6474_7764)  // "dtwd"
    static let firstEmpty: any DistributedApplicationDelegate.Type = FirstEmptyWatchKitListener.self

    @LinkerSetEntry(kind: 0x6474_7764)  // "dtwd"
    static let secondEmpty: any DistributedApplicationDelegate.Type = SecondEmptyWatchKitListener.self

    @LinkerSetEntry(kind: 0x6474_7775)  // "dtwu"
    static let sessionOwner: any DistributedApplicationDelegate.Type = SessionOwningWatchKitListener.self

    @LinkerSetEntry(kind: 0x6474_7761)  // "dtwa"
    static let firstHolding: any DistributedApplicationDelegate.Type = FirstHoldingWatchKitListener.self

    @LinkerSetEntry(kind: 0x6474_7761)  // "dtwa"
    static let secondHolding: any DistributedApplicationDelegate.Type = SecondHoldingWatchKitListener.self

    @LinkerSetEntry(kind: 0x6474_7761)  // "dtwa"
    static let plain: any DistributedApplicationDelegate.Type = PlainWatchKitListener.self
}
#endif
