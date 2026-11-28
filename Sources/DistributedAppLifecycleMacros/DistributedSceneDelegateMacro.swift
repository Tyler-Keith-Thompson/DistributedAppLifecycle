import LifecycleKinds

/// `@DistributedSceneDelegate`: a record of kind `LifecycleKind.sceneDelegate` holding
/// `any DistributedSceneDelegate.Type`.
public enum DistributedSceneDelegateMacro: DelegateListenerMacro {
    public static var listenerKind: UInt32 { LifecycleKind.sceneDelegate }
    public static var listenerProtocol: String { "LifecycleListeners.DistributedSceneDelegate" }
    public static var delegateDescription: String { "a scene delegate" }
}
