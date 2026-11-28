import ExampleViews
import LifecycleKinds
import Testing

@Suite struct ExampleViewsTests {
    @Test func `The example apps show the app delegate kind as its four letters`() {
        let expected = "dapd"

        let actual = LifecycleKind.letters(of: LifecycleKind.appDelegate)

        #expect(actual == expected)
    }
}
