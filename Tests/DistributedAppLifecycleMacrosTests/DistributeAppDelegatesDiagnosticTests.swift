// What `@DistributeAppDelegates` and the `@ForwardedToApplicationDelegates` it adds refuse, each
// with its own error and no expansion. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeAppDelegates: refusals")
struct DistributeAppDelegatesDiagnosticTests {
    @Test("A struct is refused, and its launch methods aren't forwarded: the app's delegate is a class")
    func structRefused() {
        let source = """
            @DistributeAppDelegates
            struct AppDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
            }
            """
        let expected = """
            struct AppDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
            }
            """
        let expectedMessage: String = "'@DistributeAppDelegates' applies to a class: the app's delegate is an NSObject"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An enum is refused: the app's delegate is a class")
    func enumRefused() {
        let source = """
            @DistributeAppDelegates
            enum AppDelegate {}
            """
        let expected = """
            enum AppDelegate {}
            """
        let expectedMessage: String = "'@DistributeAppDelegates' applies to a class: the app's delegate is an NSObject"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A launch method whose launch options have no name is refused, at the parameter")
    func unnamedLaunchOptions() {
        let source = """
            @DistributeAppDelegates
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
            }
            """
        let expected = """
            final class AppDelegate: UIResponder, UIApplicationDelegate {
                func application(_ application: UIApplication, willFinishLaunchingWithOptions _: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    true
                }
                func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    func __macro_local_7appBodyfMu_() -> Bool {
                        true
                    }
                    let __macro_local_9appAnswerfMu_ = __macro_local_7appBodyfMu_()
                    return LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(application, didFinishLaunchingWithOptions: launchOptions, appAnswer: __macro_local_9appAnswerfMu_)
                }
            }
            """
        let expectedMessage: String = "'@ForwardedToApplicationDelegates' needs the parameter named: the listeners get it too"
        // Line 4, not 3: the table places the diagnostic in the source after the attribute was
        // added on a line of its own. The compiler reports it on the parameter as written
        // (Tests/CompileFailures:ForwardingUnnamedParameter).
        let expectedLine: Int = 4
        let expectedColumn: Int = 52

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: [
                "DistributeAppDelegates": MacroSpec(type: DistributeAppDelegatesMacro.self),
                "ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A launch method whose application has no name is refused, at the parameter")
    func unnamedApplication() {
        let source = """
            @ForwardedToApplicationDelegates
            func application(_: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                true
            }
            """
        let expected = """
            func application(_: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                true
            }
            """
        let expectedMessage: String = "'@ForwardedToApplicationDelegates' needs the parameter named: the listeners get it too"
        let expectedLine: Int = 2
        let expectedColumn: Int = 18

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The forwarding attribute on a method it doesn't forward is refused, naming the ones it does")
    func otherMethodRefused() {
        let source = """
            @ForwardedToApplicationDelegates
            func application(_ application: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any]) -> Bool {
                true
            }
            """
        let expected = """
            func application(_ application: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any]) -> Bool {
                true
            }
            """
        let expectedMessage: String = "'@ForwardedToApplicationDelegates' applies to a method it forwards: 'application(_:willFinishLaunchingWithOptions:)' or 'application(_:didFinishLaunchingWithOptions:)'"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The forwarding attribute on an initializer is refused")
    func initializerRefused() {
        let source = """
            @ForwardedToApplicationDelegates
            init(application: UIApplication) {}
            """
        let expected = """
            init(application: UIApplication) {}
            """
        let expectedMessage: String = "'@ForwardedToApplicationDelegates' applies to a method it forwards: 'application(_:willFinishLaunchingWithOptions:)' or 'application(_:didFinishLaunchingWithOptions:)'"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["ForwardedToApplicationDelegates": MacroSpec(type: ForwardedToApplicationDelegatesMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
