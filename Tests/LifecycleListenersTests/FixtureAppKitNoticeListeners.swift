// AppKit listeners recorded by hand under the tests' own kinds, never
// `LifecycleKind.macAppDelegate`, and the notices themselves as a value tests can take as
// arguments.
//
// "dtmn" (0x6474_6D6E): FirstAppKitNoticeListener and SecondAppKitNoticeListener, each
// implementing every notice and opening URLs.
// "dtmd" (0x6474_6D64): FirstEmptyAppKitListener and SecondEmptyAppKitListener, implementing no
// method at all.

#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LifecycleListeners
import LinkerSets

/// The application delegate notices AppKit sends, each with the call that sends it.
enum AppKitNotice: String, CaseIterable, Sendable {
    case willFinishLaunching
    case didFinishLaunching
    case willBecomeActive
    case didBecomeActive
    case willResignActive
    case didResignActive
    case willHide
    case didHide
    case willUnhide
    case didUnhide
    case willTerminate

    /// The notification AppKit passes with the notice.
    var notification: Notification {
        switch self {
        case .willFinishLaunching: Notification(name: NSApplication.willFinishLaunchingNotification)
        case .didFinishLaunching: Notification(name: NSApplication.didFinishLaunchingNotification)
        case .willBecomeActive: Notification(name: NSApplication.willBecomeActiveNotification)
        case .didBecomeActive: Notification(name: NSApplication.didBecomeActiveNotification)
        case .willResignActive: Notification(name: NSApplication.willResignActiveNotification)
        case .didResignActive: Notification(name: NSApplication.didResignActiveNotification)
        case .willHide: Notification(name: NSApplication.willHideNotification)
        case .didHide: Notification(name: NSApplication.didHideNotification)
        case .willUnhide: Notification(name: NSApplication.willUnhideNotification)
        case .didUnhide: Notification(name: NSApplication.didUnhideNotification)
        case .willTerminate: Notification(name: NSApplication.willTerminateNotification)
        }
    }

    /// Sends the notice through `family`'s forwarding.
    @MainActor
    func send(to family: ListenerFamily<any DistributedApplicationDelegate>) {
        let notification = notification
        switch self {
        case .willFinishLaunching: family.applicationWillFinishLaunching(notification)
        case .didFinishLaunching: family.applicationDidFinishLaunching(notification)
        case .willBecomeActive: family.applicationWillBecomeActive(notification)
        case .didBecomeActive: family.applicationDidBecomeActive(notification)
        case .willResignActive: family.applicationWillResignActive(notification)
        case .didResignActive: family.applicationDidResignActive(notification)
        case .willHide: family.applicationWillHide(notification)
        case .didHide: family.applicationDidHide(notification)
        case .willUnhide: family.applicationWillUnhide(notification)
        case .didUnhide: family.applicationDidUnhide(notification)
        case .willTerminate: family.applicationWillTerminate(notification)
        }
    }

    /// Sends the notice to `delegate` through `NSApplicationDelegate`, as the system does.
    @MainActor
    func send(to delegate: any NSApplicationDelegate) {
        let notification = notification
        switch self {
        case .willFinishLaunching: delegate.applicationWillFinishLaunching?(notification)
        case .didFinishLaunching: delegate.applicationDidFinishLaunching?(notification)
        case .willBecomeActive: delegate.applicationWillBecomeActive?(notification)
        case .didBecomeActive: delegate.applicationDidBecomeActive?(notification)
        case .willResignActive: delegate.applicationWillResignActive?(notification)
        case .didResignActive: delegate.applicationDidResignActive?(notification)
        case .willHide: delegate.applicationWillHide?(notification)
        case .didHide: delegate.applicationDidHide?(notification)
        case .willUnhide: delegate.applicationWillUnhide?(notification)
        case .didUnhide: delegate.applicationDidUnhide?(notification)
        case .willTerminate: delegate.applicationWillTerminate?(notification)
        }
    }
}

final class FirstAppKitNoticeListener: NSObject, DistributedApplicationDelegate {
    static var calls: [AppKitNotice: Int] = [:]
    static var openedURLs: [[URL]] = []

