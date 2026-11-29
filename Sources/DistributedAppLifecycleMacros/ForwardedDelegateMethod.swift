import SwiftSyntax

/// A delegate method a distributing macro such as `@DistributeAppDelegates` forwards to the
/// listeners: its base name, its parameters, how the app's and the listeners' replies combine,
/// and the OS releases it needs.
///
/// Public only because ``ForwardedDelegate`` holds it; its members stay internal to the plugin.
public struct ForwardedDelegateMethod: Hashable, Sendable {
    /// One parameter of a forwarded method, as the macro writes it when it adds the method.
    struct Parameter: Hashable {
        /// The argument label, `_` for none.
        let label: String
        /// The parameter's name in the method the macro adds.
        let name: String
        /// The parameter's type, qualified with its module.
        let type: String
    }

    /// What a method's answer means, which says its type and how the answers combine.
    enum Answer: Hashable {
        /// Whether to go on: `true` only if the app and every listener say so.
        case shouldContinue
        /// Whether the event was handled: `true` if the app or any listener handled it.
        case handled
        /// Whether the app may quit: a cancel from the app or any listener over a later over a now.
        case shouldTerminate

        /// The answer's type, qualified with its module.
        var type: String {
            switch self {
            case .shouldContinue, .handled: "Bool"
            case .shouldTerminate: "AppKit.NSApplication.TerminateReply"
            }
        }

        /// The app's answer when its delegate has no such method, as a literal: the answer the
        /// system assumes for a delegate that doesn't implement it.
        var withoutMethod: String {
            switch self {
            case .shouldContinue: "true"
            case .handled: "false"
            case .shouldTerminate: "AppKit.NSApplication.TerminateReply.terminateNow"
            }
        }
    }

    /// How a method replies to the system.
    enum Reply: Hashable {
        /// It returns nothing.
        case nothing
        /// It returns a value that means `answer`.
        case answer(Answer)
        /// It calls the completion handler it takes last, once it and every listener are done.
        case completionHandler
        /// It is the async spelling Swift imports for a method that takes a completion handler: it
        /// returns, with a value of the type given or nothing for `nil`, once it and every
        /// listener are done.
        case asynchronous(returning: String?)

        /// Whether the method is async.
        var isAsynchronous: Bool {
            if case .asynchronous = self { true } else { false }
        }
    }

    /// What a method does to the listeners a delegate holds of its own, besides forwarding to them.
    enum ListenerLifetime: Hashable {
        /// Nothing: the listeners are the same before and after.
        case unchanged
        /// It creates them, by calling `connect()` before forwarding.
        case createdBefore
        /// It releases them, by calling `disconnect()` after forwarding.
        case releasedAfter
    }

    /// The method's base name, such as `applicationDidBecomeActive`.
    let baseName: String
    /// The method's parameters, in order.
    let parameters: [Parameter]
    /// How the method replies to the system.
    let reply: Reply
    /// Whether the macro adds the method to a delegate that doesn't declare it.
    ///
    /// A method whose mere presence changes what the system does is forwarded only when the app's
    /// delegate declares it, since a listener mustn't impose that on an app.
    let isAddedWhenMissing: Bool
    /// The `@available` attribute the method the macro adds carries, for a method newer than the
    /// package's deployment targets, or `nil` for one every target has.
    let availability: String?
    /// What the method does to the listeners the delegate holds of its own.
    let listenerLifetime: ListenerLifetime
    /// Whether the delegate protocol has other methods of the same base name and argument labels,
    /// told apart by their parameters' types alone, so a declaration is this method only when its
    /// parameter types match too.
    let isOverloaded: Bool
    /// Whether the listeners' forwarding takes the app's delegate too, as `from: self`, so it can
    /// treat the delegate as one more party: one that answers later, or that keeps working after
    /// the method returns.
    let passesDelegate: Bool

