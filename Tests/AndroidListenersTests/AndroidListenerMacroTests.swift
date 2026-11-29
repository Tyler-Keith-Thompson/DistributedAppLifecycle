import AndroidListeners
import LifecycleKinds
import LinkerSetsRuntime
import Testing

// The production kinds hold whatever else the test binary links, so these check that the marked
// fixtures are among their types, never that they are all of them.

@Suite("@DistributedActivityDelegate and @DistributedAndroidApplicationDelegate: records")
struct AndroidListenerMacroTests {
    @Test("A type marked @DistributedActivityDelegate is recorded under activityDelegate")
    func activityDelegateIsRecorded() {
        let expected = ObjectIdentifier(MarkedActivityListener.self)

        let actual = LinkerSet<any DistributedActivityDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.activityDelegate)).values.map(ObjectIdentifier.init)

        #expect(actual.contains(expected))
    }

    @Test("A type marked @DistributedAndroidApplicationDelegate is recorded under androidApplicationDelegate")
    func applicationDelegateIsRecorded() {
        let expected = ObjectIdentifier(MarkedApplicationListener.self)

        let actual = LinkerSet<any DistributedAndroidApplicationDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.androidApplicationDelegate)).values.map(ObjectIdentifier.init)

        #expect(actual.contains(expected))
    }

    @Test("An activity's listeners come from the activityDelegate records by default")
    @MainActor
    func activityListenersReadTheProductionKind() {
        var sut = ActivityListeners()
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let before = MarkedActivityListener.initializations
        let expectedInitializations = 1

        sut.create(for: activity)

        #expect(MarkedActivityListener.initializations - before == expectedInitializations)
    }

    @Test("The application's listeners come from the androidApplicationDelegate records by default")
    @MainActor
    func applicationListenersReadTheProductionKind() {
        var sut = ApplicationListeners()
        let before = MarkedApplicationListener.initializations
        let expectedInitializations = 1

        sut.create()

        #expect(MarkedApplicationListener.initializations - before == expectedInitializations)
    }

    @Test("ActivityListeners.listenerTypes holds every type marked @DistributedActivityDelegate in the program, and no test kind's")
    func activityListenerTypesHoldTheMarkedTypes() {
        let expected: Set = [ObjectIdentifier(MarkedActivityListener.self)]
        let unexpected: Set = [
            ObjectIdentifier(FirstActivityListener.self),
            ObjectIdentifier(SecondActivityListener.self),
            ObjectIdentifier(SilentActivityListener.self),
        ]

        let actual = Set(ActivityListeners.listenerTypes.map(ObjectIdentifier.init))

        // isSuperset: the production kind's set holds whatever else this program links.
        #expect(actual.isSuperset(of: expected))
        #expect(actual.isDisjoint(with: unexpected))
    }

    @Test("ApplicationListeners.listenerTypes holds every type marked @DistributedAndroidApplicationDelegate in the program, and no test kind's")
    func applicationListenerTypesHoldTheMarkedTypes() {
        let expected: Set = [ObjectIdentifier(MarkedApplicationListener.self)]
        let unexpected: Set = [
            ObjectIdentifier(FirstApplicationListener.self),
            ObjectIdentifier(SecondApplicationListener.self),
        ]

        let actual = Set(ApplicationListeners.listenerTypes.map(ObjectIdentifier.init))

        // isSuperset: the production kind's set holds whatever else this program links.
        #expect(actual.isSuperset(of: expected))
        #expect(actual.isDisjoint(with: unexpected))
    }
}
