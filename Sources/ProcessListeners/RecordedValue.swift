import LinkerSetsRuntime

// The same few lines are in LifecycleListeners, AndroidListeners and WindowsListeners: copies cost
// less than a module every family would depend on for them.

/// A value one record produced, beside the record's identity, so a value can be dropped once the
/// image holding its record is unmapped.
struct RecordedValue<Value> {
    /// The record the value came from.
    let record: RecordIdentity
    /// The record's value.
    let value: Value
}

/// What tells a record from every other record mapped at the same time: its kind, its context and
/// its accessor's address, which is in the record's own image.
///
/// `LinkerSetChanges.removed` names the records of unmapped images, which must never be asked for a
/// value, and `addedValues` leaves out the records that store another type, so its values can't be
/// matched to records by position: an identity is how a value is matched to its record.
struct RecordIdentity: Hashable {
    let kind: UInt32
    let context: UInt
    let accessor: UInt

    init(_ record: LinkerSetRecord) {
        kind = record.kind.rawValue
        context = record.context
        // An address only, never called through: two records the optimizer gave one accessor store
        // the same value, in the same image, so matching both is right.
        accessor = UInt(bitPattern: record.accessor.map { unsafeBitCast($0, to: Int.self) } ?? 0)
    }
}

extension RecordedValue {
    /// The value `record` produces as a `Value`, or `nil` when it stores another type.
    init?(_ record: LinkerSetRecord) {
        guard let value = try? record.value(as: Value.self) else { return nil }
        self.init(record: RecordIdentity(record), value: value)
    }
}

extension Array {
    /// The elements whose record, the one at the same index of `records`, isn't in `removed`, in
    /// order.
    ///
    /// Each element kept is copied by its index, and no other is touched: an element an unmapped
    /// image made can't be copied or destroyed, as its type's value witnesses went with the image.
    ///
    /// - Parameters:
    ///   - records: The record of each element, at the element's index.
    ///   - removed: The records of the images unmapped since.
    /// - Complexity: O(*n*) in the elements.
    func keeping(recordedBy records: [RecordIdentity], without removed: Set<RecordIdentity>) -> [Element] {
        records.indices.filter { !removed.contains(records[$0]) }.map { self[$0] }
    }
}

extension LinkerSetSnapshot {
    /// The value of each record that produces a `Value`, with its record, in the order of `records`.
    ///
    /// - Complexity: O(*n*) in the snapshot's records.
    var recordedValues: [RecordedValue<Value>] {
        records.compactMap(RecordedValue.init)
    }
}

extension LinkerSetChanges {
    /// The value of each added record that produces a `Value`, with its record, in the order of
    /// `added`.
    ///
    /// - Complexity: O(*n*) in the added records.
    var addedRecordedValues: [RecordedValue<Value>] {
        added.compactMap(RecordedValue.init)
    }

    /// The identities of the records of the images unmapped since the snapshot.
    ///
    /// - Complexity: O(*n*) in the removed records.
    var removedRecords: Set<RecordIdentity> {
        Set(removed.map(RecordIdentity.init))
    }
}
