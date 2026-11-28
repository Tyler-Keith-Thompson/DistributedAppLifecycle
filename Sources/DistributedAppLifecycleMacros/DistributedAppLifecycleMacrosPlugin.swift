import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct DistributedAppLifecycleMacrosPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [DistributedAppDelegateMacro.self, LifecycleListenerRecordMacro.self]
}
