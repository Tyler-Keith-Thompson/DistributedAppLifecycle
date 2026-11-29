#if canImport(UIKit) && !os(watchOS)
/// Makes a final class one of the program's application delegate listeners.
///
/// The class gets every event the app's delegate forwards, through the application delegate
/// methods it implements: `UIApplicationDelegate`'s on iOS, iPadOS, tvOS, visionOS and Mac
/// Catalyst, `WKApplicationDelegate`'s on watchOS and `NSApplicationDelegate`'s on macOS. It is
/// created once, with `init()`, and kept for the rest of the process's life:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
///     func application(_ application: UIApplication,
///                      willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
///         true
///     }
/// }
/// ```
///
/// On watchOS the class adopts `WKApplicationDelegate` instead:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, WKApplicationDelegate {
///     func applicationDidFinishLaunching() {
///         analytics.start()
///     }
/// }
/// ```
///
/// and on macOS `NSApplicationDelegate`:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {
///     func applicationDidFinishLaunching(_ notification: Notification) {
///         analytics.start()
///     }
/// }
/// ```
///
/// Every listener's `init()` runs before any listener gets the first event, so setup the lifecycle
/// methods rely on can go there.
///
/// On watchOS, a listener's `handle(_:)` doesn't complete background tasks: the app's delegate
/// does once every listener has handled them. A URL-session or Watch Connectivity task is the
/// exception, which the listener that owns the session keeps and completes once the session's
/// events have arrived.
///
/// The macro conforms the class to ``DistributedApplicationDelegate`` and writes a LinkerSets record
/// holding its type, which ``ListenerFamily/applicationDelegates`` reads. Nothing else registers
/// it. The record's kind is the platform's: `LifecycleKind.appDelegate` for UIKit,
/// `LifecycleKind.watchAppDelegate` on watchOS and `LifecycleKind.macAppDelegate` on macOS.
///
/// It is a compile-time error to apply it to anything but a final class that subclasses `NSObject`
/// (directly or not) and has an `init()`, to a generic class, or to one declared inside a function,
/// in a generic type's body, or in an extension of one that names generic arguments
/// (`extension Feature<Int>`) or has a `where` clause. The macro reports each of these with its own
/// error. A class declared in a plain `extension Feature` of a generic type fails too, but inside
/// the expansion, since that extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedApplicationDelegate)
public macro DistributedAppDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedAppDelegateMacro")
#elseif os(watchOS)
// A macro type of its own on watchOS: the plugin runs on the host, so it can't tell which platform
// the code it expands is built for, and the record's kind differs.

/// Makes a final class one of the program's application delegate listeners.
///
/// The class gets every event the app's delegate forwards, through the application delegate
/// methods it implements: `UIApplicationDelegate`'s on iOS, iPadOS, tvOS, visionOS and Mac
/// Catalyst, `WKApplicationDelegate`'s on watchOS and `NSApplicationDelegate`'s on macOS. It is
/// created once, with `init()`, and kept for the rest of the process's life:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
///     func application(_ application: UIApplication,
///                      willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
///         true
///     }
/// }
/// ```
///
/// On watchOS the class adopts `WKApplicationDelegate` instead:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, WKApplicationDelegate {
///     func applicationDidFinishLaunching() {
///         analytics.start()
///     }
/// }
/// ```
///
/// and on macOS `NSApplicationDelegate`:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {
///     func applicationDidFinishLaunching(_ notification: Notification) {
///         analytics.start()
///     }
/// }
/// ```
///
/// Every listener's `init()` runs before any listener gets the first event, so setup the lifecycle
/// methods rely on can go there.
///
/// On watchOS, a listener's `handle(_:)` doesn't complete background tasks: the app's delegate
/// does once every listener has handled them. A URL-session or Watch Connectivity task is the
/// exception, which the listener that owns the session keeps and completes once the session's
/// events have arrived.
///
/// The macro conforms the class to ``DistributedApplicationDelegate`` and writes a LinkerSets record
/// holding its type, which ``ListenerFamily/applicationDelegates`` reads. Nothing else registers
/// it. The record's kind is the platform's: `LifecycleKind.appDelegate` for UIKit,
/// `LifecycleKind.watchAppDelegate` on watchOS and `LifecycleKind.macAppDelegate` on macOS.
///
/// It is a compile-time error to apply it to anything but a final class that subclasses `NSObject`
/// (directly or not) and has an `init()`, to a generic class, or to one declared inside a function,
/// in a generic type's body, or in an extension of one that names generic arguments
/// (`extension Feature<Int>`) or has a `where` clause. The macro reports each of these with its own
/// error. A class declared in a plain `extension Feature` of a generic type fails too, but inside
/// the expansion, since that extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedApplicationDelegate)
public macro DistributedAppDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedWatchKitDelegateMacro")
#elseif canImport(AppKit)
// A macro type of its own on macOS: the plugin runs on the host, so it can't tell which platform
// the code it expands is built for, and the record's kind differs.

/// Makes a final class one of the program's application delegate listeners.
///
/// The class gets every event the app's delegate forwards, through the application delegate
/// methods it implements: `UIApplicationDelegate`'s on iOS, iPadOS, tvOS, visionOS and Mac
/// Catalyst, `WKApplicationDelegate`'s on watchOS and `NSApplicationDelegate`'s on macOS. It is
/// created once, with `init()`, and kept for the rest of the process's life:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
///     func application(_ application: UIApplication,
///                      willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
///         true
///     }
/// }
/// ```
///
/// On watchOS the class adopts `WKApplicationDelegate` instead:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, WKApplicationDelegate {
///     func applicationDidFinishLaunching() {
///         analytics.start()
///     }
/// }
/// ```
///
/// and on macOS `NSApplicationDelegate`:
///
/// ```swift
/// @DistributedAppDelegate
/// final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {
///     func applicationDidFinishLaunching(_ notification: Notification) {
///         analytics.start()
///     }
/// }
/// ```
///
/// Every listener's `init()` runs before any listener gets the first event, so setup the lifecycle
/// methods rely on can go there.
///
/// On watchOS, a listener's `handle(_:)` doesn't complete background tasks: the app's delegate
/// does once every listener has handled them. A URL-session or Watch Connectivity task is the
/// exception, which the listener that owns the session keeps and completes once the session's
/// events have arrived.
///
/// The macro conforms the class to ``DistributedApplicationDelegate`` and writes a LinkerSets record
/// holding its type, which ``ListenerFamily/applicationDelegates`` reads. Nothing else registers
/// it. The record's kind is the platform's: `LifecycleKind.appDelegate` for UIKit,
/// `LifecycleKind.watchAppDelegate` on watchOS and `LifecycleKind.macAppDelegate` on macOS.
///
/// It is a compile-time error to apply it to anything but a final class that subclasses `NSObject`
/// (directly or not) and has an `init()`, to a generic class, or to one declared inside a function,
/// in a generic type's body, or in an extension of one that names generic arguments
/// (`extension Feature<Int>`) or has a `where` clause. The macro reports each of these with its own
/// error. A class declared in a plain `extension Feature` of a generic type fails too, but inside
/// the expansion, since that extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedApplicationDelegate)
public macro DistributedAppDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedAppKitDelegateMacro")
#endif
