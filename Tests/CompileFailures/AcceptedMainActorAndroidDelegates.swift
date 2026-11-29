// Android listeners in a module built with `-default-isolation MainActor`, type-checked as such a
// module is. A struct and a final class for each macro, with and without an init() of their own.
import AndroidListeners

@DistributedActivityDelegate
struct ResumeLogger {
    func onActivityResumed(_ activity: Activity) {
        _ = activity.id
    }
}

@DistributedActivityDelegate
struct ScreenNamer {
    let prefix: String

    init() {
        prefix = "screen"
    }

    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        _ = prefix + activity.className
    }
}

@DistributedActivityDelegate
final class VisibilityTracker {
    var visible = false

    func onActivityStarted(_ activity: Activity) {
        visible = true
    }

    func onActivityStopped(_ activity: Activity) {
        visible = false
    }
}

@DistributedActivityDelegate
final class StateSaver {
    var saves: Int

    init() {
        saves = 0
    }

    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {
        saves += 1
        outState["saves"] = .long(Int64(saves))
    }
}

@DistributedAndroidApplicationDelegate
struct LowMemoryReporter {
    func onLowMemory() {}
}

@DistributedAndroidApplicationDelegate
struct LaunchTimer {
    let label: String

    init() {
        label = "launch"
    }

    func onCreate() {
        _ = label
    }
}

@DistributedAndroidApplicationDelegate
final class CacheTrimmer {
    var trimmed = false

    func onTrimMemory(_ level: TrimMemoryLevel) {
        trimmed = level >= .background
    }
}

@DistributedAndroidApplicationDelegate
final class LocaleWatcher {
    var locales: [String]

    init() {
        locales = []
    }

    func onConfigurationChanged(_ newConfig: Configuration) {
        locales = newConfig.locales
    }
}
