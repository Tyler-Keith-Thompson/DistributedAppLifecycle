// What `@DistributedAppDelegate` refuses, each with its own error and no expansion: no record, and
// no conformance that would add a second error. Each test is self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributedAppDelegate: refusals")
struct DistributedAppDelegateDiagnosticTests {
    @Test("A struct is refused: an application delegate is a class")
    func structRefused() {
        let source = """
            @DistributedAppDelegate
            struct AnalyticsLifecycle {}
            """
        let expected = """
            struct AnalyticsLifecycle {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a final class: an application delegate is an NSObject"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An actor is refused: an application delegate is a class")
    func actorRefused() {
        let source = """
            @DistributedAppDelegate
            actor AnalyticsLifecycle {}
            """
        let expected = """
            actor AnalyticsLifecycle {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a final class: an application delegate is an NSObject"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A static property is refused: a listener is a type")
    func propertyRefused() {
        let source = """
            enum Analytics {
                @DistributedAppDelegate
                static let lifecycle = 1
            }
            """
        let expected = """
            enum Analytics {
                static let lifecycle = 1
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a final class: an application delegate is an NSObject"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class that isn't final is refused, at its class keyword")
    func nonFinalClassRefused() {
        let source = """
            @DistributedAppDelegate
            class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
            """
        let expected = """
            class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a final class: mark the class 'final'"
        let expectedLine: Int = 2
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A final class with no superclass is refused, at its name")
    func classWithoutSuperclassRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle {}
            """
        let expected = """
            final class AnalyticsLifecycle {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies to a subclass of NSObject: an application delegate is an NSObject"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class whose designated initializers all take arguments is refused, at its name")
    func classWithoutInitRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init(name: String) {}
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init(name: String) {}
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' needs the class to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A failable init?() doesn't count as init()")
    func failableInitRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                override init?() {}
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                override init?() {}
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' needs the class to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A throwing init() doesn't count as init()")
    func throwingInitRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init() throws {}
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init() throws {}
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' needs the class to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An async init() doesn't count as init(): an application delegate listener is created synchronously")
    func asyncInitRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init() async {}
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init() async {}
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' needs the class to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("An init() that takes a parameter with a default doesn't count as init()")
    func defaultedParameterInitRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init(name: String = "analytics") {}
            }
            """
        let expected = """
            final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
                init(name: String = "analytics") {}
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' needs the class to have an 'init()': each listener is created with it"
        let expectedLine: Int = 2
        let expectedColumn: Int = 13

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A generic class is refused with LinkerSets' error, at its generic parameters")
    func genericClassRefused() {
        let source = """
            @DistributedAppDelegate
            final class AnalyticsLifecycle<Event>: NSObject, UIApplicationDelegate {}
            """
        let expected = """
            final class AnalyticsLifecycle<Event>: NSObject, UIApplicationDelegate {}
            """
        let expectedMessage: String = "'@DistributedAppDelegate' cannot apply to a generic type: a record holds one concrete type"
        let expectedLine: Int = 2
        let expectedColumn: Int = 31

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A class declared inside a function is refused with LinkerSets' error")
    func localClassRefused() {
        let source = """
            func setUp() {
                @DistributedAppDelegate
                final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
            }
            """
        let expected = """
            func setUp() {
                final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
            }
            """
        let expectedMessage: String = "'@DistributedAppDelegate' applies at file scope or in a type, not inside a function, closure or accessor: a record is a global"
        let expectedLine: Int = 2
        let expectedColumn: Int = 5

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["DistributedAppDelegate": MacroSpec(type: DistributedAppDelegateMacro.self, conformances: ["DistributedApplicationDelegate"])],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
