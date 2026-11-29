// Isolated to the main actor, as Android calls every lifecycle callback on the main thread.
// SendableMetatype: a record's accessor, which hands out the listener's type, is nonisolated.

/// A listener in a feature module that hears an Android application's own lifecycle: its
/// creation, requests to trim memory and configuration changes.
///
/// One listener of each recorded conforming type is created with `init()` as the application is
/// created, before any of them hears ``onCreate()``, and kept for the rest of the process's life.
///
/// The methods take the names of `Application.onCreate` and `ComponentCallbacks2`'s callbacks, and
/// each has an empty default, so a listener implements only the ones it needs. The order in which
/// listeners hear an event is unspecified.
@MainActor
public protocol DistributedAndroidApplicationDelegate: SendableMetatype {
    /// Creates the listener, once per process.
    init()

    /// Called as the application is created, before any activity is.
    func onCreate()

    /// Called when Android asks the app to trim its memory.
    ///
    /// - Parameter level: How hard Android asks.
    func onTrimMemory(_ level: TrimMemoryLevel)

    /// Called when the whole device is low on memory.
    func onLowMemory()

    /// Called when the device's configuration changes while the app runs.
    ///
    /// - Parameter newConfig: The new configuration.
    func onConfigurationChanged(_ newConfig: Configuration)
}

extension DistributedAndroidApplicationDelegate {
    /// Does nothing.
    public func onCreate() {}

    /// Does nothing.
    ///
    /// - Parameter level: How hard Android asks.
    public func onTrimMemory(_ level: TrimMemoryLevel) {}

    /// Does nothing.
    public func onLowMemory() {}

    /// Does nothing.
    ///
    /// - Parameter newConfig: The new configuration.
    public func onConfigurationChanged(_ newConfig: Configuration) {}
}
