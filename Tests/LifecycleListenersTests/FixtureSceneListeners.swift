// Scene delegate listeners recorded by hand under the tests' own kinds, "dtsn" (0x6474_736E) and
// "dtsd" (0x6474_7364), never `LifecycleKind.sceneDelegate`, and the scene delegate's events as a
// value tests can take as arguments.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSets
import UIKit

/// The scene delegate methods `@DistributeSceneDelegates` forwards, each with the call that sends
/// it.
enum SceneEvent: String, CaseIterable, Sendable {
    case willConnect
    case didDisconnect
    case didBecomeActive
    case willResignActive
    case willEnterForeground
    case didEnterBackground
    case openURLContexts
    case willContinueUserActivity
    case continueUserActivity
    case didUpdateEffectiveGeometry

    /// The events that neither create nor release a scene's listeners, and that every deployment
    /// target has.
    static let notices: [SceneEvent] = [
        .didBecomeActive,
        .willResignActive,
        .willEnterForeground,
        .didEnterBackground,
        .openURLContexts,
        .willContinueUserActivity,
        .continueUserActivity,
    ]

    /// Sends the event to `listeners`, from `scene`, as `@DistributeSceneDelegates` does. Before
    /// iOS 26 the geometry change sends nothing.
    @MainActor
    func send(to listeners: inout SceneDelegateListeners, from scene: UIWindowScene) {
        switch self {
        case .willConnect:
            listeners.connect()
            listeners.scene(scene, willConnectTo: scene.session, options: .fixture)
        case .didDisconnect:
            listeners.sceneDidDisconnect(scene)
            listeners.disconnect()
        case .didBecomeActive: listeners.sceneDidBecomeActive(scene)
        case .willResignActive: listeners.sceneWillResignActive(scene)
        case .willEnterForeground: listeners.sceneWillEnterForeground(scene)
        case .didEnterBackground: listeners.sceneDidEnterBackground(scene)
        case .openURLContexts: listeners.scene(scene, openURLContexts: [])
        case .willContinueUserActivity: listeners.scene(scene, willContinueUserActivityWithType: "fixture")
        case .continueUserActivity: listeners.scene(scene, continue: NSUserActivity(activityType: "fixture"))
        case .didUpdateEffectiveGeometry:
            if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, *) {
                listeners.windowScene(scene, didUpdateEffectiveGeometry: scene.effectiveGeometry)
            }
        }
    }

    /// Sends the event to `delegate` through `UIWindowSceneDelegate`, from `scene`, as the system
    /// does. Before iOS 26 the geometry change sends nothing.
    @MainActor
    func send(to delegate: any UIWindowSceneDelegate, from scene: UIWindowScene) {
        switch self {
        case .willConnect: delegate.scene?(scene, willConnectTo: scene.session, options: .fixture)
        case .didDisconnect: delegate.sceneDidDisconnect?(scene)
        case .didBecomeActive: delegate.sceneDidBecomeActive?(scene)
        case .willResignActive: delegate.sceneWillResignActive?(scene)
        case .willEnterForeground: delegate.sceneWillEnterForeground?(scene)
        case .didEnterBackground: delegate.sceneDidEnterBackground?(scene)
        case .openURLContexts: delegate.scene?(scene, openURLContexts: [])
        case .willContinueUserActivity: delegate.scene?(scene, willContinueUserActivityWithType: "fixture")
        case .continueUserActivity: delegate.scene?(scene, continue: NSUserActivity(activityType: "fixture"))
        case .didUpdateEffectiveGeometry:
            if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, *) {
                delegate.windowScene?(scene, didUpdateEffectiveGeometry: scene.effectiveGeometry)
            }
        }
    }
}

extension UIScene.ConnectionOptions {
    /// Connection options with nothing in them, for tests that connect the test host's scene again.
    // UIKit offers no initializer, and only UIKit makes them, as a scene connects. The test host's
    // scene connected before any test ran, so the tests make an empty instance through the
    // Objective-C runtime's public class_createInstance. Neither the forwarding nor the fixtures
    // read it. The force cast can't fail: the instance is of the class it is cast to.
    static var fixture: UIScene.ConnectionOptions {
        class_createInstance(UIScene.ConnectionOptions.self, 0) as! UIScene.ConnectionOptions
    }
}

