# DistributedAppLifecycle

DistributedAppLifecycle lets each module of an app take part in the app's lifecycle without the
app knowing about it. A module marks its own delegate with `@DistributedAppDelegate` and writes
the lifecycle methods it needs, such as `application(_:willFinishLaunchingWithOptions:)`. The main
app marks its real delegate with `@DistributeAppDelegates` and keeps its usual code; the macro
forwards every event the system sends it to every module's delegate. Modules are found at run
time through [LinkerSets](https://github.com/Tyler-Keith-Thompson/LinkerSets), so adding one is a
matter of writing it: no list to update, no registration call. It covers app and scene delegates
and the other lifecycle events on iOS, iPadOS, macOS, tvOS, watchOS, visionOS and Mac Catalyst.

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
@main
@DistributeAppDelegates
final class AppDelegate: UIResponder, UIApplicationDelegate {
    // The app's own delegate code, unchanged.
}
```

So far `@DistributeAppDelegates` forwards the `UIApplicationDelegate` launch methods, state
changes, system notices, URLs, user activities, remote notifications, background URL sessions and
quick actions. On macOS it forwards the `NSApplicationDelegate` launch, activation, hide,
termination and open-URLs methods. On watchOS it forwards the `WKApplicationDelegate` launch,
state changes and background tasks, and completes each task once; the session's owner completes a
URL-session or Watch Connectivity task. The app's own method runs first, then every listener's.
The app keeps launching only if all of them answer `true`, a URL or user activity counts as handled if any of them handled it,
the system's completion handler is called once, after all of them have called theirs, and a Mac app
quits only if none of them cancels. Scene delegates get the same treatment through
`@DistributeSceneDelegates`, with listeners of their own for each scene. The user notification
center isn't forwarded yet. The [forwarded methods](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/distributedapplifecycle/forwardedmethods)
article lists each method and how its answers combine.

[Documentation](https://tyler-keith-thompson.github.io/DistributedAppLifecycle/documentation/)

## Installation

DistributedAppLifecycle requires Swift 6.4 and supports macOS 15, iOS 18, tvOS 18, watchOS 11 and visionOS 2
or later.

```swift
dependencies: [
    .package(url: "https://github.com/Tyler-Keith-Thompson/DistributedAppLifecycle", from: "0.0.1"),
],
```

Then add a product to your target, either the umbrella or individual modules:

```swift
.target(name: "MyApp", dependencies: [
    .product(name: "DistributedAppLifecycle", package: "DistributedAppLifecycle"),
    // or, for example:
    // .product(name: "LifecycleKinds", package: "DistributedAppLifecycle"),
]),
```

## Usage

Every example here is a test in `Tests/DistributedAppLifecycleTests`, so it cannot drift from the code.

```swift
import DistributedAppLifecycle

// The LinkerSets kind of app delegate listeners' records: "dapd".
print(LifecycleKind.appDelegate == 0x6461_7064)  // true
```

## Modules

| Module | Holds |
|---|---|
| `LifecycleKinds` | `LifecycleKind`: the LinkerSets kind of each delegate family's listener records |
| `LifecycleListeners` | `ListenerFamily`: the listeners recorded under one kind, each created once for the life of the process; `DistributedApplicationDelegate`, the protocol app delegate listeners conform to; `@DistributedAppDelegate`, the macro that makes a class one; `@DistributeAppDelegates`, the macro that makes the app's delegate forward its events to them; `DistributedSceneDelegate`, `@DistributedSceneDelegate` and `@DistributeSceneDelegates`, the same for scene delegates, with `SceneDelegateListeners` holding each scene's own listeners from connect to disconnect |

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

`AGENTS.md` describes the layout, the workflow and the house rules in full.

## License

Apache 2.0. See `LICENSE`.
