#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import Testing
import UIKit

@Suite("@DistributeSceneDelegates: forwarding scene events at run time")
@MainActor
struct DistributeSceneDelegatesMacroTests {
    // The listener these reach is recorded under the production kind, so each test reads only the
    // log entries the fixtures write. Each test is synchronous on the main actor, so no other test
    // writes to the log while it runs. The scene is the test host's, which the listeners don't
    // look at.

    @Test("Will-connect the scene delegate declares runs the delegate's body, then the new listener's")
    func declaredWillConnect() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = NoticingFixtureSceneDelegate()
        LifecycleLog.events = []
        let expected = ["app: willConnect", "scene listener: willConnect"]

        SceneEvent.willConnect.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("An event the scene delegate declares runs the delegate's body, then the listener's", arguments: SceneEvent.notices + [.didDisconnect])
    func declaredEvent(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = NoticingFixtureSceneDelegate()
        SceneEvent.willConnect.send(to: sut, from: scene)
        LifecycleLog.events = []
        let expected = ["app: \(event.rawValue)", "scene listener: \(event.rawValue)"]

        event.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("An event the scene delegate doesn't declare is added, and reaches the listener once", arguments: SceneEvent.notices + [.willConnect])
    func addedEvent(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = EmptyFixtureSceneDelegate()
        if event != .willConnect { SceneEvent.willConnect.send(to: sut, from: scene) }
        LifecycleLog.events = []
        let expected = ["scene listener: \(event.rawValue)"]

        event.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("Disconnect the scene delegate doesn't declare is added, and reaches the listener once")
    func addedDisconnect() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = EmptyFixtureSceneDelegate()
        SceneEvent.willConnect.send(to: sut, from: scene)
        LifecycleLog.events = []
        let expected = ["scene listener: didDisconnect"]

        SceneEvent.didDisconnect.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("Once its scene has disconnected, an event runs the delegate's body alone", arguments: SceneEvent.notices)
    func eventAfterDisconnect(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = NoticingFixtureSceneDelegate()
        SceneEvent.willConnect.send(to: sut, from: scene)
        SceneEvent.didDisconnect.send(to: sut, from: scene)
        LifecycleLog.events = []
        let expected = ["app: \(event.rawValue)"]

        event.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("Before its scene connects, an event runs the delegate's body alone", arguments: SceneEvent.notices)
    func eventBeforeConnect(event: SceneEvent) throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = NoticingFixtureSceneDelegate()
        LifecycleLog.events = []
        let expected = ["app: \(event.rawValue)"]

        event.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("A scene delegate's disconnect releases its own scene's listener, and leaves another scene's")
    func disconnectReleasesListeners() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = EmptyFixtureSceneDelegate()
        let otherScene = EmptyFixtureSceneDelegate()
        let createdBefore = LoggingSceneListener.created.count
        // A pool around each call, so nothing the call autoreleased keeps a listener alive past it.
        autoreleasepool { SceneEvent.willConnect.send(to: sut, from: scene) }
        autoreleasepool { SceneEvent.willConnect.send(to: otherScene, from: scene) }
        let created = Array(LoggingSceneListener.created[createdBefore...])

        autoreleasepool { SceneEvent.didDisconnect.send(to: sut, from: scene) }

        #expect(created.first?.listener == nil)
        #expect(created.last?.listener != nil)
    }

    @Test("Each scene delegate's event reaches its own scene's listener alone")
    func eachDelegateHasItsOwnListeners() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let sut = EmptyFixtureSceneDelegate()
        let otherScene = EmptyFixtureSceneDelegate()
        SceneEvent.willConnect.send(to: sut, from: scene)
        SceneEvent.willConnect.send(to: otherScene, from: scene)
        SceneEvent.didDisconnect.send(to: otherScene, from: scene)
        LifecycleLog.events = []
        let expected = ["scene listener: didBecomeActive"]

        SceneEvent.didBecomeActive.send(to: sut, from: scene)

        let actual = LifecycleLog.events
        #expect(actual == expected)
    }

    @Test("A geometry change, declared or added, reaches the listener after the delegate's body, from iOS 26")
    func geometryChange() throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let declaring = NoticingFixtureSceneDelegate()
        let sut = EmptyFixtureSceneDelegate()
        SceneEvent.willConnect.send(to: declaring, from: scene)
        SceneEvent.willConnect.send(to: sut, from: scene)
        LifecycleLog.events = []
        let expected = ["app: didUpdateEffectiveGeometry", "scene listener: didUpdateEffectiveGeometry", "scene listener: didUpdateEffectiveGeometry"]

        if #available(iOS 26.0, tvOS 26.0, visionOS 26.0, *) {
            declaring.windowScene(scene, didUpdateEffectiveGeometry: scene.effectiveGeometry)
            sut.windowScene(scene, didUpdateEffectiveGeometry: scene.effectiveGeometry)

            let actual = LifecycleLog.events
            #expect(actual == expected)
        }
    }
}
#endif
