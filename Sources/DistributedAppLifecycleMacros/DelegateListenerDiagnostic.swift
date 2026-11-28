import SwiftDiagnostics
import SwiftSyntax

/// Why a listener macro such as `@DistributedAppDelegate` refuses a declaration, with the message
/// the compiler shows, naming the macro as it was written and the delegate a listener is, and the
/// node the message points at.
struct DelegateListenerDiagnostic: DiagnosticMessage {
    /// The ways a declaration can fail to be a delegate listener.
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
    /// The delegate a listener is, such as "an application delegate".
    let delegate: String
    let node: Syntax

    init(_ reason: Reason, macroName: String, delegate: String, at node: some SyntaxProtocol) {
        self.reason = reason
        self.macroName = macroName
        self.delegate = delegate
        self.node = Syntax(node)
    }

    var message: String {
        switch reason {
        case .notAClass:
            "'\(macroName)' applies to a final class: \(delegate) is an NSObject"
        case .notFinal:
            "'\(macroName)' applies to a final class: mark the class 'final'"
        case .noSuperclass:
            "'\(macroName)' applies to a subclass of NSObject: \(delegate) is an NSObject"
        case .noInitializer:
            "'\(macroName)' needs the class to have an 'init()': each listener is created with it"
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
