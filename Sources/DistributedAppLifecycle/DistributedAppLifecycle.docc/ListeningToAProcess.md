# Listening to a process

Hear a server or command-line process start, get asked to stop, and exit, from any module.

## Overview

An executable on Linux, Windows or WASI has no delegate the system calls. Instead, the executable
runs one entry point, ``/ProcessListeners/DistributedProcessLifecycle``, a swift-service-lifecycle
`Service`. It finds every process listener in the program through LinkerSets and tells each of
them every event, so a module adds process behaviour by writing a listener, as an app's feature
module does.

Process listeners live in their own module, `ProcessListeners`, which `import
DistributedAppLifecycle` leaves out. Add its product to the executable and to each module that
listens:

```swift
.target(name: "Metrics", dependencies: [
    .product(name: "ProcessListeners", package: "DistributedAppLifecycle"),
]),
```

### Write a listener

Mark a struct, an actor or a final class with `@DistributedProcessDelegate`, and implement the
events it needs. Each is an `async` method with an empty default:

```swift
import ProcessListeners

@DistributedProcessDelegate
actor MetricsLifecycle {
    private var exporter = MetricsExporter()

    func processDidStart() async {
        await exporter.connect()
    }

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        await exporter.flush()
    }

    func processWillExit() async {
        await exporter.close()
    }
}
```

A listener is `Sendable`, because it hears each event from a task of the lifecycle's own. The
lifecycle creates one listener of each marked type with `init()` when it starts running, and keeps
it for that run. Every listener's `init()` runs before any listener hears the start. The lifecycle
awaits each one, so a listener's `init()` may be `async`, or isolated to the main actor in a
listener marked `@MainActor`.

In a module built with `-default-isolation MainActor`, a listener isn't isolated to the main actor
the way the module's other types are. The compiler infers a type that conforms to a `Sendable`
protocol nonisolated there, so an unmarked listener is nonisolated, and a `static var` in it fails
to compile as shared mutable state. Mark the listener `@MainActor` to keep it on the main actor.

