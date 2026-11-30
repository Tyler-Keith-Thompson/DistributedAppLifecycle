# Planted bugs for WindowsListeners; run with `just mutate WindowsListeners`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/WindowsListeners/<file> (or `nth=` picks one), and mode="stmt" replaces whole statements
# rather than an expression. Every mutant must be caught; one that survives needs a test, or a note
# here saying why it is equivalent to the original.
#
# WindowProcedure.swift is under `#if os(Windows)`, which no Mac or Linux build compiles: its mutants
# would all survive, so it has none here. The Windows job's tests (`just windows`) cover it.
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

TESTS = ["WindowsListenersTests"]

S = "SessionListeners.swift"
CL = "CreatedListeners.swift"
R = "EndSessionReasons.swift"
D = "DistributedWindowsSessionDelegate.swift"

MUTANTS = [
    # The production kind, and listenerTypes reading another.
    Mutant("productionkind", S, "LifecycleKind.windowsSessionDelegate", "LifecycleKind.androidApplicationDelegate", nth=3),  # the init's; before it, two doc comments and listenerTypes
    Mutant("listenertypeskind", S, "LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.windowsSessionDelegate)).values", "LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate)).values"),
    # Listeners created again on every message, or never, or following loads reads every record
    # again, as new to a snapshot of another kind.
    Mutant("createsagain", S, "createdListeners.map { created in created.followingLoads(of: set) { $0.init() } ?? created }", "Optional<CreatedListeners<any DistributedWindowsSessionDelegate.Type, any DistributedWindowsSessionDelegate>>.none"),
    Mutant("createsnone", S, "made.state = .created(listeners)", "_ = listeners", mode="stmt"),
    Mutant("followrereads", CL, "set.changes(since: snapshot)", "set.changes(since: LinkerSet<Metatype>(kind: LinkerSetKind(rawValue: 0x7A7A_7A7A)).snapshot)"),
    # Listeners being created not marked so (so a message pumped during an init() would make a
    # second set), created ones reported as being created, or marking them drops those created.
    Mutant("creatingnotmarked", S, "marked.state = .creating(createdListeners)", "_ = marked", mode="stmt"),
    Mutant("creatingneverreported", S, "guard case .creating = state else { return false }", "guard case .created = state else { return false }", mode="stmt"),
    Mutant("creatingdropslisteners", S, ".creating(createdListeners)", ".creating(nil)"),
    # The should-continue rule: any listener's allowing is enough, the last answer wins, a refusal
    # skips the listeners after it, or the answer is always yes or always no.
    Mutant("anyallows", S, "listener.onQueryEndSession(reasons) && allowed", "listener.onQueryEndSession(reasons) || allowed"),
    Mutant("lastanswerwins", S, "listener.onQueryEndSession(reasons) && allowed", "listener.onQueryEndSession(reasons)"),
    Mutant("refusalskipsrest", S, "listener.onQueryEndSession(reasons) && allowed", "allowed && listener.onQueryEndSession(reasons)"),
    Mutant("alwaysallows", S, "return allowed", "return true", mode="stmt"),
    Mutant("startsrefused", S, "true", "false", nth=2),  # the initial answer; before it, isCreating's and the doc comment's
    # The query or the end reaches no listener, or with the wrong values.
    Mutant("queryreasonsdropped", S, "listener.onQueryEndSession(reasons)", "listener.onQueryEndSession([])", nth=3),  # the original; the three before are the rule's mutants
    Mutant("endsnone", S, "for listener in listeners { listener.onEndSession(ending, reasons: reasons) }", "_ = ending", mode="stmt"),
    Mutant("endingflipped", S, "listener.onEndSession(ending, reasons: reasons)", "listener.onEndSession(!ending, reasons: reasons)"),
    Mutant("endreasonsdropped", S, "listener.onEndSession(ending, reasons: reasons)", "listener.onEndSession(ending, reasons: [])"),
    # A flag's value off.
    Mutant("closeappvalue", R, "Self(rawValue: 0x0000_0001)", "Self(rawValue: 0x0000_0002)"),
    Mutant("criticalvalue", R, "Self(rawValue: 0x4000_0000)", "Self(rawValue: 0x2000_0000)"),
    Mutant("logoffvalue", R, "Self(rawValue: 0x8000_0000)", "Self(rawValue: 0x4000_0000)"),
    Mutant("rawvalueignored", R, "self.rawValue = rawValue", "self.rawValue = 0", mode="stmt"),
    # The defaults: a listener that implements nothing refuses.
    Mutant("defaultrefuses", D, "true", "false", nth=2),  # the default's body; the first two are in doc comments
]
