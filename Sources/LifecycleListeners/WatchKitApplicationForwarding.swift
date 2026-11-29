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

    /// Hands background tasks to every listener, then completes each task that ends with the call
    /// once everyone is done with it.
    ///
    /// Each listener that implements `handle(_:)` gets the whole set. Then the app's delegate and
    /// every listener that conforms to ``DistributedBackgroundTaskHandler`` get it too, through
    /// ``DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)``, all at once on the main
    /// actor. Every task is completed once, after the last of those calls has returned, or as soon
    /// as the listeners' `handle(_:)` have when nobody conforms: a
    /// `WKSnapshotRefreshBackgroundTask` with
    /// `setTaskCompleted(restoredDefaultState:estimatedSnapshotExpiration:userInfo:)`, as restored
    /// to its default state with a snapshot that never expires, and any other task with
    /// `setTaskCompletedWithSnapshot(false)`. The app's own body and the listeners must not
    /// complete those tasks themselves, as WatchKit takes a task's completion once.
    ///
    /// A `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` are
    /// the exceptions: each stays open until its session's events have arrived, so this never
    /// completes them. Whoever owns the session, the app's own body or a listener, keeps the task
    /// and completes it once those events are in, as WatchKit documents.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - backgroundTasks: The tasks, as the system passed them.
    ///   - appDelegate: The app's delegate, which holds the tasks open too when it conforms to
    ///     ``DistributedBackgroundTaskHandler``.
    /// - Complexity: O(*n* + *m*) for *n* listeners and *m* tasks.
    @MainActor
    public func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>, from appDelegate: AnyObject) {
        for listener in listeners { listener.handle?(backgroundTasks) }
        let handlers = ([appDelegate] + listeners.map { $0 as AnyObject }).compactMap { $0 as? any DistributedBackgroundTaskHandler }
        let endingTasks = backgroundTasks.filter { !$0.outlivesHandling }
        guard !handlers.isEmpty else {
            for task in endingTasks { task.complete() }
            return
        }
        // An unstructured task: WatchKit's handle(_:) is synchronous, so nothing can await this
        // work, and the tasks themselves are what tell WatchKit it's done.
        Task { @MainActor in
            await handlers.handleBackgroundTasks(backgroundTasks)
            for task in endingTasks { task.complete() }
        }
    }
}

extension [any DistributedBackgroundTaskHandler] {
    /// Hands the tasks to every handler at once, and returns once the last of them has.
    ///
    /// At once rather than in turn, so a handler that waits for another's work can't hold it up.
    fileprivate func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        // A plain closure, not `{ @MainActor in … }`: the handler's method is main-actor isolated,
        // so awaiting it hops there anyway. Annotating the closure crashed Swift 6.4.2's
        // region-isolation checker, and on its own it fails with SendingClosureRisksDataRace in
        // 6.4.2 and 6.4.3 (DAL-27).
        await withDiscardingTaskGroup { group in
            for handler in self { group.addTask { await handler.handleBackgroundTasks(backgroundTasks) } }
        }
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
