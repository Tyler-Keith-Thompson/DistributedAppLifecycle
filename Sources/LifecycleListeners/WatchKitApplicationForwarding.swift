#if os(watchOS)
import WatchKit

// One function per method rather than one taking a closure over the listener: each is what an
// expansion calls by name, and the method each calls is the one its name says.

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Tells every listener that implements `applicationDidFinishLaunching()` that launch has
    /// finished.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidFinishLaunching() {
        for listener in listeners { listener.applicationDidFinishLaunching?() }
    }

    /// Tells every listener that implements `applicationDidBecomeActive()` that the app became
    /// active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidBecomeActive() {
        for listener in listeners { listener.applicationDidBecomeActive?() }
    }

    /// Tells every listener that implements `applicationWillResignActive()` that the app is about
    /// to stop being active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillResignActive() {
        for listener in listeners { listener.applicationWillResignActive?() }
    }

    /// Tells every listener that implements `applicationDidEnterBackground()` that the app is now
    /// in the background.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidEnterBackground() {
        for listener in listeners { listener.applicationDidEnterBackground?() }
    }

    /// Tells every listener that implements `applicationWillEnterForeground()` that the app is
    /// about to enter the foreground.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillEnterForeground() {
        for listener in listeners { listener.applicationWillEnterForeground?() }
    }

    /// Hands background tasks to every listener, then completes each task that ends with the call.
    ///
    /// Each listener that implements `handle(_:)` gets the whole set. Once all of them have
    /// returned, every task is completed once: a `WKSnapshotRefreshBackgroundTask` with
    /// `setTaskCompleted(restoredDefaultState:estimatedSnapshotExpiration:userInfo:)`, as restored
    /// to its default state with a snapshot that never expires, and any other task with
    /// `setTaskCompletedWithSnapshot(false)`. The app's own body and the listeners must not
    /// complete those tasks themselves, as WatchKit takes a task's completion once, and their work
    /// must be done by the time `handle(_:)` returns.
    ///
    /// A `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` are
    /// the exceptions: each stays open until its session's events have arrived, so this never
    /// completes them. Whoever owns the session, the app's own body or a listener, keeps the task
    /// and completes it once those events are in, as WatchKit documents.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter backgroundTasks: The tasks, as the system passed them.
    /// - Complexity: O(*n* + *m*) for *n* listeners and *m* tasks.
    @MainActor
    public func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
        for listener in listeners { listener.handle?(backgroundTasks) }
        for task in backgroundTasks where !task.outlivesHandling { task.complete() }
    }
}

extension WKRefreshBackgroundTask {
    /// Whether the task stays open after `handle(_:)` returns: a URL session's or Watch
    /// Connectivity's, whose events arrive later and which the session's owner completes.
    fileprivate var outlivesHandling: Bool {
        self is WKURLSessionRefreshBackgroundTask || self is WKWatchConnectivityRefreshBackgroundTask
    }

    /// Tells WatchKit the task is done, in the way its kind needs: a snapshot task as restored to
    /// the default state, with no date to replace the snapshot by, and any other without asking
    /// for a snapshot.
    fileprivate func complete() {
        if let snapshot = self as? WKSnapshotRefreshBackgroundTask {
            snapshot.setTaskCompleted(restoredDefaultState: true, estimatedSnapshotExpiration: .distantFuture, userInfo: nil)
        } else {
            setTaskCompletedWithSnapshot(false)
        }
    }
}
#endif
