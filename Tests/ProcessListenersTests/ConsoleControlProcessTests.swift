// Runs ProcessLifecycleExample on Windows, an executable that links ProcessEventPrinting's listener
// without naming it, sends it a Control-Break once its listener has heard the start, and reads what
// the listener wrote. SwiftPM builds it beside the tests; Bazel never builds for Windows.
//
// The child is made with CreateProcessW rather than Foundation's Process, which can't put it in a
// process group of its own: Windows sends a console control event to a group or to every process on
// the console, and only Control-Break reaches a group. Control-C, the console closing and shutdown
// can't be sent to one process, so ConsoleControlTests calls the handler with those.

#if os(Windows)
import Foundation
import Testing
import WinSDK

@Suite("DistributedProcessLifecycle in a process of its own, on Windows", .timeLimit(.minutes(1)))
struct ConsoleControlProcessTests {
    @Test("A listener in a module the executable never names hears start, Control-Break's stop request and exit, and the process exits 0")
    func controlBreakStopsTheProcess() throws {
        let executable = try #require(ConsoleControlProcessTests.exampleExecutable, "ProcessLifecycleExample.exe wasn't built beside the tests")
        let expected = "start\nstop ctrlBreak\nexit\n"
        let expectedStatus: DWORD = 0

        var security = SECURITY_ATTRIBUTES(nLength: DWORD(MemoryLayout<SECURITY_ATTRIBUTES>.size), lpSecurityDescriptor: nil, bInheritHandle: true)
        var readEnd: HANDLE?
        var writeEnd: HANDLE?
        try #require(CreatePipe(&readEnd, &writeEnd, &security, 0), "CreatePipe failed: \(GetLastError())")
        defer { CloseHandle(readEnd) }
        // Only the child's end is inherited, so the pipe ends once the child exits.
        SetHandleInformation(readEnd, DWORD(HANDLE_FLAG_INHERIT), 0)
        var startup = STARTUPINFOW()
        startup.cb = DWORD(MemoryLayout<STARTUPINFOW>.size)
        startup.dwFlags = DWORD(STARTF_USESTDHANDLES)
        startup.hStdOutput = writeEnd
        var child = PROCESS_INFORMATION()
        let path = executable.withUnsafeFileSystemRepresentation { String(cString: $0!) }
        var commandLine = Array("\"\(path)\"".utf16) + [0]
        let created = path.withCString(encodedAs: UTF16.self) { application in
            CreateProcessW(application, &commandLine, nil, nil, true, DWORD(CREATE_NEW_PROCESS_GROUP), nil, nil, &startup, &child)
        }
        CloseHandle(writeEnd)
        try #require(created, "CreateProcessW failed: \(GetLastError())")
        defer {
            CloseHandle(child.hThread)
            CloseHandle(child.hProcess)
        }
        // A child that never stops would hold the read below open forever: end it after the
        // test's time limit, which then fails on what it read.
        let process = UInt(bitPattern: child.hProcess)
        Thread.detachNewThread {
            if WaitForSingleObject(HANDLE(bitPattern: process), 60_000) == DWORD(WAIT_TIMEOUT) {
                TerminateProcess(HANDLE(bitPattern: process), 1)
            }
        }

        var received = Data()
        while !String(decoding: received, as: UTF8.self).contains("start\n"), let chunk = readEnd.read() {
            received.append(chunk)
        }
        let sent = GenerateConsoleCtrlEvent(DWORD(CTRL_BREAK_EVENT), child.dwProcessId)
        let sendError = sent ? 0 : GetLastError()
        if !sent { TerminateProcess(child.hProcess, 1) }
        while let chunk = readEnd.read() {
            received.append(chunk)
        }
        WaitForSingleObject(child.hProcess, INFINITE)
        var status: DWORD = 0
        GetExitCodeProcess(child.hProcess, &status)

        let actual = String(decoding: received, as: UTF8.self)
        #expect(sent, "GenerateConsoleCtrlEvent failed: \(sendError)")
        #expect(actual == expected)
        #expect(status == expectedStatus)
    }
}

extension ConsoleControlProcessTests {
    /// ProcessLifecycleExample.exe, beside the tests.
    fileprivate static var exampleExecutable: URL? {
        let name = "ProcessLifecycleExample.exe"
        // The tests are an executable in the build directory, and their bundle the directory
        // that holds it, or the executable itself.
        let bundle = Bundle(for: BundleMarker.self).bundleURL
        return [bundle.deletingLastPathComponent(), bundle]
            .map { $0.appendingPathComponent(name) }
            .first { FileManager.default.fileExists(atPath: $0.path) }
    }
}

extension Optional where Wrapped == HANDLE {
    /// The next bytes the pipe holds, waiting for them, or `nil` once it has ended.
    fileprivate func read() -> Data? {
        var buffer = [UInt8](repeating: 0, count: 4096)
        var count: DWORD = 0
        guard ReadFile(self, &buffer, DWORD(buffer.count), &count, nil), count > 0 else { return nil }
        return Data(buffer[..<Int(count)])
    }
}

/// A class of the tests' own, which `Bundle(for:)` finds the tests' bundle by.
private final class BundleMarker {}
#endif
