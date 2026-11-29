// Types marked with the Android listener macros, recorded under the production kinds: the tests
// that read those kinds check these are among their types, never that they are all of them.
// Isolated to the main actor by hand: the macros conform them in an extension, which doesn't make
// the type itself main-actor, and they keep a count.

import AndroidListeners

@MainActor
@DistributedActivityDelegate
final class MarkedActivityListener {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}

@MainActor
@DistributedAndroidApplicationDelegate
struct MarkedApplicationListener {
    static var initializations = 0

    init() {
        Self.initializations += 1
    }
}
