// The module's scene delegate listener. The app never names it: `@DistributedSceneDelegate`
// records it, and each scene's `@DistributeSceneDelegates` delegate creates one as its scene
// connects.

#if canImport(UIKit) && !os(watchOS)
import DistributedAppLifecycle
import UIKit

/// Records the events its scene sends in the application listener's log, so the screen shows both
/// listeners' events in the order they arrived.
@MainActor
@DistributedSceneDelegate
package final class SceneLifecycleListener: NSObject, UIWindowSceneDelegate {
    package func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        record(#function)
    }

    package func sceneDidDisconnect(_ scene: UIScene) {
        record(#function)
    }

    package func sceneDidBecomeActive(_ scene: UIScene) {
        record(#function)
    }

    package func sceneWillResignActive(_ scene: UIScene) {
        record(#function)
    }

    package func sceneWillEnterForeground(_ scene: UIScene) {
        record(#function)
    }

    package func sceneDidEnterBackground(_ scene: UIScene) {
        record(#function)
    }
}

extension SceneLifecycleListener {
    fileprivate func record(_ method: String) {
        ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.lifecycleLog?.record(method, from: .scene)
    }
}
#endif
