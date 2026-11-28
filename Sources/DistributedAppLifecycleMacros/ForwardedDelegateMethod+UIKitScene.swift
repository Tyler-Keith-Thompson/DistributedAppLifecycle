extension ForwardedDelegateMethod {
    /// Every method the macro forwards for UIKit's `UIWindowSceneDelegate`. None answers or takes a
    /// completion handler, so the macro adds each one the delegate doesn't declare.
    // Not `windowScene(_:didUpdate:interfaceOrientation:traitCollection:)`: it is deprecated from
    // iOS 26 and unavailable on tvOS, and the method that replaces it is forwarded instead.
    static let uiKitScene: [Self] = [
        .scene(
            [
                Parameter(label: "willConnectTo", name: "session", type: "UIKit.UISceneSession"),
                Parameter(label: "options", name: "connectionOptions", type: "UIKit.UIScene.ConnectionOptions"),
            ],
            listenerLifetime: .createdBefore
        ),
        .sceneNotice("sceneDidDisconnect", listenerLifetime: .releasedAfter),
        .sceneNotice("sceneDidBecomeActive"),
        .sceneNotice("sceneWillResignActive"),
        .sceneNotice("sceneWillEnterForeground"),
        .sceneNotice("sceneDidEnterBackground"),
        .scene([Parameter(label: "openURLContexts", name: "urlContexts", type: "Set<UIKit.UIOpenURLContext>")]),
        .scene([Parameter(label: "willContinueUserActivityWithType", name: "userActivityType", type: "String")]),
        .scene([Parameter(label: "continue", name: "userActivity", type: "Foundation.NSUserActivity")]),
        Self(
            baseName: "windowScene",
            parameters: [
                Parameter(label: "_", name: "windowScene", type: "UIKit.UIWindowScene"),
                Parameter(label: "didUpdateEffectiveGeometry", name: "previousEffectiveGeometry", type: "UIKit.UIWindowScene.Geometry"),
            ],
            reply: .nothing,
            availability: "@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)"
        ),
    ]

    /// A notice of a scene's state change, `<baseName>(_:)`, which takes the scene.
    fileprivate static func sceneNotice(_ baseName: String, listenerLifetime: ListenerLifetime = .unchanged) -> Self {
        Self(baseName: baseName, parameters: [.scene], reply: .nothing, listenerLifetime: listenerLifetime)
    }

    /// A method named `scene`, which takes the scene and then `parameters`.
    fileprivate static func scene(_ parameters: [Parameter], listenerLifetime: ListenerLifetime = .unchanged) -> Self {
        Self(baseName: "scene", parameters: [.scene] + parameters, reply: .nothing, listenerLifetime: listenerLifetime)
    }
}

extension ForwardedDelegateMethod.Parameter {
    /// The `UIScene` every forwarded scene method but the window scene's takes first.
    fileprivate static let scene = Self(label: "_", name: "scene", type: "UIKit.UIScene")
}
