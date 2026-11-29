// What `@DistributedProcessDelegate` expands to: a record of kind "dprc" (0x64707263) holding the
// type's metatype as `any DistributedProcessDelegate.Type`, and the conformance when the type
// doesn't declare it. The record is a call of #processListenerRecord, which the table leaves
// unexpanded. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedProcessDelegate: expansions")
struct DistributedProcessDelegateExpansionTests {
    @Test("A struct at file scope becomes a record of kind dprc and gains the conformance")
    func structAtFileScope() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {}
            """
        let expected = """
            struct MetricsLifecycle {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An actor becomes a record of kind dprc and gains the conformance")
    func actorAtFileScope() {
        let source = """
            @DistributedProcessDelegate
            actor MetricsLifecycle {}
            """
        let expected = """
            actor MetricsLifecycle {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class needs no superclass: a process listener isn't an NSObject")
    func finalClassWithoutSuperclass() {
        let source = """
            @DistributedProcessDelegate
            final class MetricsLifecycle {}
            """
        let expected = """
            final class MetricsLifecycle {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class that inherits its init() from its superclass is accepted")
    func finalClassInheritingInit() {
        let source = """
            @DistributedProcessDelegate
            final class MetricsLifecycle: BaseLifecycle {
                convenience init(name: String) {
                    self.init()
                }
            }
            """
        let expected = """
            final class MetricsLifecycle: BaseLifecycle {
                convenience init(name: String) {
                    self.init()
                }
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct that declares init() among other initializers is accepted")
    func structDeclaringInit() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                let name: String
                init() {
                    name = "metrics"
                }
                init(name: String) {
                    self.name = name
                }
            }
            """
        let expected = """
            struct MetricsLifecycle {
                let name: String
                init() {
                    name = "metrics"
                }
                init(name: String) {
                    self.name = name
                }
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An async init() counts: the requirement is init() async")
    func asyncInitAccepted() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                let name: String
                init() async {
                    name = "metrics"
                }
            }
            """
        let expected = """
            struct MetricsLifecycle {
                let name: String
                init() async {
                    name = "metrics"
                }
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An init() inside an #if clause counts")
    func initInsideIfConfig() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                init(name: String) {}
                #if os(Linux)
                init() {}
                #endif
            }
            """
        let expected = """
            struct MetricsLifecycle {
                init(name: String) {}
                #if os(Linux)
                init() {}
                #endif
            }

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }

            extension MetricsLifecycle: ProcessListeners.DistributedProcessDelegate {
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A type that declares the conformance gets the record and no extension")
    func declaredConformance() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle: DistributedProcessDelegate {}
            """
        let expected = """
            struct MetricsLifecycle: DistributedProcessDelegate {}

            private enum __macro_local_15linkerSetRecordfMu_ {
                #processListenerRecord(kind: 0x64707263, storing: MetricsLifecycle.self as any (ProcessListeners.DistributedProcessDelegate).Type)
            }
            """

        // The compiler leaves out the protocols a type already conforms to; no conformances in
        // the spec stands for that.
        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
