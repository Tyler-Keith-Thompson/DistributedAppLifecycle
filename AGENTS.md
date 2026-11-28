# DistributedAppLifecycle: notes for coding agents

DistributedAppLifecycle spreads an app's lifecycle across its modules. A feature module marks its
own delegate with `@DistributedAppDelegate` and implements the lifecycle methods it cares about;
the main app marks its real delegate with `@DistributeAppDelegates`, and the macro forwards every
event the system sends that delegate to every marked module delegate. Listeners are found at run
time through [LinkerSets](https://github.com/Tyler-Keith-Thompson/LinkerSets), so no central list
names them. It covers the app delegate, the scene delegate and the other lifecycle delegates of
every platform Swift apps run on (iOS, iPadOS, macOS, tvOS, watchOS, visionOS, Mac Catalyst). It
optimizes for a module adding lifecycle behaviour by writing it, with nothing else to register,
and is for apps split into many modules or packages. Swift 6.4 (minimum).
Bazel is the development build; SwiftPM is the published package. `README.md` is the user-facing
overview.

This file came from a project template. Sections marked *default* describe how the owner likes
every project built; delete a rule only when it cannot apply here, and say so in the commit.

## Layout

```
Sources/<Module>/                One directory per module, each with a generated BUILD.bazel
Sources/DistributedAppLifecycle/             Umbrella module (@_exported imports) and the landing DocC catalog
Plugins/<Plugin>/                SwiftPM command plugins (PLUGINS in scripts/modules.py); Bazel builds none
Tests/<Module>Tests/             One test target per module; Performance/ holds speed-reliant tests
tools/test_host/                 The empty app every iOS simulator test runs inside, so windows get a scene
tools/ui_test/                   The runner every UI test (`ios_ui_test`) takes, or its pre-action for one's own: it uninstalls the app first
tools/simulator/                 The tvOS, visionOS and watchOS simulator tests' runners, their tvOS and visionOS hosts (test_host/) and the device build test's rule (PLATFORM_SIMULATOR_TESTS)
Tests/DistributedAppLifecycleTests/          The README examples, verbatim
Tests/DistributedAppLifecycleTestSupport/    Shared test fixtures (data only)
scripts/modules.py               The module graph
scripts/mutants/<Module>.py      Planted bugs for `just mutate <Module>` (scripts/mutate.py)
Examples/                        The example apps, a SwiftPM package of their own; Apps/ExampleApp the Apple apps Bazel builds
tools/                           Bazel rule wrappers (warnings as errors, Swift 6 mode), DocC rules;
                                 tools/bazel turns BuildBuddy on when the Keychain holds its key, and
                                 on macOS sweeps stale output bases once a day (tools/sweep-output-bases):
                                 a deleted workspace's, or one idle 7 days
```

`Examples/` is a separate SwiftPM package of example apps that depends on the library by path, so
the published package never depends on what the examples use. Its `Package.swift` and its few
`BUILD.bazel` files are hand-written, not generated: SwiftPM builds and tests it
(`just examples-test`), and Bazel builds only the Apple apps (`Examples/Apps/ExampleApp`: iPhone and
iPad, Mac, visionOS, watchOS), every target `manual`, so `just test` never builds them, on a Mac
or on Linux. The root BUILD.bazel lists them in `APP_TARGETS`, so `just generate` gives each an
Xcode scheme. rules_apple has no Mac Catalyst rule: the Mac app stands in for it, and a
Catalyst build would have to come from SwiftPM (`--triple arm64-apple-ios18.0-macabi`) outside
Bazel, as `just catalyst` builds the library. See `Examples/README.md`.

### Module graph

`scripts/modules.py` is the source of truth for modules, their dependencies, test targets,
external packages and platforms. `just modules` regenerates `Package.swift`, every `BUILD.bazel`,
the umbrella module and `swift/Package.swift` from it. Never edit the generated files by hand;
`//:package_swift_test` fails when `Package.swift` disagrees with the Bazel graph.
`just modules` refuses a table or function defined twice in it, which a template update can merge
in beside the project's own: keep one definition, holding the project's rows, and delete the other.

- Add a module: a row in `MODULES` (name, group, description, dependencies), then `just modules`.
- Add a test target: a row in `TEST_TARGETS`. A target with a `Performance/` directory of Swift
  sources must be listed in `PERFORMANCE_TESTS`, and the reverse.
- Run a test target in the iOS simulator as well (the tests of a module every platform builds that
  holds code under `#if canImport(UIKit)`): its name in `SIMULATOR_TESTS`, then `just modules`. It
  stays in Package.swift and keeps its run on the Mac and Linux, and gains
  `//Tests/<Target>:<Target>Simulator`, an `ios_unit_test` of the same tests inside
  `tools/test_host`, which `just test` runs on a Mac and Linux skips. Its UIKit tests sit under
  `#if canImport(UIKit)`, and its exit tests under `#if !os(iOS)`, as iOS has none. At least one
  test must run on the Mac, since Bazel's runner fails a run of none; a target whose Mac tests are
  Apple's alone goes in `APPLE_ONLY_TESTS` too. A target that depends on an iOS module or a Bazel
  label runs in the simulator alone already, so it isn't listed. A target in `PERFORMANCE_TESTS`
  too takes only its debug tests into the simulator; its `Performance/` tests stay on the Mac and
  Linux. A target that runs in the simulator alone can't be in `PERFORMANCE_TESTS`.
  `just mutate` runs a spec's simulator targets through Bazel (`scripts/mutate.py`).
- Run a test target in the tvOS, visionOS or watchOS simulator as well (tests of code those
  platforms compile differently, such as `#if os(watchOS)` or `#if !os(tvOS)`): its name under the
  platform in `PLATFORM_SIMULATOR_TESTS` (`"tvos"`, `"visionos"`, `"watchos"`), then `just modules`.
  For each platform it gains `//Tests/<Target>:<Target><Platform>Simulator` (`TV`, `Vision`,
  `Watch`), a `tvos_unit_test`, `visionos_unit_test` or `watchos_unit_test` run by
  `tools/simulator`'s runner (rules_apple's own runners for these platforms only fail), and
  `<Target><Platform>Device`, a build of the same tests for the platform's devices (arm64, or
  arm64_32 for watchOS), linked into a test bundle there. The tvOS and visionOS tests run inside a
  host app (`tools/simulator/test_host`), so UIKit gives windows a scene, through `xcodebuild
  test-without-building`; the watchOS ones run hostless. `just test` runs all of them on a Mac;
  Linux skips them. Each simulator runs the OS of the Xcode Bazel builds with, on the device type
  `tools/simulator/BUILD.bazel` sets, and is left booted for the next run. That simulator runtime
  must be installed (`xcodebuild -downloadPlatform tvOS`, `visionOS` or `watchOS`); the runner
  fails naming it when it isn't. `--test_filter` takes `Module.Suite`, `Module.Suite/test()` or an
  XCTest `Class/test`, comma-separated, the module optional on tvOS and visionOS. There a `-`
  entry skips a test; the watchOS simulator can't skip, so it ignores one. None of these platforms
  has exit tests: an exit test in such a target goes under
  `#if !os(iOS) && !os(tvOS) && !os(visionOS) && !os(watchOS)`.
  `just mutate` runs these targets too, for the mutants the Mac tests let through.
