import SwiftDiagnostics
import SwiftSyntax

/// Why `@DistributedAppDelegate` refuses a declaration, with the message the compiler shows, naming
/// the macro as it was written, and the node the message points at.
struct DistributedAppDelegateDiagnostic: DiagnosticMessage {
    /// The ways a declaration can fail to be an application delegate listener.
    enum Reason: String {
        /// The declaration isn't a class.
        case notAClass
        /// The class isn't final.
        case notFinal
        /// The class has no superclass, so it can't be an NSObject.
        case noSuperclass
        /// The class declares initializers, none of them `init()`.
        case noInitializer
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
        case .notAClass:
            "'\(macroName)' applies to a final class: an application delegate is an NSObject"
        case .notFinal:
            "'\(macroName)' applies to a final class: mark the class 'final'"
        case .noSuperclass:
            "'\(macroName)' applies to a subclass of NSObject: an application delegate is an NSObject"
        case .noInitializer:
            "'\(macroName)' needs the class to have an 'init()': each listener is created with it, once"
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
