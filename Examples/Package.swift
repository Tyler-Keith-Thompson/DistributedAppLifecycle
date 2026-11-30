// swift-tools-version: 6.4
import PackageDescription

// The example apps, in their own package so the published library never depends on what they use.
// It depends on the library by path. Hand-written, unlike the root manifest: scripts/modules.py
// doesn't generate it. `just examples-test` tests it; see Examples/README.md.

// Bazel's files sit beside the sources the Apple apps build (Examples/Apps/ExampleApp).
let bazelFiles = ["BUILD.bazel"]

let package = Package(
    name: "DistributedAppLifecycleExamples",
    platforms: [.macOS(.v15), .iOS(.v18), .watchOS(.v11), .visionOS(.v2)],
    products: [
        // A test fixture, not an example: SwiftPM builds it as libLateListeners.dylib or .so beside
        // the test products, where LifecycleListenersDynamicTests finds it and opens it with
        // dlopen. Here rather than in the root manifest, so the published package has no product
        // for it.
        .library(name: "LateListeners", type: .dynamic, targets: ["LateListeners"]),
    ],
    dependencies: [
        // Named, so the identity does not depend on the checkout directory's name.
        .package(name: "DistributedAppLifecycle", path: ".."),
        // The root manifest's requirement, for the fixture's and the dlopen test's records.
        .package(url: "https://github.com/Tyler-Keith-Thompson/LinkerSets", .upToNextMinor(from: "0.0.44")),
    ],
    targets: [
        .target(
            name: "LifecycleLogFeature",
            dependencies: [.product(name: "DistributedAppLifecycle", package: "DistributedAppLifecycle")],
            exclude: bazelFiles
        ),
        .target(
            name: "LateListeners",
            dependencies: [.product(name: "LinkerSets", package: "linkersets")],
            exclude: bazelFiles
        ),
        .testTarget(
            name: "LifecycleLogFeatureTests",
            dependencies: ["LifecycleLogFeature", .product(name: "DistributedAppLifecycle", package: "DistributedAppLifecycle")]
        ),
        // Never depends on LateListeners, which would link the fixture's records into the test
        // program: it opens the library's file instead.
        .testTarget(
            name: "LifecycleListenersDynamicTests",
            dependencies: [
                .product(name: "LifecycleListeners", package: "DistributedAppLifecycle"),
                .product(name: "LinkerSets", package: "linkersets"),
            ],
            exclude: bazelFiles
        ),
    ]
)
