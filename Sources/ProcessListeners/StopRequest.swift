/// What asked the process to stop, as a process listener hears it.
public enum StopRequest: Hashable, Sendable {
    /// The termination signal, `SIGTERM`: what a service manager or `kill` sends by default.
    case sigterm
    /// The interrupt signal, `SIGINT`: Control-C in the terminal.
    case sigint
    /// The hang-up signal, `SIGHUP`: the controlling terminal closed.
    case sighup
    /// The service group's graceful shutdown, for a reason the lifecycle doesn't see: another
    /// service finished, or the group was told to shut down.
    case gracefulShutdown
    /// The task running the lifecycle was cancelled.
    case cancellation
}
