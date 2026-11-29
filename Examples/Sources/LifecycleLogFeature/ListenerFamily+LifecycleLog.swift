#if canImport(UIKit) || canImport(AppKit)
import DistributedAppLifecycle

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// The log of this module's application delegate listener: the instance the family created,
    /// which is the one the app's delegate forwards to.
    ///
    /// `nil` only if the listener's record isn't linked into the program.
    @MainActor package var lifecycleLog: LifecycleLog? {
        listeners.lazy.compactMap { $0 as? ApplicationLifecycleListener }.first?.log
    }
}
#endif
