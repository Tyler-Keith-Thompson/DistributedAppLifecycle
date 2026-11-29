#if canImport(UIKit) && !os(watchOS)
import UIKit

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Hands a remote notification to the app and every listener, and calls the system's handler
    /// once all of them have called theirs, with the strongest result.
    ///
    /// The app's body and each listener that implements
    /// `application(_:didReceiveRemoteNotification:fetchCompletionHandler:)` get a handler of their
    /// own; one that doesn't implement it counts as reporting `.noData`. The system's handler gets
    /// `.newData` if anyone reported it, else `.failed` if anyone reported it, else `.noData`. A
    /// handler's second call is ignored, and if one is never called, neither is the system's.
    ///
    /// `@DistributeAppDelegates` calls this with the app's own method body.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - userInfo: The notification's payload, as the system passed it.
    ///   - completionHandler: The system's handler.
    ///   - appBody: The app's own method body, given the app's handler.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void,
        appBody: (_ completionHandler: @escaping (UIBackgroundFetchResult) -> Void) -> Void
    ) {
        let group = CompletionGroup(participants: listeners.count + 1, initial: .noData, combine: UIBackgroundFetchResult.strongest, completion: completionHandler)
        // `participants` counts the app, so `handlers` is never empty.
        let handlers = group.handlers
        appBody(handlers[0])
        for (listener, handler) in zip(listeners, handlers.dropFirst()) {
            // A listener without the method reports the weakest result at once, so it never holds
            // the system's handler up.
            let implemented = listener.application?(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: handler) != nil
            if !implemented { handler(.noData) }
        }
    }

    /// Hands a remote notification to the app's async body and then every listener, and returns
    /// the strongest result once all of them are done.
    ///
    /// The async spelling of
    /// `application(_:didReceiveRemoteNotification:fetchCompletionHandler:appBody:)`: it awaits
    /// the app's body before any listener gets the notification, then combines the app's result
    /// with the listeners' as that method does. If a listener never calls its handler, it never
    /// returns.
    ///
    /// `@DistributeAppDelegates` calls this with the app's own method body.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - userInfo: The notification's payload, as the system passed it.
    ///   - appBody: The app's own method body.
    /// - Returns: `.newData` if anyone reported it, else `.failed` if anyone reported it, else
    ///   `.noData`.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        didReceiveRemoteNotification userInfo: [AnyHashable: Any],
        appBody: @MainActor () async -> UIBackgroundFetchResult
    ) async -> UIBackgroundFetchResult {
        let appResult = await appBody()
        // The completion-handler spelling, with the app's part already done, so both spellings
        // combine the same way.
        return await withCheckedContinuation { continuation in
            self.application(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: { continuation.resume(returning: $0) }) { appHandler in
                appHandler(appResult)
            }
        }
    }

    /// Hands a background URL session's events to the app and every listener, and calls the
    /// system's handler once all of them have called theirs.
    ///
    /// The app's body and each listener that implements
    /// `application(_:handleEventsForBackgroundURLSession:completionHandler:)` get a handler of
    /// their own; one that doesn't implement it counts as done. A handler's second call is ignored,
    /// and if one is never called, neither is the system's.
    ///
    /// `@DistributeAppDelegates` calls this with the app's own method body.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - identifier: The session's identifier, as the system passed it.
    ///   - completionHandler: The system's handler.
    ///   - appBody: The app's own method body, given the app's handler.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        completionHandler: @escaping () -> Void,
        appBody: (_ completionHandler: @escaping () -> Void) -> Void
    ) {
        let group = CompletionGroup(participants: listeners.count + 1, initial: (), combine: { _, _ in }, completion: { _ in completionHandler() })
        // `participants` counts the app, so `handlers` is never empty.
        let handlers = group.handlers
        appBody { handlers[0](()) }
        for (listener, handler) in zip(listeners, handlers.dropFirst()) {
            // A listener without the method reports the weakest result at once, so it never holds
            // the system's handler up.
            let implemented = listener.application?(application, handleEventsForBackgroundURLSession: identifier, completionHandler: { handler(()) }) != nil
            if !implemented { handler(()) }
        }
    }

    /// Hands a background URL session's events to the app's async body and then every listener,
    /// and returns once all of them are done.
    ///
    /// The async spelling of
    /// `application(_:handleEventsForBackgroundURLSession:completionHandler:appBody:)`: it awaits
    /// the app's body before any listener gets the events. If a listener never calls its handler,
    /// it never returns.
    ///
    /// `@DistributeAppDelegates` calls this with the app's own method body.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - identifier: The session's identifier, as the system passed it.
    ///   - appBody: The app's own method body.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        handleEventsForBackgroundURLSession identifier: String,
        appBody: @MainActor () async -> Void
    ) async {
        await appBody()
        // The completion-handler spelling, with the app's part already done.
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            self.application(application, handleEventsForBackgroundURLSession: identifier, completionHandler: { continuation.resume() }) { appHandler in
                appHandler()
            }
        }
    }

    // tvOS has no home screen quick actions: UIApplicationShortcutItem and the delegate method are
    // unavailable there.
    #if !os(tvOS)
    /// Hands a home screen quick action to the app and every listener, and calls the system's
    /// handler once all of them have called theirs, with `true` if any of them succeeded.
    ///
    /// Not on tvOS, which has no quick actions.
    ///
    /// The app's body and each listener that implements
    /// `application(_:performActionFor:completionHandler:)` get a handler of their own; one that
    /// doesn't implement it counts as reporting `false`. A handler's second call is ignored, and if
    /// one is never called, neither is the system's.
    ///
    /// `@DistributeAppDelegates` calls this with the app's own method body.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - shortcutItem: The quick action, as the system passed it.
    ///   - completionHandler: The system's handler.
    ///   - appBody: The app's own method body, given the app's handler.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        completionHandler: @escaping (Bool) -> Void,
        appBody: (_ completionHandler: @escaping (Bool) -> Void) -> Void
    ) {
        let group = CompletionGroup(participants: listeners.count + 1, initial: false, combine: { $0 || $1 }, completion: completionHandler)
        // `participants` counts the app, so `handlers` is never empty.
        let handlers = group.handlers
        appBody(handlers[0])
        for (listener, handler) in zip(listeners, handlers.dropFirst()) {
            // A listener without the method reports the weakest result at once, so it never holds
            // the system's handler up.
            let implemented = listener.application?(application, performActionFor: shortcutItem, completionHandler: handler) != nil
            if !implemented { handler(false) }
        }
    }

    /// Hands a home screen quick action to the app's async body and then every listener, and
    /// returns `true` once all of them are done if any of them succeeded.
    ///
    /// The async spelling of `application(_:performActionFor:completionHandler:appBody:)`: it
    /// awaits the app's body before any listener gets the quick action, then combines the app's
    /// result with the listeners' as that method does. If a listener never calls its handler, it
    /// never returns.
    ///
    /// `@DistributeAppDelegates` calls this with the app's own method body.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - shortcutItem: The quick action, as the system passed it.
    ///   - appBody: The app's own method body.
    /// - Returns: Whether the app or any listener performed the quick action.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        performActionFor shortcutItem: UIApplicationShortcutItem,
        appBody: @MainActor () async -> Bool
    ) async -> Bool {
        let appPerformed = await appBody()
        // The completion-handler spelling, with the app's part already done.
        return await withCheckedContinuation { continuation in
            self.application(application, performActionFor: shortcutItem, completionHandler: { continuation.resume(returning: $0) }) { appHandler in
                appHandler(appPerformed)
            }
        }
    }
    #endif
}

extension UIBackgroundFetchResult {
    /// The stronger of two results: new data over a failure over no data.
    @Sendable
    fileprivate static func strongest(_ first: Self, _ second: Self) -> Self {
        // A result this list doesn't name yet loses to every one it does.
        [Self.newData, .failed, .noData].first { $0 == first || $0 == second } ?? first
    }
}
#endif
