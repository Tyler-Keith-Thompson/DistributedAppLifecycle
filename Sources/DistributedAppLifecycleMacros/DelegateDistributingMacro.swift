import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// A distributing macro such as `@DistributeAppDelegates`: makes a delegate forward the methods of
/// ``forwardedDelegate`` to every listener.
///
/// Each forwarded method the class declares in its body gets the forwarding attribute, which keeps
/// the method's own body and runs it first; each it doesn't declare is added with that attribute
/// and no body, which the attribute fills (an app answer of `true` for a launch method), except a
/// method whose presence changes what the system does, which is forwarded only when declared. A
/// method inside an `#if` clause counts as declared. The delegate's stored members, if it holds
/// listeners of its own, are added too. It refuses a declaration that isn't a class.
public protocol DelegateDistributingMacro: MemberMacro, MemberAttributeMacro {
    /// The delegate whose methods the macro forwards.
    static var forwardedDelegate: ForwardedDelegate { get }
}

extension DelegateDistributingMacro {
    /// The stored members, then the forwarded methods the class doesn't declare, with the class's
    /// access.
    public static func expansion(
        of node: AttributeSyntax,
        providingMembersOf declaration: some DeclGroupSyntax,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        let forwarded = forwardedDelegate
        guard let delegate = declaration.as(ClassDeclSyntax.self) else {
            throw DelegateForwardingDiagnostic(.notAClass, macroName: "@" + node.attributeName.trimmedDescription, forwarded: forwarded, at: declaration).error
        }
        let methods = forwarded.methods
        let declared = Set(delegate.memberBlock.members.functions.compactMap { ForwardedDelegateMethod($0, among: methods) })
        // A method that witnesses a protocol requirement of a public class must be public too.
        let modifiers = delegate.isPublic ? "public " : ""
        let storedMembers = forwarded.storedMembers.map { DeclSyntax("\(raw: $0)") }
        let addedMethods = methods
            .filter { $0.isAddedWhenMissing && !declared.contains($0) }
            .map { $0.synthesized(attribute: forwarded.forwardingAttribute, modifiers: modifiers) }
        return storedMembers + addedMethods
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
        let forwarded = forwardedDelegate
        guard declaration.is(ClassDeclSyntax.self),
              let function = member.as(FunctionDeclSyntax.self),
              ForwardedDelegateMethod(function, among: forwarded.methods) != nil,
              !function.hasAttribute(named: forwarded.forwardingAttribute)
        else { return [] }
        return [AttributeSyntax(attributeName: IdentifierTypeSyntax(name: .identifier(forwarded.forwardingAttribute)))]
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
