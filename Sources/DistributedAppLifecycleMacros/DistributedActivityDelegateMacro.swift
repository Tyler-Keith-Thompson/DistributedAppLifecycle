import LifecycleKinds
import SwiftSyntax

/// `@DistributedActivityDelegate`: records a struct or a final class as an Android activity
/// listener, a record of kind `LifecycleKind.activityDelegate` holding its metatype as
/// `any AndroidListeners.DistributedActivityDelegate.Type`, and conforms the type to that protocol
/// when it doesn't declare it. ``AndroidListenerMacro`` says what it refuses.
public enum DistributedActivityDelegateMacro: AndroidListenerMacro {
    public static let listenerProtocol = "AndroidListeners.DistributedActivityDelegate"

    public static func kind(of attribute: AttributeSyntax) -> UInt32 {
        LifecycleKind.activityDelegate
    }
}
