import LinkerSetsMacroSupport
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// A listener macro such as `@DistributedAppDelegate`: records a final class as a delegate
/// listener, a record of kind ``listenerKind`` holding the class's metatype as an existential of
/// ``listenerProtocol``, and conforms the class to that protocol when it doesn't declare it.
///
/// It refuses, each with an error of its own, a declaration that isn't a class, a class that
/// isn't final, one with no superclass, one that declares initializers but no `init()`, and
/// whatever LinkerSets refuses (a generic class, a class inside a function or declared in a generic
/// type's body). A class in an extension of a generic type isn't seen as generic, so it fails
/// inside the expansion instead.
public protocol DelegateListenerMacro: LinkerSetMacro, ExtensionMacro {
    /// The kind of the listener records the macro writes, one per delegate family and platform.
    static var listenerKind: UInt32 { get }

    /// The protocol a listener conforms to, qualified with its module so a type of the same name
    /// where the macro is used can't stand in.
    static var listenerProtocol: String { get }

    /// The delegate a listener is, as the refusals name it, such as "an application delegate".
    static var delegateDescription: String { get }
}

extension DelegateListenerMacro {
    public static func kind(of attribute: AttributeSyntax) -> UInt32 {
        listenerKind
    }

    public static func requiredConformance(of attribute: AttributeSyntax) -> TypeSyntax? {
        "\(raw: listenerProtocol)"
    }

    public static var recordMacroName: String {
        "lifecycleListenerRecord"
    }

    /// The record, as a peer, or the error that says why the declaration can't be a listener.
    public static func expansion(
        of node: AttributeSyntax,
        providingPeersOf declaration: some DeclSyntaxProtocol,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        if let refusal = refusal(ofListener: declaration, attribute: node) { throw refusal.error }
        return try recordPeers(of: node, providingPeersOf: declaration, in: context)
    }

    /// The conformance to ``listenerProtocol``, when the class doesn't declare it.
    ///
    /// A refused declaration gets no extension: the peer's error says why, and an extension would
    /// only add a second error about the same declaration.
    public static func expansion(
        of node: AttributeSyntax,
        attachedTo declaration: some DeclGroupSyntax,
        providingExtensionsOf type: some TypeSyntaxProtocol,
        conformingTo protocols: [TypeSyntax],
        in context: some MacroExpansionContext
    ) throws -> [ExtensionDeclSyntax] {
        guard !protocols.isEmpty,
              refusal(ofListener: declaration, attribute: node) == nil,
              try refusal(of: node, providingPeersOf: declaration, in: context) == nil
        else { return [] }
        return [try ExtensionDeclSyntax("extension \(type.trimmed): \(raw: listenerProtocol) {}")]
    }

    /// Why `declaration` can't be a delegate listener, or `nil` when it can as far as this macro
    /// checks; LinkerSets' own checks come after.
    private static func refusal(ofListener declaration: some SyntaxProtocol, attribute: AttributeSyntax) -> DelegateListenerDiagnostic? {
        let macroName = "@" + attribute.attributeName.trimmedDescription
        let delegate = delegateDescription
        // Every delegate protocol refines NSObjectProtocol, which only a class can adopt.
        guard let listener = declaration.as(ClassDeclSyntax.self) else {
            return DelegateListenerDiagnostic(.notAClass, macroName: macroName, delegate: delegate, at: declaration)
        }
        // A non-final class can meet the init() requirement only with a required initializer
        // declared in the class itself, which the macro's extension can't add.
        guard listener.isFinal else {
            return DelegateListenerDiagnostic(.notFinal, macroName: macroName, delegate: delegate, at: listener.classKeyword)
        }
        // Without a superclass the class can't conform to NSObjectProtocol. With one, whether it
        // descends from NSObject is the compiler's to check: the syntax doesn't say.
        guard listener.inheritanceClause != nil else {
            return DelegateListenerDiagnostic(.noSuperclass, macroName: macroName, delegate: delegate, at: listener.name)
        }
        guard listener.hasInitializerWithoutArguments else {
            return DelegateListenerDiagnostic(.noInitializer, macroName: macroName, delegate: delegate, at: listener.name)
        }
        return nil
    }
}

extension ClassDeclSyntax {
    /// Whether the class is marked `final`.
    fileprivate var isFinal: Bool {
        modifiers.contains { $0.name.tokenKind == .keyword(.final) }
    }

    /// Whether the class has an `init()` that neither fails, throws nor suspends: one it declares,
    /// or NSObject's, which it inherits while it declares no designated initializer.
    fileprivate var hasInitializerWithoutArguments: Bool {
        let initializers = memberBlock.members.initializers
        return !initializers.contains(where: \.isDesignated) || initializers.contains(where: \.takesNoArguments)
    }
}

extension MemberBlockItemListSyntax {
    /// The initializers among the members, those inside `#if` clauses included.
    fileprivate var initializers: [InitializerDeclSyntax] {
        flatMap { member -> [InitializerDeclSyntax] in
            if let initializer = member.decl.as(InitializerDeclSyntax.self) { return [initializer] }
            guard let conditional = member.decl.as(IfConfigDeclSyntax.self) else { return [] }
            return conditional.clauses.flatMap { clause -> [InitializerDeclSyntax] in
                guard case .decls(let members) = clause.elements else { return [] }
                return members.initializers
            }
        }
    }
}

extension InitializerDeclSyntax {
    /// Whether the initializer is designated rather than `convenience`.
    fileprivate var isDesignated: Bool {
        !modifiers.contains { $0.name.tokenKind == .keyword(.convenience) }
    }

    /// Whether the initializer is `init()`: no parameters, not failable, not throwing or async.
    fileprivate var takesNoArguments: Bool {
        optionalMark == nil && signature.effectSpecifiers == nil && signature.parameterClause.parameters.isEmpty
    }
}
