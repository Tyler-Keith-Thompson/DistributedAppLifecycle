/// Makes a type one of the program's Android activity listeners.
///
/// Every activity gets one listener of the type, created with `init()` as the activity is created
/// and released once it is destroyed. The listener hears that activity's events through the
/// ``DistributedActivityDelegate`` methods it implements:
///
/// ```swift
/// @DistributedActivityDelegate
/// final class ScreenTimer {
///     private var resumed: ContinuousClock.Instant?
///
///     func onActivityResumed(_ activity: Activity) {
///         resumed = .now
///     }
///
///     func onActivityPaused(_ activity: Activity) {
///         if let resumed { analytics.record(screen: activity.className, time: resumed.duration(to: .now)) }
///     }
/// }
/// ```
///
/// The macro conforms the type to ``DistributedActivityDelegate`` and writes a LinkerSets record of
/// kind `LifecycleKind.activityDelegate` holding its type. Nothing else registers it.
///
/// It is a compile-time error to apply it to anything but a struct or a final class, to one that
/// declares initializers but no `init()` (a failable, throwing or async one doesn't count), to a
/// generic type, or to one declared inside a function, in a generic type's body, or in an
/// extension of one that names generic arguments (`extension Feature<Int>`) or has a `where`
/// clause. The macro reports each of these with its own error. A type declared in a plain
/// `extension Feature` of a generic type fails too, but inside the expansion, since that
/// extension's syntax doesn't say its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedActivityDelegate)
public macro DistributedActivityDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedActivityDelegateMacro")
