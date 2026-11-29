// What `@DistributedActivityDelegate` expands to: a record of kind "dact" (0x64616374) holding the type's metatype as
// `any DistributedActivityDelegate.Type`, and the conformance when the type doesn't declare it. The
// record is a call of #androidListenerRecord, which the table leaves unexpanded. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedActivityDelegate: expansions")
struct DistributedActivityDelegateExpansionTests {
    @Test("A final class at file scope becomes a record of kind dact and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedActivityDelegate
            final class ScreenTimer {}
            """
        let expected = """
            final class ScreenTimer {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616374, storing: ScreenTimer.self as any (AndroidListeners.DistributedActivityDelegate).Type)
            }

            extension ScreenTimer: AndroidListeners.DistributedActivityDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct becomes a record of kind dact and gains the conformance")
    func structAtFileScope() {
        let source = """
            @DistributedActivityDelegate
            struct ScreenTimer {}
            """
        let expected = """
            struct ScreenTimer {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616374, storing: ScreenTimer.self as any (AndroidListeners.DistributedActivityDelegate).Type)
            }

            extension ScreenTimer: AndroidListeners.DistributedActivityDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct that declares init() among other initializers is accepted")
    func structWithInitAmongOthers() {
        let source = """
            @DistributedActivityDelegate
            struct ScreenTimer {
                init() {}
                init(name: String) {}
            }
            """
        let expected = """
            struct ScreenTimer {
                init() {}
                init(name: String) {}
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616374, storing: ScreenTimer.self as any (AndroidListeners.DistributedActivityDelegate).Type)
            }

            extension ScreenTimer: AndroidListeners.DistributedActivityDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A type that declares the conformance gets the record and no extension")
    func declaredConformance() {
        let source = """
            @DistributedActivityDelegate
            final class ScreenTimer: DistributedActivityDelegate {}
            """
        let expected = """
            final class ScreenTimer: DistributedActivityDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616374, storing: ScreenTimer.self as any (AndroidListeners.DistributedActivityDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
