// What `@DistributedWindowsSessionDelegate` expands to: a record of kind "dses" (0x64736573) holding the type's metatype as
// `any DistributedWindowsSessionDelegate.Type`, and the conformance when the type doesn't declare it. The
// record is a call of #windowsListenerRecord, which the table leaves unexpanded. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedWindowsSessionDelegate: expansions")
struct DistributedWindowsSessionDelegateExpansionTests {
    @Test("A final class at file scope becomes a record of kind dses and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedWindowsSessionDelegate
            final class DraftSaver {}
            """
        let expected = """
            final class DraftSaver {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #windowsListenerRecord(kind: 0x64736573, storing: DraftSaver.self as any (WindowsListeners.DistributedWindowsSessionDelegate).Type)
            }

            extension DraftSaver: WindowsListeners.DistributedWindowsSessionDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct becomes a record of kind dses and gains the conformance")
    func structAtFileScope() {
        let source = """
            @DistributedWindowsSessionDelegate
            struct DraftSaver {}
            """
        let expected = """
            struct DraftSaver {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #windowsListenerRecord(kind: 0x64736573, storing: DraftSaver.self as any (WindowsListeners.DistributedWindowsSessionDelegate).Type)
            }

            extension DraftSaver: WindowsListeners.DistributedWindowsSessionDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct that declares init() among other initializers is accepted")
    func structWithInitAmongOthers() {
        let source = """
            @DistributedWindowsSessionDelegate
            struct DraftSaver {
                init() {}
                init(name: String) {}
            }
            """
        let expected = """
            struct DraftSaver {
                init() {}
                init(name: String) {}
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #windowsListenerRecord(kind: 0x64736573, storing: DraftSaver.self as any (WindowsListeners.DistributedWindowsSessionDelegate).Type)
            }

            extension DraftSaver: WindowsListeners.DistributedWindowsSessionDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A type that declares the conformance gets the record and no extension")
    func declaredConformance() {
        let source = """
            @DistributedWindowsSessionDelegate
            final class DraftSaver: DistributedWindowsSessionDelegate {}
            """
        let expected = """
            final class DraftSaver: DistributedWindowsSessionDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #windowsListenerRecord(kind: 0x64736573, storing: DraftSaver.self as any (WindowsListeners.DistributedWindowsSessionDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
