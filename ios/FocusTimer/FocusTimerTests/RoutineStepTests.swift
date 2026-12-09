import Foundation
import Testing
@testable import FocusTimer

struct RoutineStepTests {
    // MARK: Length (I37: repeat × (duration + wait after each))

    @Test func onceIsTheDuration() {
        let relax = RoutineStep(name: "Relax", durationSeconds: 30)
        #expect(relax.lengthSeconds == 30)
        #expect(relax.segments == [RoutineStep.Segment(kind: .whole, seconds: 30)])
    }

    @Test func onceIgnoresALeftoverWait() {
        let step = RoutineStep(durationSeconds: 30, repeatCount: 1, waitSeconds: 10)
        #expect(step.effectiveWaitSeconds == 0)
        #expect(step.lengthSeconds == 30)
        #expect(step.segments == [RoutineStep.Segment(kind: .whole, seconds: 30)])
        #expect(step.waitSeconds == 10)
        #expect(step.timeSummary == "30 sec")
    }

    @Test func twoRepetitionsHaveTwoWaitsIncludingTheFinalOne() {
        let step = RoutineStep(durationSeconds: 5, repeatCount: 2, waitSeconds: 2)
        #expect(step.lengthSeconds == 14)
        #expect(step.segments == [
            RoutineStep.Segment(kind: .repetition(index: 1, count: 2), seconds: 5),
            RoutineStep.Segment(kind: .wait(afterRepetition: 1, count: 2), seconds: 2),
            RoutineStep.Segment(kind: .repetition(index: 2, count: 2), seconds: 5),
            RoutineStep.Segment(kind: .wait(afterRepetition: 2, count: 2), seconds: 2),
        ])
    }

    @Test func zeroWaitAddsNoWaitSegments() {
        let shoulders = RoutineStep(name: "Shoulders up", durationSeconds: 3, repeatCount: 10)
        #expect(shoulders.lengthSeconds == 30)
        #expect(shoulders.segments.count == 10)
        #expect(shoulders.segments.allSatisfy { if case .repetition = $0.kind { true } else { false } })
    }

    @Test func roundTwoExampleIsOneHundredSeconds() {
        let step = RoutineStep(durationSeconds: 5, repeatCount: 10, waitSeconds: 5)
        #expect(step.lengthSeconds == 100)
    }

    @Test func exampleStepsHaveTheAgreedLengths() {
        #expect(RoutineExamples.neck.lengthSeconds == 70)
        #expect(RoutineExamples.shoulders.lengthSeconds == 30)
        #expect(RoutineExamples.leftHand.lengthSeconds == 70)
        #expect(RoutineExamples.relax.lengthSeconds == 30)
    }

    @Test func largestAllowedValues() {
        let step = RoutineStep(
            name: String(repeating: "a", count: RoutineStep.nameLimit),
            durationSeconds: 3600, repeatCount: 100, waitSeconds: 3600
        )
        #expect(step.isValid)
        #expect(step.lengthSeconds == 720_000)
        #expect(step.segments.count == 200)
    }

    // MARK: Bounds

    @Test(arguments: [
        (RoutineStep(name: String(repeating: "a", count: 201), durationSeconds: 30), RoutineStep.Problem.nameTooLong),
        (RoutineStep(durationSeconds: 0), .durationOutOfRange),
        (RoutineStep(durationSeconds: 3601), .durationOutOfRange),
        (RoutineStep(durationSeconds: 5, repeatCount: 0), .repeatOutOfRange),
        (RoutineStep(durationSeconds: 5, repeatCount: 101), .repeatOutOfRange),
        (RoutineStep(durationSeconds: 5, repeatCount: 2, waitSeconds: -1), .waitOutOfRange),
        (RoutineStep(durationSeconds: 5, repeatCount: 2, waitSeconds: 3601), .waitOutOfRange),
    ])
    func outOfRangeValuesAreInvalid(_ step: RoutineStep, _ problem: RoutineStep.Problem) {
        #expect(step.problem == problem)
        #expect(step.lengthSeconds == nil)
        #expect(step.segments.isEmpty)
    }

    @Test func smallestAllowedValuesAreValid() {
        #expect(RoutineStep(durationSeconds: 1, repeatCount: 1, waitSeconds: 0).isValid)
    }

    @Test func aWaitOutOfRangeAtOnceIsStillInvalid() {
        // The record still breaks a bound, even though the wait is not counted.
        #expect(RoutineStep(durationSeconds: 5, repeatCount: 1, waitSeconds: 3601).problem == .waitOutOfRange)
    }

    // MARK: Text

    @Test func unnamedStepShowsItsTime() {
        #expect(RoutineStep(durationSeconds: 30).title == "30 sec")
        #expect(RoutineStep(name: "  ", durationSeconds: 5, repeatCount: 10, waitSeconds: 2).title == "10 × 5 sec, wait 2 sec")
        #expect(RoutineStep(durationSeconds: 3, repeatCount: 10).title == "10 × 3 sec")
        #expect(RoutineExamples.relax.title == "Relax")
    }

    @Test func shortDurations() {
        // I60: Apple's formatters in short words, approved in the text review.
        #expect(RoutineStep.shortDuration(45) == "45 sec")
        #expect(RoutineStep.shortDuration(120) == "2 min")
        #expect(RoutineStep.shortDuration(90) == "1 min 30 sec")
        #expect(RoutineStep.shortDuration(0) == "0 sec")
        #expect(RoutineStep.shortDuration(3600) == "60 min")
    }
}
