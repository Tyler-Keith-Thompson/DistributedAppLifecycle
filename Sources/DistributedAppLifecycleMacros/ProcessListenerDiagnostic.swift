import SwiftDiagnostics
import SwiftSyntax

/// Why `@DistributedProcessDelegate` refuses a declaration, with the message the compiler shows,
/// naming the macro as it was written, and the node the message points at.
struct ProcessListenerDiagnostic: DiagnosticMessage {
    /// The ways a declaration can fail to be a process listener.
    enum Reason: String {
        // Identifiers of their own: the application delegate listeners' refusals share the
        // domain, with messages that name NSObject.
        /// The declaration isn't a struct, an actor or a class.
        case notAStructActorOrClass
        /// The class isn't final.
        case notFinal = "processListenerNotFinal"
        /// The type declares initializers, none of them `init()`.
        case noInitializer = "processListenerNoInitializer"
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
        case .notAStructActorOrClass:
            "'\(macroName)' applies to a struct, an actor or a final class: each listener is created with 'init()'"
        case .notFinal:
            "'\(macroName)' applies to a struct, an actor or a final class: mark the class 'final'"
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
