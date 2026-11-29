import ProcessListeners

final class Counter {
    var count = 0
}

// The lifecycle tells every listener an event at once, from tasks of its own, so a listener is
// Sendable: the compiler refuses the conformance the macro adds.
@DistributedProcessDelegate
struct MetricsLifecycle {
    let counter = Counter()
}
