// The console control handler on Windows, called as Windows calls it: on a thread of its own, here
// one the test starts, since Windows sends CTRL_CLOSE_EVENT and CTRL_SHUTDOWN_EVENT only when the
// console closes or the system shuts down. ConsoleControlProcessTests sends a real Control-Break
// to a process of its own.
//
// Serialized: the handler hands an event to every lifecycle trapping the console control events,
// and only these tests' lifecycles trap them, one at a time.

#if os(Windows)
import Foundation
import LinkerSetsRuntime
@testable import ProcessListeners
import ServiceLifecycleTestKit
import Testing
import WinSDK

@Suite("DistributedProcessLifecycle's console control events, on Windows", .serialized, .timeLimit(.minutes(1)))
struct ConsoleControlTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let event: DWORD
        var testDescription: String { name }
    }

    static let cases: [Case] = [
        Case(name: "ctrlC", event: DWORD(CTRL_C_EVENT)),
        Case(name: "ctrlBreak", event: DWORD(CTRL_BREAK_EVENT)),
        Case(name: "ctrlClose", event: DWORD(CTRL_CLOSE_EVENT)),
        Case(name: "ctrlShutdown", event: DWORD(CTRL_SHUTDOWN_EVENT)),
    ]

    @Test("Each console control event is a stop request: the handler takes it, and the listener hears start, its request and exit", arguments: cases)
    func eventIsAStopRequest(_ testCase: Case) async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [], trapsConsoleControlEvents: true)  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop \(testCase.name)", "exit"]

        let handled = await ProcessEventLog.$current.withValue(log) {
            async let run: Void = sut.run()
            await log.awaitEntry("start")
            let handled = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
                Thread.detachNewThread { continuation.resume(returning: ConsoleControlTrap.handle(testCase.event)) }
            }
            await run
            return handled
        }

        let actual = log.entries
        #expect(handled)
        #expect(actual == expected)
    }

    @Test("After CTRL_CLOSE_EVENT the handler returns, letting Windows end the process, only once both listeners have heard the exit")
    func closeWaitsForTheExit() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7032), stopSignals: [], trapsConsoleControlEvents: true)  // "dtp2"
        let log = ProcessEventLog()
        let expectedLast = "handler returned"
        let expectedExits: Set = ["first exit", "second exit"]

        let returnedBeforeRelease = await ProcessEventLog.$current.withValue(log) {
            async let run: Void = sut.run()
            await log.awaitEntry("first start")
            await log.awaitEntry("second start")
            Thread.detachNewThread {
                _ = ConsoleControlTrap.handle(DWORD(CTRL_CLOSE_EVENT))
                log.record("handler returned")
            }
            await log.awaitEntry("first stop ctrlClose")
            await log.awaitEntry("second stop ctrlClose")
            let returnedBeforeRelease = log.entries.contains("handler returned")
            log.release("first")
            log.release("second")
            await run
            await log.awaitEntry("handler returned")
            return returnedBeforeRelease
        }

        let actual = log.entries
        #expect(!returnedBeforeRelease)
        #expect(actual.last == expectedLast)
        #expect(Set(actual.dropLast().suffix(2)) == expectedExits)
    }

    @Test("CTRL_LOGOFF_EVENT is no stop request: the handler leaves it to Windows, and the run goes on to the group's graceful shutdown")
    func logoffIsNotAStopRequest() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [], trapsConsoleControlEvents: true)  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop gracefulShutdown", "exit"]

        let handled = await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("start")
                let handled = ConsoleControlTrap.handle(DWORD(CTRL_LOGOFF_EVENT))
                trigger.triggerGracefulShutdown()
                await run
                return handled
            }
        }

        let actual = log.entries
        #expect(!handled)
        #expect(actual == expected)
    }

    @Test("A lifecycle that doesn't trap the console control events doesn't hear them")
    func untrappedLifecycleDoesNotHear() async {
        let sut = DistributedProcessLifecycle(kind: LinkerSetKind(rawValue: 0x6474_7031), stopSignals: [])  // "dtp1"
        let log = ProcessEventLog()
        let expected = ["start", "stop gracefulShutdown", "exit"]

        await testGracefulShutdown { trigger in
            await ProcessEventLog.$current.withValue(log) {
                async let run: Void = sut.run()
                await log.awaitEntry("start")
                _ = ConsoleControlTrap.handle(DWORD(CTRL_C_EVENT))
                trigger.triggerGracefulShutdown()
                await run
            }
        }

        let actual = log.entries
        #expect(actual == expected)
    }
}
#endif
