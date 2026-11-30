import LinkerSetsRuntime

/// The process listeners a run has created, each from a record, and the snapshot of the records
/// read so far, which tells whether an image has been loaded or unloaded since.
struct CreatedListeners {
    /// Every listener events reach: the start's, then each later image's, in the order they were
    /// created.
    private(set) var listeners: [any DistributedProcessDelegate]
    /// The record each listener was created from, at the listener's index.
    // Beside the listeners rather than paired with each one, so finding an unmapped image's
    // listeners reads records alone and never copies a listener.
    private var records: [RecordIdentity]
    private var snapshot: LinkerSetSnapshot<any DistributedProcessDelegate.Type>
}

extension CreatedListeners {
    /// One listener of each type `set` records, every one created before this returns.
    ///
    /// - Parameter set: The records to read, every loaded image's.
    /// - Complexity: O(*n*) in the records of every kind.
    init(_ set: LinkerSet<any DistributedProcessDelegate.Type>) async {
        snapshot = set.snapshot
        let created = await snapshot.recordedValues.created()
        listeners = created.map(\.value)
        records = created.map(\.record)
    }

    /// The images loaded and unloaded since these listeners were read, or `nil` when the loader has
    /// loaded and unloaded nothing since.
    ///
    /// Synchronous, so a caller with nothing to follow doesn't suspend: it awaits ``following(_:)``
    /// only for changes.
    ///
    /// - Parameter set: The records these listeners were created from.
    /// - Complexity: O(1) on platforms whose loader counts its loads (every one but Windows and
    ///   Android before 11); otherwise O(*m* + *n*) for *m* loaded images and *n* records of every
    ///   kind in the newly loaded ones.
    func changes(in set: LinkerSet<any DistributedProcessDelegate.Type>) -> LinkerSetChanges<any DistributedProcessDelegate.Type>? {
        set.changes(since: snapshot)
    }

    /// These listeners after `changes`: a new listener of each type a newly loaded image records,
    /// after the ones already created, which are kept, and none of an image the loader has
    /// unmapped since.
    ///
    /// - Parameter changes: What ``changes(in:)`` returned for these listeners.
    /// - Complexity: O(*n* + *k*) for *n* records in the newly loaded images and *k* listeners.
    func following(_ changes: LinkerSetChanges<any DistributedProcessDelegate.Type>) async -> Self {
        let removed = changes.removedRecords
        var next = self
        next.snapshot = changes.snapshot
        if records.contains(where: removed.contains) {
            RetiredListeners.keep(listeners)
            next.listeners = listeners.keeping(recordedBy: records, without: removed)
            next.records = records.filter { !removed.contains($0) }
        }
        let added = await changes.addedRecordedValues.created()
        next.listeners += added.map(\.value)
        next.records += added.map(\.record)
        return next
    }
}

/// An array of listeners that held one of an image the loader has unmapped, kept whole for the
/// rest of the process.
// Never released, rather than kept in a field as the main-actor families do: those live in globals
// for the process's life, but a run's listeners are its locals, which end with the run, while
// copying or destroying a listener of an unmapped image runs its type's value witnesses (a struct's
// copy as much as a class's deinit), whose code went with the image.
private final class RetiredListeners: Sendable {
    let listeners: [any DistributedProcessDelegate]

    private init(_ listeners: [any DistributedProcessDelegate]) {
        self.listeners = listeners
    }

    /// Keeps `listeners`, the array as it is, until the process ends.
    static func keep(_ listeners: [any DistributedProcessDelegate]) {
        _ = Unmanaged.passRetained(RetiredListeners(listeners))
    }
}

extension Array where Element == RecordedValue<any DistributedProcessDelegate.Type> {
    /// A listener of each recorded type, beside its record, created one after another.
    fileprivate func created() async -> [RecordedValue<any DistributedProcessDelegate>] {
        var created: [RecordedValue<any DistributedProcessDelegate>] = []
        for recorded in self {
            created.append(RecordedValue(record: recorded.record, value: await recorded.value.init()))
        }
        return created
    }
}
