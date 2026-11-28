# Planted bugs for LifecycleListeners; run with `just mutate LifecycleListeners`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/LifecycleListeners/<file> (or `nth=` picks one), and mode="stmt" replaces whole statements
# rather than an expression. Every mutant must be caught; one that survives needs a test, or a note
# here saying why it is equivalent to the original.
#
# The mutants in DistributedApplicationDelegate.swift and the forwarding files sit under `#if canImport(UIKit)`, so only the
# simulator half of LifecycleListenersTests can catch them.
#
# Known equivalent mutants (they survive by design): none.

TESTS = ["LifecycleListenersTests"]

F = "ListenerFamily.swift"
D = "DistributedApplicationDelegate.swift"
L = "ApplicationLaunchForwarding.swift"
N = "ApplicationStateForwarding.swift"

MUTANTS = [
    # Every read creates the listeners again.
    Mutant("nocachelookup", F, "if let created = createdListeners[key] as? [Listener] { return created }", "_ = key", mode="stmt"),
    Mutant("nocachestore", F, "createdListeners[key] = created", "_ = created", mode="stmt"),
    # Families of different kinds share one entry.
    Mutant("keyignoreskind", F, "kind.rawValue", "0"),
    # A kind's records read as another type share the entry of those read as they are.
    Mutant("keyignoresmetatype", F, "ObjectIdentifier(metatype)", "ObjectIdentifier(Never.self)"),
    # Families of one kind and record type but different listener types share one entry.
    Mutant("keyignoreslistener", F, "ObjectIdentifier(Listener.self)", "ObjectIdentifier(Never.self)"),
    # One recorded type gets no listener.
    Mutant(
        "dropsalistener", F,
        "LinkerSet<Metatype>(kind: kind).values.map(create)",
        "Array(LinkerSet<Metatype>(kind: kind).values.dropFirst().map(create))",
    ),
    Mutant("storesanotherkind", F, "self.kind = kind", "self.kind = LinkerSetKind(rawValue: kind.rawValue ^ 1)", mode="stmt"),
    # The program's application delegates read from another family's kind.
    Mutant("applicationdelegateskind", D, "LinkerSetKind(rawValue: LifecycleKind.appDelegate)", "LinkerSetKind(rawValue: LifecycleKind.sceneDelegate)"),
    # A family of application delegates ignores the kind it was given.
    Mutant(
        "applicationdelegatesofkind", D,
        "self.init(kind: kind, reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        "self.init(kind: LinkerSetKind(rawValue: LifecycleKind.appDelegate), reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        mode="stmt",
    ),
    # The remaining listeners skipped once one answers false. `!= false` keeps the call's text apart
    # from the unimplemented mutant's, which would otherwise find it twice.
    Mutant(
        "willfinishshortcircuits", L,
        "listeners.map { $0.application?(application, willFinishLaunchingWithOptions: launchOptions) ?? true }",
        "[listeners.allSatisfy { $0.application?(application, willFinishLaunchingWithOptions: launchOptions) != false }]",
    ),
    Mutant(
        "didfinishshortcircuits", L,
        "listeners.map { $0.application?(application, didFinishLaunchingWithOptions: launchOptions) ?? true }",
        "[listeners.allSatisfy { $0.application?(application, didFinishLaunchingWithOptions: launchOptions) != false }]",
    ),
    # A listener that doesn't implement the method counts as refusing.
    Mutant("willfinishunimplemented", L, "$0.application?(application, willFinishLaunchingWithOptions: launchOptions) ?? true", "$0.application?(application, willFinishLaunchingWithOptions: launchOptions) ?? false"),
    Mutant("didfinishunimplemented", L, "$0.application?(application, didFinishLaunchingWithOptions: launchOptions) ?? true", "$0.application?(application, didFinishLaunchingWithOptions: launchOptions) ?? false"),
    # The listeners' answers ignored, the app's ignored, or "handled" (any answer true) instead of
    # "should continue". Both methods combine with the same text: nth 0 is will-finish's.
    Mutant("willfinishignoreslisteners", L, "listenerAnswers.allSatisfy { $0 } && appAnswer", "appAnswer", nth=0),
    Mutant("didfinishignoreslisteners", L, "listenerAnswers.allSatisfy { $0 } && appAnswer", "appAnswer", nth=1),
    Mutant("willfinishignoresapp", L, "listenerAnswers.allSatisfy { $0 } && appAnswer", "listenerAnswers.allSatisfy { $0 }", nth=0),
    Mutant("didfinishignoresapp", L, "listenerAnswers.allSatisfy { $0 } && appAnswer", "listenerAnswers.allSatisfy { $0 }", nth=1),
    Mutant("willfinishany", L, "listenerAnswers.allSatisfy { $0 } && appAnswer", "listenerAnswers.contains(true) || appAnswer", nth=0),
    Mutant("didfinishany", L, "listenerAnswers.allSatisfy { $0 } && appAnswer", "listenerAnswers.contains(true) || appAnswer", nth=1),
    # Each notice's forwarding dropped.
    Mutant("dropsdidbecomeactive", N, "for listener in listeners { listener.applicationDidBecomeActive?(application) }", "_ = application", mode="stmt"),
    Mutant("dropswillresignactive", N, "for listener in listeners { listener.applicationWillResignActive?(application) }", "_ = application", mode="stmt"),
    Mutant("dropsdidenterbackground", N, "for listener in listeners { listener.applicationDidEnterBackground?(application) }", "_ = application", mode="stmt"),
    Mutant("dropswillenterforeground", N, "for listener in listeners { listener.applicationWillEnterForeground?(application) }", "_ = application", mode="stmt"),
    Mutant("dropswillterminate", N, "for listener in listeners { listener.applicationWillTerminate?(application) }", "_ = application", mode="stmt"),
    Mutant("dropsdidreceivememorywarning", N, "for listener in listeners { listener.applicationDidReceiveMemoryWarning?(application) }", "_ = application", mode="stmt"),
    Mutant("dropssignificanttimechange", N, "for listener in listeners { listener.applicationSignificantTimeChange?(application) }", "_ = application", mode="stmt"),
    Mutant("dropsprotecteddatawillbecomeunavailable", N, "for listener in listeners { listener.applicationProtectedDataWillBecomeUnavailable?(application) }", "_ = application", mode="stmt"),
    Mutant("dropsprotecteddatadidbecomeavailable", N, "for listener in listeners { listener.applicationProtectedDataDidBecomeAvailable?(application) }", "_ = application", mode="stmt"),
    Mutant("dropsdiddiscardscenesessions", N, "for listener in listeners { listener.application?(application, didDiscardSceneSessions: sceneSessions) }", "_ = sceneSessions", mode="stmt"),
    # A notice sent to the listeners as another.
    Mutant("activeasresign", N, "listener.applicationDidBecomeActive?(application)", "listener.applicationWillResignActive?(application)"),
    Mutant("backgroundasforeground", N, "listener.applicationDidEnterBackground?(application)", "listener.applicationWillEnterForeground?(application)"),
]
