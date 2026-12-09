import Foundation
import Testing
@testable import FocusTimer

/// I56: the step editor's fields: a new step's empty state, when Save is available and why not, unsaved changes,
/// and the wheels' limits. The step rules themselves are tested in `RoutineStepTests`.
struct StepDraftTests {
    let neck = RoutineStep(name: "Stretch your neck", durationSeconds: 5, repeatCount: 10, waitSeconds: 2)

    @Test func aNewStepStartsEmptyAtOnceAndCannotBeSaved() {
        let draft = StepDraft()

        #expect(draft.isNew)
        #expect(draft.durationSeconds == nil)
        #expect(draft.repeatCount == 1)
        #expect(!draft.canSave)
        #expect(!draft.hasChanges)
        #expect(draft.message?.text == "Set a duration to save this step.")
        #expect(draft.message?.isProblem == false)
    }

    @Test func aDurationIsEnoughToSave() {
        var draft = StepDraft()
        draft.durationSeconds = 30

        #expect(draft.canSave)
        #expect(draft.message == nil)
        #expect(draft.hasChanges)
        #expect(draft.step == RoutineStep(durationSeconds: 30))
    }

    @Test func anUnsetWaitSavesAsZero() {
        var draft = StepDraft()
        draft.durationSeconds = 5
        draft.repeatCount = 3

        #expect(draft.step.waitSeconds == 0)
        #expect(draft.step.lengthSeconds == 15)
    }

    @Test func aDurationOfZeroExplainsItselfInAmber() {
        var draft = StepDraft(editing: neck)
        draft.durationSeconds = 0

        #expect(!draft.canSave)
        #expect(draft.message?.text == "Duration must be 1 s to 60 min.")
        #expect(draft.message?.isProblem == true)
        #expect(draft.step.lengthSeconds == nil)
    }

    @Test(arguments: [
        (RoutineStep(durationSeconds: 5, repeatCount: 101), "Repeat must be 1 to 100 times."),
        (RoutineStep(durationSeconds: 5, repeatCount: 2, waitSeconds: 4000), "Wait after each must be 0 s to 60 min."),
        (RoutineStep(name: String(repeating: "a", count: 201), durationSeconds: 5), "The name can be up to 200 characters."),
    ])
    func savedDataOutOfRangeExplainsItself(_ step: RoutineStep, _ text: String) {
        let draft = StepDraft(editing: step)

        #expect(!draft.canSave)
        #expect(draft.message?.text == text)
    }

    @Test func editingStartsFromTheStepWithNoChanges() {
        let draft = StepDraft(editing: neck)

        #expect(!draft.isNew)
        #expect(draft.step == neck)
        #expect(!draft.hasChanges)
        #expect(draft.canSave)
    }

    @Test func anyFieldCountsAsAChange() {
        var name = StepDraft(editing: neck)
        name.name = "Neck"
        var repeats = StepDraft(editing: neck)
        repeats.repeatCount = 9
        var wait = StepDraft(editing: neck)
        wait.waitSeconds = 3
        var newName = StepDraft()
        newName.name = "Relax"

        #expect(name.hasChanges)
        #expect(repeats.hasChanges)
        #expect(wait.hasChanges)
        #expect(newName.hasChanges)
    }

    @Test func changingBackIsNoChange() {
        var draft = StepDraft(editing: neck)
        draft.repeatCount = 1
        draft.repeatCount = 10

        #expect(!draft.hasChanges)
    }

    @Test func onceKeepsTheHiddenWaitButDoesNotCountIt() {
        var draft = StepDraft(editing: neck)
        draft.repeatCount = 1

        #expect(draft.step.waitSeconds == 2)
        #expect(draft.step.lengthSeconds == 5)
    }

    @Test func plainOnceAndCountsComeFromTheCatalog() {
        #expect(StepDraft.repeatText(2) == "2 ×")
        #expect(StepDraft.repeatText(100) == "100 ×")
    }

    @Test func repeatReadsOnceThenATimesSign() {
        #expect(StepDraft.repeatText(1) == "Once")
        #expect(StepDraft.repeatText(10) == "10 ×")
    }

    @Test(arguments: [
        (0, 0, 0), (0, 30, 30), (1, 30, 90), (59, 59, 3599), (60, 0, 3600), (60, 30, 3600), (61, 0, 3600), (-1, 70, 59),
    ])
    func theWheelsStayWithinSixtyMinutes(_ minutes: Int, _ seconds: Int, _ expected: Int) {
        #expect(StepDraft.seconds(minutes: minutes, seconds: seconds) == expected)
    }
}
