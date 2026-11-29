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
        let group = ServiceGroup(configuration: ServiceGroupConfiguration(
            services: [lifecycle],
            logger: Logger(label: "ProcessLifecycleExample")
        ))
        try await group.run()
    }
}
