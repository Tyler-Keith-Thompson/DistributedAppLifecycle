import LifecycleLogFeature
import SwiftUI

/// The Apple example app, one source for every Apple platform: the composition root. It hands the
/// system its forwarding delegate through the platform's delegate adaptor and shows the feature
/// module's screen, without naming the module's listeners.
@main
struct ExampleApp: App {
    #if os(iOS) || os(visionOS)
    @UIApplicationDelegateAdaptor private var appDelegate: AppDelegate
    #elseif os(watchOS)
    @WKApplicationDelegateAdaptor private var appDelegate: AppDelegate
    #elseif os(macOS)
    @NSApplicationDelegateAdaptor private var appDelegate: AppDelegate
    #endif

    var body: some Scene {
        WindowGroup {
            LifecycleLogView()
        }
    }
}
