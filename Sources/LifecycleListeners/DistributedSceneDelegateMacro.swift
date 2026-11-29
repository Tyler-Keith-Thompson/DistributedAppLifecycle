#if canImport(UIKit) && !os(watchOS)
/// Makes a final class one of the program's scene delegate listeners.
///
/// The class gets every event a scene's delegate forwards, through the `UIWindowSceneDelegate`
/// methods it implements. Each scene has a listener of its own: one is created with `init()` when
/// the scene connects, and released once the scene has disconnected:
///
/// ```swift
/// @DistributedSceneDelegate
/// final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {
///     func sceneDidBecomeActive(_ scene: UIScene) {
///         analytics.sceneBecameActive(scene.session.persistentIdentifier)
///     }
/// }
/// ```
///
/// The macro conforms the class to ``DistributedSceneDelegate`` and writes a LinkerSets
/// record of kind `LifecycleKind.sceneDelegate` holding its type, which each scene's
/// ``SceneDelegateListeners`` reads as the scene connects. Nothing else registers it.
///
/// It is a compile-time error to apply it to anything but a final class that subclasses `NSObject`
/// (directly or not) and has an `init()`, to a generic class, or to one declared inside a function,
/// in a generic type's body, or in an extension of one that names generic arguments
/// (`extension Feature<Int>`) or has a `where` clause. The macro reports each of these with its own
/// error. A class declared in a plain `extension Feature` of a generic type fails too, but inside
/// the expansion, since that extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedSceneDelegate)
public macro DistributedSceneDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedSceneDelegateMacro")
#endif
