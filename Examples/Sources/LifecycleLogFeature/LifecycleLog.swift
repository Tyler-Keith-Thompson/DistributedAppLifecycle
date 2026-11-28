import Observation

/// The lifecycle events this module's listeners received, in the order they arrived.
// A class rather than a value: the listeners write it and the screen observes it, so both need the
// same instance. Isolated to the main actor, where every lifecycle event arrives and every view
// reads, so it needs no lock.
@MainActor
@Observable
package final class LifecycleLog {
    /// Every event recorded so far, oldest first.
    package private(set) var events: [LifecycleEvent] = []

    /// An empty log.
    package init() {}

    /// Appends the event that arrived through `method` at `listener`.
    ///
    /// - Parameters:
    ///   - method: The name of the delegate method, as `#function` spells it.
    ///   - listener: The listener that received it.
    package func record(_ method: String, from listener: LifecycleEvent.Listener) {
        events.append(LifecycleEvent(id: events.count, listener: listener, method: method))
    }
}
