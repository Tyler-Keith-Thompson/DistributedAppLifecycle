#if canImport(UIKit) && !os(watchOS)
import LifecycleListeners
import Testing
import UIKit

@Suite("@DistributedSceneDelegate: the recorded listener at run time")
@MainActor
struct DistributedSceneDelegateMacroTests {
    // The macro records under the production kind, which other modules' listeners may share, so
    // these tests check what the set contains rather than pinning the whole set.

    @Test("A class marked @DistributedSceneDelegate is among the program's scene delegates")
    func markedClassIsFound() {
        let sut = ListenerFamily<any DistributedSceneDelegate>.sceneDelegates
        let expected = ObjectIdentifier(LoggingSceneListener.self)

        let actual = Set(sut.makeListeners().map { ObjectIdentifier(type(of: $0)) })

        #expect(actual.contains(expected))
    }

    @Test("A listener recorded by hand under a test kind isn't among the program's scene delegates")
    func testKindIsLeftOut() {
        let sut = ListenerFamily<any DistributedSceneDelegate>.sceneDelegates
        let unexpected = ObjectIdentifier(FirstSceneListener.self)

        let actual = Set(sut.makeListeners().map { ObjectIdentifier(type(of: $0)) })

        #expect(!actual.contains(unexpected))
    }
}
#endif
