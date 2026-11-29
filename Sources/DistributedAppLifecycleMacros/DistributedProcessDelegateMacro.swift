import LifecycleKinds
import LinkerSetsMacroSupport
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// `@DistributedProcessDelegate`: records a struct, an actor or a final class as a process
/// listener, a record of kind `LifecycleKind.processDelegate` holding its metatype as
/// `any ProcessListeners.DistributedProcessDelegate.Type`, and conforms the type to that protocol
/// when it doesn't declare it.
///
/// It refuses, each with an error of its own, a declaration that is none of those, a class that
/// isn't final, a type that declares initializers but no `init()` (async or not, but neither
/// failable nor throwing), and whatever LinkerSets refuses (a generic type, a type inside a
/// function, or one declared in a generic type's body or in an extension of one that names generic
/// arguments or has a `where` clause). A type in a plain extension of a generic type
/// (`extension Feature`) isn't seen as generic, so it fails inside the expansion instead.
public enum DistributedProcessDelegateMacro: LinkerSetMacro, ExtensionMacro {
    /// The protocol a listener conforms to, qualified with its module so a type of the same name
    /// where the macro is used can't stand in.
    static let listenerProtocol = "ProcessListeners.DistributedProcessDelegate"

    public static func kind(of attribute: AttributeSyntax) -> UInt32 {
        LifecycleKind.processDelegate
    }

    public static func requiredConformance(of attribute: AttributeSyntax) -> TypeSyntax? {
        "\(raw: listenerProtocol)"
    }

    // ProcessListeners' own record macro: it doesn't depend on LifecycleListeners, whose
    // `lifecycleListenerRecord` the app delegate macros expand to.
    public static var recordMacroName: String {
        "processListenerRecord"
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

    /// The conformance to `DistributedProcessDelegate`, when the type doesn't declare it.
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

    /// Why `declaration` can't be a process listener, or `nil` when it can as far as this macro
    /// checks; LinkerSets' own checks come after.
    private static func refusal(ofListener declaration: some SyntaxProtocol, attribute: AttributeSyntax) -> ProcessListenerDiagnostic? {
        let macroName = "@" + attribute.attributeName.trimmedDescription
        // An enum has no instance without a case to pick, and a protocol or extension is no type
        // to create; the lifecycle creates each listener with init().
        guard let listener = declaration.asProcessListener else {
            return ProcessListenerDiagnostic(.notAStructActorOrClass, macroName: macroName, at: declaration)
        }
        // A non-final class can meet the init() requirement only with a required initializer
        // declared in the class itself, which the macro's extension can't add.
        if let listener = listener.as(ClassDeclSyntax.self), !listener.isFinal {
            return ProcessListenerDiagnostic(.notFinal, macroName: macroName, at: listener.classKeyword)
        }
        // The requirement is `init() async`, which an async init() meets as well.
        guard listener.hasInitializerWithoutArguments(mayBeAsync: true) else {
            return ProcessListenerDiagnostic(.noInitializer, macroName: macroName, at: listener.name)
        }
        return nil
    }
}

extension SyntaxProtocol {
    /// The declaration as a type a process listener can be (a struct, an actor or a class), or
    /// `nil` when it is none of those.
    fileprivate var asProcessListener: (any DeclGroupSyntax & NamedDeclSyntax)? {
        if let structure = self.as(StructDeclSyntax.self) { return structure }
        if let actor = self.as(ActorDeclSyntax.self) { return actor }
        return self.as(ClassDeclSyntax.self)
    }
}
