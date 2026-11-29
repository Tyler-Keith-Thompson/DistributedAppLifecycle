// What `@DistributedProcessDelegate` refuses, each with its own error and no expansion: no record,
// and no conformance that would add a second error. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedProcessDelegate: refusals")
struct DistributedProcessDelegateDiagnosticTests {
    @Test("An enum is refused, at the declaration: a listener is an instance created with init()")
    func enumRefused() {
        let source = """
            @DistributedProcessDelegate
            enum MetricsLifecycle {}
            """
        let expected = """
            enum MetricsLifecycle {}
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' applies to a struct, an actor or a final class: each listener is created with 'init()'"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A protocol is refused, at the declaration")
    func protocolRefused() {
        let source = """
            @DistributedProcessDelegate
            protocol MetricsLifecycle {}
            """
        let expected = """
            protocol MetricsLifecycle {}
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' applies to a struct, an actor or a final class: each listener is created with 'init()'"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A static property is refused: a listener is a type")
    func propertyRefused() {
        let source = """
            enum Metrics {
                @DistributedProcessDelegate
                static let lifecycle = 1
            }
            """
        let expected = """
            enum Metrics {
                static let lifecycle = 1
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' applies to a struct, an actor or a final class: each listener is created with 'init()'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused, at its class keyword")
    func nonFinalClassRefused() {
        let source = """
            @DistributedProcessDelegate
            class MetricsLifecycle {}
            """
        let expected = """
            class MetricsLifecycle {}
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' applies to a struct, an actor or a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct whose initializers all take arguments is refused, at its name")
    func structWithoutInitRefused() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                init(name: String) {}
            }
            """
        let expected = """
            struct MetricsLifecycle {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An actor whose initializers all take arguments is refused, at its name")
    func actorWithoutInitRefused() {
        let source = """
            @DistributedProcessDelegate
            actor MetricsLifecycle {
                init(name: String) {}
            }
            """
        let expected = """
            actor MetricsLifecycle {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 7

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class whose designated initializers all take arguments is refused, at its name")
    func classWithoutInitRefused() {
        let source = """
            @DistributedProcessDelegate
            final class MetricsLifecycle {
                init(name: String) {}
            }
            """
        let expected = """
            final class MetricsLifecycle {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A failable init?() doesn't count as init()")
    func failableInitRefused() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                init?() {}
            }
            """
        let expected = """
            struct MetricsLifecycle {
                init?() {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A throwing init() doesn't count as init()")
    func throwingInitRefused() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                init() async throws {}
            }
            """
        let expected = """
            struct MetricsLifecycle {
                init() async throws {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An init() that takes a parameter with a default doesn't count as init()")
    func defaultedParameterInitRefused() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle {
                init(name: String = "metrics") {}
            }
            """
        let expected = """
            struct MetricsLifecycle {
                init(name: String = "metrics") {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A generic struct is refused with LinkerSets' error, at its generic parameters")
    func genericStructRefused() {
        let source = """
            @DistributedProcessDelegate
            struct MetricsLifecycle<Event> {}
            """
        let expected = """
            struct MetricsLifecycle<Event> {}
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' cannot apply to a generic type: a record holds one concrete type"
        let expectedLine: Int = 2
        let expectedColumn: Int = 24

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct in an extension that names a generic type's arguments is refused with LinkerSets' error")
    func structInGenericArgumentsExtensionRefused() {
        let source = """
            extension Feature<Int> {
                @DistributedProcessDelegate
                struct MetricsLifecycle {}
            }
            """
        let expected = """
            extension Feature<Int> {
                struct MetricsLifecycle {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' cannot apply to a member of a generic type: a record holds one concrete value"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct declared inside a function is refused with LinkerSets' error")
    func localStructRefused() {
        let source = """
            func setUp() {
                @DistributedProcessDelegate
                struct MetricsLifecycle {}
            }
            """
        let expected = """
            func setUp() {
                struct MetricsLifecycle {}
            }
            """
        let expectedMessage: String = "'@DistributedProcessDelegate' applies at file scope or in a type, not inside a function, closure or accessor: a record is a global"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedProcessDelegate": MacroSpec(type: DistributedProcessDelegateMacro.self, conformances: ["DistributedProcessDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
