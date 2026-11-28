import SwiftSyntax

/// An application delegate method `@DistributeAppDelegates` forwards to the listeners, named by
/// its selector's labels.
enum ForwardedApplicationDelegateMethod: CaseIterable {
    /// `application(_:willFinishLaunchingWithOptions:)`.
    case willFinishLaunching
    /// `application(_:didFinishLaunchingWithOptions:)`.
    case didFinishLaunching

    /// The label of the method's second parameter, which tells the launch methods apart.
    var secondLabel: String {
        switch self {
        case .willFinishLaunching: "willFinishLaunchingWithOptions"
        case .didFinishLaunching: "didFinishLaunchingWithOptions"
        }
    }

    /// The method's full name, as a member macro's `names:` and a diagnostic spell it.
    var name: String {
        "application(_:\(secondLabel):)"
    }

    /// The forwarded method `function` declares, or `nil` when it declares another.
    init?(_ function: FunctionDeclSyntax) {
        let labels = function.signature.parameterClause.parameters.map(\.firstName.text)
        guard function.name.text == "application", labels.count == 2, labels[0] == "_",
              let method = Self.allCases.first(where: { $0.secondLabel == labels[1] })
        else { return nil }
        self = method
    }

    /// The method as the app's delegate gets it when it doesn't declare it: no body of its own, so
    /// the attribute gives it one in which the app answers `true`.
    ///
    /// - Parameter modifiers: The access the method takes, matching its class's.
    func synthesized(modifiers: String) -> DeclSyntax {
        """
        @ForwardedToApplicationDelegates
        \(raw: modifiers)func application(_ application: UIKit.UIApplication, \(raw: secondLabel) launchOptions: [UIKit.UIApplication.LaunchOptionsKey: Any]?) -> Bool
        """
    }

    /// The call that hands the event to every listener, the app's answer beside it.
    ///
    /// - Parameters:
    ///   - application: The name of the method's `UIApplication` parameter.
    ///   - launchOptions: The name of its launch options parameter.
    ///   - appAnswer: The name of the constant holding the app's own answer.
    func forwarding(application: TokenSyntax, launchOptions: TokenSyntax, appAnswer: TokenSyntax) -> ExprSyntax {
        """
        LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.application(\(application), \(raw: secondLabel): \(launchOptions), appAnswer: \(appAnswer))
        """
    }
}

extension FunctionDeclSyntax {
    /// Whether the function carries an attribute named `name`, as written.
    func hasAttribute(named name: String) -> Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription == name }
    }
}
