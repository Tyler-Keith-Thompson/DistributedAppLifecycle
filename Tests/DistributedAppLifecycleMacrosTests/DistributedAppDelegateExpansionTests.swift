// What `@DistributedAppDelegate` expands to: a record of kind "dapd" (0x64617064) holding the
// class's metatype as `any DistributedApplicationDelegate.Type`, and the conformance when the class
// doesn't declare it. The record is a call of #lifecycleListenerRecord, which the table leaves
// unexpanded. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedAppDelegate: expansions")
struct DistributedAppDelegateExpansionTests {
    @Test("A final class at file scope becomes a record of kind dapd and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64617064, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension AnalyticsLifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that declares the conformance gets the record and no extension")
    func declaredConformance() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, DistributedApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, DistributedApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64617064, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class nested in a type is recorded as a member, named through the enclosing type")
    func nestedClass() {
        let source = """
            enum Analytics {
                @DistributedAppDelegate
                final class Lifecycle: NSObject, UIApplicationDelegate {}
            }
            """
        let expected = """
            enum Analytics {
                final class Lifecycle: NSObject, UIApplicationDelegate {}

                #lifecycleListenerRecord(kind: 0x64617064, storing: Analytics.Lifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension Analytics.Lifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that declares init() among other initializers is accepted")
    func declaredInitializer() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                let name: String
                init(name: String) { self.name = name }
                override init() { name = "analytics" }
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                let name: String
                init(name: String) { self.name = name }
                override init() { name = "analytics" }
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64617064, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension AnalyticsLifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class whose only initializers are convenience ones inherits init() and is accepted")
    func convenienceInitializersOnly() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                convenience init(name: String) { self.init() }
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                convenience init(name: String) { self.init() }
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64617064, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension AnalyticsLifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An init() declared inside an #if clause counts")
    func initializerInConditionalCompilation() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init(name: String) {}
                #if DEBUG
                override init() {}
                #endif
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init(name: String) {}
                #if DEBUG
                override init() {}
                #endif
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64617064, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension AnalyticsLifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The record macro is LinkerSets' record expansion, and its diagnostics name it")
    func recordMacroDiagnostic() {
        let source = """
            enum Records {
                #lifecycleListenerRecord(kind: 0x6461_7064)
            }
            """
        let expected = """
            enum Records {
                #lifecycleListenerRecord(kind: 0x6461_7064)
            }
            """
        let expectedMessage: String = "'#lifecycleListenerRecord' needs a 'storing:' expression: the value its record holds"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        // The record's own text, one declaration per object format, is LinkerSets' and changes
        // with it; what this plugin owns is the forwarding, which the message shows.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["lifecycleListenerRecord": MacroSpec(type: LifecycleListenerRecordMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
