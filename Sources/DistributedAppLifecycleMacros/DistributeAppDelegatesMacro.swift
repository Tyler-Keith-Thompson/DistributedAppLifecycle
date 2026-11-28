import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@DistributeAppDelegates`: makes the app's delegate forward its lifecycle methods to every
/// application delegate listener, the methods of one platform's application delegate.
///
/// Each forwarded method the class declares in its body gets `@ForwardedToApplicationDelegates`,
/// which keeps the method's own body and runs it first; each it doesn't declare is added with that
/// attribute and no body, which the attribute fills (an app answer of `true` for a launch method),
/// except a method whose presence changes what the system does, which is forwarded only when
/// declared. A method inside an `#if` clause counts as declared. It refuses a declaration that
/// isn't a class.
public protocol ApplicationDelegateDistributingMacro: MemberMacro, MemberAttributeMacro {
    /// The methods the macro forwards.
    static var forwardedMethods: [ForwardedApplicationDelegateMethod] { get }
}

/// `@DistributeAppDelegates` on iOS, iPadOS, tvOS, visionOS and Mac Catalyst: forwards
/// `UIApplicationDelegate`'s methods.
public enum DistributeAppDelegatesMacro: ApplicationDelegateDistributingMacro {
    public static var forwardedMethods: [ForwardedApplicationDelegateMethod] { ForwardedApplicationDelegateMethod.uiKit }
}

/// `@DistributeAppDelegates` on macOS: forwards `NSApplicationDelegate`'s methods.
public enum DistributeAppKitDelegatesMacro: ApplicationDelegateDistributingMacro {
    public static var forwardedMethods: [ForwardedApplicationDelegateMethod] { ForwardedApplicationDelegateMethod.appKit }
}

extension ApplicationDelegateDistributingMacro {
    /// The attribute each forwarded method gets, as the macro's name.
    static var forwardingAttribute: String { "ForwardedToApplicationDelegates" }

    /// The forwarded methods the class doesn't declare, with the class's access.
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        guard let delegate = declaration.as(ClassDeclSyntax.self) else {
            throw DistributeAppDelegatesDiagnostic(.notAClass, macroName: "@" + node.attributeName.trimmedDescription, at: declaration).error
        }
        let methods = forwardedMethods
        let declared = Set(delegate.memberBlock.members.functions.compactMap { ForwardedApplicationDelegateMethod($0, among: methods) })
        // A method that witnesses a protocol requirement of a public class must be public too.
        let modifiers = delegate.isPublic ? "public " : ""
        return methods
            .filter { $0.isAddedWhenMissing && !declared.contains($0) }
            .map { $0.synthesized(modifiers: modifiers) }
    }

    /// The forwarding attribute, on each forwarded method the class declares that doesn't carry it.
    ///
    /// A refused declaration gets no attributes: the member expansion's error says why.
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingAttributesFor member: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [AttributeSyntax] {
        guard declaration.is(ClassDeclSyntax.self),
              let function = member.as(FunctionDeclSyntax.self),
              ForwardedApplicationDelegateMethod(function, among: forwardedMethods) != nil,
              !function.hasAttribute(named: forwardingAttribute)
        else { return [] }
        return [AttributeSyntax(attributeName: IdentifierTypeSyntax(name: .identifier(forwardingAttribute)))]
    }
}

extension ClassDeclSyntax {
    /// Whether the class is `public` or `open`.
    fileprivate var isPublic: Bool {
        modifiers.contains { [TokenKind.keyword(.public), .keyword(.open)].contains($0.name.tokenKind) }
    }
}

extension MemberBlockItemListSyntax {
    /// The functions among the members, those inside `#if` clauses included.
    fileprivate var functions: [FunctionDeclSyntax] {
        flatMap { member -> [FunctionDeclSyntax] in
            if let function = member.decl.as(FunctionDeclSyntax.self) { return [function] }
            guard let conditional = member.decl.as(IfConfigDeclSyntax.self) else { return [] }
            return conditional.clauses.flatMap { clause -> [FunctionDeclSyntax] in
                guard case .decls(let members) = clause.elements else { return [] }
                return members.functions
            }
        }
    }
}
