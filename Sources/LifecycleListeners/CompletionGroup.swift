import Synchronization

/// One completion handler split into one handler per participant: the original is called once,
/// with every participant's result combined, after each participant has called its own.
///
/// A participant's second call is ignored. If a participant never calls its handler, neither is the
/// original called.
final class CompletionGroup<Result: Sendable>: Sendable {
    private struct State {
        /// Whether each participant has called its handler, by participant.
        var called: [Bool]
        /// The results combined so far.
        var result: Result
    }

    // A Mutex rather than an actor: UIKit's handlers are synchronous and may be called from any
    // thread, so a participant can't await a hop.
    private let state: Mutex<State>
    private let combine: @Sendable (Result, Result) -> Result
    // UIKit documents its completion handlers as callable from any thread but doesn't mark them
    // Sendable, and only the participant whose call completes the group ever calls this one.
    nonisolated(unsafe) private let completion: (Result) -> Void

    /// Splits `completion` among `participants` participants.
    ///
    /// - Parameters:
    ///   - participants: How many participants must call their handler.
    ///   - initial: The result before any participant reports, which `combine` treats as weakest.
    ///   - combine: The result of two results.
    ///   - completion: The handler called once every participant has called its own.
    init(
        participants: Int,
        initial: Result,
        combine: @escaping @Sendable (Result, Result) -> Result,
        completion: @escaping (Result) -> Void
    ) {
        state = Mutex(State(called: Array(repeating: false, count: participants), result: initial))
        self.combine = combine
        self.completion = completion
    }

    /// The handlers, one per participant, in order.
    var handlers: [@Sendable (Result) -> Void] {
        state.withLock { $0.called.indices }.map { participant in
            { [self] result in complete(participant, with: result) }
        }
    }

    private func complete(_ participant: Int, with result: Result) {
        let combined: Result? = state.withLock { state in
            guard !state.called[participant] else { return nil }
            state.called[participant] = true
            state.result = combine(state.result, result)
            return state.called.allSatisfy { $0 } ? state.result : nil
        }
        // Called outside the lock, so a handler that reaches back into the group can't deadlock.
        if let combined { completion(combined) }
    }
}
