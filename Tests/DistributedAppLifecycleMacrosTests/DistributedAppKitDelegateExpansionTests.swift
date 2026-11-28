// What `@DistributedAppDelegate` expands to on macOS: a record of kind "dmad" (0x646D6164) holding
// the class's metatype as `any DistributedApplicationDelegate.Type`, and the conformance when the
// class doesn't declare it. The record is a call of #lifecycleListenerRecord, which the table
// leaves unexpanded. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedAppDelegate on macOS: expansions")
struct DistributedAppKitDelegateExpansionTests {
    @Test("A final NSApplicationDelegate class at file scope becomes a record of kind dmad and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x646D6164, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension AnalyticsLifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppKitDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that declares the conformance gets the record of kind dmad and no extension")
    func declaredConformance() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, DistributedApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, DistributedApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x646D6164, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppKitDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused with the same error as on iOS, at its class keyword")
    func nonFinalClass() {
        let source = """
            @DistributedAppDelegate
            class AnalyticsLifecycle: NSObject, NSApplicationDelegate {}
            """
        let expected = """
            class AnalyticsLifecycle: NSObject, NSApplicationDelegate {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppKitDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
