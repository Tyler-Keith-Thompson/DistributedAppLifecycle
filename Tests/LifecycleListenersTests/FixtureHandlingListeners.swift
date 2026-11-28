// Listeners for the methods whose answer says the event was handled, recorded by hand under the
// tests' own kinds, never `LifecycleKind.appDelegate`, and the methods themselves as a value tests
// can take as arguments.
//
// "dtah" (0x6474_6168): HandlingListener and DecliningListener, one handling every event.
// "dtau" (0x6474_6175): DecliningListener and OtherDecliningListener, neither handling any.
// "dtaa" (0x6474_6161): HandlingListener and OtherHandlingListener, both handling every event.

#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSets
import UIKit

/// The application delegate methods whose answer says the event was handled, each with the call
/// that sends it.
enum HandledEvent: String, CaseIterable, Sendable {
    case openURL
    case willContinueUserActivity
    case continueUserActivity

    /// Sends the event through `family`'s forwarding, with the app's answer.
    @MainActor
    func send(to family: ListenerFamily<any DistributedApplicationDelegate>, appAnswer: Bool) -> Bool {
        let application = UIApplication.shared
        switch self {
        case .openURL:
            return family.application(application, open: URL(fileURLWithPath: "/fixture"), options: [:], appAnswer: appAnswer)
        case .willContinueUserActivity:
            return family.application(application, willContinueUserActivityWithType: "fixture", appAnswer: appAnswer)
        case .continueUserActivity:
            return family.application(application, continue: NSUserActivity(activityType: "fixture"), restorationHandler: { _ in }, appAnswer: appAnswer)
        }
    }

    /// Sends the event to `delegate` through `UIApplicationDelegate`, as the system does, or
    /// `nil` when the delegate doesn't implement it.
    @MainActor
    func send(to delegate: any UIApplicationDelegate) -> Bool? {
        let application = UIApplication.shared
        switch self {
        case .openURL:
            return delegate.application?(application, open: URL(fileURLWithPath: "/fixture"), options: [:])
        case .willContinueUserActivity:
            return delegate.application?(application, willContinueUserActivityWithType: "fixture")
        case .continueUserActivity:
            return delegate.application?(application, continue: NSUserActivity(activityType: "fixture"), restorationHandler: { _ in })
        }
    }
}

final class HandlingListener: NSObject, DistributedApplicationDelegate {
    static var calls: [HandledEvent: Int] = [:]

    override init() {}

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        Self.calls[.openURL, default: 0] += 1
        return true
    }

    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        Self.calls[.willContinueUserActivity, default: 0] += 1
        return true
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        Self.calls[.continueUserActivity, default: 0] += 1
        return true
    }
}

final class OtherHandlingListener: NSObject, DistributedApplicationDelegate {
    static var calls: [HandledEvent: Int] = [:]

    override init() {}

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        Self.calls[.openURL, default: 0] += 1
        return true
    }

    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        Self.calls[.willContinueUserActivity, default: 0] += 1
        return true
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        Self.calls[.continueUserActivity, default: 0] += 1
        return true
    }
}

final class DecliningListener: NSObject, DistributedApplicationDelegate {
    static var calls: [HandledEvent: Int] = [:]

    override init() {}

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        Self.calls[.openURL, default: 0] += 1
        return false
    }

    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        Self.calls[.willContinueUserActivity, default: 0] += 1
        return false
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        Self.calls[.continueUserActivity, default: 0] += 1
        return false
    }
}

final class OtherDecliningListener: NSObject, DistributedApplicationDelegate {
    static var calls: [HandledEvent: Int] = [:]

    override init() {}

    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
        Self.calls[.openURL, default: 0] += 1
        return false
    }

    func application(_ application: UIApplication, willContinueUserActivityWithType userActivityType: String) -> Bool {
        Self.calls[.willContinueUserActivity, default: 0] += 1
        return false
    }

    func application(_ application: UIApplication, continue userActivity: NSUserActivity, restorationHandler: @escaping ([any UIUserActivityRestoring]?) -> Void) -> Bool {
        Self.calls[.continueUserActivity, default: 0] += 1
        return false
    }
}

enum FixtureHandlingListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6168)  // "dtah"
    static let handling: any DistributedApplicationDelegate.Type = HandlingListener.self

    @LinkerSetEntry(kind: 0x6474_6168)  // "dtah"
    static let declining: any DistributedApplicationDelegate.Type = DecliningListener.self

    @LinkerSetEntry(kind: 0x6474_6175)  // "dtau"
    static let decliningUnhandled: any DistributedApplicationDelegate.Type = DecliningListener.self

    @LinkerSetEntry(kind: 0x6474_6175)  // "dtau"
    static let otherDeclining: any DistributedApplicationDelegate.Type = OtherDecliningListener.self

    @LinkerSetEntry(kind: 0x6474_6161)  // "dtaa"
    static let handlingAll: any DistributedApplicationDelegate.Type = HandlingListener.self

    @LinkerSetEntry(kind: 0x6474_6161)  // "dtaa"
    static let otherHandling: any DistributedApplicationDelegate.Type = OtherHandlingListener.self
}
#endif
