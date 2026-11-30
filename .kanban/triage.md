# DistributedAppLifecycle: triage charter

## What it is
A Swift library that spreads an app's lifecycle events across its modules. A feature module marks
its own delegate with a macro (`@DistributedAppDelegate`), the main app marks its real delegate
with another (`@DistributeAppDelegates`), and every event the system sends the app's delegate is
forwarded to every marked module delegate, found at run time through LinkerSets with no central
list. It optimizes for one thing: a module adds lifecycle behaviour by writing it, and nobody
else has to register it.

## In scope
- The macros: the listener macro a module puts on its delegate, and the forwarding macro the
  main app puts on its own, plus their compiler plugin and expansion and compile-failure tests.
- Forwarding every event of the Apple lifecycle delegates Swift apps use: `UIApplicationDelegate`
  (iOS, iPadOS, tvOS, visionOS, Mac Catalyst), `NSApplicationDelegate` (macOS),
  `UIWindowSceneDelegate` / `UISceneDelegate`, `WKApplicationDelegate` (watchOS), and the
  equivalents a SwiftUI `App` reaches through its delegate adaptors.
- The lifecycles of the other platforms Swift runs on (D6): process start, stop requests and exit
  on Linux, Windows and WASI, Windows session end, and Android's Activity lifecycle.
- How several listeners' answers combine into the one answer the system wants (a `Bool`, a
  completion handler, a scene configuration), documented per method.
- Discovery of listeners through LinkerSets: the kinds, the record shapes, reading them once.
- Example apps (Examples/) showing modules receiving events on each Apple platform, and the DocC
  docs and README for all of the above.

## Not in scope
- N1. A hand-written registration API (`register(listener:)`) as the main way in. The point is
  discovery with no central list; a manual escape hatch is fine only beside the macros.
- N2. Its own discovery mechanism (sections, `objc_copyClassList`, `_typeByName`). Discovery is
  LinkerSets'; a missing discovery feature is a LinkerSets item, not one here.
- N3. Dependency injection, service location or module startup ordering frameworks. Listeners get
  lifecycle events; wiring services between modules belongs to the owner's DependencyInjection.
- N4. App features that happen to hook the lifecycle (analytics, crash reporting, push
  registration helpers, deep-link routing). Those are listeners users write, not library code.
- N5. Delegates that aren't app or scene lifecycle (`UNUserNotificationCenterDelegate`,
  `UITableViewDelegate`, …) unless the system delivers them through the app or scene delegate.
- N6. Backports below the template's minimums (macOS 15, iOS 18, tvOS 18, watchOS 11, visionOS 2)
  or Swift before 6.4.
- N7. A delegate-free entry point for SwiftUI apps (a scene modifier or an `App` macro). A SwiftUI
  app reaches its listeners through the documented `@UIApplicationDelegateAdaptor` (or
  `@NSApplicationDelegateAdaptor`, `@WKApplicationDelegateAdaptor`) route alone (Q4, answered on
  DAL-34).

## Rules a request must fit
- A listener only listens: it cannot stop another listener or the app's own delegate from getting
  an event.
- Every forwarded method has a documented combine rule and a test showing it with two listeners.
- No public API traps; errors are typed throws (AGENTS.md, API conventions).
- Tests never depend on listener order (the linker's order is unspecified) and give their
  fixtures kinds of their own, never the production kinds.
- Writer modules (those marking listeners) depend on this library only, not on LinkerSets
  directly; the library re-exports what the expansion needs.
- Each Apple delegate protocol's forwarding lives behind `#if canImport(...)` so the package
  still builds on platforms without it.

## Belongs elsewhere
- Discovery bugs, missing platforms for records, link-time dropping of records →
  LinkerSets (github.com/Tyler-Keith-Thompson/LinkerSets).
- Build, CI, Bazel/SwiftPM generation and template machinery → ProjectTemplate
  (github.com/Tyler-Keith-Thompson/ProjectTemplate), unless the fix is this project's own table.
- Service wiring between modules → DependencyInjection.

## Kinds, labels and Ready
- feature: a new forwarded delegate, method family, combine rule, macro capability or example.
- bug: forwarding drops, duplicates or mis-combines an event, or a macro expands wrongly.
- docs: README, DocC, examples' explanations.
- friction: something in the build, tests or macros that slowed an agent down.
- Ready when the item names the delegate methods it covers, the combine rule for any return value
  or completion handler, and criteria a test or `just` command can show.

## Decisions
- D1. Listeners are discovered as types (the macro records the metatype, with a required
  conformance) and created once with `init()`, lazily on the first forwarded event, then kept
  for the process's life.
- D2. The app's own delegate body runs first, then each listener; the app's answer is combined
  with the listeners' by the same rule as theirs.
- D3. Combine rules: "handled" `Bool`s (open URL, continue user activity, …) are true if any
  answer is true; "should continue" `Bool`s (did/will finish launching) are true only if every
  answer is; completion handlers are called once, after every listener has called its own, with
  the strongest result (for background fetch: newData over failed over noData).
- D4. Listener order is unspecified and not configurable, and listeners get no priorities (Q2,
  answered on DAL-32). Ordering between modules is a DI framework's job (N3): a listener that must
  come first, like a crash reporter, gets that from DependencyInjection or the app's own delegate
  (D2). Requests for listener ordering are declined.
- D5. Kinds are four ASCII letters per delegate family (`"dapd"` app delegate, `"dscn"` scene
  delegate, `"dwkd"` watch app delegate), written once in a dependency-free module the plugin and
  library both import.
- D6. Non-Apple platforms are covered (Q1, answered on DAL-14). Each platform's lifecycle gets
  a listener family of its own, discovered the same way, with the combine rules of D3:
  - Linux, Windows and WASI: a process family. A listener hears the process start, a request to
    stop (SIGTERM, SIGINT and SIGHUP on Linux; console control events on Windows) and exit; WASI,
    which has no signals, gets start and exit only. With no system-called delegate to mark, the
    executable forwards through one entry point it runs (a swift-service-lifecycle `Service`),
    which reads the listeners itself, so N1 still holds. Graceful shutdown completes once every
    listener has finished, as D3's completion-handler rule says.
  - Windows GUI session end (`WM_QUERYENDSESSION`) combines by D3's should-continue rule.
  - Android: `Application.ActivityLifecycleCallbacks`, forwarded from a Kotlin shim through JNI,
    with listeners per Activity the way scene listeners are per scene. It waits on the template
    building and testing an Android app.
- D7. A listener module loaded later with `dlopen` hears only the events sent after it loads,
  never a replay of earlier ones such as launch (Q3, answered on DAL-33). Each family reads its
  records in full once (D1) and, before a later event, only the images loaded since (LinkerSets'
  `changes(since:)`, DAL-36), and creates the new module's listeners then. A listener whose image
  was unloaded hears nothing more. A module opened later must link the module declaring its
  listener protocol dynamically, sharing the host's copy: one that links its own copy records
  metatypes of that copy's protocol, which the host never matches, so it is never heard.
- D8. App, scene, activity and session listeners are `@MainActor`, as the delegates they hear
  are, and an event the system delivers off the main thread (a background URL session's) reaches
  them on the main actor; there are no nonisolated listener variants (Q5, answered on DAL-35). The
  process family stays `Sendable` instead, since its events come from a swift-service-lifecycle
  `Service` off the main actor.

## Open questions
None.
