/// `@DistributeSceneDelegates`: forwards `UIWindowSceneDelegate`'s methods to the listeners of
/// the delegate's own scene, which the delegate holds.
public enum DistributeSceneDelegatesMacro: DelegateDistributingMacro {
    public static var forwardedDelegate: ForwardedDelegate { .uiKitScene }
}