    override init() {}

    func applicationWillFinishLaunching(_ notification: Notification) { Self.calls[.willFinishLaunching, default: 0] += 1 }
    func applicationDidFinishLaunching(_ notification: Notification) { Self.calls[.didFinishLaunching, default: 0] += 1 }
    func applicationWillBecomeActive(_ notification: Notification) { Self.calls[.willBecomeActive, default: 0] += 1 }
    func applicationDidBecomeActive(_ notification: Notification) { Self.calls[.didBecomeActive, default: 0] += 1 }
    func applicationWillResignActive(_ notification: Notification) { Self.calls[.willResignActive, default: 0] += 1 }
    func applicationDidResignActive(_ notification: Notification) { Self.calls[.didResignActive, default: 0] += 1 }
    func applicationWillHide(_ notification: Notification) { Self.calls[.willHide, default: 0] += 1 }
    func applicationDidHide(_ notification: Notification) { Self.calls[.didHide, default: 0] += 1 }
    func applicationWillUnhide(_ notification: Notification) { Self.calls[.willUnhide, default: 0] += 1 }
    func applicationDidUnhide(_ notification: Notification) { Self.calls[.didUnhide, default: 0] += 1 }
    func applicationWillTerminate(_ notification: Notification) { Self.calls[.willTerminate, default: 0] += 1 }
    func application(_ application: NSApplication, open urls: [URL]) { Self.openedURLs.append(urls) }
}

final class SecondAppKitNoticeListener: NSObject, DistributedApplicationDelegate {
    static var calls: [AppKitNotice: Int] = [:]
    static var openedURLs: [[URL]] = []

    override init() {}

    func applicationWillFinishLaunching(_ notification: Notification) { Self.calls[.willFinishLaunching, default: 0] += 1 }
    func applicationDidFinishLaunching(_ notification: Notification) { Self.calls[.didFinishLaunching, default: 0] += 1 }
    func applicationWillBecomeActive(_ notification: Notification) { Self.calls[.willBecomeActive, default: 0] += 1 }
    func applicationDidBecomeActive(_ notification: Notification) { Self.calls[.didBecomeActive, default: 0] += 1 }
    func applicationWillResignActive(_ notification: Notification) { Self.calls[.willResignActive, default: 0] += 1 }
    func applicationDidResignActive(_ notification: Notification) { Self.calls[.didResignActive, default: 0] += 1 }
    func applicationWillHide(_ notification: Notification) { Self.calls[.willHide, default: 0] += 1 }
    func applicationDidHide(_ notification: Notification) { Self.calls[.didHide, default: 0] += 1 }
    func applicationWillUnhide(_ notification: Notification) { Self.calls[.willUnhide, default: 0] += 1 }
    func applicationDidUnhide(_ notification: Notification) { Self.calls[.didUnhide, default: 0] += 1 }
    func applicationWillTerminate(_ notification: Notification) { Self.calls[.willTerminate, default: 0] += 1 }
    func application(_ application: NSApplication, open urls: [URL]) { Self.openedURLs.append(urls) }
}

final class FirstEmptyAppKitListener: NSObject, DistributedApplicationDelegate {
    override init() {}
}

final class SecondEmptyAppKitListener: NSObject, DistributedApplicationDelegate {
    override init() {}
}

enum FixtureAppKitNoticeListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6D6E)  // "dtmn"
    static let first: any DistributedApplicationDelegate.Type = FirstAppKitNoticeListener.self

    @LinkerSetEntry(kind: 0x6474_6D6E)  // "dtmn"
    static let second: any DistributedApplicationDelegate.Type = SecondAppKitNoticeListener.self

    @LinkerSetEntry(kind: 0x6474_6D64)  // "dtmd"
    static let firstEmpty: any DistributedApplicationDelegate.Type = FirstEmptyAppKitListener.self

    @LinkerSetEntry(kind: 0x6474_6D64)  // "dtmd"
    static let secondEmpty: any DistributedApplicationDelegate.Type = SecondEmptyAppKitListener.self
}
#endif
