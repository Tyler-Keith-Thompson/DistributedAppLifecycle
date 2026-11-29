// Process listeners in a module built with `-default-isolation MainActor`, type-checked as such a
// module is. The two unmarked ones are nonisolated there, as any type conforming to a Sendable
// protocol is (ProcessDefaultIsolationStaticVar). The one marked `@MainActor` is isolated to the
// main actor, init() included, which only an async requirement lets witness the protocol's init(),
// and so it can hold a `static var`.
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
    static var runs = 0
    var started = false

    init() {
        Self.runs += 1
    }

    func processDidStart() async {
        started = true
    }
}

let lifecycle = DistributedProcessLifecycle()
