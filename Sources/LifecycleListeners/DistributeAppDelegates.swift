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
/// - `application(_:open:options:)`, `application(_:willContinueUserActivityWithType:)` and
///   `application(_:continue:restorationHandler:)`, whose answer says the event was handled. The
///   answer is `true` if the delegate's or any listener's answer is; a listener that doesn't
///   implement the method counts as `false`, and so does the delegate when it doesn't. A listener
///   that handles the event never keeps another from getting it, and each listener gets the same
///   restoration handler.
/// - `application(_:didFailToContinueUserActivityWithType:error:)` and
///   `application(_:didUpdate:)`, which follow will-continue and continue.
/// - The system notices `applicationDidReceiveMemoryWarning(_:)`,
///   `applicationSignificantTimeChange(_:)`, `applicationProtectedDataWillBecomeUnavailable(_:)`,
///   `applicationProtectedDataDidBecomeAvailable(_:)`,
///   `application(_:didDiscardSceneSessions:)`,
///   `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` and
///   `application(_:didFailToRegisterForRemoteNotificationsWithError:)`.
/// - `application(_:didReceiveRemoteNotification:fetchCompletionHandler:)`,
///   `application(_:handleEventsForBackgroundURLSession:completionHandler:)` and
///   `application(_:performActionFor:completionHandler:)`, but only when the delegate declares
///   them, since declaring one changes what the system does. The delegate's body and every
///   listener get a completion handler of their own, and the system's is called once, after all
///   of them have called theirs. Its result is the strongest reported: new data over a failure
///   over no data, or, for a quick action, `true` if the delegate or any listener performed it.
///
/// In an app that uses scenes, UIKit sends the state changes, URLs and user activities to the
/// scene delegate rather than the app's, so the app delegate's methods for them aren't called.
/// Mark the scene delegate with ``DistributeSceneDelegates()`` to forward them.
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
    named(application(_:didDiscardSceneSessions:)),
    named(application(_:open:options:)),
    named(application(_:willContinueUserActivityWithType:)),
    named(application(_:continue:restorationHandler:)),
    named(application(_:didFailToContinueUserActivityWithType:error:)),
    named(application(_:didUpdate:)),
    named(application(_:didRegisterForRemoteNotificationsWithDeviceToken:)),
    named(application(_:didFailToRegisterForRemoteNotificationsWithError:))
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
#elseif canImport(AppKit)
// Macro types of their own on macOS: the plugin runs on the host, so it can't tell which
// platform the code it expands is built for, and the forwarded methods differ.

/// Makes the app's delegate forward its lifecycle events to every application delegate listener.
///
/// Mark the app's real delegate with it and keep its code as it is:
///
/// ```swift
/// @main
/// @DistributeAppDelegates
/// final class AppDelegate: NSObject, NSApplicationDelegate {
///     func applicationDidFinishLaunching(_ notification: Notification) {
///         window.makeKeyAndOrderFront(nil)
///     }
/// }
/// ```
///
/// When the system calls a forwarded method, the delegate's own body runs first, then the method
/// of every listener in ``ListenerFamily/applicationDelegates`` that implements it, in no
/// particular order. The macro adds each forwarded method the delegate doesn't declare, so the
/// listeners get it either way. It forwards:
///
/// - The notices `applicationWillFinishLaunching(_:)`, `applicationDidFinishLaunching(_:)`,
///   `applicationWillBecomeActive(_:)`, `applicationDidBecomeActive(_:)`,
///   `applicationWillResignActive(_:)`, `applicationDidResignActive(_:)`,
///   `applicationWillHide(_:)`, `applicationDidHide(_:)`, `applicationWillUnhide(_:)`,
///   `applicationDidUnhide(_:)` and `applicationWillTerminate(_:)`.
/// - `applicationShouldTerminate(_:)`. The answer is `.terminateCancel` if the delegate or any
///   listener cancels, else `.terminateLater` if any of them answers it, else `.terminateNow`; a
///   listener that doesn't implement the method counts as `.terminateNow`, and so does the
///   delegate when it doesn't. Every listener is asked, even after one has cancelled.
/// - `application(_:open:)`, but only when the delegate declares it, since declaring it changes
///   how AppKit opens files and URLs.
///
/// Declare the forwarded methods in the class's body, not in an extension: the macro sees only
/// the body, and adds each method it doesn't find there, so one in an extension is declared twice.
/// Each forwarded method's parameters need names, as the listeners get them too.
///
/// It is a compile-time error to apply it to anything but a class.
@attached(
    member,
    names: named(applicationWillFinishLaunching(_:)),
    named(applicationDidFinishLaunching(_:)),
    named(applicationWillBecomeActive(_:)),
    named(applicationDidBecomeActive(_:)),
    named(applicationWillResignActive(_:)),
    named(applicationDidResignActive(_:)),
    named(applicationWillHide(_:)),
    named(applicationDidHide(_:)),
    named(applicationWillUnhide(_:)),
    named(applicationDidUnhide(_:)),
    named(applicationWillTerminate(_:)),
    named(applicationShouldTerminate(_:))
)
@attached(memberAttribute)
public macro DistributeAppDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributeAppKitDelegatesMacro")

/// The body of a forwarded method of the app's delegate: the method's own body, then every
/// application delegate listener.
///
/// ``DistributeAppDelegates()`` puts it on each method it forwards; code doesn't write it. It is a
/// compile-time error on any other declaration, and on a forwarded method with an unnamed
/// parameter.
@attached(body)
public macro ForwardedToApplicationDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "ForwardedToAppKitDelegatesMacro")
#endif
