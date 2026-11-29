// The README's examples, verbatim, so the README cannot drift from the code.
//
// The README's example is UIKit's, which runs in the iOS simulator
// (`//Tests/DistributedAppLifecycleTests:DistributedAppLifecycleTestsSimulator`). The Mac runs the
// same example written for AppKit, the shape the README describes for macOS. Linux has neither.

#if canImport(UIKit) && !os(watchOS)
import DistributedAppLifecycle
import Testing
import UIKit

// In a feature module
@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Analytics.start()
        return true
    }
}

// In the app
@DistributeAppDelegates
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // The app's own delegate code, unchanged.
}

@Suite("README examples")
@MainActor
struct READMEExamplesTests {
    @Test("A feature module's listener gets the launch the app's delegate forwards")
    func listenerGetsForwardedLaunch() {
        let sut = AppDelegate()
        let startsBefore = Analytics.starts
        let expectedAnswer = true
        let expectedStarts = 1

        let actual = sut.application(UIApplication.shared, willFinishLaunchingWithOptions: nil)

        #expect(actual == expectedAnswer)
        #expect(Analytics.starts - startsBefore == expectedStarts)
    }
}
#elseif canImport(AppKit)
import AppKit
import DistributedAppLifecycle
import Testing

// In a feature module
@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, NSApplicationDelegate {
    func applicationWillFinishLaunching(_ notification: Notification) {
        Analytics.start()
    }
}

// In the app
@DistributeAppDelegates
final class AppDelegate: NSObject, NSApplicationDelegate {
    // The app's own delegate code, unchanged.
}

@Suite("README examples")
@MainActor
struct READMEExamplesTests {
    @Test("A feature module's listener gets the launch the app's delegate forwards")
    func listenerGetsForwardedLaunch() {
        let sut = AppDelegate()
        let notification = Notification(name: NSApplication.willFinishLaunchingNotification)
        let startsBefore = Analytics.starts
        let expectedStarts = 1

        sut.applicationWillFinishLaunching(notification)

        #expect(Analytics.starts - startsBefore == expectedStarts)
    }
}
#endif

#if canImport(UIKit) && !os(watchOS) || canImport(AppKit)
/// The analytics service the README's listener starts, counting its starts.
@MainActor
enum Analytics {
    /// How many times `start()` has been called.
    private(set) static var starts = 0

    /// Starts the service.
    static func start() {
        starts += 1
    }
}
#endif
