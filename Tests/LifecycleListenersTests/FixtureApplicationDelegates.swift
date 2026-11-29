// Application delegate listeners recorded by hand under the tests' own kind, "dtad"
// (0x6474_6164), never `LifecycleKind.appDelegate`.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import UIKit

final class FirstFixtureApplicationDelegate: NSObject, DistributedApplicationDelegate {
    static var initializations = 0

    override init() {
        Self.initializations += 1
        super.init()
    }
}

final class SecondFixtureApplicationDelegate: NSObject, DistributedApplicationDelegate {
    static var initializations = 0

    override init() {
        Self.initializations += 1
        super.init()
    }
}

enum FixtureApplicationDelegateRecords {
    #lifecycleListenerRecord(kind: 0x6474_6164, storing: FirstFixtureApplicationDelegate.self as any DistributedApplicationDelegate.Type)  // "dtad"

    #lifecycleListenerRecord(kind: 0x6474_6164, storing: SecondFixtureApplicationDelegate.self as any DistributedApplicationDelegate.Type)  // "dtad"
}
#endif
