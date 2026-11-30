import LifecycleKinds
import LinkerSetsRuntime
import ServiceLifecycle
import UnixSignals

/// The process lifecycle's entry point: a service that tells every process listener the process
/// started, was asked to stop, and is exiting.
///
/// Add it to the executable's `ServiceGroup`; nothing names the listeners, which it finds through
/// their records:
///
/// ```swift
/// let group = ServiceGroup(configuration: ServiceGroupConfiguration(
///     services: [
///         .init(service: DistributedProcessLifecycle(), successTerminationBehavior: .gracefullyShutdownGroup),
///         .init(service: server),
///     ],
///     logger: logger
/// ))
/// try await group.run()
/// ```
///
/// ``run()`` traps `SIGTERM`, `SIGINT` and `SIGHUP`, or on Windows the console control events
/// (``StopRequest/ctrlC``, ``StopRequest/ctrlBreak``, ``StopRequest/ctrlClose`` and
/// ``StopRequest/ctrlShutdown``), or on WASI nothing, then creates every listener and tells each one the process
/// started. It then waits for the first request to stop: one of those signals or events, the
/// group's graceful shutdown, or cancellation. It tells every listener the request, then that the
/// process is exiting, and returns. Each event goes to every listener at once, and the next one
/// follows only after every listener has returned, so a stop request is complete once every
/// listener has finished handling it. The exit is the last event, heard every run, and always
/// after the stop request.
///
/// A listener module loaded with `dlopen` while the lifecycle runs joins at the next event: its
/// listeners are created before that event and hear it and the ones after, never the ones before.
/// Such a module must link the module declaring ``DistributedProcessDelegate`` dynamically, sharing
/// the program's copy: a module that links a copy of its own records that copy's protocol's
/// metatypes, which are never matched, so its listeners are never created. Before each event after
/// the start, the lifecycle reads only the images loaded since the last one, and none when nothing
/// was loaded.
///
/// Leave the three signals out of the group's `gracefulShutdownSignals`: the lifecycle traps them
/// itself to tell listeners which one arrived, and a group that trapped them too would race it to
/// the stop request, which could then read ``StopRequest/gracefulShutdown``. With
/// `successTerminationBehavior: .gracefullyShutdownGroup`, the group shuts its other services down
/// gracefully once the lifecycle returns.
///
/// On Windows, after `CTRL_CLOSE_EVENT` or `CTRL_SHUTDOWN_EVENT` Windows ends the process once its
/// console control handler returns, which the lifecycle's does only after every listener has heard
/// the exit, or when Windows' timeout runs out first. `CTRL_LOGOFF_EVENT` isn't a stop request: a
/// service hears it whenever any user logs off, and keeps running, so the lifecycle leaves it to
/// Windows' default handling. A process that loads user32.dll or gdi32.dll, itself or through a
/// library, doesn't hear `CTRL_SHUTDOWN_EVENT`: Windows takes it for an app with windows, whose
/// window procedure hears `WM_QUERYENDSESSION` instead, which the WindowsListeners module forwards.
///
/// WASI has no signals, so nothing outside the program asks it to stop, and the lifecycle traps
/// nothing there. Run the program's work as another service of the group, with
/// `successTerminationBehavior: .gracefullyShutdownGroup`: once the work returns, the group shuts
/// down gracefully, and listeners hear ``StopRequest/gracefulShutdown`` and then the exit. Without
/// a service that ends, the program ends once no task has work left, and listeners never hear the
/// stop request or the exit.
///
/// Run one lifecycle per process, and no other handler of those signals: a signal has one handler,
/// so two `UnixSignalsSequence`s trapping it (two lifecycles, or a lifecycle and a group's
/// `gracefulShutdownSignals`) don't both hear it. After the first stop request the lifecycle no
/// longer listens, and the signals stay trapped for the rest of the process, after ``run()``
/// returns too, on Linux as on Darwin, as do the console control events on Windows: a second
/// `SIGTERM`, `SIGINT` or Control-C while the group shuts its other services down does nothing. Bound that shutdown with the group's
/// `maximumGracefulShutdownDuration` rather than relying on a second signal to end the process.
public struct DistributedProcessLifecycle: Service {
    /// The LinkerSets kind of the listeners' records.
    let kind: LinkerSetKind
    /// The signals the lifecycle traps as stop requests.
    let stopSignals: [UnixSignal]
    /// Whether the lifecycle traps the console control events as stop requests, on Windows.
    let trapsConsoleControlEvents: Bool

    /// The lifecycle of every process listener in the program, whose records carry
    /// `LifecycleKind.processDelegate`, stopping on `SIGTERM`, `SIGINT` or `SIGHUP`, or on Windows
    /// on a console control event. On WASI it stops only on the group's graceful shutdown or
    /// cancellation.
    public init() {
        self.init(kind: LinkerSetKind(rawValue: LifecycleKind.processDelegate), stopSignals: [.sigterm, .sigint, .sighup], trapsConsoleControlEvents: true)
    }

