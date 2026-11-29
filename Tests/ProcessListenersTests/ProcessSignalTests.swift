// Runs ProcessLifecycleExample, an executable that links ProcessEventPrinting's listener without
// naming it, sends it a signal once its listener has heard the start, and reads what the listener
// wrote. Bazel hands the test the executable's path in the variable named after it
// (TEST_EXECUTABLES in scripts/modules.py); SwiftPM builds it beside the test bundle.
//
// Not on Windows, which has no signals to send: ConsoleControlProcessTests sends a Control-Break
// there. Not on WASI, which has neither signals nor child processes.

#if !os(Windows) && !os(WASI)
import Foundation
import Testing

#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

@Suite("DistributedProcessLifecycle in a process of its own", .timeLimit(.minutes(1)))
struct ProcessSignalTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let signal: Int32
        var testDescription: String { name }
    }

    static let cases: [Case] = [
        Case(name: "sigterm", signal: SIGTERM),
        Case(name: "sigint", signal: SIGINT),
        Case(name: "sighup", signal: SIGHUP),
    ]

    @Test("A listener in a module the executable never names hears start, the signal's stop request and exit, and the process exits 0", arguments: cases)
    func signalStopsTheProcess(_ testCase: Case) async throws {
        let executable = try #require(ProcessSignalTests.exampleExecutable, "ProcessLifecycleExample wasn't built beside the tests")
        let sut = Process()
        sut.executableURL = executable
        let output = Pipe()
        sut.standardOutput = output
        // Not the test's own: a process left running would hold the runner's output open, and
        // whoever reads the runner's output to its end would wait on it.
        sut.standardInput = FileHandle.nullDevice
        sut.standardError = FileHandle.nullDevice
        let chunks = AsyncStream<Data> { continuation in
            output.fileHandleForReading.readabilityHandler = { handle in
                let data = handle.availableData
                if data.isEmpty {
                    handle.readabilityHandler = nil
                    continuation.finish()
                } else {
                    continuation.yield(data)
                }
            }
        }
        let expected = "start\nstop \(testCase.name)\nexit\n"
        let expectedStatus: Int32 = 0

        try sut.run()
        var received = Data()
        var iterator = chunks.makeAsyncIterator()
        while !String(decoding: received, as: UTF8.self).contains("start\n"), let chunk = await iterator.next() {
            received.append(chunk)
        }
        kill(sut.processIdentifier, testCase.signal)
        while let chunk = await iterator.next() {
            received.append(chunk)
        }
        // A run past the time limit cancels the reads with the process still running: end it, so
        // no process outlives the test.
        if Task.isCancelled { kill(sut.processIdentifier, SIGKILL) }
        sut.waitUntilExit()

        let actual = String(decoding: received, as: UTF8.self)
        #expect(actual == expected)
        #expect(sut.terminationReason == .exit)
        #expect(sut.terminationStatus == expectedStatus)
    }
}

extension ProcessSignalTests {
    /// ProcessLifecycleExample: where Bazel's variable says, or beside the test bundle.
    fileprivate static var exampleExecutable: URL? {
        let name = "ProcessLifecycleExample"
        if let path = ProcessInfo.processInfo.environment[name] {
            return URL(fileURLWithPath: path)
        }
        // On macOS the tests' bundle is a directory in the build directory; on Linux the tests are
        // an executable there, and the main bundle is the directory that holds it.
        let bundle = Bundle(for: BundleMarker.self).bundleURL
        return [bundle.deletingLastPathComponent(), bundle]
            .map { $0.appendingPathComponent(name) }
            .first { FileManager.default.isExecutableFile(atPath: $0.path) }
    }
}

/// A class of the tests' own, which `Bundle(for:)` finds the tests' bundle by.
private final class BundleMarker {}
#endif
