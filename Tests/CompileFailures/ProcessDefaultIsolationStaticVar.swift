import ProcessListeners

// In a module built with `-default-isolation MainActor`, the compiler infers a type that conforms
// to a protocol refining SendableMetatype nonisolated, and DistributedProcessDelegate refines
// Sendable. The macro's conformance counts as the type's own, so the listener is nonisolated, as
// it would be with `struct MetricsLifecycle: DistributedProcessDelegate`, and its `static var` is
// shared mutable state. Marking the type `@MainActor` (AcceptedMainActorProcessDelegates) keeps it
// on the main actor.
@DistributedProcessDelegate
struct MetricsLifecycle {
    static var stops = 0

    func processDidReceiveStopRequest(_ request: StopRequest) async {
        _ = request
    }
}
