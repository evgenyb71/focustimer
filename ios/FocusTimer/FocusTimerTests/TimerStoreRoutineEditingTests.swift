import Foundation
import Testing
@testable import FocusTimer

@MainActor
struct TimerStoreRoutineEditingTests {
    let clock = FakeClock()
    let store = InMemoryStore()
    let notifications = RecordingNotificationScheduler()

    func makeTimer() -> TimerStore {
        TimerStore(clock: clock, store: store, notifications: notifications, ticksAutomatically: false)
            .withOneMinutePhases(unlessSavedIn: store)
    }

    func savedRoutines() -> [SavedRoutine]? {
        SavedRecords(store: store).loadRoutines().value
    }

    func names(_ routines: [SavedRoutine]) -> [String?] {
        routines.map(\.name)
    }

    /// Seeds a routines record holding one readable routine and one damaged entry.
    func seedWithDamaged() -> UUID {
        let good = Routine(id: UUID(), name: "Desk stretches", steps: [])
        let goodJSON = String(decoding: (try? JSONEncoder().encode(good)) ?? Data(), as: UTF8.self)
        let json = "[\(goodJSON), {\"id\": \"\(UUID().uuidString)\", \"name\": \"Morning set\", \"steps\": [{\"kind\": \"video\"}]}]"
        store.setData(Data(json.utf8), forKey: "routines")
        store.setData((try? JSONEncoder().encode(TimerStore.currentSchemaVersion)) ?? Data(), forKey: "schemaVersion")
        return good.id
    }

    // MARK: When routines can change

    @Test func routinesCanChangeOnlyInIdleAndCompleted() {
        let timer = makeTimer()
        #expect(timer.canEditRoutines)
        timer.startFocus()
        #expect(!timer.canEditRoutines)
        timer.pauseOrResume()
        #expect(!timer.canEditRoutines)
        timer.pauseOrResume()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        #expect(timer.state.phase == .waitingForAConfirm)
        #expect(!timer.canEditRoutines)
        timer.startBreak()
        #expect(!timer.canEditRoutines)
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        #expect(timer.state.phase == .completed)
        #expect(timer.canEditRoutines)
    }

