# Planted bugs for ProcessListeners; run with `just mutate ProcessListeners`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/ProcessListeners/<file> (or `nth=` picks one), and mode="stmt" replaces whole statements
# rather than an expression. Every mutant must be caught; one that survives needs a test, or a note
# here saying why it is equivalent to the original.
#
# The production kind, the signals trapped and their stop requests are caught only by
# ProcessSignalTests, whose child process inherits the mutant's switch through its environment.
#
# ConsoleControl.swift is under `#if os(Windows)`, which no Mac or Linux build compiles, and so is
# the lifecycle's use of trapsConsoleControlEvents and of the console requests: their mutants would
# all survive, so they have none here. The Windows job's tests (`just windows`) cover them.
#
# A listener module loaded with dlopen joins the listeners (the added records in
# CreatedListeners.swift), but only LifecycleListenersDynamicTests opens one: the family here reads
# its own module's protocol's metatypes, which a separately linked fixture library would hold its own
# copy of, so its records would never match. Nor can any test unmap an image holding Swift records
# (dyld keeps it mapped, and on Linux the Swift runtime crashes once one is unmapped). So the lines
# adding a new image's listeners and dropping an unmapped image's have no mutants; they would survive
# every test. The mutants below pin that an event with nothing loaded since reads no record again.
#
# Known equivalent mutants (they survive by design): none.

TESTS = ["ProcessListenersTests"]

L = "DistributedProcessLifecycle.swift"
CL = "CreatedListeners.swift"

MUTANTS = [
    # The production lifecycle reads another kind, or traps fewer signals.
    Mutant("productionkind", L, "LifecycleKind.processDelegate", "LifecycleKind.appDelegate", nth=1),  # the first is in the doc comment
    # listenerTypes reads another kind.
    Mutant("listenertypeskind", L, "LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.processDelegate)).values", "LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.appDelegate)).values"),
    Mutant("productiondropssighup", L, "[.sigterm, .sigint, .sighup]", "[.sigterm, .sigint]"),
    # Nothing trapped, so a signal ends the process at once.
    Mutant("traps", L, "UnixSignalsSequence(trapping: stopSignals)", "UnixSignalsSequence(trapping: [])"),
    # An event reaches no listener.
    Mutant("dropsstart", L, "await started.listeners.tellEach { await $0.processDidStart() }", "_ = started", mode="stmt"),
    Mutant("dropsstop", L, "await stopping.listeners.tellEach { await $0.processDidReceiveStopRequest(request) }", "_ = request", mode="stmt"),
    Mutant("dropsexit", L, "await exiting.listeners.tellEach { await $0.processWillExit() }", "_ = exiting", mode="stmt"),
    # Exit before the stop request.
    Mutant("exitfirst", L, "await stopping.listeners.tellEach { await $0.processDidReceiveStopRequest(request) }", "await stopping.listeners.tellEach { await $0.processWillExit() }; await stopping.listeners.tellEach { await $0.processDidReceiveStopRequest(request) }", mode="stmt"),
    # The stop request or the exit creates every listener again, or following loads reads every
    # record again rather than only a new image's (a snapshot of another kind holds none).
    # Changes since another kind's snapshot hold every record of this kind as added.
    Mutant("stoprecreates", L, "stopping.changes(in: set)", "stopping.changes(in: set) ?? set.changes(since: LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: 0x7A7A_7A7A)).snapshot)"),
    Mutant("exitrecreates", L, "exiting.changes(in: set)", "exiting.changes(in: set) ?? set.changes(since: LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: 0x7A7A_7A7A)).snapshot)"),
    Mutant("followrereads", CL, "set.changes(since: snapshot)", "set.changes(since: LinkerSet<any DistributedProcessDelegate.Type>(kind: LinkerSetKind(rawValue: 0x7A7A_7A7A)).snapshot)"),
    # The wrong request for a graceful shutdown or a cancellation.
    # Each mutant applies to the text the ones before it left, so the catch's request is mutated
    # first, and the graceful shutdown's is then the first of the two returns of it.
    Mutant("cancellationreason", L, "return .cancellation", "return .gracefulShutdown", mode="stmt", nth=0),  # the second is the fallback
    Mutant("gracefulreason", L, "return .gracefulShutdown", "return .cancellation", mode="stmt", nth=0),
    # A signal's request mislabelled, or ignored.
    Mutant("sigtermreason", L, "self = .sigterm", "self = .gracefulShutdown", mode="stmt"),
    Mutant("sigintreason", L, "self = .sigint", "self = .gracefulShutdown", mode="stmt"),
    Mutant("sighupreason", L, "self = .sighup", "self = .gracefulShutdown", mode="stmt"),
    Mutant("ignoressignal", L, "if let request = StopRequest(signal) { return request }", "_ = signal", mode="stmt"),
    # An event's listeners told one after another, so a held listener holds up the rest; or not
    # awaited, so the next event starts before every listener has finished this one.
    Mutant("sequential", L, "group.addTask { await event(listener) }", "await event(listener)", mode="stmt"),
    Mutant("unawaited", L, "group.addTask { await event(listener) }", "Task { await event(listener) }", mode="stmt"),
]
