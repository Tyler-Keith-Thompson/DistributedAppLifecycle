#if !canImport(UIKit) && canImport(AppKit)
import AppKit

// One function per method rather than one taking a closure over the listener: each is what an
// expansion calls by name, and the method each calls is the one its name says.

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Tells every listener that implements `applicationWillFinishLaunching(_:)` that launch has
    /// begun.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillFinishLaunching(_ notification: Notification) {
        for listener in listeners { listener.applicationWillFinishLaunching?(notification) }
    }

    /// Tells every listener that implements `applicationDidFinishLaunching(_:)` that launch has
    /// finished.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidFinishLaunching(_ notification: Notification) {
        for listener in listeners { listener.applicationDidFinishLaunching?(notification) }
    }

    /// Tells every listener that implements `applicationWillBecomeActive(_:)` that the app is
    /// about to become active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillBecomeActive(_ notification: Notification) {
        for listener in listeners { listener.applicationWillBecomeActive?(notification) }
    }

    /// Tells every listener that implements `applicationDidBecomeActive(_:)` that the app became
    /// active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidBecomeActive(_ notification: Notification) {
        for listener in listeners { listener.applicationDidBecomeActive?(notification) }
    }

    /// Tells every listener that implements `applicationWillResignActive(_:)` that the app is
    /// about to stop being active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillResignActive(_ notification: Notification) {
        for listener in listeners { listener.applicationWillResignActive?(notification) }
    }

    /// Tells every listener that implements `applicationDidResignActive(_:)` that the app stopped
    /// being active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidResignActive(_ notification: Notification) {
        for listener in listeners { listener.applicationDidResignActive?(notification) }
    }

    /// Tells every listener that implements `applicationWillHide(_:)` that the app is about to be
    /// hidden.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillHide(_ notification: Notification) {
        for listener in listeners { listener.applicationWillHide?(notification) }
    }

    /// Tells every listener that implements `applicationDidHide(_:)` that the app was hidden.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidHide(_ notification: Notification) {
        for listener in listeners { listener.applicationDidHide?(notification) }
    }

    /// Tells every listener that implements `applicationWillUnhide(_:)` that the app is about to
    /// be shown again.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillUnhide(_ notification: Notification) {
        for listener in listeners { listener.applicationWillUnhide?(notification) }
    }

    /// Tells every listener that implements `applicationDidUnhide(_:)` that the app is shown
    /// again.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidUnhide(_ notification: Notification) {
        for listener in listeners { listener.applicationDidUnhide?(notification) }
    }

    /// Tells every listener that implements `applicationWillTerminate(_:)` that the app is about to
    /// end.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter notification: The notice, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillTerminate(_ notification: Notification) {
        for listener in listeners { listener.applicationWillTerminate?(notification) }
    }

    /// Asks every listener whether the app may quit, and combines their replies with the app's.
    ///
    /// Each listener that implements `applicationShouldTerminate(_:)` is asked, even after one has
    /// cancelled; one that doesn't implement it counts as replying `.terminateNow`. The result is
    /// `.terminateCancel` if `appAnswer` or any listener's reply is, else `.terminateLater` if any
    /// of them is, else `.terminateNow`.
    ///
    /// AppKit waits for one `reply(toApplicationShouldTerminate:)`, so when several of them defer
    /// the decision, the first to reply decides for all of them.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - sender: The app, as the system passed it.
    ///   - appAnswer: What the app's own delegate replied, or `.terminateNow` when it has no such
    ///     method.
    /// - Returns: Whether the app quits now, later or not at all.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationShouldTerminate(
        _ sender: NSApplication,
        appAnswer: NSApplication.TerminateReply
    ) -> NSApplication.TerminateReply {
        // Every listener replies before the replies are combined, so a cancel never skips one.
        let listenerAnswers = listeners.map { $0.applicationShouldTerminate?(sender) ?? .terminateNow }
        return NSApplication.TerminateReply.strongest(of: [appAnswer] + listenerAnswers)
    }

    /// Tells every listener that implements `application(_:open:)` that the app was asked to open
    /// files or URLs.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run, and only when the
    /// app's delegate declares the method.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - urls: The files and URLs to open, as the system passed them.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(_ application: NSApplication, open urls: [URL]) {
        for listener in listeners { listener.application?(application, open: urls) }
    }
}

extension NSApplication.TerminateReply {
    /// The strongest of `replies`: a cancel over a later over a now.
    ///
    /// `replies` always holds the app's own reply, so it is never empty.
    fileprivate static func strongest(of replies: [Self]) -> Self {
        // A reply this list doesn't name yet loses to every one it does.
        [Self.terminateCancel, .terminateLater, .terminateNow].first(where: replies.contains) ?? replies.first ?? .terminateNow
    }
}
#endif
