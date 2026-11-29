// Isolated to the main actor, as a window procedure runs on the thread that made its window, which
// in a Win32 or WinUI app is the main thread. No SendableMetatype, for the reason
// DistributedAndroidApplicationDelegate gives: a type marked in a module built with
// `-default-isolation MainActor` stays on the main actor.

/// A listener in a feature module that hears a Windows session end: the user logging off, or the
/// system shutting down or restarting.
///
/// One listener of each recorded conforming type is created with `init()` when the app's window
/// procedure forwards its first session message, and kept for the rest of the process's life. The
/// methods take the names of the messages they come from, `WM_QUERYENDSESSION` and
/// `WM_ENDSESSION`, and each has a default, so a listener implements only the ones it needs. The
/// order in which listeners hear an event is unspecified.
@MainActor
public protocol DistributedWindowsSessionDelegate {
    /// Creates the listener, once per process.
    init()

    /// Called when Windows asks whether the session may end.
    ///
    /// Every listener is asked, and the session may end only if every one of them allows it. A
    /// listener that refuses keeps the session going only until the user overrides it, and not at
    /// all when `reasons` holds ``EndSessionReasons/critical``.
    ///
    /// - Parameter reasons: Why the session is ending; empty for a shutdown or restart.
    /// - Returns: Whether the session may end.
    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool

    /// Called once Windows has decided whether the session ends.
    ///
    /// When `ending` is true, the session may end at any time after the window procedure returns,
    /// so a listener finishes its work (saving state, flushing a log) before it returns.
    ///
    /// - Parameters:
    ///   - ending: Whether the session is ending: false when a refusal kept it going.
    ///   - reasons: Why the session is ending; empty for a shutdown or restart.
    func onEndSession(_ ending: Bool, reasons: EndSessionReasons)
}

extension DistributedWindowsSessionDelegate {
    /// Allows the session to end.
    ///
    /// - Parameter reasons: Why the session is ending.
    /// - Returns: `true`.
    public func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool { true }

    /// Does nothing.
    ///
    /// - Parameters:
    ///   - ending: Whether the session is ending.
    ///   - reasons: Why the session is ending.
    public func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {}
}
