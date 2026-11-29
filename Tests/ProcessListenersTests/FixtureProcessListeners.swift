// Process listeners recorded by hand under the tests' own kinds, never `LifecycleKind.processDelegate`,
// and the log they write each event to.
//
// "dtp1" (0x6474_7031): RecordingProcessListener, which logs every event as it hears it.
// "dtp2" (0x6474_7032): FirstHoldingProcessListener and SecondHoldingProcessListener, which hold
// the stop request until the test releases them.
// "dtp3" (0x6474_7033): the two holding listeners and ThirdHoldingProcessListener.
// "dtpi" (0x6474_7069): FirstInitializingProcessListener, SecondInitializingProcessListener and
// ThirdInitializingProcessListener, which log their init() as well as every event.
// "dtpd" (0x6474_7064): EmptyProcessListener, implementing no method at all, and
// RecordingProcessListener.
// "dtpe" (0x6474_7065): no records.

import LinkerSets
import ProcessListeners
import Synchronization

/// A gate a test opens: whoever waits on it waits until it is open, and anyone who waits after it
/// opened goes straight through.
///
/// Behind a Mutex rather than in an actor: a listener opens one from whichever task tells it an
/// event, and the opening must not wait for a hop.
final class Gate: Sendable {
    private struct State {
        var isOpen = false
        var waiters: [CheckedContinuation<Void, Never>] = []
    }

    private let state = Mutex(State())

    /// Opens the gate, resuming everyone waiting on it.
    func open() {
        let waiters = state.withLock { state in
            state.isOpen = true
            defer { state.waiters = [] }
            return state.waiters
        }
        for waiter in waiters { waiter.resume() }
    }

    /// Returns once the gate is open.
    func wait() async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let isOpen = state.withLock { state in
                if !state.isOpen { state.waiters.append(continuation) }
                return state.isOpen
            }
            if isOpen { continuation.resume() }
        }
    }
}

/// The events one test's listeners heard, in the order they heard them, and the gates that test
/// opens.
///
/// Each test runs the lifecycle with a log of its own as ``current``, which the listeners' event
/// methods inherit, as tasks the lifecycle starts, so tests that run at once never share a log.
final class ProcessEventLog: Sendable {
    /// The log of the test running the lifecycle whose listener is asking.
    @TaskLocal static var current: ProcessEventLog?

    private struct State {
        var entries: [String] = []
        /// A gate per entry, opened when it is recorded.
        var recorded: [String: Gate] = [:]
        /// A gate per holding listener, which the test opens to let it finish the stop request.
        var releases: [String: Gate] = [:]
    }

    private let state = Mutex(State())

    /// Every entry so far, in order.
    var entries: [String] {
        state.withLock { $0.entries }
    }

    /// Appends `entry`, opening the gate of anyone waiting for it.
    func record(_ entry: String) {
        let gate = state.withLock { state in
            state.entries.append(entry)
            return state.recorded.gate(for: entry)
        }
        gate.open()
    }

    /// Returns once `entry` has been recorded.
    func awaitEntry(_ entry: String) async {
        await state.withLock { $0.recorded.gate(for: entry) }.wait()
    }

    /// Lets the holding listener named `name` finish the stop request.
    func release(_ name: String) {
        state.withLock { $0.releases.gate(for: name) }.open()
    }

    /// Returns once the holding listener named `name` has been released.
    func awaitRelease(_ name: String) async {
        await state.withLock { $0.releases.gate(for: name) }.wait()
    }
}

extension Dictionary where Key == String, Value == Gate {
    /// The gate of `key`, made the first time anyone asks.
    fileprivate mutating func gate(for key: String) -> Gate {
        if let gate = self[key] { return gate }
        let gate = Gate()
        self[key] = gate
        return gate
    }
}

/// Logs every event as it hears it: `start`, `stop <request>` and `exit`.
struct RecordingProcessListener: DistributedProcessDelegate {
    func processDidStart() async {
        ProcessEventLog.current?.record("start")
    }

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        ProcessEventLog.current?.record("stop \(request)")
    }

    func processWillExit() async {
        ProcessEventLog.current?.record("exit")
    }
}

