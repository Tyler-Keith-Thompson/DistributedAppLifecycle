# Planted bugs for LifecycleListeners; run with `just mutate LifecycleListeners`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/LifecycleListeners/<file> (or `nth=` picks one), and mode="stmt" replaces whole statements
# rather than an expression. Every mutant must be caught; one that survives needs a test, or a note
# here saying why it is equivalent to the original.
#
# The mutants in DistributedApplicationDelegate.swift, DistributedSceneDelegate.swift,
# SceneDelegateListeners.swift and the forwarding files sit under `#if canImport(UIKit)`, so only the
# simulator half of LifecycleListenersTests can catch them, and so does scenesharescached, as only
# scenes create listeners uncached.
# Those in AppKitApplicationForwarding.swift, AppKitTerminationForwarding.swift and the AppKit half of DistributedApplicationDelegate.swift
# sit under `#if !canImport(UIKit) && canImport(AppKit)`, so only the Mac half can catch them.
# Those in WatchKitApplicationForwarding.swift and the watchOS half of
# DistributedApplicationDelegate.swift sit under `#if os(watchOS)`, so only the watchOS simulator
# half (LifecycleListenersTestsWatchSimulator, WATCH_SIMULATOR_TESTS) can catch them.
#
# The listeners of an image the loader unmapped are dropped (CreatedListeners.swift's removal branch,
# with the records it keeps beside the listeners, and RecordedValue.swift's `keeping`), but no test
# can unmap an image holding Swift records: dyld keeps such an image mapped, and on Linux the Swift
# runtime crashes once one is unmapped. So those lines have no mutants; they would survive every
# test.
#
# ListenerFamily reads its entry again before adding the listeners it created, so those join after
# any a read inside an init took in from an image loaded meanwhile. Only a library opened with
# dlopen inside a listener's init would tell the difference, and the dlopen test's one library can
# be opened for the first time only once per process, for its own scenario, so that line has no
# mutant either.
#
# The dlopen test is a Bazel label (//Examples/Tests/LifecycleListenersDynamicTests): it lives in
# the Examples/ package, which isn't a test target in scripts/modules.py, and each mutant's target
# runs it beside the other bundles (scripts/mutate.py, Bazel labels).
#
# Known equivalent mutants (they survive by design): none.

TESTS = ["LifecycleListenersTests", "//Examples/Tests/LifecycleListenersDynamicTests"]

F = "ListenerFamily.swift"
CL = "CreatedListeners.swift"
RV = "RecordedValue.swift"
D = "DistributedApplicationDelegate.swift"
L = "ApplicationLaunchForwarding.swift"
N = "ApplicationStateForwarding.swift"
H = "ApplicationHandledEventForwarding.swift"
C = "ApplicationCompletionForwarding.swift"
G = "CompletionGroup.swift"
K = "AppKitApplicationForwarding.swift"
T = "AppKitTerminationForwarding.swift"
SD = "DistributedSceneDelegate.swift"
SL = "SceneDelegateListeners.swift"
W = "WatchKitApplicationForwarding.swift"

