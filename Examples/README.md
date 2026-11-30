# Examples

Example apps for the Apple platforms DistributedAppLifecycle supports, as a SwiftPM package that depends on the
library by path (`..`), so the published package never depends on what the examples use.

| Path | What it is |
|---|---|
| `Sources/LifecycleLogFeature` | A feature module: lifecycle listeners that record the events they receive, and the screen that lists them |
| `Tests/LifecycleLogFeatureTests` | Its tests (`just examples-test`) |
| `Sources/LateListeners` | A test fixture, not an example: listener records in a shared library (a dynamic product) that no program links |
| `Tests/LifecycleListenersDynamicTests` | The library's test that opens `LateListeners` with `dlopen` after launch, and checks it hears only the later events; `just test` runs it through Bazel too |
| `Apps/ExampleApp` | The app: its forwarding delegates; Bazel applications for iPhone and iPad, Mac, visionOS and watchOS |
| `../Android` | The Android app, a Gradle project at the repository's root where the project template puts it (see below) |

## How the app reaches the feature module's listeners

The app is split the way the library expects. The feature module declares its listeners, and the
app declares delegates that forward to every listener linked into it. Neither side names the other.

The listeners live in the feature module.
`Sources/LifecycleLogFeature/ApplicationLifecycleListener.swift` holds the application delegate
listener, marked `@DistributedAppDelegate`, with one class for each platform's application
delegate (UIKit, AppKit and WatchKit). On iPhone, iPad and visionOS,
`Sources/LifecycleLogFeature/SceneLifecycleListener.swift` holds the scene delegate listener,
marked `@DistributedSceneDelegate`. Both write to the application listener's `LifecycleLog`, which
`LifecycleLogView` gets from `ListenerFamily.applicationDelegates`. That is the same listener
instance the app's delegate forwards to.

The forwarding is in the app. `Apps/ExampleApp/AppDelegate.swift` holds the app's delegate,
marked `@DistributeAppDelegates`. On iPhone, iPad and visionOS, `Apps/ExampleApp/SceneDelegate.swift`
holds the scene delegate, marked `@DistributeSceneDelegates`. `Apps/ExampleApp/ExampleApp.swift`
gives SwiftUI the app's delegate through the platform's adaptor (`UIApplicationDelegateAdaptor`,
`NSApplicationDelegateAdaptor` or `WKApplicationDelegateAdaptor`), and shows `LifecycleLogView`.
SwiftUI creates the scene delegate because the app's delegate names it in
`application(_:configurationForConnecting:options:)`. Without that, scene events never reach a
scene listener.

The listeners are found at run time through the records the macros write. So the feature module
has to be linked whole: SwiftPM always does this, and under Bazel its `swift_library` keeps
`alwayslink = True`. `ListenerDiscoveryTests` checks that the module's listener is among the
program's application delegates, which nothing registers by hand.

SwiftPM builds and tests the package (`just examples-test`). The apps need application bundles,
which SwiftPM doesn't make, so Bazel builds them from the hand-written `BUILD.bazel` files here.
Every one of those targets is `manual`, so the library's `bazel test //...` leaves them out; the
recipes name them. The `dlopen` test and its fixture are the exception: they aren't `manual`, so
`bazel test //...` runs that test.

| Recipe | Builds |
|---|---|
| `just example-ios` | The iPhone and iPad app, for the simulator |
| `just example-mac` | The Mac app |
| `just example-visionos` | The visionOS app, for the simulator |
| `just example-watchos` | The watchOS app, for the simulator |
| `just android` | The Android app's debug APK |
| `just examples` | All five, then `just examples-test` |

`just generate` gives each app a scheme in the Xcode project. Mac Catalyst has no rules_apple rule;
to run the iOS app on a Mac, use the Mac app, or "My Mac (Designed for iPad)" from Xcode.

## The Android app

The Android example is the Gradle project in `Android/` at the repository's root, beside this
package rather than in it, since the project template builds it from there
(`scripts/android.py`, `docs/agents/android.md`). It is split the same way as the Apple apps.

The feature module is `Android/Swift/Sources/ActivityLogFeature`. Its activity listener, marked
`@DistributedActivityDelegate`, writes every callback of its activity to `ActivityLog`, with a
number of its own and a line when it is created and released. It also saves the activity's id in
the saved instance state and logs what it gets back. Its application listener, marked
`@DistributedAndroidApplicationDelegate`, logs the application's callbacks.

The app is the rest. `ExampleApplication` loads the Swift library and installs the Kotlin shim
(`io.github.tylerkeiththompson.distributedapplifecycle.DistributedAppLifecycle`), which forwards
each callback through JNI to `AndroidListeners`. `MainActivity` shows the log, which it reads
through `Android/Swift/Sources/DistributedAppLifecycleAndroid`. Neither names the listeners.

`just android-test` runs its instrumented tests on an emulator. They check that one listener hears
each callback of its activity between its creation and its release, that a recreated activity gets
a new listener that receives the state the old one saved, and that the application listener hears
`onCreate`, a trim, low memory and a configuration change.
