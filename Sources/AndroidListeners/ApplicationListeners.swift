import LifecycleKinds
import LinkerSetsRuntime

/// The application listeners: one of each recorded type, created as the application is created
/// and kept for the rest of the process's life.
///
/// Until they're created, the application's events reach none.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct ApplicationListeners {
    private let kind: LinkerSetKind
    private var listeners: [any DistributedAndroidApplicationDelegate]?

    /// The types of every application listener in the program: those whose records carry
    /// `LifecycleKind.androidApplicationDelegate`, one of each of which is created as the
    /// application is created.
    ///
    /// A test in the app's test target, which links the same modules, can check that a module's
    /// listener is among them, and so that its module is linked. The order is the linker's, so
    /// compare with `contains` rather than against a whole list.
    ///
    /// - Complexity: O(*n*) in the program's LinkerSets records, read anew on every access.
    public static var listenerTypes: [any DistributedAndroidApplicationDelegate.Type] {
        LinkerSet<any DistributedAndroidApplicationDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate)).values
    }

    /// The application listeners, not created yet, of kind `LifecycleKind.androidApplicationDelegate`.
    package init() {
        self.init(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate))
    }

    /// The application listeners, not created yet, whose records carry `kind`, each storing
    /// `any DistributedAndroidApplicationDelegate.Type`.
    ///
    /// - Parameter kind: The kind the listeners' records carry.
    package init(kind: LinkerSetKind) {
        self.kind = kind
    }

    /// Creates one listener of each recorded type, unless they're created already, in which case
    /// it keeps them.
    ///
    /// The bridge calls this as the application is created, before ``onCreate()``.
    ///
    /// - Complexity: O(*n*) in the records of every kind the first time, O(1) after it.
    @MainActor
    package mutating func create() {
        guard listeners == nil else { return }
        listeners = LinkerSet<any DistributedAndroidApplicationDelegate.Type>(kind: kind).values.map { $0.init() }
    }

    /// Tells every listener the application is being created.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onCreate() {
        for listener in listeners ?? [] { listener.onCreate() }
    }

    /// Asks every listener to trim its memory.
    ///
    /// - Parameter level: How hard Android asks.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onTrimMemory(_ level: TrimMemoryLevel) {
        for listener in listeners ?? [] { listener.onTrimMemory(level) }
    }

    /// Tells every listener the device is low on memory.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onLowMemory() {
        for listener in listeners ?? [] { listener.onLowMemory() }
    }

    /// Tells every listener the device's configuration changed.
    ///
    /// - Parameter newConfig: The new configuration.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onConfigurationChanged(_ newConfig: Configuration) {
        for listener in listeners ?? [] { listener.onConfigurationChanged(newConfig) }
    }
}
