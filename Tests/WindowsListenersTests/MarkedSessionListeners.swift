// Types marked with @DistributedWindowsSessionDelegate, recorded under the production kind: the
// tests that read it check these are among its types, never that they are all of them. On Windows,
// the window procedure's tests reach them through SessionListeners.windowProcedure, which reads
// that kind. Isolated to the main actor by hand: the macro conforms them in an extension, which
// doesn't make the type itself main-actor, and they keep a count.

import WindowsListeners

@MainActor
@DistributedWindowsSessionDelegate
final class MarkedSessionListener {
    static var answer = true
    static var queries: [EndSessionReasons] = []
    static var ends: [Bool] = []

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        Self.queries.append(reasons)
        return Self.answer
    }

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        Self.ends.append(ending)
    }
}

@MainActor
@DistributedWindowsSessionDelegate
struct MarkedSessionStructListener {
    static var queries: [EndSessionReasons] = []
    static var ends: [Bool] = []

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        Self.queries.append(reasons)
        return true
    }

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        Self.ends.append(ending)
    }
}
