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
# Known equivalent mutants (they survive by design): none.

TESTS = ["WindowsListenersTests"]

S = "SessionListeners.swift"
R = "EndSessionReasons.swift"
D = "DistributedWindowsSessionDelegate.swift"

MUTANTS = [
    # The production kind, and listenerTypes reading another.
    Mutant("productionkind", S, "LifecycleKind.windowsSessionDelegate", "LifecycleKind.androidApplicationDelegate", nth=3),  # the init's; before it, two doc comments and listenerTypes
    Mutant("listenertypeskind", S, "LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.windowsSessionDelegate)).values", "LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate)).values"),
    # Listeners created again on every message, or never.
    Mutant("createsagain", S, "if case .created = state { return self }", "_ = state", mode="stmt"),
    Mutant("createsnone", S, "made.state = .created(LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: kind).values.map { $0.init() })", "_ = kind", mode="stmt"),
    # Listeners being created still reported uncreated (so a message pumped during an init() would
    # make a second set), or uncreated ones never reported so.
    Mutant("creatingnotmarked", S, "marked.state = .creating", "_ = marked", mode="stmt"),
    Mutant("uncreatedneverreported", S, "guard case .uncreated = state else { return false }", "guard case .creating = state else { return false }", mode="stmt"),
    # The should-continue rule: any listener's allowing is enough, the last answer wins, a refusal
    # skips the listeners after it, or the answer is always yes or always no.
    Mutant("anyallows", S, "listener.onQueryEndSession(reasons) && allowed", "listener.onQueryEndSession(reasons) || allowed"),
    Mutant("lastanswerwins", S, "listener.onQueryEndSession(reasons) && allowed", "listener.onQueryEndSession(reasons)"),
    Mutant("refusalskipsrest", S, "listener.onQueryEndSession(reasons) && allowed", "allowed && listener.onQueryEndSession(reasons)"),
    Mutant("alwaysallows", S, "return allowed", "return true", mode="stmt"),
    Mutant("startsrefused", S, "true", "false", nth=2),  # the initial answer; before it, isUncreated's and the doc comment's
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
