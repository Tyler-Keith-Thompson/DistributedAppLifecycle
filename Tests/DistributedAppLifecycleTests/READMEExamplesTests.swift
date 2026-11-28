// The README's examples, verbatim, so the README cannot drift from the code.

import DistributedAppLifecycle
import Testing

@Suite("README examples")
struct READMEExamplesTests {
    @Test("Usage")
    func usage() {
        // The LinkerSets kind of app delegate listeners' records: "dapd".
        #expect(LifecycleKind.appDelegate == 0x6461_7064)
    }
}
