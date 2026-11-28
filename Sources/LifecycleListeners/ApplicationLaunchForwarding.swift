#if canImport(UIKit) && !os(watchOS)
import UIKit

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Tells every listener that launch has begun, and combines their answers with the app's.
    ///
    /// Each listener that implements `application(_:willFinishLaunchingWithOptions:)` is called,
    /// whatever the others answer; one that doesn't implement it counts as answering `true`. The
    /// result is `true` only if `appAnswer` and every listener's answer are.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - launchOptions: The launch options, as the system passed them.
    ///   - appAnswer: What the app's own delegate answered, or `true` when it has no such method.
    /// - Returns: Whether the app should go on launching.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?,
        appAnswer: Bool
    ) -> Bool {
        // Every listener answers before the answers are combined, so a `false` never skips one.
        let listenerAnswers = listeners.map { $0.application?(application, willFinishLaunchingWithOptions: launchOptions) ?? true }
        return listenerAnswers.allSatisfy { $0 } && appAnswer
    }

    /// Tells every listener that launch has finished, and combines their answers with the app's.
    ///
    /// Each listener that implements `application(_:didFinishLaunchingWithOptions:)` is called,
    /// whatever the others answer; one that doesn't implement it counts as answering `true`. The
    /// result is `true` only if `appAnswer` and every listener's answer are.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - launchOptions: The launch options, as the system passed them.
    ///   - appAnswer: What the app's own delegate answered, or `true` when it has no such method.
    /// - Returns: Whether the app can handle the launch options.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?,
        appAnswer: Bool
    ) -> Bool {
        // Every listener answers before the answers are combined, so a `false` never skips one.
        let listenerAnswers = listeners.map { $0.application?(application, didFinishLaunchingWithOptions: launchOptions) ?? true }
        return listenerAnswers.allSatisfy { $0 } && appAnswer
    }
}
#endif
