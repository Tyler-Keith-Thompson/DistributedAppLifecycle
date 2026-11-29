import AndroidListeners
import LinkerSetsRuntime
import Testing

// Two listeners both save the key "shared", each with a value of its own, so a test that gets each
// one's value back shows the keys don't collide, whichever of them is asked first.

@Suite("ActivityListeners: saved instance state")
@MainActor
struct InstanceStateForwardingTests {
    @Test("Saving asks each listener once, each starting from an empty state of its own")
    func saveAsksEveryListener() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 7, className: "com.example.MainActivity")
        sut.create(for: activity)
        let firstBefore = FirstActivityListener.calls[.saveInstanceState, default: 0]
        let secondBefore = SecondActivityListener.calls[.saveInstanceState, default: 0]
        let expectedCalls = 1
        let expectedKeys = 3

        let actual = sut.onActivitySaveInstanceState(activity)

        #expect(FirstActivityListener.calls[.saveInstanceState, default: 0] - firstBefore == expectedCalls)
        #expect(SecondActivityListener.calls[.saveInstanceState, default: 0] - secondBefore == expectedCalls)
        #expect(actual.keys.count == expectedKeys)
    }

    @Test("Every saved key starts with the bundle prefix the bridge reads back")
    func savedKeysStartWithThePrefix() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 7, className: "com.example.MainActivity")
        sut.create(for: activity)
        let expectedPrefix = "DistributedAppLifecycle/"

        let actual = sut.onActivitySaveInstanceState(activity)

        #expect(actual.keys.allSatisfy { $0.hasPrefix(expectedPrefix) })
        #expect(ActivityListeners.bundleKeyPrefix == expectedPrefix)
    }

    @Test("Each listener gets back the keys it saved and none of another's, though both saved the same key")
    func eachListenerGetsItsOwnKeys() throws {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let destroyed = Activity(id: 7, className: "com.example.MainActivity")
        let replacement = Activity(id: 8, className: "com.example.MainActivity")
        sut.create(for: destroyed)
        let saved = sut.onActivitySaveInstanceState(destroyed)
        sut.onActivityDestroyed(destroyed)
        sut.release(for: destroyed)
        let firstBefore = FirstActivityListener.restored.count
        let secondBefore = SecondActivityListener.restored.count
        var expectedFirst = InstanceState()
        expectedFirst["shared"] = .long(7)
        expectedFirst["first"] = .boolean(true)
        var expectedSecond = InstanceState()
        expectedSecond["shared"] = .string("second 7")

        sut.create(for: replacement)
        sut.onActivityCreated(replacement, savedInstanceState: saved)

        let actualFirst = try #require(FirstActivityListener.restored[firstBefore...].first)
        let actualSecond = try #require(SecondActivityListener.restored[secondBefore...].first)
        #expect(actualFirst == expectedFirst)
        #expect(actualSecond == expectedSecond)
    }

    @Test("No saved state reaches each listener as nil")
    func noSavedStateIsNil() throws {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 9, className: "com.example.MainActivity")
        let firstBefore = FirstActivityListener.restored.count

        sut.create(for: activity)
        sut.onActivityCreated(activity, savedInstanceState: nil)

        let actual = try #require(FirstActivityListener.restored[firstBefore...].first)
        #expect(actual == nil)
    }

    @Test("A saved state none of whose keys are a listener's reaches it as an empty state, not nil")
    func foreignKeysGiveAnEmptyState() throws {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 9, className: "com.example.MainActivity")
        var saved = InstanceState()
        saved["android:viewHierarchyState"] = .string("not a listener's")
        saved["DistributedAppLifecycle/SomeOtherType/shared"] = .long(1)
        let firstBefore = FirstActivityListener.restored.count
        let expected: InstanceState? = InstanceState()

        sut.create(for: activity)
        sut.onActivityCreated(activity, savedInstanceState: saved)

        let actual = try #require(FirstActivityListener.restored[firstBefore...].first)
        #expect(actual == expected)
    }
}
