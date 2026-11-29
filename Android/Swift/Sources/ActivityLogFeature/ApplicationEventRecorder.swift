import AndroidListeners

/// Writes every application callback to the log.
@MainActor
@DistributedAndroidApplicationDelegate
final class ApplicationEventRecorder {
    func onCreate() {
        ActivityLog.shared.append("application onCreate")
    }

    func onTrimMemory(_ level: TrimMemoryLevel) {
        ActivityLog.shared.append("application onTrimMemory \(level.rawValue)")
    }

    func onLowMemory() {
        ActivityLog.shared.append("application onLowMemory")
    }

    func onConfigurationChanged(_ newConfig: Configuration) {
        ActivityLog.shared.append("application onConfigurationChanged orientation=\(newConfig.orientation)")
    }
}
