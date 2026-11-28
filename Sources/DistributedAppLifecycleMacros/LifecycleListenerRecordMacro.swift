import LinkerSetsMacroSupport
import SwiftSyntax
import SwiftSyntaxMacros

// The listener macros' expansions call this record macro rather than LinkerSets' own
// #linkerSetRecord, so a module that marks listeners depends on LifecycleListeners alone and its
// build never loads LinkerSets' plugin.

/// `#lifecycleListenerRecord(kind:storing:)`: the record a listener macro writes, LinkerSets'
/// record expansion under this plugin's name.
public enum LifecycleListenerRecordMacro: DeclarationMacro {
    public static func expansion(
        of node: some FreestandingMacroExpansionSyntax,
        in context: some MacroExpansionContext
    ) throws -> [DeclSyntax] {
        try LinkerSetRecordMacro.expansion(of: node, in: context)
    }
}
