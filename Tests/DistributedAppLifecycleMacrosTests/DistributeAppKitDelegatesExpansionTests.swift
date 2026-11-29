// What `@DistributeAppDelegates` expands to on macOS, for an NSApplicationDelegate: a declared
// method keeps its body, which runs before the listeners' forwarding; a notice or
// applicationShouldTerminate(_:) the delegate doesn't declare is added, the app answering
// `.terminateNow`; application(_:open:) is forwarded only when declared. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates on macOS: expansions")
struct DistributeAppKitDelegatesExpansionTests {
    @Test("An app delegate that declares no forwarded method gains every one but opening URLs, should-terminate answering now for the app")
    func declaresNothing() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, NSApplicationDelegate {}
            """
        let expected = """
            final class AppDelegate: NSObject, NSApplicationDelegate {
                func applicationWillFinishLaunching(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillFinishLaunching(notification)
                }
                func applicationDidFinishLaunching(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching(notification)
                }
                func applicationWillBecomeActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillBecomeActive(notification)
                }
                func applicationDidBecomeActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(notification)
                }
                func applicationWillResignActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(notification)
                }
                func applicationDidResignActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidResignActive(notification)
                }
                func applicationWillHide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillHide(notification)
                }
                func applicationDidHide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidHide(notification)
                }
                func applicationWillUnhide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillUnhide(notification)
                }
                func applicationDidUnhide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidUnhide(notification)
                }
                func applicationWillTerminate(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(notification)
                }
                func applicationShouldTerminate(_ sender: AppKit.NSApplication) -> AppKit.NSApplication.TerminateReply {
                    func __macro_local_7appBodyfMu10_() -> AppKit.NSApplication.TerminateReply {
                        AppKit.NSApplication.TerminateReply.terminateNow
                    }
                    let __macro_local_9appAnswerfMu10_ = __macro_local_7appBodyfMu10_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationShouldTerminate(sender, appAnswer: __macro_local_9appAnswerfMu10_, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToAppKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An app delegate that declares every forwarded method gains none, and each keeps its body and passes its own parameter names on")
    func declaresEverything() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, NSApplicationDelegate {
                func applicationWillFinishLaunching(_ note: Notification) {
                    log("will finish")
                }
                func applicationDidFinishLaunching(_ note: Notification) {
                    window.makeKeyAndOrderFront(nil)
                }
                func applicationWillBecomeActive(_ notification: Notification) {}
                func applicationDidBecomeActive(_ notification: Notification) {}
                func applicationWillResignActive(_ notification: Notification) {}
                func applicationDidResignActive(_ notification: Notification) {}
                func applicationWillHide(_ notification: Notification) {}
                func applicationDidHide(_ notification: Notification) {}
                func applicationWillUnhide(_ notification: Notification) {}
                func applicationDidUnhide(_ notification: Notification) {}
                func applicationWillTerminate(_ notification: Notification) {}
                func applicationShouldTerminate(_ app: NSApplication) -> NSApplication.TerminateReply {
                    guard documents.hasUnsavedChanges else { return .terminateNow }
                    return .terminateCancel
                }
                func application(_ application: NSApplication, open files: [URL]) {
                    files.forEach(open)
                }
            }
            """
        let expected = """
            final class AppDelegate: NSObject, NSApplicationDelegate {
                func applicationWillFinishLaunching(_ note: Notification) {
                    func __macro_local_7appBodyfMu_() {
                        log("will finish")
                    }
                    __macro_local_7appBodyfMu_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillFinishLaunching(note)
                }
                func applicationDidFinishLaunching(_ note: Notification) {
                    func __macro_local_7appBodyfMu0_() {
                        window.makeKeyAndOrderFront(nil)
                    }
                    __macro_local_7appBodyfMu0_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching(note)
                }
                func applicationWillBecomeActive(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillBecomeActive(notification)
                }
                func applicationDidBecomeActive(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(notification)
                }
                func applicationWillResignActive(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(notification)
                }
                func applicationDidResignActive(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidResignActive(notification)
                }
                func applicationWillHide(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillHide(notification)
                }
                func applicationDidHide(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidHide(notification)
                }
                func applicationWillUnhide(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillUnhide(notification)
                }
                func applicationDidUnhide(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidUnhide(notification)
                }
                func applicationWillTerminate(_ notification: Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(notification)
                }
                func applicationShouldTerminate(_ app: NSApplication) -> NSApplication.TerminateReply {
                    func __macro_local_7appBodyfMu10_() -> AppKit.NSApplication.TerminateReply {
                        guard documents.hasUnsavedChanges else {
                            return .terminateNow
                        }
                        return .terminateCancel
                    }
                    let __macro_local_9appAnswerfMu10_ = __macro_local_7appBodyfMu10_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationShouldTerminate(app, appAnswer: __macro_local_9appAnswerfMu10_, from: self)
                }
                func application(_ application: NSApplication, open files: [URL]) {
                    func __macro_local_7appBodyfMu11_() {
                        files.forEach(open)
                    }
                    __macro_local_7appBodyfMu11_()
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, open: files)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToAppKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A public app delegate's added methods are public")
    func publicDelegate() {
        let source = """
            @DistributeAppDelegates
            public final class AppDelegate: NSObject, NSApplicationDelegate {}
            """
        let expected = """
            public final class AppDelegate: NSObject, NSApplicationDelegate {
                public func applicationWillFinishLaunching(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillFinishLaunching(notification)
                }
                public func applicationDidFinishLaunching(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching(notification)
                }
                public func applicationWillBecomeActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillBecomeActive(notification)
                }
                public func applicationDidBecomeActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(notification)
                }
                public func applicationWillResignActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(notification)
                }
                public func applicationDidResignActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidResignActive(notification)
                }
                public func applicationWillHide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillHide(notification)
                }
                public func applicationDidHide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidHide(notification)
                }
                public func applicationWillUnhide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillUnhide(notification)
                }
                public func applicationDidUnhide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidUnhide(notification)
                }
                public func applicationWillTerminate(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(notification)
                }
                public func applicationShouldTerminate(_ sender: AppKit.NSApplication) -> AppKit.NSApplication.TerminateReply {
                    func __macro_local_7appBodyfMu10_() -> AppKit.NSApplication.TerminateReply {
                        AppKit.NSApplication.TerminateReply.terminateNow
                    }
                    let __macro_local_9appAnswerfMu10_ = __macro_local_7appBodyfMu10_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationShouldTerminate(sender, appAnswer: __macro_local_9appAnswerfMu10_, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToAppKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("Methods only UIKit forwards, and opening of another shape, are left as they are")
    func otherMethodsAreLeftAlone() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: NSObject, NSApplicationDelegate {
                func application(_ application: NSApplication, didFinishLaunchingWithOptions launchOptions: [String: Any]?) -> Bool {
                    true
                }
                func application(_ application: NSApplication, open url: URL, options: [String: Any]) -> Bool {
                    false
                }
            }
            """
        let expected = """
            final class AppDelegate: NSObject, NSApplicationDelegate {
                func application(_ application: NSApplication, didFinishLaunchingWithOptions launchOptions: [String: Any]?) -> Bool {
                    true
                }
                func application(_ application: NSApplication, open url: URL, options: [String: Any]) -> Bool {
                    false
                }
                func applicationWillFinishLaunching(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillFinishLaunching(notification)
                }
                func applicationDidFinishLaunching(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidFinishLaunching(notification)
                }
                func applicationWillBecomeActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillBecomeActive(notification)
                }
                func applicationDidBecomeActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidBecomeActive(notification)
                }
                func applicationWillResignActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillResignActive(notification)
                }
                func applicationDidResignActive(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidResignActive(notification)
                }
                func applicationWillHide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillHide(notification)
                }
                func applicationDidHide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidHide(notification)
                }
                func applicationWillUnhide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillUnhide(notification)
                }
                func applicationDidUnhide(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationDidUnhide(notification)
                }
                func applicationWillTerminate(_ notification: Foundation.Notification) {
                    LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationWillTerminate(notification)
                }
                func applicationShouldTerminate(_ sender: AppKit.NSApplication) -> AppKit.NSApplication.TerminateReply {
                    func __macro_local_7appBodyfMu10_() -> AppKit.NSApplication.TerminateReply {
                        AppKit.NSApplication.TerminateReply.terminateNow
                    }
                    let __macro_local_9appAnswerfMu10_ = __macro_local_7appBodyfMu10_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.applicationShouldTerminate(sender, appAnswer: __macro_local_9appAnswerfMu10_, from: self)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppKitDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToAppKitDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
