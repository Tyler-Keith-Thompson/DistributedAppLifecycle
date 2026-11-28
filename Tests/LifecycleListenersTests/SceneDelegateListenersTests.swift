#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import LinkerSetsRuntime
import Testing
import UIKit

// Other tests call the same fixtures, so each test counts the calls and listeners it makes rather
// than reading the totals. Each scene is the test host's, the one it connected at launch: the
// listeners don't look at it, and a second SceneDelegateListeners stands for a second scene's
// delegate, as UIKit makes one delegate per scene.

@Suite("SceneDelegateListeners: one scene's listeners")
@MainActor
struct SceneDelegateListenersTests {
    @Test("A listener receives will-connect for a connecting scene, each listener once")
    func willConnectReachesEveryListener() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        let firstBefore = FirstSceneListener.calls[.willConnect, default: 0]
        let secondBefore = SecondSceneListener.calls[.willConnect, default: 0]
        let expectedCalls = 1

        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)

        #expect(FirstSceneListener.calls[.willConnect, default: 0] - firstBefore == expectedCalls)
        #expect(SecondSceneListener.calls[.willConnect, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Connecting creates one listener of each recorded type")
    func connectCreatesOneOfEachType() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        let firstBefore = FirstSceneListener.created.count
        let secondBefore = SecondSceneListener.created.count
        let expectedCreated = 1

        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)

        #expect(FirstSceneListener.created.count - firstBefore == expectedCreated)
        #expect(SecondSceneListener.created.count - secondBefore == expectedCreated)
    }

    @Test("Two scenes get listeners of their own, not shared instances")
    func scenesGetSeparateListeners() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let family = ListenerFamily<any DistributedSceneDelegate>(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E))  // "dtsn"
        var sut = SceneDelegateListeners(family: family)
        var otherScene = SceneDelegateListeners(family: family)
        let createdBefore = FirstSceneListener.created.count
        let expectedCreated = 2

        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        otherScene.connect()
        otherScene.scene(scene, willConnectTo: scene.session, options: .fixture)

        let actual = Set(FirstSceneListener.created[createdBefore...].compactMap(\.listener).map(ObjectIdentifier.init))
        #expect(actual.count == expectedCreated)
    }

    @Test("A scene's disconnect releases its listeners, and leaves another scene's")
    func disconnectReleasesOnlyThatScenesListeners() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let family = ListenerFamily<any DistributedSceneDelegate>(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E))  // "dtsn"
        var sut = SceneDelegateListeners(family: family)
        var otherScene = SceneDelegateListeners(family: family)
        let createdBefore = FirstSceneListener.created.count
        // A pool around each call, so nothing the call autoreleased keeps a listener alive past it.
        autoreleasepool { sut.connect(); sut.scene(scene, willConnectTo: scene.session, options: .fixture) }
        autoreleasepool { otherScene.connect(); otherScene.scene(scene, willConnectTo: scene.session, options: .fixture) }
        let created = Array(FirstSceneListener.created[createdBefore...])

        autoreleasepool { sut.sceneDidDisconnect(scene); sut.disconnect() }

        #expect(created.first?.listener == nil)
        #expect(created.last?.listener != nil)
        autoreleasepool { otherScene.sceneDidDisconnect(scene); otherScene.disconnect() }
        #expect(created.last?.listener == nil)
    }

    @Test("Disconnect reaches each listener once, before they're released")
    func disconnectReachesEveryListener() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        let firstBefore = FirstSceneListener.calls[.didDisconnect, default: 0]
        let secondBefore = SecondSceneListener.calls[.didDisconnect, default: 0]
        let expectedCalls = 1

        sut.sceneDidDisconnect(scene)
        sut.disconnect()

        #expect(FirstSceneListener.calls[.didDisconnect, default: 0] - firstBefore == expectedCalls)
        #expect(SecondSceneListener.calls[.didDisconnect, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Opening URLs reaches every listener of the scene once")
    func openURLContextsReachesEveryListener() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        let urlContexts: Set<UIOpenURLContext> = []
        let firstBefore = FirstSceneListener.calls[.openURLContexts, default: 0]
        let secondBefore = SecondSceneListener.calls[.openURLContexts, default: 0]
        let expectedCalls = 1

        sut.scene(scene, openURLContexts: urlContexts)

        #expect(FirstSceneListener.calls[.openURLContexts, default: 0] - firstBefore == expectedCalls)
        #expect(SecondSceneListener.calls[.openURLContexts, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Each event of a connected scene reaches both listeners once, and no other event does", arguments: SceneEvent.notices)
    func eachEventReachesEveryListener(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        let firstBefore = FirstSceneListener.calls
        let secondBefore = SecondSceneListener.calls
        let expectedCalls = 1
        let expectedOtherCalls = 0

        event.send(to: &sut, from: scene)

        for other in SceneEvent.allCases {
            let expected = other == event ? expectedCalls : expectedOtherCalls
            #expect(FirstSceneListener.calls[other, default: 0] - firstBefore[other, default: 0] == expected)
            #expect(SecondSceneListener.calls[other, default: 0] - secondBefore[other, default: 0] == expected)
        }
    }

    @Test("A geometry change reaches both listeners once, from iOS 26")
    func geometryChangeReachesEveryListener() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        let firstBefore = FirstSceneListener.calls[.didUpdateEffectiveGeometry, default: 0]
        let secondBefore = SecondSceneListener.calls[.didUpdateEffectiveGeometry, default: 0]
        let expectedCalls = 1

        if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, *) {
            sut.windowScene(scene, didUpdateEffectiveGeometry: scene.effectiveGeometry)

            #expect(FirstSceneListener.calls[.didUpdateEffectiveGeometry, default: 0] - firstBefore == expectedCalls)
            #expect(SecondSceneListener.calls[.didUpdateEffectiveGeometry, default: 0] - secondBefore == expectedCalls)
        }
    }

    @Test("An event before the scene connects reaches no listener and creates none", arguments: SceneEvent.notices + [.didDisconnect, .didUpdateEffectiveGeometry])
    func eventBeforeConnectReachesNoListener(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        let createdBefore = FirstSceneListener.created.count
        let firstBefore = FirstSceneListener.calls
        let secondBefore = SecondSceneListener.calls

        event.send(to: &sut, from: scene)

        #expect(FirstSceneListener.created.count == createdBefore)
        #expect(FirstSceneListener.calls == firstBefore)
        #expect(SecondSceneListener.calls == secondBefore)
    }

    @Test("An event after the scene disconnects reaches no listener", arguments: SceneEvent.notices + [.didDisconnect, .didUpdateEffectiveGeometry])
    func eventAfterDisconnectReachesNoListener(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        sut.sceneDidDisconnect(scene)
        sut.disconnect()
        let firstBefore = FirstSceneListener.calls
        let secondBefore = SecondSceneListener.calls

        event.send(to: &sut, from: scene)

        #expect(FirstSceneListener.calls == firstBefore)
        #expect(SecondSceneListener.calls == secondBefore)
    }

    // Will-connect reaches them in the arrangement; the geometry change finds no window scene
    // delegate among them.
    @Test("Every event reaches listeners that implement no method without failing", arguments: SceneEvent.allCases.filter { $0 != .willConnect })
    func unimplementedEvent(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_7364)))  // "dtsd"
        let createdBefore = SilentSceneListener.created.count
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        let expectedCreated = 1

        event.send(to: &sut, from: scene)

        #expect(SilentSceneListener.created.count - createdBefore == expectedCreated)
    }

    @Test("Connecting again creates fresh listeners for the scene")
    func reconnectCreatesFreshListeners() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        var sut = SceneDelegateListeners(family: ListenerFamily(sceneDelegatesOf: LinkerSetKind(rawValue: 0x6474_736E)))  // "dtsn"
        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        sut.sceneDidDisconnect(scene)
        sut.disconnect()
        let createdBefore = FirstSceneListener.created.count
        let didBecomeActiveBefore = FirstSceneListener.calls[.didBecomeActive, default: 0]
        let expectedCreated = 1
        let expectedCalls = 1

        sut.connect()
        sut.scene(scene, willConnectTo: scene.session, options: .fixture)
        sut.sceneDidBecomeActive(scene)

        #expect(FirstSceneListener.created.count - createdBefore == expectedCreated)
        #expect(FirstSceneListener.calls[.didBecomeActive, default: 0] - didBecomeActiveBefore == expectedCalls)
    }
}
#endif
