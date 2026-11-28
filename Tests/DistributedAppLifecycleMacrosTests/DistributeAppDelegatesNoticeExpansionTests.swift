// What `@DistributeAppDelegates` expands to for the methods that don't answer: the state changes
// and system notices. A declared one keeps its body, run before the listeners; one the delegate
// doesn't declare is added and calls the listeners alone. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates: notice expansions")
struct DistributeAppDelegatesNoticeExpansionTests {
    @Test("Declared notices keep their bodies, run before the listeners, with their own parameter names; an empty body calls the listeners alone")
    func declaredNotices() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func applicationDidBecomeActive(_ application: UIApplication) {
                    guard isReady else { return }
                    refresh()
                }
                func applicationWillTerminate(_ application: UIApplication) {}
                func application(_ app: UIApplication, didDiscardSceneSessions sessions: Set<UISceneSession>) {
                    forget(sessions)
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu0_ = __macro_local_7appBodyfMu0_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu0_)
                }
                func applicationDidBecomeActive(_ application: UIApplication) {
                    func __macro_local_7appBodyfMu1_() {
                        guard isReady else {
                            return
                        }
                        refresh()
                    }
                    __macro_local_7appBodyfMu1_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(application)
                }
                func applicationWillTerminate(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(application)
                }
                func application(_ app: UIApplication, didDiscardSceneSessions sessions: Set<UISceneSession>) {
                    func __macro_local_7appBodyfMu3_() {
                        forget(sessions)
                    }
                    __macro_local_7appBodyfMu3_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(app, didDiscardSceneSessions: sessions)
                }
                func applicationWillResignActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(application)
                }
                func applicationDidEnterBackground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground(application)
                }
                func applicationWillEnterForeground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground(application)
                }
                func applicationDidReceiveMemoryWarning(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidReceiveMemoryWarning(application)
                }
                func applicationSignificantTimeChange(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationSignificantTimeChange(application)
                }
                func applicationProtectedDataWillBecomeUnavailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataWillBecomeUnavailable(application)
                }
                func applicationProtectedDataDidBecomeAvailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataDidBecomeAvailable(application)
                }
                func application(_ application: UIKit.UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Foundation.Data) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
                }
                func application(_ application: UIKit.UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
                }
                func application(_ application: UIKit.UIApplication, open url: Foundation.URL, options: [UIKit.UIApplication.OpenURLOptionsKey: Any]) -> Bool {
                    func __macro_local_7appBodyfMu13_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu13_ = __macro_local_7appBodyfMu13_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu13_)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu14_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu14_ = __macro_local_7appBodyfMu14_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu14_)
                }
                func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                func application(_ application: UIKit.UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToContinueUserActivityWithType: userActivityType, error: error)
                }
                func application(_ application: UIKit.UIApplication, didUpdate userActivity: Foundation.NSUserActivity) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didUpdate: userActivity)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An app delegate that declares every forwarded method gains none")
    func declaresEveryMethod() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func applicationDidBecomeActive(_ application: UIApplication) {}
                func applicationWillResignActive(_ application: UIApplication) {}
                func applicationDidEnterBackground(_ application: UIApplication) {}
                func applicationWillEnterForeground(_ application: UIApplication) {}
                func applicationWillTerminate(_ application: UIApplication) {}
                func applicationDidReceiveMemoryWarning(_ application: UIApplication) {}
                func applicationSignificantTimeChange(_ application: UIApplication) {}
                func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {}
                func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) {}
                func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {}
                func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {}
                func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {}
                func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) {}
                func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) {}
                func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
                    false
                }
                func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    false
                }
                func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
                    false
                }
                func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
                    completionHandler(.noData)
                }
                func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
                    completionHandler()
                }
                func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
                    completionHandler(false)
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu0_ = __macro_local_7appBodyfMu0_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu0_)
                }
                func applicationDidBecomeActive(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(application)
                }
                func applicationWillResignActive(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(application)
                }
                func applicationDidEnterBackground(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground(application)
                }
                func applicationWillEnterForeground(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground(application)
                }
                func applicationWillTerminate(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(application)
                }
                func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidReceiveMemoryWarning(application)
                }
                func applicationSignificantTimeChange(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationSignificantTimeChange(application)
                }
                func applicationProtectedDataWillBecomeUnavailable(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataWillBecomeUnavailable(application)
                }
                func applicationProtectedDataDidBecomeAvailable(_ application: UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataDidBecomeAvailable(application)
                }
                func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didDiscardSceneSessions: sceneSessions)
                }
                func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
                }
                func application(_ application: UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
                }
                func application(_ application: UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToContinueUserActivityWithType: userActivityType, error: error)
                }
                func application(_ application: UIApplication, didUpdate userActivity: NSUserActivity) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didUpdate: userActivity)
                }
                func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(app, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu16_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu16_ = __macro_local_7appBodyfMu16_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu16_)
                }
                func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu17_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu17_ = __macro_local_7appBodyfMu17_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu17_)
                }
                func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
                    func __macro_local_7appBodyfMu18_(_ completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
                        completionHandler(.noData)
                    }
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: completionHandler, appBody: __macro_local_7appBodyfMu18_)
                }
                func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
                    func __macro_local_7appBodyfMu19_(_ completionHandler: @escaping () -> Void) {
                        completionHandler()
                    }
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, handleEventsForBackgroundURLSession: identifier, completionHandler: completionHandler, appBody: __macro_local_7appBodyfMu19_)
                }
                func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
                    func __macro_local_7appBodyfMu20_(_ completionHandler: @escaping (Bool) -> Void) {
                        completionHandler(false)
                    }
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, performActionFor: shortcutItem, completionHandler: completionHandler, appBody: __macro_local_7appBodyfMu20_)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A notice with an extra parameter, or of a name close to a forwarded one, is left as it is")
    func otherShapesUntouched() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func applicationDidBecomeActive(_ application: UIApplication, animated: Bool) {}
                func applicationDidBecomeActive(application: UIApplication) {}
                func applicationDidBecomeInactive(_ application: UIApplication) {}
                func application(_ application: UIApplication, didDiscardSceneSession session: UISceneSession) {}
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func applicationDidBecomeActive(_ application: UIApplication, animated: Bool) {}
                func applicationDidBecomeActive(application: UIApplication) {}
                func applicationDidBecomeInactive(_ application: UIApplication) {}
                func application(_ application: UIApplication, didDiscardSceneSession session: UISceneSession) {}
                func application(_ application: UIKit.UIApplication, willFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
                }
                func application(_ application: UIKit.UIApplication, didFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu0_ = __macro_local_7appBodyfMu0_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu0_)
                }
                func applicationDidBecomeActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(application)
                }
                func applicationWillResignActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(application)
                }
                func applicationDidEnterBackground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground(application)
                }
                func applicationWillEnterForeground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground(application)
                }
                func applicationWillTerminate(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(application)
                }
                func applicationDidReceiveMemoryWarning(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidReceiveMemoryWarning(application)
                }
                func applicationSignificantTimeChange(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationSignificantTimeChange(application)
                }
                func applicationProtectedDataWillBecomeUnavailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataWillBecomeUnavailable(application)
                }
                func applicationProtectedDataDidBecomeAvailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataDidBecomeAvailable(application)
                }
                func application(_ application: UIKit.UIApplication, didDiscardSceneSessions sceneSessions: Set<UIKit.UISceneSession>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didDiscardSceneSessions: sceneSessions)
                }
                func application(_ application: UIKit.UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Foundation.Data) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
                }
                func application(_ application: UIKit.UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
                }
                func application(_ application: UIKit.UIApplication, open url: Foundation.URL, options: [UIKit.UIApplication.OpenURLOptionsKey: Any]) -> Bool {
                    func __macro_local_7appBodyfMu13_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu13_ = __macro_local_7appBodyfMu13_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu13_)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu14_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu14_ = __macro_local_7appBodyfMu14_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu14_)
                }
                func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                func application(_ application: UIKit.UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToContinueUserActivityWithType: userActivityType, error: error)
                }
                func application(_ application: UIKit.UIApplication, didUpdate userActivity: Foundation.NSUserActivity) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didUpdate: userActivity)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
