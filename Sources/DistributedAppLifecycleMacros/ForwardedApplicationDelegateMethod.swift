import SwiftSyntax

/// An application delegate method `@DistributeAppDelegates` forwards to the listeners: its base
/// name, its parameters and how its answers combine.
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

    /// What a method's `Bool` answer means, which says how the answers combine.
    enum Answer: Hashable {
        /// Whether to go on: `true` only if the app and every listener say so.
        case shouldContinue
        /// Whether the event was handled: `true` if the app or any listener handled it.
        case handled

        /// The app's answer when its delegate has no such method, as a literal: the answer the
        /// system assumes for a delegate that doesn't implement it.
        var withoutMethod: String {
            switch self {
            case .shouldContinue: "true"
            case .handled: "false"
            }
        }
    }

    /// The method's base name, such as `applicationDidBecomeActive`.
    let baseName: String
    /// The method's parameters, in order.
    let parameters: [Parameter]
    /// What the method's answer means, or `nil` for a method that returns nothing.
    let answer: Answer?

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
        .application([Parameter(label: "didDiscardSceneSessions", name: "sceneSessions", type: "Set<UIKit.UISceneSession>")], answer: nil),
        .application(
            [
                Parameter(label: "open", name: "url", type: "Foundation.URL"),
                Parameter(label: "options", name: "options", type: "[UIKit.UIApplication.OpenURLOptionsKey: Any]"),
            ],
            answer: .handled
        ),
        .application([Parameter(label: "willContinueUserActivityWithType", name: "userActivityType", type: "String")], answer: .handled),
        .application(
            [
                Parameter(label: "continue", name: "userActivity", type: "Foundation.NSUserActivity"),
                Parameter(label: "restorationHandler", name: "restorationHandler", type: "@escaping ([any UIKit.UIUserActivityRestoring]?) -> Void"),
            ],
            answer: .handled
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

    private init(baseName: String, parameters: [Parameter], answer: Answer?) {
        self.baseName = baseName
        self.parameters = parameters
        self.answer = answer
    }

    /// The method as the app's delegate gets it when it doesn't declare it: no body of its own, so
    /// the attribute gives it one in which the app does nothing and, for a method that answers,
    /// answers as the system assumes for a delegate without it.
    ///
    /// - Parameter modifiers: The access the method takes, matching its class's.
    func synthesized(modifiers: String) -> DeclSyntax {
        let parameterList = parameters.map(\.declaration).joined(separator: ", ")
        return """
            @ForwardedToApplicationDelegates
            \(raw: modifiers)func \(raw: baseName)(\(raw: parameterList))\(raw: answer == nil ? "" : " -> Bool")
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
        let argumentList = (labeled + (answer == nil ? [] : ["appAnswer: \(appAnswer.text)"])).joined(separator: ", ")
        return """
            LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates.\(raw: baseName)(\(raw: argumentList))
            """
    }
}

extension ForwardedApplicationDelegateMethod {
    /// A launch method, `application(_:<label>:)`, whose answer says whether to go on.
    fileprivate static func launch(_ label: String) -> Self {
        .application([Parameter(label: label, name: "launchOptions", type: "[UIKit.UIApplication.LaunchOptionsKey: Any]?")], answer: .shouldContinue)
    }

    /// A notice of a state change or system event, `<baseName>(_:)`, which doesn't answer.
    fileprivate static func notice(_ baseName: String) -> Self {
        Self(baseName: baseName, parameters: [.application], answer: nil)
    }

    /// A method named `application`, which takes the app and then `parameters`.
    fileprivate static func application(_ parameters: [Parameter], answer: Answer?) -> Self {
        Self(baseName: "application", parameters: [.application] + parameters, answer: answer)
    }
}

extension ForwardedApplicationDelegateMethod.Parameter {
    /// The `UIApplication` every forwarded method takes first.
    fileprivate static let application = Self(label: "_", name: "application", type: "UIKit.UIApplication")

    /// The parameter as a declaration writes it, its name left out when it equals the label.
    fileprivate var declaration: String {
        label == name ? "\(label): \(type)" : "\(label) \(name): \(type)"
    }
}

extension FunctionDeclSyntax {
    /// Whether the function carries an attribute named `name`, as written.
    func hasAttribute(named name: String) -> Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription == name }
    }
}
