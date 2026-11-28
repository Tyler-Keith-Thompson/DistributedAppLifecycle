// Scene delegates marked @DistributeSceneDelegates, and a listener marked @DistributedSceneDelegate
// that they reach. Both macros use the production kind, LifecycleKind.sceneDelegate, as they take
// none, so these fixtures can't have one of their own: the listener writes what it sees to
// `LifecycleLog`, and tests read the log rather than the whole family.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import UIKit

@MainActor
@DistributedSceneDelegate
final class LoggingSceneListener: NSObject, UIWindowSceneDelegate {
    static var created: [CreatedSceneListener] = []

    override init() {
        super.init()
        Self.created.append(CreatedSceneListener(listener: self))
    }

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        LifecycleLog.events.append("scene listener: willConnect")
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        LifecycleLog.events.append("scene listener: didDisconnect")
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        LifecycleLog.events.append("scene listener: didBecomeActive")
    }

    func sceneWillResignActive(_ scene: UIScene) {
        LifecycleLog.events.append("scene listener: willResignActive")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        LifecycleLog.events.append("scene listener: willEnterForeground")
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        LifecycleLog.events.append("scene listener: didEnterBackground")
    }

    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        LifecycleLog.events.append("scene listener: openURLContexts")
    }

    func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) {
        LifecycleLog.events.append("scene listener: willContinueUserActivity")
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        LifecycleLog.events.append("scene listener: continueUserActivity")
    }

    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) {
        LifecycleLog.events.append("scene listener: didUpdateEffectiveGeometry")
    }
}

// Declares every forwarded method, each logging before the listeners run.
@DistributeSceneDelegates
final class NoticingFixtureSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        LifecycleLog.events.append("app: willConnect")
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        LifecycleLog.events.append("app: didDisconnect")
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
        LifecycleLog.events.append("app: didBecomeActive")
    }

    func sceneWillResignActive(_ scene: UIScene) {
        LifecycleLog.events.append("app: willResignActive")
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        LifecycleLog.events.append("app: willEnterForeground")
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        LifecycleLog.events.append("app: didEnterBackground")
    }

    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        LifecycleLog.events.append("app: openURLContexts")
    }

    func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) {
        LifecycleLog.events.append("app: willContinueUserActivity")
    }

    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        LifecycleLog.events.append("app: continueUserActivity")
    }

    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) {
        LifecycleLog.events.append("app: didUpdateEffectiveGeometry")
    }
}

// Declares none: the macro adds every one.
@DistributeSceneDelegates
final class EmptyFixtureSceneDelegate: UIResponder, UIWindowSceneDelegate {}
#endif
