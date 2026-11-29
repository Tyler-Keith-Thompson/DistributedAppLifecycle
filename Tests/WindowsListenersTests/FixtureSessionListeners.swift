// Session listeners recorded by hand under the tests' own kinds, never
// `LifecycleKind.windowsSessionDelegate`.
//
// "dtw2" (0x6474_7732): FirstSessionListener and SecondSessionListener.
// "dtw3" (0x6474_7733): those two and ThirdSessionListener.
// "dtwx" (0x6474_7778): EmptySessionListener, implementing no method at all.
// "dtwz" (0x6474_777A): no records.

import WindowsListeners

/// What a listener heard of `WM_ENDSESSION`.
struct EndSession: Equatable {
    let ending: Bool
    let reasons: EndSessionReasons
}

/// Answers the query with ``answer``, which a test sets, and keeps every query's reasons and every
/// end it hears.
final class FirstSessionListener: DistributedWindowsSessionDelegate {
    static var answer = true
    static var initializations = 0
    static var queries: [EndSessionReasons] = []
    static var ends: [EndSession] = []

    init() {
        Self.initializations += 1
    }

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        Self.queries.append(reasons)
        return Self.answer
    }

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        Self.ends.append(EndSession(ending: ending, reasons: reasons))
    }
}

/// Answers the query with ``answer``, which a test sets, and keeps every query's reasons and every
/// end it hears.
struct SecondSessionListener: DistributedWindowsSessionDelegate {
    static var answer = true
    static var initializations = 0
    static var queries: [EndSessionReasons] = []
    static var ends: [EndSession] = []

    init() {
        Self.initializations += 1
    }

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        Self.queries.append(reasons)
        return Self.answer
    }

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        Self.ends.append(EndSession(ending: ending, reasons: reasons))
    }
}

/// Answers the query with ``answer``, which a test sets, and keeps every query's reasons.
struct ThirdSessionListener: DistributedWindowsSessionDelegate {
    static var answer = true
    static var queries: [EndSessionReasons] = []

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        Self.queries.append(reasons)
        return Self.answer
    }
}

/// Implements nothing, so it answers and hears through the protocol's defaults.
struct EmptySessionListener: DistributedWindowsSessionDelegate {}

enum FixtureSessionListenerRecords {
    #windowsListenerRecord(kind: 0x6474_7732, storing: FirstSessionListener.self as any DistributedWindowsSessionDelegate.Type)  // "dtw2"

    #windowsListenerRecord(kind: 0x6474_7732, storing: SecondSessionListener.self as any DistributedWindowsSessionDelegate.Type)  // "dtw2"

    #windowsListenerRecord(kind: 0x6474_7733, storing: FirstSessionListener.self as any DistributedWindowsSessionDelegate.Type)  // "dtw3"

    #windowsListenerRecord(kind: 0x6474_7733, storing: SecondSessionListener.self as any DistributedWindowsSessionDelegate.Type)  // "dtw3"

    #windowsListenerRecord(kind: 0x6474_7733, storing: ThirdSessionListener.self as any DistributedWindowsSessionDelegate.Type)  // "dtw3"

    #windowsListenerRecord(kind: 0x6474_7778, storing: EmptySessionListener.self as any DistributedWindowsSessionDelegate.Type)  // "dtwx"
}
