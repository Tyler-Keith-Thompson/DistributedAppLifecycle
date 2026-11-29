# Forwarded methods

The delegate methods ``/LifecycleListeners/DistributeAppDelegates()`` and ``/LifecycleListeners/DistributeSceneDelegates()`` forward, and how the answers and completion handlers combine.

## Overview

When the system calls a forwarded method on the app's delegate, the delegate's own body runs
first. Then every listener that implements the method gets it, in no particular order. Whatever a
listener answers, every other listener still gets the event. When the delegate doesn't declare a
method, the macro adds it, so the listeners get the method either way. The exceptions are the
methods that take a completion handler: declaring one changes what the system does, so the macro
forwards one only when the delegate declares it. That holds for either spelling, the one that
takes a completion handler or the async one Swift imports for it.

### How answers combine

A method that answers with a `Bool` combines the delegate's answer with every listener's by one of
two rules:

- All true: the answer says whether to go on. It is `true` only if the delegate's answer and
  every listener's answer are `true`. A delegate or listener without the method counts as `true`.
- Any true: the answer says whether the event was handled. It is `true` if the delegate's
  answer or any listener's answer is `true`. A delegate or listener without the method counts as
  `false`.

Either way, when no listener implements a method the delegate doesn't declare, the answer is the
one the system assumes for a delegate without that method.

### How completion handlers combine

A method that takes a completion handler gives the delegate's body and every listener a handler of
their own. The system's handler is called once, after all of them have called theirs, with the
strongest result any of them reported:

- Strongest fetch result: `.newData` over `.failed` over `.noData`. A listener without the method
  counts as `.noData`.
- Any true: `true` if any of them reported `true`. A listener without the method counts as `false`.

A second call to the same handler is ignored. If the delegate or a listener never calls its
handler, the system's isn't called either.

A delegate can declare the async spelling instead, such as
`application(_:didReceiveRemoteNotification:) async -> UIBackgroundFetchResult`. The forwarding
awaits the delegate's body first, then hands the event to every listener, and returns once all of
them are done, with the answer combined by the same rules. Listeners can declare either spelling
too.

## UIKit

On iOS, iPadOS, tvOS, visionOS and Mac Catalyst, ``/LifecycleListeners/DistributeAppDelegates()`` forwards these
`UIApplicationDelegate` methods.

| Method | Answer |
|---|---|
| `application(_:willFinishLaunchingWithOptions:)` | All true |
| `application(_:didFinishLaunchingWithOptions:)` | All true |
| `application(_:open:options:)` | Any true |
| `application(_:willContinueUserActivityWithType:)` | Any true |
| `application(_:continue:restorationHandler:)` | Any true. Every listener gets the same restoration handler. |
| `application(_:didFailToContinueUserActivityWithType:error:)` | None |
| `application(_:didUpdate:)` | None |
| `applicationDidBecomeActive(_:)` | None |
| `applicationWillResignActive(_:)` | None |
| `applicationDidEnterBackground(_:)` | None |
| `applicationWillEnterForeground(_:)` | None |
| `applicationWillTerminate(_:)` | None |
| `applicationDidReceiveMemoryWarning(_:)` | None |
| `applicationSignificantTimeChange(_:)` | None |
| `applicationProtectedDataWillBecomeUnavailable(_:)` | None |
| `applicationProtectedDataDidBecomeAvailable(_:)` | None |
| `application(_:didDiscardSceneSessions:)` | None |
| `application(_:didRegisterForRemoteNotificationsWithDeviceToken:)` | None |
| `application(_:didFailToRegisterForRemoteNotificationsWithError:)` | None |
| `application(_:didReceiveRemoteNotification:fetchCompletionHandler:)` | Strongest fetch result, when declared |
| `application(_:handleEventsForBackgroundURLSession:completionHandler:)` | Called once everyone is done, when declared |
| `application(_:performActionFor:completionHandler:)` | Any true, when declared. Not on tvOS. |
| `application(_:didReceiveRemoteNotification:) async` | Strongest fetch result, when declared |
| `application(_:handleEventsForBackgroundURLSession:) async` | Returns once everyone is done, when declared |
| `application(_:performActionFor:) async` | Any true, when declared. Not on tvOS. |

In an app that uses scenes, UIKit sends the state changes, URLs and user activities to the scene
delegate rather than the app's, so the app delegate's methods for them aren't called. Mark the
scene delegate with `@DistributeSceneDelegates` to forward them.

## Scenes

``/LifecycleListeners/DistributeSceneDelegates()`` forwards these `UIWindowSceneDelegate` methods the same way, to the
listeners marked ``/LifecycleListeners/DistributedSceneDelegate()``. None of them answers or takes a completion handler,
so the macro adds each one the scene delegate doesn't declare.

UIKit makes a scene delegate for each scene, and each scene gets listeners of its own. When a
scene connects, one listener of each marked type is created, before any of them gets
`scene(_:willConnectTo:options:)`. Once every listener has had `sceneDidDisconnect(_:)`, the
scene's listeners are released. An event that arrives before the scene connects or after it
disconnects reaches no listener.

`windowScene(_:didUpdateEffectiveGeometry:)` exists from iOS, tvOS and visionOS 26. The macro adds
it marked `@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)`, and a scene delegate that declares
it needs the same mark. It reaches only the listeners that conform to `UIWindowSceneDelegate`.

