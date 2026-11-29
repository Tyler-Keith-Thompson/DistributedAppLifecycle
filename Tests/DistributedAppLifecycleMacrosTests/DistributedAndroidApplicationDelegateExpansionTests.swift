// What `@DistributedAndroidApplicationDelegate` expands to: a record of kind "dana" (0x64616E61) holding the type's metatype as
// `any DistributedAndroidApplicationDelegate.Type`, and the conformance when the type doesn't declare it. The
// record is a call of #androidListenerRecord, which the table leaves unexpanded. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedAndroidApplicationDelegate: expansions")
struct DistributedAndroidApplicationDelegateExpansionTests {
    @Test("A final class at file scope becomes a record of kind dana and gains the conformance")
    func finalClassAtFileScope() {
        let source = """
            @DistributedAndroidApplicationDelegate
            final class CacheTrimmer {}
            """
        let expected = """
            final class CacheTrimmer {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616E61, storing: CacheTrimmer.self as any (AndroidListeners.DistributedAndroidApplicationDelegate).Type)
            }

            extension CacheTrimmer: AndroidListeners.DistributedAndroidApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct becomes a record of kind dana and gains the conformance")
    func structAtFileScope() {
        let source = """
            @DistributedAndroidApplicationDelegate
            struct CacheTrimmer {}
            """
        let expected = """
            struct CacheTrimmer {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616E61, storing: CacheTrimmer.self as any (AndroidListeners.DistributedAndroidApplicationDelegate).Type)
            }

            extension CacheTrimmer: AndroidListeners.DistributedAndroidApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct that declares init() among other initializers is accepted")
    func structWithInitAmongOthers() {
        let source = """
            @DistributedAndroidApplicationDelegate
            struct CacheTrimmer {
                init() {}
                init(name: String) {}
            }
            """
        let expected = """
            struct CacheTrimmer {
                init() {}
                init(name: String) {}
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616E61, storing: CacheTrimmer.self as any (AndroidListeners.DistributedAndroidApplicationDelegate).Type)
            }

            extension CacheTrimmer: AndroidListeners.DistributedAndroidApplicationDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A type that declares the conformance gets the record and no extension")
    func declaredConformance() {
        let source = """
            @DistributedAndroidApplicationDelegate
            final class CacheTrimmer: DistributedAndroidApplicationDelegate {}
            """
        let expected = """
            final class CacheTrimmer: DistributedAndroidApplicationDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #androidListenerRecord(kind: 0x64616E61, storing: CacheTrimmer.self as any (AndroidListeners.DistributedAndroidApplicationDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
