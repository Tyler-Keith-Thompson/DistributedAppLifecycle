import LifecycleListeners
import UIKit

@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    let name: String

    init(name: String) {
        self.name = name
    }
}
