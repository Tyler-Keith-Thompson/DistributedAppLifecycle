// Property tests against a naive reference: a model that keeps the set of live activities, in
// which an event reaches each listener once when its activity is live and never otherwise, and
// each activity has one listener of each type while it is live.

import AndroidListeners
import DistributedAppLifecycleTestSupport
import LinkerSetsRuntime
import PropertyBased
import Testing

@Suite("ActivityListeners: properties", .timeLimit(.minutes(1)))
@MainActor
struct ActivityListenersPropertyTests {
    @Test("Any sequence of callbacks across three activities reaches the listeners the reference says, with one live listener per live activity", .tags(.randomized))
    func callbacksMatchTheReference() async {
        let activities = (1...3).map { Activity(id: Int64($0), className: "com.example.MainActivity") }
        // Each step is an event and an activity, as one number.
        let steps = Gen.int(in: 0 ..< ActivityEvent.allCases.count * activities.count).array(of: 1 ... 40)

        await propertyCheck(count: 200, input: steps) { steps in
            var sut = ActivityListeners(kind: LinkerSetKind(rawValue: 0x6474_6163))  // "dtac"
            var live: Set<Activity.ID> = []
            var expectedCalls: [ActivityEvent: Int] = [:]
            let callsBefore = FirstActivityListener.calls
            let createdBefore = FirstActivityListener.created.count

            for step in steps {
                let event = ActivityEvent.allCases[step / activities.count]
                let activity = activities[step % activities.count]
                switch event {
                case .created:
                    live.insert(activity.id)
                    expectedCalls[event, default: 0] += 1
                case .destroyed:
                    if live.remove(activity.id) != nil { expectedCalls[event, default: 0] += 1 }
                default:
                    if live.contains(activity.id) { expectedCalls[event, default: 0] += 1 }
                }
                event.send(for: activity, to: &sut)
            }

            let actualLive = FirstActivityListener.created[createdBefore...].compactMap(\.listener).count
            for event in ActivityEvent.allCases {
                #expect(FirstActivityListener.calls[event, default: 0] - callsBefore[event, default: 0] == expectedCalls[event, default: 0])
            }
            #expect(actualLive == live.count)
        }
    }
}
