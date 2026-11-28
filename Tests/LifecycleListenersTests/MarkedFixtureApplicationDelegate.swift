// An application delegate listener recorded by @DistributedAppDelegate, so under the production
// kind, LifecycleKind.appDelegate: the macro takes no kind, so this fixture can't have one of its
// own. Tests check that the program's application delegates contain it, never what else they hold.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import UIKit

// @MainActor written out: the conformance comes from the macro's extension, which doesn't make the
// class main-actor the way one in its declaration would, and the counter needs an actor.
@MainActor
@DistributedAppDelegate
final class MarkedFixtureApplicationDelegate: NSObject, UIApplicationDelegate {
    static var initializations = 0

    override init() {
        Self.initializations += 1
        super.init()
    }
}
#endif
