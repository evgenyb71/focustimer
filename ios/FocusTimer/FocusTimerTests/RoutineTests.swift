import Foundation
import Testing
@testable import FocusTimer

struct RoutineTests {
    let example = RoutineExamples.deskStretches

    // MARK: Totals and fit

    @Test func exampleRoutineIsThreeTwenty() {
        #expect(example.totalSeconds == 200)
        #expect(example.segments.count == 20 + 10 + 20 + 1)
        #expect(example.segments.last == Routine.Segment(stepIndex: 3, segment: RoutineStep.Segment(kind: .whole, seconds: 30)))
    }

    @Test(arguments: [(15 * 60, nil), (5 * 60, nil), (3 * 60, Routine.Unavailability.longerThanBreak(bySeconds: 20))])
    func exampleRoutineInABreak(_ breakSeconds: Int, _ expected: Routine.Unavailability?) {
        #expect(example.unavailability(inBreakOf: breakSeconds) == expected)
    }

    @Test func exactFitRunsAndOneSecondMoreDoesNot() {
        let fits = Routine(id: UUID(), name: "Fit", steps: [RoutineStep(durationSeconds: 60, repeatCount: 5)])
        #expect(fits.totalSeconds == 300)
        #expect(fits.unavailability(inBreakOf: 300) == nil)

        let tooLong = Routine(id: UUID(), name: "Long", steps: fits.steps + [RoutineStep(durationSeconds: 1)])
        #expect(tooLong.unavailability(inBreakOf: 300) == .longerThanBreak(bySeconds: 1))
    }

    @Test func routineWithNoStepsCannotRun() {
        let empty = Routine(id: UUID(), name: "Empty", steps: [])
        #expect(empty.unavailability(inBreakOf: 900) == .noSteps)
    }

    @Test func routineWithAnInvalidStepCannotRunAndHasNoTotal() {
        let routine = Routine(id: UUID(), name: "Bad", steps: [RoutineExamples.relax, RoutineStep(durationSeconds: 0)])
        #expect(routine.totalSeconds == nil)
        #expect(routine.unavailability(inBreakOf: 900) == .invalidStep(index: 1, problem: .durationOutOfRange))
    }

    // MARK: The choice

    @Test func plainChoiceIsPlain() {
        #expect(BreakOption(.plain, routines: [], breakSeconds: 300) == .plain)
        #expect(RoutineChoice(routineID: nil) == .plain)
    }

    @Test func runnableRoutineIsGuided() {
        let option = BreakOption(.routine(example.id), routines: [.readable(example)], breakSeconds: 300)
        #expect(option == .guided(example))
        #expect(option.canStartAsChosen)
    }

    @Test func routineLongerThanTheBreakIsUnavailable() {
        let option = BreakOption(.routine(example.id), routines: [.readable(example)], breakSeconds: 180)
        #expect(option == .unavailable(routineID: example.id, reason: .longerThanBreak(bySeconds: 20)))
        #expect(!option.canStartAsChosen)
    }

    @Test func damagedAndMissingRoutinesAreUnavailable() {
        let id = UUID()
        let damaged = BreakOption(.routine(id), routines: [.damaged(id: id, raw: Data())], breakSeconds: 300)
        #expect(damaged == .unavailable(routineID: id, reason: .damaged))
        let missing = BreakOption(.routine(id), routines: [.readable(example)], breakSeconds: 300)
        #expect(missing == .unavailable(routineID: id, reason: .missing))
    }

    @Test func noRoutinesWithPlainChosen() {
        #expect(BreakOption(.plain, routines: [], breakSeconds: 300).canStartAsChosen)
    }
}
