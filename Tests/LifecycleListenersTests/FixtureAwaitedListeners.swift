// Listeners for the forwarding of the async spellings, recorded by hand under the tests' own kind
// "dtaw" (0x6474_6177), never `LifecycleKind.appDelegate`. One calls its completion handlers from a
// task of its own, after the forwarding has returned; the other declares the async spellings, which
// the selectors reach too. Each reports the result the test put in the payload under its own key,
// so tests that run at once share no state, and each yields before it records or answers, so a
// forwarding that didn't await it would miss it.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSets
import UIKit

final class HandlerAwaitedListener: NSObject, DistributedApplicationDelegate {
    /// The listeners that handled each background session's events, by the session's identifier.
    static var sessions: [String: [String]] = [:]

    override init() {}

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
        let result = (userInfo["handler"] as? UInt).flatMap(UIBackgroundFetchResult.init(rawValue:)) ?? .noData
        Task { @MainActor in
            await Task.yield()
            completionHandler(result)
        }
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String, completionHandler: @escaping () -> Void) {
        Task { @MainActor in
            await Task.yield()
            Self.sessions[identifier, default: []].append("handler listener")
            completionHandler()
        }
    }

    // tvOS has no home screen quick actions.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem, completionHandler: @escaping (Bool) -> Void) {
        let performed = shortcutItem.userInfo?["handler"] as? Bool ?? false
        Task { @MainActor in
            await Task.yield()
            completionHandler(performed)
        }
    }
    #endif
}

final class AsyncAwaitedListener: NSObject, DistributedApplicationDelegate {
    override init() {}

    func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable: Any]) async -> UIBackgroundFetchResult {
        let result = (userInfo["async"] as? UInt).flatMap(UIBackgroundFetchResult.init(rawValue:)) ?? .noData
        await Task.yield()
        return result
    }

    func application(_ application: UIApplication, handleEventsForBackgroundURLSession identifier: String) async {
        await Task.yield()
        HandlerAwaitedListener.sessions[identifier, default: []].append("async listener")
    }

    // tvOS has no home screen quick actions.
    #if !os(tvOS)
    func application(_ application: UIApplication, performActionFor shortcutItem: UIApplicationShortcutItem) async -> Bool {
        let performed = shortcutItem.userInfo?["async"] as? Bool ?? false
        await Task.yield()
        return performed
    }
    #endif
}

enum FixtureAwaitedListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6177)  // "dtaw"
    static let handler: any DistributedApplicationDelegate.Type = HandlerAwaitedListener.self

    @LinkerSetEntry(kind: 0x6474_6177)  // "dtaw"
    static let async: any DistributedApplicationDelegate.Type = AsyncAwaitedListener.self
}
#endif
