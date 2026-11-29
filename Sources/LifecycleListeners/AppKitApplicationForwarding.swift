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
#endif
