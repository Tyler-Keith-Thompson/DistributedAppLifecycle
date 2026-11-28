// A class inside a function: LinkerSets' scope error, and the compiler's own, as a local type
// can't take an extension macro at all.
import LifecycleListeners
import UIKit

func setUp() {
    @DistributedAppDelegate
    final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
}
