import LifecycleKinds
import LinkerSetsRuntime

/// The Windows session listeners: one of each recorded type, created when the window procedure
/// forwards its first session message and kept for the rest of the process's life.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct SessionListeners {
    /// How far the listeners are made: an enum, so "being created" and "created" can't both hold.
    private enum State {
        case uncreated
        // The window procedure marks its listeners as being created before any init() runs, so a
        // message an init() pumps finds them so and makes no second set.
        case creating
        case created([any DistributedWindowsSessionDelegate])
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

    /// Whether the listeners are yet to be created: neither created nor being created.
    package var isUncreated: Bool {
        guard case .uncreated = state else { return false }
        return true
    }

    /// These listeners, marked as being created: until the created value replaces it, it has no
    /// listeners, so a query is allowed and asks no one, and an end reaches none.
    package var creating: SessionListeners {
        var marked = self
        marked.state = .creating
        return marked
    }

    /// These listeners with one listener of each recorded type created, or these listeners if
    /// they're created already.
    ///
    /// The window procedure calls this before the first message it forwards.
    ///
    /// - Returns: The listeners, created.
    /// - Complexity: O(*n*) in the records of every kind if not yet created, O(1) otherwise.
    @MainActor
    package func created() -> SessionListeners {
        if case .created = state { return self }
        var made = self
        made.state = .created(LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: kind).values.map { $0.init() })
        return made
    }

    /// Asks every listener whether the session may end, and answers whether all of them allow it.
    ///
    /// Every listener is asked, those after a refusal too: a listener only listens, and can't keep
    /// another from hearing the question. With no listeners, or none created yet (being created
    /// included), the answer is `true`.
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
    /// The listeners created so far: none before they're created, or while they're being created.
    fileprivate var listeners: [any DistributedWindowsSessionDelegate] {
        guard case .created(let listeners) = state else { return [] }
        return listeners
    }
}
