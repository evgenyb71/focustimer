import Foundation
import Testing
@testable import FocusTimer

@MainActor
struct TimerStoreRoutineChoiceTests {
    let clock = FakeClock()
    let store = InMemoryStore()
    let notifications = RecordingNotificationScheduler()

    let routine = RoutineExamples.deskStretches

    func encoded<T: Encodable>(_ value: T) -> Data {
        (try? JSONEncoder().encode(value)) ?? Data()
    }

    /// Seeds current-version records: Focus 1 min and Break 5 min, with the given choice and routines JSON.
    func seed(choice: UUID?, routinesJSON: Data?) {
        let configuration = TimerStore.Configuration(durationASeconds: 60, durationBSeconds: 5 * 60, breakRoutineID: choice)
        store.setData(encoded(configuration), forKey: "config")
        if let routinesJSON { store.setData(routinesJSON, forKey: "routines") }
        store.setData(encoded(TimerStore.currentSchemaVersion), forKey: "schemaVersion")
    }

    func makeTimer() -> TimerStore {
        TimerStore(clock: clock, store: store, notifications: notifications, ticksAutomatically: false)
    }

    func savedConfiguration() -> TimerStore.Configuration? {
        store.values["config"].flatMap { try? JSONDecoder().decode(TimerStore.Configuration.self, from: $0) }
    }

    func savedState() -> TimerStore.TimerState? {
        store.values["state"].flatMap { try? JSONDecoder().decode(TimerStore.TimerState.self, from: $0) }
    }

    // MARK: Launch

    @Test func noRoutinesAndPlainBreakByDefault() {
        let timer = makeTimer()
        #expect(timer.routines.isEmpty)
        #expect(timer.configuration.routineChoice == .plain)
        #expect(timer.breakOption == .plain)
        #expect(!timer.routineChoiceFellBack)
    }

    @Test func aChosenRoutineIsKeptWithoutWrites() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        let mark = store.writtenKeys.count

        let timer = makeTimer()

