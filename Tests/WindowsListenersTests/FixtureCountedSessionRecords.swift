// A session listener record under the tests' own kind "dtwr" (0x6474_7772) whose value is worked
// out each time its accessor is asked for it, counting the asks: so a test can tell whether a read
// went back to a record it had read already. Only SessionListenersTests reads "dtwr".

import Synchronization
import WindowsListeners

/// How many times the "dtwr" record's accessor has been asked for its value, in this process.
let countedSessionRecordReads = Atomic<Int>(0)

/// Counts its initializations.
final class CountedSessionListener: DistributedWindowsSessionDelegate {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

enum CountedSessionRecords {
    #windowsListenerRecord(kind: 0x6474_7772, storing: CountedSessionRecords.counting())  // "dtwr"

    /// CountedSessionListener's type, after counting one more read.
    static func counting() -> any DistributedWindowsSessionDelegate.Type {
        countedSessionRecordReads.add(1, ordering: .relaxed)
        return CountedSessionListener.self
    }
}
