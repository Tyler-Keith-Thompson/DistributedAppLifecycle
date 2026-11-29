import LifecycleKinds
import SwiftSyntax

/// `@DistributedWindowsSessionDelegate`: records a struct or a final class as a Windows session
/// listener, a record of kind `LifecycleKind.windowsSessionDelegate` holding its metatype as
/// `any WindowsListeners.DistributedWindowsSessionDelegate.Type`, and conforms the type to that
/// protocol when it doesn't declare it. ``MainActorListenerMacro`` says what it refuses.
public enum DistributedWindowsSessionDelegateMacro: MainActorListenerMacro {
    public static let listenerProtocol = "WindowsListeners.DistributedWindowsSessionDelegate"

    // WindowsListeners' own record macro: it depends on neither LifecycleListeners nor
    // AndroidListeners, whose record macros expand the same way.
    public static let recordMacroName = "windowsListenerRecord"

    public static func kind(of attribute: AttributeSyntax) -> UInt32 {
        LifecycleKind.windowsSessionDelegate
    }
}