        #expect(timer.configuration.routineChoice == .routine(routine.id))
        #expect(timer.routines == [.readable(routine)])
        #expect(timer.breakOption == .guided(routine))
        #expect(Array(store.writtenKeys.dropFirst(mark)).isEmpty)
        #expect(timer.statusMessage != TimerStore.Notice.repair.text)
    }

    @Test(arguments: [false, true])
    func aDeletedChoiceFallsBackToPlainBreak(routinesRecordUnreadable: Bool) {
        let other = Routine(id: UUID(), name: "Other", steps: [RoutineExamples.relax])
        seed(choice: routine.id, routinesJSON: routinesRecordUnreadable ? Data("oops".utf8) : encoded([other]))
        let savedRoutines = store.values["routines"]

        let timer = makeTimer()

        #expect(timer.configuration.routineChoice == .plain)
        #expect(timer.routineChoiceFellBack)
        #expect(timer.breakOption == .plain)
        #expect(savedConfiguration()?.routineChoice == .plain)
        #expect(savedConfiguration()?.durationBSeconds == 5 * 60)
        #expect(timer.statusMessage == "The selected routine is no longer available. Plain Break has been selected.")
        // The routines record is never rewritten at launch.
        #expect(store.values["routines"] == savedRoutines)
    }

    @Test func aDamagedChosenRoutineStaysChosenAndCannotRun() {
        let json = "[{\"id\": \"\(routine.id.uuidString)\", \"name\": \"Broken\"}]"
        seed(choice: routine.id, routinesJSON: Data(json.utf8))
        let mark = store.writtenKeys.count

        let timer = makeTimer()

        #expect(timer.configuration.routineChoice == .routine(routine.id))
        #expect(!timer.routineChoiceFellBack)
        #expect(timer.breakOption == .unavailable(routineID: routine.id, reason: .damaged))
        #expect(Array(store.writtenKeys.dropFirst(mark)).isEmpty)
    }

    @Test func aChosenRoutineWithNoStepsOrTooLongCannotRun() {
        let empty = Routine(id: UUID(), name: "Empty", steps: [])
        seed(choice: empty.id, routinesJSON: encoded([empty, routine]))
        let timer = makeTimer()
        #expect(timer.breakOption == .unavailable(routineID: empty.id, reason: .noSteps))

        // 3:20 does not fit a 3-minute Break.
        timer.configuration = TimerStore.Configuration(durationASeconds: 60, durationBSeconds: 3 * 60, breakRoutineID: routine.id)
        #expect(timer.breakOption == .unavailable(routineID: routine.id, reason: .longerThanBreak(bySeconds: 20)))
    }

    @Test func unsupportedVersionHasNoRoutines() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        store.setData(encoded(TimerStore.currentSchemaVersion + 1), forKey: "schemaVersion")

        let timer = makeTimer()

        #expect(timer.routines.isEmpty)
        #expect(timer.configuration.routineChoice == .plain)
    }

    // MARK: The named choice

    @Test func focusNamesTheChoiceForTheWholeCycle() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        let timer = makeTimer()

        timer.startFocus()
        #expect(timer.state.namedChoice == .routine(routine.id))
        #expect(savedState()?.namedRoutineID == routine.id)

        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        #expect(timer.state.phase == .waitingForAConfirm)
        #expect(timer.state.namedRoutineID == routine.id)
        #expect(timer.namedChoiceCanStart)

        timer.startBreak()
        #expect(timer.state.namedRoutineID == routine.id)

        clock.advance(by: 5 * 60)
        timer.reconcileWithCurrentTime()
        #expect(timer.state.phase == .completed)
        #expect(timer.state.namedRoutineID == routine.id)

        timer.done()
        #expect(timer.state == TimerStore.TimerState())
    }

    @Test func plainBreakNamesNothingAndCanStart() {
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()

        #expect(timer.state.namedRoutineID == nil)
        #expect(timer.namedChoiceCanStart)
    }

    @Test func aChangedChoiceNoLongerMatchesTheAlert() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()

        timer.selectRoutine(.plain)

        timer.startBreakFromNotification(cycleID: timer.state.cycleID)
        #expect(timer.state.phase == .waitingForAConfirm)
        #expect(timer.breakOption.canStartAsChosen)
        #expect(!timer.namedChoiceCanStart)
    }

    @Test func aNamedRoutineThatCannotRunDoesNotStartFromTheAlert() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()

        timer.configuration.durationBSeconds = 3 * 60

        #expect(timer.state.namedChoice == timer.configuration.routineChoice)
        #expect(!timer.namedChoiceCanStart)
    }

    @Test func theNamedChoiceSurvivesRelaunchAndRepair() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.startFocus()
        timer.pauseOrResume()

        let relaunched = makeTimer()
        #expect(relaunched.state.paused)
        #expect(relaunched.state.namedRoutineID == routine.id)

        // A paused Focus with no time left is repaired to waiting, keeping the named routine.
        var broken = relaunched.state
        broken.remainingSeconds = 0
        #expect(broken.repaired.phase == .waitingForAConfirm)
        #expect(broken.repaired.namedRoutineID == routine.id)
        #expect(TimerStore.TimerState(phase: .idle, namedRoutineID: routine.id).repaired == TimerStore.TimerState())
    }

    @Test func immediateChoiceAndDeletionPreserveSavedDurations() {
        seed(choice: nil, routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.configuration.durationASeconds = 600
        timer.configuration.durationBSeconds = 120
        timer.selectRoutine(.routine(routine.id))
        timer.createRoutine(named: "Another")
        timer.renameRoutine(id: routine.id, to: "Renamed")
        #expect(makeTimer().configuration == .init(durationASeconds: 60, durationBSeconds: 300, breakRoutineID: routine.id))
        #expect(timer.configuration.durationBSeconds == 120)
        timer.deleteRoutine(at: 0)
        #expect(makeTimer().configuration == .init(durationASeconds: 60, durationBSeconds: 300))
    }

    @Test func onlyWaitingAllowsSelectionDuringACycle() {
        seed(choice: nil, routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.startFocus()
        for _ in 0..<2 {
            timer.selectRoutine(.routine(routine.id))
            #expect(timer.breakOption == .plain)
            timer.pauseOrResume()
        }
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        timer.selectRoutine(.routine(routine.id))
        #expect(!timer.canEditRoutines)
        #expect(!timer.namedChoiceCanStart)
        #expect(timer.canStart)
        #expect(timer.primaryButtonTitle == "Start Guided Break")
        timer.startBreakFromNotification(cycleID: timer.state.cycleID)
        #expect(timer.state.phase == .waitingForAConfirm)
        timer.startOrConfirmBreak()
        #expect(timer.state.activeRoutineID == routine.id)
        for _ in 0..<2 {
            timer.selectRoutine(.plain)
            #expect(timer.breakOption == .guided(routine))
            timer.pauseOrResume()
        }
        clock.advance(by: 300)
        timer.reconcileWithCurrentTime()
        timer.selectRoutine(.routine(routine.id))
        #expect(timer.breakOption == .guided(routine))
    }

    @Test(arguments: [180, 300])
    func alertCannotSubstitutePlainBreak(seconds: Int) {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.configuration.durationBSeconds = seconds
        timer.startFocus()
        let cycle = timer.state.cycleID
        clock.advance(by: 60)
        timer.startBreakFromNotification(cycleID: cycle)
        if seconds == 300 {
            #expect(timer.state.activeRoutineID == routine.id)
            let deadline = timer.state.endTimestamp
            clock.advance(by: 5)
            timer.startBreakFromNotification(cycleID: cycle)
            #expect(timer.state.endTimestamp == deadline)
        } else {
            #expect(timer.state.phase == .waitingForAConfirm)
            #expect(timer.primaryButtonTitle == "Start Plain Break")
            timer.startOrConfirmBreak()
            #expect(timer.state.phase == .runningB)
            #expect(timer.state.activeRoutineID == nil)
            #expect(timer.configuration.breakRoutineID == routine.id)
        }
    }

    @Test func correctedChoiceNeedsConfirmationAfterExpiredFocus() {
        seed(choice: routine.id, routinesJSON: encoded([routine]))
        makeTimer().startFocus()
        store.setData(encoded([Routine]()), forKey: "routines")
        clock.advance(by: 60)
        let timer = makeTimer()
        timer.startBreakFromNotification(cycleID: timer.state.cycleID)
        #expect(timer.state.phase == .waitingForAConfirm)
        #expect(timer.presentation.correction != nil)
        timer.startOrConfirmBreak()
        #expect(!timer.routineChoiceFellBack)
        #expect(timer.state.phase == .runningB)
    }

    @Test func explicitSelectionClearsCorrection() {
        seed(choice: UUID(), routinesJSON: encoded([routine]))
        let timer = makeTimer()
        timer.selectRoutine(.routine(routine.id))
        #expect(timer.notice == nil)
        #expect(!timer.routineChoiceFellBack)
    }

    @Test func waitingPickerRejectsInvalidChoicesAndKeepsTheCurrentSelection() {
        let empty = Routine(id: UUID(), name: "Empty", steps: [])
        seed(choice: routine.id, routinesJSON: encoded([routine, empty]))
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        timer.selectRoutine(.routine(empty.id))
        timer.selectRoutine(.routine(UUID()))
        #expect(timer.configuration.breakRoutineID == routine.id)
        #expect(savedConfiguration()?.breakRoutineID == routine.id)
    }

    @Test func damagedChoiceSurvivesAlertAndPlainStart() {
        let broken = [["id": routine.id.uuidString, "name": "Broken"]]
        seed(choice: routine.id, routinesJSON: encoded(broken))
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.startBreakFromNotification(cycleID: timer.state.cycleID)
        #expect(timer.state.phase == .waitingForAConfirm)
        let summary = timer.summary(for: timer.configuration.routineChoice)
        #expect(summary.title == "Broken")
        #expect(summary.unavailable)
        #expect(timer.primaryButtonTitle == "Start Plain Break")
        timer.startOrConfirmBreak()
        #expect(timer.state.phase == .runningB)
        #expect(timer.configuration.breakRoutineID == routine.id)
    }
}
