#if canImport(UIKit) || canImport(AppKit)
import DistributedAppLifecycle
import LifecycleLogFeature
import Testing

@Suite("The feature module's listener is found at run time")
@MainActor
struct ListenerDiscoveryTests {
    @Test("The program's application delegates include the feature module's listener, which nothing registers")
    func applicationDelegatesIncludeTheFeatureListener() {
        let expected = ObjectIdentifier(ApplicationLifecycleListener.self)
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates

        let actual = sut.listeners.map { ObjectIdentifier(type(of: $0)) }

        #expect(actual.contains(expected))
    }

    @Test("The feature module's log is the one its discovered listener holds")
    func lifecycleLogIsTheDiscoveredListenersLog() throws {
        let sut = ListenerFamily<any DistributedApplicationDelegate>.applicationDelegates
        let listener = try #require(sut.listeners.lazy.compactMap { $0 as? ApplicationLifecycleListener }.first)
        let expected = ObjectIdentifier(listener.log)

        let actual = sut.lifecycleLog.map(ObjectIdentifier.init)

        #expect(actual == expected)
    }
}
#endif
