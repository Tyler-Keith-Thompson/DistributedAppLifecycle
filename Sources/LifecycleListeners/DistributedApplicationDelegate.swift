// One protocol name on every platform, refining that platform's application delegate, so the
// macros' expansions and the forwarding read the same on iOS, watchOS and macOS.
//
// No SendableMetatype, so a type marked in a module built with `-default-isolation MainActor`
// stays on the main actor: the compiler infers a type conforming to a SendableMetatype protocol
// nonisolated, members included. A record needs no Sendable metatype: its accessor builds the
// metatype in whichever isolation reads the set and never sends it, so the set can be read from
// any of them. The protocol's existential metatype isn't Sendable, though (isolation to the main
// actor doesn't make it so), so a global or static `let` of it warns, as does generic code sending
// a conforming `T.self` across isolation: a type is recorded with the protocol's macro, or with
// `#lifecycleListenerRecord` under a kind of one's own, never as a `static let`.

#if canImport(UIKit) && !os(watchOS)
import LifecycleKinds
import LinkerSetsRuntime
import UIKit

/// An application delegate in a feature module that receives the app's lifecycle events.
///
/// Each recorded conforming type is created once, with `init()`, the first time its family's
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life.
public protocol DistributedApplicationDelegate: UIApplicationDelegate {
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
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life.
// WatchKit has UIKit too, but not UIApplication: its application delegate is WKApplicationDelegate,
// isolated to the main actor as UIKit's is.
public protocol DistributedApplicationDelegate: WKApplicationDelegate {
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
/// ``ListenerFamily/listeners`` are read, and kept for the rest of the process's life.
// Isolated to the main actor, as UIKit's UIApplicationDelegate is and AppKit's isn't (only its
// methods are): every listener is created on the main actor, and a listener isolated to it can
// then conform, as it can on iOS.
@MainActor
public protocol DistributedApplicationDelegate: NSApplicationDelegate {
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
