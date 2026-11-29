// A listener marked with the macro, so its record carries the production kind: the expansion
// compiles, conforms the type and records it where DistributedProcessLifecycle() looks. No test
// runs that lifecycle in this process, which would trap the test runner's signals.

import ProcessListeners

@DistributedProcessDelegate
struct MarkedProcessListener {}

@DistributedProcessDelegate
actor MarkedProcessActorListener {}

@DistributedProcessDelegate
final class MarkedProcessClassListener {}
