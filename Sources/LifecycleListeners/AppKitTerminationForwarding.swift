#if !canImport(UIKit) && canImport(AppKit)
import AppKit
import LinkerSetsRuntime

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Asks every listener whether the app may quit, and combines their answers with the app's.
    ///
    /// Each listener that implements `applicationShouldTerminate(_:)` is asked, even after one has
    /// cancelled; one that doesn't implement it counts as answering `.terminateNow`. The result is
    /// `.terminateCancel` if `appAnswer` or any listener's answer is, else `.terminateLater` if any
    /// of them is, else `.terminateNow`.
    ///
    /// When the result is `.terminateLater`, the family waits for every party that answered
    /// `.terminateLater`, the app's delegate included, to call
    /// ``reply(toApplicationShouldTerminate:from:)``, and then gives AppKit its one reply: `false`
    /// as soon as any of them replies `false`, else `true` once all of them have replied. Any other
    /// result leaves nothing waiting, so a reply that arrives after a cancel does nothing.
    ///
    /// `@DistributeAppDelegates` calls this after the app's own method has run.
    ///
    /// - Parameters:
    ///   - sender: The app, as the system passed it.
    ///   - appAnswer: What the app's own delegate answered, or `.terminateNow` when it has no such
    ///     method.
    ///   - appDelegate: The app's delegate, which replies under this identity when it answered
    ///     `.terminateLater`.
    /// - Returns: Whether the app quits now, later or not at all.
    /// - Complexity: O(*n*) in the listeners.
    @MainActor
    public func applicationShouldTerminate(
        _ sender: NSApplication,
        appAnswer: NSApplication.TerminateReply,
        from appDelegate: AnyObject
    ) -> NSApplication.TerminateReply {
        // Every listener answers before the answers are combined, so a cancel never skips one.
        let answers = [TerminationAnswer(party: appDelegate, reply: appAnswer)]
            + listeners.map { TerminationAnswer(party: $0, reply: $0.applicationShouldTerminate?(sender) ?? .terminateNow) }
        let answer = NSApplication.TerminateReply.strongest(of: answers.map(\.reply))
        pendingTermination = answer == .terminateLater ? .awaiting(Set(answers.filter { $0.reply == .terminateLater }.map(\.party))) : .idle
        return answer
    }

    /// Replies for one party that answered `applicationShouldTerminate(_:)` with
    /// `.terminateLater`, in place of `NSApplication.reply(toApplicationShouldTerminate:)`.
    ///
    /// The app's delegate and every listener that answered `.terminateLater` call this once they
    /// have decided, passing themselves as `party`. AppKit gets `false` at the first `false`, and
    /// `true` once every such party has replied `true`; either way it gets one reply. A reply
    /// when no termination is waiting, from a party that didn't answer `.terminateLater`, or from
    /// one that has already replied does nothing.
    ///
    /// - Parameters:
    ///   - shouldTerminate: Whether the app may quit, as far as `party` is concerned.
    ///   - party: The app's delegate or the listener replying, the same instance that answered.
    /// - Complexity: O(1).
    @MainActor
    public func reply(toApplicationShouldTerminate shouldTerminate: Bool, from party: AnyObject) {
        guard case .awaiting(let parties) = pendingTermination, parties.contains(ObjectIdentifier(party)) else { return }
        // A `false` decides at once, so nobody is left to wait for.
        let remaining = shouldTerminate ? parties.subtracting([ObjectIdentifier(party)]) : []
        pendingTermination = remaining.isEmpty ? .idle : .awaiting(remaining)
        if remaining.isEmpty { terminationReplier().reply(toApplicationShouldTerminate: shouldTerminate) }
    }

    /// The application delegate listeners whose records carry `kind`, as
    /// `init(applicationDelegatesOf:)` makes them, giving AppKit's reply to a should-terminate
    /// that waited to `replier` rather than to the app.
    ///
    /// - Parameters:
    ///   - kind: The kind the listeners' records carry.
    ///   - replier: What gets the one reply.
    package init(applicationDelegatesOf kind: LinkerSetKind, replyingTo replier: any TerminationReplier) {
        self.init(applicationDelegatesOf: kind)
        terminationReplier = { replier }
    }
}

/// What gets the one reply AppKit waits for after a should-terminate answered
/// `.terminateLater`: the app, in production.
@MainActor
package protocol TerminationReplier: AnyObject, Sendable {
    /// Tells AppKit whether the app quits.
    func reply(toApplicationShouldTerminate shouldTerminate: Bool)
}

extension NSApplication: TerminationReplier {}

/// Whether a should-terminate waits, and for whom.
enum PendingTermination: Equatable {
    /// Nothing waits: no termination was asked about, or it was decided.
    case idle
    /// A termination waits for each of these parties' reply.
    case awaiting(Set<ObjectIdentifier>)
}

/// One party's answer to `applicationShouldTerminate(_:)`.
private struct TerminationAnswer {
    let party: ObjectIdentifier
    let reply: NSApplication.TerminateReply

    init(party: AnyObject, reply: NSApplication.TerminateReply) {
        self.party = ObjectIdentifier(party)
        self.reply = reply
    }
}

/// What tells one waiting termination from another: the family's and the replier's.
private struct PendingTerminationKey: Hashable {
    let family: ListenerFamilyKey
    let replier: ObjectIdentifier
}

// Isolated to the main actor rather than kept behind a Mutex, as the listeners are: AppKit asks
// and every party replies on the main thread, and the replier is a main-actor object. Keyed by the
// replier as well as the family, so a family that replies to something other than the app waits
// apart from the app's. An idle termination has no entry.
@MainActor private var pendingTerminations: [PendingTerminationKey: PendingTermination] = [:]

extension ListenerFamily where Listener == any DistributedApplicationDelegate {
    /// Whether this family's termination waits, and for whom.
    @MainActor fileprivate var pendingTermination: PendingTermination {
        get { pendingTerminations[pendingTerminationKey] ?? .idle }
        nonmutating set { pendingTerminations[pendingTerminationKey] = newValue == .idle ? nil : newValue }
    }

    @MainActor private var pendingTerminationKey: PendingTerminationKey {
        PendingTerminationKey(family: key, replier: ObjectIdentifier(terminationReplier()))
    }
}

extension NSApplication.TerminateReply {
    /// The strongest of `replies`: a cancel over a later over a now.
    ///
    /// `replies` always holds the app's own reply, so it is never empty.
    fileprivate static func strongest(of replies: [Self]) -> Self {
        // A reply this list doesn't name yet loses to every one it does.
        [Self.terminateCancel, .terminateLater, .terminateNow].first(where: replies.contains) ?? replies.first ?? .terminateNow
    }
}
#endif
