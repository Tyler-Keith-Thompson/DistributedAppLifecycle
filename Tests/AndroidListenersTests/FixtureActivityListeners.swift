// Activity listeners recorded by hand under the tests' own kinds, "dtac" (0x6474_6163) and
// "dtas" (0x6474_6173), never `LifecycleKind.activityDelegate`, and the activity callbacks as a
// value tests can take as arguments.

import AndroidListeners
import LinkerSets

/// The activity callbacks `ActivityListeners` forwards, each with the calls the bridge makes for it.
enum ActivityEvent: String, CaseIterable, Sendable {
    case created
    case started
    case resumed
    case paused
    case stopped
    case saveInstanceState
    case destroyed

    /// The events that neither create nor release an activity's listeners.
    static let notices: [ActivityEvent] = [.started, .resumed, .paused, .stopped, .saveInstanceState]

    /// Sends the event for `activity` to `listeners`, as the bridge does: creating the activity's
    /// listeners before `created`, and releasing them after `destroyed`.
    @MainActor
    func send(for activity: Activity, to listeners: inout ActivityListeners) {
        switch self {
        case .created:
            listeners.create(for: activity)
            listeners.onActivityCreated(activity, savedInstanceState: nil)
        case .started: listeners.onActivityStarted(activity)
        case .resumed: listeners.onActivityResumed(activity)
        case .paused: listeners.onActivityPaused(activity)
        case .stopped: listeners.onActivityStopped(activity)
        case .saveInstanceState: _ = listeners.onActivitySaveInstanceState(activity)
        case .destroyed:
            listeners.onActivityDestroyed(activity)
            listeners.release(for: activity)
        }
    }
}

/// A listener a test created, held weakly, so the test can tell when it is released.
struct CreatedActivityListener {
    weak var listener: AnyObject?
}

/// Counts every callback, saves `shared` and `first`, and keeps each saved state it is handed.
final class FirstActivityListener: DistributedActivityDelegate {
    static var calls: [ActivityEvent: Int] = [:]
    static var created: [CreatedActivityListener] = []
    static var restored: [InstanceState?] = []

    init() {
        Self.created.append(CreatedActivityListener(listener: self))
    }

    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        Self.calls[.created, default: 0] += 1
        Self.restored.append(savedInstanceState)
    }

    func onActivityStarted(_ activity: Activity) { Self.calls[.started, default: 0] += 1 }
    func onActivityResumed(_ activity: Activity) { Self.calls[.resumed, default: 0] += 1 }
    func onActivityPaused(_ activity: Activity) { Self.calls[.paused, default: 0] += 1 }
    func onActivityStopped(_ activity: Activity) { Self.calls[.stopped, default: 0] += 1 }

    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {
        Self.calls[.saveInstanceState, default: 0] += 1
        outState["shared"] = .long(activity.id)
        outState["first"] = .boolean(true)
    }

    func onActivityDestroyed(_ activity: Activity) { Self.calls[.destroyed, default: 0] += 1 }
}

/// Counts every callback, saves `shared` under the same key as the first listener, and keeps each
/// saved state it is handed.
final class SecondActivityListener: DistributedActivityDelegate {
    static var calls: [ActivityEvent: Int] = [:]
    static var created: [CreatedActivityListener] = []
    static var restored: [InstanceState?] = []

    init() {
        Self.created.append(CreatedActivityListener(listener: self))
    }

    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        Self.calls[.created, default: 0] += 1
        Self.restored.append(savedInstanceState)
    }

    func onActivityStarted(_ activity: Activity) { Self.calls[.started, default: 0] += 1 }
    func onActivityResumed(_ activity: Activity) { Self.calls[.resumed, default: 0] += 1 }
    func onActivityPaused(_ activity: Activity) { Self.calls[.paused, default: 0] += 1 }
    func onActivityStopped(_ activity: Activity) { Self.calls[.stopped, default: 0] += 1 }

    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {
        Self.calls[.saveInstanceState, default: 0] += 1
        outState["shared"] = .string("second \(activity.id)")
    }

    func onActivityDestroyed(_ activity: Activity) { Self.calls[.destroyed, default: 0] += 1 }
}

/// Implements no callback at all, so it gets every default.
final class SilentActivityListener: DistributedActivityDelegate {
    static var created: [CreatedActivityListener] = []

    init() {
        Self.created.append(CreatedActivityListener(listener: self))
    }
}

enum FixtureActivityListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6163)  // "dtac"
    static let first: any DistributedActivityDelegate.Type = FirstActivityListener.self

    @LinkerSetEntry(kind: 0x6474_6163)  // "dtac"
    static let second: any DistributedActivityDelegate.Type = SecondActivityListener.self

    @LinkerSetEntry(kind: 0x6474_6173)  // "dtas"
    static let silent: any DistributedActivityDelegate.Type = SilentActivityListener.self
}
