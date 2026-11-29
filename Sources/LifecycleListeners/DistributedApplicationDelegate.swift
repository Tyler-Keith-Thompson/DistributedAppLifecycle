// One protocol name on every platform, refining that platform's application delegate, so the
// macros' expansions and the forwarding read the same on iOS, watchOS and macOS.
//
// SendableMetatype: a record's accessor is nonisolated, and a type recorded by hand is a
// `static let` of `any DistributedApplicationDelegate.Type`, which must be Sendable to be global.

#if canImport(UIKit) && !os(watchOS)
import LifecycleKinds
import LinkerSetsRuntime
import UIKit

/// An application delegate in a feature module that receives the app's lifecycle events.
///
/// Each recorded conforming type is created once, with `init()`, the first time its family's
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life. Its
/// metatype is Sendable, so a record can hold the type and any thread can read the record.
public protocol DistributedApplicationDelegate: UIApplicationDelegate, SendableMetatype {
    /// Creates the listener, once per process.
    init()
}

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Every application delegate listener in the program, whose records carry the platform's
    /// kind: `LifecycleKind.appDelegate` for UIKit, `LifecycleKind.watchAppDelegate` on watchOS and
    /// `LifecycleKind.macAppDelegate` on macOS.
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
#elseif os(watchOS)
import LifecycleKinds
import LinkerSetsRuntime
import WatchKit

/// An application delegate in a feature module that receives the app's lifecycle events.
///
/// Each recorded conforming type is created once, with `init()`, the first time its family's
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life. Its
/// metatype is Sendable, so a record can hold the type and any thread can read the record.
// WatchKit has UIKit too, but not UIApplication: its application delegate is WKApplicationDelegate,
// isolated to the main actor as UIKit's is.
public protocol DistributedApplicationDelegate: WKApplicationDelegate, SendableMetatype {
    /// Creates the listener, once per process.
    init()
}

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Every application delegate listener in the program, whose records carry the platform's
    /// kind: `LifecycleKind.appDelegate` for UIKit, `LifecycleKind.watchAppDelegate` on watchOS and
    /// `LifecycleKind.macAppDelegate` on macOS.
    public static var applicationDelegates: Self {
        Self(applicationDelegatesOf: LinkerSetKind(rawValue: LifecycleKind.watchAppDelegate))
    }

    /// The application delegate listeners whose records carry `kind`, each record storing
    /// `any DistributedApplicationDelegate.Type`, each listener created with `init()`.
    ///
    /// - Parameter kind: The kind the listeners' records carry.
    package init(applicationDelegatesOf kind: LinkerSetKind) {
        self.init(kind: kind, reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }
    }
}
#elseif canImport(AppKit)
import AppKit
import LifecycleKinds
import LinkerSetsRuntime

/// An application delegate in a feature module that receives the app's lifecycle events.
///
/// Each recorded conforming type is created once, with `init()`, the first time its family's
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life. Its
/// metatype is Sendable, so a record can hold the type and any thread can read the record.
// Isolated to the main actor, as UIKit's UIApplicationDelegate is and AppKit's isn't (only its
// methods are): every listener is created on the main actor, and a listener isolated to it can
// then conform, as it can on iOS.
@MainActor
public protocol DistributedApplicationDelegate: NSApplicationDelegate, SendableMetatype {
    /// Creates the listener, once per process.
    init()
}

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Every application delegate listener in the program, whose records carry the platform's
    /// kind: `LifecycleKind.appDelegate` for UIKit, `LifecycleKind.watchAppDelegate` on watchOS and
    /// `LifecycleKind.macAppDelegate` on macOS.
    public static var applicationDelegates: Self {
        Self(applicationDelegatesOf: LinkerSetKind(rawValue: LifecycleKind.macAppDelegate))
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
