import LifecycleKinds
import LinkerSetsRuntime
import Synchronization
import Testing
import WindowsListeners

// Other tests call the same fixtures, so each test counts the calls and listeners it makes rather
// than reading the totals.

@Suite("SessionListeners: a Windows session's listeners")
@MainActor
struct SessionListenersTests {
    struct Answers: Sendable, CustomTestStringConvertible {
        let first: Bool
        let second: Bool
        var testDescription: String { "first \(first), second \(second)" }
    }

    nonisolated static let answers: [Answers] = [
        Answers(first: true, second: true),
        Answers(first: true, second: false),
        Answers(first: false, second: true),
        Answers(first: false, second: false),
    ]

    @Test("Creating makes one listener of each recorded type, and creating again keeps them")
    func createMakesEachListenerOnce() {
        let firstBefore = FirstSessionListener.initializations
        let secondBefore = SecondSessionListener.initializations
        let expectedInitializations = 1

        _ = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732)).created().created()  // "dtw2"

        #expect(FirstSessionListener.initializations - firstBefore == expectedInitializations)
        #expect(SecondSessionListener.initializations - secondBefore == expectedInitializations)
    }

    @Test("The session may end only if both listeners allow it, whichever of them refuses", arguments: answers)
    func queryAllowsOnlyIfBothAllow(_ answers: Answers) {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732)).created()  // "dtw2"
        FirstSessionListener.answer = answers.first
        SecondSessionListener.answer = answers.second
        let expected = answers.first && answers.second

        let actual = sut.onQueryEndSession(.logoff)

        #expect(actual == expected)
    }

    @Test("Both listeners are asked once, with the reasons Windows gave, whichever of them refuses", arguments: answers)
    func queryAsksEveryListener(_ answers: Answers) {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732)).created()  // "dtw2"
        FirstSessionListener.answer = answers.first
        SecondSessionListener.answer = answers.second
        let firstBefore = FirstSessionListener.queries.count
        let secondBefore = SecondSessionListener.queries.count
        let expected: [EndSessionReasons] = [[.logoff, .critical]]

        _ = sut.onQueryEndSession([.logoff, .critical])

        #expect(Array(FirstSessionListener.queries[firstBefore...]) == expected)
        #expect(Array(SecondSessionListener.queries[secondBefore...]) == expected)
    }

    @Test("A query before the listeners are created allows the session to end and reaches none")
    func queryBeforeCreateReachesNone() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732))  // "dtw2"
        FirstSessionListener.answer = false
        let before = FirstSessionListener.queries.count
        let expectedQueries = 0

        let actual = sut.onQueryEndSession([])

        #expect(actual)
        #expect(FirstSessionListener.queries.count - before == expectedQueries)
    }

    @Test("With no listeners recorded, the session may end")
    func noListenersAllow() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_777A)).created()  // "dtwz"

        let actual = sut.onQueryEndSession(.closeApplication)

        #expect(actual)
    }

    @Test("A listener that implements nothing allows the session to end, and hears the end through the default")
    func emptyListenerUsesTheDefaults() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7778)).created()  // "dtwx"

        let actual = sut.onQueryEndSession(.logoff)
        sut.onEndSession(true, reasons: .logoff)

        #expect(actual)
    }

    @Test("WM_ENDSESSION reaches both listeners once, with whether the session is ending and why", arguments: [true, false])
    func endReachesEveryListener(ending: Bool) {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732)).created()  // "dtw2"
        let firstBefore = FirstSessionListener.ends.count
        let secondBefore = SecondSessionListener.ends.count
        let expected = [EndSession(ending: ending, reasons: .logoff)]

        sut.onEndSession(ending, reasons: .logoff)

        #expect(Array(FirstSessionListener.ends[firstBefore...]) == expected)
        #expect(Array(SecondSessionListener.ends[secondBefore...]) == expected)
    }

    @Test("An end before the listeners are created reaches none")
    func endBeforeCreateReachesNone() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732))  // "dtw2"
        let before = FirstSessionListener.ends.count
        let expectedEnds = 0

        sut.onEndSession(true, reasons: [])

        #expect(FirstSessionListener.ends.count - before == expectedEnds)
    }

    @Test("Creating again goes back to no record already read and creates no listener")
    func creatingAgainReadsNoRecordAgain() {
        let before = CountedSessionListener.initializations
        let expectedInitializations = 1
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7772)).created()  // "dtwr"
        let expectedReads = countedSessionRecordReads.load(ordering: .relaxed)

        _ = sut.created().creating.created()

        #expect(countedSessionRecordReads.load(ordering: .relaxed) == expectedReads)
        #expect(CountedSessionListener.initializations - before == expectedInitializations)
    }

    @Test("Listeners marked as being created after they were created keep hearing the messages")
    func creatingKeepsTheCreatedListeners() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732)).created().creating  // "dtw2"
        FirstSessionListener.answer = false
        let queriesBefore = FirstSessionListener.queries.count
        let expectedQueries = 1

        let actual = sut.onQueryEndSession(.logoff)

        #expect(!actual)
        #expect(FirstSessionListener.queries.count - queriesBefore == expectedQueries)
    }

    @Test("Listeners are being created only once marked so, until the created value replaces them")
    func creatingOnlyWhileMarked() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732))  // "dtw2"

        let actualBefore = sut.isCreating
        let actualCreating = sut.creating.isCreating
        let actualCreated = sut.creating.created().isCreating
        let actualMarkedAgain = sut.created().creating.isCreating

        #expect(!actualBefore)
        #expect(actualCreating)
        #expect(!actualCreated)
        #expect(actualMarkedAgain)
    }

    @Test("Listeners being created have none yet: a query allows the session to end and asks no one, and an end reaches none")
    func creatingHasNoListeners() {
        let sut = SessionListeners(kind: LinkerSetKind(rawValue: 0x6474_7732)).creating  // "dtw2"
        FirstSessionListener.answer = false
        let queriesBefore = FirstSessionListener.queries.count
        let endsBefore = FirstSessionListener.ends.count
        let initializationsBefore = FirstSessionListener.initializations
        let expectedCalls = 0

        let actual = sut.onQueryEndSession(.logoff)
        sut.onEndSession(true, reasons: .logoff)

        #expect(actual)
        #expect(FirstSessionListener.queries.count - queriesBefore == expectedCalls)
        #expect(FirstSessionListener.ends.count - endsBefore == expectedCalls)
        #expect(FirstSessionListener.initializations - initializationsBefore == expectedCalls)
    }

    @Test("The listeners made without a kind are the marked ones, recorded under the production kind")
    func defaultListenersAreTheMarkedOnes() {
        let sut = SessionListeners().created()
        MarkedSessionListener.answer = true
        let firstBefore = MarkedSessionListener.queries.count
        let secondBefore = MarkedSessionStructListener.queries.count
        let expected: [EndSessionReasons] = [.closeApplication]

        _ = sut.onQueryEndSession(.closeApplication)

        #expect(Array(MarkedSessionListener.queries[firstBefore...]) == expected)
        #expect(Array(MarkedSessionStructListener.queries[secondBefore...]) == expected)
    }

    @Test("Every type marked @DistributedWindowsSessionDelegate is recorded under the production kind, dses")
    func markedTypesAreRecorded() {
        let sut = LinkerSet<any DistributedWindowsSessionDelegate.Type>(kind: LinkerSetKind(rawValue: LifecycleKind.windowsSessionDelegate))
        let expected: Set = [ObjectIdentifier(MarkedSessionListener.self), ObjectIdentifier(MarkedSessionStructListener.self)]

        let actual = Set(sut.values.map(ObjectIdentifier.init))

        // isSuperset: the production kind's set holds whatever else this program links.
        #expect(actual.isSuperset(of: expected))
    }

    @Test("listenerTypes holds every type marked @DistributedWindowsSessionDelegate in the program, and no test kind's")
    func listenerTypesHoldsTheMarkedTypes() {
        let expected: Set = [ObjectIdentifier(MarkedSessionListener.self), ObjectIdentifier(MarkedSessionStructListener.self)]
        let testKindTypes: Set = [ObjectIdentifier(FirstSessionListener.self), ObjectIdentifier(EmptySessionListener.self)]

        let actual = Set(SessionListeners.listenerTypes.map(ObjectIdentifier.init))

        #expect(actual.isSuperset(of: expected))
        #expect(actual.isDisjoint(with: testKindTypes))
    }
}
