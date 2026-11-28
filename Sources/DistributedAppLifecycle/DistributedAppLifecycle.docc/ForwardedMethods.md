# Forwarded methods

The application delegate methods `@DistributeAppDelegates` forwards, and how the answers and completion handlers combine.

## Overview

When the system calls a forwarded method on the app's delegate, the delegate's own body runs
first. Then every listener that implements the method gets it, in no particular order. Whatever a
listener answers, every other listener still gets the event. When the delegate doesn't declare a
method, the macro adds it, so the listeners get the method either way. The exceptions are the
methods that take a completion handler: declaring one changes what the system does, so the macro
forwards one only when the delegate declares it.

A method that answers with a `Bool` combines the delegate's answer with every listener's by one of
two rules:

- All true: the answer says whether to go on. It is `true` only if the delegate's answer and
  every listener's answer are `true`. A delegate or listener without the method counts as `true`.
- Any true: the answer says whether the event was handled. It is `true` if the delegate's
  answer or any listener's answer is `true`. A delegate or listener without the method counts as
  `false`.

Either way, when no listener implements a method the delegate doesn't declare, the answer is the
one the system assumes for a delegate without that method.

A method that takes a completion handler gives the delegate's body and every listener a handler of
their own. The system's handler is called once, after all of them have called theirs, with the
strongest result any of them reported:

- Strongest fetch result: `.newData` over `.failed` over `.noData`. A listener without the method
  counts as `.noData`.
- Any true: `true` if any of them reported `true`. A listener without the method counts as `false`.

A second call to the same handler is ignored. If the delegate or a listener never calls its
handler, the system's isn't called either.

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
| `application(_:performActionFor:completionHandler:)` | Any true, when declared |

In an app that uses scenes, UIKit sends the state changes, URLs and user activities to the scene
delegate rather than the app's, so the app delegate's methods for them aren't called.
