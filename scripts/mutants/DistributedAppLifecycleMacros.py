# Planted bugs for the DistributedAppLifecycleMacros plugin; run with
# `just mutate DistributedAppLifecycleMacros`. See scripts/mutate.py.
#
# Each mutant is Mutant(name, file, old, new), where `old` occurs once in
# Sources/DistributedAppLifecycleMacros/<file> (or `nth=` picks one), and mode="stmt" replaces whole
# statements rather than an expression. Every mutant must be caught; one that survives needs a
# test, or a note here saying why it is equivalent to the original.
#
# The expansion tests catch them all. Tests/CompileFailures pins the same refusals as the compiler
# reports them, but runs under Bazel only, so it isn't among the TESTS here.
#
# Known equivalent mutants (they survive by design): none. (.notAClass pointing at the attribute
# rather than the declaration would be one, as a declaration starts at its attributes, so
# notaclassnode points it at the attribute's name instead.)

TESTS = ["DistributedAppLifecycleMacrosTests"]

M = "DistributedAppDelegateMacro.swift"
D = "DistributedAppDelegateDiagnostic.swift"
R = "LifecycleListenerRecordMacro.swift"
A = "DistributeAppDelegatesMacro.swift"
B = "ForwardedToApplicationDelegatesMacro.swift"
FM = "ForwardedApplicationDelegateMethod.swift"
AD = "DistributeAppDelegatesDiagnostic.swift"

