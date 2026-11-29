// The module's application delegate listener, one class per platform's application delegate. The
// app never names it: `@DistributedAppDelegate` records it, and the app's `@DistributeAppDelegates`
// delegate finds the record at run time.

#if canImport(UIKit) && !os(watchOS)
import DistributedAppLifecycle
import UIKit

/// Records the application delegate events it receives in its log.
///
/// In an app that uses scenes, UIKit sends the state changes to the scene delegate instead, which
/// `SceneLifecycleListener` records.
@MainActor
@DistributedAppDelegate
package final class ApplicationLifecycleListener: NSObject, UIApplicationDelegate {
    /// The events this listener and the scene listeners received.
    package let log = LifecycleLog()

    package func application(
        _ application: UIApplication,
        willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        log.record(#function, from: .application)
        return true
    }

    package func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        log.record(#function, from: .application)
        return true
    }

    package func applicationDidBecomeActive(_ application: UIApplication) {
        log.record(#function, from: .application)
    }

    package func applicationWillResignActive(_ application: UIApplication) {
        log.record(#function, from: .application)
    }

    package func applicationDidEnterBackground(_ application: UIApplication) {
        log.record(#function, from: .application)
    }

    package func applicationWillEnterForeground(_ application: UIApplication) {
        log.record(#function, from: .application)
    }

    package func applicationDidReceiveMemoryWarning(_ application: UIApplication) {
        log.record(#function, from: .application)
    }

    package func applicationWillTerminate(_ application: UIApplication) {
        log.record(#function, from: .application)
    }
}
#elseif os(watchOS)
import DistributedAppLifecycle
import WatchKit

/// Records the application delegate events it receives in its log.
///
/// It holds background tasks open as a `DistributedBackgroundTaskHandler`: the forwarding
/// completes each task only once `handleBackgroundTasks(_:)` has returned.
@MainActor
@DistributedAppDelegate
package final class ApplicationLifecycleListener: NSObject, WKApplicationDelegate, DistributedBackgroundTaskHandler {
    /// The events this listener received.
    package let log = LifecycleLog()

    package func applicationDidFinishLaunching() {
        log.record(#function, from: .application)
    }

    /// Records the background tasks after a suspension, standing in for work that awaits, such
    /// as a download, which the tasks stay open for.
    package func handleBackgroundTasks(_ backgroundTasks: Set<WKRefreshBackgroundTask>) async {
        await Task.yield()
        log.record(#function, from: .application)
    }

    package func applicationDidBecomeActive() {
        log.record(#function, from: .application)
    }

    package func applicationWillResignActive() {
        log.record(#function, from: .application)
    }

    package func applicationDidEnterBackground() {
        log.record(#function, from: .application)
    }

    package func applicationWillEnterForeground() {
        log.record(#function, from: .application)
    }
}
#elseif canImport(AppKit)
import AppKit
import DistributedAppLifecycle

/// Records the application delegate events it receives in its log.
@MainActor
@DistributedAppDelegate
package final class ApplicationLifecycleListener: NSObject, NSApplicationDelegate {
    /// The events this listener received.
    package let log = LifecycleLog()

    package func applicationWillFinishLaunching(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationDidFinishLaunching(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationWillBecomeActive(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationDidBecomeActive(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationWillResignActive(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationDidResignActive(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationWillHide(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationDidHide(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationWillUnhide(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationDidUnhide(_ notification: Notification) {
        log.record(#function, from: .application)
    }

    package func applicationWillTerminate(_ notification: Notification) {
        log.record(#function, from: .application)
    }
}
#endif
