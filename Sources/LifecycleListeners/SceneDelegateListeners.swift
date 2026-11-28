#if canImport(UIKit) && !os(watchOS)
import UIKit

/// The scene delegate listeners of one scene: created when the scene connects, released when it
/// disconnects.
///
/// UIKit makes one scene delegate per scene, and `@DistributeSceneDelegates` gives each one of
/// these, so every scene has listeners of its own. Until the scene connects, and once it has
/// disconnected, there are no listeners and an event reaches none.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct SceneDelegateListeners {
    private let family: ListenerFamily<any DistributedSceneDelegate>
    private var connection: Connection = .disconnected

    /// The listeners of a scene that hasn't connected: when it does, one of each type marked
    /// ``DistributedSceneDelegate()``.
    public init() {
        self.init(family: .sceneDelegates)
    }

    /// The listeners of a scene that hasn't connected, read from `family` when it does.
    ///
    /// - Parameter family: The family whose recorded types the scene's listeners are created from.
    package init(family: ListenerFamily<any DistributedSceneDelegate>) {
        self.family = family
    }

    /// Creates one listener of each recorded type for the connecting scene, replacing any it held.
    ///
    /// `@DistributeSceneDelegates` calls this as the scene connects, after the delegate's own
    /// `scene(_:willConnectTo:options:)` has run and before the listeners get it.
    ///
    /// - Complexity: O(*n*) in the records of every kind.
    @MainActor
    public mutating func connect() {
        connection = .connected(family.makeListeners())
    }

    /// Releases the scene's listeners, so later events reach none.
    ///
    /// `@DistributeSceneDelegates` calls this once `sceneDidDisconnect(_:)` has reached every
    /// listener.
    public mutating func disconnect() {
        connection = .disconnected
    }

    // Creating and releasing are mutations of their own, apart from the forwarding: the delegate
    // holds this value in a stored property, and a mutating method that called the listeners would
    // hold exclusive access to it while they ran, so a listener whose call led back to the same
    // delegate would trap.

    /// Tells every listener that implements `scene(_:willConnectTo:options:)` that the scene is
    /// connecting.
    ///
    /// `@DistributeSceneDelegates` calls this after ``connect()``.
    ///
    /// - Parameters:
    ///   - scene: The scene, as the system passed it.
    ///   - session: The scene's session, as the system passed it.
    ///   - connectionOptions: Why the scene connects, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        for listener in listeners { listener.scene?(scene, willConnectTo: session, options: connectionOptions) }
    }

    /// Tells every listener that implements `sceneDidDisconnect(_:)` that the scene disconnected.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run, then
    /// ``disconnect()``.
    ///
    /// - Parameter scene: The scene, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func sceneDidDisconnect(_ scene: UIScene) {
        for listener in listeners { listener.sceneDidDisconnect?(scene) }
    }

    /// Tells every listener that implements `sceneDidBecomeActive(_:)` that the scene became
    /// active.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameter scene: The scene, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func sceneDidBecomeActive(_ scene: UIScene) {
        for listener in listeners { listener.sceneDidBecomeActive?(scene) }
    }

    /// Tells every listener that implements `sceneWillResignActive(_:)` that the scene is about to
    /// stop being active.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameter scene: The scene, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func sceneWillResignActive(_ scene: UIScene) {
        for listener in listeners { listener.sceneWillResignActive?(scene) }
    }

    /// Tells every listener that implements `sceneWillEnterForeground(_:)` that the scene is about
    /// to come to the foreground.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameter scene: The scene, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func sceneWillEnterForeground(_ scene: UIScene) {
        for listener in listeners { listener.sceneWillEnterForeground?(scene) }
    }

    /// Tells every listener that implements `sceneDidEnterBackground(_:)` that the scene is now in
    /// the background.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameter scene: The scene, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func sceneDidEnterBackground(_ scene: UIScene) {
        for listener in listeners { listener.sceneDidEnterBackground?(scene) }
    }

    /// Asks every listener that implements `scene(_:openURLContexts:)` to open URLs.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameters:
    ///   - scene: The scene, as the system passed it.
    ///   - urlContexts: The URLs and their options, as the system passed them.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
        for listener in listeners { listener.scene?(scene, openURLContexts: urlContexts) }
    }

    /// Tells every listener that implements `scene(_:willContinueUserActivityWithType:)` that the
    /// scene is about to continue a user activity.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameters:
    ///   - scene: The scene, as the system passed it.
    ///   - userActivityType: The activity's type, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) {
        for listener in listeners { listener.scene?(scene, willContinueUserActivityWithType: userActivityType) }
    }

    /// Asks every listener that implements `scene(_:continue:)` to continue a user activity.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameters:
    ///   - scene: The scene, as the system passed it.
    ///   - userActivity: The activity, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
        for listener in listeners { listener.scene?(scene, continue: userActivity) }
    }

    /// Tells every listener that conforms to `UIWindowSceneDelegate` and implements
    /// `windowScene(_:didUpdateEffectiveGeometry:)` that the window scene's geometry changed.
    ///
    /// `@DistributeSceneDelegates` calls this after the delegate's own method has run.
    ///
    /// - Parameters:
    ///   - windowScene: The window scene, as the system passed it.
    ///   - previousEffectiveGeometry: The geometry before the change, as the system passed it.
    /// - Complexity: O(*n*) in the listeners.
    @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
    @MainActor
    public func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIWindowScene.Geometry) {
        // The cast, since DistributedSceneDelegate refines UISceneDelegate alone (see its file).
        for listener in listeners {
            (listener as? any UIWindowSceneDelegate)?.windowScene?(windowScene, didUpdateEffectiveGeometry: previousEffectiveGeometry)
        }
    }
}

extension SceneDelegateListeners {
    /// Whether the scene is connected, and if it is, its listeners.
    private enum Connection {
        /// The scene hasn't connected, or has disconnected: there are no listeners.
        case disconnected
        /// The scene is connected, with these listeners.
        case connected([any DistributedSceneDelegate])
    }

    /// The scene's listeners while it is connected, none otherwise.
    private var listeners: [any DistributedSceneDelegate] {
        switch connection {
        case .disconnected: []
        case .connected(let listeners): listeners
        }
    }
}
#endif
