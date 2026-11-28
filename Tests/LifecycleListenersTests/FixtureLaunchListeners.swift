// Launch listeners recorded by hand under the tests' own kinds, never `LifecycleKind.appDelegate`.
//
// "dtaf" (0x6474_6166): RefusingLaunchListener and AcceptingLaunchListener, one answering false.
// "dtat" (0x6474_6174): FirstAcceptingLaunchListener and SecondAcceptingLaunchListener.
// "dtae" (0x6474_6165): no records.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSets
import UIKit

final class RefusingLaunchListener: NSObject, DistributedApplicationDelegate {
    static var willFinishCalls = 0
    static var didFinishCalls = 0

    override init() {}

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.willFinishCalls += 1
        return false
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.didFinishCalls += 1
        return false
    }
}

final class AcceptingLaunchListener: NSObject, DistributedApplicationDelegate {
    static var willFinishCalls = 0
    static var didFinishCalls = 0

    override init() {}

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.willFinishCalls += 1
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.didFinishCalls += 1
        return true
    }
}

final class FirstAcceptingLaunchListener: NSObject, DistributedApplicationDelegate {
    static var willFinishCalls = 0
    static var didFinishCalls = 0

    override init() {}

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.willFinishCalls += 1
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.didFinishCalls += 1
        return true
    }
}

final class SecondAcceptingLaunchListener: NSObject, DistributedApplicationDelegate {
    static var willFinishCalls = 0
    static var didFinishCalls = 0

    override init() {}

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.willFinishCalls += 1
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Self.didFinishCalls += 1
        return true
    }
}

enum FixtureLaunchListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6166)  // "dtaf"
    static let refusing: any DistributedApplicationDelegate.Type = RefusingLaunchListener.self

    @LinkerSetEntry(kind: 0x6474_6166)  // "dtaf"
    static let accepting: any DistributedApplicationDelegate.Type = AcceptingLaunchListener.self

    @LinkerSetEntry(kind: 0x6474_6174)  // "dtat"
    static let firstAccepting: any DistributedApplicationDelegate.Type = FirstAcceptingLaunchListener.self

    @LinkerSetEntry(kind: 0x6474_6174)  // "dtat"
    static let secondAccepting: any DistributedApplicationDelegate.Type = SecondAcceptingLaunchListener.self
}
#endif
