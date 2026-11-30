import LinkerSetsRuntime

// The same types are in LifecycleListeners and AndroidListeners: copies cost less than a module every
// family would depend on for them.

/// The listeners one family has created, each from a record, and the snapshot of the records read
/// so far, which tells whether an image has been loaded or unloaded since.
struct CreatedListeners<Metatype, Listener> {
    /// Every listener events reach: the first read's, then each later image's, in the order they
    /// were created.
    private(set) var listeners: [Listener]
    /// The record each listener was created from, at the listener's index.
    // Beside the listeners rather than paired with each one, so finding an unmapped image's
    // listeners reads records alone and never copies a listener.
    private var records: [RecordIdentity]
    /// Every array of listeners that held one of an image the loader has unmapped since, whole.
    // Kept whole rather than released or filtered: copying or destroying a listener of an unmapped
    // image runs its type's value witnesses (a struct's copy as much as a class's deinit), whose
    // code went with the image. The new array copies only the listeners still mapped, by index.
    private var retired: [[Listener]]
    private var snapshot: LinkerSetSnapshot<Metatype>
}

/// Listeners about to be created: those kept, with the snapshot the new types were read at, and
/// the types to create one listener of each.
struct PendingListeners<Metatype, Listener> {
    /// The listeners kept, those of the images still mapped, and the snapshot of now, so a read
    /// before the new listeners join finds nothing loaded since.
    let kept: CreatedListeners<Metatype, Listener>
    /// Each type to create a listener of, with its record, in the order read.
    let types: [RecordedValue<Metatype>]
}

extension CreatedListeners {
    /// One listener of each type `set` records, created now.
    ///
    /// - Parameters:
    ///   - set: The records to read, every loaded image's.
    ///   - create: Makes the listener of one recorded type.
    /// - Complexity: O(*n*) in the records of every kind.
    @MainActor
    init(_ set: LinkerSet<Metatype>, creatingEach create: @MainActor (Metatype) -> Listener) {
        self = Self.reading(set).created(creatingEach: create)
    }

    /// No listener yet, and every type `set` records, to create.
    ///
    /// - Parameter set: The records to read, every loaded image's.
    /// - Complexity: O(*n*) in the records of every kind.
    static func reading(_ set: LinkerSet<Metatype>) -> PendingListeners<Metatype, Listener> {
        let snapshot = set.snapshot
        return PendingListeners(kept: Self(listeners: [], records: [], retired: [], snapshot: snapshot), types: snapshot.recordedValues)
    }

    /// These listeners after the images loaded and unloaded since they were read: a new listener
    /// of each type a newly loaded image records, after the ones already created, which are kept,
    /// and none of an image the loader has unmapped since. `nil` when the loader has loaded and
    /// unloaded nothing since.
    ///
    /// - Parameters:
    ///   - set: The records these listeners were created from.
    ///   - create: Makes the listener of one recorded type.
    /// - Complexity: O(1) when nothing was loaded or unloaded on platforms whose loader counts its
    ///   loads (every one but Windows and Android before 11); otherwise O(*m* + *n* + *k*) for *m*
    ///   loaded images, *n* records of every kind in the newly loaded ones and *k* listeners.
    @MainActor
    func followingLoads(of set: LinkerSet<Metatype>, creatingEach create: @MainActor (Metatype) -> Listener) -> Self? {
        following(set)?.created(creatingEach: create)
    }

    /// The listeners kept after the images loaded and unloaded since they were read, none of an
    /// image the loader has unmapped since, and the types the newly loaded images record, to create.
    /// `nil` when the loader has loaded and unloaded nothing since.
    ///
    /// - Parameter set: The records these listeners were created from.
    /// - Complexity: As ``followingLoads(of:creatingEach:)``.
    func following(_ set: LinkerSet<Metatype>) -> PendingListeners<Metatype, Listener>? {
        guard let changes = set.changes(since: snapshot) else { return nil }
        let removed = changes.removedRecords
        var kept = self
        kept.snapshot = changes.snapshot
        if records.contains(where: removed.contains) {
            kept.retired.append(listeners)
            kept.listeners = listeners.keeping(recordedBy: records, without: removed)
            kept.records = records.filter { !removed.contains($0) }
        }
        return PendingListeners(kept: kept, types: changes.addedRecordedValues)
    }

    /// These listeners, then `created`, each listener with the record it was created from.
    ///
    /// - Parameter created: The listeners to add, of images still mapped.
    /// - Complexity: O(*k*) in the listeners.
    func appending(_ created: [RecordedValue<Listener>]) -> Self {
        var appended = self
        appended.listeners += created.map(\.value)
        appended.records += created.map(\.record)
        return appended
    }
}

extension PendingListeners {
    /// The kept listeners, then one listener of each of ``types``, created now.
    ///
    /// - Parameter create: Makes the listener of one recorded type.
    /// - Complexity: O(*k*) in the listeners, plus the creations.
    @MainActor
    func created(creatingEach create: @MainActor (Metatype) -> Listener) -> CreatedListeners<Metatype, Listener> {
        kept.appending(types.map { $0.creating(create) })
    }
}

extension RecordedValue {
    /// The listener `create` makes from this record's type, beside the same record.
    @MainActor
    func creating<Listener>(_ create: @MainActor (Value) -> Listener) -> RecordedValue<Listener> {
        RecordedValue<Listener>(record: record, value: create(value))
    }
}
