#if canImport(UIKit) && !os(watchOS)
import UIKit

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Asks every listener to open a URL, and combines their answers with the app's.
    ///
    /// Each listener that implements `application(_:open:options:)` is called, even after one has
    /// handled the URL; one that doesn't implement it counts as answering `false`. The result is
    /// `true` if `appAnswer` or any listener's answer is.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - url: The URL to open, as the system passed it.
    ///   - options: The options, as the system passed them.
    ///   - appAnswer: Whether the app's own delegate handled the URL, or `false` when it has no such
    ///     method.
    /// - Returns: Whether the app or any listener handled the URL.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any],
        appAnswer: Bool
    ) -> Bool {
        // Every listener answers before the answers are combined, so a `true` never skips one.
        let listenerAnswers = listeners.map { $0.application?(application, open: url, options: options) ?? false }
        return listenerAnswers.contains(true) || appAnswer
    }

    /// Tells every listener that the app is about to continue a user activity, and combines their
    /// answers with the app's.
    ///
    /// Each listener that implements `application(_:willContinueUserActivityWithType:)` is called,
    /// even after one has answered `true`; one that doesn't implement it counts as answering
    /// `false`. The result is `true`, meaning the app tells the user about the activity rather than
    /// the system, if `appAnswer` or any listener's answer is.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - userActivityType: The activity's type, as the system passed it.
    ///   - appAnswer: What the app's own delegate answered, or `false` when it has no such method.
    /// - Returns: Whether the app or any listener tells the user about the activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        willContinueUserActivityWithType userActivityType: String,
        appAnswer: Bool
    ) -> Bool {
        // Every listener answers before the answers are combined, so a `true` never skips one.
        let listenerAnswers = listeners.map { $0.application?(application, willContinueUserActivityWithType: userActivityType) ?? false }
        return listenerAnswers.contains(true) || appAnswer
    }

    /// Asks every listener to continue a user activity, and combines their answers with the app's.
    ///
    /// Each listener that implements `application(_:continue:restorationHandler:)` is called, even
    /// after one has handled the activity, and each gets `restorationHandler`, so it may be called
    /// once per listener that restores objects. One that doesn't implement the method counts as
    /// answering `false`. The result is `true` if `appAnswer` or any listener's answer is.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - userActivity: The activity to continue, as the system passed it.
    ///   - restorationHandler: The handler that restores objects, as the system passed it.
    ///   - appAnswer: Whether the app's own delegate handled the activity, or `false` when it has no
    ///     such method.
    /// - Returns: Whether the app or any listener handled the activity.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        continue userActivity: NSUserActivity,
        restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void,
        appAnswer: Bool
    ) -> Bool {
        // Every listener answers before the answers are combined, so a `true` never skips one.
        let listenerAnswers = listeners.map { $0.application?(application, continue: userActivity, restorationHandler: restorationHandler) ?? false }
        return listenerAnswers.contains(true) || appAnswer
    }
}
#endif
