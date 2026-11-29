import ProcessListeners

@DistributedProcessDelegate
struct MetricsLifecycle {
    let name: String

    init(name: String) {
        self.name = name
    }
}