- Add an iOS app to this project: from the project template's checkout,
  `./template.py add <project> --ios` (after `just template-update`, if the stamp predates the
  option). It brings `Apps/DistributedAppLifecycle`, whose screens are iOS modules; the test host, the
  simulator settings and `tools/ios.bzl` are here already (`--simulator`).
- Give a test target an environment variable under `bazel test` (an integration test that runs
  only when `TEST_DATABASE_URL` is set, say): its name and the variables in `TEST_ENVIRONMENT`
  (`{"<Target>Tests": ["TEST_DATABASE_URL"]}`), then `just modules`. Bazel strips the test
  environment; the generator writes the names as `env_inherit` on that target's `swift_test`, its
  Performance one and its simulator `ios_unit_test`, so only those targets see the variable and
  only their cached results depend on it. Not `--test_env` in `.bazelrc`, which hands it to every
  test. SwiftPM passes the whole environment already. `check()` refuses a name that isn't a test
  target.
- Compile a target with a Swift language feature (`@_extern(c)` needs `Extern` on Swift 6.4): the
  module or test target's name and the features in `EXPERIMENTAL_FEATURES` or `UPCOMING_FEATURES`
  (`{"<Module>": ["Extern"]}`), then `just modules`. Package.swift gets
  `.enableExperimentalFeature` or `.enableUpcomingFeature` in the target's `swiftSettings`, beside
  MOCKING's define, and never `unsafeFlags`, which would stop other packages depending on this
  one. Bazel gets the matching `-enable-experimental-feature` or `-enable-upcoming-feature` in
  `copts`,
  and `//:package_swift_test` fails while the two disagree. A test target's speed-reliant target
  takes its features. Only the target named compiles with them, so a module that uses one in its
  implementation alone asks nothing of its dependents. `check()` refuses a name that isn't a module
  or test target, and a feature listed twice or under both tables. A release compiler refuses an
  experimental feature that isn't available in production, so build with Xcode's toolchain after
  adding one.
- Add an executable: a row in `EXECUTABLES` (name, description, dependencies). It holds only
  `@main`; its code lives in a module, where tests reach it.
- Add an example module (a demo app's views, a sample server's routes): a row in `MODULES` and its
  name in `EXAMPLE_MODULES`, then `just modules`. It builds and tests like any module, but has no
  library product, umbrella import or DocC archive, so neither it nor its dependencies ship. Only
  executables, test targets and other example modules may depend on it (`check()` enforces it).