    /// The forwarded method among `methods` that `function` declares, or `nil` when it declares
    /// another.
    ///
    /// An async declaration is only ever an async method, and a synchronous one only a
    /// synchronous method, as UIKit has synchronous methods of the async spellings' labels.
    ///
    /// - Parameters:
    ///   - function: A method of the delegate.
    ///   - methods: The methods the macro forwards.
    init?(_ function: FunctionDeclSyntax, among methods: [Self]) {
        let parameters = function.signature.parameterClause.parameters
        let labels = parameters.map(\.firstName.text)
        let types = parameters.map { $0.type.unqualified }
        guard let method = methods.first(where: { method in
            method.baseName == function.name.text && method.parameters.map(\.label) == labels
                && method.reply.isAsynchronous == function.isAsynchronous
                && (!method.isOverloaded || method.parameters.map(\.unqualifiedType) == types)
        }) else {
            return nil
        }
        self = method
    }

    /// A forwarded method.
    ///
    /// - Parameters:
    ///   - baseName: The method's base name.
    ///   - parameters: The method's parameters, in order.
    ///   - reply: How the method replies to the system.
    ///   - isAddedWhenMissing: Whether the macro adds the method to a delegate that doesn't declare
    ///     it.
    ///   - availability: The `@available` attribute of the method the macro adds, or `nil` for one
    ///     every deployment target has.
    ///   - listenerLifetime: What the method does to the listeners the delegate holds of its own.
    ///   - isOverloaded: Whether the delegate protocol has other methods of the same base name and
    ///     argument labels, told apart by their parameters' types alone.
    ///   - passesDelegate: Whether the listeners' forwarding takes the app's delegate too.
    init(
        baseName: String,
        parameters: [Parameter],
        reply: Reply,
        isAddedWhenMissing: Bool = true,
        availability: String? = nil,
        listenerLifetime: ListenerLifetime = .unchanged,
        isOverloaded: Bool = false,
        passesDelegate: Bool = false
    ) {
        self.baseName = baseName
        self.parameters = parameters
        self.reply = reply
        self.isAddedWhenMissing = isAddedWhenMissing
        self.availability = availability
        self.listenerLifetime = listenerLifetime
        self.isOverloaded = isOverloaded
        self.passesDelegate = passesDelegate
    }

    /// The method as the delegate gets it when it doesn't declare it: no body of its own, so the
    /// attribute gives it one in which the app does nothing and, for a method that answers,
    /// answers as the system assumes for a delegate without it.
    ///
    /// - Parameters:
    ///   - attribute: The forwarding attribute's name, which gives the method its body.
    ///   - modifiers: The access the method takes, matching its class's.
    func synthesized(attribute: String, modifiers: String) -> DeclSyntax {
        let parameterList = parameters.map(\.declaration).joined(separator: ", ")
        let attributes = ([availability].compactMap(\.self) + ["@\(attribute)"]).joined(separator: "\n")
        return """
            \(raw: attributes)
            \(raw: modifiers)func \(raw: baseName)(\(raw: parameterList))\(raw: reply.returnClause)
            """
    }

    /// The call that hands the event to every listener, with the app's answer for a method that
    /// answers, or the app's body for one that takes a completion handler or is async.
    ///
    /// - Parameters:
    ///   - listeners: The expression whose method of this method's name forwards the event.
    ///   - arguments: The names of the method's parameters, in order.
    ///   - appAnswer: The name of the constant holding the app's own answer, for a method that
    ///     answers.
    ///   - appBody: The name of the local function holding the app's own body, for a method that
    ///     takes a completion handler or is async.
    func forwarding(to listeners: String, arguments: [TokenSyntax], appAnswer: TokenSyntax, appBody: TokenSyntax) -> ExprSyntax {
        let labeled = zip(parameters, arguments).map { parameter, argument in
            parameter.label == "_" ? argument.text : "\(parameter.label): \(argument.text)"
        }
        let delegate = passesDelegate ? ["from: self"] : []
        let argumentList = (labeled + reply.appArgument(appAnswer: appAnswer, appBody: appBody) + delegate).joined(separator: ", ")
        return """
            \(raw: listeners).\(raw: baseName)(\(raw: argumentList))
            """
    }

