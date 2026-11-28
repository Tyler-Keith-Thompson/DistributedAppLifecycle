// Notice listeners recorded by hand under the tests' own kind, "dtan" (0x6474_616E), never
// `LifecycleKind.appDelegate`, and the notices themselves as a value tests can take as arguments.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSets
import UIKit

/// The application delegate methods that don't answer, each with the call that sends it.
enum Notice: String, CaseIterable, Sendable {
    case didBecomeActive
    case willResignActive
    case didEnterBackground
    case willEnterForeground
    case willTerminate
    case didReceiveMemoryWarning
    case significantTimeChange
    case protectedDataWillBecomeUnavailable
    case protectedDataDidBecomeAvailable
    case didDiscardSceneSessions
    case didRegisterForRemoteNotifications
    case didFailToRegisterForRemoteNotifications
    case didFailToContinueUserActivity
    case didUpdateUserActivity

    /// Sends the notice through `family`'s forwarding.
    @MainActor
    func send(to family: ListenerFamily<any DistributedApplicationDelegate>) {
        let application = UIApplication.shared
        switch self {
        case .didBecomeActive: family.applicationDidBecomeActive(application)
        case .willResignActive: family.applicationWillResignActive(application)
        case .didEnterBackground: family.applicationDidEnterBackground(application)
        case .willEnterForeground: family.applicationWillEnterForeground(application)
        case .willTerminate: family.applicationWillTerminate(application)
        case .didReceiveMemoryWarning: family.applicationDidReceiveMemoryWarning(application)
        case .significantTimeChange: family.applicationSignificantTimeChange(application)
        case .protectedDataWillBecomeUnavailable: family.applicationProtectedDataWillBecomeUnavailable(application)
        case .protectedDataDidBecomeAvailable: family.applicationProtectedDataDidBecomeAvailable(application)
        case .didDiscardSceneSessions: family.application(application, didDiscardSceneSessions: [])
        case .didRegisterForRemoteNotifications: family.application(application, didRegisterForRemoteNotificationsWithDeviceToken: Data([1, 2]))
        case .didFailToRegisterForRemoteNotifications: family.application(application, didFailToRegisterForRemoteNotificationsWithError: CocoaError(.featureUnsupported))
        case .didFailToContinueUserActivity: family.application(application, didFailToContinueUserActivityWithType: "fixture", error: CocoaError(.featureUnsupported))
        case .didUpdateUserActivity: family.application(application, didUpdate: NSUserActivity(activityType: "fixture"))
        }
    }

    /// Sends the notice to `delegate` through `UIApplicationDelegate`, as the system does.
    @MainActor
    func send(to delegate: any UIApplicationDelegate) {
        let application = UIApplication.shared
        switch self {
        case .didBecomeActive: delegate.applicationDidBecomeActive?(application)
        case .willResignActive: delegate.applicationWillResignActive?(application)
        case .didEnterBackground: delegate.applicationDidEnterBackground?(application)
        case .willEnterForeground: delegate.applicationWillEnterForeground?(application)
        case .willTerminate: delegate.applicationWillTerminate?(application)
        case .didReceiveMemoryWarning: delegate.applicationDidReceiveMemoryWarning?(application)
        case .significantTimeChange: delegate.applicationSignificantTimeChange?(application)
        case .protectedDataWillBecomeUnavailable: delegate.applicationProtectedDataWillBecomeUnavailable?(application)
        case .protectedDataDidBecomeAvailable: delegate.applicationProtectedDataDidBecomeAvailable?(application)
        case .didDiscardSceneSessions: delegate.application?(application, didDiscardSceneSessions: [])
        case .didRegisterForRemoteNotifications: delegate.application?(application, didRegisterForRemoteNotificationsWithDeviceToken: Data([1, 2]))
        case .didFailToRegisterForRemoteNotifications: delegate.application?(application, didFailToRegisterForRemoteNotificationsWithError: CocoaError(.featureUnsupported))
        case .didFailToContinueUserActivity: delegate.application?(application, didFailToContinueUserActivityWithType: "fixture", error: CocoaError(.featureUnsupported))
        case .didUpdateUserActivity: delegate.application?(application, didUpdate: NSUserActivity(activityType: "fixture"))
        }
    }
}

