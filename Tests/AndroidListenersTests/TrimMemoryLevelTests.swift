import AndroidListeners
import Testing

@Suite("TrimMemoryLevel")
struct TrimMemoryLevelTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let level: TrimMemoryLevel
        let rawValue: Int32
        var testDescription: String { name }
    }

    // ComponentCallbacks2's TRIM_MEMORY_ constants.
    static let cases: [Case] = [
        Case(name: "TRIM_MEMORY_RUNNING_MODERATE", level: .runningModerate, rawValue: 5),
        Case(name: "TRIM_MEMORY_RUNNING_LOW", level: .runningLow, rawValue: 10),
        Case(name: "TRIM_MEMORY_RUNNING_CRITICAL", level: .runningCritical, rawValue: 15),
        Case(name: "TRIM_MEMORY_UI_HIDDEN", level: .uiHidden, rawValue: 20),
        Case(name: "TRIM_MEMORY_BACKGROUND", level: .background, rawValue: 40),
        Case(name: "TRIM_MEMORY_MODERATE", level: .moderate, rawValue: 60),
        Case(name: "TRIM_MEMORY_COMPLETE", level: .complete, rawValue: 80),
    ]

    @Test("Each named level has Android's value", arguments: cases)
    func namedLevelHasAndroidsValue(_ testCase: Case) {
        let expected = testCase.rawValue

        let actual = testCase.level.rawValue

        #expect(actual == expected)
    }

    @Test("The named levels sort in Android's order, from running moderate to complete")
    func namedLevelsSortInOrder() {
        let expected = Self.cases.map(\.level)

        let actual = Self.cases.map(\.level).reversed().sorted()

        #expect(actual == expected)
    }

    @Test("A level Android adds later compares by its value", arguments: [(Int32(0), Int32(5)), (39, 40), (41, 60), (80, 81)])
    func laterLevelsCompareByValue(lower: Int32, higher: Int32) {
        let sut = TrimMemoryLevel(rawValue: lower)

        let actual = sut < TrimMemoryLevel(rawValue: higher)

        #expect(actual)
        #expect(!(TrimMemoryLevel(rawValue: higher) < sut))
        #expect(!(sut < sut))
    }
}
