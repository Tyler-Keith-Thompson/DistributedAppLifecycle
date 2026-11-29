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
L = "DelegateListenerMacro.swift"
D = "DelegateListenerDiagnostic.swift"
R = "LifecycleListenerRecordMacro.swift"
A = "DelegateDistributingMacro.swift"
AE = "DistributeAppDelegatesMacro.swift"
B = "DelegateForwardingMacro.swift"
BE = "ForwardedToApplicationDelegatesMacro.swift"
FD = "ForwardedDelegate.swift"
FM = "ForwardedDelegateMethod.swift"
AD = "DelegateForwardingDiagnostic.swift"
K = "ForwardedDelegateMethod+AppKit.swift"
S = "ForwardedDelegateMethod+UIKitScene.swift"
SM = "DistributedSceneDelegateMacro.swift"
SA = "DistributeSceneDelegatesMacro.swift"
SB = "ForwardedToSceneDelegatesMacro.swift"
WK = "ForwardedDelegateMethod+WatchKit.swift"
P = "DistributedProcessDelegateMacro.swift"
PD = "ProcessListenerDiagnostic.swift"
AN = "MainActorListenerMacro.swift"
AND = "MainActorListenerDiagnostic.swift"
AA = "DistributedActivityDelegateMacro.swift"
AP = "DistributedAndroidApplicationDelegateMacro.swift"
WS = "DistributedWindowsSessionDelegateMacro.swift"

