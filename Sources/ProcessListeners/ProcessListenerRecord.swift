// Re-exported because the listener macro's expansion names LinkerSetsRuntime's record type in the
// files that use it, and a module that marks listeners depends on this module alone.
@_exported import LinkerSetsRuntime

/// The record `@DistributedProcessDelegate` writes: one LinkerSets record of `kind` whose accessor
/// stores `value`.
///
/// The listener macro expands to it; code doesn't call it directly.
///
/// - Parameters:
///   - kind: The record's kind, as an integer literal.
///   - value: The value the record holds: a listener's metatype.
// A name of its own rather than LifecycleListeners' `lifecycleListenerRecord`, which expands the
// same way: a module importing both would find two macros of one name.
@freestanding(declaration)
public macro processListenerRecord<Value>(kind: UInt32, storing value: Value) = #externalMacro(module: "DistributedAppLifecycleMacros", type: "LifecycleListenerRecordMacro")
