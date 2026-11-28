# Examples

Example apps for the Apple platforms DistributedAppLifecycle supports, as a SwiftPM package that depends on the
library by path (`..`), so the published package never depends on what the examples use.

| Path | What it is |
|---|---|
| `Sources/LifecycleLogFeature` | A feature module: lifecycle listeners that record the events they receive, and the screen that lists them |
| `Tests/LifecycleLogFeatureTests` | Its tests (`just examples-test`) |
| `Apps/ExampleApp` | The app: its forwarding delegates; Bazel applications for iPhone and iPad, Mac, visionOS and watchOS |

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
recipes name them:

| Recipe | Builds |
|---|---|
| `just example-ios` | The iPhone and iPad app, for the simulator |
| `just example-mac` | The Mac app |
| `just example-visionos` | The visionOS app, for the simulator |
| `just example-watchos` | The watchOS app, for the simulator |
| `just examples` | All four, then `just examples-test` |

`just generate` gives each app a scheme in the Xcode project. Mac Catalyst has no rules_apple rule;
to run the iOS app on a Mac, use the Mac app, or "My Mac (Designed for iPad)" from Xcode.
