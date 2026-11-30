// A process listener record under the tests' own kind "dtpr" (0x6474_7072) whose value is worked
// out each time its accessor is asked for it, counting the asks: so a test can tell whether the
// lifecycle went back to a record it had read already. Only DistributedProcessLifecycleTests reads
// "dtpr".

import LinkerSets
import ProcessListeners
import Synchronization

/// How many times the "dtpr" record's accessor has been asked for its value, in this process.
let countedProcessRecordReads = Atomic<Int>(0)

/// Logs its init() as well as every event, as "counted ...".
struct CountedProcessListener: InitializingProcessListener {
    static let name = "counted"

    init() {
        ProcessEventLog.current?.record("\(Self.name) init")
    }
}

enum CountedProcessRecords {
    #linkerSetRecord(kind: 0x6474_7072, storing: CountedProcessRecords.counting())  // "dtpr"

    /// CountedProcessListener's type, after counting one more read.
    static func counting() -> any DistributedProcessDelegate.Type {
        countedProcessRecordReads.add(1, ordering: .relaxed)
        return CountedProcessListener.self
    }
}