| Method | Listeners |
|---|---|
| `scene(_:willConnectTo:options:)` | Created, then called |
| `sceneDidDisconnect(_:)` | Called, then released |
| `sceneDidBecomeActive(_:)` | Called |
| `sceneWillResignActive(_:)` | Called |
| `sceneWillEnterForeground(_:)` | Called |
| `sceneDidEnterBackground(_:)` | Called |
| `scene(_:openURLContexts:)` | Called |
| `scene(_:willContinueUserActivityWithType:)` | Called |
| `scene(_:continue:)` | Called |
| `windowScene(_:didUpdateEffectiveGeometry:)` | Called, from iOS, tvOS and visionOS 26 |

## tvOS, visionOS and Mac Catalyst

UIKit's app and scene delegates run on tvOS, visionOS and Mac Catalyst as well, and both macros
forward the same methods there as on iOS, with one exception. tvOS has no home screen quick
actions: `UIApplicationShortcutItem` doesn't exist there, so
`application(_:performActionFor:completionHandler:)` isn't forwarded on tvOS. An app delegate that
builds for tvOS as well declares the method under `#if !os(tvOS)`, and the macro still forwards it
on every platform where it compiles.

## macOS

On macOS, `@DistributeAppDelegates` forwards these `NSApplicationDelegate` methods the same way.

`applicationShouldTerminate(_:)` combines by strongest reply: `.terminateCancel` over
`.terminateLater` over `.terminateNow`. Every listener is asked, even after one has cancelled, and a
delegate or listener without the method counts as `.terminateNow`.

When the combined answer is `.terminateLater`, the app waits for every party that answered
`.terminateLater`, the app's own delegate included. Each one replies through the library rather
than through `NSApplication.reply(toApplicationShouldTerminate:)`, passing itself:
`ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates.reply(toApplicationShouldTerminate: true, from: self)`.
The first `false` stops the termination at once. Otherwise the app quits once every one of them
has replied `true`. AppKit gets a single reply either way. A cancel from anyone means nothing
waits, so a reply that arrives after it does nothing. So does a second reply from the same party,
and a reply from one that didn't answer `.terminateLater`.

`application(_:open:)` is forwarded only when the delegate declares it. A delegate that implements
it receives the files and URLs the app is asked to open instead of `NSDocumentController`, so adding
it would change how the app opens them.

| Method | Answer |
|---|---|
| `applicationWillFinishLaunching(_:)` | None |
| `applicationDidFinishLaunching(_:)` | None |
| `applicationWillBecomeActive(_:)` | None |
| `applicationDidBecomeActive(_:)` | None |
| `applicationWillResignActive(_:)` | None |
| `applicationDidResignActive(_:)` | None |
| `applicationWillHide(_:)` | None |
| `applicationDidHide(_:)` | None |
| `applicationWillUnhide(_:)` | None |
| `applicationDidUnhide(_:)` | None |
| `applicationWillTerminate(_:)` | None |
| `applicationShouldTerminate(_:)` | Strongest reply |
| `application(_:open:)` | None, when declared |

## watchOS

On watchOS, `@DistributeAppDelegates` forwards these `WKApplicationDelegate` methods the same way.
None of them answers, so the macro adds each one the delegate doesn't declare.

`handle(_:)` gives the delegate's body and then every listener the same set of background tasks.
The forwarding then completes each task once: a `WKSnapshotRefreshBackgroundTask` as restored to
its default state, with a snapshot that never expires, and any other task without asking for a
snapshot. The delegate's body and the listeners don't complete those tasks themselves. A delegate
that already completes its tasks in `handle(_:)` has to remove those calls when it adopts the
macro, or each task is completed twice.

When the tasks are completed depends on who conforms to ``/LifecycleListeners/DistributedBackgroundTaskHandler``:

- Nobody: each task is completed as soon as every listener's `handle(_:)` has returned, so the
  work for a task is done by then.
- The app's delegate or any listener: after every `handle(_:)` has returned, each party that
  conforms gets the same set through
  ``/LifecycleListeners/DistributedBackgroundTaskHandler/handleBackgroundTasks(_:)``, all of them at once on the
  main actor. Each task is completed once, after the last of those calls returns, whichever
  party that is. A party that never returns keeps the tasks open.

A `WKURLSessionRefreshBackgroundTask` and a `WKWatchConnectivityRefreshBackgroundTask` stay open
after `handle(_:)` returns, because their session's events arrive later. The forwarding never
completes them: whoever owns the session, the delegate's body or a listener, keeps the task and
completes it once the events are in, as WatchKit documents.

WatchKit's other `handle(_:)` methods, for a workout configuration, a user activity or an extended
runtime session, aren't forwarded, and a delegate that declares one keeps it as it is. The macro
tells them apart by the parameter's type as written, so a `handle(_:)` whose parameter is a
typealias for `Set<WKRefreshBackgroundTask>` isn't taken for the background-task one: the macro
adds its own beside it, which fails to compile.

| Method | Answer |
|---|---|
| `applicationDidFinishLaunching()` | None |
| `applicationDidBecomeActive()` | None |
| `applicationWillResignActive()` | None |
| `applicationDidEnterBackground()` | None |
| `applicationWillEnterForeground()` | None |
| `handle(_:)`, for background tasks | None. Each task is completed once: when every `handle(_:)` has returned, or, when the app's delegate or a listener conforms to `DistributedBackgroundTaskHandler`, after the last `handleBackgroundTasks(_:)` returns. The session's owner completes URL-session and Watch Connectivity tasks. |
