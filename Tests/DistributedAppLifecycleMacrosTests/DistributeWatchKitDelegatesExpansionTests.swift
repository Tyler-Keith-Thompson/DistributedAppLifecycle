// What `@DistributeAppDelegates` expands to on watchOS, for a WKApplicationDelegate: a declared
// method keeps its body, which runs before the listeners' forwarding; a notice or the
// background-task handle(_:) the delegate doesn't declare is added; the other handle(_:) methods,
// which differ from it by their parameter's type alone, are left as they are. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates on watchOS: expansions")
struct DistributeWatchKitDelegatesExpansionTests {
    @Test("An app delegate that declares no forwarded method gains every one, the notices taking no parameters")
    func declaresNothing() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, WKApplicationDelegate {}
            """
        let expected = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func applicationDidFinishLaunching() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching()
                }
                func applicationDidBecomeActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive()
                }
                func applicationWillResignActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive()
                }
                func applicationDidEnterBackground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground()
                }
                func applicationWillEnterForeground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground()
                }
                func handle(_ backgroundTasks: Set<WatchKit.WKRefreshBackgroundTask>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.handle(backgroundTasks, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeWatchKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An app delegate that declares every forwarded method gains none, and each keeps its body and passes its own parameter name on")
    func declaresEverything() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func applicationDidFinishLaunching() {
                    store.load()
                }
                func applicationDidBecomeActive() {}
                func applicationWillResignActive() {}
                func applicationDidEnterBackground() {}
                func applicationWillEnterForeground() {}
                func handle(_ tasks: Set<WKRefreshBackgroundTask>) {
                    tasks.forEach(refresh)
                }
            }
            """
        let expected = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func applicationDidFinishLaunching() {
                    func __macro_local_7appBodyfMu_() {
                        store.load()
                    }
                    __macro_local_7appBodyfMu_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching()
                }
                func applicationDidBecomeActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive()
                }
                func applicationWillResignActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive()
                }
                func applicationDidEnterBackground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground()
                }
                func applicationWillEnterForeground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground()
                }
                func handle(_ tasks: Set<WKRefreshBackgroundTask>) {
                    func __macro_local_7appBodyfMu4_() {
                        tasks.forEach(refresh)
                    }
                    __macro_local_7appBodyfMu4_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.handle(tasks, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeWatchKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The background-task handle(_:) spelled with its modules is the forwarded one, and isn't added again")
    func qualifiedBackgroundTasks() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func handle(_ backgroundTasks: Swift.Set<WatchKit.WKRefreshBackgroundTask>) {
                    refresh(backgroundTasks)
                }
            }
            """
        let expected = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func handle(_ backgroundTasks: Swift.Set<WatchKit.WKRefreshBackgroundTask>) {
                    func __macro_local_7appBodyfMu_() {
                        refresh(backgroundTasks)
                    }
                    __macro_local_7appBodyfMu_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.handle(backgroundTasks, from: self)
                }
                func applicationDidFinishLaunching() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching()
                }
                func applicationDidBecomeActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive()
                }
                func applicationWillResignActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive()
                }
                func applicationDidEnterBackground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground()
                }
                func applicationWillEnterForeground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground()
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeWatchKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The handle(_:) methods for a user activity and a workout configuration are left as they are, and the background-task one is added")
    func otherHandleMethodsAreLeftAlone() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func handle(_ userActivity: NSUserActivity) {
                    open(userActivity)
                }
                func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
                    start(workoutConfiguration)
                }
            }
            """
        let expected = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func handle(_ userActivity: NSUserActivity) {
                    open(userActivity)
                }
                func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
                    start(workoutConfiguration)
                }
                func applicationDidFinishLaunching() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching()
                }
                func applicationDidBecomeActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive()
                }
                func applicationWillResignActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive()
                }
                func applicationDidEnterBackground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground()
                }
                func applicationWillEnterForeground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground()
                }
                func handle(_ backgroundTasks: Set<WatchKit.WKRefreshBackgroundTask>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.handle(backgroundTasks, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeWatchKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A background-task handle(_:) whose parameter is a typealias isn't recognised: it is left as it is, and the forwarded one is added beside it")
    func typealiasedBackgroundTasks() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, WKApplicationDelegate {
                typealias BackgroundTasks = Set<WKRefreshBackgroundTask>
                func handle(_ backgroundTasks: BackgroundTasks) {
                    refresh()
                }
            }
            """
        let expected = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                typealias BackgroundTasks = Set<WKRefreshBackgroundTask>
                func handle(_ backgroundTasks: BackgroundTasks) {
                    refresh()
                }
                func applicationDidFinishLaunching() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching()
                }
                func applicationDidBecomeActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive()
                }
                func applicationWillResignActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive()
                }
                func applicationDidEnterBackground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground()
                }
                func applicationWillEnterForeground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground()
                }
                func handle(_ backgroundTasks: Set<WatchKit.WKRefreshBackgroundTask>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.handle(backgroundTasks, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeWatchKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A public app delegate's added methods are public")
    func publicDelegate() {
        let source = """
            @DistributeAppDelegates
            public final class AppDelegate: NSObject, WKApplicationDelegate {}
            """
        let expected = """
            public final class AppDelegate: NSObject, WKApplicationDelegate {
                public func applicationDidFinishLaunching() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching()
                }
                public func applicationDidBecomeActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive()
                }
                public func applicationWillResignActive() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive()
                }
                public func applicationDidEnterBackground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidEnterBackground()
                }
                public func applicationWillEnterForeground() {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillEnterForeground()
                }
                public func handle(_ backgroundTasks: Set<WatchKit.WKRefreshBackgroundTask>) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.handle(backgroundTasks, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeWatchKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The forwarding attribute on a handle(_:) for a user activity is refused: it isn't a method that's forwarded")
    func forwardingAttributeOnUserActivity() {
        let source = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                @ForwardedToApplicationDelegates
                func handle(_ userActivity: NSUserActivity) {}
            }
            """
        let expected = """
            final class AppDelegate: NSObject, WKApplicationDelegate {
                func handle(_ userActivity: NSUserActivity) {}
            }
            """
        let expectedMessage: String = "'@ForwardedToApplicationDelegates' applies to an application delegate method that '@DistributeAppDelegates' forwards"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToWatchKitDelegatesMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
