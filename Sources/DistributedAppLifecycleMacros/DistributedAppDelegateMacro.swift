import LifecycleKinds

/// `@DistributedAppDelegate` on iOS, iPadOS, tvOS, visionOS and Mac Catalyst: a record of kind
/// `LifecycleKind.appDelegate` holding `any DistributedApplicationDelegate.Type`.
public enum DistributedAppDelegateMacro: DelegateListenerMacro {
    public static var listenerKind: UInt32 { LifecycleKind.appDelegate }
    public static var listenerProtocol: String { "LifecycleListeners.DistributedApplicationDelegate" }
    public static var delegateDescription: String { "an application delegate" }
}

/// `@DistributedAppDelegate` on macOS: a record of kind `LifecycleKind.macAppDelegate`, so a
/// listener of `NSApplicationDelegate` never shares a set with one of `UIApplicationDelegate`.
public enum DistributedAppKitDelegateMacro: DelegateListenerMacro {
    public static var listenerKind: UInt32 { LifecycleKind.macAppDelegate }
    public static var listenerProtocol: String { "LifecycleListeners.DistributedApplicationDelegate" }
    public static var delegateDescription: String { "an application delegate" }
}

/// `@DistributedAppDelegate` on watchOS: a record of kind `LifecycleKind.watchAppDelegate`, so a
/// listener of `WKApplicationDelegate` never shares a set with one of another platform's delegate.
public enum DistributedWatchKitDelegateMacro: DelegateListenerMacro {
    public static var listenerKind: UInt32 { LifecycleKind.watchAppDelegate }
    public static var listenerProtocol: String { "LifecycleListeners.DistributedApplicationDelegate" }
    public static var delegateDescription: String { "an application delegate" }
}