    /// The forwarding of a method that returns nothing, with the creation or release of the
    /// listeners around it.
    ///
    /// - Parameters:
    ///   - forwarding: The call that hands the event to every listener.
    ///   - listeners: The expression that forwarding calls.
    func statements(forwarding: ExprSyntax, to listeners: String) -> [CodeBlockItemSyntax] {
        switch listenerLifetime {
        case .unchanged: ["\(forwarding)"]
        case .createdBefore: ["\(raw: listeners).connect()", "\(forwarding)"]
        case .releasedAfter: ["\(forwarding)", "\(raw: listeners).disconnect()"]
        }
    }
}

extension ForwardedDelegateMethod {
    /// Every method the macro forwards for UIKit's `UIApplicationDelegate`.
    static let uiKit: [Self] = [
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
        .application([Parameter(label: "didDiscardSceneSessions", name: "sceneSessions", type: "Set<UIKit.UISceneSession>")], reply: .nothing),
        .application([Parameter(label: "didRegisterForRemoteNotificationsWithDeviceToken", name: "deviceToken", type: "Foundation.Data")], reply: .nothing),
        .application([Parameter(label: "didFailToRegisterForRemoteNotificationsWithError", name: "error", type: "any Swift.Error")], reply: .nothing),
        .application(
            [
                Parameter(label: "open", name: "url", type: "Foundation.URL"),
                Parameter(label: "options", name: "options", type: "[UIKit.UIApplication.OpenURLOptionsKey: Any]"),
            ],
            reply: .answer(.handled)
        ),
        .application([Parameter(label: "willContinueUserActivityWithType", name: "userActivityType", type: "String")], reply: .answer(.handled)),
        .application(
            [
                Parameter(label: "continue", name: "userActivity", type: "Foundation.NSUserActivity"),
                Parameter(label: "restorationHandler", name: "restorationHandler", type: "@escaping ([any UIKit.UIUserActivityRestoring]?) -> Void"),
            ],
            reply: .answer(.handled)
        ),
        .application(
            [
                Parameter(label: "didFailToContinueUserActivityWithType", name: "userActivityType", type: "String"),
                Parameter(label: "error", name: "error", type: "any Swift.Error"),
            ],
            reply: .nothing
        ),
        .application([Parameter(label: "didUpdate", name: "userActivity", type: "Foundation.NSUserActivity")], reply: .nothing),
        .application(
            [
                Parameter(label: "didReceiveRemoteNotification", name: "userInfo", type: "[AnyHashable: Any]"),
                Parameter(label: "fetchCompletionHandler", name: "completionHandler", type: "@escaping (UIKit.UIBackgroundFetchResult) -> Void"),
            ],
            reply: .completionHandler
        ),
        .application(
            [
                Parameter(label: "handleEventsForBackgroundURLSession", name: "identifier", type: "String"),
                Parameter(label: "completionHandler", name: "completionHandler", type: "@escaping () -> Void"),
            ],
            reply: .completionHandler
        ),
        .application(
            [
                Parameter(label: "performActionFor", name: "shortcutItem", type: "UIKit.UIApplicationShortcutItem"),
                Parameter(label: "completionHandler", name: "completionHandler", type: "@escaping (Bool) -> Void"),
            ],
            reply: .completionHandler
        ),
        // The async spellings Swift imports for the three above, which share their selectors, so a
        // delegate declares one spelling or the other. The synchronous
        // `application(_:didReceiveRemoteNotification:)`, deprecated, has the fetch one's labels
        // and isn't forwarded.
        .application(
            [Parameter(label: "didReceiveRemoteNotification", name: "userInfo", type: "[AnyHashable: Any]")],
            reply: .asynchronous(returning: "UIKit.UIBackgroundFetchResult")
        ),
        .application([Parameter(label: "handleEventsForBackgroundURLSession", name: "identifier", type: "String")], reply: .asynchronous(returning: nil)),
        .application([Parameter(label: "performActionFor", name: "shortcutItem", type: "UIKit.UIApplicationShortcutItem")], reply: .asynchronous(returning: "Bool")),
    ]

