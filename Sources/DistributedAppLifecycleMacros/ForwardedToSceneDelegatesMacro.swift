/// `@ForwardedToSceneDelegates`: the body of a forwarded `UIWindowSceneDelegate` method, which
/// hands the event to the listeners of the delegate's own scene.
public enum ForwardedToSceneDelegatesMacro: DelegateForwardingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .uiKitScene }
}
