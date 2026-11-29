import AndroidListeners

/// Writes every callback of its activity to the log, with its own number, and its creation and
/// release, so the log shows each activity getting a listener of its own for exactly its life.
///
/// It saves the activity's id in the saved instance state, and logs what it gets back, so a
/// recreated activity's listener shows the state the one before it saved.
@MainActor
@DistributedActivityDelegate
final class ActivityEventRecorder {
    private let number: Int

    init() {
        number = ActivityLog.shared.nextListenerNumber()
        ActivityLog.shared.append("listener \(number) init")
    }

    isolated deinit {
        ActivityLog.shared.append("listener \(number) deinit")
    }

    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        let restored = switch savedInstanceState?["activity"] {
        case .long(let id): "\(id)"
        case nil where savedInstanceState == nil: "none"
        default: "empty"
        }
        ActivityLog.shared.append("listener \(number) onActivityCreated \(activity.id) restored=\(restored)")
    }

    func onActivityStarted(_ activity: Activity) {
        ActivityLog.shared.append("listener \(number) onActivityStarted \(activity.id)")
    }

    func onActivityResumed(_ activity: Activity) {
        ActivityLog.shared.append("listener \(number) onActivityResumed \(activity.id)")
    }

    func onActivityPaused(_ activity: Activity) {
        ActivityLog.shared.append("listener \(number) onActivityPaused \(activity.id)")
    }

    func onActivityStopped(_ activity: Activity) {
        ActivityLog.shared.append("listener \(number) onActivityStopped \(activity.id)")
    }

    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {
        outState["activity"] = .long(activity.id)
        ActivityLog.shared.append("listener \(number) onActivitySaveInstanceState \(activity.id)")
    }

    func onActivityDestroyed(_ activity: Activity) {
        ActivityLog.shared.append("listener \(number) onActivityDestroyed \(activity.id)")
    }
}
