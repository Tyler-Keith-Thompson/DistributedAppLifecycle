import SwiftSyntax

/// An application delegate method `@DistributeAppDelegates` forwards to the listeners: its base
/// name, its parameters and whether it answers.
struct ForwardedApplicationDelegateMethod: Hashable {
    /// One parameter of a forwarded method, as the macro writes it when it adds the method.
    struct Parameter: Hashable {
        /// The argument label, `_` for none.
        let label: String
        /// The parameter's name in the method the macro adds.
        let name: String
        /// The parameter's type, qualified with its module.
        let type: String
    }

    /// The method's base name, such as `applicationDidBecomeActive`.
    let baseName: String
    /// The method's parameters, in order.
    let parameters: [Parameter]
    /// Whether the method answers whether to go on, `true` only if the app and every listener say
    /// so; a method that doesn't answer returns nothing.
    let answers: Bool

    /// Every method the macro forwards.
    static let all: [Self] = [
        .launch("willFinishLaunchingWithOptions"),
        .launch("didFinishLaunchingWithOptions"),
        .notice("applicationDidBecomeActive"),
        .notice("applicationWillResignActive"),
        .notice("applicationDidEnterBackground"),
        .notice("applicationWillEnterForeground"),
        .notice("applicationWillTerminate"),
        .notice("applicationDidReceiveMemoryWarning"),
        .notice("applicationSignificantTimeChange"),
        .notice("applicationProtectedDataWillBecomeUnavailable"),
        .notice("applicationProtectedDataDidBecomeAvailable"),
        Self(
            baseName: "application",
            parameters: [.application, Parameter(label: "didDiscardSceneSessions", name: "sceneSessions", type: "Set<UIKit.UISceneSession>")],
            answers: false
        ),
    ]

    /// The forwarded method `function` declares, or `nil` when it declares another.
    init?(_ function: FunctionDeclSyntax) {
        let labels = function.signature.parameterClause.parameters.map(\.firstName.text)
        guard let method = Self.all.first(where: { $0.baseName == function.name.text && $0.parameters.map(\.label) == labels }) else {
            return nil
        }
        self = method
    }

    private init(baseName: String, parameters: [Parameter], answers: Bool) {
        self.baseName = baseName
        self.parameters = parameters
        self.answers = answers
    }

    /// The method as the app's delegate gets it when it doesn't declare it: no body of its own, so
    /// the attribute gives it one in which the app does nothing and, for a method that answers,
    /// answers `true`.
    ///
    /// - Parameter modifiers: The access the method takes, matching its class's.
    func synthesized(modifiers: String) -> DeclSyntax {
        let parameterList = parameters.map { "\($0.label) \($0.name): \($0.type)" }.joined(separator: ", ")
        return """
            @ForwardedToApplicationDelegates
            \(raw: modifiers)func \(raw: baseName)(\(raw: parameterList))\(raw: answers ? " -> Bool" : "")
            """
    }

    /// The call that hands the event to every listener, with the app's answer for a method that
    /// answers.
    ///
    /// - Parameters:
    ///   - arguments: The names of the method's parameters, in order.
    ///   - appAnswer: The name of the constant holding the app's own answer, for a method that
    ///     answers.
    func forwarding(arguments: [TokenSyntax], appAnswer: TokenSyntax) -> ExprSyntax {
        let labeled = zip(parameters, arguments).map { parameter, argument in
            parameter.label == "_" ? argument.text : "\(parameter.label): \(argument.text)"
        }
        let argumentList = (labeled + (answers ? ["appAnswer: \(appAnswer.text)"] : [])).joined(separator: ", ")
        return """
            LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.\(raw: baseName)(\(raw: argumentList))
            """
    }
}

extension ForwardedApplicationDelegateMethod {
    /// A launch method, `application(_:<label>:)`, which answers.
    fileprivate static func launch(_ label: String) -> Self {
        let launchOptions = Parameter(label: label, name: "launchOptions", type: "[UIKit.UIApplication.LaunchOptionsKey: Any]?")
        return Self(baseName: "application", parameters: [.application, launchOptions], answers: true)
    }

    /// A notice of a state change or system event, `<baseName>(_:)`, which doesn't answer.
    fileprivate static func notice(_ baseName: String) -> Self {
        Self(baseName: baseName, parameters: [.application], answers: false)
    }
}

extension ForwardedApplicationDelegateMethod.Parameter {
    /// The `UIApplication` every forwarded method takes first.
    fileprivate static let application = Self(label: "_", name: "application", type: "UIKit.UIApplication")
}

extension FunctionDeclSyntax {
    /// Whether the function carries an attribute named `name`, as written.
    func hasAttribute(named name: String) -> Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription == name }
    }
}
