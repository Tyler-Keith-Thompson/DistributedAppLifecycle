#if canImport(UIKit)
/// Makes a final class one of the program's application delegate listeners.
///
/// The class gets every event the app's delegate forwards, through the
/// `UIApplicationDelegate` methods it implements. It is created once, with `init()`, and kept for
/// the rest of the process's life:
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
/// The macro conforms the class to ``DistributedApplicationDelegate`` and writes a LinkerSets record
/// of kind `LifecycleKind.appDelegate` holding its type, which
/// ``ListenerFamily/applicationDelegates`` reads. Nothing else registers it.
///
/// It is a compile-time error to apply it to anything but a final class that subclasses `NSObject`
/// (directly or not) and has an `init()`, to a generic class, or to one declared inside a function
/// or in a generic type's body. The macro reports each of these with its own error. A class
/// declared in an extension of a generic type fails too, but inside the expansion, since the
/// extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedApplicationDelegate)
public macro DistributedAppDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedAppDelegateMacro")
#endif