MUTANTS = [
    # macOS: a notice reaches no listener.
    Mutant("appkitdropswillfinishlaunching", K, "for listener in listeners { listener.applicationWillFinishLaunching?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropsdidfinishlaunching", K, "for listener in listeners { listener.applicationDidFinishLaunching?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropswillbecomeactive", K, "for listener in listeners { listener.applicationWillBecomeActive?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropsdidbecomeactive", K, "for listener in listeners { listener.applicationDidBecomeActive?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropswillresignactive", K, "for listener in listeners { listener.applicationWillResignActive?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropsdidresignactive", K, "for listener in listeners { listener.applicationDidResignActive?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropswillhide", K, "for listener in listeners { listener.applicationWillHide?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropsdidhide", K, "for listener in listeners { listener.applicationDidHide?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropswillunhide", K, "for listener in listeners { listener.applicationWillUnhide?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropsdidunhide", K, "for listener in listeners { listener.applicationDidUnhide?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropswillterminate", K, "for listener in listeners { listener.applicationWillTerminate?(notification) }", "_ = notification", mode="stmt"),
    Mutant("appkitdropsopen", K, "for listener in listeners { listener.application?(application, open: urls) }", "_ = urls", mode="stmt"),
    # macOS: termination ignores the app's reply or the listeners', or ranks the replies wrongly.
    Mutant("appkitignoresappanswer", T, "[TerminationAnswer(party: appDelegate, reply: appAnswer)]", "[TerminationAnswer(party: appDelegate, reply: NSApplication.TerminateReply.terminateNow)]"),
    Mutant("appkitignoreslisteners", T, "listeners.map { TerminationAnswer(party: $0, reply: $0.applicationShouldTerminate?(sender) ?? .terminateNow) }", "[TerminationAnswer]()"),
    Mutant("appkitmissingcountsascancel", T, "$0.applicationShouldTerminate?(sender) ?? .terminateNow", "$0.applicationShouldTerminate?(sender) ?? .terminateCancel"),
    Mutant("appkitcancelnotfirst", T, "Self.terminateCancel", "Self.terminateNow"),
    Mutant("appkitlaternotsecond", T, ".terminateLater", "Self.terminateNow", nth=10),
    # macOS: a termination that waits doesn't wait, waits for the wrong parties, or replies wrongly.
    Mutant("termnothingwaits", T, "answer == .terminateLater ? .awaiting(Set(answers.filter { $0.reply == .terminateLater }.map(\\.party))) : .idle", "PendingTermination.idle"),
    Mutant("termwaitsforeveryone", T, "answers.filter { $0.reply == .terminateLater }", "answers"),
    Mutant("termanypartyreplies", T, "parties.contains(ObjectIdentifier(party))", "true"),
    Mutant("termremovesnobody", T, "parties.subtracting([ObjectIdentifier(party)])", "parties"),
    Mutant("termfalsewaits", T, "shouldTerminate", "true", nth=2),
    Mutant("termrepliesbeforeall", T, "remaining.isEmpty", "true", nth=1),
    Mutant("termalwaysrepliestrue", T, "terminationReplier().reply(toApplicationShouldTerminate: shouldTerminate)", "terminationReplier().reply(toApplicationShouldTerminate: true)"),
    # Every read creates the listeners again, or keeps only those before the first read's.
    Mutant("nocachelookup", F, "createdListeners[key] as? CreatedListeners<Metatype, Listener>", "nil as CreatedListeners<Metatype, Listener>?", nth=0),
    Mutant("nocachestore", F, "createdListeners[key] = joined", "_ = joined", mode="stmt"),
    # The listeners kept aren't stored before the new ones are created, so a read inside an init
    # creates them all a second time.
    Mutant("keptstoredlate", F, "createdListeners[key] = pending.kept", "_ = pending", mode="stmt"),
    # A read after a load never takes in the new image.
    Mutant("followignored", F, "stored.following(set)", "nil as PendingListeners<Metatype, Listener>?"),
    # Following a load creates every listener again, adds no listener, keeps the old snapshot (so
    # every later read adds the new image's listeners again), or adds no listener to those returned.
    # followrecreatesall comes first: followaddsnone rewrites part of its text.
    Mutant(
        "followrecreatesall", CL,
        "PendingListeners(kept: kept, types: changes.addedRecordedValues)",
        "PendingListeners(kept: kept, types: changes.snapshot.recordedValues)",
    ),
    Mutant("followaddsnone", CL, "changes.addedRecordedValues", "[RecordedValue<Metatype>]()"),
    Mutant("followkeepssnapshot", CL, "kept.snapshot = changes.snapshot", "_ = changes", mode="stmt"),
    Mutant("appendsnone", CL, "appended.listeners += created.map(\\.value)", "_ = created", mode="stmt"),
    # The added records lose one value.
    Mutant("addeddropsone", RV, "added.compactMap(RecordedValue.init)", "Array(added.compactMap(RecordedValue.init).dropFirst())"),
    # Families of different kinds share one entry.
    Mutant("keyignoreskind", F, "kind.rawValue", "0"),
    # A kind's records read as another type share the entry of those read as they are.
    Mutant("keyignoresmetatype", F, "ObjectIdentifier(metatype)", "ObjectIdentifier(Never.self)"),
    # Families of one kind and record type but different listener types share one entry.
    Mutant("keyignoreslistener", F, "ObjectIdentifier(Listener.self)", "ObjectIdentifier(Never.self)"),
    # One recorded type gets no listener.
    Mutant("dropsalistener", RV, "records.compactMap(RecordedValue.init)", "Array(records.compactMap(RecordedValue.init).dropFirst())"),
    Mutant("storesanotherkind", F, "self.kind = kind", "self.kind = LinkerSetKind(rawValue: kind.rawValue ^ 1)", mode="stmt"),
    # The program's application delegates read from another family's kind.
    Mutant("applicationdelegateskind", D, "LinkerSetKind(rawValue: LifecycleKind.appDelegate)", "LinkerSetKind(rawValue: LifecycleKind.sceneDelegate)"),
    Mutant("appkitdelegateskind", D, "LinkerSetKind(rawValue: LifecycleKind.macAppDelegate)", "LinkerSetKind(rawValue: LifecycleKind.appDelegate)"),
    # A family of application delegates ignores the kind it was given.
    Mutant(
        "applicationdelegatesofkind", D,
        "self.init(kind: kind, reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        "self.init(kind: LinkerSetKind(rawValue: LifecycleKind.appDelegate), reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        mode="stmt", nth=0,
    ),
    # On macOS: the same, and the program's family reads the iOS kind.
    Mutant(
        "appkitdelegatesofkind", D,
        "self.init(kind: kind, reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        "self.init(kind: LinkerSetKind(rawValue: LifecycleKind.macAppDelegate), reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        mode="stmt", nth=2,  # nth 1 is watchOS's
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
    # The first listener gets will-finish-launching before the family's listeners are created.
    # `!= false` keeps the call's text apart from the unimplemented mutant's, as above.
    Mutant(
        "willfinishbeforecreation", L,
        "listeners.map { $0.application?(application, willFinishLaunchingWithOptions: launchOptions) ?? true }",
        "[makeListeners().first?.application?(application, willFinishLaunchingWithOptions: launchOptions) != false]"
        " + listeners.dropFirst().map { $0.application?(application, willFinishLaunchingWithOptions: launchOptions) != false }",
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
    Mutant("dropsdidfailtocontinue", N, "for listener in listeners { listener.application?(application, didFailToContinueUserActivityWithType: userActivityType, error: error) }", "_ = userActivityType", mode="stmt"),
    Mutant("dropsdidupdate", N, "for listener in listeners { listener.application?(application, didUpdate: userActivity) }", "_ = userActivity", mode="stmt"),
    Mutant("dropsdidregister", N, "for listener in listeners { listener.application?(application, didRegisterForRemoteNotificationsWithDeviceToken: deviceToken) }", "_ = deviceToken", mode="stmt"),
    Mutant("dropsdidfailtoregister", N, "for listener in listeners { listener.application?(application, didFailToRegisterForRemoteNotificationsWithError: error) }", "_ = error", mode="stmt"),
    # A notice sent to the listeners as another.
    Mutant("activeasresign", N, "listener.applicationDidBecomeActive?(application)", "listener.applicationWillResignActive?(application)"),
    Mutant("backgroundasforeground", N, "listener.applicationDidEnterBackground?(application)", "listener.applicationWillEnterForeground?(application)"),
    # openurl: the remaining listeners skipped once one handles it (`== true` keeps the call's text
    # apart from the unimplemented mutant's), an unimplemented one counted as handling it, the
    # listeners' or the app's answer ignored, or "should continue" instead of "handled".
    Mutant("openurlshortcircuits", H, "listeners.map { $0.application?(application, open: url, options: options) ?? false }", "[listeners.contains { $0.application?(application, open: url, options: options) == true }]"),
    Mutant("openurlunimplemented", H, "$0.application?(application, open: url, options: options) ?? false", "$0.application?(application, open: url, options: options) ?? true"),
    Mutant("openurlignoreslisteners", H, "listenerAnswers.contains(true) || appAnswer", "appAnswer", nth=0),
    Mutant("openurlignoresapp", H, "listenerAnswers.contains(true) || appAnswer", "listenerAnswers.contains(true)", nth=0),
    Mutant("openurlall", H, "listenerAnswers.contains(true) || appAnswer", "listenerAnswers.allSatisfy { $0 } && appAnswer", nth=0),
    # willcontinue: the remaining listeners skipped once one handles it (`== true` keeps the call's text
    # apart from the unimplemented mutant's), an unimplemented one counted as handling it, the
    # listeners' or the app's answer ignored, or "should continue" instead of "handled".
    Mutant("willcontinueshortcircuits", H, "listeners.map { $0.application?(application, willContinueUserActivityWithType: userActivityType) ?? false }", "[listeners.contains { $0.application?(application, willContinueUserActivityWithType: userActivityType) == true }]"),
    Mutant("willcontinueunimplemented", H, "$0.application?(application, willContinueUserActivityWithType: userActivityType) ?? false", "$0.application?(application, willContinueUserActivityWithType: userActivityType) ?? true"),
    Mutant("willcontinueignoreslisteners", H, "listenerAnswers.contains(true) || appAnswer", "appAnswer", nth=1),
    Mutant("willcontinueignoresapp", H, "listenerAnswers.contains(true) || appAnswer", "listenerAnswers.contains(true)", nth=1),
    Mutant("willcontinueall", H, "listenerAnswers.contains(true) || appAnswer", "listenerAnswers.allSatisfy { $0 } && appAnswer", nth=1),
    # continue: the remaining listeners skipped once one handles it (`== true` keeps the call's text
    # apart from the unimplemented mutant's), an unimplemented one counted as handling it, the
    # listeners' or the app's answer ignored, or "should continue" instead of "handled".
    Mutant("continueshortcircuits", H, "listeners.map { $0.application?(application, continue: userActivity, restorationHandler: restorationHandler) ?? false }", "[listeners.contains { $0.application?(application, continue: userActivity, restorationHandler: restorationHandler) == true }]"),
    Mutant("continueunimplemented", H, "$0.application?(application, continue: userActivity, restorationHandler: restorationHandler) ?? false", "$0.application?(application, continue: userActivity, restorationHandler: restorationHandler) ?? true"),
    Mutant("continueignoreslisteners", H, "listenerAnswers.contains(true) || appAnswer", "appAnswer", nth=2),
    Mutant("continueignoresapp", H, "listenerAnswers.contains(true) || appAnswer", "listenerAnswers.contains(true)", nth=2),
    Mutant("continueall", H, "listenerAnswers.contains(true) || appAnswer", "listenerAnswers.allSatisfy { $0 } && appAnswer", nth=2),
    # The group counts a participant's second call, finishes before everyone has called, keeps
    # only the last result, or calls the system's handler before the app's body has a handler.
    Mutant("groupcountsrepeats", G, "!state.called[participant]", "true"),
    Mutant("groupfinishesearly", G, "state.called.allSatisfy { $0 }", "state.called.contains(true)"),
    Mutant("groupkeepslast", G, "combine(state.result, result)", "result"),
    # The fetch results ranked wrongly, or a listener left out of the count, given the app's
    # handler, or counted as reporting new data when it doesn't implement the method.
    Mutant("fetchrank", C, "[Self.newData, .failed, .noData]", "[Self.failed, .newData, .noData]"),
    Mutant("fetchcount", C, "listeners.count + 1", "listeners.count", nth=0),
    Mutant("fetchinitial", C, ".noData", "UIBackgroundFetchResult.newData", nth=2),
    Mutant("fetchapphandler", C, "appBody(handlers[0])", "appBody(handlers[handlers.count - 1])", nth=0),
    Mutant("fetchunimplemented", C, "handler(.noData)", "handler(.newData)"),
    Mutant("fetchimplemented", C, "listener.application?(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: handler) != nil", "listener.application?(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: handler) == nil"),
    # The same for background sessions.
    Mutant("sessioncount", C, "listeners.count + 1", "listeners.count", nth=1),
    Mutant("sessionapphandler", C, "appBody { handlers[0](()) }", "appBody { handlers[handlers.count - 1](()) }"),
    Mutant("sessionunimplemented", C, "if !implemented { handler(()) }", "_ = implemented", mode="stmt"),
    Mutant("sessionimplemented", C, "listener.application?(application, handleEventsForBackgroundURLSession: identifier, completionHandler: { handler(()) }) != nil", "listener.application?(application, handleEventsForBackgroundURLSession: identifier, completionHandler: { handler(()) }) == nil"),
    # The same for quick actions, which also combine as "all true" or start from true.
    Mutant("shortcutcount", C, "listeners.count + 1", "listeners.count", nth=2),
    Mutant("shortcutinitial", C, "false", "true", nth=1),
    Mutant("shortcutcombine", C, "$0 || $1", "$0 && $1"),
    Mutant("shortcutapphandler", C, "appBody(handlers[0])", "appBody(handlers[handlers.count - 1])", nth=1),
    Mutant("shortcutunimplemented", C, "handler(false)", "handler(true)"),
    Mutant("shortcutimplemented", C, "listener.application?(application, performActionFor: shortcutItem, completionHandler: handler) != nil", "listener.application?(application, performActionFor: shortcutItem, completionHandler: handler) == nil"),
    # The async spellings ignore the app's answer or the listeners', or return before the listeners
    # are done. (`await` can't sit in a ternary, so the app's body is dropped by a statement mutant
    # for the background session alone; the others' app answers are ignored instead.)
    Mutant("asyncfetchignoresapp", C, "appHandler(appResult)", "appHandler(.noData)"),
    Mutant("asyncfetchignoreslisteners", C, "{ continuation.resume(returning: $0) }", "{ _ in continuation.resume(returning: appResult) }", nth=0),
    Mutant("asyncsessionskipsapp", C, "await appBody()", "_ = identifier", mode="stmt", nth=1),
    Mutant(
        "asyncsessionskipslisteners", C,
        """await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            self.application(application, handleEventsForBackgroundURLSession: identifier, completionHandler: { continuation.resume() }) { appHandler in
                appHandler()
            }
        }""",
        "_ = identifier", mode="stmt",
    ),
    Mutant("asyncshortcutignoresapp", C, "appHandler(appPerformed)", "appHandler(false)"),
    Mutant("asyncshortcutignoreslisteners", C, "{ continuation.resume(returning: $0) }", "{ _ in continuation.resume(returning: appPerformed) }", nth=1),
    # Scenes: every scene shares the cached listeners, which disconnect never releases.
    Mutant("scenesharescached", F, "createAll()", "listeners"),
    # Scenes: the production family reads another kind's records.
    Mutant("scenekind", SD, "LifecycleKind.sceneDelegate", "LifecycleKind.appDelegate", nth=1),
    # Scenes: connecting keeps no listeners, or tells none of them.
    Mutant("sceneconnectkeepsnone", SL, ".connected(family.makeListeners())", ".connected([])"),
    Mutant("sceneconnectforwardsnone", SL, "for listener in listeners { listener.scene?(scene, willConnectTo: session, options: connectionOptions) }", "_ = connectionOptions", mode="stmt"),
    # Scenes: disconnecting keeps the listeners, or tells none of them.
    Mutant("scenedisconnectkeeps", SL, "connection = .disconnected", "_ = connection", mode="stmt"),
    Mutant("scenedisconnectforwardsnone", SL, "for listener in listeners { listener.sceneDidDisconnect?(scene) }", "_ = scene", mode="stmt"),
    # Scenes: an event reaches no listener.
    Mutant("scenedropsdidbecomeactive", SL, "for listener in listeners { listener.sceneDidBecomeActive?(scene) }", "_ = scene", mode="stmt"),
    Mutant("scenedropswillresignactive", SL, "for listener in listeners { listener.sceneWillResignActive?(scene) }", "_ = scene", mode="stmt"),
    Mutant("scenedropswillenterforeground", SL, "for listener in listeners { listener.sceneWillEnterForeground?(scene) }", "_ = scene", mode="stmt"),
    Mutant("scenedropsdidenterbackground", SL, "for listener in listeners { listener.sceneDidEnterBackground?(scene) }", "_ = scene", mode="stmt"),
    Mutant("scenedropsopenurl", SL, "for listener in listeners { listener.scene?(scene, openURLContexts: urlContexts) }", "_ = urlContexts", mode="stmt"),
    Mutant("scenedropswillcontinue", SL, "for listener in listeners { listener.scene?(scene, willContinueUserActivityWithType: userActivityType) }", "_ = userActivityType", mode="stmt"),
    Mutant("scenedropscontinue", SL, "for listener in listeners { listener.scene?(scene, continue: userActivity) }", "_ = userActivity", mode="stmt"),
    Mutant("scenedropsgeometry", SL, "(listener as? any UIWindowSceneDelegate)?.windowScene?(windowScene, didUpdateEffectiveGeometry: previousEffectiveGeometry)", "_ = listener", mode="stmt"),
    # watchOS: a notice reaches no listener, or reaches them as another.
    Mutant("watchdropsdidfinishlaunching", W, "for listener in listeners { listener.applicationDidFinishLaunching?() }", "_ = kind", mode="stmt"),
    Mutant("watchdropsdidbecomeactive", W, "for listener in listeners { listener.applicationDidBecomeActive?() }", "_ = kind", mode="stmt"),
    Mutant("watchdropswillresignactive", W, "for listener in listeners { listener.applicationWillResignActive?() }", "_ = kind", mode="stmt"),
    Mutant("watchdropsdidenterbackground", W, "for listener in listeners { listener.applicationDidEnterBackground?() }", "_ = kind", mode="stmt"),
    Mutant("watchdropswillenterforeground", W, "for listener in listeners { listener.applicationWillEnterForeground?() }", "_ = kind", mode="stmt"),
    Mutant("watchactiveasresign", W, "listener.applicationDidBecomeActive?()", "listener.applicationWillResignActive?()"),
    Mutant("watchbackgroundasforeground", W, "listener.applicationDidEnterBackground?()", "listener.applicationWillEnterForeground?()"),
    # watchOS: background tasks reach no listener, are never completed, completed twice, or completed
    # before the listeners have seen them too.
    Mutant("watchdropshandle", W, "for listener in listeners { listener.handle?(backgroundTasks) }", "_ = backgroundTasks", mode="stmt"),
    # nth 0 is the completion when nobody holds the tasks, nth 1 the one after the holders; neither
    # replacement holds the loop's text again, so the occurrences keep their order.
    Mutant("watchcompletesnothing", W, "for task in endingTasks { task.complete() }", "_ = endingTasks", mode="stmt", nth=0),
    Mutant("watchcompletestwice", W, "for task in endingTasks { task.complete() }", "for task in endingTasks { task.complete(); task.complete() }", mode="stmt", nth=0),
    # watchOS: tasks held open by a DistributedBackgroundTaskHandler are never completed, completed
    # twice, completed before the holders finish, or completed at once as if nobody held them; the
    # app's delegate or the listeners aren't asked to hold them, or the holders run in turn or not
    # at all.
    Mutant("watchheldcompletesnothing", W, "for task in endingTasks { task.complete() }", "_ = endingTasks", mode="stmt", nth=1),
    Mutant("watchheldcompletestwice", W, "for task in endingTasks { task.complete() }", "for task in endingTasks { task.complete(); task.complete() }", mode="stmt", nth=1),
    Mutant(
        "watchheldcompletesbeforeholders", W,
        "await handlers.handleBackgroundTasks(backgroundTasks)",
        "for task in endingTasks { task.complete() }; await handlers.handleBackgroundTasks(backgroundTasks)",
        mode="stmt",
    ),
    Mutant("watchheldcompletesatonce", W, "!handlers.isEmpty", "false"),
    Mutant("watchunheldwaits", W, "!handlers.isEmpty", "true"),
    Mutant("watchheldskipsappdelegate", W, "[appDelegate] + listeners.map { $0 as AnyObject }", "listeners.map { $0 as AnyObject }"),
    Mutant("watchheldskipslisteners", W, "[appDelegate] + listeners.map { $0 as AnyObject }", "[appDelegate]"),
    # Caught by the suites' time limit: a holder the test releases never runs, or the later one
    # never starts while the earlier waits for its gate.
    Mutant("watchheldskipsholders", W, "group.addTask { await handler.handleBackgroundTasks(backgroundTasks) }", "_ = handler", mode="stmt"),
    Mutant("watchheldinturn", W, "group.addTask { await handler.handleBackgroundTasks(backgroundTasks) }", "await handler.handleBackgroundTasks(backgroundTasks)", mode="stmt"),
    Mutant(
        "watchcompletesfirst", W,
        "for listener in listeners { listener.handle?(backgroundTasks) }",
        "for task in backgroundTasks { task.complete() }; for listener in listeners { listener.handle?(backgroundTasks) }",
        mode="stmt",
    ),
    # watchOS: the forwarding completes a URL-session or Watch Connectivity task, which stays open for
    # its session's owner, or completes those alone.
    Mutant("watchcompletesurlsession", W, "self is WKURLSessionRefreshBackgroundTask || self is WKWatchConnectivityRefreshBackgroundTask", "self is WKWatchConnectivityRefreshBackgroundTask"),
    Mutant("watchcompletesconnectivity", W, "self is WKURLSessionRefreshBackgroundTask || self is WKWatchConnectivityRefreshBackgroundTask", "self is WKURLSessionRefreshBackgroundTask"),
    Mutant("watchcompletessessions", W, "self is WKURLSessionRefreshBackgroundTask || self is WKWatchConnectivityRefreshBackgroundTask", "false"),
    # Last of those on this text, as its replacement holds the text again. (The loop's
    # `!task.outlivesHandling` isn't unique: the statement mutants above copy it.)
    Mutant("watchcompletesonlysessions", W, "self is WKURLSessionRefreshBackgroundTask || self is WKWatchConnectivityRefreshBackgroundTask", "!(self is WKURLSessionRefreshBackgroundTask || self is WKWatchConnectivityRefreshBackgroundTask)"),
    # watchOS: a snapshot task completed as any other, or with the wrong state, expiry or snapshot
    # request.
    Mutant("watchsnapshotasrefresh", W, "self as? WKSnapshotRefreshBackgroundTask", "Optional<WKSnapshotRefreshBackgroundTask>.none"),
    Mutant("watchsnapshotnotrestored", W, "true", "false", nth=1),  # nth 0 is watchunheldwaits's replacement
    Mutant("watchsnapshotexpires", W, ".distantFuture", "Date.distantPast"),
    Mutant("watchrefreshasksforsnapshot", W, "setTaskCompletedWithSnapshot(false)", "setTaskCompletedWithSnapshot(true)", nth=1),  # the first is in the doc comment
    # watchOS: the program's application delegates read another family's kind, or a family ignores
    # the kind it was given.
    Mutant("watchdelegateskind", D, "LinkerSetKind(rawValue: LifecycleKind.watchAppDelegate)", "LinkerSetKind(rawValue: LifecycleKind.appDelegate)"),
    Mutant(
        "watchdelegatesofkind", D,
        "self.init(kind: kind, reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        "self.init(kind: LinkerSetKind(rawValue: LifecycleKind.watchAppDelegate), reading: (any DistributedApplicationDelegate.Type).self) { $0.init() }",
        mode="stmt", nth=1,
    ),
    # macOS and watchOS: the first listener gets the first event before the family's listeners are
    # created.
    Mutant(
        "appkitwillfinishbeforecreation", K,
        "for listener in listeners { listener.applicationWillFinishLaunching?(notification) }",
        "makeListeners().first?.applicationWillFinishLaunching?(notification); for listener in listeners.dropFirst() { listener.applicationWillFinishLaunching?(notification) }",
        mode="stmt",
    ),
    Mutant(
        "watchdidfinishbeforecreation", W,
        "for listener in listeners { listener.applicationDidFinishLaunching?() }",
        "makeListeners().first?.applicationDidFinishLaunching?(); for listener in listeners.dropFirst() { listener.applicationDidFinishLaunching?() }",
        mode="stmt",
    ),
]
