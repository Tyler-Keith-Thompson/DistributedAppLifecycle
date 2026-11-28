// What `@DistributeAppDelegates` expands to: `@ForwardedToApplicationDelegates` on each launch
// method the app's delegate declares, which runs the method's own body and then the listeners,
// and each launch method it doesn't declare, added. The table expands the attribute too. Each test
// is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates: expansions")
struct DistributeAppDelegatesExpansionTests {
    @Test("An app delegate that declares will-finish-launching keeps its body, run before the listeners, and gains did-finish-launching")
    func declaresWillFinish() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    setUp()
                    return true
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        setUp()
                        return true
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

    @Test("An app delegate that declares no forwarded method gains every one, the launch methods answering true for the app")
    func declaresNeither() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {}
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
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

    @Test("An app delegate that declares both launch methods gains none, and each passes its own parameter names on")
    func declaresBoth() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ app: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    options == nil
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    false
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ app: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        options == nil
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(app, willFinishLaunchingWithOptions: options, appAnswer: __macro_local_9appAnswerfMu_)
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        false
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

    @Test("A public app delegate's added launch methods are public")
    func publicDelegate() {
        let source = """
            @DistributeAppDelegates
            public final class AppDelegate: UIResponder, UIApplicationDelegate {
                public func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
            }
            """
        let expected = """
            public final class AppDelegate: UIResponder, UIApplicationDelegate {
                public func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
                }
                public func application(_ application: UIKit.UIApplication, didFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu0_ = __macro_local_7appBodyfMu0_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu0_)
                }
                public func applicationDidBecomeActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(application)
                }
                public func applicationWillResignActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(application)
                }
                public func applicationDidEnterBackground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground(application)
                }
                public func applicationWillEnterForeground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground(application)
                }
                public func applicationWillTerminate(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(application)
                }
                public func applicationDidReceiveMemoryWarning(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidReceiveMemoryWarning(application)
                }
                public func applicationSignificantTimeChange(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationSignificantTimeChange(application)
                }
                public func applicationProtectedDataWillBecomeUnavailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataWillBecomeUnavailable(application)
                }
                public func applicationProtectedDataDidBecomeAvailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataDidBecomeAvailable(application)
                }
                public func application(_ application: UIKit.UIApplication, didDiscardSceneSessions sceneSessions: Set<UIKit.UISceneSession>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didDiscardSceneSessions: sceneSessions)
                }
                public func application(_ application: UIKit.UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Foundation.Data) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
                }
                public func application(_ application: UIKit.UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
                }
                public func application(_ application: UIKit.UIApplication, open url: Foundation.URL, options: [UIKit.UIApplication.OpenURLOptionsKey: Any]) -> Bool {
                    func __macro_local_7appBodyfMu13_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu13_ = __macro_local_7appBodyfMu13_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu13_)
                }
                public func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu14_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu14_ = __macro_local_7appBodyfMu14_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu14_)
                }
                public func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                public func application(_ application: UIKit.UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToContinueUserActivityWithType: userActivityType, error: error)
                }
                public func application(_ application: UIKit.UIApplication, didUpdate userActivity: Foundation.NSUserActivity) {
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

    @Test("An open app delegate's added launch methods are public")
    func openDelegate() {
        let source = """
            @DistributeAppDelegates
            open class AppDelegate: UIResponder, UIApplicationDelegate {
                public func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
            }
            """
        let expected = """
            open class AppDelegate: UIResponder, UIApplicationDelegate {
                public func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
                }
                public func application(_ application: UIKit.UIApplication, didFinishLaunchingWithOptions launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu0_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu0_ = __macro_local_7appBodyfMu0_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu0_)
                }
                public func applicationDidBecomeActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(application)
                }
                public func applicationWillResignActive(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(application)
                }
                public func applicationDidEnterBackground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground(application)
                }
                public func applicationWillEnterForeground(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground(application)
                }
                public func applicationWillTerminate(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(application)
                }
                public func applicationDidReceiveMemoryWarning(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidReceiveMemoryWarning(application)
                }
                public func applicationSignificantTimeChange(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationSignificantTimeChange(application)
                }
                public func applicationProtectedDataWillBecomeUnavailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataWillBecomeUnavailable(application)
                }
                public func applicationProtectedDataDidBecomeAvailable(_ application: UIKit.UIApplication) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationProtectedDataDidBecomeAvailable(application)
                }
                public func application(_ application: UIKit.UIApplication, didDiscardSceneSessions sceneSessions: Set<UIKit.UISceneSession>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didDiscardSceneSessions: sceneSessions)
                }
                public func application(_ application: UIKit.UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Foundation.Data) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken)
                }
                public func application(_ application: UIKit.UIApplication, didFailToRegisterForRemoteNotificationsWithError error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToRegisterForRemoteNotificationsWithError: error)
                }
                public func application(_ application: UIKit.UIApplication, open url: Foundation.URL, options: [UIKit.UIApplication.OpenURLOptionsKey: Any]) -> Bool {
                    func __macro_local_7appBodyfMu13_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu13_ = __macro_local_7appBodyfMu13_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu13_)
                }
                public func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu14_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu14_ = __macro_local_7appBodyfMu14_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu14_)
                }
                public func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu15_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu15_ = __macro_local_7appBodyfMu15_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu15_)
                }
                public func application(_ application: UIKit.UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToContinueUserActivityWithType: userActivityType, error: error)
                }
                public func application(_ application: UIKit.UIApplication, didUpdate userActivity: Foundation.NSUserActivity) {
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

    @Test("Other members, other application methods and launch-like methods of other shapes are left as they are")
    func otherMembersUntouched() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?
                func application(_ application: UIApplication, shouldAllowExtensionPointIdentifier extensionPointIdentifier: UIApplication.ExtensionPointIdentifier) -> Bool {
                    true
                }
                func launch(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication) -> Bool {
                    true
                }
                func application(app: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?, context: Int) -> Bool {
                    true
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?
                func application(_ application: UIApplication, shouldAllowExtensionPointIdentifier extensionPointIdentifier: UIApplication.ExtensionPointIdentifier) -> Bool {
                    true
                }
                func launch(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication) -> Bool {
                    true
                }
                func application(app: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?, context: Int) -> Bool {
                    true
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

    @Test("A launch method that already carries the forwarding attribute isn't given a second")
    func attributeAlreadyThere() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                @ForwardedToApplicationDelegates
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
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

    @Test("A launch method declared inside an #if clause counts as declared, so it isn't added")
    func methodInConditionalCompilation() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                #if DEBUG
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                #endif
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                #if DEBUG
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                #endif
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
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
                    func __macro_local_7appBodyfMu12_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu12_ = __macro_local_7appBodyfMu12_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: url, options: options, appAnswer: __macro_local_9appAnswerfMu12_)
                }
                func application(_ application: UIKit.UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
                    func __macro_local_7appBodyfMu13_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu13_ = __macro_local_7appBodyfMu13_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, willContinueUserActivityWithType: userActivityType, appAnswer: __macro_local_9appAnswerfMu13_)
                }
                func application(_ application: UIKit.UIApplication, continue userActivity: Foundation.NSUserActivity, restorationHandler: @escaping ([any UIKit.UIUserActivityRestoring]?) -> Void) -> Bool {
                    func __macro_local_7appBodyfMu14_() -> Bool {
                        false
                    }
                    let __macro_local_9appAnswerfMu14_ = __macro_local_7appBodyfMu14_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, continue: userActivity, restorationHandler: restorationHandler, appAnswer: __macro_local_9appAnswerfMu14_)
                }
                func application(_ application: UIKit.UIApplication, didFailToContinueUserActivityWithType userActivityType: String, error: any Swift.Error) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFailToContinueUserActivityWithType: userActivityType, error: error)
                }
                func application(_ application: UIKit.UIApplication, didUpdate userActivity: Foundation.NSUserActivity) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didUpdate: userActivity)
                }
            }
            """

        // The table doesn't give members inside `#if` the attribute, as the compiler does for an
        // active clause; what this pins is that the method isn't added a second time.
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
