// What `@DistributedSceneDelegate` expands to: a record of kind "dscn" (0x6473636E) holding the
// class's metatype as `any DistributedSceneDelegate.Type`, and the conformance when the class
// doesn't declare it; and what it refuses, each with its own error and no expansion. The record is
// a call of #lifecycleListenerRecord, which the table leaves unexpanded. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedSceneDelegate: expansions and refusals")
struct DistributedSceneDelegateExpansionTests {
    @Test("A final class at file scope becomes a record of kind dscn and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedSceneDelegate
            final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {}
            """
        let expected = """
            final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x6473636E, storing: AnalyticsSceneLifecycle.self as any (LifecycleListeners.DistributedSceneDelegate).Type)
            }

            extension AnalyticsSceneLifecycle: LifecycleListeners.DistributedSceneDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedSceneDelegate": MacroSpec(type: DistributedSceneDelegateMacro.self, conformances: ["DistributedSceneDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that declares the conformance gets the record and no extension")
    func declaredConformance() {
        let source = """
            @DistributedSceneDelegate
            final class AnalyticsSceneLifecycle: NSObject, DistributedSceneDelegate {}
            """
        let expected = """
            final class AnalyticsSceneLifecycle: NSObject, DistributedSceneDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #lifecycleListenerRecord(kind: 0x6473636E, storing: AnalyticsSceneLifecycle.self as any (LifecycleListeners.DistributedSceneDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedSceneDelegate": MacroSpec(type: DistributedSceneDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct is refused: a scene delegate is a class")
    func structRefused() {
        let source = """
            @DistributedSceneDelegate
            struct AnalyticsSceneLifecycle {}
            """
        let expected = """
            struct AnalyticsSceneLifecycle {}
            """
        let expectedMessage: String = "'@DistributedSceneDelegate' applies to a final class: a scene delegate is an NSObject"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedSceneDelegate": MacroSpec(type: DistributedSceneDelegateMacro.self, conformances: ["DistributedSceneDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused, at its class keyword")
    func nonFinalRefused() {
        let source = """
            @DistributedSceneDelegate
            class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {}
            """
        let expected = """
            class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {}
            """
        let expectedMessage: String = "'@DistributedSceneDelegate' applies to a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedSceneDelegate": MacroSpec(type: DistributedSceneDelegateMacro.self, conformances: ["DistributedSceneDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class with no superclass is refused, at its name: a scene delegate is an NSObject")
    func noSuperclassRefused() {
        let source = """
            @DistributedSceneDelegate
            final class AnalyticsSceneLifecycle {}
            """
        let expected = """
            final class AnalyticsSceneLifecycle {}
            """
        let expectedMessage: String = "'@DistributedSceneDelegate' applies to a subclass of NSObject: a scene delegate is an NSObject"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedSceneDelegate": MacroSpec(type: DistributedSceneDelegateMacro.self, conformances: ["DistributedSceneDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class whose designated initializers all take arguments is refused, at its name")
    func noInitializerRefused() {
        let source = """
            @DistributedSceneDelegate
            final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {
                init(name: String) {}
            }
            """
        let expected = """
            final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedSceneDelegate' needs the class to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedSceneDelegate": MacroSpec(type: DistributedSceneDelegateMacro.self, conformances: ["DistributedSceneDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
