// The call a window procedure makes with each message, which forwards the two session messages to
// the listeners. Only Windows has window procedures; the listeners and how their answers combine
// are SessionListeners', which every platform builds and tests.

#if os(Windows)
import WinSDK

// The listeners the window procedure forwards to. A global, because Windows calls a window
// procedure as a C function with no Swift instance to hold them. Isolated to the main actor rather
// than behind a Mutex: windowProcedure is main-actor, as the listeners are, and they aren't
// Sendable.
@MainActor private var sessions = SessionListeners()

extension SessionListeners {
    /// Forwards `WM_QUERYENDSESSION` and `WM_ENDSESSION` to every session listener, and answers
    /// what the window procedure returns for them.
    ///
    /// Call it from the window procedure of the app's main top-level window, or from a subclass
    /// procedure (`SetWindowSubclass`) on a WinUI window's `HWND`, with every message, and return
    /// the result when there is one:
    ///
    /// ```swift
    /// func mainWindowProcedure(_ window: HWND?, _ message: UINT, _ wParam: WPARAM, _ lParam: LPARAM) -> LRESULT {
    ///     // The window was created on the main thread, whose messages this procedure handles.
    ///     if let result = MainActor.assumeIsolated({ SessionListeners.windowProcedure(message, wParam, lParam) }) {
    ///         return result
    ///     }
    ///     return DefWindowProcW(window, message, wParam, lParam)
    /// }
    /// ```
    ///
    /// The first session message creates the listeners, and each later one creates those of the
    /// modules loaded with `dlopen` since (``SessionListeners/created()``). For `WM_QUERYENDSESSION` every listener is
    /// asked, and the result is `TRUE` only if every one allows the session to end. For
    /// `WM_ENDSESSION` every listener hears whether the session is ending, and the result is 0.
    ///
    /// Windows sends the messages to every top-level window, so forward them from one: from two,
    /// each listener would hear each message twice.
    ///
    /// - Parameters:
    ///   - message: The message the window procedure received.
    ///   - wParam: Its `wParam`: for `WM_ENDSESSION`, whether the session is ending.
    ///   - lParam: Its `lParam`: for both messages, the `ENDSESSION_` flags.
    /// - Returns: What the window procedure returns for a session message, or `nil` for any other
    ///   message, which the window procedure handles itself.
    /// - Complexity: O(*n*) in the listeners, in the program's LinkerSets records the first time,
    ///   in the loaded modules after it, and in the records of the modules loaded since the last
    ///   message.
    @MainActor
    public static func windowProcedure(_ message: UINT, _ wParam: WPARAM, _ lParam: LPARAM) -> LRESULT? {
        switch message {
        case UINT(WM_QUERYENDSESSION):
            // TRUE and FALSE: WinSDK's macros of them aren't imported into Swift.
            return createdSessions().onQueryEndSession(EndSessionReasons(lParam)) ? 1 : 0
        case UINT(WM_ENDSESSION):
            createdSessions().onEndSession(wParam != 0, reasons: EndSessionReasons(lParam))
            return 0
        default:
            return nil
        }
    }

    /// The listeners, created first if no message has created them yet, with those of the modules
    /// loaded since the last message.
    ///
    /// A listener's code (its init(), its answer) can pump messages, through a dialog say, and so
    /// call this procedure again before it returns. So the global is only ever read or assigned
    /// whole, never accessed across a listener's code, where the inner call's access would overlap
    /// and trap: the listeners are created into a local and assigned once every init() returns,
    /// and each message is forwarded through a copy.
    ///
    /// A message pumped while the listeners are being created finds them marked so, and is
    /// answered by the listeners created before, none the first time: with none, the session may
    /// end, and no one hears the end. Creating a second set would give a type two instances, where
    /// it has one for the process's life.
    @MainActor
    fileprivate static func createdSessions() -> SessionListeners {
        let current = sessions
        guard !current.isCreating else { return current }
        sessions = current.creating
        let created = current.created()
        sessions = created
        return created
    }
}

extension EndSessionReasons {
    /// The reasons a session message's `lParam` holds.
    fileprivate init(_ lParam: LPARAM) {
        // The flags are the low 32 bits: ENDSESSION_LOGOFF is 0x80000000.
        self.init(rawValue: UInt32(truncatingIfNeeded: lParam))
    }
}
#endif
