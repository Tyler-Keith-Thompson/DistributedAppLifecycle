# Planted bugs for AndroidListeners; run with `just mutate AndroidListeners`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/AndroidListeners/<file> (or `nth=` picks one), and mode="stmt" replaces whole statements
# rather than an expression. Every mutant must be caught; one that survives needs a test, or a note
# here saying why it is equivalent to the original.
#
# AndroidBridge.swift is under `#if os(Android)`, which no Mac or Linux build compiles: its mutants
# would all survive, so it has none here. The Android app's instrumented tests (`just android-test`)
# cover it.
#
# Known equivalent mutants (they survive by design): none.

TESTS = ["AndroidListenersTests"]

A = "ActivityListeners.swift"
P = "ApplicationListeners.swift"
S = "InstanceState.swift"
T = "TrimMemoryLevel.swift"

MUTANTS = [
    # The production kinds.
    Mutant("activitykind", A, "LifecycleKind.activityDelegate", "LifecycleKind.androidApplicationDelegate", nth=3),  # the init's; before it, two doc comments and listenerTypes
    Mutant("applicationkind", P, "LifecycleKind.androidApplicationDelegate", "LifecycleKind.activityDelegate", nth=3),  # the init's; before it, two doc comments and listenerTypes
    # listenerTypes reads another kind.
    Mutant("activitylistenertypeskind", A, "LinkerSet<any DistributedActivityDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.activityDelegate)).values", "LinkerSet<any DistributedActivityDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate)).values"),
    Mutant("applicationlistenertypeskind", P, "LinkerSet<any DistributedAndroidApplicationDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate)).values", "LinkerSet<any DistributedAndroidApplicationDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.activityDelegate)).values"),
    # An activity's listeners never created, shared with another activity's, or never released.
    Mutant("createsnone", A, "activities[activity.id] = types.map { $0.init() }", "_ = activity", mode="stmt"),
    Mutant("sharedlisteners", A, "activities[activity.id] = types.map { $0.init() }", "activities[0] = types.map { $0.init() }", mode="stmt"),
    Mutant("neverreleased", A, "activities[activity.id] = nil", "_ = activity", mode="stmt"),
    Mutant("releasesall", A, "activities[activity.id] = nil", "activities = [:]", mode="stmt"),
    # An event reaches no listener.
    Mutant("dropscreated", A, "listener.onActivityCreated(activity, savedInstanceState: savedInstanceState?.saved(by: type(of: listener)))", "_ = listener", mode="stmt"),
    Mutant("dropsstarted", A, "for listener in listeners(of: activity) { listener.onActivityStarted(activity) }", "_ = activity", mode="stmt"),
    Mutant("dropsresumed", A, "for listener in listeners(of: activity) { listener.onActivityResumed(activity) }", "_ = activity", mode="stmt"),
    Mutant("dropspaused", A, "for listener in listeners(of: activity) { listener.onActivityPaused(activity) }", "_ = activity", mode="stmt"),
    Mutant("dropsstopped", A, "for listener in listeners(of: activity) { listener.onActivityStopped(activity) }", "_ = activity", mode="stmt"),
    Mutant("dropsdestroyed", A, "for listener in listeners(of: activity) { listener.onActivityDestroyed(activity) }", "_ = activity", mode="stmt"),
    # The wrong callback for an event.
    Mutant("pausedisstopped", A, "for listener in listeners(of: activity) { listener.onActivityPaused(activity) }", "for listener in listeners(of: activity) { listener.onActivityStopped(activity) }", mode="stmt"),
    # Saved state: a listener's keys dropped, not namespaced, or handed back whole or not at all.
    Mutant("savesnothing", A, "bundle.insert(own, savedBy: type(of: listener))", "_ = own", mode="stmt"),
    Mutant("restoresall", A, "savedInstanceState?.saved(by: type(of: listener))", "savedInstanceState"),
    Mutant("restoresnil", A, "savedInstanceState?.saved(by: type(of: listener))", "nil"),
    Mutant("sharedprefix", A, 'ActivityListeners.bundleKeyPrefix + (_mangledTypeName(listenerType) ?? String(reflecting: listenerType)) + "/"', "ActivityListeners.bundleKeyPrefix"),
    Mutant("keepsprefix", A, "own[String(key.dropFirst(prefix.count))] = self[key]", "own[key] = self[key]", mode="stmt"),
    Mutant("bundleprefix", A, '"DistributedAppLifecycle/"', '""'),
    # Application listeners created again on every create, or never; an event dropped.
    Mutant("createsagain", P, "guard listeners == nil else { return }", "_ = listeners", mode="stmt"),
    Mutant("appcreatesnone", P, "listeners = LinkerSet<any DistributedAndroidApplicationDelegate.Type>(kind: kind).values.map { $0.init() }", "_ = kind", mode="stmt"),
    Mutant("dropsoncreate", P, "for listener in listeners ?? [] { listener.onCreate() }", "_ = listeners", mode="stmt"),
    Mutant("dropstrim", P, "for listener in listeners ?? [] { listener.onTrimMemory(level) }", "_ = level", mode="stmt"),
    Mutant("dropslowmemory", P, "for listener in listeners ?? [] { listener.onLowMemory() }", "_ = listeners", mode="stmt"),
    Mutant("dropsconfiguration", P, "for listener in listeners ?? [] { listener.onConfigurationChanged(newConfig) }", "_ = newConfig", mode="stmt"),
    # InstanceState: setting does nothing, keys unsorted, empty when it isn't.
    Mutant("setignored", S, "values[key] = newValue", "_ = newValue", mode="stmt"),
    Mutant("keysunsorted", S, "values.keys.sorted()", "Array(values.keys)"),
    Mutant("neverempty", S, "values.isEmpty", "false"),
    # TrimMemoryLevel: a constant off, or the order reversed.
    Mutant("uihiddenvalue", T, "Self(rawValue: 20)", "Self(rawValue: 21)"),
    Mutant("backgroundvalue", T, "Self(rawValue: 40)", "Self(rawValue: 60)"),
    Mutant("reversedorder", T, "left.rawValue < right.rawValue", "left.rawValue > right.rawValue"),
]
