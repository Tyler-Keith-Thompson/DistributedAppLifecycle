#if canImport(UIKit)
/// Makes the app's delegate forward its launch events to every application delegate listener.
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
/// It forwards `application(_:willFinishLaunchingWithOptions:)` and
/// `application(_:didFinishLaunchingWithOptions:)`. When the system calls one, the delegate's own
/// body runs first, then every listener in ``ListenerFamily/applicationDelegates`` that implements
/// the method, in no particular order. The answer is `true` only if the delegate's and every
/// listener's answers are; a listener that doesn't implement the method counts as `true`, and so
/// does the delegate when it doesn't. A listener's `false` never keeps another listener from being
/// called.
///
/// Declare the forwarded methods in the class's body, not in an extension: the macro sees only
/// the body, and adds each method it doesn't find there, so one in an extension is declared twice.
/// Each forwarded method's parameters need names, as the listeners get them too.
///
/// It is a compile-time error to apply it to anything but a class.
@attached(member, names: named(application(_:willFinishLaunchingWithOptions:)), named(application(_:didFinishLaunchingWithOptions:)))
@attached(memberAttribute)
public macro DistributeAppDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributeAppDelegatesMacro")

/// The body of a launch method of the app's delegate: the method's own body, then every
/// application delegate listener.
///
/// ``DistributeAppDelegates()`` puts it on each method it forwards; code doesn't write it. It is a
/// compile-time error on anything but `application(_:willFinishLaunchingWithOptions:)` or
/// `application(_:didFinishLaunchingWithOptions:)`, and on one of those with an unnamed parameter.
@attached(body)
public macro ForwardedToApplicationDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "ForwardedToApplicationDelegatesMacro")
#endif
