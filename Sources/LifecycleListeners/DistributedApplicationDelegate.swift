#if canImport(UIKit)
import LifecycleKinds
import LinkerSetsRuntime
import UIKit

// SendableMetatype: a record's accessor is nonisolated, and a type recorded by hand is a
// `static let` of `any DistributedApplicationDelegate.Type`, which must be Sendable to be global.

/// An application delegate in a feature module that receives the app's lifecycle events.
///
/// Each recorded conforming type is created once, with `init()`, the first time its family's
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life. Its metatype is Sendable, so a
/// record can hold the type and any thread can read the record.
public protocol DistributedApplicationDelegate: UIApplicationDelegate, SendableMetatype {
    /// Creates the listener, once per process.
    init()
}

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Every application delegate listener in the program, whose records carry
    /// `LifecycleKind.appDelegate`.
    public static var applicationDelegates: Self {
        Self(applicationDelegatesOf: LinkerSetKind(rawValue: LifecycleKind.appDelegate))
    }

    /// The application delegate listeners whose records carry `kind`, each record storing
    /// `any DistributedApplicationDelegate.Type`, each listener created with `init()`.
    ///
    /// - Parameter kind: The kind the listeners' records carry.
    package init(applicationDelegatesOf kind: LinkerSetKind) {
        self.init(kind: kind, reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }
    }
}
#endif
