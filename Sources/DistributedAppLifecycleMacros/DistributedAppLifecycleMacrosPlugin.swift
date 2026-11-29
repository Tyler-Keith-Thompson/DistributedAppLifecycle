import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct DistributedAppLifecycleMacrosPlugin: CompilerPlugin {
    let providingMacros: [any Macro.Type] = [
        DistributedAppDelegateMacro.self,
        DistributeAppDelegatesMacro.self,
        ForwardedToApplicationDelegatesMacro.self,
        DistributedAppKitDelegateMacro.self,
        DistributeAppKitDelegatesMacro.self,
        ForwardedToAppKitDelegatesMacro.self,
        DistributedWatchKitDelegateMacro.self,
        DistributeWatchKitDelegatesMacro.self,
        ForwardedToWatchKitDelegatesMacro.self,
        DistributedSceneDelegateMacro.self,
        DistributeSceneDelegatesMacro.self,
        ForwardedToSceneDelegatesMacro.self,
        DistributedProcessDelegateMacro.self,
        DistributedActivityDelegateMacro.self,
        DistributedAndroidApplicationDelegateMacro.self,
        DistributedWindowsSessionDelegateMacro.self,
        LifecycleListenerRecordMacro.self,
    ]
}
