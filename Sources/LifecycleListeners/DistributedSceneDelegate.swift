// No SendableMetatype, so a type marked in a module built with `-default-isolation MainActor`
// stays on the main actor: the compiler infers a type conforming to a SendableMetatype protocol
// nonisolated, members included. A record needs no Sendable metatype: its accessor builds the
// metatype in whichever isolation reads the set and never sends it, so the set can be read from
// any of them. The protocol's existential metatype isn't Sendable, though (isolation to the main
// actor doesn't make it so), so a global or static `let` of it warns, as does generic code sending
// a conforming `T.self` across isolation: a type is recorded with the protocol's macro, or with
// `#lifecycleListenerRecord` under a kind of one's own, never as a `static let`.
//
// UISceneDelegate rather than UIWindowSceneDelegate: with UIWindowSceneDelegate, a module that
// imports this one fails to compile with "circular reference" (Swift 6.4, Xcode 27.2) when looking
// up UIKit's UIWindowSceneDelegate, once `@DistributedSceneDelegate` names this protocol among its
// conformances. A listener still declares UIWindowSceneDelegate, and the window scene's method is
// forwarded to each listener that conforms to it. Refine UIWindowSceneDelegate once a compiler
// builds the tests that way.

#if canImport(UIKit) && !os(watchOS)
import LifecycleKinds
import LinkerSetsRuntime
import UIKit

/// A scene delegate in a feature module that receives every scene's lifecycle events.
///
/// Each recorded conforming type is created with `init()` when a scene connects, one listener per
/// scene, and released when that scene disconnects. A listener that also conforms to
/// `UIWindowSceneDelegate` gets the window scene's events too.
public protocol DistributedSceneDelegate: UISceneDelegate {
    /// Creates the listener of one scene, as the scene connects.
    init()
}

extension ListenerFamily where Listener == any DistributedSceneDelegate {
    /// Every scene delegate listener in the program, whose records carry
    /// `LifecycleKind.sceneDelegate`.
    // Package rather than public: its cached `listeners` would be instances of no scene, which
    // never get an event. Scenes create theirs through `SceneDelegateListeners`.
    package static var sceneDelegates: Self {
        Self(sceneDelegatesOf: LinkerSetKind(rawValue: LifecycleKind.sceneDelegate))
    }

    /// The scene delegate listeners whose records carry `kind`, each record storing
    /// `any DistributedSceneDelegate.Type`, each listener created with `init()`.
    ///
    /// - Parameter kind: The kind the listeners' records carry.
    package init(sceneDelegatesOf kind: LinkerSetKind) {
        self.init(kind: kind, reading: (any DistributedSceneDelegate.Type).self) { $0.init() }
    }
}
#endif
