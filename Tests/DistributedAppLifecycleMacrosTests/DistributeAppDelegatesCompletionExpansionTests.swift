// What `@DistributeAppDelegates` expands to for the methods that take a completion handler and
// their async spellings: a declared one keeps its body, which gets the app's handler under the name
// the method gave it, or for an async one is awaited; one the delegate doesn't declare isn't added.
// Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates: completion handler expansions")
struct DistributeAppDelegatesCompletionExpansionTests {
    @Test("Declared completion handler methods keep their bodies, given the app's handler under their own names; an empty body stays empty")
    func declaredCompletionMethods() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, didReceiveRemoteNotification payload: [AnyHashable: Any], fetchCompletionHandler done: @escaping (UIBackgroundFetchResult) -> Void) {
                    guard payload["refresh"] != nil else { return done(.noData) }
                    store.refresh { done($0 ? .newData : .failed) }
                }
                func application(_ app: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {}
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, didReceiveRemoteNotification payload: [AnyHashable: Any], fetchCompletionHandler done: @escaping (UIBackgroundFetchResult) -> Void) {
                    func __macro_local_7appBodyfMu_(_ done: @escaping (UIBackgroundFetchResult) -> Void) {
                        guard payload["refresh"] != nil else {
                            return done(.noData)
                        }
                        store.refresh {
                            done($0 ? .newData : .failed)
                        }
                    }
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didReceiveRemoteNotification: payload, fetchCompletionHandler: done, appBody: __macro_local_7appBodyfMu_)
                }
                func application(_ app: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
                    func __macro_local_7appBodyfMu0_(_ completionHandler: @escaping () -> Void) {

                    }
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(app, handleEventsForBackgroundURLSession: identifier, completionHandler: completionHandler, appBody: __macro_local_7appBodyfMu0_)
                }
                func application(_ application: UIKit.UIApplication, willFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu1_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu1_ = __macro_local_7appBodyfMu1_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu1_)
                }
                func application(_ application: UIKit.UIApplication, didFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu2_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu2_ = __macro_local_7appBodyfMu2_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu2_)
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
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu16_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu16_ = __macro_local_7appBodyfMu16_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu16_)
                }
                func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu17_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu17_ = __macro_local_7appBodyfMu17_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu17_)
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

    @Test("Declared async spellings keep their bodies and return what the forwarding to the listeners returns")
    func declaredAsyncMethods() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, didReceiveRemoteNotification payload: [AnyHashable: Any]) async -> UIBackgroundFetchResult {
                    guard payload["refresh"] != nil else { return .noData }
                    return await store.refresh() ? .newData : .failed
                }
                func application(_ app: UIApplication, handleEventsForBackgroundURLSession identifier: String) async {
                    await store.reconnect(identifier)
                }
                func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem) async -> Bool {
                    await store.perform(shortcutItem)
                }
            }
            """
        let expected = """

            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, didReceiveRemoteNotification payload: [AnyHashable: Any]) async -> UIBackgroundFetchResult {
                    func __macro_local_7appBodyfMu_() async -> UIBackgroundFetchResult {
                        guard payload["refresh"] != nil else {
                            return .noData
                        }
                        return await store.refresh() ? .newData : .failed
                    }
                    return await LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didReceiveRemoteNotification: payload, appBody: __macro_local_7appBodyfMu_)
                }
                func application(_ app: UIApplication, handleEventsForBackgroundURLSession identifier: String) async {
                    func __macro_local_7appBodyfMu0_() async {
                        await store.reconnect(identifier)
                    }
                    return await LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(app, handleEventsForBackgroundURLSession: identifier, appBody: __macro_local_7appBodyfMu0_)
                }
                func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem) async -> Bool {
                    func __macro_local_7appBodyfMu1_() async -> Bool {
                        await store.perform(shortcutItem)
                    }
                    return await LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, performActionFor: shortcutItem, appBody: __macro_local_7appBodyfMu1_)
                }
                func application(_ application: UIKit.UIApplication, willFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu2_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu2_ = __macro_local_7appBodyfMu2_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu2_)
                }
                func application(_ application: UIKit.UIApplication, didFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu3_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu3_ = __macro_local_7appBodyfMu3_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu3_)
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
                    func __macro_local_7appBodyfMu16_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu16_ = __macro_local_7appBodyfMu16_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu16_)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu17_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu17_ = __macro_local_7appBodyfMu17_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu17_)
                }
                func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu18_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu18_ = __macro_local_7appBodyfMu18_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu18_)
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

    @Test("The synchronous application(_:didReceiveRemoteNotification:), which has the async fetch spelling's labels, isn't forwarded")
    func synchronousRemoteNotificationNotForwarded() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
                    store.refresh()
                }
            }
            """
        let expected = """

            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) {
                    store.refresh()
                }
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

    @Test("A quick action method under #if !os(tvOS), as tvOS has none, keeps its forwarding inside the #if and isn't added outside it")
    func quickActionUnderTVOSCondition() {
        // The attribute is written out: the compiler gives it to a forwarded method in an active
        // clause, and the table gives none inside `#if`.
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                #if !os(tvOS)
                @ForwardedToApplicationDelegates
                func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
                    completionHandler(true)
                }
                #endif
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                #if !os(tvOS)
                func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
                    func __macro_local_7appBodyfMu_(_ completionHandler: @escaping (Bool) -> Void) {
                        completionHandler(true)
                    }
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, performActionFor: shortcutItem, completionHandler: completionHandler, appBody: __macro_local_7appBodyfMu_)
                }
                #endif
                func application(_ application: UIKit.UIApplication, willFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu0_ = __macro_local_7appBodyfMu0_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu0_)
                }
                func application(_ application: UIKit.UIApplication, didFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu1_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu1_ = __macro_local_7appBodyfMu1_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu1_)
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
                    func __macro_local_7appBodyfMu14_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu14_ = __macro_local_7appBodyfMu14_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu14_)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu16_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu16_ = __macro_local_7appBodyfMu16_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu16_)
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
