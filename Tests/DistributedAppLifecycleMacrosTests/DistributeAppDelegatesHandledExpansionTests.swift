// What `@DistributeAppDelegates` expands to for the methods whose answer says the event was
// handled: a declared one keeps its body, whose answer goes to the listeners' forwarding; one the
// delegate doesn't declare is added, the app answering false. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates: handled event expansions")
struct DistributeAppDelegatesHandledExpansionTests {
    @Test("Declared handled events keep their bodies, run before the listeners, with their own parameter names")
    func declaredHandledEvents() {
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
                func application(_ app: UIApplication, open link: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
                    router.open(link)
                }
                func application(_ application: UIApplication, continue activity: NSUserActivity, restorationHandler restore: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
                    guard activity.activityType == "browsing" else { return false }
                    restore(nil)
                    return true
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
                func application(_ app: UIApplication, open link: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
                    func __macro_local_7appBodyfMu11_() -> Bool {
                        router.open(link)
                    }
                    let __macro_local_9appAnswerfMu11_ = __macro_local_7appBodyfMu11_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(app, open: link, options: options, appAnswer: __macro_local_9appAnswerfMu11_)
                }
                func application(_ application: UIApplication, continue activity: NSUserActivity, restorationHandler restore: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu12_() -> Bool {
                        guard activity.activityType == "browsing" else {
                            return false
                        }
                        restore(nil)
                        return true
                    }
                    let __macro_local_9appAnswerfMu12_ = __macro_local_7appBodyfMu12_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: activity, restorationHandler: restore, appAnswer: __macro_local_9appAnswerfMu12_)
                }
                func application(_ application: UIKit.UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Foundation.Data) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
                }
                func application(_ application: UIKit.UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu15_)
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
