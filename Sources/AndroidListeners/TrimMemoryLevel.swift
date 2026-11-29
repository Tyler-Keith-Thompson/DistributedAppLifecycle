/// How hard Android asks the app to trim its memory, as `ComponentCallbacks2.onTrimMemory` passes
/// it.
///
/// A higher level asks for more. Compare levels the way Android's documentation does
/// (`level >= .background`): Android may add levels, so a switch over the named ones misses them.
public struct TrimMemoryLevel: RawRepresentable, Hashable, Comparable, Sendable {
    /// The level as Android passes it, an `int`.
    public let rawValue: Int32

    /// The level Android passes as `rawValue`.
    ///
    /// - Parameter rawValue: The level, one of `ComponentCallbacks2`'s `TRIM_MEMORY_` constants
    ///   or a later one.
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }

    /// `TRIM_MEMORY_RUNNING_MODERATE`: the app is running, and the device is beginning to run low
    /// on memory.
    public static let runningModerate = Self(rawValue: 5)
    /// `TRIM_MEMORY_RUNNING_LOW`: the app is running, and the device is running much lower on
    /// memory.
    public static let runningLow = Self(rawValue: 10)
    /// `TRIM_MEMORY_RUNNING_CRITICAL`: the app is running, and the device is about to stop
    /// background processes for memory.
    public static let runningCritical = Self(rawValue: 15)
    /// `TRIM_MEMORY_UI_HIDDEN`: the app's user interface is no longer visible.
    public static let uiHidden = Self(rawValue: 20)
    /// `TRIM_MEMORY_BACKGROUND`: the app is in the background, on the list of processes to stop.
    public static let background = Self(rawValue: 40)
    /// `TRIM_MEMORY_MODERATE`: the app is in the background, around the middle of that list.
    public static let moderate = Self(rawValue: 60)
    /// `TRIM_MEMORY_COMPLETE`: the app is in the background, among the first processes to stop.
    public static let complete = Self(rawValue: 80)

    /// Whether `left` asks for less than `right`.
    ///
    /// - Parameters:
    ///   - left: A level.
    ///   - right: Another level.
    public static func < (left: Self, right: Self) -> Bool {
        left.rawValue < right.rawValue
    }
}
