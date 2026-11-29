import LinkerSetsRuntime

#if !canImport(UIKit) && canImport(AppKit)
import AppKit
#endif

/// The listeners recorded under one LinkerSets kind, each created once and kept for the process's
/// life.
///
/// A family reads every record of its kind that stores a listener type, creates one listener from
/// each type the first time ``listeners`` is read, and returns those same instances on every later
/// read. Families with the same kind, record type and listener type share their listeners.
///
/// The order of ``listeners`` is the linker's, which nobody chooses: don't rely on it.
public struct ListenerFamily<Listener>: Sendable {
    /// The LinkerSets kind of this family's records.
    public let kind: LinkerSetKind

    /// What tells this family's listeners, and its other state, from another family's.
    let key: ListenerFamilyKey
    private let createAll: @MainActor @Sendable () -> [Listener]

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
        key = ListenerFamilyKey(kind: kind.rawValue, metatype: ObjectIdentifier(metatype), listener: ObjectIdentifier(Listener.self))
        createAll = { LinkerSet<Metatype>(kind: kind).values.map(create) }
    }

    /// One listener of each type recorded under ``kind``, created on the first read.
    ///
    /// The first read walks every loaded image's records and creates each listener; later reads
    /// return the same instances without reading the records again. A family with no records is
    /// empty.
    ///
    /// - Complexity: O(*n*) in the records of every kind on the first read, O(1) after it.
    @MainActor public var listeners: [Listener] {
        // The key holds `Listener`'s identity, and only a family of that key writes its entry, so
        // the cast never fails.
        if let created = createdListeners[key] as? [Listener] { return created }
        let created = createAll()
        createdListeners[key] = created
        return created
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
// and every lifecycle event arrives on the main thread anyway. Switch to a Mutex over Sendable
// listeners if listeners that run off the main actor are wanted (the charter's open question Q5).
// The values are `[Listener]` for each key's own `Listener`; a dictionary of `Any` because a
// generic type can't have a static stored property of its own.
@MainActor private var createdListeners: [ListenerFamilyKey: Any] = [:]