    @Test func changesAreRefusedWhileACycleRuns() throws {
        let timer = makeTimer()
        let id = try #require(timer.createRoutine(named: "Desk stretches"))
        timer.startFocus()
        let mark = store.writtenKeys.count

        #expect(timer.createRoutine(named: "Eye rest") == nil)
        #expect(!timer.renameRoutine(id: id, to: "Neck"))
        timer.deleteRoutine(at: 0)

        #expect(names(timer.routines) == ["Desk stretches"])
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    // MARK: Creating

    @Test func createAddsANamedRoutineWithNoStepsAndSavesIt() throws {
        let timer = makeTimer()

        let id = try #require(timer.createRoutine(named: "  Desk stretches \n"))

        #expect(timer.routines == [.readable(Routine(id: id, name: "Desk stretches", steps: []))])
        #expect(savedRoutines() == timer.routines)
    }

    @Test func createSavesTheWholeDraftTogether() throws {
        let timer = makeTimer()
        let step = RoutineStep(name: " Stretch ", durationSeconds: 30, repeatCount: 1, waitSeconds: 0)

        let mark = store.writtenKeys.count
        let id = try #require(timer.createRoutine(named: " Desk stretches ", steps: [step], repeats: true))

        let savedStep = RoutineStep(name: "Stretch", durationSeconds: 30, repeatCount: 1, waitSeconds: 0)
        #expect(savedRoutines() == [.readable(Routine(id: id, name: "Desk stretches", steps: [savedStep], repeats: true))])
        #expect(store.writtenKeys.dropFirst(mark).filter { $0 == "routines" }.count == 1)
    }

    @Test func deletingTheLastStepTurnsRepeatOff() throws {
        let timer = makeTimer()
        let step = RoutineStep(name: "", durationSeconds: 30, repeatCount: 1, waitSeconds: 0)
        let id = try #require(timer.createRoutine(named: "Desk stretches", steps: [step, step], repeats: true))

        timer.deleteSteps(at: IndexSet(integer: 0), inRoutine: id)
        #expect(savedRoutines() == [.readable(Routine(id: id, name: "Desk stretches", steps: [step], repeats: true))])

        timer.deleteSteps(at: IndexSet(integer: 0), inRoutine: id)
        #expect(savedRoutines() == [.readable(Routine(id: id, name: "Desk stretches", steps: []))])

        #expect(timer.addStep(step, toRoutine: id))
        #expect(timer.routines == [.readable(Routine(id: id, name: "Desk stretches", steps: [step]))])
    }

    @Test func oneInvalidStepRefusesTheWholeDraft() {
        let timer = makeTimer()
        let valid = RoutineStep(name: "", durationSeconds: 30, repeatCount: 1, waitSeconds: 0)
        let invalid = RoutineStep(name: "", durationSeconds: 0, repeatCount: 1, waitSeconds: 0)
        let mark = store.writtenKeys.count

        #expect(timer.createRoutine(named: "Desk stretches", steps: [valid, invalid], repeats: true) == nil)
        #expect(timer.routines.isEmpty)
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    @Test func routinesSurviveRelaunchInOrder() {
        let timer = makeTimer()
        timer.createRoutine(named: "Desk stretches")
        timer.createRoutine(named: "Eye rest")

        let relaunched = makeTimer()

        #expect(names(relaunched.routines) == ["Desk stretches", "Eye rest"])
    }

    @Test(arguments: ["", "   ", "\n", String(repeating: "a", count: Routine.nameLimit + 1)])
    func invalidNamesCreateNothing(_ name: String) {
        let timer = makeTimer()
        #expect(timer.createRoutine(named: name) == nil)
        #expect(timer.routines.isEmpty)
        #expect(store.values["routines"] == nil)
    }

    @Test func theLimitCountsCharactersAsUsersSeeThem() {
        #expect(Routine.validatedName(String(repeating: "a", count: Routine.nameLimit)) != nil)
        #expect(Routine.validatedName(String(repeating: "🧘🏽", count: Routine.nameLimit)) != nil)
        #expect(Routine.validatedName(String(repeating: "🧘🏽", count: Routine.nameLimit + 1)) == nil)
    }

    @Test func creatingInCycleCompleteIsAllowed() {
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        timer.startBreak()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()

        #expect(timer.createRoutine(named: "Desk stretches") != nil)
    }

    // MARK: Renaming

    @Test func renameChangesTheNameAndSavesIt() throws {
        let timer = makeTimer()
        let id = try #require(timer.createRoutine(named: "Desk stretches"))

        #expect(timer.renameRoutine(id: id, to: " Neck reset "))

        #expect(names(timer.routines) == ["Neck reset"])
        #expect(savedRoutines().map(names) == ["Neck reset"])
    }

    @Test func anEmptyNameKeepsTheLastOne() throws {
        let timer = makeTimer()
        let id = try #require(timer.createRoutine(named: "Desk stretches"))

        #expect(!timer.renameRoutine(id: id, to: "  "))

        #expect(names(timer.routines) == ["Desk stretches"])
    }

    @Test func theSameNameWritesNothing() throws {
        let timer = makeTimer()
        let id = try #require(timer.createRoutine(named: "Desk stretches"))
        let mark = store.writtenKeys.count

        #expect(timer.renameRoutine(id: id, to: "Desk stretches"))

        #expect(store.writtenKeys.count == mark)
    }

    @Test func aDamagedRoutineCannotBeRenamed() throws {
        _ = seedWithDamaged()
        let timer = makeTimer()
        let damagedID = try #require(timer.routines[1].id)

        #expect(!timer.renameRoutine(id: damagedID, to: "Fixed"))
    }

    // MARK: Deleting and damaged entries

    @Test func deleteRemovesTheRoutineAndSaves() {
        let timer = makeTimer()
        timer.createRoutine(named: "Desk stretches")
        timer.createRoutine(named: "Eye rest")

        timer.deleteRoutine(at: 0)

        #expect(names(timer.routines) == ["Eye rest"])
        #expect(savedRoutines().map(names) == ["Eye rest"])
    }

    @Test func deletingTheChosenRoutineReturnsToPlainBreak() throws {
        let timer = makeTimer()
        let id = try #require(timer.createRoutine(named: "Desk stretches"))
        timer.configuration.breakRoutineID = id

        timer.deleteRoutine(at: 0)

        #expect(timer.configuration.routineChoice == .plain)
        let saved = store.values["config"].flatMap { try? JSONDecoder().decode(TimerStore.Configuration.self, from: $0) }
        #expect(saved?.routineChoice == .plain)
    }

    @Test func aDamagedRoutineIsListedWithItsNameAndKeptWhenOthersChange() throws {
        _ = seedWithDamaged()
        let timer = makeTimer()
        guard case .damaged(_, let raw) = timer.routines[1] else {
            Issue.record("expected a damaged entry")
            return
        }
        #expect(timer.routines[1].name == "Morning set")

        timer.createRoutine(named: "Eye rest")

        let saved = try #require(savedRoutines())
        #expect(names(saved) == ["Desk stretches", "Morning set", "Eye rest"])
        guard case .damaged(_, let savedRaw) = saved[1] else {
            Issue.record("expected the damaged entry kept")
            return
        }
        let original = try JSONSerialization.jsonObject(with: raw) as? NSDictionary
        let rewritten = try JSONSerialization.jsonObject(with: savedRaw) as? NSDictionary
        #expect(original == rewritten)
    }

    @Test func removingADamagedRoutineKeepsTheOthers() throws {
        let goodID = seedWithDamaged()
        let timer = makeTimer()

        timer.deleteRoutine(at: 1)

        #expect(timer.routines.map(\.id) == [goodID])
        #expect(try #require(savedRoutines()).map(\.id) == [goodID])
    }

    @Test func aDamagedEntryWithoutANameHasNone() {
        #expect(SavedRoutine.damaged(id: nil, raw: Data("42".utf8)).name == nil)
        #expect(SavedRoutine.damaged(id: nil, raw: Data("{\"name\": \"  \"}".utf8)).name == nil)
    }

    @Test func outOfRangeDeletesDoNothing() {
        let timer = makeTimer()
        timer.createRoutine(named: "Desk stretches")
        let mark = store.writtenKeys.count

        timer.deleteRoutine(at: 5)
        timer.deleteRoutine(at: -1)

        #expect(timer.routines.count == 1)
        #expect(store.writtenKeys.count == mark)
    }

    // MARK: The list's summary

    @Test func summaryShowsNoStepsYetThenStepsAndLength() {
        let empty = Routine(id: UUID(), name: "Desk stretches", steps: [])
        #expect(SettingsView.summary(of: empty) == "No steps yet")
        #expect(SettingsView.summary(of: RoutineExamples.deskStretches) == "4 steps · 3 min 20 sec")
        #expect(SettingsView.summary(of: Routine(id: UUID(), name: "Relax", steps: [RoutineExamples.relax])) == "1 step · 30 sec")
    }
}
