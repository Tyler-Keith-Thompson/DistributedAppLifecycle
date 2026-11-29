import Logging
import ProcessListeners
import ServiceLifecycle

@main
struct ProcessLifecycleExample {
    static func main() async throws {
        let lifecycle = ServiceGroupConfiguration.ServiceConfiguration(
            service: DistributedProcessLifecycle(),
            successTerminationBehavior: .gracefullyShutdownGroup
        )
        #if os(WASI)
        // WASI has no signals, so nothing outside the program asks it to stop: it runs its work
        // and ends, and the work's end shuts the group down.
        let work = ServiceGroupConfiguration.ServiceConfiguration(
            service: Work(),
            successTerminationBehavior: .gracefullyShutdownGroup
        )
        let services = [lifecycle, work]
        #else
        let services = [lifecycle]
        #endif
        let group = ServiceGroup(configuration: ServiceGroupConfiguration(
            services: services,
            logger: Logger(label: "ProcessLifecycleExample")
        ))
        try await group.run()
    }
}

#if os(WASI)
/// The program's work, of which this example has none.
struct Work: Service {
    func run() async {}
}
#endif
