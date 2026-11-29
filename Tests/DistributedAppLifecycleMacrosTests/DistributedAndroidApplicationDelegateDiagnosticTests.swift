// What `@DistributedAndroidApplicationDelegate` refuses, each with its own error and no expansion: no record, and no conformance
// that would add a second error. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedAndroidApplicationDelegate: refusals")
struct DistributedAndroidApplicationDelegateDiagnosticTests {
    @Test("An enum is refused, at the declaration: a listener is an instance created with init()")
    func enumRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            enum CacheTrimmer {}
            """
        let expected = """
            enum CacheTrimmer {}
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An actor is refused, at the declaration: listeners are isolated to the main actor")
    func actorRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            actor CacheTrimmer {}
            """
        let expected = """
            actor CacheTrimmer {}
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A protocol is refused, at the declaration")
    func protocolRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            protocol CacheTrimmer {}
            """
        let expected = """
            protocol CacheTrimmer {}
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused, at its class keyword")
    func nonFinalClassRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            class CacheTrimmer {}
            """
        let expected = """
            class CacheTrimmer {}
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' applies to a struct or a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct whose initializers all take arguments is refused, at its name")
    func structWithoutInitRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            struct CacheTrimmer {
                init(name: String) {}
            }
            """
        let expected = """
            struct CacheTrimmer {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class whose designated initializers all take arguments is refused, at its name")
    func finalClassWithoutInitRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            final class CacheTrimmer {
                init(name: String) {}
            }
            """
        let expected = """
            final class CacheTrimmer {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An async init() doesn't count: listeners are created inside a synchronous JNI call")
    func asyncInitRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            struct CacheTrimmer {
                init() async {}
            }
            """
        let expected = """
            struct CacheTrimmer {
                init() async {}
            }
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A throwing init() doesn't count as init()")
    func throwingInitRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            struct CacheTrimmer {
                init() throws {}
            }
            """
        let expected = """
            struct CacheTrimmer {
                init() throws {}
            }
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' needs the type to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 8

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A generic struct is refused with LinkerSets' error, at its generic parameters")
    func genericStructRefused() {
        let source = """
            @DistributedAndroidApplicationDelegate
            struct CacheTrimmer<Event> {}
            """
        let expected = """
            struct CacheTrimmer<Event> {}
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' cannot apply to a generic type: a record holds one concrete type"
        let expectedLine: Int = 2
        let expectedColumn: Int = 20

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct declared inside a function is refused with LinkerSets' error")
    func localStructRefused() {
        let source = """
            func setUp() {
                @DistributedAndroidApplicationDelegate
                struct CacheTrimmer {}
            }
            """
        let expected = """
            func setUp() {
                struct CacheTrimmer {}
            }
            """
        let expectedMessage: String = "'@DistributedAndroidApplicationDelegate' applies at file scope or in a type, not inside a function, closure or accessor: a record is a global"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAndroidApplicationDelegate": MacroSpec(type: DistributedAndroidApplicationDelegateMacro.self, conformances: ["DistributedAndroidApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
