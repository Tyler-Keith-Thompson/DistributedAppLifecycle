/// Makes a type one of the program's process listeners.
///
/// The type hears the events ``DistributedProcessLifecycle`` sends, through the
/// ``DistributedProcessDelegate`` methods it implements. One listener is created with `init()`, which
/// may be `async` or, in a type marked `@MainActor`, isolated to the main actor, when the lifecycle
/// starts running:
///
/// ```swift
/// @DistributedProcessDelegate
/// struct MetricsLifecycle {
///     func processDidReceiveStopRequest(_ request: StopRequest) async {
///         await metrics.flush()
///     }
/// }
/// ```
///
/// The macro conforms the type to ``DistributedProcessDelegate`` and writes a LinkerSets record of
/// kind `LifecycleKind.processDelegate` holding its type, which the lifecycle reads. Nothing else
/// registers it.
///
/// In a module built with `-default-isolation MainActor`, the marked type is nonisolated unless it
/// is marked `@MainActor` too, as it would be had it declared the conformance itself: the compiler
/// infers a type that conforms to a `Sendable` protocol nonisolated there. Its `static var`s are
/// then refused as shared mutable state.
///
/// It is a compile-time error to apply it to anything but a struct, an actor or a final class, to
/// one that declares initializers but no `init()` (a failable or throwing one doesn't count), to a
/// generic type, or to one declared inside a function, in a generic type's body, or in an extension
/// of one that names generic arguments (`extension Feature<Int>`) or has a `where` clause. The
/// macro reports each of these with its own error. A type declared in a plain `extension Feature`
/// of a generic type fails too, but inside the expansion, since that extension's syntax doesn't say
/// its type is generic.
@attached(peer)
@attached(extension, conformances: DistributedProcessDelegate)
public macro DistributedProcessDelegate() = #externalMacro(module: "DistributedAppLifecycleMacros", type: "DistributedProcessDelegateMacro")
