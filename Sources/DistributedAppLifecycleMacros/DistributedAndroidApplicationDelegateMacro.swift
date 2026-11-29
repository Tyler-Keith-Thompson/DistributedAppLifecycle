import LifecycleKinds
import SwiftSyntax

/// `@DistributedAndroidApplicationDelegate`: records a struct or a final class as an Android
/// application listener, a record of kind `LifecycleKind.androidApplicationDelegate` holding its
/// metatype as `any AndroidListeners.DistributedAndroidApplicationDelegate.Type`, and conforms the
/// type to that protocol when it doesn't declare it. ``AndroidListenerMacro`` says what it refuses.
public enum DistributedAndroidApplicationDelegateMacro: AndroidListenerMacro {
    public static let listenerProtocol = "AndroidListeners.DistributedAndroidApplicationDelegate"

    public static func kind(of attribute: AttributeSyntax) -> UInt32 {
        LifecycleKind.androidApplicationDelegate
    }
}
