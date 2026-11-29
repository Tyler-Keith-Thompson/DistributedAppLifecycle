// What `@DistributedActivityDelegate` refuses, each with its own error and no expansion: no record, and no conformance
// that would add a second error. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedActivityDelegate: refusals")
struct DistributedActivityDelegateDiagnosticTests {
    @Test("An enum is refused, at the declaration: a listener is an instance created with init()")
    func enumRefused() {
        let source = """
            @DistributedActivityDelegate
            enum ScreenTimer {}
            """
        let expected = """
            enum ScreenTimer {}
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An actor is refused, at the declaration: listeners are isolated to the main actor")
    func actorRefused() {
        let source = """
            @DistributedActivityDelegate
            actor ScreenTimer {}
            """
        let expected = """
            actor ScreenTimer {}
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A protocol is refused, at the declaration")
    func protocolRefused() {
        let source = """
            @DistributedActivityDelegate
            protocol ScreenTimer {}
            """
        let expected = """
            protocol ScreenTimer {}
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused, at its class keyword")
    func nonFinalClassRefused() {
        let source = """
            @DistributedActivityDelegate
            class ScreenTimer {}
            """
        let expected = """
            class ScreenTimer {}
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' applies to a struct or a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct whose initializers all take arguments is refused, at its name")
    func structWithoutInitRefused() {
        let source = """
            @DistributedActivityDelegate
            struct ScreenTimer {
                init(name: String) {}
            }
            """
        let expected = """
            struct ScreenTimer {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class whose designated initializers all take arguments is refused, at its name")
    func finalClassWithoutInitRefused() {
        let source = """
            @DistributedActivityDelegate
            final class ScreenTimer {
                init(name: String) {}
            }
            """
        let expected = """
            final class ScreenTimer {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An async init() doesn't count: listeners are created inside a synchronous JNI call")
    func asyncInitRefused() {
        let source = """
            @DistributedActivityDelegate
            struct ScreenTimer {
                init() async {}
            }
            """
        let expected = """
            struct ScreenTimer {
                init() async {}
            }
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A throwing init() doesn't count as init()")
    func throwingInitRefused() {
        let source = """
            @DistributedActivityDelegate
            struct ScreenTimer {
                init() throws {}
            }
            """
        let expected = """
            struct ScreenTimer {
                init() throws {}
            }
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A generic struct is refused with LinkerSets' error, at its generic parameters")
    func genericStructRefused() {
        let source = """
            @DistributedActivityDelegate
            struct ScreenTimer<Event> {}
            """
        let expected = """
            struct ScreenTimer<Event> {}
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' cannot apply to a generic type: a record holds one concrete type"
        let expectedLine: Int = 2
        let expectedColumn: Int = 19

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct declared inside a function is refused with LinkerSets' error")
    func localStructRefused() {
        let source = """
            func setUp() {
                @DistributedActivityDelegate
                struct ScreenTimer {}
            }
            """
        let expected = """
            func setUp() {
                struct ScreenTimer {}
            }
            """
        let expectedMessage: String = "'@DistributedActivityDelegate' applies at file scope or in a type, not inside a function, closure or accessor: a record is a global"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedActivityDelegate": MacroSpec(type: DistributedActivityDelegateMacro.self, conformances: ["DistributedActivityDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
