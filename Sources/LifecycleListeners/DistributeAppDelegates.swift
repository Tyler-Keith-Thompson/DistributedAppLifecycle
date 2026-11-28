#if canImport(UIKit)
/// Makes the app's delegate forward its lifecycle events to every application delegate listener.
///
/// Mark the app's real delegate with it and keep its code as it is:
///
/// ```swift
/// @main
/// @DistributeAppDelegates
/// final class AppDelegate: UIResponder, UIApplicationDelegate {
///     func application(_ application: UIApplication,
///                      didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
///         true
///     }
/// }
/// ```
///
/// When the system calls a forwarded method, the delegate's own body runs first, then the method
/// of every listener in ``ListenerFamily/applicationDelegates`` that implements it, in no
/// particular order. The macro adds each forwarded method the delegate doesn't declare, so the
/// listeners get it either way. It forwards:
///
/// - `application(_:willFinishLaunchingWithOptions:)` and
///   `application(_:didFinishLaunchingWithOptions:)`. The answer is `true` only if the delegate's
///   and every listener's answers are; a listener that doesn't implement the method counts as
///   `true`, and so does the delegate when it doesn't. A listener's `false` never keeps another
///   listener from being called.
/// - The state changes `applicationDidBecomeActive(_:)`, `applicationWillResignActive(_:)`,
///   `applicationDidEnterBackground(_:)`, `applicationWillEnterForeground(_:)` and
///   `applicationWillTerminate(_:)`.
/// - The system notices `applicationDidReceiveMemoryWarning(_:)`,
///   `applicationSignificantTimeChange(_:)`, `applicationProtectedDataWillBecomeUnavailable(_:)`,
///   `applicationProtectedDataDidBecomeAvailable(_:)` and
///   `application(_:didDiscardSceneSessions:)`.
///
/// In an app that uses scenes, UIKit sends the state changes to the scene delegate rather than
/// the app's, so the app delegate's state change methods aren't called.
///
/// Declare the forwarded methods in the class's body, not in an extension: the macro sees only
/// the body, and adds each method it doesn't find there, so one in an extension is declared twice.
/// Each forwarded method's parameters need names, as the listeners get them too.
///
/// It is a compile-time error to apply it to anything but a class.
@attached(
    member,
    names: named(application(_:willFinishLaunchingWithOptions:)),
    named(application(_:didFinishLaunchingWithOptions:)),
    named(applicationDidBecomeActive(_:)),
    named(applicationWillResignActive(_:)),
    named(applicationDidEnterBackground(_:)),
    named(applicationWillEnterForeground(_:)),
    named(applicationWillTerminate(_:)),
    named(applicationDidReceiveMemoryWarning(_:)),
    named(applicationSignificantTimeChange(_:)),
    named(applicationProtectedDataWillBecomeUnavailable(_:)),
    named(applicationProtectedDataDidBecomeAvailable(_:)),
    named(application(_:didDiscardSceneSessions:))
)
@attached(memberAttribute)
public macro DistributeAppDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributeAppDelegatesMacro")

/// The body of a forwarded method of the app's delegate: the method's own body, then every
/// application delegate listener.
///
/// ``DistributeAppDelegates()`` puts it on each method it forwards; code doesn't write it. It is a
/// compile-time error on any other declaration, and on a forwarded method with an unnamed
/// parameter.
@attached(body)
public macro ForwardedToApplicationDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "ForwardedToApplicationDelegatesMacro")
#endif
