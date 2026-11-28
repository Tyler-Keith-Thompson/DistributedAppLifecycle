/// `@ForwardedToApplicationDelegates` on iOS, iPadOS, tvOS, visionOS and Mac Catalyst: the body of
/// a forwarded `UIApplicationDelegate` method.
public enum ForwardedToApplicationDelegatesMacro: DelegateForwardingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .uiKitApplication }
}

/// `@ForwardedToApplicationDelegates` on macOS: the body of a forwarded `NSApplicationDelegate`
/// method.
public enum ForwardedToAppKitDelegatesMacro: DelegateForwardingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .appKitApplication }
}

/// `@ForwardedToApplicationDelegates` on watchOS: the body of a forwarded `WKApplicationDelegate`
/// method.
public enum ForwardedToWatchKitDelegatesMacro: DelegateForwardingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .watchKitApplication }
}
