// The control: what @DistributedSceneDelegate and @DistributeSceneDelegates accept, in a file
// that imports LifecycleListeners and UIKit and nothing else, as an app or a feature module would.
import LifecycleListeners
import UIKit

@DistributedSceneDelegate
final class AnalyticsSceneLifecycle: NSObject, UIWindowSceneDelegate {
    func sceneDidBecomeActive(_ scene: UIScene) {}

    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) {}
}

// A plain scene delegate, without the window scene's methods.
@DistributedSceneDelegate
final class SessionLifecycle: NSObject, UISceneDelegate {}

// Declares none: the macro adds every one, and the listeners' storage.
@DistributeSceneDelegates
final class EmptySceneDelegate: UIResponder, UIWindowSceneDelegate {}

// Declares some, as Xcode's template writes them, with a window the delegate keeps.
@DistributeSceneDelegates
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = scene as? UIWindowScene else { return }
        window = UIWindow(windowScene: windowScene)
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        window = nil
    }

    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) {}
}

// Public, so the methods the macro adds are public too.
@DistributeSceneDelegates
public final class PublicSceneDelegate: UIResponder, UIWindowSceneDelegate {}
