/// A delegate whose events a distributing macro such as `@DistributeAppDelegates` forwards: the
/// methods, the attribute each forwarded method gets, where the forwarding sends an event, and the
/// words the refusals use.
///
/// One value per delegate family and platform, which the distributing macro and the forwarding
/// attribute both read, so the methods one adds are the methods the other fills.
///
/// Public only because the macros' protocols name it, so the public macro types can conform; its
/// members stay internal to the plugin.
public struct ForwardedDelegate: Sendable {
    /// The methods forwarded.
    let methods: [ForwardedDelegateMethod]
    /// The distributing macro's name, as declared.
    let distributingMacro: String
    /// The attribute the distributing macro puts on each forwarded method, as the body macro's
    /// name.
    let forwardingAttribute: String
    /// The expression whose method of the forwarded method's name hands the event to every
    /// listener.
    let listeners: String
    /// What the distributing macro adds besides the methods: the storage ``listeners`` names, when
    /// each delegate holds listeners of its own.
    let storedMembers: [String]
    /// The delegate the distributing macro applies to, as its refusal names it.
    let delegate: String
    /// A forwarded method, as the forwarding attribute's refusal names one.
    let method: String
}

extension ForwardedDelegate {
    /// UIKit's `UIApplicationDelegate`, whose events reach the process's application delegate
    /// listeners.
    static let uiKitApplication = Self(
        methods: ForwardedDelegateMethod.uiKit,
        distributingMacro: "DistributeAppDelegates",
        forwardingAttribute: "ForwardedToApplicationDelegates",
        listeners: "LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates",
        storedMembers: [],
        delegate: "the app's delegate",
        method: "an application delegate method"
    )

    /// AppKit's `NSApplicationDelegate`, whose events reach the process's application delegate
    /// listeners.
    static let appKitApplication = Self(
        methods: ForwardedDelegateMethod.appKit,
        distributingMacro: "DistributeAppDelegates",
        forwardingAttribute: "ForwardedToApplicationDelegates",
        listeners: "LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates",
        storedMembers: [],
        delegate: "the app's delegate",
        method: "an application delegate method"
    )

    /// WatchKit's `WKApplicationDelegate`, whose events reach the process's application delegate
    /// listeners.
    static let watchKitApplication = Self(
        methods: ForwardedDelegateMethod.watchKit,
        distributingMacro: "DistributeAppDelegates",
        forwardingAttribute: "ForwardedToApplicationDelegates",
        listeners: "LifecycleListeners.ListenerFamily<any LifecycleListeners.DistributedApplicationDelegate>.applicationDelegates",
        storedMembers: [],
        delegate: "the app's delegate",
        method: "an application delegate method"
    )

    /// UIKit's `UIWindowSceneDelegate`, whose events reach listeners of the delegate's own scene,
    /// which the delegate holds: UIKit makes one delegate per scene.
    static let uiKitScene = Self(
        methods: ForwardedDelegateMethod.uiKitScene,
        distributingMacro: "DistributeSceneDelegates",
        forwardingAttribute: "ForwardedToSceneDelegates",
        listeners: "self._sceneDelegateListeners",
        storedMembers: ["private var _sceneDelegateListeners: LifecycleListeners.SceneDelegateListeners = LifecycleListeners.SceneDelegateListeners()"],
        delegate: "a scene's delegate",
        method: "a scene delegate method"
    )
}
