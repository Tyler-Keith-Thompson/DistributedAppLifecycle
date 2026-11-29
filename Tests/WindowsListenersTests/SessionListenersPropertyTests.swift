// Property tests against a naive reference: the session may end exactly when every listener's
// answer allows it (`allSatisfy`), and every listener is asked once whatever the others answer.

import DistributedAppLifecycleTestSupport
import LinkerSetsRuntime
import PropertyBased
import Testing
import WindowsListeners

@Suite("SessionListeners: properties", .timeLimit(.minutes(1)))
@MainActor
struct SessionListenersPropertyTests {
    @Test("For any three answers and any reasons, the session may end exactly when every listener allows it, and each is asked once", .tags(.randomized))
    func queryMatchesTheReference() async {
        await propertyCheck(count: 200, input: Gen.bool.array(of: 3), Gen.uint32()) { answers, flags in
            let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7733)).created()  // "dtw3"
            FirstSessionListener.answer = answers[0]
            SecondSessionListener.answer = answers[1]
            ThirdSessionListener.answer = answers[2]
            let reasons = EndSessionReasons(rawValue: flags)
            let before = [FirstSessionListener.queries.count, SecondSessionListener.queries.count, ThirdSessionListener.queries.count]
            let expected = answers.allSatisfy { $0 }
            let expectedQueries = [reasons]

            let actual = sut.onQueryEndSession(reasons)

            #expect(actual == expected)
            #expect(Array(FirstSessionListener.queries[before[0]...]) == expectedQueries)
            #expect(Array(SecondSessionListener.queries[before[1]...]) == expectedQueries)
            #expect(Array(ThirdSessionListener.queries[before[2]...]) == expectedQueries)
        }
    }
}
