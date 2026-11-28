// Listener types recorded by hand under the tests' own kinds, never a production kind, so the
// program's real listeners never reach these sets and these never reach the real ones.
//
// "dtl1" (0x6474_6C31): FirstFixtureListener and SecondFixtureListener.
// "dtl2" (0x6474_6C32): ThirdFixtureListener.
// "dtle" (0x6474_6C65): no records.

import LinkerSets

@MainActor protocol FixtureListener: AnyObject, SendableMetatype {
    init()
}

/// A protocol no fixture conforms to, for reading a kind's records as a type they don't store.
@MainActor protocol UnrecordedFixtureListener: AnyObject, SendableMetatype {
    init()
}

final class FirstFixtureListener: FixtureListener {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

final class SecondFixtureListener: FixtureListener {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

final class ThirdFixtureListener: FixtureListener {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

enum FixtureListenerRecords {
    @LinkerSetEntry(kind: 0x6474_6C31)  // "dtl1"
    static let first: any FixtureListener.Type = FirstFixtureListener.self

    @LinkerSetEntry(kind: 0x6474_6C31)  // "dtl1"
    static let second: any FixtureListener.Type = SecondFixtureListener.self

    @LinkerSetEntry(kind: 0x6474_6C32)  // "dtl2"
    static let third: any FixtureListener.Type = ThirdFixtureListener.self
}
