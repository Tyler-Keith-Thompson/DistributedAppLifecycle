// A class declared in a plain extension of a generic type: the extension's syntax doesn't say the
// type is generic, as `extension Feature<Int>` or a `where` clause would, so the macro writes the
// record and the compiler refuses it inside the expansion.
import LifecycleListeners
import UIKit

struct Feature<Value> {}

extension Feature {
    @DistributedAppDelegate
    final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
}
