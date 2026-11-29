#if canImport(UIKit) && !os(watchOS)
/// Makes the app's delegate forward its lifecycle events to every application delegate listener.
///
/// Mark the app's real delegate with it and keep its code as it is (on watchOS, `handle(_:)`
/// changes; see below):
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
/// listeners get it either way. Which methods it forwards depends on the platform's application
/// delegate.
///
/// ## UIKit
///
/// On iOS, iPadOS, tvOS, visionOS and Mac Catalyst it forwards these `UIApplicationDelegate`
/// methods:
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
/// - Their async spellings, `application(_:didReceiveRemoteNotification:)`,
///   `application(_:handleEventsForBackgroundURLSession:)` and `application(_:performActionFor:)`,
///   on the same terms. The forwarding awaits the delegate's body, then hands the event to every
///   listener, and returns once all of them are done, with the result combined the same way.
///
/// It forwards the same methods on each of those platforms, except
/// `application(_:performActionFor:completionHandler:)` on tvOS, which has no quick actions. A
/// delegate that builds for tvOS too declares that method under `#if !os(tvOS)`, and it is
/// forwarded wherever it compiles.
///
/// In an app that uses scenes, UIKit sends the state changes, URLs and user activities to the
/// scene delegate rather than the app's, so the app delegate's methods for them aren't called.
/// Mark the scene delegate with ``DistributeSceneDelegates()`` to forward them.
///
/// ## WatchKit
///
/// On watchOS the delegate adopts `WKApplicationDelegate`. Its code stays as it is, except in
/// `handle(_:)` for background tasks: the forwarding completes each task there once everyone is
/// done with it, so the delegate's existing `setTaskCompletedWithSnapshot(_:)` and
/// `setTaskCompleted(restoredDefaultState:estimatedSnapshotExpiration:userInfo:)` calls for those
/// tasks must come out, or WatchKit is told twice. Its URL-session and Watch Connectivity tasks
/// keep the completion it already gives them.
///
/// ```swift
/// @DistributeAppDelegates
/// final class AppDelegate: NSObject, WKApplicationDelegate {
///     func applicationDidFinishLaunching() {
///         store.load()
///     }
///
///     func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
///         if backgroundTasks.contains(where: { $0 is WKApplicationRefreshBackgroundTask }) {
///             store.refresh()  // No setTaskCompletedWithSnapshot(_:): the forwarding calls it.
///         }
///     }
/// }
/// ```
///
/// It forwards:
///
/// - The notices `applicationDidFinishLaunching()`, `applicationDidBecomeActive()`,
///   `applicationWillResignActive()`, `applicationDidEnterBackground()` and
///   `applicationWillEnterForeground()`.
/// - `handle(_:)` with a set of background tasks. The delegate's body and every listener get the
///   same set, and then the forwarding completes each task once: a snapshot task as restored to
///   its default state, with a snapshot that never expires, and any other without asking for a
///   snapshot. Neither the delegate's body nor a listener completes those tasks itself. While
///   neither the delegate nor any listener conforms to ``DistributedBackgroundTaskHandler``, the
///   tasks are completed as soon as every `handle(_:)` has returned. Otherwise each party that
///   conforms gets the set through
///   ``DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)`` next, all at once, and the
///   tasks are completed after the last of those calls returns. A
///   `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` are
///   left open, as their session's events arrive later: whoever owns the session keeps the task
///   and completes it once they have. The other `handle(_:)` methods, for a workout
///   configuration, a user activity or an extended runtime session, aren't forwarded.
///
/// The parameter's type is recognised as WatchKit's spelling of it, with or without its modules
/// (`Set<WKRefreshBackgroundTask>`, `Swift.Set<WatchKit.WKRefreshBackgroundTask>`). A typealias
/// for it isn't: the macro takes such a `handle(_:)` for one of the others and adds its own beside
/// it, so the class declares `handle(_:)` twice and fails to compile.
///
/// ## AppKit
///
/// On macOS the delegate adopts `NSApplicationDelegate`:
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
/// It forwards:
///
/// - The notices `applicationWillFinishLaunching(_:)`, `applicationDidFinishLaunching(_:)`,
///   `applicationWillBecomeActive(_:)`, `applicationDidBecomeActive(_:)`,
///   `applicationWillResignActive(_:)`, `applicationDidResignActive(_:)`,
///   `applicationWillHide(_:)`, `applicationDidHide(_:)`, `applicationWillUnhide(_:)`,
///   `applicationDidUnhide(_:)` and `applicationWillTerminate(_:)`.
/// - `applicationShouldTerminate(_:)`. The answer is `.terminateCancel` if the delegate or any
///   listener cancels, else `.terminateLater` if any of them answers it, else `.terminateNow`; a
///   listener that doesn't implement the method counts as `.terminateNow`, and so does the
///   delegate when it doesn't. Every listener is asked, even after one has cancelled. When the
///   answer is `.terminateLater`, the delegate and each listener that answered it reply through
///   ``ListenerFamily/reply(toApplicationShouldTerminate:from:)`` instead of `NSApplication`, and
///   AppKit gets one reply: `false` at the first `false`, else `true` once all of them have replied.
/// - `application(_:open:)`, but only when the delegate declares it, since declaring it changes
///   how AppKit opens files and URLs.
///
/// ## Declaring the forwarded methods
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
#elseif os(watchOS)
// Macro types of their own on watchOS: the plugin runs on the host, so it can't tell which
// platform the code it expands is built for, and the forwarded methods differ.

