import LifecycleKinds
import LinkerSetsRuntime

/// The activity listeners of every activity alive in the process: each activity's created as it
/// is created and released once it is destroyed.
///
/// Android has one set of `ActivityLifecycleCallbacks` for all of an application's activities, so
/// this keeps each activity's listeners by its ``Activity/id``, the way each UIKit scene delegate
/// keeps its own. Before an activity is created, and once it has been destroyed, it has no
/// listeners and its events reach none.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct ActivityListeners {
    /// What every key the listeners save in a `Bundle` starts with, before the listener's type, so
    /// the bridge reads back only those keys.
    package static let bundleKeyPrefix = "DistributedAppLifecycle/"

    private let kind: LinkerSetKind
    private var types: [any DistributedActivityDelegate.Type]?
    private var activities: [Activity.ID: [any DistributedActivityDelegate]] = [:]

    /// The types of every activity listener in the program: those whose records carry
    /// `LifecycleKind.activityDelegate`, one of each of which every activity gets as it is created.
    ///
    /// A test in the app's test target, which links the same modules, can check that a module's
    /// listener is among them, and so that its module is linked. The order is the linker's, so
    /// compare with `contains` rather than against a whole list.
    ///
    /// - Complexity: O(*n*) in the program's LinkerSets records, read anew on every access.
    public static var listenerTypes: [any DistributedActivityDelegate.Type] {
        LinkerSet<any DistributedActivityDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.activityDelegate)).values
    }

    /// The listeners of every activity, none yet, created from the records of kind
    /// `LifecycleKind.activityDelegate`.
    package init() {
        self.init(kind: LinkerSetKind(rawValue: LifecycleKind.activityDelegate))
    }

    /// The listeners of every activity, none yet, created from the records of `kind`, each storing
    /// `any DistributedActivityDelegate.Type`.
    ///
    /// - Parameter kind: The kind the listeners' records carry.
    package init(kind: LinkerSetKind) {
        self.kind = kind
    }

    /// Creates one listener of each recorded type for `activity`, replacing any it held.
    ///
    /// The bridge calls this as the activity is created, before ``onActivityCreated(_:savedInstanceState:)``.
    ///
    /// - Parameter activity: The activity being created.
    /// - Complexity: O(*n*) in the records of every kind for the first activity, O(*k*) in the
    ///   listener types after it.
    @MainActor
    package mutating func create(for activity: Activity) {
        // Read at the first activity's creation and kept: every rotation and configuration change
        // creates the activity again, and on Android a read walks every loaded image on the main
        // thread. So a listener library loaded with dlopen after the first activity was created is
        // never seen, though D7 in .kanban/triage.md says it should hear the events after it
        // loads (DAL-36).
        let types = types ?? LinkerSet<any DistributedActivityDelegate.Type>(kind: kind).values
        self.types = types
        activities[activity.id] = types.map { $0.init() }
    }

    /// Releases `activity`'s listeners, so its later events reach none.
    ///
    /// The bridge calls this once ``onActivityDestroyed(_:)`` has reached every listener.
    ///
    /// - Parameter activity: The destroyed activity.
    package mutating func release(for activity: Activity) {
        activities[activity.id] = nil
    }

    // Creating and releasing are mutations of their own, apart from the forwarding, as in
    // SceneDelegateListeners: a mutating method that called the listeners would hold exclusive
    // access to the value while they ran.

    /// Tells each of `activity`'s listeners that it is being created, with the keys that listener
    /// saved for the activity it replaces.
    ///
    /// - Parameters:
    ///   - activity: The activity.
    ///   - savedInstanceState: Every listener's saved keys, as
    ///     ``onActivitySaveInstanceState(_:)`` returned them, or `nil` when Android passed no
    ///     saved state.
    /// - Complexity: O(*n* *k* log *k*) for *n* listeners and *k* saved keys.
    @MainActor
    package func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        for listener in listeners(of: activity) {
            listener.onActivityCreated(activity, savedInstanceState: savedInstanceState?.saved(by: type(of: listener)))
        }
    }

    /// Tells each of `activity`'s listeners that it became visible.
    ///
    /// - Parameter activity: The activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onActivityStarted(_ activity: Activity) {
        for listener in listeners(of: activity) { listener.onActivityStarted(activity) }
    }

    /// Tells each of `activity`'s listeners that it came to the foreground.
    ///
    /// - Parameter activity: The activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onActivityResumed(_ activity: Activity) {
        for listener in listeners(of: activity) { listener.onActivityResumed(activity) }
    }

    /// Tells each of `activity`'s listeners that it left the foreground.
    ///
    /// - Parameter activity: The activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onActivityPaused(_ activity: Activity) {
        for listener in listeners(of: activity) { listener.onActivityPaused(activity) }
    }

    /// Tells each of `activity`'s listeners that it is no longer visible.
    ///
    /// - Parameter activity: The activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onActivityStopped(_ activity: Activity) {
        for listener in listeners(of: activity) { listener.onActivityStopped(activity) }
    }

    /// Asks each of `activity`'s listeners to save its keys, and returns all of them, each
    /// listener's under a prefix naming its type.
    ///
    /// Each listener starts from an empty state of its own, so none sees or overwrites another's
    /// keys, and the result is the same whatever order they're called in.
    ///
    /// - Parameter activity: The activity.
    /// - Returns: Every listener's keys, each starting with ``bundleKeyPrefix``, for the activity's
    ///   `Bundle`.
    /// - Complexity: O(*n* *k* log *k*) for *n* listeners and *k* keys a listener saves.
    @MainActor
    package func onActivitySaveInstanceState(_ activity: Activity) -> InstanceState {
        var bundle = InstanceState()
        for listener in listeners(of: activity) {
            var own = InstanceState()
            listener.onActivitySaveInstanceState(activity, outState: &own)
            bundle.insert(own, savedBy: type(of: listener))
        }
        return bundle
    }

    /// Tells each of `activity`'s listeners that it is being destroyed.
    ///
    /// The bridge calls ``release(for:)`` next.
    ///
    /// - Parameter activity: The activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onActivityDestroyed(_ activity: Activity) {
        for listener in listeners(of: activity) { listener.onActivityDestroyed(activity) }
    }
}

extension ActivityListeners {
    /// The activity's listeners while it is alive, none otherwise.
    private func listeners(of activity: Activity) -> [any DistributedActivityDelegate] {
        activities[activity.id] ?? []
    }
}

extension InstanceState {
    /// What each key a listener of `listenerType` saves starts with in the `Bundle`.
    // The mangled name rather than String(reflecting:): it is the same in every launch of the
    // same build, which is when a saved state comes back, including for a private type, whose
    // reflected name holds an address.
    fileprivate static func prefix(of listenerType: any DistributedActivityDelegate.Type) -> String {
        ActivityListeners.bundleKeyPrefix + (_mangledTypeName(listenerType) ?? String(reflecting: listenerType)) + "/"
    }

    /// The keys a listener of `listenerType` saved, without their prefix.
    fileprivate func saved(by listenerType: any DistributedActivityDelegate.Type) -> InstanceState {
        let prefix = Self.prefix(of: listenerType)
        var own = InstanceState()
        for key in keys where key.hasPrefix(prefix) {
            own[String(key.dropFirst(prefix.count))] = self[key]
        }
        return own
    }

    /// Adds `own`'s keys, each under the prefix of `listenerType`.
    fileprivate mutating func insert(_ own: InstanceState, savedBy listenerType: any DistributedActivityDelegate.Type) {
        let prefix = Self.prefix(of: listenerType)
        for key in own.keys {
            self[prefix + key] = own[key]
        }
    }
}
