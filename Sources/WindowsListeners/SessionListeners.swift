import LifecycleKinds
import LinkerSetsRuntime

/// The Windows session listeners: one of each recorded type, created when the window procedure
/// forwards its first session message and kept for the rest of the process's life.
///
/// A listener module loaded with `dlopen` after that joins at the next session message: its
/// listeners are created then, and hear that message and the ones after, never the ones before.
/// Such a module must link the module declaring ``DistributedWindowsSessionDelegate`` dynamically,
/// sharing the program's copy: a module that links a copy of its own records that copy's
/// protocol's metatypes, which are never matched, so its listeners are never created.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct SessionListeners {
    /// How far the listeners are made: an enum, so "being created" and "created" can't both hold.
    private enum State {
        case uncreated
        // The window procedure marks its listeners as being created before any init() runs, so a
        // message an init() pumps finds them so and makes no second set. They keep the listeners
        // created before, none the first time.
        case creating(CreatedListeners<any DistributedWindowsSessionDelegate.Type, any DistributedWindowsSessionDelegate>?)
        case created(CreatedListeners<any DistributedWindowsSessionDelegate.Type, any DistributedWindowsSessionDelegate>)
    }

    private let kind: LinkerSetKind
    private var state = State.uncreated

    /// The types of every session listener in the program: those whose records carry
    /// `LifecycleKind.windowsSessionDelegate`, one of each of which is created with the first
    /// session message.
    ///
    /// A test in the app's test target, which links the same modules, can check that a module's
    /// listener is among them, and so that its module is linked. The order is the linker's, so
    /// compare with `contains` rather than against a whole list.
    ///
    /// - Complexity: O(*n*) in the program's LinkerSets records, read anew on every access.
    public static var listenerTypes: [any DistributedWindowsSessionDelegate.Type] {
        LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.windowsSessionDelegate)).values
    }

    /// The session listeners, not created yet, of kind `LifecycleKind.windowsSessionDelegate`.
    package init() {
        self.init(kind: LinkerSetKind(rawValue: LifecycleKind.windowsSessionDelegate))
    }

    /// The session listeners, not created yet, whose records carry `kind`, each storing
    /// `any DistributedWindowsSessionDelegate.Type`.
    ///
    /// - Parameter kind: The kind the listeners' records carry.
    package init(kind: LinkerSetKind) {
        self.kind = kind
    }

    /// Whether the listeners are marked as being created (``creating``), until the created value
    /// replaces them.
    package var isCreating: Bool {
        guard case .creating = state else { return false }
        return true
    }

    /// These listeners, marked as being created: until the created value replaces it, it has the
    /// listeners created before and no others, none the first time, so a query before the first
    /// creation is allowed and asks no one, and an end reaches none.
    package var creating: SessionListeners {
        var marked = self
        marked.state = .creating(createdListeners)
        return marked
    }

    /// These listeners with one listener of each recorded type created, and one of each type a
    /// module loaded since they were created records, after the others, which it keeps. A listener
    /// whose module was unloaded since is left out.
    ///
    /// The window procedure calls this before each session message it forwards.
    ///
    /// - Returns: The listeners, created.
    /// - Complexity: O(*n*) in the records of every kind if not yet created. After it, O(*m*) in the
    ///   loaded images when nothing was loaded or unloaded, as Windows' loader counts no loads;
    ///   otherwise O(*m* + *n* + *k*) for *n* records of every kind in the newly loaded images and
    ///   *k* listeners.
    @MainActor
    package func created() -> SessionListeners {
        let set = LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: kind)
        let listeners = createdListeners.map { created in created.followingLoads(of: set) { $0.init() } ?? created }
            ?? CreatedListeners(set) { $0.init() }
        var made = self
        made.state = .created(listeners)
        return made
    }

    /// Asks every listener whether the session may end, and answers whether all of them allow it.
    ///
    /// Every listener is asked, those after a refusal too: a listener only listens, and can't keep
    /// another from hearing the question. With no listeners, or none created yet (being created for
    /// the first time included), the answer is `true`.
    ///
    /// - Parameter reasons: Why the session is ending.
    /// - Returns: Whether every listener allows the session to end.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        var allowed = true
        for listener in listeners {
            // The listener first, so a refusal before it doesn't skip it.
            allowed = listener.onQueryEndSession(reasons) && allowed
        }
        return allowed
    }

    /// Tells every listener whether the session is ending.
    ///
    /// - Parameters:
    ///   - ending: Whether the session is ending.
    ///   - reasons: Why the session is ending.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        for listener in listeners { listener.onEndSession(ending, reasons: reasons) }
    }
}

extension SessionListeners {
    /// The listeners created so far: none before they're first created.
    fileprivate var listeners: [any DistributedWindowsSessionDelegate] {
        createdListeners?.listeners ?? []
    }

    /// The listeners created so far, with their records, or `nil` before they're first created.
    fileprivate var createdListeners: CreatedListeners<any DistributedWindowsSessionDelegate.Type, any DistributedWindowsSessionDelegate>? {
        switch state {
        case .uncreated: nil
        case .creating(let listeners): listeners
        case .created(let listeners): listeners
        }
    }
}
