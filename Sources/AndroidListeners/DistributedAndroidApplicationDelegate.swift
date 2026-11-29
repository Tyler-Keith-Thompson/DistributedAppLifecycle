// Isolated to the main actor, as Android calls every lifecycle callback on the main thread.
// No SendableMetatype, so a type marked in a module built with `-default-isolation MainActor`
// stays on the main actor: the compiler infers a type conforming to a SendableMetatype protocol
// nonisolated, members included. A record needs no Sendable metatype: its accessor builds the
// metatype in whichever isolation reads the set and never sends it, so the set can be read from
// any of them. The protocol's existential metatype isn't Sendable, though (isolation to the main
// actor doesn't make it so), so a global or static `let` of it warns, as does generic code sending
// a conforming `T.self` across isolation: a type is recorded with the protocol's macro, or with
// `#androidListenerRecord` under a kind of one's own, never as a `static let`.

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
public protocol DistributedAndroidApplicationDelegate {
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
