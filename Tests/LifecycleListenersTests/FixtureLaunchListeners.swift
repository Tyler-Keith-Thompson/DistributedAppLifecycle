// Launch listeners recorded by hand under the tests' own kinds, never `LifecycleKind.appDelegate`.
//
// "dtaf" (0x6474_6166): RefusingLaunchListener and AcceptingLaunchListener, one answering false.
// "dtat" (0x6474_6174): FirstAcceptingLaunchListener and SecondAcceptingLaunchListener.
// "dtae" (0x6474_6165): no records.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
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
    #lifecycleListenerRecord(kind: 0x6474_6166, storing: RefusingLaunchListener.self as any DistributedApplicationDelegate.Type)  // "dtaf"

    #lifecycleListenerRecord(kind: 0x6474_6166, storing: AcceptingLaunchListener.self as any DistributedApplicationDelegate.Type)  // "dtaf"

    #lifecycleListenerRecord(kind: 0x6474_6174, storing: FirstAcceptingLaunchListener.self as any DistributedApplicationDelegate.Type)  // "dtat"

    #lifecycleListenerRecord(kind: 0x6474_6174, storing: SecondAcceptingLaunchListener.self as any DistributedApplicationDelegate.Type)  // "dtat"
}
#endif
