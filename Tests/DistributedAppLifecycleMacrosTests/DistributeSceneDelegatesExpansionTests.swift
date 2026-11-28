// What `@DistributeSceneDelegates` expands to: the scene's own listeners as a stored property, and
// every forwarded scene delegate method, a declared one keeping its body, run before the
// listeners; and what it and the `@ForwardedToSceneDelegates` it adds refuse. Each test is
// self-contained.

import DistributedAppLifecycleMacros
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing

@Suite("@DistributeSceneDelegates: expansions and refusals")
struct DistributeSceneDelegatesExpansionTests {
    @Test("A scene delegate that declares no forwarded method gains the listeners' storage and every method, the geometry change from iOS 26")
    func declaresNone() {
        let source = """
            @DistributeSceneDelegates
            final class SceneDelegate: UIResponder, UIWindowSceneDelegate {}
            """
        let expected = """
            final class SceneDelegate: UIResponder, UIWindowSceneDelegate {

                private var _sceneDelegateListeners: LifecycleListeners.SceneDelegateListeners = LifecycleListeners.SceneDelegateListeners()
                func scene(_ scene: UIKit.UIScene, willConnectTo session: UIKit.UISceneSession, options connectionOptions: UIKit.UIScene.ConnectionOptions) {
                    self._sceneDelegateListeners.connect()
                    self._sceneDelegateListeners.scene(scene, willConnectTo: session, options: connectionOptions)
                }
                func sceneDidDisconnect(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneDidDisconnect(scene)
                    self._sceneDelegateListeners.disconnect()
                }
                func sceneDidBecomeActive(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneDidBecomeActive(scene)
                }
                func sceneWillResignActive(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneWillResignActive(scene)
                }
                func sceneWillEnterForeground(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneWillEnterForeground(scene)
                }
                func sceneDidEnterBackground(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneDidEnterBackground(scene)
                }
                func scene(_ scene: UIKit.UIScene, openURLContexts urlContexts: Set<UIKit.UIOpenURLContext>) {
                    self._sceneDelegateListeners.scene(scene, openURLContexts: urlContexts)
                }
                func scene(_ scene: UIKit.UIScene, willContinueUserActivityWithType userActivityType: String) {
                    self._sceneDelegateListeners.scene(scene, willContinueUserActivityWithType: userActivityType)
                }
                func scene(_ scene: UIKit.UIScene, continue userActivity: Foundation.NSUserActivity) {
                    self._sceneDelegateListeners.scene(scene, continue: userActivity)
                }

                @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
                func windowScene(_ windowScene: UIKit.UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIKit.UIWindowScene.Geometry) {
                    self._sceneDelegateListeners.windowScene(windowScene, didUpdateEffectiveGeometry: previousEffectiveGeometry)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeSceneDelegates": MacroSpec(type: DistributeSceneDelegatesMacro.self),
                "ForwardedToSceneDelegates": MacroSpec(type: ForwardedToSceneDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("Declared methods keep their bodies, run before the listeners, with their own parameter names, and gain no twin")
    func declaredMethods() {
        let source = """
            @DistributeSceneDelegates
            final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
                var window: UIWindow?
                func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
                    guard let windowScene = scene as? UIWindowScene else { return }
                    window = UIWindow(windowScene: windowScene)
                }
                func sceneDidDisconnect(_ scene: UIScene) {}
                func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
                    open(contexts)
                }
                @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
                func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previous: UIWindowScene.Geometry) {
                    relayout()
                }
            }
            """
        let expected = """
            final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
                var window: UIWindow?
                func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
                    func __macro_local_7appBodyfMu_() {
                        guard let windowScene = scene as? UIWindowScene else {
                            return
                        }
                        window = UIWindow(windowScene: windowScene)
                    }
                    __macro_local_7appBodyfMu_()
                    self._sceneDelegateListeners.connect()
                    self._sceneDelegateListeners.scene(scene, willConnectTo: session, options: options)
                }
                func sceneDidDisconnect(_ scene: UIScene) {
                    self._sceneDelegateListeners.sceneDidDisconnect(scene)
                    self._sceneDelegateListeners.disconnect()
                }
                func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
                    func __macro_local_7appBodyfMu1_() {
                        open(contexts)
                    }
                    __macro_local_7appBodyfMu1_()
                    self._sceneDelegateListeners.scene(scene, openURLContexts: contexts)
                }
                @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
                func windowScene(_ windowScene: UIWindowScene, didUpdateEffectiveGeometry previous: UIWindowScene.Geometry) {
                    func __macro_local_7appBodyfMu2_() {
                        relayout()
                    }
                    __macro_local_7appBodyfMu2_()
                    self._sceneDelegateListeners.windowScene(windowScene, didUpdateEffectiveGeometry: previous)
                }

                private var _sceneDelegateListeners: LifecycleListeners.SceneDelegateListeners = LifecycleListeners.SceneDelegateListeners()
                func sceneDidBecomeActive(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneDidBecomeActive(scene)
                }
                func sceneWillResignActive(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneWillResignActive(scene)
                }
                func sceneWillEnterForeground(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneWillEnterForeground(scene)
                }
                func sceneDidEnterBackground(_ scene: UIKit.UIScene) {
                    self._sceneDelegateListeners.sceneDidEnterBackground(scene)
                }
                func scene(_ scene: UIKit.UIScene, willContinueUserActivityWithType userActivityType: String) {
                    self._sceneDelegateListeners.scene(scene, willContinueUserActivityWithType: userActivityType)
                }
                func scene(_ scene: UIKit.UIScene, continue userActivity: Foundation.NSUserActivity) {
                    self._sceneDelegateListeners.scene(scene, continue: userActivity)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeSceneDelegates": MacroSpec(type: DistributeSceneDelegatesMacro.self),
                "ForwardedToSceneDelegates": MacroSpec(type: ForwardedToSceneDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A public scene delegate's added methods are public, and the listeners' storage stays private")
    func publicDelegate() {
        let source = """
            @DistributeSceneDelegates
            public final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
                public func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {}
                public func sceneDidDisconnect(_ scene: UIScene) {}
                public func sceneDidBecomeActive(_ scene: UIScene) {}
                public func sceneWillResignActive(_ scene: UIScene) {}
                public func sceneWillEnterForeground(_ scene: UIScene) {}
                public func sceneDidEnterBackground(_ scene: UIScene) {}
                public func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {}
                public func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) {}
                public func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {}
            }
            """
        let expected = """
            public final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
                public func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
                    self._sceneDelegateListeners.connect()
                    self._sceneDelegateListeners.scene(scene, willConnectTo: session, options: connectionOptions)
                }
                public func sceneDidDisconnect(_ scene: UIScene) {
                    self._sceneDelegateListeners.sceneDidDisconnect(scene)
                    self._sceneDelegateListeners.disconnect()
                }
                public func sceneDidBecomeActive(_ scene: UIScene) {
                    self._sceneDelegateListeners.sceneDidBecomeActive(scene)
                }
                public func sceneWillResignActive(_ scene: UIScene) {
                    self._sceneDelegateListeners.sceneWillResignActive(scene)
                }
                public func sceneWillEnterForeground(_ scene: UIScene) {
                    self._sceneDelegateListeners.sceneWillEnterForeground(scene)
                }
                public func sceneDidEnterBackground(_ scene: UIScene) {
                    self._sceneDelegateListeners.sceneDidEnterBackground(scene)
                }
                public func scene(_ scene: UIScene, openURLContexts urlContexts: Set<UIOpenURLContext>) {
                    self._sceneDelegateListeners.scene(scene, openURLContexts: urlContexts)
                }
                public func scene(_ scene: UIScene, willContinueUserActivityWithType userActivityType: String) {
                    self._sceneDelegateListeners.scene(scene, willContinueUserActivityWithType: userActivityType)
                }
                public func scene(_ scene: UIScene, continue userActivity: NSUserActivity) {
                    self._sceneDelegateListeners.scene(scene, continue: userActivity)
                }

                private var _sceneDelegateListeners: LifecycleListeners.SceneDelegateListeners = LifecycleListeners.SceneDelegateListeners()

                @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
                public func windowScene(_ windowScene: UIKit.UIWindowScene, didUpdateEffectiveGeometry previousEffectiveGeometry: UIKit.UIWindowScene.Geometry) {
                    self._sceneDelegateListeners.windowScene(windowScene, didUpdateEffectiveGeometry: previousEffectiveGeometry)
                }
            }
            """

        assertMacroExpansion(
            source,
            expandedSource: expected,
            macroSpecs: [
                "DistributeSceneDelegates": MacroSpec(type: DistributeSceneDelegatesMacro.self),
                "ForwardedToSceneDelegates": MacroSpec(type: ForwardedToSceneDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A struct is refused, and its scene methods aren't forwarded: a scene's delegate is a class")
    func structRefused() {
        let source = """
            @DistributeSceneDelegates
            struct SceneDelegate {
                func sceneDidBecomeActive(_ scene: UIScene) {}
            }
            """
        let expected = """
            struct SceneDelegate {
                func sceneDidBecomeActive(_ scene: UIScene) {}
            }
            """
        let expectedMessage: String = "'@DistributeSceneDelegates' applies to a class: a scene's delegate is an NSObject"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: [
                "DistributeSceneDelegates": MacroSpec(type: DistributeSceneDelegatesMacro.self),
                "ForwardedToSceneDelegates": MacroSpec(type: ForwardedToSceneDelegatesMacro.self),
            ],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("The forwarding attribute on a scene method it doesn't forward is refused")
    func otherMethodRefused() {
        let source = """
            @ForwardedToSceneDelegates
            func scene(_ scene: UIScene, didUpdate userActivity: NSUserActivity) {}
            """
        let expected = """
            func scene(_ scene: UIScene, didUpdate userActivity: NSUserActivity) {}
            """
        let expectedMessage: String = "'@ForwardedToSceneDelegates' applies to a scene delegate method that '@DistributeSceneDelegates' forwards"
        let expectedLine: Int = 1
        let expectedColumn: Int = 1

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["ForwardedToSceneDelegates": MacroSpec(type: ForwardedToSceneDelegatesMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }

    @Test("A forwarded scene method whose scene has no name is refused, at the parameter")
    func unnamedParameterRefused() {
        let source = """
            @ForwardedToSceneDelegates
            func sceneDidBecomeActive(_: UIScene) {}
            """
        let expected = """
            func sceneDidBecomeActive(_: UIScene) {}
            """
        let expectedMessage: String = "'@ForwardedToSceneDelegates' needs the parameter named: the listeners get it too"
        let expectedLine: Int = 2
        let expectedColumn: Int = 27

        assertMacroExpansion(
            source,
            expandedSource: expected,
            diagnostics: [DiagnosticSpec(message: expectedMessage, line: expectedLine, column: expectedColumn)],
            macroSpecs: ["ForwardedToSceneDelegates": MacroSpec(type: ForwardedToSceneDelegatesMacro.self)],
            failureHandler: { Issue.record("\($0.message)") }
        )
    }
}
