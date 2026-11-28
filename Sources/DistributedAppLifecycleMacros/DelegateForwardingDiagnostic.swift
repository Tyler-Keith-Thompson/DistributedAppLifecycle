import SwiftDiagnostics
import SwiftSyntax

/// Why a distributing macro such as `@DistributeAppDelegates`, or the attribute it puts on each
/// forwarded method, refuses a declaration, with the message the compiler shows, naming the macro
/// as it was written, and the node the message points at.
struct DelegateForwardingDiagnostic: DiagnosticMessage {
    /// The ways a declaration can fail to forward a delegate's events.
    enum Reason: String {
        /// The distributing macro is on something other than a class.
        case notAClass
        /// The forwarding attribute is on a declaration that isn't a method it forwards.
        case notAForwardedMethod
        /// A forwarded method's parameter has no name the forwarding can pass on.
        case unnamedParameter
    }

    let reason: Reason
    let macroName: String
    /// The delegate whose methods are forwarded, which gives the refusals their words.
    let forwarded: ForwardedDelegate
    let node: Syntax

    init(_ reason: Reason, macroName: String, forwarded: ForwardedDelegate, at node: some SyntaxProtocol) {
        self.reason = reason
        self.macroName = macroName
        self.forwarded = forwarded
        self.node = Syntax(node)
    }

    var message: String {
        switch reason {
        case .notAClass:
            "'\(macroName)' applies to a class: \(forwarded.delegate) is an NSObject"
        case .notAForwardedMethod:
            "'\(macroName)' applies to \(forwarded.method) that '@\(forwarded.distributingMacro)' forwards"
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
