// The control for process listeners: a module that marks them depends on ProcessListeners alone,
// and the macros' plugin comes with it.
import ProcessListeners

@DistributedProcessDelegate
struct MetricsLifecycle {
    func processDidReceiveStopRequest(_ request: StopRequest) async {
        _ = request
    }
}

@DistributedProcessDelegate
actor ConnectionLifecycle {
    var open = false

    func processDidStart() async {
        open = true
    }

    func processWillExit() async {
        open = false
    }
}

@DistributedProcessDelegate
final class CacheLifecycle {
    let name: String

    init() {
        name = "cache"
    }

    init(name: String) {
        self.name = name
    }
}

class BaseLifecycle {
    required init() {}
}

// Inherits its init() from the superclass.
@DistributedProcessDelegate
final class InheritingLifecycle: BaseLifecycle, @unchecked Sendable {}

// Isolated to the main actor, its init() too, which meets the async requirement.
@MainActor
@DistributedProcessDelegate
final class InterfaceLifecycle {
    var started = false

    init() {}

    func processDidStart() async {
        started = true
    }
}

// Suspends in its init(), which meets the async requirement.
@DistributedProcessDelegate
struct ConfigurationLifecycle {
    let name: String

    init() async {
        name = "configuration"
    }
}

// Declares the conformance itself.
@DistributedProcessDelegate
struct DeclaringLifecycle: DistributedProcessDelegate {}

enum Features {
    @DistributedProcessDelegate
    struct NestedLifecycle {}
}

let lifecycle = DistributedProcessLifecycle()