/// A listener a test created, held weakly, so the test can tell when it is released.
struct CreatedSceneListener {
    weak var listener: NSObject?
}

final class FirstSceneListener: NSObject, UIWindowSceneDelegate, DistributedSceneDelegate {
    static var calls: [SceneEvent: Int] = [:]
    static var created: [CreatedSceneListener] = []

    override init() {
        super.init()
        Self.created.append(CreatedSceneListener(listener: self))
    }

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) { Self.calls[.willConnect, default: 0] += 1 }
    func sceneDidDisconnect(_ scene: UIScene) { Self.calls[.didDisconnect, default: 0] += 1 }
    func sceneDidBecomeActive(_ scene: UIScene) { Self.calls[.didBecomeActive, default: 0] += 1 }
    func sceneWillResignActive(_ scene: UIScene) { Self.calls[.willResignActive, default: 0] += 1 }
    func sceneWillEnterForeground(_ scene: UIScene) { Self.calls[.willEnterForeground, default: 0] += 1 }
    func sceneDidEnterBackground(_ scene: UIScene) { Self.calls[.didEnterBackground, default: 0] += 1 }
    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) { Self.calls[.openURLContexts, default: 0] += 1 }
    func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) { Self.calls[.willContinueUserActivity, default: 0] += 1 }
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) { Self.calls[.continueUserActivity, default: 0] += 1 }
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) { Self.calls[.didUpdateEffectiveGeometry, default: 0] += 1 }
}

final class SecondSceneListener: NSObject, UIWindowSceneDelegate, DistributedSceneDelegate {
    static var calls: [SceneEvent: Int] = [:]
    static var created: [CreatedSceneListener] = []

    override init() {
        super.init()
        Self.created.append(CreatedSceneListener(listener: self))
    }

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) { Self.calls[.willConnect, default: 0] += 1 }
    func sceneDidDisconnect(_ scene: UIScene) { Self.calls[.didDisconnect, default: 0] += 1 }
    func sceneDidBecomeActive(_ scene: UIScene) { Self.calls[.didBecomeActive, default: 0] += 1 }
    func sceneWillResignActive(_ scene: UIScene) { Self.calls[.willResignActive, default: 0] += 1 }
    func sceneWillEnterForeground(_ scene: UIScene) { Self.calls[.willEnterForeground, default: 0] += 1 }
    func sceneDidEnterBackground(_ scene: UIScene) { Self.calls[.didEnterBackground, default: 0] += 1 }
    func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) { Self.calls[.openURLContexts, default: 0] += 1 }
    func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) { Self.calls[.willContinueUserActivity, default: 0] += 1 }
    func scene(_ scene: UIScene, continue userActivity: NSUserActivity) { Self.calls[.continueUserActivity, default: 0] += 1 }
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) { Self.calls[.didUpdateEffectiveGeometry, default: 0] += 1 }
}

/// Implements no scene delegate method at all, and isn't a window scene delegate.
final class SilentSceneListener: NSObject, DistributedSceneDelegate {
    static var created: [CreatedSceneListener] = []

    override init() {
        super.init()
        Self.created.append(CreatedSceneListener(listener: self))
    }
}

enum FixtureSceneListenerRecords {
    @LinkerSetEntry(kind: 0x6474_736E)  // "dtsn"
    static let first: any DistributedSceneDelegate.Type = FirstSceneListener.self

    @LinkerSetEntry(kind: 0x6474_736E)  // "dtsn"
    static let second: any DistributedSceneDelegate.Type = SecondSceneListener.self

    @LinkerSetEntry(kind: 0x6474_7364)  // "dtsd"
    static let silent: any DistributedSceneDelegate.Type = SilentSceneListener.self
}
#endif
