// App delegates marked @DistributeAppDelegates, and a listener marked @DistributedAppDelegate that
// they reach. Both macros use the production kind, LifecycleKind.appDelegate, as they take none, so
// these fixtures can't have one of their own: the listener writes what it sees to `LifecycleLog`, and
// tests read the log rather than the whole family.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import UIKit

/// What the forwarding fixtures saw, in the order they saw it.
@MainActor
enum LifecycleLog {
    static var events: [String] = []
}

// Handles none of the handled events, so a delegate's answer for them is its own. It reports no
// data for a fetch and fails a quick action, unless the payload's "listener" entry says otherwise.
@MainActor
@DistributedAppDelegate
final class LoggingLifecycleListener: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LifecycleLog.events.append("listener: will finish")
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LifecycleLog.events.append("listener: did finish")
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        LifecycleLog.events.append("listener: didBecomeActive")
    }

    func applicationWillResignActive(_ application: UIApplication) {
        LifecycleLog.events.append("listener: willResignActive")
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        LifecycleLog.events.append("listener: didEnterBackground")
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        LifecycleLog.events.append("listener: willEnterForeground")
    }

    func applicationWillTerminate(_ application: UIApplication) {
        LifecycleLog.events.append("listener: willTerminate")
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        LifecycleLog.events.append("listener: didReceiveMemoryWarning")
    }

    func applicationSignificantTimeChange(_ application: UIApplication) {
        LifecycleLog.events.append("listener: significantTimeChange")
    }

    func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {
        LifecycleLog.events.append("listener: protectedDataWillBecomeUnavailable")
    }

    func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) {
        LifecycleLog.events.append("listener: protectedDataDidBecomeAvailable")
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        LifecycleLog.events.append("listener: didDiscardSceneSessions")
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        LifecycleLog.events.append("listener: didRegisterForRemoteNotifications")
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        LifecycleLog.events.append("listener: didFailToRegisterForRemoteNotifications")
    }

    func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) {
        LifecycleLog.events.append("listener: didFailToContinueUserActivity")
    }

    func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) {
        LifecycleLog.events.append("listener: didUpdateUserActivity")
    }

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        LifecycleLog.events.append("listener: fetch")
        completionHandler((userInfo["listener"] as? UInt).flatMap(UIBackgroundFetchResult.init(rawValue:)) ?? .noData)
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        LifecycleLog.events.append("listener: session")
        completionHandler()
    }

    // tvOS has no home screen quick actions.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        LifecycleLog.events.append("listener: shortcut")
        completionHandler(shortcutItem.userInfo?["listener"] as? Bool ?? false)
    }
    #endif

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        LifecycleLog.events.append("listener: openURL")
        return false
    }

    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        LifecycleLog.events.append("listener: willContinueUserActivity")
        return false
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        LifecycleLog.events.append("listener: continueUserActivity")
        return false
    }
}

/// An app delegate that declares both launch methods, each logging and answering `answer`.
@DistributeAppDelegates
final class LaunchingFixtureAppDelegate: NSObject, UIApplicationDelegate {
    var answer = true

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LifecycleLog.events.append("app: will finish")
        return answer
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        LifecycleLog.events.append("app: did finish")
        return answer
    }
}

/// An app delegate that declares every notice, each logging its name.
@DistributeAppDelegates
final class NoticingFixtureAppDelegate: NSObject, UIApplicationDelegate {
    func applicationDidBecomeActive(_ application: UIApplication) {
        LifecycleLog.events.append("app: didBecomeActive")
    }

    func applicationWillResignActive(_ application: UIApplication) {
        LifecycleLog.events.append("app: willResignActive")
    }

    func applicationDidEnterBackground(_ application: UIApplication) {
        LifecycleLog.events.append("app: didEnterBackground")
    }

    func applicationWillEnterForeground(_ application: UIApplication) {
        LifecycleLog.events.append("app: willEnterForeground")
    }

    func applicationWillTerminate(_ application: UIApplication) {
        LifecycleLog.events.append("app: willTerminate")
    }

    func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        LifecycleLog.events.append("app: didReceiveMemoryWarning")
    }

    func applicationSignificantTimeChange(_ application: UIApplication) {
        LifecycleLog.events.append("app: significantTimeChange")
    }

    func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {
        LifecycleLog.events.append("app: protectedDataWillBecomeUnavailable")
    }

    func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) {
        LifecycleLog.events.append("app: protectedDataDidBecomeAvailable")
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        LifecycleLog.events.append("app: didDiscardSceneSessions")
    }

    func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
        LifecycleLog.events.append("app: didRegisterForRemoteNotifications")
    }

    func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
        LifecycleLog.events.append("app: didFailToRegisterForRemoteNotifications")
    }

    func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) {
        LifecycleLog.events.append("app: didFailToContinueUserActivity")
    }

    func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) {
        LifecycleLog.events.append("app: didUpdateUserActivity")
    }
}

/// An app delegate that declares every handled event, each logging its name and answering `answer`.
@DistributeAppDelegates
final class HandlingFixtureAppDelegate: NSObject, UIApplicationDelegate {
    var answer = true

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        LifecycleLog.events.append("app: openURL")
        return answer
    }

    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        LifecycleLog.events.append("app: willContinueUserActivity")
        return answer
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        LifecycleLog.events.append("app: continueUserActivity")
        return answer
    }
}

/// An app delegate that declares every method that takes a completion handler, each logging its
/// name and calling the handler at once: with `fetchResult`, or `true` for a quick action.
@DistributeAppDelegates
final class CompletingFixtureAppDelegate: NSObject, UIApplicationDelegate {
    let fetchResult: UIBackgroundFetchResult

    init(fetchResult: UIBackgroundFetchResult) {
        self.fetchResult = fetchResult
    }

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler handler: @escaping (UIBackgroundFetchResult) -> Void) {
        LifecycleLog.events.append("app: fetch")
        handler(fetchResult)
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        LifecycleLog.events.append("app: session")
        completionHandler()
    }

    // tvOS has no home screen quick actions. Declared inside the `#if`, it is still forwarded where
    // it compiles.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        LifecycleLog.events.append("app: shortcut")
        completionHandler(true)
    }
    #endif
}

/// An app delegate that declares the async spelling of every method that takes a completion
/// handler, each recording its name in `events` after a suspension and answering `fetchResult`, or
/// `performs` for a quick action.
///
/// Its own record rather than `LifecycleLog`: a test that awaits lets other tests run meanwhile,
/// and they empty the log.
@DistributeAppDelegates
final class AwaitingFixtureAppDelegate: NSObject, UIApplicationDelegate {
    let fetchResult: UIBackgroundFetchResult
    let performs: Bool
    private(set) var events: [String] = []

    init(fetchResult: UIBackgroundFetchResult, performs: Bool) {
        self.fetchResult = fetchResult
        self.performs = performs
    }

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) async -> UIBackgroundFetchResult {
        await Task.yield()
        events.append("app: fetch")
        return fetchResult
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String) async {
        await Task.yield()
        events.append("app: session")
    }

    // tvOS has no home screen quick actions. Declared inside the `#if`, it is still forwarded where
    // it compiles.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem) async -> Bool {
        await Task.yield()
        events.append("app: shortcut")
        return performs
    }
    #endif
}

/// An app delegate that declares no forwarded method.
@DistributeAppDelegates
final class EmptyFixtureAppDelegate: NSObject, UIApplicationDelegate {}
#endif
