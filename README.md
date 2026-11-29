# DistributedAppLifecycle

DistributedAppLifecycle lets each module of an app take part in the app's lifecycle without the
app knowing about it. A feature module marks its own delegate with `@DistributedAppDelegate` and
writes the lifecycle methods it needs. The app marks its real delegate with
`@DistributeAppDelegates` and keeps its usual code, and the macro forwards every event the system
sends that delegate to every module's delegate. Modules are found at run time through
[LinkerSets](https://github.com/Tyler-Keith-Thompson/LinkerSets), so a module adds lifecycle
behaviour by writing it, with no list to update and no registration call.

It covers the application delegate on iOS, iPadOS, tvOS, visionOS and Mac Catalyst
(`UIApplicationDelegate`), macOS (`NSApplicationDelegate`) and watchOS (`WKApplicationDelegate`),
and UIKit's scene delegates through `@DistributedSceneDelegate` and `@DistributeSceneDelegates`,
with listeners of their own for each scene. Executables on Linux, Windows and WASI run
`DistributedProcessLifecycle`, a swift-service-lifecycle `Service`, and every module's
`@DistributedProcessDelegate` listener hears the process start, get asked to stop and exit. On
Android, a Kotlin shim forwards `Application.ActivityLifecycleCallbacks` through JNI, and each
activity gets `@DistributedActivityDelegate` listeners of its own.

## Installation

DistributedAppLifecycle requires Swift 6.4 and supports macOS 15, iOS 18, tvOS 18, watchOS 11 and visionOS 2
or later.

```swift
dependencies: [
    .package(url: "https://github.com/Tyler-Keith-Thompson/DistributedAppLifecycle", from: "0.0.1"),
],
```

Then add the product to the app's target and to each feature module that listens:

```swift
.target(name: "MyFeature", dependencies: [
    .product(name: "DistributedAppLifecycle", package: "DistributedAppLifecycle"),
]),
```

## Usage

```swift
// In a feature module
@DistributedAppDelegate
final class AnalyticsLifecycle: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        Analytics.start()
        return true
    }
}

// In the app
@DistributeAppDelegates
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // The app's own delegate code, unchanged.
}
```

When the system calls a forwarded method, the app's own body runs first, then every listener's.
A listener on macOS or watchOS has the same shape, adopting that platform's application delegate
protocol.

## Documentation

The [documentation](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle)
covers [writing a listener](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/writingalistener),
[forwarding events](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/forwardingevents)
from the app's delegate or a SwiftUI app, the
[forwarded methods](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/forwardedmethods)
and how their answers combine,
[listening to a process](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/listeningtoaprocess)
on Linux, Windows and WASI,
[listening to an Android app](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/listeningtoanandroidapp),
[listening to a Windows session](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/listeningtoawindowssession),
and
[linking a listener's module](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/linkinglistenermodules)
so its listeners are found.

## Modules

`import DistributedAppLifecycle` imports `LifecycleKinds` and `LifecycleListeners`.

| Module | Holds |
|---|---|
| `LifecycleKinds` | `LifecycleKind`: the LinkerSets kind of each delegate family's listener records |
| `LifecycleListeners` | The listener macros `@DistributedAppDelegate` and `@DistributedSceneDelegate`, the forwarding macros `@DistributeAppDelegates` and `@DistributeSceneDelegates`, the protocols listeners conform to (`DistributedApplicationDelegate`, `DistributedSceneDelegate`), `ListenerFamily`, the listeners recorded under one kind, and `SceneDelegateListeners`, one scene's listeners |
| `ProcessListeners` | `DistributedProcessLifecycle`, the `Service` an executable runs; the listener macro `@DistributedProcessDelegate`, the protocol listeners conform to (`DistributedProcessDelegate`) and `StopRequest`. Imported on its own: `import DistributedAppLifecycle` leaves it out |
| `AndroidListeners` | The listener macros `@DistributedActivityDelegate` and `@DistributedAndroidApplicationDelegate`, the protocols listeners conform to (`DistributedActivityDelegate`, `DistributedAndroidApplicationDelegate`), `InstanceState`, and on Android the JNI functions the Kotlin shim calls. Imported on its own: `import DistributedAppLifecycle` leaves it out |
| `WindowsListeners` | The listener macro `@DistributedWindowsSessionDelegate`, the protocol listeners conform to (`DistributedWindowsSessionDelegate`), `EndSessionReasons`, `SessionListeners`, and on Windows the call an app's window procedure makes with each message. Imported on its own: `import DistributedAppLifecycle` leaves it out |
| `DistributedAppLifecycleMacros` | The compiler plugin that expands the macros. No code imports it. |

## Development

Bazel is the development build; SwiftPM is the published package. Both are generated from
`scripts/modules.py`.

| Command | Does |
|---|---|
| `just test` | Build and run every test |
| `just verify` | The tests under Bazel and under SwiftPM |
| `just modules` | Regenerate `Package.swift` and every `BUILD.bazel` |
| `just docs` | The DocC site into `.build/docs` |
| `just generate` | An Xcode project from the Bazel graph, in `xcode/` |

`AGENTS.md` describes the layout, the workflow and the house rules; `docs/agents/` holds its
step-by-step how-tos.

## License

Apache 2.0. See `LICENSE`.
