// swift-tools-version: 6.4
import PackageDescription

// The Swift half of the Android app, built with the Swift SDK for Android into
// libDistributedAppLifecycleAndroid.so, which the app loads and calls through JNI. In its own
// package so the published library never depends on it; it depends on the library by path.
// Hand-written, unlike the root manifest: scripts/modules.py doesn't generate it. The app's Gradle
// build builds it through scripts/android.py; see docs/agents/android.md.
let package = Package(
    name: "DistributedAppLifecycleAndroid",
    products: [
        .library(name: "DistributedAppLifecycleAndroid", type: .dynamic, targets: ["DistributedAppLifecycleAndroid"]),
    ],
    dependencies: [
        // Named, so the identity does not depend on the checkout directory's name.
        .package(name: "DistributedAppLifecycle", path: "../.."),
    ],
    targets: [
        // A feature module: lifecycle listeners that record what they hear. Nothing names them; the
        // app finds them through their records.
        .target(
            name: "ActivityLogFeature",
            dependencies: [.product(name: "AndroidListeners", package: "DistributedAppLifecycle")]
        ),
        // The app's own Swift: what its Kotlin calls, linked with every feature module and with
        // AndroidListeners, whose JNI functions the library's Kotlin shim calls.
        .target(
            name: "DistributedAppLifecycleAndroid",
            dependencies: ["ActivityLogFeature", .product(name: "AndroidListeners", package: "DistributedAppLifecycle")]
        ),
    ]
)
