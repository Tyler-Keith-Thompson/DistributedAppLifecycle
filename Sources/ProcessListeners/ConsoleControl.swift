// The Windows console control events as stop requests. Only Windows has them; what the lifecycle
// does with a stop request is DistributedProcessLifecycle's, which every platform builds and tests.

#if os(Windows)
import Dispatch
import Synchronization
import WinSDK

/// One lifecycle's trap of the console control events, from its creation until ``finish()``: the
/// stop request of each event that arrives meanwhile.
final class ConsoleControlTrap: Sendable {
    /// The stop request of each event trapped, in the order they arrived.
    let requests: AsyncStream<StopRequest>
    private let id: Int

    /// Starts trapping, installing the process's console control handler the first time.
    init() {
        let (requests, continuation) = AsyncStream.makeStream(of: StopRequest.self)
        self.requests = requests
        self.id = consoleControl.withLock { state in
            if !state.isHandlerInstalled {
                // Installed once and never removed, as the signals stay trapped on Linux: a second
                // Control-C while the group shuts its other services down does nothing, rather than
                // ending the process before they have. A failure leaves Windows' default handling,
                // which ends the process, and the lifecycle still stops on the group's graceful
                // shutdown or cancellation; no caller could do more with an error.
                // The literals: the handler's C type returns WindowsBool, which a Bool doesn't convert to.
                _ = SetConsoleCtrlHandler({ event in ConsoleControlTrap.handle(event) ? true : false }, true)
                state.isHandlerInstalled = true
            }
            let id = state.nextID
            state.nextID += 1
            state.traps[id] = ConsoleControlState.Trap(continuation: continuation)
            return id
        }
    }

    /// Stops trapping, letting every handler call that waits for this lifecycle's exit return.
    ///
    /// The lifecycle calls it once every listener has heard the exit.
    func finish() {
        let trap = consoleControl.withLock { $0.traps.removeValue(forKey: id) }
        trap?.continuation.finish()
        for waiter in trap?.exitWaiters ?? [] { waiter.signal() }
    }

    /// What the console control handler does with `event`: hands its stop request to every trap,
    /// and for an event after which Windows ends the process, returns only once each of those
    /// lifecycles has told its listeners the exit.
    ///
    /// - Parameter event: The event, `CTRL_C_EVENT` or another.
    /// - Returns: Whether the event was handled: `false` for `CTRL_LOGOFF_EVENT` and any other the
    ///   lifecycle leaves to Windows' default handling.
    static func handle(_ event: DWORD) -> Bool {
        guard let request = StopRequest(consoleControlEvent: event) else { return false }
        let waiters = consoleControl.withLock { state in
            var waiters: [DispatchSemaphore] = []
            for id in state.traps.keys {
                state.traps[id]?.continuation.yield(request)
                if request.endsTheProcess {
                    let waiter = DispatchSemaphore(value: 0)
                    state.traps[id]?.exitWaiters.append(waiter)
                    waiters.append(waiter)
                }
            }
            return waiters
        }
        // On the thread Windows started for the handler, which it ends the process after: holding
        // it keeps the process alive while the listeners finish, up to Windows' timeout.
        for waiter in waiters { waiter.wait() }
        return true
    }
}

/// The console control handler's state, for every lifecycle in the process.
private struct ConsoleControlState {
    /// One lifecycle's trap.
    struct Trap {
        let continuation: AsyncStream<StopRequest>.Continuation
        /// One for each handler call waiting for the lifecycle's exit.
        var exitWaiters: [DispatchSemaphore] = []
    }

    var isHandlerInstalled = false
    var nextID = 0
    var traps: [Int: Trap] = [:]
}

// A global, because Windows calls the handler as a C function, on a thread of its own, with no
// Swift instance to hold. Behind a Mutex rather than in an actor: the handler is synchronous, and
// must hand the event over and wait for the exit with no task to await in.
private let consoleControl = Mutex(ConsoleControlState())

extension StopRequest {
    /// The stop request a console control event makes, or `nil` for one that isn't one.
    ///
    /// `CTRL_LOGOFF_EVENT` isn't: a service hears it whenever any user logs off, and keeps running.
    fileprivate init?(consoleControlEvent event: DWORD) {
        switch event {
        case DWORD(CTRL_C_EVENT): self = .ctrlC
        case DWORD(CTRL_BREAK_EVENT): self = .ctrlBreak
        case DWORD(CTRL_CLOSE_EVENT): self = .ctrlClose
        case DWORD(CTRL_SHUTDOWN_EVENT): self = .ctrlShutdown
        default: return nil
        }
    }

    /// Whether Windows ends the process once the handler returns.
    fileprivate var endsTheProcess: Bool {
        self == .ctrlClose || self == .ctrlShutdown
    }
}
#endif
