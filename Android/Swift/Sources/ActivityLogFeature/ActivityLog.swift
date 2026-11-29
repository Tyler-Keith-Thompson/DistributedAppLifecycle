/// What the feature module's listeners heard, one line per event, in the order they heard it.
///
/// The app's screen shows it, and its instrumented tests read it to check that each callback
/// reached a listener nobody registered.
@MainActor
public final class ActivityLog {
    /// The log the listeners write to.
    public static let shared = ActivityLog()

    /// Every line written so far, oldest first.
    public private(set) var entries: [String] = []

    private var listenersCreated = 0

    private init() {}

    /// Adds `entry` at the end.
    func append(_ entry: String) {
        entries.append(entry)
    }

    /// A number for a new activity listener, one more than the last one's, so the log tells each
    /// activity's listener apart.
    func nextListenerNumber() -> Int {
        listenersCreated += 1
        return listenersCreated
    }
}