final class FirstNoticeListener: NSObject, DistributedApplicationDelegate {
    static var calls: [Notice: Int] = [:]

    override init() {}

    func applicationDidBecomeActive(_ application: UIApplication) { Self.calls[.didBecomeActive, default: 0] += 1 }
    func applicationWillResignActive(_ application: UIApplication) { Self.calls[.willResignActive, default: 0] += 1 }
    func applicationDidEnterBackground(_ application: UIApplication) { Self.calls[.didEnterBackground, default: 0] += 1 }
    func applicationWillEnterForeground(_ application: UIApplication) { Self.calls[.willEnterForeground, default: 0] += 1 }
    func applicationWillTerminate(_ application: UIApplication) { Self.calls[.willTerminate, default: 0] += 1 }
    func applicationDidReceiveMemoryWarning(_ application: UIApplication) { Self.calls[.didReceiveMemoryWarning, default: 0] += 1 }
    func applicationSignificantTimeChange(_ application: UIApplication) { Self.calls[.significantTimeChange, default: 0] += 1 }
    func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) { Self.calls[.protectedDataWillBecomeUnavailable, default: 0] += 1 }
    func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) { Self.calls[.protectedDataDidBecomeAvailable, default: 0] += 1 }
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) { Self.calls[.didDiscardSceneSessions, default: 0] += 1 }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) { Self.calls[.didRegisterForRemoteNotifications, default: 0] += 1 }
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) { Self.calls[.didFailToRegisterForRemoteNotifications, default: 0] += 1 }
    func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) { Self.calls[.didFailToContinueUserActivity, default: 0] += 1 }
    func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) { Self.calls[.didUpdateUserActivity, default: 0] += 1 }
}

final class SecondNoticeListener: NSObject, DistributedApplicationDelegate {
    static var calls: [Notice: Int] = [:]

    override init() {}

    func applicationDidBecomeActive(_ application: UIApplication) { Self.calls[.didBecomeActive, default: 0] += 1 }
    func applicationWillResignActive(_ application: UIApplication) { Self.calls[.willResignActive, default: 0] += 1 }
    func applicationDidEnterBackground(_ application: UIApplication) { Self.calls[.didEnterBackground, default: 0] += 1 }
    func applicationWillEnterForeground(_ application: UIApplication) { Self.calls[.willEnterForeground, default: 0] += 1 }
    func applicationWillTerminate(_ application: UIApplication) { Self.calls[.willTerminate, default: 0] += 1 }
    func applicationDidReceiveMemoryWarning(_ application: UIApplication) { Self.calls[.didReceiveMemoryWarning, default: 0] += 1 }
    func applicationSignificantTimeChange(_ application: UIApplication) { Self.calls[.significantTimeChange, default: 0] += 1 }
    func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) { Self.calls[.protectedDataWillBecomeUnavailable, default: 0] += 1 }
    func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) { Self.calls[.protectedDataDidBecomeAvailable, default: 0] += 1 }
    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) { Self.calls[.didDiscardSceneSessions, default: 0] += 1 }
    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) { Self.calls[.didRegisterForRemoteNotifications, default: 0] += 1 }
    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) { Self.calls[.didFailToRegisterForRemoteNotifications, default: 0] += 1 }
    func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) { Self.calls[.didFailToContinueUserActivity, default: 0] += 1 }
    func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) { Self.calls[.didUpdateUserActivity, default: 0] += 1 }
}

enum FixtureNoticeListenerRecords {
    @LinkerSetEntry(kind: 0x6474_616E)  // "dtan"
    static let first: any DistributedApplicationDelegate.Type = FirstNoticeListener.self

    @LinkerSetEntry(kind: 0x6474_616E)  // "dtan"
    static let second: any DistributedApplicationDelegate.Type = SecondNoticeListener.self
}
#endif
