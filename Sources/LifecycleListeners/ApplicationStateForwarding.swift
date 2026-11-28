#if canImport(UIKit) && !os(watchOS)
import UIKit

// One function per method rather than one taking a closure over the listener: each is what an
// expansion calls by name, and the method each calls is the one its name says.

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Tells every listener that implements `applicationDidBecomeActive(_:)` that the app became
    /// active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidBecomeActive(_ application: UIApplication) {
        for listener in listeners { listener.applicationDidBecomeActive?(application) }
    }

    /// Tells every listener that implements `applicationWillResignActive(_:)` that the app is about
    /// to stop being active.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillResignActive(_ application: UIApplication) {
        for listener in listeners { listener.applicationWillResignActive?(application) }
    }

    /// Tells every listener that implements `applicationDidEnterBackground(_:)` that the app is now
    /// in the background.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidEnterBackground(_ application: UIApplication) {
        for listener in listeners { listener.applicationDidEnterBackground?(application) }
    }

    /// Tells every listener that implements `applicationWillEnterForeground(_:)` that the app is
    /// about to enter the foreground.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillEnterForeground(_ application: UIApplication) {
        for listener in listeners { listener.applicationWillEnterForeground?(application) }
    }

    /// Tells every listener that implements `applicationWillTerminate(_:)` that the app is about to
    /// end.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationWillTerminate(_ application: UIApplication) {
        for listener in listeners { listener.applicationWillTerminate?(application) }
    }

    /// Tells every listener that implements `applicationDidReceiveMemoryWarning(_:)` that the
    /// system is low on memory.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        for listener in listeners { listener.applicationDidReceiveMemoryWarning?(application) }
    }

    /// Tells every listener that implements `applicationSignificantTimeChange(_:)` that the time
    /// changed significantly, such as at midnight or a time zone change.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationSignificantTimeChange(_ application: UIApplication) {
        for listener in listeners { listener.applicationSignificantTimeChange?(application) }
    }

    /// Tells every listener that implements `applicationProtectedDataWillBecomeUnavailable(_:)`
    /// that protected files are about to be locked.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {
        for listener in listeners { listener.applicationProtectedDataWillBecomeUnavailable?(application) }
    }

    /// Tells every listener that implements `applicationProtectedDataDidBecomeAvailable(_:)` that
    /// protected files can be read again.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameter application: The app, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) {
        for listener in listeners { listener.applicationProtectedDataDidBecomeAvailable?(application) }
    }

    /// Tells every listener that implements `application(_:didDiscardSceneSessions:)` that the user
    /// discarded scene sessions.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - sceneSessions: The discarded sessions, as the system passed them.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        for listener in listeners { listener.application?(application, didDiscardSceneSessions: sceneSessions) }
    }

    /// Tells every listener that implements
    /// `application(_:didFailToContinueUserActivityWithType:error:)` that a user activity couldn't
    /// be continued.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - userActivityType: The activity's type, as the system passed it.
    ///   - error: Why the activity couldn't be continued, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) {
        for listener in listeners { listener.application?(application, didFailToContinueUserActivityWithType: userActivityType, error: error) }
    }

    /// Tells every listener that implements `application(_:didUpdate:)` that a user activity the
    /// app continues was updated.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - userActivity: The updated activity, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) {
        for listener in listeners { listener.application?(application, didUpdate: userActivity) }
    }

    /// Tells every listener that implements
    /// `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` that the app registered
    /// for remote notifications.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - deviceToken: The token that addresses this device, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        for listener in listeners { listener.application?(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken) }
    }

    /// Tells every listener that implements
    /// `application(_:didFailToRegisterForRemoteNotificationsWithError:)` that the app couldn't
    /// register for remote notifications.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - application: The app, as the system passed it.
    ///   - error: Why registering failed, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        for listener in listeners { listener.application?(application, didFailToRegisterForRemoteNotificationsWithError: error) }
    }
}
#endif
