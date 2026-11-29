// SessionListeners.windowProcedure, on Windows: the messages a window procedure forwards, reaching
// the listeners marked under the production kind (MarkedSessionListeners.swift), which is the kind
// it reads. The first test makes a real window whose procedure is the docs' example, word for word.

#if os(Windows)
import Testing
import WindowsListeners
import WinSDK

/// The window procedure the docs show an app writing.
func mainWindowProcedure(_ window: HWND?, _ message: UINT, _ wParam: WPARAM, _ lParam: LPARAM) -> LRESULT {
    // The window was created on the main thread, whose messages this procedure handles.
    if let result = MainActor.assumeIsolated({ SessionListeners.windowProcedure(message, wParam, lParam) }) {
        return result
    }
    return DefWindowProcW(window, message, wParam, lParam)
}

@Suite("SessionListeners.windowProcedure: a window procedure's session messages")
@MainActor
struct WindowProcedureTests {
    struct Flag: Sendable, CustomTestStringConvertible {
        let name: String
        let lParam: LPARAM
        let reason: EndSessionReasons
        var testDescription: String { name }
    }

    nonisolated static let flags: [Flag] = [
        Flag(name: "ENDSESSION_CLOSEAPP", lParam: LPARAM(ENDSESSION_CLOSEAPP), reason: .closeApplication),
        Flag(name: "ENDSESSION_CRITICAL", lParam: LPARAM(ENDSESSION_CRITICAL), reason: .critical),
        Flag(name: "ENDSESSION_LOGOFF", lParam: LPARAM(ENDSESSION_LOGOFF), reason: .logoff),
    ]

    @Test("A window whose procedure is the docs' example answers WM_QUERYENDSESSION for its listeners and forwards WM_ENDSESSION")
    func windowForwardsTheMessages() throws {
        MarkedSessionListener.answer = true
        let queriesBefore = MarkedSessionStructListener.queries.count
        let endsBefore = MarkedSessionStructListener.ends.count
        let expectedAllowed = LRESULT(1)
        let expectedRefused = LRESULT(0)
        let expectedEndResult: LRESULT = 0
        let expectedQueries: [EndSessionReasons] = [.logoff, .logoff]
        let expectedEnds = [true]

        let results = try "DistributedAppLifecycleWindowProcedureTests".withCString(encodedAs: UTF16.self) { name in
            var windowClass = WNDCLASSW()
            windowClass.lpfnWndProc = mainWindowProcedure
            windowClass.hInstance = GetModuleHandleW(nil)
            windowClass.lpszClassName = name
            try #require(RegisterClassW(&windowClass) != 0, "RegisterClassW failed: \(GetLastError())")
            defer { UnregisterClassW(name, windowClass.hInstance) }
            let window = try #require(
                CreateWindowExW(0, name, name, DWORD(WS_OVERLAPPEDWINDOW), 0, 0, 100, 100, nil, nil, windowClass.hInstance, nil),
                "CreateWindowExW failed: \(GetLastError())"
            )
            defer { DestroyWindow(window) }
            let allowed = SendMessageW(window, UINT(WM_QUERYENDSESSION), 0, LPARAM(ENDSESSION_LOGOFF))
            MarkedSessionListener.answer = false
            let refused = SendMessageW(window, UINT(WM_QUERYENDSESSION), 0, LPARAM(ENDSESSION_LOGOFF))
            let ended = SendMessageW(window, UINT(WM_ENDSESSION), WPARAM(1), LPARAM(ENDSESSION_LOGOFF))
            return (allowed, refused, ended)
        }

        #expect(results.0 == expectedAllowed)
        #expect(results.1 == expectedRefused)
        #expect(results.2 == expectedEndResult)
        #expect(Array(MarkedSessionStructListener.queries[queriesBefore...]) == expectedQueries)
        #expect(Array(MarkedSessionStructListener.ends[endsBefore...]) == expectedEnds)
    }

    @Test("WM_QUERYENDSESSION answers FALSE (0) when one listener refuses, and asks the other too")
    func queryRefusedByOne() {
        MarkedSessionListener.answer = false
        let before = MarkedSessionStructListener.queries.count
        let expected = LRESULT(0)
        let expectedQueries: [EndSessionReasons] = [[]]

        let actual = SessionListeners.windowProcedure(UINT(WM_QUERYENDSESSION), 0, 0)

        #expect(actual == expected)
        #expect(Array(MarkedSessionStructListener.queries[before...]) == expectedQueries)
    }

    @Test("WM_QUERYENDSESSION answers TRUE (1) when every listener allows it")
    func queryAllowedByAll() {
        MarkedSessionListener.answer = true
        let expected = LRESULT(1)

        let actual = SessionListeners.windowProcedure(UINT(WM_QUERYENDSESSION), 0, 0)

        #expect(actual == expected)
    }

    @Test("Each ENDSESSION_ flag in lParam reaches the listeners as its reason", arguments: flags)
    func flagReachesListeners(_ flag: Flag) {
        MarkedSessionListener.answer = true
        let before = MarkedSessionListener.queries.count
        let expected = [flag.reason]

        _ = SessionListeners.windowProcedure(UINT(WM_QUERYENDSESSION), 0, flag.lParam)

        #expect(Array(MarkedSessionListener.queries[before...]) == expected)
    }

    @Test("WM_ENDSESSION's wParam reaches every listener as whether the session is ending, and the result is 0", arguments: [true, false])
    func endReachesListeners(ending: Bool) {
        let firstBefore = MarkedSessionListener.ends.count
        let secondBefore = MarkedSessionStructListener.ends.count
        let expected = [ending]
        let expectedResult: LRESULT = 0

        let actual = SessionListeners.windowProcedure(UINT(WM_ENDSESSION), WPARAM(ending ? 1 : 0), LPARAM(ENDSESSION_LOGOFF))

        #expect(actual == expectedResult)
        #expect(Array(MarkedSessionListener.ends[firstBefore...]) == expected)
        #expect(Array(MarkedSessionStructListener.ends[secondBefore...]) == expected)
    }

    @Test("Any other message is the window procedure's own: the result is nil and no listener hears it", arguments: [UINT(WM_CLOSE), UINT(WM_PAINT), UINT(WM_POWERBROADCAST)])
    func otherMessagesAreNotForwarded(message: UINT) {
        let queriesBefore = MarkedSessionListener.queries.count
        let endsBefore = MarkedSessionListener.ends.count

        let actual = SessionListeners.windowProcedure(message, 1, LPARAM(ENDSESSION_LOGOFF))

        #expect(actual == nil)
        #expect(MarkedSessionListener.queries.count == queriesBefore)
        #expect(MarkedSessionListener.ends.count == endsBefore)
    }
}
#endif
