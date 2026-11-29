import Testing
import WindowsListeners

@Suite("EndSessionReasons")
struct EndSessionReasonsTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let name: String
        let reason: EndSessionReasons
        let flag: UInt32
        var testDescription: String { name }
    }

    static let cases: [Case] = [
        Case(name: "ENDSESSION_CLOSEAPP", reason: .closeApplication, flag: 0x0000_0001),
        Case(name: "ENDSESSION_CRITICAL", reason: .critical, flag: 0x4000_0000),
        Case(name: "ENDSESSION_LOGOFF", reason: .logoff, flag: 0x8000_0000),
    ]

    @Test("Each reason's raw value is its ENDSESSION_ flag", arguments: cases)
    func rawValueIsTheFlag(_ testCase: Case) {
        let expected = testCase.flag

        let actual = testCase.reason.rawValue

        #expect(actual == expected)
    }

    @Test("An lParam of several flags holds each of their reasons and no other", arguments: cases)
    func flagsCombine(_ testCase: Case) {
        let sut = EndSessionReasons(rawValue: 0x8000_0000 | 0x0000_0001)
        let expected = testCase.reason != .critical

        let actual = sut.contains(testCase.reason)

        #expect(actual == expected)
    }

    @Test("A shutdown or restart, an lParam of 0, holds no reason")
    func zeroIsEmpty() {
        let sut = EndSessionReasons(rawValue: 0)

        let actual = sut.isEmpty

        #expect(actual)
    }
}
