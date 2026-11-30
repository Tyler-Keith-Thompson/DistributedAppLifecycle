import AndroidListeners
import LinkerSetsRuntime
import Synchronization
import Testing

// Other tests call the same fixtures, so each test counts the calls and listeners it makes rather
// than reading the totals. Activities are told apart by their ids alone.

@Suite("ActivityListeners: each activity's listeners")
@MainActor
struct ActivityListenersTests {
    @Test("Creating an activity creates one listener of each recorded type, before either hears created")
    func createMakesOneOfEachType() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let firstBefore = FirstActivityListener.created.count
        let secondBefore = SecondActivityListener.created.count
        let expectedCreated = 1

        sut.create(for: activity)

        #expect(FirstActivityListener.created.count - firstBefore == expectedCreated)
        #expect(SecondActivityListener.created.count - secondBefore == expectedCreated)
    }

    @Test("An activity created after the first goes back to no record already read, and gets new listeners of the same types")
    func laterActivityReadsNoRecordAgain() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6176))  // "dtav"
        let first = Activity(id: 1, className: "com.example.MainActivity")
        let second = Activity(id: 2, className: "com.example.DetailActivity")
        let before = CountedActivityListener.initializations
        let expectedInitializations = 2
        sut.create(for: first)
        let expectedReads = countedActivityRecordReads.load(ordering: .relaxed)

        sut.create(for: second)

        #expect(countedActivityRecordReads.load(ordering: .relaxed) == expectedReads)
        #expect(CountedActivityListener.initializations - before == expectedInitializations)
    }

    @Test("Following loads before any activity is created reads no record and creates no listener")
    func followingBeforeAnyActivityReadsNothing() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6176))  // "dtav"
        let before = CountedActivityListener.initializations
        let expectedReads = countedActivityRecordReads.load(ordering: .relaxed)
        let expectedInitializations = 0

        sut.followLoads()

        #expect(countedActivityRecordReads.load(ordering: .relaxed) == expectedReads)
        #expect(CountedActivityListener.initializations - before == expectedInitializations)
    }

    @Test("Following loads after an activity is created, and releasing it, go back to no record already read and create no listener")
    func followingAfterCreateReadsNoRecordAgain() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6176))  // "dtav"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let before = CountedActivityListener.initializations
        let expectedInitializations = 1
        sut.create(for: activity)
        let expectedReads = countedActivityRecordReads.load(ordering: .relaxed)

        sut.followLoads()
        sut.release(for: activity)

        #expect(countedActivityRecordReads.load(ordering: .relaxed) == expectedReads)
        #expect(CountedActivityListener.initializations - before == expectedInitializations)
    }

    @Test("Created reaches each of the activity's listeners once")
    func createdReachesEveryListener() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let firstBefore = FirstActivityListener.calls[.created, default: 0]
        let secondBefore = SecondActivityListener.calls[.created, default: 0]
        let expectedCalls = 1

        sut.create(for: activity)
        sut.onActivityCreated(activity, savedInstanceState: nil)

        #expect(FirstActivityListener.calls[.created, default: 0] - firstBefore == expectedCalls)
        #expect(SecondActivityListener.calls[.created, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Two activities get listeners of their own, not shared instances")
    func activitiesGetSeparateListeners() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let createdBefore = FirstActivityListener.created.count
        let expectedCreated = 2

        sut.create(for: Activity(id: 1, className: "com.example.MainActivity"))
        sut.create(for: Activity(id: 2, className: "com.example.MainActivity"))

        let actual = Set(FirstActivityListener.created[createdBefore...].compactMap(\.listener).map(ObjectIdentifier.init))
        #expect(actual.count == expectedCreated)
    }

    @Test("Destroying an activity releases its listeners, and leaves another activity's")
    func releaseFreesOnlyThatActivitysListeners() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let other = Activity(id: 2, className: "com.example.DetailActivity")
        let createdBefore = FirstActivityListener.created.count
        sut.create(for: activity)
        sut.create(for: other)
        let created = Array(FirstActivityListener.created[createdBefore...])

        sut.onActivityDestroyed(activity)
        sut.release(for: activity)

        #expect(created.first?.listener == nil)
        #expect(created.last?.listener != nil)
        sut.onActivityDestroyed(other)
        sut.release(for: other)
        #expect(created.last?.listener == nil)
    }

    @Test("Destroyed reaches each listener once, before they're released")
    func destroyedReachesEveryListener() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        sut.create(for: activity)
        let firstBefore = FirstActivityListener.calls[.destroyed, default: 0]
        let secondBefore = SecondActivityListener.calls[.destroyed, default: 0]
        let expectedCalls = 1

        sut.onActivityDestroyed(activity)
        sut.release(for: activity)

        #expect(FirstActivityListener.calls[.destroyed, default: 0] - firstBefore == expectedCalls)
        #expect(SecondActivityListener.calls[.destroyed, default: 0] - secondBefore == expectedCalls)
    }

    @Test("Each event of a created activity reaches both listeners once, and no other event does", arguments: ActivityEvent.notices)
    func eachEventReachesEveryListener(event: ActivityEvent) {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        sut.create(for: activity)
        let firstBefore = FirstActivityListener.calls
        let secondBefore = SecondActivityListener.calls
        let expectedCalls = 1
        let expectedOtherCalls = 0

        event.send(for: activity, to: &sut)

        for other in ActivityEvent.allCases {
            let expected = other == event ? expectedCalls : expectedOtherCalls
            #expect(FirstActivityListener.calls[other, default: 0] - firstBefore[other, default: 0] == expected)
            #expect(SecondActivityListener.calls[other, default: 0] - secondBefore[other, default: 0] == expected)
        }
    }

    @Test("An event reaches only the listeners of its own activity", arguments: ActivityEvent.notices)
    func eventReachesOnlyItsActivity(event: ActivityEvent) {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let other = Activity(id: 2, className: "com.example.DetailActivity")
        sut.create(for: activity)
        sut.create(for: other)
        let before = FirstActivityListener.calls[event, default: 0]
        let expectedCalls = 1

        event.send(for: activity, to: &sut)

        #expect(FirstActivityListener.calls[event, default: 0] - before == expectedCalls)
    }

    @Test("An event of an activity that was never created reaches no listener", arguments: ActivityEvent.notices + [.destroyed])
    func eventBeforeCreateReachesNone(event: ActivityEvent) {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let before = FirstActivityListener.calls[event, default: 0]
        let expectedCalls = 0

        event.send(for: activity, to: &sut)

        #expect(FirstActivityListener.calls[event, default: 0] - before == expectedCalls)
    }

    @Test("An event after the activity is destroyed reaches no listener", arguments: ActivityEvent.notices)
    func eventAfterDestroyReachesNone(event: ActivityEvent) {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        sut.create(for: activity)
        sut.onActivityDestroyed(activity)
        sut.release(for: activity)
        let before = FirstActivityListener.calls[event, default: 0]
        let expectedCalls = 0

        event.send(for: activity, to: &sut)

        #expect(FirstActivityListener.calls[event, default: 0] - before == expectedCalls)
    }

    @Test("Creating an activity again replaces its listeners with new ones")
    func createAgainReplacesListeners() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let createdBefore = FirstActivityListener.created.count
        sut.create(for: activity)
        let firstInstance = FirstActivityListener.created[createdBefore]

        sut.create(for: activity)

        #expect(firstInstance.listener == nil)
        #expect(FirstActivityListener.created.count - createdBefore == 2)
    }

    @Test("A kind with no records gives an activity no listeners, and every event reaches nothing")
    func noRecordsNoListeners() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6170))  // "dtap", recorded nowhere
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let expected = InstanceState()

        sut.create(for: activity)
        sut.onActivityCreated(activity, savedInstanceState: nil)
        let actual = sut.onActivitySaveInstanceState(activity)

        #expect(actual == expected)
    }

    @Test("A listener that implements no callback is created and released with its activity")
    func silentListenerLivesWithItsActivity() {
        var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6173))  // "dtas"
        let activity = Activity(id: 1, className: "com.example.MainActivity")
        let createdBefore = SilentActivityListener.created.count
        let expectedState = InstanceState()

        sut.create(for: activity)
        sut.onActivityCreated(activity, savedInstanceState: InstanceState())
        let actualState = sut.onActivitySaveInstanceState(activity)
        let created = Array(SilentActivityListener.created[createdBefore...])
        sut.onActivityDestroyed(activity)
        sut.release(for: activity)

        #expect(actualState == expectedState)
        #expect(created.count == 1)
        #expect(created.first?.listener == nil)
    }
}
