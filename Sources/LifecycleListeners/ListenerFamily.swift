import LinkerSetsRuntime

#if !canImport(UIKit) && canImport(AppKit)
import AppKit
#endif

/// The listeners recorded under one LinkerSets kind, each created once and kept for the process's
/// life.
///
/// A family reads every record of its kind that stores a listener type, creates one listener from
/// each type the first time ``listeners`` is read, and returns those same instances on every later
/// read. A module loaded later with `dlopen` joins on the next read: its listeners are created
/// then, and hear the events forwarded after it, never the ones before. Such a module must link
/// the module declaring its listener protocol dynamically, sharing the program's copy: a module
/// that links a copy of its own records that copy's protocol's metatypes, which the family never
/// matches, so its listeners are never created. Families with the same kind, record type and
/// listener type share their listeners.
///
/// The order of ``listeners`` is the linker's, which nobody chooses: don't rely on it.
public struct ListenerFamily<Listener>: Sendable {
    /// The LinkerSets kind of this family's records.
    public let kind: LinkerSetKind

    /// What tells this family's listeners, and its other state, from another family's.
    let key: ListenerFamilyKey
    private let createAll: @MainActor @Sendable () -> [Listener]
    private let followLoads: @MainActor @Sendable () -> [Listener]

    #if !canImport(UIKit) && canImport(AppKit)
    /// What gets AppKit's one reply to a should-terminate that waited: the app itself, unless an
    /// init says otherwise. A closure, so the app is reached only when a reply is due.
    var terminationReplier: @MainActor @Sendable () -> any TerminationReplier = { NSApplication.shared }
    #endif

    /// The family of listeners recorded under `kind`, each record storing a `Metatype`.
    ///
    /// - Parameters:
    ///   - kind: The kind the listeners' records carry.
    ///   - metatype: The type each record stores, exactly: an existential metatype such as
    ///     `any DistributedApplicationDelegate.Type`. A record of `kind` that stores another type
    ///     is left out.
    ///   - create: Makes the listener of one recorded type, called once per type.
    package init<Metatype>(
        kind: LinkerSetKind,
        reading metatype: Metatype.Type,
        creatingEach create: @escaping @MainActor @Sendable (Metatype) -> Listener
    ) {
        self.kind = kind
        let key = ListenerFamilyKey(kind: kind.rawValue, metatype: ObjectIdentifier(metatype), listener: ObjectIdentifier(Listener.self))
        self.key = key
        let set = LinkerSet<Metatype>(kind: kind)
        createAll = { set.values.map(create) }
        followLoads = {
            // The key holds `Metatype`'s and `Listener`'s identities, and only a family of that key
            // writes its entry, so the cast never fails.
            let stored = createdListeners[key] as? CreatedListeners<Metatype, Listener>
            let pending: PendingListeners<Metatype, Listener>
            if let stored {
                guard let following = stored.following(set) else { return stored.listeners }
                pending = following
            } else {
                pending = CreatedListeners.reading(set)
            }
            // Stored before any listener is created, as Windows' session listeners are marked as
            // being created: an init that reads this family finds nothing loaded since and gets the
            // listeners before these, rather than creating these a second time.
            createdListeners[key] = pending.kept
            let created = pending.types.map { $0.creating(create) }
            // The entry read again rather than `pending.kept`: a read inside an init may have taken
            // in an image loaded since, which these join after.
            let current = createdListeners[key] as? CreatedListeners<Metatype, Listener> ?? pending.kept
            let joined = current.appending(created)
            createdListeners[key] = joined
            return joined.listeners
        }
    }

    /// One listener of each type recorded under ``kind``, created on the first read, and one of
    /// each type a module loaded since records.
    ///
    /// The first read walks every loaded image's records and creates each listener. A later read
    /// returns the same instances, and reads no records unless the loader has loaded or unloaded an
    /// image since the last one: then it reads only the new images' records, and creates a listener
    /// of each type they record, after the others. A listener whose image was unloaded is left
    /// out. A family with no records is empty.
    ///
    /// - Complexity: O(*n*) in the records of every kind on the first read. After it, O(1) while
    ///   nothing is loaded or unloaded, on every platform but Windows and Android before 11, where
    ///   it is O(*m*) in the loaded images; a read after a load is O(*m* + *n* + *k*) for *n* records
    ///   of every kind in the new images and *k* listeners.
    @MainActor public var listeners: [Listener] {
        followLoads()
    }

    /// One new listener of each type recorded under ``kind``, created on every call and kept by
    /// nothing but the caller, for listeners that live shorter than the process (one scene's).
    ///
    /// Each call reads the records again rather than keeping the types: a family is read this way
    /// once per scene that connects, which happens rarely, and a read is linear in the records.
    ///
    /// - Complexity: O(*n*) in the records of every kind.
    @MainActor package func makeListeners() -> [Listener] {
        createAll()
    }
}

/// What tells one family's listeners from another's: the kind, the type its records store and the
/// type of its listeners.
struct ListenerFamilyKey: Hashable, Sendable {
    let kind: UInt32
    let metatype: ObjectIdentifier
    let listener: ObjectIdentifier
}

// Isolated to the main actor rather than kept behind a Mutex: lifecycle listeners are main-actor
// delegates that aren't Sendable, which a Mutex would have to hand out of its lock to any thread,
// and every lifecycle event arrives on the main thread anyway. The charter's D8 requires
// main-actor listeners, so there is no off-main-actor listener a Mutex would serve.
// The values are `CreatedListeners<Metatype, Listener>` for each key's own types; a dictionary of
// `Any` because a generic type can't have a static stored property of its own.
@MainActor private var createdListeners: [ListenerFamilyKey: Any] = [:]
