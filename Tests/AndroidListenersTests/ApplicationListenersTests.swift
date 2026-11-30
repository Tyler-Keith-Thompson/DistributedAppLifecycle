import AndroidListeners
import LinkerSetsRuntime
import Synchronization
import Testing

// Other tests call the same fixtures, so each test counts the calls and listeners it makes rather
// than reading the totals.

@Suite("ApplicationListeners: the application's listeners")
@MainActor
struct ApplicationListenersTests {
    @Test("Creating makes one listener of each recorded type, and creating again keeps them")
    func createMakesEachListenerOnce() {
        var sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        let firstBefore = FirstApplicationListener.initializations
        let secondBefore = SecondApplicationListener.initializations
        let expectedInitializations = 1

        sut.create()
        sut.create()

        #expect(FirstApplicationListener.initializations - firstBefore == expectedInitializations)
        #expect(SecondApplicationListener.initializations - secondBefore == expectedInitializations)
    }

    @Test("Following loads, or creating again, after the listeners are created goes back to no record already read and creates no listener")
    func followingReadsNoRecordAgain() {
        var sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6172))  // "dtar"
        let before = CountedApplicationListener.initializations
        let expectedInitializations = 1
        sut.create()
        let expectedReads = countedApplicationRecordReads.load(ordering: .relaxed)

        sut.followLoads()
        sut.create()

        #expect(countedApplicationRecordReads.load(ordering: .relaxed) == expectedReads)
        #expect(CountedApplicationListener.initializations - before == expectedInitializations)
    }

    @Test("Following loads before the listeners are created creates none")
    func followingBeforeCreateCreatesNone() {
        var sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        let firstBefore = FirstApplicationListener.initializations
        let callsBefore = FirstApplicationListener.calls[.lowMemory, default: 0]
        let expectedInitializations = 0
        let expectedCalls = 0

        sut.followLoads()
        sut.onLowMemory()

        #expect(FirstApplicationListener.initializations - firstBefore == expectedInitializations)
        #expect(FirstApplicationListener.calls[.lowMemory, default: 0] - callsBefore == expectedCalls)
    }

    @Test("Each application event reaches both listeners once, and no other event does", arguments: ApplicationEvent.allCases)
    func eachEventReachesEveryListener(event: ApplicationEvent) {
        var sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        sut.create()
        let firstBefore = FirstApplicationListener.calls
        let secondBefore = SecondApplicationListener.calls
        let expectedCalls = 1
        let expectedOtherCalls = 0

        event.send(to: sut)

        for other in ApplicationEvent.allCases {
            let expected = other == event ? expectedCalls : expectedOtherCalls
            #expect(FirstApplicationListener.calls[other, default: 0] - firstBefore[other, default: 0] == expected)
            #expect(SecondApplicationListener.calls[other, default: 0] - secondBefore[other, default: 0] == expected)
        }
    }

    @Test("An event before the listeners are created reaches none", arguments: ApplicationEvent.allCases)
    func eventBeforeCreateReachesNone(event: ApplicationEvent) {
        let sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        let before = FirstApplicationListener.calls[event, default: 0]
        let expectedCalls = 0

        event.send(to: sut)

        #expect(FirstApplicationListener.calls[event, default: 0] - before == expectedCalls)
    }

    @Test("A trim reaches a listener with the level Android passed")
    func trimPassesItsLevel() throws {
        var sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        sut.create()
        let before = FirstApplicationListener.levels.count
        let expected = TrimMemoryLevel(rawValue: 41)

        sut.onTrimMemory(expected)

        let actual = try #require(FirstApplicationListener.levels[before...].first)
        #expect(actual == expected)
    }

    @Test("A configuration change reaches a listener with the configuration Android passed")
    func configurationChangePassesItsConfiguration() throws {
        var sut = ApplicationListeners(kind: LinkerSetKind(rawValue: 0x6474_6161))  // "dtaa"
        sut.create()
        let before = FirstApplicationListener.configurations.count
        let expected = Configuration(orientation: 1, screenWidthDp: 411, screenHeightDp: 891, densityDpi: 440, uiMode: 0x11, locales: ["fr-CA", "en-US"])

        sut.onConfigurationChanged(expected)

        let actual = try #require(FirstApplicationListener.configurations[before...].first)
        #expect(actual == expected)
    }
}