/// Makes the app's delegate forward its lifecycle events to every application delegate listener.
///
/// Mark the app's real delegate with it and keep its code as it is (on watchOS, `handle(_:)`
/// changes; see below):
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
/// listeners get it either way. Which methods it forwards depends on the platform's application
/// delegate.
///
/// ## UIKit
///
/// On iOS, iPadOS, tvOS, visionOS and Mac Catalyst it forwards these `UIApplicationDelegate`
/// methods:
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
/// - Their async spellings, `application(_:didReceiveRemoteNotification:)`,
///   `application(_:handleEventsForBackgroundURLSession:)` and `application(_:performActionFor:)`,
///   on the same terms. The forwarding awaits the delegate's body, then hands the event to every
///   listener, and returns once all of them are done, with the result combined the same way.
///
/// It forwards the same methods on each of those platforms, except
/// `application(_:performActionFor:completionHandler:)` on tvOS, which has no quick actions. A
/// delegate that builds for tvOS too declares that method under `#if !os(tvOS)`, and it is
/// forwarded wherever it compiles.
///
/// In an app that uses scenes, UIKit sends the state changes, URLs and user activities to the
/// scene delegate rather than the app's, so the app delegate's methods for them aren't called.
/// Mark the scene delegate with ``DistributeSceneDelegates()`` to forward them.
///
/// ## WatchKit
///
/// On watchOS the delegate adopts `WKApplicationDelegate`. Its code stays as it is, except in
/// `handle(_:)` for background tasks: the forwarding completes each task there once everyone is
/// done with it, so the delegate's existing `setTaskCompletedWithSnapshot(_:)` and
/// `setTaskCompleted(restoredDefaultState:estimatedSnapshotExpiration:userInfo:)` calls for those
/// tasks must come out, or WatchKit is told twice. Its URL-session and Watch Connectivity tasks
/// keep the completion it already gives them.
///
/// ```swift
/// @DistributeAppDelegates
/// final class AppDelegate: NSObject, WKApplicationDelegate {
///     func applicationDidFinishLaunching() {
///         store.load()
///     }
///
///     func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
///         if backgroundTasks.contains(where: { $0 is WKApplicationRefreshBackgroundTask }) {
///             store.refresh()  // No setTaskCompletedWithSnapshot(_:): the forwarding calls it.
///         }
///     }
/// }
/// ```
///
/// It forwards:
///
/// - The notices `applicationDidFinishLaunching()`, `applicationDidBecomeActive()`,
///   `applicationWillResignActive()`, `applicationDidEnterBackground()` and
///   `applicationWillEnterForeground()`.
/// - `handle(_:)` with a set of background tasks. The delegate's body and every listener get the
///   same set, and then the forwarding completes each task once: a snapshot task as restored to
///   its default state, with a snapshot that never expires, and any other without asking for a
///   snapshot. Neither the delegate's body nor a listener completes those tasks itself. While
///   neither the delegate nor any listener conforms to ``DistributedBackgroundTaskHandler``, the
///   tasks are completed as soon as every `handle(_:)` has returned. Otherwise each party that
///   conforms gets the set through
///   ``DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)`` next, all at once, and the
///   tasks are completed after the last of those calls returns. A
///   `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` are
///   left open, as their session's events arrive later: whoever owns the session keeps the task
///   and completes it once they have. The other `handle(_:)` methods, for a workout
///   configuration, a user activity or an extended runtime session, aren't forwarded.
///
/// The parameter's type is recognised as WatchKit's spelling of it, with or without its modules
/// (`Set<WKRefreshBackgroundTask>`, `Swift.Set<WatchKit.WKRefreshBackgroundTask>`). A typealias
/// for it isn't: the macro takes such a `handle(_:)` for one of the others and adds its own beside
/// it, so the class declares `handle(_:)` twice and fails to compile.
///
/// ## AppKit
///
/// On macOS the delegate adopts `NSApplicationDelegate`:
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
/// It forwards:
///
/// - The notices `applicationWillFinishLaunching(_:)`, `applicationDidFinishLaunching(_:)`,
///   `applicationWillBecomeActive(_:)`, `applicationDidBecomeActive(_:)`,
///   `applicationWillResignActive(_:)`, `applicationDidResignActive(_:)`,
///   `applicationWillHide(_:)`, `applicationDidHide(_:)`, `applicationWillUnhide(_:)`,
///   `applicationDidUnhide(_:)` and `applicationWillTerminate(_:)`.
/// - `applicationShouldTerminate(_:)`. The answer is `.terminateCancel` if the delegate or any
///   listener cancels, else `.terminateLater` if any of them answers it, else `.terminateNow`; a
///   listener that doesn't implement the method counts as `.terminateNow`, and so does the
///   delegate when it doesn't. Every listener is asked, even after one has cancelled. When the
///   answer is `.terminateLater`, the delegate and each listener that answered it reply through
///   ``ListenerFamily/reply(toApplicationShouldTerminate:from:)`` instead of `NSApplication`, and
///   AppKit gets one reply: `false` at the first `false`, else `true` once all of them have replied.
/// - `application(_:open:)`, but only when the delegate declares it, since declaring it changes
///   how AppKit opens files and URLs.
///
/// ## Declaring the forwarded methods
///
/// Declare the forwarded methods in the class's body, not in an extension: the macro sees only
/// the body, and adds each method it doesn't find there, so one in an extension is declared twice.
/// Each forwarded method's parameters need names, as the listeners get them too.
///
/// It is a compile-time error to apply it to anything but a class.
@attached(
    member,
    names: named(applicationDidFinishLaunching()),
    named(applicationDidBecomeActive()),
    named(applicationWillResignActive()),
    named(applicationDidEnterBackground()),
    named(applicationWillEnterForeground()),
    named(handle(_:))
)
@attached(memberAttribute)
public macro DistributeAppDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributeWatchKitDelegatesMacro")

