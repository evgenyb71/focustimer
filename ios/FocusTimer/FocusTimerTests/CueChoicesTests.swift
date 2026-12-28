import Foundation
import Testing
import UserNotifications
@testable import FocusTimer

/// The switches for cues in the open app and their saved record (I69).
@MainActor
struct CueChoicesTests {
    let clock = FakeClock()
    let store = InMemoryStore()
    let alerts = RecordingNotificationScheduler()

    static let switches: [WritableKeyPath<CueChoices, Bool>] = [
        \.stepSound, \.stepVibration, \.repetitionVibration, \.waitVibration, \.restVibration
    ]
    static let allOff = CueChoices(stepSound: false, stepVibration: false)

    func load() -> TimerStore {
        TimerStore(clock: clock, store: store, notifications: alerts, ticksAutomatically: false)
    }

    func encoded<T: Encodable>(_ value: T) -> Data {
        (try? JSONEncoder().encode(value)) ?? Data()
    }

    func seedVersion(_ version: Int) {
        store.setData(encoded(version), forKey: "schemaVersion")
    }

    // MARK: What each switch controls

    @Test func onlyTheNewStepSwitchesStartOn() {
        #expect(load().cueChoices == CueChoices(stepSound: true, stepVibration: true, repetitionVibration: false,
                                                waitVibration: false, restVibration: false))
    }

    /// 10 s, then 2 × (5 s + 2 s wait), then 6 s, then rest. The changes: step, wait, repetition, wait, step, rest.
    @Test(arguments: [
        (0, 0, 2), (1, 2, 0), (2, 1, 0), (3, 2, 0), (4, 1, 0)
    ])
    func eachSwitchPlaysOnlyItsOwnChanges(_ index: Int, _ vibrations: Int, _ sounds: Int) throws {
        var choices = Self.allOff
        choices[keyPath: Self.switches[index]] = true
        let cues = GuidanceCueTests()
        let timer = try cues.start(choices: choices)
        cues.run(timer, seconds: 60)
        #expect(cues.output.vibrations == vibrations)
        #expect(cues.output.sounds.count == sounds)

        // The other way round: everything else on.
        var others = GuidanceCueTests.allOn
        others[keyPath: Self.switches[index]] = false
        let rest = GuidanceCueTests()
        let second = try rest.start(choices: others)
        rest.run(second, seconds: 60)
        #expect(rest.output.vibrations == 6 - vibrations)
        #expect(rest.output.sounds.count == 2 - sounds)
    }

    @Test func everythingOffPlaysNothingAndTheTimerIsTheSame() throws {
        var results: [(TimerStore.TimerState, [RecordingNotificationScheduler.Call], [String])] = []
        for choices in [Self.allOff, GuidanceCueTests.allOn] {
            let cues = GuidanceCueTests()
            let timer = try cues.start(choices: choices)
            cues.run(timer, seconds: 60)
            #expect(cues.output.vibrations == (choices == Self.allOff ? 0 : 6))
            #expect(cues.output.sounds.count == (choices == Self.allOff ? 0 : 2))
            #expect(timer.state.phase == .completed)
            var state = timer.state
            state.cycleID = nil
            state.namedRoutineID = nil
            results.append((state, cues.alerts.calls, cues.records.writtenKeys))
        }
        #expect(results[0].0 == results[1].0)
        #expect(results[0].1 == results[1].1)
        #expect(results[0].2 == results[1].2)
    }

    /// A new run of a one-step routine starts with a repetition, but it is a new step.
    @Test func aNewRunOfAOneStepRoutineIsANewStep() throws {
        let steps = [RoutineStep(durationSeconds: 8, repeatCount: 2, waitSeconds: 2)]
        var choices = Self.allOff
        choices.repetitionVibration = true
        let repetitions = GuidanceCueTests()
        repetitions.run(try repetitions.start(steps, repeats: true, choices: choices), seconds: 60)
        #expect(repetitions.output.vibrations == 3)

        let runs = GuidanceCueTests()
        runs.run(try runs.start(steps, repeats: true, choices: CueChoices()), seconds: 60)
        #expect(runs.output.vibrations == 2)
        #expect(runs.output.sounds.count == 2)
    }

    @Test func aLateCheckInAWaitUsesTheWaitSwitch() throws {
        for (wait, expected) in [(true, 1), (false, 0)] {
            var choices = GuidanceCueTests.allOn
            choices.waitVibration = wait
            let cues = GuidanceCueTests()
            cues.jump(try cues.start(choices: choices), seconds: 15.5)
            #expect(cues.output.vibrations == expected)
            #expect(cues.output.sounds.isEmpty)
        }
    }

    /// A muted change still moves the position on, so it neither repeats nor hides the next cue.
    @Test func aCueAfterAMutedOnePlays() throws {
        let cues = GuidanceCueTests()
        let timer = try cues.start(choices: CueChoices(stepSound: false, stepVibration: false, waitVibration: true))
        cues.run(timer, seconds: 10)
        #expect(cues.output.vibrations == 0)
        cues.run(timer, seconds: 5)
        #expect(cues.output.vibrations == 1)
    }

    // MARK: Saving

    @Test func eachSwitchSavesOnlyTheCueRecordAndSurvivesRelaunch() {
        for choice in Self.switches {
            let timer = load()
            timer.configuration.durationASeconds += 60
            let saved = store.values.filter { $0.key != "cues" }
            let mark = store.writtenKeys.count
            let isOn = !timer.cueChoices[keyPath: choice]

            timer.setCue(choice, to: isOn)
            timer.setCue(choice, to: isOn)

            #expect(Array(store.writtenKeys.dropFirst(mark)) == ["cues"])
            #expect(store.values.filter { $0.key != "cues" } == saved)
            #expect(load().cueChoices == timer.cueChoices)
        }
        // Every switch was flipped once from its default.
        #expect(load().cueChoices == CueChoices(stepSound: false, stepVibration: false, repetitionVibration: true,
                                                waitVibration: true, restVibration: true))
    }

    @Test(arguments: [
        (#"{"stepSound":false}"#, CueChoices(stepSound: false)),
        (#"{"waitVibration":true,"stepVibration":"yes"}"#, CueChoices(waitVibration: true)),
        ("{}", CueChoices()),
        ("not json", CueChoices()),
        ("[]", CueChoices()),
    ])
    func aPartialOrUnreadableRecordKeepsWhatItHolds(_ json: String, _ expected: CueChoices) {
        let configuration = encoded(TimerStore.Configuration(durationASeconds: 600, durationBSeconds: 120))
        seedVersion(TimerStore.currentSchemaVersion)
        store.setData(configuration, forKey: "config")
        store.setData(Data(json.utf8), forKey: "cues")
        let mark = store.writtenKeys.count

        let timer = load()

        #expect(timer.cueChoices == expected)
        #expect(timer.configuration.durationASeconds == 600)
        #expect(timer.notice == nil)
        #expect(store.writtenKeys.count == mark)
    }

    @Test func versionFiveKeepsItsDataAndGetsTheDefaults() throws {
        let routine = RoutineExamples.deskStretches
        let configuration = TimerStore.Configuration(durationASeconds: 600, durationBSeconds: 300, breakRoutineID: routine.id)
        let state = TimerStore.TimerState(phase: .runningB, endTimestamp: clock.now.addingTimeInterval(250), cycleID: UUID(),
                                          namedRoutineID: routine.id, activeRoutineID: routine.id)
        seedVersion(5)
        store.setData(encoded(configuration), forKey: "config")
        store.setData(encoded(state), forKey: "state")
        store.setData(encoded([routine]), forKey: "routines")
        let mark = store.writtenKeys.count

        let timer = load()

        #expect(timer.configuration == configuration)
        #expect(timer.state == state)
        #expect(timer.routines == [.readable(routine)])
        #expect(timer.guidedPosition != nil)
        #expect(timer.cueChoices == CueChoices())
        #expect(timer.notice == nil)
        #expect(Array(store.writtenKeys.dropFirst(mark)) == ["schemaVersion"])
        #expect(store.values["schemaVersion"] == Data("6".utf8))
    }

    // MARK: After an unsupported version

    /// The switch writes only its own record, so the unsupported data stays and the choice still survives.
    @Test func aSwitchBeforeAnyTimerSaveLeavesTheUnsupportedDataAlone() {
        seedVersion(TimerStore.currentSchemaVersion + 1)
        store.setData(Data("newer".utf8), forKey: "config")
        let timer = load()
        timer.configuration.durationASeconds = 900
        let mark = store.writtenKeys.count

        timer.setCue(\.waitVibration, to: true)

        #expect(Array(store.writtenKeys.dropFirst(mark)) == ["cues"])
        #expect(store.values["config"] == Data("newer".utf8))
        let relaunched = load()
        #expect(relaunched.cueChoices.waitVibration)
        #expect(relaunched.configuration == TimerStore.Configuration())

        // The timer's first save then replaces the unsupported data and keeps the choice.
        relaunched.startFocus()
        #expect(store.values["schemaVersion"] == encoded(TimerStore.currentSchemaVersion))
        #expect(load().cueChoices.waitVibration)
        #expect(load().state.phase == .runningA)
    }

    @Test func aTimerSaveFirstLeavesTheCueRecordAlone() {
        seedVersion(TimerStore.currentSchemaVersion + 1)
        store.setData(Data(#"{"stepSound":false}"#.utf8), forKey: "cues")
        let timer = load()
        timer.configuration.durationASeconds = 900
        let mark = store.writtenKeys.count

        timer.startFocus()

        #expect(!store.writtenKeys.dropFirst(mark).contains("cues"))
        timer.setCue(\.restVibration, to: true)
        #expect(store.writtenKeys.last == "cues")
        let relaunched = load()
        #expect(relaunched.cueChoices == CueChoices(stepSound: false, restVibration: true))
        #expect(relaunched.configuration.durationASeconds == 900)
    }

    // MARK: Notifications denied

    @Test func deniedNotificationsChangeNoChoice() async {
        alerts.status = .denied
        let timer = load()
        await timer.alertPermissionCheck?.value
        #expect(timer.alertsDenied)
        #expect(timer.cueChoices.stepSound)
        timer.setCue(\.stepSound, to: false)
        #expect(!load().cueChoices.stepSound)

        alerts.status = .authorized
        timer.activate()
        await timer.alertPermissionCheck?.value
        #expect(!timer.alertsDenied)
        #expect(!timer.cueChoices.stepSound)
    }
}
