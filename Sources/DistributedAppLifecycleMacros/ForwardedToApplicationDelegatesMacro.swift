import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@ForwardedToApplicationDelegates`: the body of a launch method of the app's delegate, which runs
/// the method's own body first and then hands the event, and the app's answer, to every
/// application delegate listener.
///
/// `@DistributeAppDelegates` puts it on each method it forwards. It refuses a declaration that
/// isn't one, and a method whose parameter has no name (`_`), as the listeners are passed it.
public enum ForwardedToApplicationDelegatesMacro: BodyMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingBodyFor declaration: some DeclSyntaxProtocol & WithOptionalCodeBlockSyntax,
        in context: some MacroExpansionContext
    ) throws -> [CodeBlockItemSyntax] {
        let macroName = "@" + node.attributeName.trimmedDescription
        guard let function = declaration.as(FunctionDeclSyntax.self), let method = ForwardedApplicationDelegateMethod(function) else {
            throw DistributeAppDelegatesDiagnostic(.notAForwardedMethod, macroName: macroName, at: declaration).error
        }
        let names = try function.signature.parameterClause.parameters.map { parameter in
            let name = parameter.secondName ?? parameter.firstName
            guard name.tokenKind != .wildcard else {
                throw DistributeAppDelegatesDiagnostic(.unnamedParameter, macroName: macroName, at: parameter).error
            }
            return name.trimmed
        }
        // The app's own body becomes a local function, so its `return`s answer for the app alone,
        // and it runs before any listener is created or called.
        let appBody = context.makeUniqueName("appBody")
        let appAnswer = context.makeUniqueName("appAnswer")
        // Each statement trimmed, so the body takes the expansion's indentation rather than the
        // source's. A method with no body, as `@DistributeAppDelegates` adds them, answers `true`.
        let statements = CodeBlockItemListSyntax(function.body?.statements.map(\.trimmed) ?? ["true"]).formatted()
        let forwarding = method.forwarding(application: names[0], launchOptions: names[1], appAnswer: appAnswer)
        return [
            """
            func \(appBody)() -> Bool {
                \(statements)
            }
            """,
            "let \(appAnswer) = \(appBody)()",
            "return \(forwarding)",
        ]
    }
}
