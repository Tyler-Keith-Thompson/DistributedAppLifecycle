import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// A forwarding attribute such as `@ForwardedToApplicationDelegates`: the body of a forwarded
/// method of a delegate, which runs the method's own body first and then hands the event, with the
/// app's answer if it has one, to every listener, for the methods of ``forwardedDelegate``.
///
/// The distributing macro puts it on each method it forwards. It refuses a declaration that isn't
/// one, and a method whose parameter has no name (`_`), as the listeners are passed it.
public protocol DelegateForwardingMacro: BodyMacro {
    /// The delegate whose methods the attribute forwards.
    static var forwardedDelegate: ForwardedDelegate { get }
}

extension DelegateForwardingMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingBodyFor declaration: some DeclSyntaxProtocol & WithOptionalCodeBlockSyntax,
        in context: some MacroExpansionContext
    ) throws -> [CodeBlockItemSyntax] {
        let macroName = "@" + node.attributeName.trimmedDescription
        let forwarded = forwardedDelegate
        guard let function = declaration.as(FunctionDeclSyntax.self), let method = ForwardedDelegateMethod(function, among: forwarded.methods) else {
            throw DelegateForwardingDiagnostic(.notAForwardedMethod, macroName: macroName, forwarded: forwarded, at: declaration).error
        }
        let parameters = function.signature.parameterClause.parameters
        let names = try parameters.map { parameter in
            let name = parameter.secondName ?? parameter.firstName
            guard name.tokenKind != .wildcard else {
                throw DelegateForwardingDiagnostic(.unnamedParameter, macroName: macroName, forwarded: forwarded, at: parameter).error
            }
            return name.trimmed
        }
        // The app's own body becomes a local function, so its `return`s end the app's part alone,
        // and it runs before any listener is created or called.
        let appBody = context.makeUniqueName("appBody")
        let appAnswer = context.makeUniqueName("appAnswer")
        let forwarding = method.forwarding(to: forwarded.listeners, arguments: names, appAnswer: appAnswer, appBody: appBody)
        switch method.reply {
        case .nothing:
            // A method with no body, as the distributing macro adds them, or an empty one, does
            // nothing of its own, so only the listeners are called.
            let listenerStatements = method.statements(forwarding: forwarding, to: forwarded.listeners)
            guard let body = function.body, !body.statements.isEmpty else { return listenerStatements }
            // Each statement trimmed, so the body takes the expansion's indentation rather than
            // the source's.
            let statements = CodeBlockItemListSyntax(body.statements.map(\.trimmed)).formatted()
            return [
                """
                func \(appBody)() {
                    \(statements)
                }
                """,
                "\(appBody)()",
            ] + listenerStatements
        case .answer(let answer):
            // A method with no body answers as the system assumes for a delegate without it.
            let statements = CodeBlockItemListSyntax(function.body?.statements.map(\.trimmed) ?? ["\(raw: answer.withoutMethod)"]).formatted()
            return [
                """
                func \(appBody)() -> \(raw: answer.type) {
                    \(statements)
                }
                """,
                "let \(appAnswer) = \(appBody)()",
                "return \(forwarding)",
            ]
        case .completionHandler:
            // The app's body takes the completion handler under the name it gave it, so its calls
            // reach the app's handler from the forwarding rather than the system's, which the
            // forwarding calls once the app and every listener have called theirs. Every method
            // of this kind takes the handler last, after the app, so `last` is never nil.
            let handlerParameter = zip(names, parameters).map { name, parameter in "_ \(name.text): \(parameter.type.trimmedDescription)" }.last ?? ""
            let statements = CodeBlockItemListSyntax(function.body?.statements.map(\.trimmed) ?? []).formatted()
            return [
                """
                func \(appBody)(\(raw: handlerParameter)) {
                    \(statements)
                }
                """,
                "\(forwarding)",
            ]
        case .asynchronous:
            // The app's body keeps the return clause it was declared with, which its `return`s are
            // written for. The forwarding awaits it before handing the event to any listener, then
            // returns once every listener is done.
            let returnClause = function.signature.returnClause.map { " " + $0.trimmedDescription } ?? ""
            let statements = CodeBlockItemListSyntax(function.body?.statements.map(\.trimmed) ?? []).formatted()
            return [
                """
                func \(appBody)() async\(raw: returnClause) {
                    \(statements)
                }
                """,
                "return await \(forwarding)",
            ]
        }
    }
}
