/// One lifecycle event a listener in this module received.
package struct LifecycleEvent: Hashable, Sendable, Identifiable {
    /// The listener of this module that receives an event.
    package enum Listener: Hashable, Sendable {
        /// The application delegate listener, `ApplicationLifecycleListener`.
        case application
        /// A scene's delegate listener, `SceneLifecycleListener`.
        case scene
    }

    /// The event's position in its log, from 0.
    package let id: Int
    /// The listener that received the event.
    package let listener: Listener
    /// The name of the delegate method the event arrived through, such as
    /// `applicationDidBecomeActive(_:)`.
    package let method: String

    /// An event at position `id` of its log.
    ///
    /// - Parameters:
    ///   - id: The event's position in its log, from 0.
    ///   - listener: The listener that received the event.
    ///   - method: The name of the delegate method the event arrived through.
    package init(id: Int, listener: Listener, method: String) {
        self.id = id
        self.listener = listener
        self.method = method
    }
}
