import Foundation
import Testing
@testable import FocusTimer

/// I56: adding, editing, duplicating, reordering, and deleting a routine's steps through `TimerStore`.
@MainActor
struct TimerStoreStepEditingTests {
    let clock = FakeClock()
    let store = InMemoryStore()
    let notifications = RecordingNotificationScheduler()

    let neck = RoutineStep(name: "Stretch your neck", durationSeconds: 5, repeatCount: 10, waitSeconds: 2)
    let shoulders = RoutineStep(name: "Shoulders up", durationSeconds: 3, repeatCount: 10)
    let relax = RoutineStep(name: "Relax", durationSeconds: 30)

    func makeTimer() -> TimerStore {
        TimerStore(clock: clock, store: store, notifications: notifications, ticksAutomatically: false)
            .withOneMinutePhases(unlessSavedIn: store)
    }

    func steps(_ timer: TimerStore, _ id: UUID) -> [RoutineStep]? {
        for entry in timer.routines {
            if case .readable(let routine) = entry, routine.id == id { return routine.steps }
        }
        return nil
    }

    func savedSteps(_ id: UUID) -> [RoutineStep]? {
        for entry in SavedRecords(store: store).loadRoutines().value ?? [] {
            if case .readable(let routine) = entry, routine.id == id { return routine.steps }
        }
        return nil
    }

    /// A routine holding the given steps.
    func routine(with steps: [RoutineStep], in timer: TimerStore) throws -> UUID {
        let id = try #require(timer.createRoutine(named: "Desk stretches"))
        for step in steps {
            try #require(timer.addStep(step, toRoutine: id))
        }
        return id
    }

    // MARK: Adding

