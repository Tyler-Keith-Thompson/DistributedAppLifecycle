import AndroidListeners
import Testing

@Suite("InstanceState")
struct InstanceStateTests {
    @Test("A new state is empty, with no keys")
    func newStateIsEmpty() {
        let sut = InstanceState()
        let expectedKeys: [String] = []

        let actual = sut.keys

        #expect(actual == expectedKeys)
        #expect(sut.isEmpty)
    }

    @Test("A value set under a key is read back under it", arguments: [
        InstanceState.Value.string("scroll"), .string(""), .long(.min), .long(.max), .double(-0.5), .boolean(false), .boolean(true),
    ])
    func setThenGet(value: InstanceState.Value) {
        var sut = InstanceState()
        let expected: InstanceState.Value? = value

        sut["key"] = value

        #expect(sut["key"] == expected)
        #expect(!sut.isEmpty)
    }

    @Test("A key with no value reads nil")
    func missingKeyIsNil() {
        var sut = InstanceState()
        sut["present"] = .long(1)

        let actual = sut["absent"]

        #expect(actual == nil)
    }

    @Test("Setting nil removes the key, leaving the state empty again")
    func settingNilRemoves() {
        var sut = InstanceState()
        sut["key"] = .long(1)

        sut["key"] = nil

        #expect(sut["key"] == nil)
        #expect(sut.isEmpty)
    }

    @Test("Setting a key again replaces its value")
    func settingAgainReplaces() {
        var sut = InstanceState()
        sut["key"] = .long(1)
        let expected: InstanceState.Value? = .string("two")

        sut["key"] = .string("two")

        #expect(sut["key"] == expected)
        #expect(sut.keys.count == 1)
    }

    @Test("The keys are sorted, whatever order they were set in")
    func keysAreSorted() {
        var sut = InstanceState()
        let expected = ["", "a", "b", "z"]

        for key in ["z", "a", "", "b"] { sut[key] = .boolean(true) }

        #expect(sut.keys == expected)
    }

    @Test("A copy changes apart from the state it was copied from", .tags(.copyOnWrite))
    func copiesAreIndependent() {
        var original = InstanceState()
        original["key"] = .long(1)
        var copy = original
        let expected: InstanceState.Value? = .long(1)

        copy["key"] = .long(2)

        #expect(original["key"] == expected)
    }
}
