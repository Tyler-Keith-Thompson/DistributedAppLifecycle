import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct DistributedAppLifecycleMacrosPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        DistributedAppDelegateMacro.self,
        DistributeAppDelegatesMacro.self,
        ForwardedToApplicationDelegatesMacro.self,
        LifecycleListenerRecordMacro.self,
    ]
}
