/// `@DistributeAppDelegates` on iOS, iPadOS, tvOS, visionOS and Mac Catalyst: forwards
/// `UIApplicationDelegate`'s methods.
public enum DistributeAppDelegatesMacro: DelegateDistributingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .uiKitApplication }
}

/// `@DistributeAppDelegates` on macOS: forwards `NSApplicationDelegate`'s methods.
public enum DistributeAppKitDelegatesMacro: DelegateDistributingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .appKitApplication }
}

/// `@DistributeAppDelegates` on watchOS: forwards `WKApplicationDelegate`'s methods.
public enum DistributeWatchKitDelegatesMacro: DelegateDistributingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .watchKitApplication }
}
