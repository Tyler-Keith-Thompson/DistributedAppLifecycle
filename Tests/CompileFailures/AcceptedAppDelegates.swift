// The control: what @DistributedAppDelegate accepts, in a file that imports LifecycleListeners and
// UIKit and nothing else, as a module that marks listeners would.
import LifecycleListeners
import UIKit

@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        true
    }
}

// Declaring the conformance in the class itself takes an init() of its own: there, the compiler
// doesn't take NSObject's inherited one for the protocol's.
@DistributedAppDelegate
final class DeclaredConformanceLifecycle: NSObject, DistributedApplicationDelegate {
    override init() {}
}

@DistributedAppDelegate
final class NamedLifecycle: NSObject, UIApplicationDelegate {
    let name: String

    init(name: String) {
        self.name = name
    }

    override init() {
        name = "named"
    }
}

class BaseLifecycle: NSObject {}

@DistributedAppDelegate
final class SubclassLifecycle: BaseLifecycle, UIApplicationDelegate {}

enum Features {
    @DistributedAppDelegate
    final class NestedLifecycle: NSObject, UIApplicationDelegate {}
}
