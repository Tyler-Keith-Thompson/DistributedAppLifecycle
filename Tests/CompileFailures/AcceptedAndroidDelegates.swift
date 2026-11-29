// The control for Android listeners: a module that marks them depends on AndroidListeners alone,
// and the macros' plugin comes with it. Every platform builds them, not Android's alone.
import AndroidListeners

// Not isolated itself: the conformance comes from the macro's extension, and its methods witness
// the main-actor requirements.
@DistributedActivityDelegate
final class ScreenTimer {
    private var resumedCount = 0

    func onActivityResumed(_ activity: Activity) {
        resumedCount += 1
    }

    func onActivitySaveInstanceState(_ activity: Activity, outState: inout InstanceState) {
        outState["resumed"] = .long(Int64(resumedCount))
    }

    func onActivityCreated(_ activity: Activity, savedInstanceState: InstanceState?) {
        if case .long(let count) = savedInstanceState?["resumed"] { resumedCount = Int(count) }
    }
}

// Isolated to the main actor, where the listeners are created and called.
@MainActor
@DistributedActivityDelegate
final class ActivityCounter {
    static var live = 0

    init() {
        Self.live += 1
    }

    func onActivityDestroyed(_ activity: Activity) {
        Self.live -= 1
    }
}

@DistributedActivityDelegate
struct StatelessListener {
    func onActivityStarted(_ activity: Activity) {}
}

@DistributedAndroidApplicationDelegate
struct CacheTrimmer {
    func onTrimMemory(_ level: TrimMemoryLevel) {
        _ = level >= .background
    }

    func onConfigurationChanged(_ newConfig: Configuration) {
        _ = newConfig.locales
    }
}

// Declares the conformance itself.
@DistributedAndroidApplicationDelegate
final class DeclaringListener: DistributedAndroidApplicationDelegate {
    init() {}
}

enum Features {
    @DistributedActivityDelegate
    struct NestedListener {}
}
