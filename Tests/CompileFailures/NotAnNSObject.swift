// A class whose inheritance clause names no NSObject subclass: the syntax can't tell, so the
// compiler refuses the conformance the macro adds.
import LifecycleListeners
import UIKit

@DistributedAppDelegate
final class AnalyticsLifecycle: UIApplicationDelegate {}
