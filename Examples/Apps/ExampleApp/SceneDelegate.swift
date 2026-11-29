#if os(iOS) || os(visionOS)
import DistributedAppLifecycle
import UIKit

/// Each scene's delegate, which forwards its scene's events to that scene's listeners, one of each
/// `@DistributedSceneDelegate` type. `AppDelegate` names it in every scene's configuration.
// No window of its own: SwiftUI makes the scene's window from ExampleApp's WindowGroup.
@DistributeSceneDelegates
final class SceneDelegate: NSObject, UIWindowSceneDelegate {}
#endif