MUTANTS = [
    # Records under another family's kind.
    Mutant("kind", M, "LifecycleKind.appDelegate", "LifecycleKind.sceneDelegate", nth=1),  # the first is in the doc comment
    # Records the type as another protocol's existential, or one a same-named type could shadow.
    Mutant("conformance", M, '"LifecycleListeners.DistributedApplicationDelegate"', '"DistributedApplicationDelegate"'),
    # Calls LinkerSets' own record macro, which writer modules can't see.
    Mutant("recordmacro", M, '"lifecycleListenerRecord"', '"linkerSetRecord"'),
    # The peer skips the listener checks, so LinkerSets records a struct or a non-final class.
    Mutant("peerchecks", M, "if let refusal = refusal(ofListener: declaration, attribute: node) { throw refusal.error }", "_ = node", mode="stmt"),
    # The extension is added to a class that declares the conformance already.
    Mutant("extensionprotocols", M, "!protocols.isEmpty", "true"),
    # A refused declaration gets an extension, and a second error.
    Mutant("extensionlistenerchecks", M, "refusal(ofListener: declaration, attribute: node) == nil", "true"),
    Mutant("extensionlinkersetschecks", M, "refusal(of: node, providingPeersOf: declaration, in: context) == nil", "true"),
    # The extension names the protocol without its module.
    Mutant(
        "extensiontext", M,
        '"extension \\(type.trimmed): LifecycleListeners.DistributedApplicationDelegate {}"',
        '"extension \\(type.trimmed): DistributedApplicationDelegate {}"',
    ),
    # Each refusal dropped.
    Mutant("notaclass", M, "declaration.as(ClassDeclSyntax.self)", 'declaration.as(ClassDeclSyntax.self) ?? ClassDeclSyntax(DeclSyntax("final class Stand: NSObject {}"))'),
    Mutant("notfinal", M, "listener.isFinal", "true"),
    Mutant("nosuperclass", M, "listener.inheritanceClause != nil", "true"),
    Mutant("noinitializer", M, "listener.hasInitializerWithoutArguments", "true"),
    # Refusals reported at the wrong node.
    Mutant("notfinalnode", M, "listener.classKeyword", "listener.name"),
    Mutant("notaclassnode", M, "DistributedAppDelegateDiagnostic(.notAClass, macroName: macroName, at: declaration)", "DistributedAppDelegateDiagnostic(.notAClass, macroName: macroName, at: attribute.attributeName)"),
    Mutant("noinitializernode", M, "DistributedAppDelegateDiagnostic(.noInitializer, macroName: macroName, at: listener.name)", "DistributedAppDelegateDiagnostic(.noInitializer, macroName: macroName, at: listener.classKeyword)"),
    Mutant("nosuperclassnode", M, "DistributedAppDelegateDiagnostic(.noSuperclass, macroName: macroName, at: listener.name)", "DistributedAppDelegateDiagnostic(.noSuperclass, macroName: macroName, at: listener.classKeyword)"),
    # `final` read as another modifier.
    Mutant("finalkeyword", M, "$0.name.tokenKind == .keyword(.final)", "$0.name.tokenKind == .keyword(.public)"),
    # A class with no initializers of its own is refused, or one with designated ones all accepted.
    Mutant("inheritsinit", M, "!initializers.contains(where: \\.isDesignated) || initializers.contains(where: \\.takesNoArguments)", "initializers.contains(where: \\.takesNoArguments)"),
    Mutant("declaresinit", M, "!initializers.contains(where: \\.isDesignated) || initializers.contains(where: \\.takesNoArguments)", "!initializers.contains(where: \\.isDesignated)"),
    # Initializers inside `#if` go unseen.
    Mutant("ifconfig", M, "return members.initializers", "return []", mode="stmt"),
    # A convenience initializer counts as designated.
    Mutant("convenience", M, "$0.name.tokenKind == .keyword(.convenience)", "false"),
    # init?(), init() throws and init(name:) count as init().
    Mutant("failable", M, "optionalMark == nil", "true"),
    Mutant("effects", M, "signature.effectSpecifiers == nil", "true"),
    Mutant("parameters", M, "signature.parameterClause.parameters.isEmpty", "true"),
    # A refusal's message names the macro other than as written, or says another refusal's words.
    Mutant("macroname", M, '"@" + attribute.attributeName.trimmedDescription', '"@" + attribute.attributeName.trimmedDescription + "()"'),
    Mutant("notfinalmessage", D, '"\'\\(macroName)\' applies to a final class: mark the class \'final\'"', '"\'\\(macroName)\' applies to a final class: an application delegate is an NSObject"'),
    Mutant("nosuperclassmessage", D, '"\'\\(macroName)\' applies to a subclass of NSObject: an application delegate is an NSObject"', '"\'\\(macroName)\' applies to a final class: an application delegate is an NSObject"'),
    Mutant("noinitializermessage", D, '"\'\\(macroName)\' needs the class to have an \'init()\': each listener is created with it, once"', '"\'\\(macroName)\' needs the class to have an \'init()\'"'),
    # A refusal reported as a warning, which lets the build go on without the record.
    Mutant("severity", D, ".error", ".warning"),
    # The record macro writes nothing.
    Mutant("recordforwarding", R, "LinkerSetRecordMacro.expansion(of: node, in: context)", "[]"),
    # @DistributeAppDelegates accepts a struct, or forwards a struct's methods.
    Mutant("forwardingnotaclass", A, "declaration.as(ClassDeclSyntax.self)", 'declaration.as(ClassDeclSyntax.self) ?? ClassDeclSyntax(DeclSyntax("class Stand {}"))'),
    Mutant("forwardingattributesonstruct", A, "declaration.is(ClassDeclSyntax.self)", "true"),
    # Adds a launch method the class declares, or none it doesn't.
    Mutant("synthesizesdeclared", A, "!declared.contains($0)", "true"),
    Mutant("synthesizesnone", A, "!declared.contains($0)", "false"),
    # A launch method inside `#if` goes unseen, so it is added a second time.
    Mutant("forwardingifconfig", A, "return members.functions", "return []", mode="stmt"),
    # A public class's added methods aren't public, or an internal one's are, or an open one's aren't.
    Mutant("publicmodifier", A, 'delegate.isPublic ? "public " : ""', '""'),
    Mutant("internalmodifier", A, 'delegate.isPublic ? "public " : ""', '"public "'),
    Mutant("openisnotpublic", A, "[TokenKind.keyword(.public), .keyword(.open)]", "[TokenKind.keyword(.public)]"),
    # A method that carries the attribute already gets a second, or a declared method gets none.
    Mutant("secondattribute", A, "!function.hasAttribute(named: forwardingAttribute)", "true"),
    Mutant("noattribute", A, "ForwardedApplicationDelegateMethod(function) != nil", "false"),
    # Methods of other shapes are taken for launch methods.
    Mutant("anyname", FM, 'function.name.text == "application"', "true"),
    Mutant("anycount", FM, "labels.count == 2", "labels.count >= 2"),
    Mutant("anyfirstlabel", FM, 'labels[0] == "_"', "true"),
    # The two launch methods share a label, so one forwards as the other.
    Mutant("willfinishlabel", FM, '"willFinishLaunchingWithOptions"', '"didFinishLaunchingWithOptions"'),
    # The body drops the app's own body, answers false for a method with none, or ignores the
    # app's answer. `[]` and `names.first!` keep each mutant's text apart from the others'.
    Mutant("dropsappbody", B, r'function.body?.statements.map(\.trimmed) ?? ["true"]', "[]"),
    Mutant("missingbodyfalse", B, '["true"]', '["false"]'),
    Mutant(
        "appanswernotused", B,
        "method.forwarding(application: names[0], launchOptions: names[1], appAnswer: appAnswer)",
        'method.forwarding(application: names.first!, launchOptions: names.last!, appAnswer: .identifier("true"))',
    ),
    # The body passes the launch options' name for the application, or the label for the name.
    Mutant("parameterorder", B, "names[0]", "names[1]"),
    Mutant("labelforname", B, "parameter.secondName ?? parameter.firstName", "parameter.firstName"),
    # An unnamed parameter is accepted, or the attribute applies to any method.
    Mutant("unnamedaccepted", B, "name.tokenKind != .wildcard", "true"),
    Mutant("anymethod", B, "ForwardedApplicationDelegateMethod(function)", "Optional(ForwardedApplicationDelegateMethod(function) ?? .willFinishLaunching)"),
    # Refusals say less than they should, or are warnings.
    Mutant("forwardingnotaclassmessage", AD, "\"'\\(macroName)' applies to a class: the app's delegate is an NSObject\"", "\"'\\(macroName)' applies to a class\""),
    Mutant("unnamedmessage", AD, "\"'\\(macroName)' needs the parameter named: the listeners get it too\"", "\"'\\(macroName)' needs the parameter named\""),
    Mutant("notforwardedmessage", AD, '" or "', '", "'),
    Mutant("forwardingseverity", AD, ".error", ".warning"),
]
