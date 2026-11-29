import LinkerSetsMacroSupport
import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxBuilder
import SwiftSyntaxMacros

/// What the macros of listeners isolated to the main actor and created with a synchronous `init()`
/// share (`@DistributedActivityDelegate`, `@DistributedAndroidApplicationDelegate` and
/// `@DistributedWindowsSessionDelegate`): each records a struct or a final class with an `init()` as a
/// listener, a record holding its metatype as `any <listenerProtocol>.Type`, and conforms the type
/// to that protocol when it doesn't declare it. They differ in the kind, the protocol and the
/// record macro.
///
/// It refuses, each with an error of its own, a declaration that is neither a struct nor a class
/// (an actor can't be isolated to the main actor, as the protocols are), a class that isn't final,
/// a type that declares initializers but no `init()` (neither failable, throwing nor async), and
/// whatever LinkerSets refuses (a generic type, a type inside a function, or one declared in a
/// generic type's body or in an extension of one that names generic arguments or has a `where`
/// clause). A type in a plain extension of a generic type (`extension Feature`) isn't seen as
/// generic, so it fails inside the expansion instead.
public protocol MainActorListenerMacro: LinkerSetMacro, ExtensionMacro {
    /// The protocol a listener conforms to, qualified with its module so a type of the same name
    /// where the macro is used can't stand in.
    static var listenerProtocol: String { get }

    /// The record macro the expansion calls, declared by the listener protocol's module, so a
    /// module that marks listeners depends on that module alone.
    static var recordMacroName: String { get }
}

extension MainActorListenerMacro {
    public static func requiredConformance(of attribute: AttributeSyntax) -> TypeSyntax? {
        "\(raw: listenerProtocol)"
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

    /// The conformance to the listener protocol, when the type doesn't declare it.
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

    /// Why `declaration` can't be a listener, or `nil` when it can as far as this macro
    /// checks; LinkerSets' own checks come after.
    private static func refusal(ofListener declaration: some SyntaxProtocol, attribute: AttributeSyntax) -> MainActorListenerDiagnostic? {
        let macroName = "@" + attribute.attributeName.trimmedDescription
        // An enum has no instance without a case to pick, a protocol or extension is no type to
        // create, and an actor can't be isolated to the main actor, where every listener is
        // created and called.
        guard let listener = declaration.asMainActorListener else {
            return MainActorListenerDiagnostic(.notAStructOrClass, macroName: macroName, at: declaration)
        }
        // A non-final class can meet the init() requirement only with a required initializer
        // declared in the class itself, which the macro's extension can't add.
        if let listener = listener.as(ClassDeclSyntax.self), !listener.isFinal {
            return MainActorListenerDiagnostic(.notFinal, macroName: macroName, at: listener.classKeyword)
        }
        // The requirement is a synchronous init(): the listeners are created inside a JNI call or a window procedure.
        guard listener.hasInitializerWithoutArguments(mayBeAsync: false) else {
            return MainActorListenerDiagnostic(.noInitializer, macroName: macroName, at: listener.name)
        }
        return nil
    }
}

extension SyntaxProtocol {
    /// The declaration as a type a main-actor listener can be (a struct or a class), or `nil` when
    /// it is neither.
    fileprivate var asMainActorListener: (any DeclGroupSyntax & NamedDeclSyntax)? {
        if let structure = self.as(StructDeclSyntax.self) { return structure }
        return self.as(ClassDeclSyntax.self)
    }
}
