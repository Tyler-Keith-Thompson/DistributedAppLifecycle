/// One Android activity, as the lifecycle callbacks name it to its listeners.
public struct Activity: Identifiable, Hashable, Sendable {
    /// The number the activity was given when it was created, which no other activity of the
    /// process has.
    public let id: Int64

    /// The activity's Java class, fully qualified (`com.example.app.MainActivity`).
    public let className: String

    /// An activity with the number `id`, of the Java class `className`.
    ///
    /// - Parameters:
    ///   - id: The number that tells the activity from the process's others.
    ///   - className: The activity's Java class, fully qualified.
    public init(id: Int64, className: String) {
        self.id = id
        self.className = className
    }
}
