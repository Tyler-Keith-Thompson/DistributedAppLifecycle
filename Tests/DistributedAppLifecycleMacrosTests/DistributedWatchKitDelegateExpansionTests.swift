// What `@DistributedAppDelegate` expands to on watchOS: a record of kind "dwkd" (0x64776B64)
// holding the class's metatype as `any DistributedApplicationDelegate.Type`, and the conformance
// when the class doesn't declare it. The record is a call of #lifecycleListenerRecord, which the
// table leaves unexpanded. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedAppDelegate on watchOS: expansions")
struct DistributedWatchKitDelegateExpansionTests {
    @Test("A final WKApplicationDelegate class at file scope becomes a record of kind dwkd and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, WKApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, WKApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64776B64, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }

            extension AnalyticsLifecycle: LifecycleListeners.DistributedApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedWatchKitDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that declares the conformance gets the record of kind dwkd and no extension")
    func declaredConformance() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, DistributedApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, DistributedApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x64776B64, storing: AnalyticsLifecycle.self as any (LifecycleListeners.DistributedApplicationDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedWatchKitDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused with the same error as on iOS, at its class keyword")
    func nonFinalClass() {
        let source = """
            @DistributedAppDelegate
            class AnalyticsLifecycle: NSObject, WKApplicationDelegate {}
            """
        let expected = """
            class AnalyticsLifecycle: NSObject, WKApplicationDelegate {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedWatchKitDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
