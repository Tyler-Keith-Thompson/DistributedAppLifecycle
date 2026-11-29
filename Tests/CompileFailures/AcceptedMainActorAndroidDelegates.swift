// Android listeners in a module built with `-default-isolation MainActor`, type-checked as such a
// module is. A struct and a final class for each macro, with and without an init() of their own.
// Each marked type stays isolated to the main actor, as the module's other types are, so it can
// hold a `static var`.
import AndroidListeners

@DistributedActivityDelegate
struct ResumeLogger {
    static var resumes = 0

    func onActivityResumed(_ activity: Activity) {
        _ = activity.id
        Self.resumes += 1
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
    static var starts = 0
    var visible = false

    func onActivityStarted(_ activity: Activity) {
        visible = true
        Self.starts += 1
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
    static var warnings = 0

    func onLowMemory() {
        Self.warnings += 1
    }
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
    static var trims = 0
    var trimmed = false

    func onTrimMemory(_ level: TrimMemoryLevel) {
        trimmed = level >= .background
        Self.trims += 1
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
