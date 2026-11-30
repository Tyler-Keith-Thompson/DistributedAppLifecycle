// A record under the tests' own kind "dtlr" (0x6474_6C72) whose value is worked out each time its
// accessor is asked for it, counting the asks: so a test can tell whether a read went back to a
// record it had read already. Only ListenerFamilyTests reads "dtlr".

import LinkerSets
import Synchronization

/// How many times the "dtlr" record's accessor has been asked for its value, in this process.
let countedRecordReads = Atomic<Int>(0)

enum CountedRecords {
    #linkerSetRecord(kind: 0x6474_6C72, storing: CountedRecords.counting("counted"))  // "dtlr"

    /// `name`, after counting one more read.
    static func counting(_ name: String) -> String {
        countedRecordReads.add(1, ordering: .relaxed)
        return name
    }
}
