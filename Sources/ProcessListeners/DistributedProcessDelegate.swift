// Sendable, which refines SendableMetatype: the lifecycle tells every listener each event at once,
// from tasks of its own, and a record's accessor, which hands out the listener's type, is
// nonisolated.

/// A listener in a feature module that hears the process start, a request to stop, and exit.
///
/// ``DistributedProcessLifecycle`` creates one listener of each recorded conforming type with
/// `init()` when it starts running, and keeps it until it has told it about the exit. Every
/// listener's `init()` runs before any listener hears the start. The requirement is `async`, so a
/// listener isolated to the main actor (marked `@MainActor`, or in a module built with
/// `-default-isolation MainActor`) meets it with its own `init()`, and a listener may declare
/// `init() async`.
///
/// Each event is an `async` method with an empty default, so a listener implements only the ones
/// it needs. The lifecycle tells every listener an event at once and moves to the next event only
/// once every listener has returned, so a listener can finish its work (flush a buffer, close a
/// connection) before the process goes on. The order in which listeners hear an event is
/// unspecified.
public protocol DistributedProcessDelegate: Sendable {
    /// Creates the listener, once per run of the lifecycle.
    // Async so that an initializer isolated to an actor (the main actor's, under
    // `-default-isolation MainActor`) can witness it: a synchronous nonisolated requirement can't
    // be met by one.
    init() async

    /// Called once the lifecycle is running, before it waits for a request to stop.
    func processDidStart() async

    /// Called once, when the process is asked to stop.
    ///
    /// - Parameter request: What asked the process to stop.
    func processDidReceiveStopRequest(_ request: StopRequest) async

    /// Called once, after every listener has handled the stop request, as the lifecycle finishes.
    func processWillExit() async
}

extension DistributedProcessDelegate {
    /// Does nothing.
    public func processDidStart() async {}

    /// Does nothing.
    ///
    /// - Parameter request: What asked the process to stop.
    public func processDidReceiveStopRequest(_ request: StopRequest) async {}

    /// Does nothing.
    public func processWillExit() async {}
}