/// A listener that holds the stop request until the test releases it by its name, logging
/// `<name> start`, `<name> stop <request>`, `<name> stopped` once released, and `<name> exit`.
protocol HoldingProcessListener: DistributedProcessDelegate {
    static var name: String { get }
}

extension HoldingProcessListener {
    func processDidStart() async {
        ProcessEventLog.current?.record("\(Self.name) start")
    }

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        guard let log = ProcessEventLog.current else { return }
        log.record("\(Self.name) stop \(request)")
        await log.awaitRelease(Self.name)
        log.record("\(Self.name) stopped")
    }

    func processWillExit() async {
        ProcessEventLog.current?.record("\(Self.name) exit")
    }
}

struct FirstHoldingProcessListener: HoldingProcessListener {
    static let name = "first"
}

struct SecondHoldingProcessListener: HoldingProcessListener {
    static let name = "second"
}

struct ThirdHoldingProcessListener: HoldingProcessListener {
    static let name = "third"
}

/// A listener that logs `<name> init` when it is created, then every event as `<name> <event>`.
protocol InitializingProcessListener: DistributedProcessDelegate {
    static var name: String { get }
}

extension InitializingProcessListener {
    func processDidStart() async {
        ProcessEventLog.current?.record("\(Self.name) start")
    }

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        ProcessEventLog.current?.record("\(Self.name) stop \(request)")
    }

    func processWillExit() async {
        ProcessEventLog.current?.record("\(Self.name) exit")
    }
}

struct FirstInitializingProcessListener: InitializingProcessListener {
    static let name = "first"

    init() {
        ProcessEventLog.current?.record("\(Self.name) init")
    }
}

// A final class isolated to the main actor, its init() too: a listener may be a struct or a class,
// and its init() isolated, and the lifecycle creates each with init().
@MainActor
final class SecondInitializingProcessListener: InitializingProcessListener {
    nonisolated static let name = "second"

    init() {
        ProcessEventLog.current?.record("\(Self.name) init")
    }
}

// Suspends in its init(), which meets the requirement: the lifecycle awaits each init().
struct ThirdInitializingProcessListener: InitializingProcessListener {
    static let name = "third"

    init() async {
        await Task.yield()
        ProcessEventLog.current?.record("\(Self.name) init")
    }
}

/// Implements no method: it hears every event through the protocol's empty defaults.
struct EmptyProcessListener: DistributedProcessDelegate {}

enum FixtureProcessListenerRecords {
    @LinkerSetEntry(kind: 0x6474_7031)  // "dtp1"
    static let recording: any DistributedProcessDelegate.Type = RecordingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7032)  // "dtp2"
    static let firstHolding: any DistributedProcessDelegate.Type = FirstHoldingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7032)  // "dtp2"
    static let secondHolding: any DistributedProcessDelegate.Type = SecondHoldingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7033)  // "dtp3"
    static let firstOfThreeHolding: any DistributedProcessDelegate.Type = FirstHoldingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7033)  // "dtp3"
    static let secondOfThreeHolding: any DistributedProcessDelegate.Type = SecondHoldingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7033)  // "dtp3"
    static let thirdOfThreeHolding: any DistributedProcessDelegate.Type = ThirdHoldingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7069)  // "dtpi"
    static let firstInitializing: any DistributedProcessDelegate.Type = FirstInitializingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7069)  // "dtpi"
    static let secondInitializing: any DistributedProcessDelegate.Type = SecondInitializingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7069)  // "dtpi"
    static let thirdInitializing: any DistributedProcessDelegate.Type = ThirdInitializingProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7064)  // "dtpd"
    static let empty: any DistributedProcessDelegate.Type = EmptyProcessListener.self

    @LinkerSetEntry(kind: 0x6474_7064)  // "dtpd"
    static let recordingBesideEmpty: any DistributedProcessDelegate.Type = RecordingProcessListener.self
}
