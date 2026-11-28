// The control for a module that imports the umbrella alone: the names the expansion qualifies
// with their modules (LifecycleListeners, LinkerSetsRuntime) resolve through its re-exports.
import DistributedAppLifecycle
import UIKit

@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {}
