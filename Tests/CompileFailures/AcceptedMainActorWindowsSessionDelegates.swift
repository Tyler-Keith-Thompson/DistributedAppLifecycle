// Windows session listeners in a module built with `-default-isolation MainActor`, type-checked as
// such a module is. A struct and a final class, with and without an init() of their own. Each
// marked type stays isolated to the main actor, as the module's other types are, so it can hold a
// `static var`.
import WindowsListeners

@DistributedWindowsSessionDelegate
struct UnsavedWorkGuard {
    static var unsavedDocuments = 0

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        reasons.contains(.critical) || Self.unsavedDocuments == 0
    }
}

@DistributedWindowsSessionDelegate
struct DraftSaver {
    let folder: String

    init() {
        folder = "Drafts"
    }

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        if ending { _ = folder }
    }
}

@DistributedWindowsSessionDelegate
final class LogFlusher {
    static var flushes = 0

    func onEndSession(_ ending: Bool, reasons: EndSessionReasons) {
        if ending { Self.flushes += 1 }
    }
}

@DistributedWindowsSessionDelegate
final class SessionCounter {
    var queries: Int

    init() {
        queries = 0
    }

    func onQueryEndSession(_ reasons: EndSessionReasons) -> Bool {
        queries += 1
        return true
    }
}
