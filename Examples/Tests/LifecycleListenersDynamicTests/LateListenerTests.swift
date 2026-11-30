// A listener module loaded with dlopen after a family's first event: LateListeners, a shared
// library the test program doesn't link (the test's `data` under Bazel, a dynamic product of
// Examples/Package.swift under SwiftPM), which records the listener "late" under kind "dtll". The
// program records "early" under the same kind.
// Only this test opens the library, and it stays open, since closing it would unmap the records'
// accessors. Self-contained, apart from the lookup of the library's file below.
//
// macOS and Linux alone: Bazel builds the library for those (tools/shared_library.bzl), WASI has
// no dlopen, and neither the simulators nor the Windows job run this target with a library to open.

#if os(macOS) || os(Linux)
#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif
// Testable, for ListenerFamily's package init: this target is in the Examples/ package, not the
// library's, so SwiftPM gives it another package name. Both builds compile the library for testing
// in debug, the only configuration this target runs in.
@testable import LifecycleListeners
import LinkerSets
import Testing

/// The test program's own listener record of kind "dtll".
enum EarlyListeners {
    @LinkerSetEntry(kind: 0x6474_6C6C)  // "dtll"
    static let early = "early"
}

/// A listener that keeps the name of every event it hears.
@MainActor
final class RecordingListener {
    let name: String
    private(set) var heard: [String] = []

    init(name: String) {
        self.name = name
    }

    func hear(_ event: String) {
        heard.append(event)
    }
}

/// The name of every listener a family created, in the order it created them.
@MainActor
final class Creations {
    var names: [String] = []
}

@Suite("ListenerFamily: a module loaded with dlopen")
@MainActor
struct LateListenerTests {
    // One test, since the library can be opened for the first time only once in a process.
    @Test("A module opened with dlopen after launch hears the next event but not launch, and the listeners created before are kept, not created again")
    func lateModuleHearsOnlyLaterEvents() throws {
        let creations = Creations()
        let sut = ListenerFamily<RecordingListener>(kind: LinkerSetKind(rawValue: 0x6474_6C6C), reading: String.self) { name in  // "dtll"
            creations.names.append(name)
            return RecordingListener(name: name)
        }
        let path = try #require(lateListenersPath())
        let launch = "launch"
        let foreground = "foreground"
        let expectedLaunched = ["early"]
        let expectedEarly = [launch, foreground]
        let expectedLate = [foreground]
        let expectedCreations = ["early", "late"]
        for listener in sut.listeners { listener.hear(launch) }
        let launched = sut.listeners

        let handle = dlopen(path, RTLD_NOW)
        let error = handle == nil ? dlerror().map { String(cString: $0) } : nil
        for listener in sut.listeners { listener.hear(foreground) }

        try #require(handle != nil, "dlopen(\(path)) failed: \(error ?? "no error given")")
        let actual = sut.listeners
        let early = try #require(actual.first { $0.name == "early" })
        let late = try #require(actual.first { $0.name == "late" })
        let launchedEarly = try #require(launched.first)
        #expect(launched.map(\.name) == expectedLaunched)
        #expect(early === launchedEarly)
        #expect(early.heard == expectedEarly)
        #expect(late.heard == expectedLate)
        #expect(creations.names.sorted() == expectedCreations)
    }
}

/// Where the build put libLateListeners: under Bazel, in the test's runfiles (the swift_test's
/// `data`); under SwiftPM, beside the test bundle (macOS) or binary (Linux), where it builds every
/// product. Fixture plumbing, not an assertion.
fileprivate func lateListenersPath() -> String? {
    #if os(macOS)
    let file = "libLateListeners.dylib"
    #else
    let file = "libLateListeners.so"
    #endif
    if let runfiles = getenv("RUNFILES_DIR") ?? getenv("TEST_SRCDIR") {
        let workspace = getenv("TEST_WORKSPACE").map { String(cString: $0) } ?? "_main"
        return "\(String(cString: runfiles))/\(workspace)/Examples/Sources/LateListeners/\(file)"
    }
    #if os(macOS)
    // The image holding this code is the test bundle's binary, X.xctest/Contents/MacOS/X, which a
    // runner loads.
    var image = Dl_info()
    guard dladdr(#dsohandle, &image) != 0, let name = image.dli_fname else { return nil }
    let binary = String(cString: name)
    #else
    // The test binary is the program itself.
    var name = [CChar](repeating: 0, count: Int(PATH_MAX) + 1)
    let count = readlink("/proc/self/exe", &name, name.count - 1)
    guard count > 0 else { return nil }
    let binary = String(decoding: name.prefix(count).map { UInt8(bitPattern: $0) }, as: UTF8.self)
    #endif
    var directory = binary.split(separator: "/", omittingEmptySubsequences: false).dropLast()
    if let bundle = directory.lastIndex(where: { $0.hasSuffix(".xctest") }) {
        directory = directory[..<bundle]
    }
    let path = (directory + [Substring(file)]).joined(separator: "/")
    #if os(macOS)
    // xcodebuild builds a dynamic product as a framework in PackageFrameworks, beside the bundle.
    if access(path, F_OK) != 0 {
        return (directory + ["PackageFrameworks", "LateListeners.framework", "LateListeners"]).joined(separator: "/")
    }
    #endif
    return path
}
#endif