    /// A launch method, `application(_:<label>:)`, whose answer says whether to go on.
    fileprivate static func launch(_ label: String) -> Self {
        .application([Parameter(label: label, name: "launchOptions", type: "[UIKit.UIApplication.LaunchOptionsKey: Any]?")], reply: .answer(.shouldContinue))
    }

    /// A notice of a state change or system event, `<baseName>(_:)`, which doesn't answer.
    fileprivate static func notice(_ baseName: String) -> Self {
        Self(baseName: baseName, parameters: [.application], reply: .nothing)
    }

    /// A method named `application`, which takes the app and then `parameters`.
    ///
    /// A method that takes a completion handler, or its async spelling, is forwarded only when the
    /// app's delegate declares it: implementing one changes what the system does (it expects a
    /// background mode, or hands the delegate a shortcut).
    fileprivate static func application(_ parameters: [Parameter], reply: Reply) -> Self {
        Self(baseName: "application", parameters: [.application] + parameters, reply: reply, isAddedWhenMissing: reply != .completionHandler && !reply.isAsynchronous)
    }
}

extension ForwardedDelegateMethod.Reply {
    /// The return clause of the method the macro adds, empty for one that returns nothing.
    fileprivate var returnClause: String {
        switch self {
        case .nothing, .completionHandler: ""
        case .answer(let answer): " -> \(answer.type)"
        case .asynchronous(let type): " async" + (type.map { " -> \($0)" } ?? "")
        }
    }

    /// The argument that hands the listeners' forwarding the app's part of the reply, if it has one.
    fileprivate func appArgument(appAnswer: TokenSyntax, appBody: TokenSyntax) -> [String] {
        switch self {
        case .nothing: []
        case .answer: ["appAnswer: \(appAnswer.text)"]
        case .completionHandler, .asynchronous: ["appBody: \(appBody.text)"]
        }
    }
}

extension ForwardedDelegateMethod.Parameter {
    /// The `UIApplication` every forwarded UIKit method takes first.
    fileprivate static let application = Self(label: "_", name: "application", type: "UIKit.UIApplication")

    /// The parameter as a declaration writes it, its name left out when it equals the label.
    fileprivate var declaration: String {
        label == name ? "\(label): \(type)" : "\(label) \(name): \(type)"
    }

    /// The parameter's type with every qualifier left out, as ``TypeSyntax/unqualified`` gives a
    /// declaration's.
    fileprivate var unqualifiedType: String {
        TypeSyntax("\(raw: type)").unqualified
    }
}

extension TypeSyntax {
    /// The type's tokens without trivia and without each name that qualifies another
    /// (`Swift.Set<WatchKit.WKRefreshBackgroundTask>` is `Set<WKRefreshBackgroundTask>`), so a
    /// type matches however many of its modules a declaration spells.
    fileprivate var unqualified: String {
        let tokens = Array(tokens(viewMode: .sourceAccurate))
        let kinds = tokens.map(\.tokenKind)
        // A qualifier, and the period after it, which follows a qualifier.
        return tokens.indices
            .filter { !kinds.isQualifier(at: $0) && !kinds.isQualifier(at: $0 - 1) }
            .map { tokens[$0].text }
            .joined()
    }
}

extension [TokenKind] {
    /// Whether the token at `index` is a name the next token, a period, follows: a module or type
    /// that qualifies the name after the period. An index outside the tokens is no qualifier.
    fileprivate func isQualifier(at index: Int) -> Bool {
        guard indices.contains(index), indices.contains(index + 1), case .identifier = self[index] else { return false }
        return self[index + 1] == .period
    }
}

extension FunctionDeclSyntax {
    /// Whether the function is declared `async`.
    fileprivate var isAsynchronous: Bool {
        signature.effectSpecifiers?.asyncSpecifier != nil
    }

    /// Whether the function carries an attribute named `name`, as written.
    func hasAttribute(named name: String) -> Bool {
        attributes.contains { $0.as(AttributeSyntax.self)?.attributeName.trimmedDescription == name }
    }
}
