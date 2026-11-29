import LifecycleKinds
import Testing

@Suite("LifecycleKind")
struct LifecycleKindTests {
    struct Case: Sendable, CustomTestStringConvertible {
        let letters: String
        let kind: UInt32
        var testDescription: String { letters }
    }

    static let cases: [Case] = [
        Case(letters: "dapd", kind: LifecycleKind.appDelegate),
        Case(letters: "dmad", kind: LifecycleKind.macAppDelegate),
        Case(letters: "dscn", kind: LifecycleKind.sceneDelegate),
        Case(letters: "dwkd", kind: LifecycleKind.watchAppDelegate),
        Case(letters: "dprc", kind: LifecycleKind.processDelegate),
        Case(letters: "dact", kind: LifecycleKind.activityDelegate),
        Case(letters: "dana", kind: LifecycleKind.androidApplicationDelegate),
        Case(letters: "dses", kind: LifecycleKind.windowsSessionDelegate),
    ]

    @Test("Each kind equals its four letters read as a big-endian UInt32", arguments: cases)
    func kindIsItsLetters(_ testCase: Case) {
        let expected: UInt32 = testCase.letters.utf8.reduce(0) { $0 << 8 | UInt32($1) }

        let actual = testCase.kind

        #expect(actual == expected)
    }

    @Test("Each kind's letters are four lowercase ASCII letters", arguments: cases)
    func lettersAreFourASCIILetters(_ testCase: Case) {
        let expectedCount = 4
        let lowercase: ClosedRange<UInt8> = UInt8(ascii: "a")...UInt8(ascii: "z")

        let actual = Array(testCase.letters.utf8)

        #expect(actual.count == expectedCount)
        #expect(actual.allSatisfy(lowercase.contains))
    }

    @Test("No two kinds are equal")
    func kindsAreDistinct() {
        let expected = 8

        let actual = Set([LifecycleKind.appDelegate, LifecycleKind.macAppDelegate, LifecycleKind.sceneDelegate, LifecycleKind.watchAppDelegate, LifecycleKind.processDelegate, LifecycleKind.activityDelegate, LifecycleKind.androidApplicationDelegate, LifecycleKind.windowsSessionDelegate]).count

        #expect(actual == expected)
    }
}
