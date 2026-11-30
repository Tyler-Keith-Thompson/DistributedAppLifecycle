import LifecycleKinds
import LinkerSetsRuntime

/// The application listeners: one of each recorded type, created as the application is created
/// and kept for the rest of the process's life.
///
/// Until they're created, the application's events reach none. A listener module loaded with
/// `dlopen` after that joins at the next event the bridge follows loads before: its listeners hear
/// that event and the ones after, never the ones before. Such a module must link the module
/// declaring ``DistributedAndroidApplicationDelegate`` dynamically, sharing the program's copy: a
/// module that links a copy of its own records that copy's protocol's metatypes, which are never
/// matched, so its listeners are never created.
///
/// The order the listeners are called in is the linker's, which nobody chooses: don't rely on it.
public struct ApplicationListeners {
    private let kind: LinkerSetKind
    private var created: CreatedListeners<any DistributedAndroidApplicationDelegate.Type, any DistributedAndroidApplicationDelegate>?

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
    /// it keeps them and follows the loads since (``followLoads()``).
    ///
    /// The bridge calls this as the application is created, before ``onCreate()``.
    ///
    /// - Complexity: O(*n*) in the records of every kind the first time; after it, as
    ///   ``followLoads()``.
    @MainActor
    package mutating func create() {
        guard created != nil else {
            created = CreatedListeners(set) { $0.init() }
            return
        }
        followLoads()
    }

    /// Creates one listener of each type that a module loaded since the last read records, after
    /// the listeners already created, which it keeps, and leaves out those of a module unloaded
    /// since. Before the listeners are created, it does nothing.
    ///
    /// The bridge calls this before each event but ``onCreate()``.
    ///
    /// - Complexity: O(1) when nothing was loaded or unloaded, on Android 11 and later; otherwise
    ///   O(*m* + *n* + *k*) for *m* loaded images, *n* records of every kind in the newly loaded
    ///   ones and *k* listeners.
    @MainActor
    package mutating func followLoads() {
        guard let followed = created?.followingLoads(of: set, creatingEach: { $0.init() }) else { return }
        created = followed
    }

    /// Tells every listener the application is being created.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onCreate() {
        for listener in listeners { listener.onCreate() }
    }

    /// Asks every listener to trim its memory.
    ///
    /// - Parameter level: How hard Android asks.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onTrimMemory(_ level: TrimMemoryLevel) {
        for listener in listeners { listener.onTrimMemory(level) }
    }

    /// Tells every listener the device is low on memory.
    ///
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onLowMemory() {
        for listener in listeners { listener.onLowMemory() }
    }

    /// Tells every listener the device's configuration changed.
    ///
    /// - Parameter newConfig: The new configuration.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    package func onConfigurationChanged(_ newConfig: Configuration) {
        for listener in listeners { listener.onConfigurationChanged(newConfig) }
    }
}

extension ApplicationListeners {
    /// The listeners created so far: none before they're created.
    fileprivate var listeners: [any DistributedAndroidApplicationDelegate] {
        created?.listeners ?? []
    }

    /// The records the listeners are created from.
    fileprivate var set: LinkerSet<any DistributedAndroidApplicationDelegate.Type> {
        LinkerSet(kind: kind)
    }
}
