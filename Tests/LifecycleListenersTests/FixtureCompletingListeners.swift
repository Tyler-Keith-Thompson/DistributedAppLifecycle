// Listeners for the methods that take a completion handler, recorded by hand under the tests' own
// kind "dtac" (0x6474_6163), never `LifecycleKind.appDelegate`. Each keeps the handlers it gets,
// so a test calls them when it chooses.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import UIKit

final class CompletingListener: NSObject, DistributedApplicationDelegate {
    static var fetchHandlers: [(UIBackgroundFetchResult) -> Void] = []
    static var sessionHandlers: [() -> Void] = []
    static var shortcutHandlers: [(Bool) -> Void] = []

    override init() {}

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        Self.fetchHandlers.append(completionHandler)
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        Self.sessionHandlers.append(completionHandler)
    }

    // tvOS has no home screen quick actions.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        Self.shortcutHandlers.append(completionHandler)
    }
    #endif
}

final class OtherCompletingListener: NSObject, DistributedApplicationDelegate {
    static var fetchHandlers: [(UIBackgroundFetchResult) -> Void] = []
    static var sessionHandlers: [() -> Void] = []
    static var shortcutHandlers: [(Bool) -> Void] = []

    override init() {}

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        Self.fetchHandlers.append(completionHandler)
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        Self.sessionHandlers.append(completionHandler)
    }

    // tvOS has no home screen quick actions.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        Self.shortcutHandlers.append(completionHandler)
    }
    #endif
}

enum FixtureCompletingListenerRecords {
    #lifecycleListenerRecord(kind: 0x6474_6163, storing: CompletingListener.self as any DistributedApplicationDelegate.Type)  // "dtac"

    #lifecycleListenerRecord(kind: 0x6474_6163, storing: OtherCompletingListener.self as any DistributedApplicationDelegate.Type)  // "dtac"
}
#endif