/// The body of a forwarded method of the app's delegate: the method's own body, then every
/// application delegate listener.
///
/// ``DistributeAppDelegates()`` puts it on each method it forwards; code doesn't write it. It is a
/// compile-time error on any other declaration, and on a forwarded method with an unnamed
/// parameter.
@attached(body)
public macro ForwardedToApplicationDelegates() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "ForwardedToWatchKitDelegatesMacro")
#elseif canImport(AppKit)
// Macro types of their own on macOS: the plugin runs on the host, so it can't tell which
// platform the code it expands is built for, and the forwarded methods differ.

/// Makes the app's delegate forward its lifecycle events to every application delegate listener.
///
/// Mark the app's real delegate with it and keep its code as it is (on watchOS, `handle(_:)`
/// changes; see below):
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
/// listeners get it either way. Which methods it forwards depends on the platform's application
/// delegate.
///
/// ## UIKit
///
/// On iOS, iPadOS, tvOS, visionOS and Mac Catalyst it forwards these `UIApplicationDelegate`
/// methods:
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
/// - Their async spellings, `application(_:didReceiveRemoteNotification:)`,
///   `application(_:handleEventsForBackgroundURLSession:)` and `application(_:performActionFor:)`,
///   on the same terms. The forwarding awaits the delegate's body, then hands the event to every
///   listener, and returns once all of them are done, with the result combined the same way.
///
/// It forwards the same methods on each of those platforms, except
/// `application(_:performActionFor:completionHandler:)` on tvOS, which has no quick actions. A
/// delegate that builds for tvOS too declares that method under `#if !os(tvOS)`, and it is
/// forwarded wherever it compiles.
///
/// In an app that uses scenes, UIKit sends the state changes, URLs and user activities to the
/// scene delegate rather than the app's, so the app delegate's methods for them aren't called.
/// Mark the scene delegate with ``DistributeSceneDelegates()`` to forward them.
///
/// ## WatchKit
///
/// On watchOS the delegate adopts `WKApplicationDelegate`. Its code stays as it is, except in
/// `handle(_:)` for background tasks: the forwarding completes each task there once everyone is
/// done with it, so the delegate's existing `setTaskCompletedWithSnapshot(_:)` and
/// `setTaskCompleted(restoredDefaultState:estimatedSnapshotExpiration:userInfo:)` calls for those
/// tasks must come out, or WatchKit is told twice. Its URL-session and Watch Connectivity tasks
/// keep the completion it already gives them.
///
/// ```swift
/// @DistributeAppDelegates
/// final class AppDelegate: NSObject, WKApplicationDelegate {
///     func applicationDidFinishLaunching() {
///         store.load()
///     }
///
///     func handle(_ backgroundTasks: Set<WKRefreshBackgroundTask>) {
///         if backgroundTasks.contains(where: { $0 is WKApplicationRefreshBackgroundTask }) {
///             store.refresh()  // No setTaskCompletedWithSnapshot(_:): the forwarding calls it.
///         }
///     }
/// }
/// ```
///
/// It forwards:
///
/// - The notices `applicationDidFinishLaunching()`, `applicationDidBecomeActive()`,
///   `applicationWillResignActive()`, `applicationDidEnterBackground()` and
///   `applicationWillEnterForeground()`.
/// - `handle(_:)` with a set of background tasks. The delegate's body and every listener get the
///   same set, and then the forwarding completes each task once: a snapshot task as restored to
///   its default state, with a snapshot that never expires, and any other without asking for a
///   snapshot. Neither the delegate's body nor a listener completes those tasks itself. While
///   neither the delegate nor any listener conforms to ``DistributedBackgroundTaskHandler``, the
///   tasks are completed as soon as every `handle(_:)` has returned. Otherwise each party that
///   conforms gets the set through
///   ``DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)`` next, all at once, and the
///   tasks are completed after the last of those calls returns. A
///   `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` are
///   left open, as their session's events arrive later: whoever owns the session keeps the task
///   and completes it once they have. The other `handle(_:)` methods, for a workout
///   configuration, a user activity or an extended runtime session, aren't forwarded.
///
/// The parameter's type is recognised as WatchKit's spelling of it, with or without its modules
/// (`Set<WKRefreshBackgroundTask>`, `Swift.Set<WatchKit.WKRefreshBackgroundTask>`). A typealias
/// for it isn't: the macro takes such a `handle(_:)` for one of the others and adds its own beside
/// it, so the class declares `handle(_:)` twice and fails to compile.
///
/// ## AppKit
///
/// On macOS the delegate adopts `NSApplicationDelegate`:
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
/// It forwards:
///
/// - The notices `applicationWillFinishLaunching(_:)`, `applicationDidFinishLaunching(_:)`,
///   `applicationWillBecomeActive(_:)`, `applicationDidBecomeActive(_:)`,
///   `applicationWillResignActive(_:)`, `applicationDidResignActive(_:)`,
///   `applicationWillHide(_:)`, `applicationDidHide(_:)`, `applicationWillUnhide(_:)`,
///   `applicationDidUnhide(_:)` and `applicationWillTerminate(_:)`.
/// - `applicationShouldTerminate(_:)`. The answer is `.terminateCancel` if the delegate or any
///   listener cancels, else `.terminateLater` if any of them answers it, else `.terminateNow`; a
///   listener that doesn't implement the method counts as `.terminateNow`, and so does the
///   delegate when it doesn't. Every listener is asked, even after one has cancelled. When the
///   answer is `.terminateLater`, the delegate and each listener that answered it reply through
///   ``ListenerFamily/reply(toApplicationShouldTerminate:from:)`` instead of `NSApplication`, and
///   AppKit gets one reply: `false` at the first `false`, else `true` once all of them have replied.
/// - `application(_:open:)`, but only when the delegate declares it, since declaring it changes
///   how AppKit opens files and URLs.
///
/// ## Declaring the forwarded methods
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
