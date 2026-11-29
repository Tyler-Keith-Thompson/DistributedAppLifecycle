import SwiftDiagnostics
import SwiftSyntax

/// Why `@DistributedActivityDelegate`, `@DistributedAndroidApplicationDelegate` or
/// `@DistributedWindowsSessionDelegate` refuses a declaration, with the message the compiler shows,
/// naming the macro as it was written, and the node the message points at.
struct MainActorListenerDiagnostic: DiagnosticMessage {
    /// The ways a declaration can fail to be a main-actor listener.
    enum Reason: String {
        // Identifiers of their own: the other listener macros' refusals share the domain, with
        // messages that name NSObject or actors.
        /// The declaration isn't a struct or a class.
        case notAStructOrClass = "mainActorListenerNotAStructOrClass"
        /// The class isn't final.
        case notFinal = "mainActorListenerNotFinal"
        /// The type declares initializers, none of them `init()`.
        case noInitializer = "mainActorListenerNoInitializer"
    }

    let reason: Reason
    let macroName: String
    let node: Syntax

    init(_ reason: Reason, macroName: String, at node: some SyntaxProtocol) {
        self.reason = reason
        self.macroName = macroName
        self.node = Syntax(node)
    }

    var message: String {
        switch reason {
        case .notAStructOrClass:
            "'\(macroName)' applies to a struct or a final class: each listener is created with 'init()' on the main actor"
        case .notFinal:
            "'\(macroName)' applies to a struct or a final class: mark the class 'final'"
        case .noInitializer:
            "'\(macroName)' needs the type to have an 'init()': each listener is created with it"
        }
    }

    var diagnosticID: MessageID {
        MessageID(domain: "DistributedAppLifecycleMacros", id: reason.rawValue)
    }

    var severity: DiagnosticSeverity { .error }

    /// The error the expansion throws: this refusal as a diagnostic at ``node``.
    var error: DiagnosticsError {
        DiagnosticsError(diagnostics: [Diagnostic(node: node, message: self)])
    }
}