    /// The lifecycle of the process listeners whose records carry `kind`, each record storing
    /// `any DistributedProcessDelegate.Type`, stopping on one of `stopSignals`, or on Windows on a
    /// console control event if `trapsConsoleControlEvents`.
    ///
    /// - Parameters:
    ///   - kind: The kind the listeners' records carry.
    ///   - stopSignals: The signals trapped as stop requests: `.sigterm`, `.sigint` or `.sighup`,
    ///     or none, to stop only on the group's graceful shutdown or cancellation.
    ///   - trapsConsoleControlEvents: Whether the console control events are stop requests, on
    ///     Windows; elsewhere it changes nothing.
    package init(kind: LinkerSetKind, stopSignals: [UnixSignal], trapsConsoleControlEvents: Bool = false) {
        self.kind = kind
        self.stopSignals = stopSignals
        self.trapsConsoleControlEvents = trapsConsoleControlEvents
    }

    /// The types of every process listener in the program: those whose records carry
    /// `LifecycleKind.processDelegate`, one of which ``run()`` creates for each.
    ///
    /// A test in the executable's test target, which links the same modules, can check that a
    /// module's listener is among them, and so that its module is linked. The order is the
    /// linker's, so compare with `contains` rather than against a whole list.
    ///
    /// - Complexity: O(*n*) in the program's LinkerSets records, read anew on every access.
    public static var listenerTypes: [any DistributedProcessDelegate.Type] {
        LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.processDelegate)).values
    }

    /// Tells every listener the process started, waits for a request to stop, tells every listener
    /// the request and then the exit, and returns once every listener has heard the exit.
    ///
    /// It never throws: a cancelled run is a stop request like any other, and listeners hear it as
    /// ``StopRequest/cancellation``.
    public func run() async {
        // Trapped before any listener hears the start, so a signal sent once a listener has
        // started is a stop request rather than the signal's default action, which ends the
        // process at once. The dispositions aren't restored when the run ends: UnixSignals has no
        // API for it, Dispatch keeps its own handler installed on Linux, and a default action
        // restored mid-shutdown would let a second signal end the process before the group's
        // other services have shut down.
        let signals = await UnixSignalsSequence(trapping: stopSignals)
        #if os(Windows)
        let consoleControl = trapsConsoleControlEvents ? ConsoleControlTrap() : nil
        let consoleRequests = consoleControl?.requests
        #else
        let consoleRequests: AsyncStream<StopRequest>? = nil
        #endif
        // Read in full once per run, a run being the process's whole life, and followed before each
        // later event, so a module loaded with dlopen since hears the events after it. Every
        // listener of an event is created before any hears it.
        let set = LinkerSet<any DistributedProcessDelegate.Type>(kind: kind)
        let started = await CreatedListeners(set)
        await started.listeners.tellEach { await $0.processDidStart() }
        let request = await Self.firstStopRequest(trapped: signals, consoleRequests: consoleRequests)
        // Awaited only when an image came or went: a suspension on every run lets other tasks run
        // between the stop request and its listeners, which on WASI's one thread lets a time
        // limit's timer cancel the run there.
        var stopping = started
        if let changes = stopping.changes(in: set) { stopping = await stopping.following(changes) }
        await stopping.listeners.tellEach { await $0.processDidReceiveStopRequest(request) }
        var exiting = stopping
        if let changes = exiting.changes(in: set) { exiting = await exiting.following(changes) }
        await exiting.listeners.tellEach { await $0.processWillExit() }
        #if os(Windows)
        // Only now: a handler call waiting for the exit lets Windows end the process once it returns.
        consoleControl?.finish()
        #endif
    }

    /// The first of a trapped signal, a console control event's request, the group's graceful
    /// shutdown and cancellation.
    private static func firstStopRequest(trapped signals: UnixSignalsSequence, consoleRequests: AsyncStream<StopRequest>?) async -> StopRequest {
        await withTaskGroup(of: StopRequest?.self) { group in
            group.addTask {
                for await signal in signals {
                    if let request = StopRequest(signal) { return request }
                }
                // No signal trapped, or the wait was cancelled: the other task's answer stands.
                return nil
            }
            if let consoleRequests {
                group.addTask {
                    for await request in consoleRequests { return request }
                    // The wait was cancelled: the other tasks' answer stands.
                    return nil
                }
            }
            group.addTask {
                do {
                    try await gracefulShutdown()
                    return .gracefulShutdown
                } catch {
                    return .cancellation
                }
            }
            for await case let request? in group {
                group.cancelAll()
                return request
            }
            // Not reached: the graceful shutdown task always answers. The compiler can't see that.
            return .cancellation
        }
    }
}

extension StopRequest {
    /// The stop request a trapped signal makes, or `nil` for a signal that isn't one.
    fileprivate init?(_ signal: UnixSignal) {
        switch signal {
        case .sigterm: self = .sigterm
        case .sigint: self = .sigint
        case .sighup: self = .sighup
        default: return nil
        }
    }
}

extension Array where Element == any DistributedProcessDelegate {
    /// Tells every listener one event at once, returning once every listener has returned.
    fileprivate func tellEach(_ event: @escaping @Sendable (any DistributedProcessDelegate) async -> Void) async {
        await withDiscardingTaskGroup { group in
            for listener in self {
                group.addTask { await event(listener) }
            }
        }
    }
}
