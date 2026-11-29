import Foundation
import ProcessListeners

/// A process listener that writes each event it hears to standard output, one line each: `start`,
/// `stop <request>` (such as `stop sigterm`) and `exit`.
///
/// Nothing names it: an executable that links this module finds it through its record.
@DistributedProcessDelegate
struct ProcessEventPrinter {
    func processDidStart() async {
        write("start")
    }

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        write("stop \(request)")
    }

    func processWillExit() async {
        write("exit")
    }

    /// Writes `line` to standard output at once.
    // FileHandle rather than print: print buffers its output when standard output is a pipe, so a
    // process reading this one's output would see nothing until it exits.
    private func write(_ line: String) {
        FileHandle.standardOutput.write(Data((line + "\n").utf8))
    }
}
