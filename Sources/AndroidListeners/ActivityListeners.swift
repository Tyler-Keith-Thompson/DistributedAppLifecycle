import LifecycleKinds
import LinkerSetsRuntime

/// The activity listeners of every activity alive in the process: each activity's created as it
/// is created and released once it is destroyed.
///
/// Android has one set of `ActivityLifecycleCallbacks` for all of an application's activities, so
/// this keeps each activity's listeners by its ``Activity/id``, the way each UIKit scene delegate
/// keeps its own. Before an activity is created, and once it has been destroyed, it has no
/// listeners and its events reach none. A listener module loaded with `dlopen` joins as the next
/// activity is created: that activity and the ones after get its listeners, which hear their
/// activity's events from its creation on; activities created before it keep the listeners they
/// have. Such a module must link the module declaring ``DistributedActivityDelegate`` dynamically,
/// sharing the program's copy: a module that links a copy of its own records that copy's
/// protocol's metatypes, which are never matched, so its listeners are never created. Before each
/// event, the bridge leaves out the listeners of a module unloaded since (``followLoads()``), so
/// none of them hears another event.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct ActivityListeners {
    /// What every key the listeners save in a `Bundle` starts with, before the listener's type, so
    /// the bridge reads back only those keys.
    package static let bundleKeyPrefix = "DistributedAppLifecycle/"

    private let kind: LinkerSetKind
    private var types: ListenerTypes?
    private var activities: [Activity.ID: Created] = [:]
    /// Every activity's array of listeners that held one of an image the loader has unmapped
    /// since, whole.
    // Kept whole rather than released or filtered: copying or destroying a listener of an unmapped
    // image runs its type's value witnesses (a struct's copy as much as a class's deinit), whose
    // code went with the image. The activity's new array copies only the listeners still mapped.
    private var retired: [[any DistributedActivityDelegate]] = []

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
    /// The types are read in full as the first activity is created. Each activity after it reads
    /// only the images loaded since the one before, and none when nothing was loaded, and gets a
    /// listener of each type they record too. A type whose image was unloaded since is left out,
    /// and its listeners no longer hear their activity's events.
    ///
    /// - Parameter activity: The activity being created.
    /// - Complexity: O(*n*) in the records of every kind for the first activity. After it, O(*k*)
    ///   in the listener types when nothing was loaded or unloaded, on Android 11 and later;
    ///   otherwise O(*m* + *n* + *k* + *l*) for *m* loaded images, *n* records of every kind in the
    ///   newly loaded ones and *l* listeners of every activity.
    @MainActor
    package mutating func create(for activity: Activity) {
        // Kept between activities, rather than read in full for each: every rotation and
        // configuration change creates the activity again, and on Android a full read walks every
        // loaded image on the main thread.
        if types == nil {
            types = ListenerTypes(set.snapshot)
        } else {
            followLoads()
        }
        activities[activity.id] = Created(types?.recorded ?? [])
    }

    /// Takes in the listener types of the modules loaded since the last read, which the activities
    /// created after get, and leaves out every activity's listeners of the modules unloaded since.
    /// Before the first activity is created, it does nothing.
    ///
    /// The bridge calls this before each activity event but ``onActivityCreated(_:savedInstanceState:)``,
    /// whose ``create(for:)`` follows the loads itself, as ``release(for:)`` does. A module loaded
    /// since gives no listener to an activity created before it.
    ///
    /// - Complexity: O(1) when nothing was loaded or unloaded, on Android 11 and later; otherwise
    ///   O(*m* + *n* + *k* + *l*) for *m* loaded images, *n* records of every kind in the newly
    ///   loaded ones, *k* listener types and *l* listeners of every activity.
    package mutating func followLoads() {
        guard let snapshot = types?.snapshot, let changes = set.changes(since: snapshot) else { return }
        follow(changes)
    }

    /// Releases `activity`'s listeners, so its later events reach none.
    ///
    /// It follows the loads first (``followLoads()``), so a listener whose module was unloaded is
    /// kept rather than destroyed. The bridge calls this once ``onActivityDestroyed(_:)`` has
    /// reached every listener.
    ///
    /// - Parameter activity: The destroyed activity.
    package mutating func release(for activity: Activity) {
        followLoads()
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
    /// The listener types read so far, and the snapshot of their records.
    fileprivate struct ListenerTypes {
        let snapshot: LinkerSetSnapshot<any DistributedActivityDelegate.Type>
        /// Every type read, each with its record, in the order read.
        let recorded: [RecordedValue<any DistributedActivityDelegate.Type>]
    }

    /// One activity's listeners, each beside the record it was created from.
    fileprivate struct Created {
        let listeners: [any DistributedActivityDelegate]
        /// The record each listener was created from, at the listener's index.
        // Beside the listeners rather than paired with each one, so finding an unmapped image's
        // listeners reads records alone and never copies a listener.
        let records: [RecordIdentity]
    }

    /// The records the listener types are read from.
    private var set: LinkerSet<any DistributedActivityDelegate.Type> {
        LinkerSet(kind: kind)
    }

    /// The activity's listeners while it is alive, none otherwise.
    private func listeners(of activity: Activity) -> [any DistributedActivityDelegate] {
        activities[activity.id]?.listeners ?? []
    }

    /// Takes in the types of the images loaded since, and leaves out the types, and every
    /// activity's listeners, of the images unloaded since.
    private mutating func follow(_ changes: LinkerSetChanges<any DistributedActivityDelegate.Type>) {
        let removed = changes.removedRecords
        // Types rather than listeners, which a metatype's copy never runs an image's code for.
        let kept = (types?.recorded ?? []).filter { !removed.contains($0.record) }
        types = ListenerTypes(snapshot: changes.snapshot, recorded: kept + changes.addedRecordedValues)
        for (id, created) in activities where created.records.contains(where: removed.contains) {
            retired.append(created.listeners)
            activities[id] = created.removing(removed)
        }
    }
}

extension ActivityListeners.ListenerTypes {
    /// Every type `snapshot` records, each with its record.
    fileprivate init(_ snapshot: LinkerSetSnapshot<any DistributedActivityDelegate.Type>) {
        self.init(snapshot: snapshot, recorded: snapshot.recordedValues)
    }
}

extension ActivityListeners.Created {
    /// A new listener of each of `types`, beside its record.
    @MainActor
    fileprivate init(_ types: [RecordedValue<any DistributedActivityDelegate.Type>]) {
        self.init(listeners: types.map { $0.value.init() }, records: types.map(\.record))
    }

    /// These listeners but those of the images unmapped since, copying only the ones kept.
    fileprivate func removing(_ removed: Set<RecordIdentity>) -> Self {
        Self(listeners: listeners.keeping(recordedBy: records, without: removed), records: records.filter { !removed.contains($0) })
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
