// An app's delegate as the example app writes it on the Mac, where `swift test` runs. It names no
// listener; the forwarding finds the feature module's.

#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import DistributedAppLifecycle

/// An app delegate that declares no method, so every one it has is the forwarding's.
@DistributeAppDelegates
final class FixtureAppDelegate: NSObject, NSApplicationDelegate {}
#endif