The macro refuses an enum, a protocol or a class that isn't `final`, a type that declares
initializers but no `init()` (a failable or throwing one doesn't count), a generic type, and a
type declared inside a function.

### Run the lifecycle

Add the lifecycle to the executable's `ServiceGroup`, beside its other services. The executable
never names a listener:

```swift
import Logging
import ProcessListeners
import ServiceLifecycle

@main
struct Server {
    static func main() async throws {
        let logger = Logger(label: "Server")
        let group = ServiceGroup(configuration: ServiceGroupConfiguration(
            services: [
                .init(service: DistributedProcessLifecycle(), successTerminationBehavior: .gracefullyShutdownGroup),
                .init(service: HTTPServer()),
            ],
            logger: logger
        ))
        try await group.run()
    }
}
```

The lifecycle traps `SIGTERM`, `SIGINT` and `SIGHUP` itself (on Windows, the console control
events), so leave them out of the group's `gracefulShutdownSignals`. If the group trapped them too, both would hear the signal, and the
lifecycle could see the group's graceful shutdown first and report that instead of the signal.
`successTerminationBehavior: .gracefullyShutdownGroup` shuts the group's other services down
gracefully once the lifecycle has finished.

### One lifecycle per process

Run one lifecycle in a process. A signal has one handler, so two lifecycles, or a lifecycle and
anything else that traps the same signals, don't both hear it, and one of them waits for a signal
that never reaches it.

The lifecycle hears only the first stop request. The three signals then stay trapped for the rest
of the process, after `run()` returns too, on Linux as on Darwin: a second Control-C or `SIGTERM`
while the group shuts its other services down does nothing. Bound that shutdown with the group's
`maximumGracefulShutdownDuration`, which cancels the services still running once it passes,
rather than counting on a second signal to end the process; `SIGKILL` always ends it.

### What listeners hear

Each run of the lifecycle sends three events, in this order:

1. ``/ProcessListeners/DistributedProcessDelegate/processDidStart()``, once the signals are trapped.
   A signal sent from then on is a stop request, not the end of the process.
2. ``/ProcessListeners/DistributedProcessDelegate/processDidReceiveStopRequest(_:)``, with the first
   ``/ProcessListeners/StopRequest`` to arrive: `.sigterm`, `.sigint` or `.sighup` for a signal,
   `.ctrlC`, `.ctrlBreak`, `.ctrlClose` or `.ctrlShutdown` for a console control event on Windows,
   `.gracefulShutdown` when the group shuts down for another reason (another service finished, or
   the group was told to), and `.cancellation` when the task running the lifecycle is cancelled.
3. ``/ProcessListeners/DistributedProcessDelegate/processWillExit()``, after every listener has
   handled the stop request. It is the last event, and the lifecycle's `run()` returns once every
   listener has heard it.

The lifecycle tells every listener an event at once and moves on only after every listener has
returned from it. So a graceful shutdown is complete once every listener has finished its work,
however long each one takes. The order in which listeners hear one event is unspecified.

### Windows

Windows has no signals. There the lifecycle installs a console control handler before any listener
hears the start, and these events are stop requests:

| Event | Stop request | When |
|---|---|---|
| `CTRL_C_EVENT` | ``/ProcessListeners/StopRequest/ctrlC`` | Control-C in the console |
| `CTRL_BREAK_EVENT` | ``/ProcessListeners/StopRequest/ctrlBreak`` | Control-Break, or `GenerateConsoleCtrlEvent` sent to the process's group |
| `CTRL_CLOSE_EVENT` | ``/ProcessListeners/StopRequest/ctrlClose`` | The console is closing |
| `CTRL_SHUTDOWN_EVENT` | ``/ProcessListeners/StopRequest/ctrlShutdown`` | The system is shutting down |

Windows ends the process once the handler returns from `CTRL_CLOSE_EVENT` or
`CTRL_SHUTDOWN_EVENT`. The lifecycle's handler returns only after every listener has heard the exit,
so listeners get to finish, up to Windows' timeout (5 seconds unless the system says otherwise).

`CTRL_LOGOFF_EVENT` isn't a stop request. A service hears it whenever any user logs off, and keeps
running, so the lifecycle leaves it to Windows' default handling. A process that loads user32.dll or
gdi32.dll, itself or through a library, hears neither logoff nor shutdown on the console: Windows
takes it for an app with windows, and its window procedure hears `WM_QUERYENDSESSION` instead.
<doc:ListeningToAWindowsSession> says how listeners hear that.

As with the signals, the handler stays installed after the first stop request, so a second
Control-C while the group shuts down does nothing.

### WASI

WASI has neither signals nor console control events, so nothing outside the program asks it to
stop, and the lifecycle traps nothing there. A WASI program runs its work and ends. Run that work as
a service of the group beside the lifecycle, and give both
`successTerminationBehavior: .gracefullyShutdownGroup`:

```swift
let group = ServiceGroup(configuration: ServiceGroupConfiguration(
    services: [
        .init(service: DistributedProcessLifecycle(), successTerminationBehavior: .gracefullyShutdownGroup),
        .init(service: Work(), successTerminationBehavior: .gracefullyShutdownGroup),
    ],
    logger: logger
))
try await group.run()
```

Listeners hear the start, then ``/ProcessListeners/StopRequest/gracefulShutdown`` once the work's
`run()` returns, or ``/ProcessListeners/StopRequest/cancellation`` if the lifecycle's task is
cancelled, then the exit. The group's `run()` returns after every listener has heard the exit, and
the program ends.

Without a service that ends, a WASI program ends once every task is waiting and none has work left,
so its listeners hear the start but never the stop request or the exit.

### Linking

The listener's record is in the object file that declares it, and the executable never refers to
it, so the module must be linked whole. <doc:LinkingListenerModules> says how, for each build
system.
