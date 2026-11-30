// Listener records under the tests' own kinds whose values are worked out each time their accessor
// is asked for them, counting the asks: so a test can tell whether a read went back to a record it
// had read already.
//
// "dtar" (0x6474_6172): CountedApplicationListener, read by ApplicationListenersTests alone.
// "dtav" (0x6474_6176): CountedActivityListener, read by ActivityListenersTests alone.

import AndroidListeners
import Synchronization

/// How many times the "dtar" record's accessor has been asked for its value, in this process.
let countedApplicationRecordReads = Atomic<Int>(0)

/// How many times the "dtav" record's accessor has been asked for its value, in this process.
let countedActivityRecordReads = Atomic<Int>(0)

/// Counts its initializations.
final class CountedApplicationListener: DistributedAndroidApplicationDelegate {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

/// Counts its initializations.
final class CountedActivityListener: DistributedActivityDelegate {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

enum CountedAndroidRecords {
    #androidListenerRecord(kind: 0x6474_6172, storing: CountedAndroidRecords.countingApplication())  // "dtar"

    #androidListenerRecord(kind: 0x6474_6176, storing: CountedAndroidRecords.countingActivity())  // "dtav"

    /// CountedApplicationListener's type, after counting one more read.
    static func countingApplication() -> any DistributedAndroidApplicationDelegate.Type {
        countedApplicationRecordReads.add(1, ordering: .relaxed)
        return CountedApplicationListener.self
    }

    /// CountedActivityListener's type, after counting one more read.
    static func countingActivity() -> any DistributedActivityDelegate.Type {
        countedActivityRecordReads.add(1, ordering: .relaxed)
        return CountedActivityListener.self
    }
}
