// What `@DistributedWindowsSessionDelegate` refuses, each with its own error and no expansion: no record, and no conformance
// that would add a second error. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedWindowsSessionDelegate: refusals")
struct DistributedWindowsSessionDelegateDiagnosticTests {
    @Test("An enum is refused, at the declaration: a listener is an instance created with init()")
    func enumRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            enum DraftSaver {}
            """
        let expected = """
            enum DraftSaver {}
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An actor is refused, at the declaration: listeners are isolated to the main actor")
    func actorRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            actor DraftSaver {}
            """
        let expected = """
            actor DraftSaver {}
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A protocol is refused, at the declaration")
    func protocolRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            protocol DraftSaver {}
            """
        let expected = """
            protocol DraftSaver {}
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused, at its class keyword")
    func nonFinalClassRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            class DraftSaver {}
            """
        let expected = """
            class DraftSaver {}
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' applies to a struct or a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct whose initializers all take arguments is refused, at its name")
    func structWithoutInitRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            struct DraftSaver {
                init(name: String) {}
            }
            """
        let expected = """
            struct DraftSaver {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class whose designated initializers all take arguments is refused, at its name")
    func finalClassWithoutInitRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            final class DraftSaver {
                init(name: String) {}
            }
            """
        let expected = """
            final class DraftSaver {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An async init() doesn't count: listeners are created inside a window procedure, which is synchronous")
    func asyncInitRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            struct DraftSaver {
                init() async {}
            }
            """
        let expected = """
            struct DraftSaver {
                init() async {}
            }
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A throwing init() doesn't count as init()")
    func throwingInitRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            struct DraftSaver {
                init() throws {}
            }
            """
        let expected = """
            struct DraftSaver {
                init() throws {}
            }
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A generic struct is refused with LinkerSets' error, at its generic parameters")
    func genericStructRefused() {
        let source = """
            @DistributedWindowsSessionDelegate
            struct DraftSaver<Event> {}
            """
        let expected = """
            struct DraftSaver<Event> {}
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' cannot apply to a generic type: a record holds one concrete type"
        let expectedLine: Int = 2
        let expectedColumn: Int = 18

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct declared inside a function is refused with LinkerSets' error")
    func localStructRefused() {
        let source = """
            func setUp() {
                @DistributedWindowsSessionDelegate
                struct DraftSaver {}
            }
            """
        let expected = """
            func setUp() {
                struct DraftSaver {}
            }
            """
        let expectedMessage: String = "'@DistributedWindowsSessionDelegate' applies at file scope or in a type, not inside a function, closure or accessor: a record is a global"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedWindowsSessionDelegate": MacroSpec(type: DistributedWindowsSessionDelegateMacro.self, conformances: ["DistributedWindowsSessionDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
