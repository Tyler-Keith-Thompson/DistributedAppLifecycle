// Listeners that log their creation and their first two events, recorded by hand under the tests'
// own kinds, never the production ones. Each kind is read by one test alone, so its first
// forwarding is the first read of its family in the process.
//
// "dtai" (0x6474_6169): FirstCreationOrderListener and SecondCreationOrderListener, on iOS.
// "dtmi" (0x6474_6D69): the same on macOS.
// "dtwi" (0x6474_7769): the same on watchOS.

/// What the creation-order listeners did, in the order they did it.
@MainActor
enum CreationOrderLog {
    static var entries: [String] = []
}

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import UIKit

final class FirstCreationOrderListener: NSObject, DistributedApplicationDelegate {
    override init() {
        CreationOrderLog.entries.append("init FirstCreationOrderListener")
    }

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        CreationOrderLog.entries.append("willFinishLaunching FirstCreationOrderListener")
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        CreationOrderLog.entries.append("didFinishLaunching FirstCreationOrderListener")
        return true
    }
}

final class SecondCreationOrderListener: NSObject, DistributedApplicationDelegate {
    override init() {
        CreationOrderLog.entries.append("init SecondCreationOrderListener")
    }

    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        CreationOrderLog.entries.append("willFinishLaunching SecondCreationOrderListener")
        return true
    }

    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        CreationOrderLog.entries.append("didFinishLaunching SecondCreationOrderListener")
        return true
    }
}

enum FixtureCreationOrderListenerRecords {
    #lifecycleListenerRecord(kind: 0x6474_6169, storing: FirstCreationOrderListener.self as any DistributedApplicationDelegate.Type)  // "dtai"

    #lifecycleListenerRecord(kind: 0x6474_6169, storing: SecondCreationOrderListener.self as any DistributedApplicationDelegate.Type)  // "dtai"
}
#elseif os(watchOS)
import LifecycleListeners
import WatchKit

final class FirstCreationOrderListener: NSObject, DistributedApplicationDelegate {
    override init() {
        CreationOrderLog.entries.append("init FirstCreationOrderListener")
    }

    func applicationDidFinishLaunching() {
        CreationOrderLog.entries.append("didFinishLaunching FirstCreationOrderListener")
    }

    func applicationDidBecomeActive() {
        CreationOrderLog.entries.append("didBecomeActive FirstCreationOrderListener")
    }
}

final class SecondCreationOrderListener: NSObject, DistributedApplicationDelegate {
    override init() {
        CreationOrderLog.entries.append("init SecondCreationOrderListener")
    }

    func applicationDidFinishLaunching() {
        CreationOrderLog.entries.append("didFinishLaunching SecondCreationOrderListener")
    }

    func applicationDidBecomeActive() {
        CreationOrderLog.entries.append("didBecomeActive SecondCreationOrderListener")
    }
}

enum FixtureCreationOrderListenerRecords {
    #lifecycleListenerRecord(kind: 0x6474_7769, storing: FirstCreationOrderListener.self as any DistributedApplicationDelegate.Type)  // "dtwi"

    #lifecycleListenerRecord(kind: 0x6474_7769, storing: SecondCreationOrderListener.self as any DistributedApplicationDelegate.Type)  // "dtwi"
}
#elseif canImport(AppKit)
import AppKit
import LifecycleListeners

final class FirstCreationOrderListener: NSObject, DistributedApplicationDelegate {
    override init() {
        CreationOrderLog.entries.append("init FirstCreationOrderListener")
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        CreationOrderLog.entries.append("willFinishLaunching FirstCreationOrderListener")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        CreationOrderLog.entries.append("didFinishLaunching FirstCreationOrderListener")
    }
}

final class SecondCreationOrderListener: NSObject, DistributedApplicationDelegate {
    override init() {
        CreationOrderLog.entries.append("init SecondCreationOrderListener")
    }

    func applicationWillFinishLaunching(_ notification: Notification) {
        CreationOrderLog.entries.append("willFinishLaunching SecondCreationOrderListener")
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        CreationOrderLog.entries.append("didFinishLaunching SecondCreationOrderListener")
    }
}

enum FixtureCreationOrderListenerRecords {
    #lifecycleListenerRecord(kind: 0x6474_6D69, storing: FirstCreationOrderListener.self as any DistributedApplicationDelegate.Type)  // "dtmi"

    #lifecycleListenerRecord(kind: 0x6474_6D69, storing: SecondCreationOrderListener.self as any DistributedApplicationDelegate.Type)  // "dtmi"
}
#endif
