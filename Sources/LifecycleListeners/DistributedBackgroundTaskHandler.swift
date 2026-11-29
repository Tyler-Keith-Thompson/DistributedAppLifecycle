#if os(watchOS)
import WatchKit

/// An application delegate listener, or the app's own delegate, that keeps working on WatchKit
/// background tasks after `handle(_:)` returns.
///
/// Conform a listener marked `@DistributedAppDelegate`, or the delegate marked
/// `@DistributeAppDelegates`, to hold the tasks open until its work is done. After every
/// listener's `handle(_:)` has returned, the forwarding calls
/// ``handleBackgroundTasks(_:)`` on the app's delegate and on every listener that conforms, all at
/// once on the main actor, and completes each task once, after the last of them returns. While
/// nobody conforms, the tasks are completed as soon as `handle(_:)` returns.
///
/// ```swift
/// @DistributedAppDelegate
/// final class SyncListener: NSObject, WKApplicationDelegate, DistributedBackgroundTaskHandler {
///     func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
///         if backgroundTasks.contains(where: { $0 is WKApplicationRefreshBackgroundTask }) {
///             await store.sync()  // No setTaskCompletedWithSnapshot(_:): the forwarding calls it.
///         }
///     }
/// }
/// ```
///
/// A `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` are
/// handed over too, but the forwarding never completes them: whoever owns the session completes
/// each once its events are in.
@MainActor
public protocol DistributedBackgroundTaskHandler: AnyObject, Sendable {
    /// Works on the background tasks the system handed the app, returning once that work is done.
    ///
    /// The forwarding completes each task after this and every other party's call has returned,
    /// so the work it holds a task open for must be done by then. It mustn't complete the tasks
    /// itself, as WatchKit takes a task's completion once.
    ///
    /// - Parameter backgroundTasks: The tasks, as the system passed them to `handle(_:)`.
    func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async
}
#endif
