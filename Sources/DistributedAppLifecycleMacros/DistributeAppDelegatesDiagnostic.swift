import SwiftDiagnostics
import SwiftSyntax

/// Why `@DistributeAppDelegates`, or the attribute it puts on each forwarded method, refuses a
/// declaration, with the message the compiler shows, naming the macro as it was written, and the
/// node the message points at.
struct DistributeAppDelegatesDiagnostic: DiagnosticMessage {
    /// The ways a declaration can fail to forward the app delegate's events.
    enum Reason: String {
        /// `@DistributeAppDelegates` is on something other than a class.
        case notAClass
        /// The forwarding attribute is on a declaration that isn't a method it forwards.
        case notAForwardedMethod
        /// A forwarded method's parameter has no name the forwarding can pass on.
        case unnamedParameter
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
            "'\(macroName)' applies to a class: the app's delegate is an NSObject"
        case .notAForwardedMethod:
            "'\(macroName)' applies to a method it forwards: "
                + ForwardedApplicationDelegateMethod.allCases.map { "'\($0.name)'" }.joined(separator: " or ")
        case .unnamedParameter:
            "'\(macroName)' needs the parameter named: the listeners get it too"
        }
    }

    var diagnosticID: MessageID {
        MessageID(domain: "DistributedAppLifecycleMacros", id: "forwarding." + reason.rawValue)
    }

    var severity: DiagnosticSeverity { .error }

    /// The error the expansion throws: this refusal as a diagnostic at ``node``.
    var error: DiagnosticsError {
        DiagnosticsError(diagnostics: [Diagnostic(node: node, message: self)])
    }
}