    @Test func addAppendsTheStepAndSavesIt() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck], in: timer)

        #expect(timer.addStep(relax, toRoutine: id))

        #expect(steps(timer, id) == [neck, relax])
        #expect(savedSteps(id) == [neck, relax])
    }

    @Test func theNameIsTrimmedWhenSaved() throws {
        let timer = makeTimer()
        let id = try routine(with: [], in: timer)

        timer.addStep(RoutineStep(name: "  Relax \n", durationSeconds: 30), toRoutine: id)

        #expect(steps(timer, id) == [relax])
    }

    @Test(arguments: [
        RoutineStep(durationSeconds: 0),
        RoutineStep(durationSeconds: 3601),
        RoutineStep(durationSeconds: 5, repeatCount: 0),
        RoutineStep(durationSeconds: 5, repeatCount: 101),
        RoutineStep(durationSeconds: 5, repeatCount: 2, waitSeconds: 3601),
        RoutineStep(name: String(repeating: "a", count: RoutineStep.nameLimit + 1), durationSeconds: 5),
    ])
    func anInvalidStepIsNotSaved(_ step: RoutineStep) throws {
        let timer = makeTimer()
        let id = try routine(with: [relax], in: timer)
        let mark = store.writtenKeys.count

        #expect(!timer.addStep(step, toRoutine: id))
        #expect(!timer.updateStep(at: 0, inRoutine: id, to: step))

        #expect(steps(timer, id) == [relax])
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    @Test func theBoundsThemselvesCanBeSaved() throws {
        let timer = makeTimer()
        let id = try routine(with: [], in: timer)
        let largest = RoutineStep(name: String(repeating: "a", count: RoutineStep.nameLimit), durationSeconds: 3600,
                                  repeatCount: 100, waitSeconds: 3600)
        let smallest = RoutineStep(durationSeconds: 1, repeatCount: 2, waitSeconds: 0)

        #expect(timer.addStep(largest, toRoutine: id))
        #expect(timer.addStep(smallest, toRoutine: id))
        #expect(steps(timer, id)?.count == 2)
    }

    @Test func aDamagedOrMissingRoutineTakesNoSteps() throws {
        let timer = makeTimer()
        #expect(!timer.addStep(relax, toRoutine: UUID()))

        let damagedID = UUID()
        let json = "[{\"id\": \"\(damagedID.uuidString)\", \"name\": \"Morning set\", \"steps\": [{\"kind\": \"video\"}]}]"
        store.setData(Data(json.utf8), forKey: "routines")
        store.setData((try? JSONEncoder().encode(TimerStore.currentSchemaVersion)) ?? Data(), forKey: "schemaVersion")
        let relaunched = makeTimer()

        #expect(!relaunched.addStep(relax, toRoutine: damagedID))
        guard case .damaged = relaunched.routines.first else {
            Issue.record("the damaged entry should stay damaged")
            return
        }
    }

    // MARK: Editing

    @Test func updateReplacesTheStepAndSavesIt() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, relax], in: timer)
        var edited = relax
        edited.durationSeconds = 45

        #expect(timer.updateStep(at: 1, inRoutine: id, to: edited))

        #expect(steps(timer, id) == [neck, edited])
        #expect(savedSteps(id) == [neck, edited])
    }

    @Test func anUnchangedStepWritesNothing() throws {
        let timer = makeTimer()
        let id = try routine(with: [relax], in: timer)
        let mark = store.writtenKeys.count

        #expect(timer.updateStep(at: 0, inRoutine: id, to: relax))
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    @Test func aStepSavedOutOfRangeCanBeFixed() throws {
        let broken = Routine(id: UUID(), name: "Desk stretches", steps: [RoutineStep(durationSeconds: 0)])
        store.setData((try? JSONEncoder().encode([broken])) ?? Data(), forKey: "routines")
        store.setData((try? JSONEncoder().encode(TimerStore.currentSchemaVersion)) ?? Data(), forKey: "schemaVersion")
        let timer = makeTimer()

        #expect(timer.updateStep(at: 0, inRoutine: broken.id, to: relax))
        #expect(steps(timer, broken.id) == [relax])
    }

    @Test func outOfRangeIndexesChangeNothing() throws {
        let timer = makeTimer()
        let id = try routine(with: [relax], in: timer)
        let mark = store.writtenKeys.count

        #expect(!timer.updateStep(at: 1, inRoutine: id, to: neck))
        #expect(!timer.updateStep(at: -1, inRoutine: id, to: neck))
        #expect(!timer.duplicateStep(at: 1, inRoutine: id))
        timer.deleteSteps(at: IndexSet(integer: 1), inRoutine: id)
        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 3), to: 0)
        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 0), to: 5)

        #expect(steps(timer, id) == [relax])
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    // MARK: Duplicating

    @Test func duplicateInsertsACopyRightAfterTheStep() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, relax], in: timer)

        #expect(timer.duplicateStep(at: 0, inRoutine: id))

        #expect(steps(timer, id) == [neck, neck, relax])
        #expect(savedSteps(id) == [neck, neck, relax])
    }

    @Test func theCopyIsIndependent() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck], in: timer)
        timer.duplicateStep(at: 0, inRoutine: id)
        var right = neck
        right.name = "Right side"

        timer.updateStep(at: 1, inRoutine: id, to: right)

        #expect(steps(timer, id) == [neck, right])
    }

    @Test func anInvalidSavedStepIsNotDuplicated() throws {
        let broken = Routine(id: UUID(), name: "Desk stretches", steps: [RoutineStep(durationSeconds: 0)])
        store.setData((try? JSONEncoder().encode([broken])) ?? Data(), forKey: "routines")
        store.setData((try? JSONEncoder().encode(TimerStore.currentSchemaVersion)) ?? Data(), forKey: "schemaVersion")
        let timer = makeTimer()

        #expect(!timer.duplicateStep(at: 0, inRoutine: broken.id))
        #expect(steps(timer, broken.id)?.count == 1)
    }

    // MARK: Ordering

    @Test func moveReordersAndSavesTheOrder() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, shoulders, relax], in: timer)

        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 2), to: 0)
        #expect(steps(timer, id) == [relax, neck, shoulders])

        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 0), to: 3)
        #expect(steps(timer, id) == [neck, shoulders, relax])
        #expect(savedSteps(id) == [neck, shoulders, relax])
    }

    @Test func aMoveToTheSamePlaceWritesNothing() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, relax], in: timer)
        let mark = store.writtenKeys.count

        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 0), to: 1)

        #expect(steps(timer, id) == [neck, relax])
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    @Test func theOrderSurvivesRelaunch() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, shoulders, relax], in: timer)
        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 1), to: 3)

        let relaunched = makeTimer()

        #expect(steps(relaunched, id) == [neck, relax, shoulders])
    }

    // MARK: Deleting

    @Test func deleteRemovesStepsAndSaves() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, shoulders, relax], in: timer)

        timer.deleteSteps(at: IndexSet(integer: 1), inRoutine: id)

        #expect(steps(timer, id) == [neck, relax])
        #expect(savedSteps(id) == [neck, relax])
    }

    @Test func aRoutineCanBeLeftWithNoSteps() throws {
        let timer = makeTimer()
        let id = try routine(with: [relax], in: timer)

        timer.deleteSteps(at: IndexSet(integer: 0), inRoutine: id)

        #expect(steps(timer, id) == [])
        #expect(makeTimer().routines.count == 1)
    }

    // MARK: The lock

    @Test func stepChangesAreRefusedWhileACycleRuns() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, relax], in: timer)
        timer.startFocus()
        let mark = store.writtenKeys.count

        #expect(!timer.addStep(shoulders, toRoutine: id))
        #expect(!timer.updateStep(at: 0, inRoutine: id, to: shoulders))
        #expect(!timer.duplicateStep(at: 0, inRoutine: id))
        timer.moveSteps(inRoutine: id, from: IndexSet(integer: 1), to: 0)
        timer.deleteSteps(at: IndexSet(integer: 0), inRoutine: id)

        #expect(steps(timer, id) == [neck, relax])
        #expect(!store.writtenKeys.dropFirst(mark).contains("routines"))
    }

    @Test func stepChangesWorkAgainInCycleComplete() throws {
        let timer = makeTimer()
        let id = try routine(with: [relax], in: timer)
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        timer.startBreak()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        #expect(timer.state.phase == .completed)

        #expect(timer.addStep(neck, toRoutine: id))
        #expect(steps(timer, id) == [relax, neck])
    }

    // MARK: Totals

    @Test func theSummaryAndTotalFollowTheSteps() throws {
        let timer = makeTimer()
        let id = try routine(with: [neck, shoulders, neck, relax], in: timer)
        guard case .readable(let saved) = timer.routines.first(where: { $0.id == id }) else {
            Issue.record("routine missing")
            return
        }

        #expect(saved.totalSeconds == 200)
        #expect(SettingsView.summary(of: saved) == "4 steps · 3 min 20 sec")
    }
}
