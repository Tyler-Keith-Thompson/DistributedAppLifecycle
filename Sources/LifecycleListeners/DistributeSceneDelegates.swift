#if canImport(UIKit) && !os(watchOS)
/// Makes a scene's delegate forward its lifecycle events to listeners of that scene, one of each
/// scene delegate listener.
///
/// Mark the app's real scene delegate with it and keep its code as it is:
///
/// ```swift
/// @DistributeSceneDelegates
/// final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
///     var window: UIWindow?
///
///     func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
///         guard let windowScene = scene as? UIWindowScene else { return }
///         window = UIWindow(windowScene: windowScene)
///     }
/// }
/// ```
///
/// UIKit makes one scene delegate per scene, and each delegate the macro marks holds listeners of
/// its own: when its scene connects, it creates one listener of each type marked
/// ``DistributedSceneDelegate()``, and once its scene has disconnected, it releases them. An
/// event before the scene connects or after it disconnects reaches no listener.
///
/// When the system calls a forwarded method, the delegate's own body runs first, then the method
/// of every listener of the scene that implements it, in no particular order. The macro adds each
/// forwarded method the delegate doesn't declare, so the listeners get it either way. It forwards:
///
/// - `scene(_:willConnectTo:options:)`, which creates the scene's listeners before they get it, and
///   `sceneDidDisconnect(_:)`, which releases them after they get it.
/// - The state changes `sceneDidBecomeActive(_:)`, `sceneWillResignActive(_:)`,
///   `sceneWillEnterForeground(_:)` and `sceneDidEnterBackground(_:)`.
/// - `scene(_:openURLContexts:)`, `scene(_:willContinueUserActivityWithType:)` and
///   `scene(_:continue:)`.
/// - `windowScene(_:didUpdateEffectiveGeometry:)`, from iOS, tvOS and visionOS 26. A delegate that
///   declares it marks it `@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)`.
///
/// Declare the forwarded methods in the class's body, not in an extension: the macro sees only
/// the body, and adds each method it doesn't find there, so one in an extension is declared twice.
/// Each forwarded method's parameters need names, as the listeners get them too.
///
/// It is a compile-time error to apply it to anything but a class.
@attached(
    member,
    names: named(_sceneDelegateListeners),
    named(scene(_:willConnectTo:options:)),
    named(sceneDidDisconnect(_:)),
    named(sceneDidBecomeActive(_:)),
    named(sceneWillResignActive(_:)),
    named(sceneWillEnterForeground(_:)),
    named(sceneDidEnterBackground(_:)),
    named(scene(_:openURLContexts:)),
    named(scene(_:willContinueUserActivityWithType:)),
    named(scene(_:continue:)),
    named(windowScene(_:didUpdateEffectiveGeometry:))
)
@attached(memberAttribute)
public macro DistributeSceneDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributeSceneDelegatesMacro")

/// The body of a forwarded method of a scene's delegate: the method's own body, then every
/// listener of the scene.
///
/// ``DistributeSceneDelegates()`` puts it on each method it forwards; code doesn't write it. It is
/// a compile-time error on any other declaration, and on a forwarded method with an unnamed
/// parameter.
@attached(body)
public macro ForwardedToSceneDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "ForwardedToSceneDelegatesMacro")
#endif
