// SendableMetatype: a record's accessor is nonisolated, and a type recorded by hand is a
// `static let` of `any DistributedSceneDelegate.Type`, which must be Sendable to be global.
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
/// `UIWindowSceneDelegate` gets the window scene's events too. Its metatype is Sendable, so a
/// record can hold the type and any thread can read the record.
public protocol DistributedSceneDelegate: UISceneDelegate, SendableMetatype {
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
