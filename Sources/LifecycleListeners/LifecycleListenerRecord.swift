// Re-exported because the listener macros' expansions name LinkerSetsRuntime's record type in the
// files that use them, and a module that marks listeners depends on this module alone.
@_exported import LinkerSetsRuntime

/// The record a listener macro such as `@DistributedAppDelegate` writes: one LinkerSets record of
/// `kind` whose accessor stores `value`.
///
/// The listener macros expand to it; code doesn't call it directly.
///
/// - Parameters:
///   - kind: The record's kind, as an integer literal.
///   - value: The value the record holds: a listener's metatype.
@freestanding(declaration)
public macro lifecycleListenerRecord<Value>(kind: UInt32, storing value: Value) = #externalMacro(module: "DistributedAppLifecycleMacros", type: "LifecycleListenerRecordMacro")
