// Process listeners isolated to the main actor, type-checked with `-default-isolation MainActor` as
// a module built that way is: their init() is isolated to the main actor, which only an async
// requirement lets witness the protocol's init().
import ProcessListeners

@DistributedProcessDelegate
struct MetricsLifecycle {
    let name: String

    init() {
        name = "metrics"
    }

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        _ = request
    }
}

@DistributedProcessDelegate
final class CacheLifecycle {
    let name: String

    init() {
        name = "cache"
    }

    func processWillExit() async {
        _ = name
    }
}

@MainActor
@DistributedProcessDelegate
final class WindowlessLifecycle {
    var started = false

    init() {}

    func processDidStart() async {
        started = true
    }
}

let lifecycle = DistributedProcessLifecycle()
