// Application listeners recorded by hand under the tests' own kind, "dtaa" (0x6474_6161), never
// `LifecycleKind.androidApplicationDelegate`, and the application callbacks as a value tests can
// take as arguments.

import AndroidListeners
import LinkerSets

/// The application callbacks `ApplicationListeners` forwards, each with the call the bridge makes.
enum ApplicationEvent: String, CaseIterable, Sendable {
    case create
    case trimMemory
    case lowMemory
    case configurationChanged

    /// Sends the event to `listeners`, as the bridge does once they're created.
    @MainActor
    func send(to listeners: ApplicationListeners) {
        switch self {
        case .create: listeners.onCreate()
        case .trimMemory: listeners.onTrimMemory(.uiHidden)
        case .lowMemory: listeners.onLowMemory()
        case .configurationChanged:
            listeners.onConfigurationChanged(Configuration(orientation: 2, screenWidthDp: 800, screenHeightDp: 400, densityDpi: 420, uiMode: 0x21, locales: ["en-US"]))
        }
    }
}

/// Counts every callback and keeps the levels and configurations it is handed.
final class FirstApplicationListener: DistributedAndroidApplicationDelegate {
    static var calls: [ApplicationEvent: Int] = [:]
    static var initializations = 0
    static var levels: [TrimMemoryLevel] = []
    static var configurations: [Configuration] = []

    init() {
        Self.initializations += 1
    }

    func onCreate() { Self.calls[.create, default: 0] += 1 }

    func onTrimMemory(_ level: TrimMemoryLevel) {
        Self.calls[.trimMemory, default: 0] += 1
        Self.levels.append(level)
    }

    func onLowMemory() { Self.calls[.lowMemory, default: 0] += 1 }

    func onConfigurationChanged(_ newConfig: Configuration) {
        Self.calls[.configurationChanged, default: 0] += 1
        Self.configurations.append(newConfig)
    }
}

/// Counts every callback.
struct SecondApplicationListener: DistributedAndroidApplicationDelegate {
    static var calls: [ApplicationEvent: Int] = [:]
    static var initializations = 0

    init() {
        Self.initializations += 1
    }

    func onCreate() { Self.calls[.create, default: 0] += 1 }
    func onTrimMemory(_ level: TrimMemoryLevel) { Self.calls[.trimMemory, default: 0] += 1 }
    func onLowMemory() { Self.calls[.lowMemory, default: 0] += 1 }
    func onConfigurationChanged(_ newConfig: Configuration) { Self.calls[.configurationChanged, default: 0] += 1 }
}

enum FixtureApplicationListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6161)  // "dtaa"
    static let first: any DistributedAndroidApplicationDelegate.Type = FirstApplicationListener.self

    @LinkerSetEntry(kind: 0x6474_6161)  // "dtaa"
    static let second: any DistributedAndroidApplicationDelegate.Type = SecondApplicationListener.self
}