MUTANTS = [
    # AppKit: the listener records another kind, or the tables swap.
    Mutant("appkitkind", M, "LifecycleKind.macAppDelegate", "LifecycleKind.appDelegate", nth=1),
    Mutant("appkitdistributetable", AE, ".appKitApplication", ".uiKitApplication"),
    Mutant("appkitforwardtable", BE, ".appKitApplication", ".uiKitApplication"),
    Mutant("appkittable", FD, "ForwardedDelegateMethod.appKit", "ForwardedDelegateMethod.uiKit"),
    # AppKit: a notice or termination is missing from the table.
    Mutant("appkitdropsdidfinish", K, '"applicationDidFinishLaunching"', '"applicationDidFinishLaunchingX"'),
    Mutant("appkitdropswillterminate", K, '"applicationWillTerminate"', '"applicationWillTerminateX"'),
    Mutant("appkitdropsshouldterminate", K, '"applicationShouldTerminate"', '"applicationShouldTerminateX"'),
    Mutant("appkitdropsopen", K, '"open"', '"opening"'),
    # AppKit: open URLs is added to a delegate that doesn't declare it.
    Mutant("appkitaddsopen", K, "false", "true"),
    # AppKit: the notice parameter's type changes, or termination answers like a handled event.
    Mutant("appkitnoticetype", K, '"Foundation.Notification"', '"Notification"'),
    Mutant("appkitterminateanswer", K, ".shouldTerminate", ".handled"),
    # Records under another family's kind.
    Mutant("kind", M, "LifecycleKind.appDelegate", "LifecycleKind.sceneDelegate", nth=1),  # the first is in the doc comment
    # Records the type as another protocol's existential, or one a same-named type could shadow.
    Mutant("conformance", M, '"LifecycleListeners.DistributedApplicationDelegate"', '"DistributedApplicationDelegate"', nth=0),
    # Calls LinkerSets' own record macro, which writer modules can't see.
    Mutant("recordmacro", L, '"lifecycleListenerRecord"', '"linkerSetRecord"'),
    # The peer skips the listener checks, so LinkerSets records a struct or a non-final class.
    Mutant("peerchecks", L, "if let refusal = refusal(ofListener: declaration, attribute: node) { throw refusal.error }", "_ = node", mode="stmt"),
    # The extension is added to a class that declares the conformance already.
    Mutant("extensionprotocols", L, "!protocols.isEmpty", "true"),
    # A refused declaration gets an extension, and a second error.
    Mutant("extensionlistenerchecks", L, "refusal(ofListener: declaration, attribute: node) == nil", "true"),
    Mutant("extensionlinkersetschecks", L, "refusal(of: node, providingPeersOf: declaration, in: context) == nil", "true"),
    # The extension names the protocol without its module.
    Mutant("extensiontext", L, '"extension \\(type.trimmed): \\(raw: listenerProtocol) {}"', '"extension \\(type.trimmed): DistributedApplicationDelegate {}"'),
    # The record holds every listener as an application delegate.
    Mutant("requiredconformance", L, '"\\(raw: listenerProtocol)"', '"LifecycleListeners.DistributedApplicationDelegate"'),
    # Each refusal dropped.
    Mutant("notaclass", L, "declaration.as(ClassDeclSyntax.self)", 'declaration.as(ClassDeclSyntax.self) ?? ClassDeclSyntax(DeclSyntax("final class Stand: NSObject {}"))'),
    Mutant("notfinal", L, "listener.isFinal", "true"),
    Mutant("nosuperclass", L, "listener.inheritanceClause != nil", "true"),
    Mutant("noinitializer", L, "listener.hasInitializerWithoutArguments(mayBeAsync: false)", "true"),
    # An application delegate listener created with an async init(), which it can't be.
    Mutant("asyncinit", L, "listener.hasInitializerWithoutArguments(mayBeAsync: false)", "listener.hasInitializerWithoutArguments(mayBeAsync: true)"),
    # Refusals reported at the wrong node.
    Mutant("notfinalnode", L, "listener.classKeyword", "listener.name"),
    Mutant("notaclassnode", L, "DelegateListenerDiagnostic(.notAClass, macroName: macroName, delegate: delegate, at: declaration)", "DelegateListenerDiagnostic(.notAClass, macroName: macroName, delegate: delegate, at: attribute.attributeName)"),
    Mutant("noinitializernode", L, "DelegateListenerDiagnostic(.noInitializer, macroName: macroName, delegate: delegate, at: listener.name)", "DelegateListenerDiagnostic(.noInitializer, macroName: macroName, delegate: delegate, at: listener.classKeyword)"),
    Mutant("nosuperclassnode", L, "DelegateListenerDiagnostic(.noSuperclass, macroName: macroName, delegate: delegate, at: listener.name)", "DelegateListenerDiagnostic(.noSuperclass, macroName: macroName, delegate: delegate, at: listener.classKeyword)"),
    # `final` read as another modifier.
    Mutant("finalkeyword", L, "$0.name.tokenKind == .keyword(.final)", "$0.name.tokenKind == .keyword(.public)"),
    # A class with no initializers of its own is refused, or one with designated ones all accepted.
    Mutant("inheritsinit", L, "!initializers.contains(where: \\.isDesignated) || initializers.contains { $0.takesNoArguments(mayBeAsync: mayBeAsync) }", "initializers.contains { $0.takesNoArguments(mayBeAsync: mayBeAsync) }"),
    Mutant("declaresinit", L, "!initializers.contains(where: \\.isDesignated) || initializers.contains { $0.takesNoArguments(mayBeAsync: mayBeAsync) }", "!initializers.contains(where: \\.isDesignated)"),
    # Initializers inside `#if` go unseen.
    Mutant("ifconfig", L, "return members.initializers", "return []", mode="stmt"),
    # A convenience initializer counts as designated.
    Mutant("convenience", L, "$0.name.tokenKind == .keyword(.convenience)", "false"),
    # init?(), init() throws, init() async where it mustn't be, and init(name:) count as init().
    Mutant("failable", L, "optionalMark == nil", "true"),
    Mutant("throwing", L, "signature.effectSpecifiers?.throwsClause == nil", "true"),
    Mutant("async", L, "(mayBeAsync || signature.effectSpecifiers?.asyncSpecifier == nil)", "true"),
    Mutant("parameters", L, "signature.parameterClause.parameters.isEmpty", "true"),
    # A refusal's message names the macro other than as written, or says another refusal's words.
    Mutant("macroname", L, '"@" + attribute.attributeName.trimmedDescription', '"@" + attribute.attributeName.trimmedDescription + "()"'),
    Mutant("notfinalmessage", D, '"\'\\(macroName)\' applies to a final class: mark the class \'final\'"', '"\'\\(macroName)\' applies to a final class"'),
    Mutant("nosuperclassmessage", D, '"\'\\(macroName)\' applies to a subclass of NSObject: \\(delegate) is an NSObject"', '"\'\\(macroName)\' applies to a subclass of NSObject: an NSObject"'),
    # The refusals name an application delegate whatever the listener's delegate.
    Mutant("notaclassdelegate", D, '"\'\\(macroName)\' applies to a final class: \\(delegate) is an NSObject"', '"\'\\(macroName)\' applies to a final class: an application delegate is an NSObject"'),
    Mutant("noinitializermessage", D, '"\'\\(macroName)\' needs the class to have an \'init()\': each listener is created with it"', '"\'\\(macroName)\' needs the class to have an \'init()\'"'),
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
    Mutant("secondattribute", A, "!function.hasAttribute(named: forwarded.forwardingAttribute)", "true"),
    Mutant("noattribute", A, "ForwardedDelegateMethod(function, among: forwarded.methods) != nil", "false"),
    # Methods of another name or other labels are taken for forwarded ones.
    Mutant("anyname", FM, "method.baseName == function.name.text", "true"),
    Mutant("anylabels", FM, r"method.parameters.map(\.label) == labels", "true"),
    # A method dropped from the table, or one of its labels or names misspelled.
    Mutant("dropsnotice", FM, '.notice("applicationWillTerminate")', '.notice("applicationWillTerminateSoon")'),
    Mutant("didfinishlabel", FM, '.launch("didFinishLaunchingWithOptions")', '.launch("willFinishLaunchingWithOptions")'),
    Mutant("discardlabel", FM, '"didDiscardSceneSessions"', '"didDiscardSceneSession"'),
    # The launch methods don't answer, or the notices do.
    Mutant(
        "launchanswers", FM,
        '.application([Parameter(label: label, name: "launchOptions", type: "[UIKit.UIApplication.LaunchOptionsKey: Any]?")], reply: .answer(.shouldContinue))',
        '.application([Parameter(label: label, name: "launchOptions", type: "[UIKit.UIApplication.LaunchOptionsKey: Any]?")], reply: .nothing)',
    ),
    Mutant("noticeanswers", FM, "Self(baseName: baseName, parameters: [.application], reply: .nothing)", "Self(baseName: baseName, parameters: [.application], reply: .answer(.shouldContinue))"),
    # The registration notices dropped from the table.
    Mutant("dropsregistered", FM, '"didRegisterForRemoteNotificationsWithDeviceToken"', '"didRegisterForRemoteNotificationsWithToken"'),
    Mutant("dropsfailedtocontinue", FM, '"didFailToContinueUserActivityWithType"', '"didFailToContinueUserActivity"'),
    Mutant("dropsdidupdate", FM, '"didUpdate"', '"didUpdateActivity"'),
    Mutant("dropsfailedtoregister", FM, '"didFailToRegisterForRemoteNotificationsWithError"', '"didFailToRegisterForRemoteNotifications"'),
    # A method that takes a completion handler dropped from the table, added to a delegate that
    # doesn't declare it, or replying as a notice.
    Mutant("dropsfetch", FM, '"fetchCompletionHandler"', '"fetchHandler"'),
    Mutant("addscompletionmethods", FM, "reply != .completionHandler", "true"),
    # nth 1 is the background session row's reply.
    Mutant("completionasnotice", FM, ".completionHandler", "ForwardedDelegateMethod.Reply.nothing", nth=1),
    # A handled event combined as "should continue", or either rule assuming the other's answer
    # for a delegate without the method. nth 1 is open URL's row (0 is the switch's pattern).
    Mutant("openurlrule", FM, ".handled", "ForwardedDelegateMethod.Answer.shouldContinue", nth=2),
    # `String(true)` and `String(false)` keep each mutant's new text apart from the other's old.
    Mutant("handledwithoutmethod", FM, '"false"', "String(true)"),
    Mutant("continuewithoutmethod", FM, '"true"', "String(false)"),
    # The added method loses its return type, or the call loses the app's answer or its labels.
    Mutant("synthesizedreturn", FM, '" -> \\(answer.type)"', '""'),
    Mutant("forwardingappanswer", FM, r'["appAnswer: \(appAnswer.text)"]', "[]"),
    Mutant("forwardingterminateparty", FM, 'passesDelegate ? ["from: self"] : []', "[]"),
    Mutant("forwardingappbody", FM, r'["appBody: \(appBody.text)"]', "[]"),
    Mutant("forwardinglabels", FM, 'parameter.label == "_"', "true"),
    # The body drops the app's own body, answers false for a method with none, or ignores the
    # app's answer. `[]` and `Array(names)` keep each mutant's text apart from the others'.
    Mutant("dropsappbody", B, r'function.body?.statements.map(\.trimmed) ?? ["\(raw: answer.withoutMethod)"]', "[]"),
    Mutant("missingbodyanswer", B, r'["\(raw: answer.withoutMethod)"]', '["true"]'),
    Mutant(
        "appanswernotused", B,
        "method.forwarding(to: forwarded.listeners, arguments: names, appAnswer: appAnswer, appBody: appBody)",
        'method.forwarding(to: forwarded.listeners, arguments: Array(names), appAnswer: .identifier("true"), appBody: appBody)',
    ),
    # The body passes the parameters in the wrong order, or the label for the name.
    Mutant("parameterorder", FM, "zip(parameters, arguments)", "zip(parameters, arguments.reversed())"),
    Mutant("labelforname", B, "parameter.secondName ?? parameter.firstName", "parameter.firstName"),
    # A launch method or a completion method runs its body as if it were a notice. (FM's
    # noticeanswers plants the reverse.)
    Mutant("answerasnotice", B, "method.reply", "ForwardedDelegateMethod.Reply.nothing"),
    # A completion method's body dropped, or given its first parameter rather than the handler.
    # (labelforname gives the handler another name than the app's.)
    Mutant("completiondropsbody", B, r"function.body?.statements.map(\.trimmed) ?? []", "[]", nth=0),
    Mutant(
        "completionfirstparameter", B,
        'zip(names, parameters).map { name, parameter in "_ \\(name.text): \\(parameter.type.trimmedDescription)" }.last',
        'zip(names, parameters).map { name, parameter in "_ \\(name.text): \\(parameter.type.trimmedDescription)" }.first',
    ),
    # An async spelling matched whatever its effects (the synchronous didReceiveRemoteNotification
    # then gets the async fetch's body), added to a delegate that doesn't declare it, or not
    # forwarded at all.
    Mutant("asyncanyeffects", FM, "method.reply.isAsynchronous == function.isAsynchronous", "true"),
    Mutant("addsasyncmethods", FM, "!reply.isAsynchronous", "true"),
    Mutant("asyncfetchnotasync", FM, '.asynchronous(returning: "UIKit.UIBackgroundFetchResult")', "ForwardedDelegateMethod.Reply.completionHandler"),
    # An async spelling's body dropped, its return type lost, or the forwarding's answer not
    # returned.
    Mutant("asyncdropsbody", B, r"function.body?.statements.map(\.trimmed) ?? []", "[]", nth=1),
    Mutant("asyncreturnclause", B, 'function.signature.returnClause.map { " " + $0.trimmedDescription } ?? ""', '""'),
    Mutant("asyncnotreturned", B, r'"return await \(forwarding)"', r'"await \(forwarding)"'),
    # A notice drops the app's body, doesn't call it, or doesn't call the listeners.
    Mutant("noticedropsbody", B, "!body.statements.isEmpty", "false"),
    Mutant("noticebodynotcalled", B, r'"\(appBody)()"', '"()"'),
    Mutant("emptynoticenoforwarding", B, "listenerStatements", "[CodeBlockItemSyntax]()", nth=1),
    Mutant("noticenoforwarding", B, "listenerStatements", "[CodeBlockItemSyntax]()", nth=2),
    Mutant("unchangednoforwarding", FM, r'["\(forwarding)"]', "[CodeBlockItemSyntax]()"),
    # An unnamed parameter is accepted, or the attribute applies to any method.
    Mutant("unnamedaccepted", B, "name.tokenKind != .wildcard", "true"),
    Mutant("anymethod", B, "ForwardedDelegateMethod(function, among: forwarded.methods)", "ForwardedDelegateMethod(function, among: forwarded.methods) ?? forwarded.methods.first"),
    # Refusals say less than they should, or are warnings.
    Mutant("forwardingnotaclassmessage", AD, "\"'\\(macroName)' applies to a class: \\(forwarded.delegate) is an NSObject\"", "\"'\\(macroName)' applies to a class\""),
    Mutant("unnamedmessage", AD, "\"'\\(macroName)' needs the parameter named: the listeners get it too\"", "\"'\\(macroName)' needs the parameter named\""),
    Mutant("notforwardedmessage", AD, "\"'\\(macroName)' applies to \\(forwarded.method) that '@\\(forwarded.distributingMacro)' forwards\"", "\"'\\(macroName)' applies to a method\""),
    Mutant("forwardingseverity", AD, ".error", ".warning"),
    # The distributing macro adds no stored members, or the added methods lose their availability
    # or carry another attribute.
    Mutant("nostoredmembers", A, "return storedMembers + addedMethods", "return addedMethods", mode="stmt"),
    Mutant("noavailability", FM, r'[availability].compactMap(\.self)', "[String]()"),
    Mutant("fixedattribute", FM, r'"@\(attribute)"', '"@ForwardedToApplicationDelegates"'),
    # Scenes: the listener records another kind or protocol, or names an application delegate.
    Mutant("scenekind", SM, "LifecycleKind.sceneDelegate", "LifecycleKind.appDelegate", nth=1),
    Mutant("sceneconformance", SM, '"LifecycleListeners.DistributedSceneDelegate"', '"LifecycleListeners.DistributedApplicationDelegate"'),
    Mutant("scenedelegatedescription", SM, '"a scene delegate"', '"an application delegate"'),
    # Scenes: the macros read the application delegate's table.
    Mutant("scenedistributetable", SA, ".uiKitScene", ".uiKitApplication"),
    Mutant("sceneforwardtable", SB, ".uiKitScene", ".uiKitApplication"),
    Mutant("scenetable", FD, "ForwardedDelegateMethod.uiKitScene", "ForwardedDelegateMethod.uiKit"),
    # Scenes: the forwarding reaches another receiver, the storage is missing, or the attribute
    # and refusals say the application delegate's words.
    Mutant("scenelisteners", FD, '"self._sceneDelegateListeners"', '"self"'),
    Mutant("scenenostorage", FD, '["private var _sceneDelegateListeners: LifecycleListeners.SceneDelegateListeners = LifecycleListeners.SceneDelegateListeners()"]', "[String]()"),
    Mutant("sceneattribute", FD, '"ForwardedToSceneDelegates"', '"ForwardedToApplicationDelegates"'),
    Mutant("scenedistributingname", FD, '"DistributeSceneDelegates"', '"DistributeAppDelegates"'),
    Mutant("scenedelegateword", FD, '"a scene\'s delegate"', '"the app\'s delegate"'),
    Mutant("scenemethodword", FD, '"a scene delegate method"', '"an application delegate method"'),
    # Scenes: a method dropped from the table, misspelled, answering, or added on every OS release.
    Mutant("scenedropsconnect", S, '"willConnectTo"', '"willConnectAt"'),
    Mutant("scenedropsdisconnect", S, '"sceneDidDisconnect"', '"sceneDidDisconnectX"'),
    # Scenes: connecting creates no listeners, or disconnecting releases none, or either happens on
    # the wrong side of the forwarding.
    Mutant("sceneconnectcreatesnone", S, ".createdBefore", "ForwardedDelegateMethod.ListenerLifetime.unchanged"),
    Mutant("scenedisconnectreleasesnone", S, ".releasedAfter", "ForwardedDelegateMethod.ListenerLifetime.unchanged"),
    Mutant("sceneconnectafter", FM, r'["\(raw: listeners).connect()", "\(forwarding)"]', r'["\(forwarding)", "\(raw: listeners).connect()"]'),
    Mutant("scenereleasebefore", FM, r'["\(forwarding)", "\(raw: listeners).disconnect()"]', r'["\(raw: listeners).disconnect()", "\(forwarding)"]'),
    Mutant("scenedropsopenurl", S, '"openURLContexts"', '"openURLContext"'),
    Mutant("scenedropscontinue", S, '"continue"', '"continuing"'),
    Mutant("scenedropsgeometry", S, '"didUpdateEffectiveGeometry"', '"didUpdateGeometry"'),
    Mutant("scenegeometryavailability", S, '"@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)"', "nil"),
    Mutant("sceneparametertype", S, '"UIKit.UIScene"', '"UIScene"'),
    Mutant("scenenoticeanswers", S, "Self(baseName: baseName, parameters: [.scene], reply: .nothing, listenerLifetime: listenerLifetime)", "Self(baseName: baseName, parameters: [.scene], reply: .answer(.shouldContinue), listenerLifetime: listenerLifetime)"),
    Mutant("scenemethodanswers", S, 'Self(baseName: "scene", parameters: [.scene] + parameters, reply: .nothing, listenerLifetime: listenerLifetime)', 'Self(baseName: "scene", parameters: [.scene] + parameters, reply: .answer(.handled), listenerLifetime: listenerLifetime)'),
    # watchOS: the listener records another kind, or the tables swap.
    Mutant("watchkind", M, "LifecycleKind.watchAppDelegate", "LifecycleKind.macAppDelegate", nth=1),  # the first is in the doc comment
    Mutant("watchdistributetable", AE, ".watchKitApplication", ".uiKitApplication"),
    Mutant("watchforwardtable", BE, ".watchKitApplication", ".uiKitApplication"),
    Mutant("watchtable", FD, "ForwardedDelegateMethod.watchKit", "ForwardedDelegateMethod.appKit"),
    # watchOS: a method dropped from the table, given the wrong shape, or answering.
    Mutant("watchdropsnotice", WK, '"applicationWillEnterForeground"', '"applicationWillEnterForegroundSoon"'),
    Mutant("watchdropshandle", WK, '"handle"', '"handleBackgroundTasks"'),
    Mutant("watchhandletype", WK, '"Set<WatchKit.WKRefreshBackgroundTask>"', '"Set<WKRefreshBackgroundTask>"'),
    Mutant("watchhandleanswers", WK, ".nothing", "ForwardedDelegateMethod.Reply.answer(.handled)", nth=0),
    Mutant("watchnoticeanswers", WK, ".nothing", "ForwardedDelegateMethod.Reply.answer(.shouldContinue)", nth=1),
    Mutant("watchnoticetakesapplication", WK, "[]", '[Parameter(label: "_", name: "application", type: "WatchKit.WKApplication")]'),
    # watchOS: the other handle(_:) methods taken for the background tasks' one, or a spelling of it
    # with its modules not.
    Mutant("watchhandlenotoverloaded", WK, "true", "false", nth=0),  # the second is passesDelegate
    Mutant("overloadignorestypes", FM, r"(!method.isOverloaded || method.parameters.map(\.unqualifiedType) == types)", "true"),
    Mutant("unqualifiedkeepsqualifiers", FM, "!kinds.isQualifier(at: $0)", "true"),
    Mutant("unqualifiedkeepsperiods", FM, "!kinds.isQualifier(at: $0 - 1)", "true"),
    # @DistributedProcessDelegate: another kind, protocol or record macro.
    Mutant("processkind", P, "LifecycleKind.processDelegate", "LifecycleKind.appDelegate", nth=1),  # the first is in the doc comment
    Mutant("processprotocol", P, '"ProcessListeners.DistributedProcessDelegate"', '"DistributedProcessDelegate"'),
    Mutant("processrecordmacro", P, '"processListenerRecord"', '"lifecycleListenerRecord"'),
    # Its refusals skipped, or the extension added to a refused declaration.
    Mutant("processpeerchecks", P, "if let refusal = refusal(ofListener: declaration, attribute: node) { throw refusal.error }", "_ = node", mode="stmt"),
    Mutant("processextensionprotocols", P, "!protocols.isEmpty", "true"),
    Mutant("processextensionchecks", P, "refusal(ofListener: declaration, attribute: node) == nil", "true"),
    Mutant("processextensionlinkersetschecks", P, "refusal(of: node, providingPeersOf: declaration, in: context) == nil", "true"),
    # A kind of declaration refused or let through.
    Mutant("processrefusesstruct", P, "if let structure = self.as(StructDeclSyntax.self) { return structure }", "_ = self", mode="stmt"),
    Mutant("processrefusesactor", P, "if let actor = self.as(ActorDeclSyntax.self) { return actor }", "_ = self", mode="stmt"),
    Mutant("processrefusesclass", P, "return self.as(ClassDeclSyntax.self)", "return nil", mode="stmt"),
    Mutant("processnotfinal", P, "!listener.isFinal", "false"),
    Mutant("processnoinitializer", P, "listener.hasInitializerWithoutArguments(mayBeAsync: true)", "true"),
    # An init() async refused, though it meets the requirement.
    Mutant("processasyncinit", P, "listener.hasInitializerWithoutArguments(mayBeAsync: true)", "listener.hasInitializerWithoutArguments(mayBeAsync: false)"),
    # A refusal pointing elsewhere.
    Mutant("processnotfinalnode", P, "listener.classKeyword", "listener.name"),
    Mutant("processnoinitializernode", P, "ProcessListenerDiagnostic(.noInitializer, macroName: macroName, at: listener.name)", "ProcessListenerDiagnostic(.noInitializer, macroName: macroName, at: declaration)"),
    # The messages.
    Mutant("processnotatypemessage", PD, '"\'\\(macroName)\' applies to a struct, an actor or a final class: each listener is created with \'init()\'"', '"\'\\(macroName)\' applies to a struct, an actor or a final class"'),
    Mutant("processnotfinalmessage", PD, '"\'\\(macroName)\' applies to a struct, an actor or a final class: mark the class \'final\'"', '"\'\\(macroName)\' applies to a struct, an actor or a final class"'),
    Mutant("processnoinitializermessage", PD, '"\'\\(macroName)\' needs the type to have an \'init()\': each listener is created with it"', '"\'\\(macroName)\' needs the type to have an \'init()\'"'),
    Mutant("processseverity", PD, ".error", ".warning"),
    # Android: the listeners record another kind, conform to another protocol, or use another
    # record macro.
    Mutant("activitykind", AA, "LifecycleKind.activityDelegate", "LifecycleKind.androidApplicationDelegate", nth=1),  # the first is in the doc comment
    Mutant("androidapplicationkind", AP, "LifecycleKind.androidApplicationDelegate", "LifecycleKind.activityDelegate", nth=1),
    Mutant("activityprotocol", AA, '"AndroidListeners.DistributedActivityDelegate"', '"DistributedActivityDelegate"'),
    Mutant("androidrecordmacro", AP, '"androidListenerRecord"', '"lifecycleListenerRecord"'),
    Mutant("activityrecordmacro", AA, '"androidListenerRecord"', '"lifecycleListenerRecord"'),
    Mutant("androidextensionprotocols", AN, "!protocols.isEmpty", "true"),
    Mutant("androidextensionchecks", AN, "refusal(ofListener: declaration, attribute: node) == nil", "true"),
    # A kind of declaration refused or let through.
    Mutant("androidrefusesstruct", AN, "if let structure = self.as(StructDeclSyntax.self) { return structure }", "_ = self", mode="stmt"),
    Mutant("androidrefusesclass", AN, "return self.as(ClassDeclSyntax.self)", "return nil", mode="stmt"),
    Mutant("androidnotfinal", AN, "!listener.isFinal", "false"),
    Mutant("androidnoinitializer", AN, "listener.hasInitializerWithoutArguments(mayBeAsync: false)", "true"),
    # An init() async accepted, though listeners are created synchronously.
    Mutant("androidasyncinit", AN, "listener.hasInitializerWithoutArguments(mayBeAsync: false)", "listener.hasInitializerWithoutArguments(mayBeAsync: true)"),
    Mutant("androidnotfinalnode", AN, "listener.classKeyword", "listener.name"),
    # The messages.
    Mutant("androidnotastructmessage", AND, '"\'\\(macroName)\' applies to a struct or a final class: each listener is created with \'init()\' on the main actor"', '"\'\\(macroName)\' applies to a struct or a final class"'),
    Mutant("androidnotfinalmessage", AND, '"\'\\(macroName)\' applies to a struct or a final class: mark the class \'final\'"', '"\'\\(macroName)\' applies to a struct or a final class"'),
    Mutant("androidseverity", AND, ".error", ".warning"),
    # Windows sessions: the listener records another kind, conforms to another protocol, or uses
    # another record macro.
    Mutant("windowssessionkind", WS, "LifecycleKind.windowsSessionDelegate", "LifecycleKind.androidApplicationDelegate", nth=1),  # the first is in the doc comment
    Mutant("windowssessionprotocol", WS, '"WindowsListeners.DistributedWindowsSessionDelegate"', '"DistributedWindowsSessionDelegate"'),
    Mutant("windowssessionrecordmacro", WS, '"windowsListenerRecord"', '"androidListenerRecord"'),
]
