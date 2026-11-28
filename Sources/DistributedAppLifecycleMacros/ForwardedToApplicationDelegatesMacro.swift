import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@ForwardedToApplicationDelegates`: the body of a forwarded method of the app's delegate, which
/// runs the method's own body first and then hands the event, with the app's answer if it has one,
/// to every application delegate listener, for the methods of one platform's application delegate.
///
/// `@DistributeAppDelegates` puts it on each method it forwards. It refuses a declaration that
/// isn't one, and a method whose parameter has no name (`_`), as the listeners are passed it.
public protocol ApplicationDelegateForwardingMacro: BodyMacro {
    /// The methods the macro forwards.
    static var forwardedMethods: [ForwardedApplicationDelegateMethod] { get }
}

/// `@ForwardedToApplicationDelegates` on iOS, iPadOS, tvOS, visionOS and Mac Catalyst: the body of
/// a forwarded `UIApplicationDelegate` method.
public enum ForwardedToApplicationDelegatesMacro: ApplicationDelegateForwardingMacro {
    public static var forwardedMethods: [ForwardedApplicationDelegateMethod] { ForwardedApplicationDelegateMethod.uiKit }
}

/// `@ForwardedToApplicationDelegates` on macOS: the body of a forwarded `NSApplicationDelegate`
/// method.
public enum ForwardedToAppKitDelegatesMacro: ApplicationDelegateForwardingMacro {
    public static var forwardedMethods: [ForwardedApplicationDelegateMethod] { ForwardedApplicationDelegateMethod.appKit }
}

extension ApplicationDelegateForwardingMacro {
    public static func expansion(
        of node: AttributeSyntax,
        providingBodyFor declaration: some DeclSyntaxProtocol & WithOptionalCodeBlockSyntax,
        in context: some MacroExpansionContext
    ) throws -> [CodeBlockItemSyntax] {
        let macroName = "@" + node.attributeName.trimmedDescription
        guard let function = declaration.as(FunctionDeclSyntax.self), let method = ForwardedApplicationDelegateMethod(function, among: forwardedMethods) else {
            throw DistributeAppDelegatesDiagnostic(.notAForwardedMethod, macroName: macroName, at: declaration).error
        }
        let parameters = function.signature.parameterClause.parameters
        let names = try parameters.map { parameter in
            let name = parameter.secondName ?? parameter.firstName
            guard name.tokenKind != .wildcard else {
                throw DistributeAppDelegatesDiagnostic(.unnamedParameter, macroName: macroName, at: parameter).error
            }
            return name.trimmed
        }
        // The app's own body becomes a local function, so its `return`s end the app's part alone,
        // and it runs before any listener is created or called.
        let appBody = context.makeUniqueName("appBody")
        let appAnswer = context.makeUniqueName("appAnswer")
        let forwarding = method.forwarding(arguments: names, appAnswer: appAnswer, appBody: appBody)
        switch method.reply {
        case .nothing:
            // A method with no body, as `@DistributeAppDelegates` adds them, or an empty one, does
            // nothing of its own, so only the listeners are called.
            guard let body = function.body, !body.statements.isEmpty else { return ["\(forwarding)"] }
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
                "\(forwarding)",
            ]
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
        }
    }
}