- Offer a module on its own but not through `import DistributedAppLifecycle` (a test-support back end, such as
  an in-memory store adopters use in their tests): its name in `NON_UMBRELLA_MODULES` too, then
  `just modules`. It keeps its library product and DocC archive; only the umbrella leaves it out.
  The umbrella catalog's topic list is hand-written: list it there under a heading of its own, not
  among the production modules.
- A library module that imports Swift Testing (a helper adopters add to their test targets: a
  custom `Trait`, an assertion that records an `Issue`): its name in `TESTING_MODULES` and
  `NON_UMBRELLA_MODULES` too, then `just modules`. Bazel finds Testing only on the developer search
  paths, which rules_swift gives testonly targets alone; the generator gives them to its
  `swift_library` and its docs' symbol graph. A module that depends on it must be listed too, and no
  executable may (`check()` enforces both).
- Give a module resources (data files, Apple's privacy manifest): put them under `Sources/<Module>/`
  and list each in `RESOURCES` (`{"<Module>": [("process", "Data/x.json"), ("copy", "Fixtures")]}`,
  paths relative to the module, rules as SwiftPM's `.process` and `.copy`), then `just modules`.
  Package.swift gets `resources:`, and Bazel the same `DistributedAppLifecycle_<Module>.bundle`
  (`tools/resources.bzl`): nested in an app's or test bundle's resources on Apple platforms, in the
  runfiles of `bazel test` and `bazel run` on macOS and Linux, found by a generated `Bundle.module`.
  The module reads them through `Bundle.module` under either build system, and its tests read them
  through the module. Bazel processes `process` files only inside Apple bundles (strings, asset
  catalogs); elsewhere they are copied as they are, as SwiftPM does off Apple platforms. A module
  that calls a required-reason API or collects data ships `PrivacyInfo.xcprivacy`, listed as
  `("copy", "PrivacyInfo.xcprivacy")` so it sits at the bundle's root; `check()` refuses one left
  out, a listed path that doesn't exist, and one inside another listed directory.
- Give a test target fixture files (JSON to compare byte for byte, a sample input): put them under
  `Tests/<Target>/` and list them in `RESOURCES` under the target's name
  (`{"<Target>": [("copy", "Fixtures")]}`, paths relative to `Tests/<Target>`), then `just modules`.
  The target gets its own `DistributedAppLifecycle_<Target>.bundle` the same way, in its swift_test, its
  simulator ios_unit_test and its SwiftPM test target, and its tests read the files through
  `Bundle.module`. Not under `Performance/`, which the target leaves out: the speed-reliant tests
  of a `PERFORMANCE_TESTS` target list theirs under `<X>PerformanceTests`, paths relative to
  `Tests/<X>/Performance`, and read them through `Bundle.module` in debug and release alike.
- Generate a Swift source at build time (overloads for each arity, tables from a data file): the
  generator is a Bazel executable that writes the source to standard output, or, given output
  names, gets their paths before a `--`. List it in `GENERATED_SOURCES` under the module or test
  target (`{"<Module>": [("<Name>", "//tools/<generator>", [<input labels>], [])]}`), create an
  empty `Generated/<Name>.swift` in the target's directory, then `just modules` and `just sources`.
  Bazel compiles the generator's output; SwiftPM compiles the copy under `Generated/`, which
  `just sources` rewrites and `<Name>_test` fails on while it differs from what the generator
  writes. Commit the copy, and run `just sources` after a change to the generator or its inputs.
  `check()` refuses a copy that doesn't exist, and a speed-reliant, iOS or firmware target.
- Add a macro: its compiler plugin is a row in `MACROS` (name, group, description, and as
  dependencies swift-syntax's products, with `swift-syntax` in `PACKAGES`, and modules), its sources
  in `Sources/<Plugin>/` (an `@main` `CompilerPlugin` listing the macro types), then `just modules`
  and `just resolve`. The module that declares the macros (`#externalMacro(module: "<Plugin>",
  type: ...)`) lists the plugin among its dependencies: Package.swift gets a `.macro` target, Bazel
  a `swift_compiler_plugin` in that module's `plugins`. The plugin has no product, docs or umbrella
  import; adopters import the declaring module, and build swift-syntax with it (seconds in debug,
  minutes in release). Unless the macro is the package's main job, the declaring module is its own
  module in `NON_UMBRELLA_MODULES`, so adopters who don't use the macro never build swift-syntax.
  A macro takes swift-syntax as a range of majors, `range:<lower>..<<upper>` in `PACKAGES`
  (`range:602.0.0..<604.0.0`). A plain minimum admits one major, and two packages that need
  different majors can't be used together in one graph, so list every major the plugin builds
  with. When a new major ships and the plugin builds and passes its tests on it, widen the upper
  bound and release. Where the API differs between majors, keep the older one and branch on the
  empty marker module swift-syntax ships for each release up to its own
  (`#if canImport(SwiftSyntax603)`); a feature only a newer major supports sits under that check.
  Bazel and CI build only the version `swift/Package.resolved` pins (usually the newest in range),
  so test the lower bound after a change to the plugin and before raising it: set the row to
  `exact:<lower>`, run `just modules`, `just resolve` and `just test`, then restore the range and
  resolve again. A test target that lists the plugin tests
  its expansions (`assertMacroExpansion` from `SwiftSyntaxMacrosGenericTestSupport`, with
  `Issue.record` as its failure handler); one that lists the declaring module tests the expanded
  code. A source that must not compile (a macro's diagnostic as the compiler reports it) is a
  `swift_compile_failure_test` (`tools/compile_failure_test.bzl`) in `Tests/CompileFailures`, a
  hand-written BUILD.bazel no Package.swift target holds, with a control that compiles.
  `copts` type-checks a fixture under the flags of the target it stands for
  (`["-default-isolation", "MainActor"]`), and `error_count` pins how many errors it reports.
  Expansion code that several plugins share (the package's own and adopters' `.macro` targets)
  lives in a library module in `MODULES` that the plugins list among their dependencies; it keeps
  its product, so adopters' plugins can depend on it. It runs inside the compiler (SwiftPM builds it
  for the host as well, Bazel in the exec configuration), so `check()` refuses one that is an iOS
  module, in `TESTING_MODULES`, or reaches a plugin through its own dependencies, and a plugin that
  depends on another plugin. A plugin that an example module uses, or that depends on one, goes
  in `EXAMPLE_MODULES` too.
  A plugin takes planted bugs like a module (`scripts/mutants/<Plugin>.py`), with its expansion
  tests as the spec's `TESTS`.
- Add a command plugin (`swift package <verb>`): a row in `PLUGINS` (name, verb, description, and
  the reason it writes to the package directory, or `None` when it writes nothing there), its
  sources in `Plugins/<name>/` (an `@main` `CommandPlugin`), then `just modules`. Package.swift gets
  a `.plugin` target and product; Bazel builds none of it, so no test reaches the plugin. Keep it
  thin, its logic in a module or an executable it builds and runs, and run it on the package
  (`swift package --allow-writing-to-package-directory <verb>`) after a change to it.
- Add an external package: a row in `PACKAGES`, its `swiftpkg_<identity>` repository in
  `MODULE.bazel`'s `use_repo`, then `just modules` and `just resolve`.
- Generate mocks: uncomment the Mockable row in `PACKAGES`, add `mockable/Mockable` to the
  module that declares the protocol and to its test target, add `swiftpkg_mockable` to
  `use_repo`, then `just modules` and `just resolve`. The generator defines `MOCKING` for that
  module in debug builds only, in both build systems.
- A package whose main module takes the project's name (`import DistributedAppLifecycle` is the library
  itself) lists it in `MODULES`; the generator then writes no umbrella.
- A package only Apple platforms build (Objective-C, a wrapper of an Apple framework) goes in
  `APPLE_ONLY_PACKAGES` too: its products are linked on Apple platforms only, so the targets still
  build on Linux, and the code that uses them sits under `#if canImport(...)`.
- Raise the Swift floor (a dependency's manifest needs a newer Swift): set `SWIFT` (every
  manifest's tools version, CI's and the Docker image's Swift, the minimum the docs state) and
  `SWIFT_TOOLCHAIN` (the swift.org release swiftly installs where Xcode's toolchain falls short)
  in `scripts/modules.py`, then `just modules`. It writes them into the generated manifests and
  replaces the previous ones in every other file that names them (`SWIFT_SITES`), from the record
  in `tools/swift_version.bzl`. Never edit a version in those files by hand. `just template-update`
  keeps the project's versions, and says when the template's have passed them.
  CI needs a `swift-bazel` image of the new version, published from the project template's
  `ci-image/build.sh`.
- A module name takes a `Module` suffix only when it would otherwise equal its main type's name
  (`GreetingModule` would hold `Greeting`). No catch-all modules ("Core", "Utilities").

## Commands

Every shell command gets a timeout. macOS has no `timeout`; use
`perl -e 'alarm 1800; exec @ARGV' <command>`. A bug can make a loop run forever.

| Command | Does |
|---|---|
| `just build` / `just test` | Build / test everything (debug) |
| `bazel test //Tests/XTests` | One test target (`just test-one //Tests/XTests`) |
| `just filter <pattern>` | Tests whose name matches |
| `just mutate <Module> [--all]` | Mutation testing: every planted bug in `scripts/mutants/<Module>.py` must be caught |
| `just examples-test`, `just example-ios` / `-mac` / `-visionos` / `-watchos`, `just examples` | The examples' tests (SwiftPM, in `Examples/`); build one Apple example app; every app, then the tests |
| `just test-release` | `--config=release`: builds and runs only the `XPerformanceTests` targets |
| `just spm-test`, `just verify` | SwiftPM tests; both build systems |
| `just catalyst` | Build the library for Mac Catalyst (SwiftPM, `arm64-apple-ios18.0-macabi`, in `.build/catalyst`); rules_apple has no Catalyst rule, and CI doesn't run it |
| `just modules` | Regenerate build files from `scripts/modules.py` |
| `just sources` | Rewrite the checked-in copies of generated sources (`GENERATED_SOURCES`) that SwiftPM compiles |
| `just resolve` | Re-resolve Bazel's SwiftPM dependencies after editing `PACKAGES` |
| `just docs` | Combined DocC site into `.build/docs` |
| `just generate` | Xcode project from the Bazel graph, in `xcode/` (out of the root, where `xcodebuild` would pick it over `Package.swift`) |
| `just buildbuddy-key`, `just ci-secrets` | Store the BuildBuddy key in the Keychain (once per Mac; builds then use the remote cache); set it as this repository's Actions secret with `gh` |
| `just template-update` | Merge the project template's changes since `.template.json`'s commit; resolve conflicts, then `just modules`, `just test` |
| `bazel query 'rdeps(//Tests/..., //Sources/X)'` | Test targets affected by a change to X |

- Debug is the default configuration. Every test target except the `XPerformanceTests` ones is
  tagged `debug-only`, which `--config=release` filters out.
- A test that bounds wall-clock time, or runs a large input under `.timeLimit`, belongs in
  `Tests/X/Performance/`.
- Release builds use their own output base (see the justfile). Don't create other output bases
  or copies of the repo, and shut down any extra Bazel server you start.
- Before a Bash command that builds or tests, Claude Code runs `tools/load-gate` (a hook in
  `.claude/settings.json`). While the machine is busy (a one-minute load average above one per
  core) the command waits, up to 10 minutes, and two heavy commands start at least 20 seconds
  apart, so agents in other worktrees don't all build at once. A held command says how long it
  waited. `LOAD_GATE=off` turns it off; the script's docstring lists the other settings.
- Run suites through Bazel, not `swift test --filter`.
- First-party warnings are errors (`tools/swift_rules.bzl`); dependencies build quietly. Fix the
  warning, never suppress it. DocC's are too: `just docs` fails on a link that doesn't resolve.
- CI's Bazel jobs run in `ghcr.io/tyler-keith-thompson/swift-bazel:<swift>-<bazel>`, Swift with
  the Bazel in `.bazelversion` already in it, built by the project template's `ci-image/build.sh`.
  Changing `.bazelversion` or the workflows' Swift version means a new tag from there.
  The package is private; a repository pulls it once added under its Manage Actions access.
- Exit tests (`#expect(processExitsWith:)`) go in files of their own, apart from the other tests.

## Building blocks

The owner's own libraries, first in line under "Don't reinvent the wheel" (House rules). Reach
for them before writing a graph, a container or an operator chain by hand, and before adding a
third-party package for the same job. Add one as a row in `PACKAGES` (`scripts/modules.py`) under its
identity, the repository's name in lowercase (`swiftprng`), and list a product among a module's
dependencies as `"<identity>/<Product>"` (`"swiftprng/Generators"`), as the rows below spell them.

| Library | What it is | Use it for |
|---|---|---|
| [Grafluent](https://github.com/Tyler-Keith-Thompson/Grafluent) | A generic, high-performance graph library: copy-on-write representations (`AdjacencyList`, `CompressedSparseRow`, `AdjacencyMatrix`, pseudographs, stable graphs), graph classes with invariants (`DirectedAcyclicGraph`, `BipartiteGraph`, `Tree`) and algorithms (traversal, shortest paths, flows, matching, connectivity, isomorphism, layout) | Anything shaped like a graph or DAG: dependency orderings, scheduling, routing, state machines, reachability. Products are per module (`"grafluent/ShortestPaths"`); the umbrella is `grafluent/Grafluent`. |
| [GrafluentCollections](https://github.com/Tyler-Keith-Thompson/GrafluentCollections) | Graph-shaped collections as copy-on-write values with the standard library's and swift-collections' API shape: balanced search trees (`AVLTree`/`AVLDictionary`, `RedBlackTree`, `Treap`, `SplayTree`) and `FenwickTree` so far; tries, suffix structures, decision diagrams, B-trees, segment, interval and spatial trees, ropes, persistent trees and an LRU cache planned. Tree- and graph-shaped ones convert to the matching Grafluent type | Sorted sets and dictionaries that take inserts and removals, prefix and range sums with updates; check its backlog before hand-writing a planned structure. Products are per module (`"grafluentcollections/BinarySearchTrees"`); the umbrella is `grafluentcollections/GrafluentCollections`. |
| [SwiftPRNG](https://github.com/Tyler-Keith-Thompson/SwiftPRNG) | Seeded random numbers that reproduce bit for bit on every platform and Swift release: generators as values (`Xoshiro256StarStar`, `Xoroshiro128Plus`, `SplitMix64`, with `jump()` for streams that never overlap), platform-stable draws (`uniform(in:)`, `integer(in:)`, `bernoulli(_:)`, with `checked` spellings), `SeedTree` (a seed per named decision, so adding a draw shifts nothing elsewhere, with overrides and `fitting` to search one subtree for a seed that meets a predicate) and `SeedSearch` (the smallest matching seed, concurrently) | Every seeded test, and any program whose randomness must replay: simulations, procedural generation, games, sampling. Never hand-write a generator. `Xoroshiro128Plus(seed:)` gives the same numbers as a hand-written `SeededRandomNumberGenerator` (xoroshiro128+ seeded by SplitMix64), so replacing one changes no pinned value. Products are per module (`"swiftprng/Generators"`: `Generators`, `Sampling`, `SeedTrees`, `SeedDiscovery`); the umbrella is `swiftprng/SwiftPRNG`. |
| [DependencyInjection](https://github.com/Tyler-Keith-Thompson/DependencyInjection) | Swift 6 dependency injection: `Factory` values on `Container`, `@Injected` / `@LazyInjected` / `@ConstructorInjected`, unique, cached and shared scopes, hierarchical containers, and `withTestContainer` so concurrent tests never share state | Any seam a test needs to replace (clocks, network, storage). Tests wrap their body in `withTestContainer { }` and register doubles there. Product `"dependencyinjection/DependencyInjection"`. |
| [Afluent](https://github.com/Tyler-Keith-Thompson/Afluent) | Reactive operators over async/await: `DeferredTask` (a unit of work that yields one value) and `AsyncSequence` extensions with Combine's names (`map`, `flatMap`, `catch`, `retry`, `debounce`, `share`, …), plus `AfluentTesting` | Pipelines over async work where Combine would once have been used; a Combine replacement in new code. Products `"afluent/Afluent"` and, for test targets, `"afluent/AfluentTesting"`. |

Their conventions carry over: value types, typed errors, tests with Swift Testing.

## Workflow

### Adding a feature

A feature is done when it has all of these. Copy what its sibling features in the module already
have.

1. **Code and docs.** The implementation, with doc comments per "Docs" below. A new module gets a
   row in `scripts/modules.py`, then `just modules`, the README's module table and the umbrella
   DocC catalog's topic list (``` ``/Module`` ```: a link to another module needs the slash).
2. **Tests** in `Tests/<Module>Tests`:
   - hand-worked cases;
   - edge cases: empty input, one element, the boundaries of every range;
   - every error the code throws, each from the input that causes it;
   - a property test against a naive reference (`swift-property-based`).
   - planted bugs in `scripts/mutants/<Module>.py` for the new code, then `just mutate <Module>`:
     every mutant caught, or a note in the spec on why a survivor is equivalent. A new module
     gets a spec of its own, copied from `Greetings.py`. A simulator test target in the spec's
     `TESTS` runs through Bazel, in a copy of the workspace, for the mutants the Mac tests let
     through, so a mutant in code under `#if canImport(UIKit)` is caught there.
3. **A README example**, if the feature changes how the package is introduced, copied verbatim
   into `Tests/DistributedAppLifecycleTests`.

Watch for these:

- A closure inside `#expect` nested in another closure can run the wrong body, or crash the
  Linux compiler. Put the body in a nested `func`.
- Hoist literals to typed `let`s rather than writing them inline in `#expect`.
- Iterate dictionary keys sorted wherever order is visible.

### What to run

| Change | Run |
|---|---|
| Any library code | `bazel test` for every target in `bazel query 'rdeps(//Tests/..., //Sources/X)'`, then `just test-release` |
| `scripts/modules.py` | `just modules`, `just test` (which runs `//:package_swift_test`), `just spm` |
| `Examples/`, or an API the examples call | `just examples-test`, then each `just example-*` the change touches (`just examples` for all) |

### Pushing

Push finished work to `main` yourself; don't wait to be asked, and never end a task with
finished commits unpushed. Every push to `main` releases a patch version, and CI minutes are
scarce, so push once per batch rather than once per commit: when the work the owner gave you is
done (the whole request, or Ready is empty when working the backlog), push everything it
produced together.

1. Verify the committed state in a clean worktree: `bazel test //...` in debug, then
   `--config=release`.
2. Push, then watch the Release and DocC workflows to green, and fix anything that breaks.
3. Don't add CI steps that rebuild without the owner's approval.

## House rules

### Code (*default*)

- **Declarative and composable.** Describe what a value is, not the steps that build it. Prefer
  small types and functions that compose (modifiers returning a new value, result builders,
  protocol extensions) over flags, configuration objects and long imperative bodies. A caller
  should be able to read an expression top to bottom and know the result.
- **Don't reinvent the wheel.** If the Swift ecosystem already has it, use it. Before writing a
  data structure, algorithm, parser, concurrency primitive or test tool, look in this order:
  1. The owner's libraries (Building blocks above).
  2. Apple: the standard library and Foundation, then Apple's open-source packages
     (swift-collections, swift-algorithms, swift-async-algorithms, swift-numerics, swift-atomics,
     swift-system, swift-argument-parser, swift-log, swift-crypto, swift-nio), then
     the platform frameworks where every target, Linux CI included, has them.
  3. Well-maintained community packages (Mockable and swift-property-based are already the
     picks for mocks and property tests).

  Write it yourself only when nothing fits: the package can't support the platforms, can't meet
  a measured performance need, or would pull in far more than the job needs. Say which package
  was rejected and why in the commit message.
- Public types are value types. Mutation returns a new value or is a clearly named `mutating`
  method; no shared mutable state reached through globals.
- Use the standard library's `Atomic`/`Mutex` or swift-atomics for shared state. No hand-rolled
  atomics.
- Names come from established libraries or the literature, familiar programmer terms first.
  Never invent names. No synonym typealiases; one name per concept. Spell names out.
- Delete unused API rather than keeping it.
- Small files, one main type each. Vocabulary a body needs goes in a `fileprivate` extension on
  the type it describes (`extension User { fileprivate func matches(_ term: String) -> Bool }`),
  so the body reads as a sentence.
- No hooks or SPI added only for tests.
- Underscored Swift features (`@_spi`, `_modify`, `@_effects`, `@_exported`) are fine where they
  help. Apple private API is not: undocumented framework symbols, private selectors, private
  frameworks, anything App Review rejects.

### Seams and composition (*default*)

How code that reaches past the process is split: networks, disks, clocks, other services. A pure
library with none of that can skip this section.

- **Layers with one job each.** A transport (HTTP, a file) knows nothing of the domain. A service
  built on it speaks one API. Persistence and features build on services. A module depends only
  on layers below it. Where two modules' models meet, an adapter in the module that imports both
  translates between them, rather than one importing the other. A few lines duplicated across
  modules cost less than coupling them; say so in a comment where it happens.
- **A protocol at every seam.** Anything a test must replace is a protocol marked `@Mockable`.
  Its production conformer is internal and takes the protocol's name with a leading underscore
  (`_SearchService`), so autocomplete offers the protocol. Beside it, a `Factory` on `Container`
  (DependencyInjection) returns it as the protocol, scoped on purpose: `.cached` for one instance
  that holds state, `.shared` for one instance while anyone holds it, unique otherwise. Callers
  resolve it with `@Injected`, `@LazyInjected` or `@ConstructorInjected`, never by naming the
  conformer.
- **The executable is the composition root.** Modules ship working defaults (an in-memory store);
  the executable registers what production swaps in (the store on disk) at startup.
- **Async work is a pipeline of values.** With Afluent, a call returns a lazy unit of work
  (`DeferredTask`, `AsynchronousUnitOfWork`) built from operators: `flatMap` to the next step,
  `tryMap` to validate, `decode`, `handleEvents` for side effects (caching, logging), `tryCatch`
  for a fallback, `shareFromCache` so simultaneous identical requests make one call. Nothing runs
  until `execute()`, so callers compose, retry and cancel it freely.
- **Time is a dependency.** Code that waits, debounces or times out takes a clock registered on
  `Container` (`AnyClock<Duration>`), never an inline `Task.sleep` or `ContinuousClock()`. Tests
  register a `TestClock` (swift-clocks) and advance it.
- **State is an enum of what can be true.** A screen, a response or a load is an enum with a case
  per state (`prompt`, `loading`, `results([User])`, `noResults(String)`, `failed`), mapped once
  from the outcome, not optionals and flags that can disagree.
- **Isolation states its reason.** Mutable state reached from async callers lives in an actor, or
  behind `Mutex` where the hops would cost too much; a comment says which and when to switch.
- **Literals checked at compile time.** A literal URL is `#URL("…")` (the URL macro), not
  `URL(string:)!`. A force unwrap or trap that remains has a comment proving it can't fire and
  why a crash beats a thrown error no caller could handle.
- **Logging.** A type that logs has one `private static let logger`: swift-log's
  `Logger(label: "<module>.<Type>")`, or `os.Logger(subsystem:category:)` in Apple-only code, where
  every interpolation of user data stays private. Levels mean something: `debug` for a path taken,
  `info` for a notable event, `notice` for a degraded result (cached data served), `error` for a
  failure. Cancellation is not a failure; don't log it as one. Logs are for developers; tests
  don't pin them.

### Tests (*default*)

- Swift Testing (`import Testing`, `@Suite`, `@Test`, `#expect`, `#require`). Never XCTest.
- Each test is self-contained and portable: no assertion or setup helpers, not DRY; a test
  copied to another file still works. Shared fixture data in `DistributedAppLifecycleTestSupport` is tolerated;
  shared assertions are not.
- Test names state the rule they pin ("An empty name throws EmptyName").
- **Sociable.** A test runs the real code under test and its real collaborators wherever they are
  fast and deterministic, and mocks only the seams that reach out (network, disk, clock) or that
  it must steer. Inside `withTestContainer { }`, `Container.x.useProduction()` resolves the real
  subject; its seams get mocks.
- **Shape.** Arrange; then act on `sut`; then assert, with a blank line between. Name the values
  `expected…` and `actual`. Where the call itself is the rule, `verify(mock)` pins it:
  `.called(.once)`, or `.called(.never)` for one that must not happen.
- **Deterministic concurrency.** Never sleep to let something happen. Order concurrent work with
  gates the test opens (a stub that awaits a `SingleValueSubject` the test sends), advance a
  `TestClock`, and run main-actor tests under `withMainSerialExecutor` (swift-concurrency-extras).
  A suite that awaits carries `.timeLimit(.minutes(1))`, so a hang fails rather than stalls.
- **Unhappy paths.** Every failure a seam can produce (a timeout, no network, a malformed
  response, a missing resource) has a test of what the caller sees.
- Tests may call underscored and `package` API.
- Test doubles come from [Mockable](https://github.com/Kolos65/Mockable): mark the protocol at the
  seam `@Mockable` and use the generated `Mock<Protocol>` with `given`, `when` and `verify`
  inside the test, rather than hand-writing doubles. With DependencyInjection, register the mock
  inside the test's `withTestContainer { }`. Mocks exist only in debug builds, so a
  `PerformanceTests` target never uses one.
- Property tests use swift-property-based (`import PropertyBased`, `propertyCheck`).
- Randomized tests are seeded so a failure reproduces from its seed alone: a SwiftPRNG generator
  (`Xoshiro256StarStar(seed:)`), drawn through its platform-stable `uniform(in:)`, `integer(in:)`
  and `bernoulli(_:)` rather than the standard library's `random(in:using:)`, whose answers may
  change between Swift releases.

### Docs (*default*)

- Describe the current API. No history ("previously", "renamed"), design debates, comparisons
  with other libraries, or benchmark numbers in doc comments or READMEs. Complexity bounds are
  fine.
- Doc comments: a one-line summary, then parameters, return value, complexity, and what traps or
  throws.
- `//` comments say why, where the code makes a choice a reader would question: the data
  structure, an actor over a `Mutex`, deliberate duplication, a force unwrap, the package rejected
  and when it would become the right one. Doc comments describe the API; these record decisions. A
  comment that restates the code is deleted.
- The README's examples are tests (`Tests/DistributedAppLifecycleTests`).
- The README is the front page: what the project is, how to install or run it, one short example,
  and links. Everything else (guides, every option, reference) goes in the DocC catalogs, which
  the README links to. When a section grows past a screen, move it out rather than trim the
  README's other sections to make room.
- Run prose docs through the `humanizer` skill (`/humanizer`) before committing them: READMEs, DocC
  articles, doc comments and this file. It removes the tells of generated text (inflated claims,
  stock phrases, forced lists of three) without changing what the text says. Docs only: not code,
  `//` comments, commit messages or backlog items.

### Git (*default*)

- Commit message style: `[main] - <summary>`, no trailers (no co-author or session lines).
- One commit per finished feature or fix, after its suites pass.
- Never file bugs with third-party projects; record them locally.

## API conventions (*default*)

### Errors

- **Everything that can fail throws** a typed, payload-free error from its one spelling
  (`Greeting(name:)` throws `EmptyName`). There are no second throwing spellings, no nil-returning
  variants and no traps that can fire at run time; `try?` gives `nil`. Spellings that trap, each
  with a throwing twin, suit only a benchmarked library whose API runs in its callers' hot loops
  (graphs, collections, numeric kernels), which the project template renders with
  `--performance`; its README says when that fits. Anywhere else, and wherever input comes from
  users, the network or files, keep throwing: a caller can ignore an error, but not a crash.
- **Invariant-breaking mutations throw on the plain spelling** and change nothing, with one typed
  error per invariant whose cases make a single `catch` exhaustive.
- **Queries whose failure is the answer return a witness** (`findCycle() -> Cycle?`), not an
  error.

### Shapes

- Results are dedicated types, not tuples.
- Lazy views end in `View`; the materialized form drops the suffix.
- Materializing operations are static factories on a target the caller picks.
