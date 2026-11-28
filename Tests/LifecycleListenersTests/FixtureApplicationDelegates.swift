// Application delegate listeners recorded by hand under the tests' own kind, "dtad"
// (0x6474_6164), never `LifecycleKind.appDelegate`.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSets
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
    @LinkerSetEntry(kind: 0x6474_6164)  // "dtad"
    static let first: any DistributedApplicationDelegate.Type = FirstFixtureApplicationDelegate.self

    @LinkerSetEntry(kind: 0x6474_6164)  // "dtad"
    static let second: any DistributedApplicationDelegate.Type = SecondFixtureApplicationDelegate.self
}
#endif
