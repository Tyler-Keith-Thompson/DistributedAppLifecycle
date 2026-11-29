// Isolated to the main actor, as Android calls every lifecycle callback on the main thread and the
// Apple families' delegates are main-actor ones. SendableMetatype: a record's accessor, which hands
// out the listener's type, is nonisolated.

/// A listener in a feature module that hears one Android activity's lifecycle.
///
/// Each activity gets listeners of its own, the way each UIKit scene does: one of each recorded
/// conforming type, created with `init()` as the activity is created, before any of them hears
/// ``onActivityCreated(_:savedInstanceState:)``, and released once every one has heard
/// ``onActivityDestroyed(_:)``. A listener can keep the activity's state in its properties.
///
/// The methods take `Application.ActivityLifecycleCallbacks`' names, and each has an empty
/// default, so a listener implements only the ones it needs. The order in which an activity's
/// listeners hear an event is unspecified.
@MainActor
public protocol DistributedActivityDelegate: SendableMetatype {
    /// Creates the listener, once for each activity, as the activity is created.
    init()

    /// Called as the activity is created.
    ///
    /// - Parameters:
    ///   - activity: The activity.
    ///   - savedInstanceState: The keys this listener saved in
    ///     ``onActivitySaveInstanceState(_:outState:)`` for the activity this one replaces, or
    ///     `nil` when Android passed no saved state. A listener that saved nothing gets an empty
    ///     state.
    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?)

    /// Called when the activity becomes visible.
    ///
    /// - Parameter activity: The activity.
    func onActivityStarted(_ activity: Activity)

    /// Called when the activity comes to the foreground and takes input.
    ///
    /// - Parameter activity: The activity.
    func onActivityResumed(_ activity: Activity)

    /// Called when the activity leaves the foreground.
    ///
    /// - Parameter activity: The activity.
    func onActivityPaused(_ activity: Activity)

    /// Called when the activity is no longer visible.
    ///
    /// - Parameter activity: The activity.
    func onActivityStopped(_ activity: Activity)

    /// Called before Android may destroy the activity, to save what the activity that replaces it
    /// needs.
    ///
    /// - Parameters:
    ///   - activity: The activity.
    ///   - outState: This listener's keys, empty on every call. What it writes here reaches the
    ///     activity's `Bundle`, and this listener's
    ///     ``onActivityCreated(_:savedInstanceState:)`` in the replacing activity.
    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState)

    /// Called as the activity is destroyed, after which the listener is released.
    ///
    /// - Parameter activity: The activity.
    func onActivityDestroyed(_ activity: Activity)
}

extension DistributedActivityDelegate {
    /// Does nothing.
    ///
    /// - Parameters:
    ///   - activity: The activity.
    ///   - savedInstanceState: The keys this listener saved, or `nil`.
    public func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {}

    /// Does nothing.
    ///
    /// - Parameter activity: The activity.
    public func onActivityStarted(_ activity: Activity) {}

    /// Does nothing.
    ///
    /// - Parameter activity: The activity.
    public func onActivityResumed(_ activity: Activity) {}

    /// Does nothing.
    ///
    /// - Parameter activity: The activity.
    public func onActivityPaused(_ activity: Activity) {}

    /// Does nothing.
    ///
    /// - Parameter activity: The activity.
    public func onActivityStopped(_ activity: Activity) {}

    /// Saves nothing.
    ///
    /// - Parameters:
    ///   - activity: The activity.
    ///   - outState: This listener's keys.
    public func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {}

    /// Does nothing.
    ///
    /// - Parameter activity: The activity.
    public func onActivityDestroyed(_ activity: Activity) {}
}
