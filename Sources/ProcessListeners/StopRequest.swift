/// What asked the process to stop, as a process listener hears it.
///
/// Linux and Darwin stop on the signals, Windows on the console control events; the service
/// group's graceful shutdown and cancellation stop either. WASI has neither signals nor console
/// control events, so a program there stops on the group's graceful shutdown or cancellation alone.
public enum StopRequest: Hashable, Sendable {
    /// The termination signal, `SIGTERM`: what a service manager or `kill` sends by default.
    case sigterm
    /// The interrupt signal, `SIGINT`: Control-C in the terminal.
    case sigint
    /// The hang-up signal, `SIGHUP`: the controlling terminal closed.
    case sighup
    /// Windows' `CTRL_C_EVENT`: Control-C in the console.
    case ctrlC
    /// Windows' `CTRL_BREAK_EVENT`: Control-Break in the console, or `GenerateConsoleCtrlEvent`
    /// sent to the process's group.
    case ctrlBreak
    /// Windows' `CTRL_CLOSE_EVENT`: the console is closing.
    ///
    /// Windows ends the process once the lifecycle has told every listener the exit, or when its
    /// timeout (5 seconds unless the system says otherwise) runs out, whichever comes first.
    case ctrlClose
    /// Windows' `CTRL_SHUTDOWN_EVENT`: the system is shutting down.
    ///
    /// Only a process that loads neither user32.dll nor gdi32.dll hears it; Windows takes one that
    /// does for an app with windows, which hears `WM_QUERYENDSESSION` instead. Windows ends the
    /// process as it does after ``ctrlClose``.
    case ctrlShutdown
    /// The service group's graceful shutdown, for a reason the lifecycle doesn't see: another
    /// service finished, or the group was told to shut down.
    case gracefulShutdown
    /// The task running the lifecycle was cancelled.
    case cancellation
}
