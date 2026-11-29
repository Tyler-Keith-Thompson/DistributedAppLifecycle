/// The values one listener saves in an activity's saved instance state, by key.
///
/// Android saves an activity's state in a `Bundle` before it may destroy the activity, and hands
/// the `Bundle` back to the activity that replaces it. A listener writes its own keys here in
/// ``DistributedActivityDelegate/onActivitySaveInstanceState(_:outState:)`` and gets the same keys
/// back in ``DistributedActivityDelegate/onActivityCreated(_:savedInstanceState:)``. Each listener
/// has keys of its own: another listener's never show up, so two listeners can use the same key.
///
/// A value is one of the four kinds a `Bundle` stores with `putString`, `putLong`, `putDouble`
/// and `putBoolean`.
public struct InstanceState: Hashable, Sendable {
    /// A value saved under a key.
    public enum Value: Hashable, Sendable {
        /// A string, saved with `Bundle.putString`.
        case string(String)
        /// A 64-bit integer, saved with `Bundle.putLong`.
        case long(Int64)
        /// A double, saved with `Bundle.putDouble`.
        case double(Double)
        /// A Boolean, saved with `Bundle.putBoolean`.
        case boolean(Bool)
    }

    private var values: [String: Value]

    /// A state with no keys.
    public init() {
        values = [:]
    }

    /// The value saved under `key`, or `nil` when there is none. Setting `nil` removes the key.
    ///
    /// - Parameter key: The key.
    /// - Complexity: O(1) on average.
    public subscript(key: String) -> Value? {
        get { values[key] }
        set { values[key] = newValue }
    }

    /// Every key that has a value, sorted.
    ///
    /// - Complexity: O(*n* log *n*) in the keys.
    public var keys: [String] {
        values.keys.sorted()
    }

    /// Whether no key has a value.
    public var isEmpty: Bool {
        values.isEmpty
    }
}
