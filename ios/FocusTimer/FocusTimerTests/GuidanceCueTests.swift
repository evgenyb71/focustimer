import Foundation
import Testing
import UIKit
import UserNotifications
@testable import FocusTimer

/// Vibration and step sounds during a Guided Break in the open app (I41).
@MainActor
struct GuidanceCueTests {
    final class RecordingOutput: CueOutput {
        var vibrations = 0
        var sounds: [UUID] = []
        var removals = 0

        func vibrate() { vibrations += 1 }
        func playStepSound(id: UUID) { sounds.append(id) }
        func removeDeliveredStepSound() { removals += 1 }
    }

    let clock = FakeClock()
    let records = InMemoryStore()
    let alerts = RecordingNotificationScheduler()
    let output = RecordingOutput()
    let player: CuePlayer

    init() {
        player = CuePlayer(output: output)
    }

    /// 10 s, then 2 × (5 s + 2 s wait), then 6 s: 30 s in all.
    static let steps = [
        RoutineStep(durationSeconds: 10),
        RoutineStep(durationSeconds: 5, repeatCount: 2, waitSeconds: 2),
        RoutineStep(durationSeconds: 6)
    ]

    static let allOn = CueChoices(repetitionVibration: true, waitVibration: true, restVibration: true)

    /// A guided Break of one minute that has just started, with the player active. Every cue is on unless given.
    func start(_ steps: [RoutineStep] = steps, repeats: Bool = false, ticks: Bool = false,
               choices: CueChoices = allOn) throws -> TimerStore {
        let routine = Routine(id: UUID(), name: "Desk", steps: steps, repeats: repeats)
        records.setData(try JSONEncoder().encode([routine]), forKey: "routines")
        records.setData(try JSONEncoder().encode(choices), forKey: "cues")
        let timer = TimerStore(clock: clock, store: records, notifications: alerts, ticksAutomatically: ticks)
            .withOneMinutePhases(unlessSavedIn: records)
        timer.configuration.breakRoutineID = routine.id
        timer.startFocus()
        clock.advance(by: 60)
        timer.activate()
        player.activate(at: timer.guidedPosition)
        timer.startGuidedBreak()
        #expect(timer.state.activeRoutineID == routine.id)
        follow(timer)
        return timer
    }

    func follow(_ timer: TimerStore) {
        player.update(to: timer.guidedPosition, choices: timer.cueChoices)
    }

    /// Advances in quarter seconds, as the ticker does.
    func run(_ timer: TimerStore, seconds: Double) {
        for _ in 0..<Int(seconds * 4) {
            clock.advance(by: 0.25)
            timer.reconcileWithCurrentTime()
            follow(timer)
        }
    }

    /// One late check after a gap.
    func jump(_ timer: TimerStore, seconds: Double) {
        clock.advance(by: seconds)
        timer.reconcileWithCurrentTime()
        follow(timer)
    }

    // MARK: Which changes give a cue

    @Test func everyChangeVibratesAndOnlyNewStepsSound() throws {
        let timer = try start()
        #expect(output.vibrations == 0)
        // Each change, in order: step 2, wait, repetition 2, wait, step 3, rest.
        for (index, change) in [(10.0, 1), (5, 1), (2, 1), (5, 1), (2, 2), (6, 2)].enumerated() {
            run(timer, seconds: change.0)
            #expect(output.vibrations == index + 1)
            #expect(output.sounds.count == change.1)
        }
        #expect(timer.guidedPosition == .rest)
        // The remaining rest is quiet, and the end of the Break adds nothing to its alert.
        run(timer, seconds: 30)
        #expect(timer.state.phase == .completed)
        #expect(output.vibrations == 6)
        #expect(output.sounds.count == 2)
    }

    @Test func eachRunOfAOneStepRoutineSoundsAndTheExactEndDoesNot() throws {
        let timer = try start([RoutineStep(durationSeconds: 20)], repeats: true)
        run(timer, seconds: 60)
        #expect(timer.state.phase == .completed)
        #expect(output.vibrations == 2)
        #expect(output.sounds.count == 2)
    }

    @Test func focusAndPlainBreakGiveNone() throws {
        let timer = TimerStore(clock: clock, store: records, notifications: alerts, ticksAutomatically: false)
            .withOneMinutePhases(unlessSavedIn: records)
        player.activate(at: timer.guidedPosition)
        timer.startFocus()
        run(timer, seconds: 60)
        timer.startBreak()
        run(timer, seconds: 60)
        #expect(timer.state.phase == .completed)
        #expect(output.vibrations == 0)
        #expect(output.sounds.isEmpty)
    }

    // MARK: Late checks

    @Test func aLateCheckInsideTheNextStepVibratesOnceWithoutSound() throws {
        let timer = try start()
        jump(timer, seconds: 15.5)
        #expect(timer.guidedPosition == .segment(run: 1, stepIndex: 1, kind: .wait(afterRepetition: 1, count: 2)))
        #expect(output.vibrations == 1)
        #expect(output.sounds.isEmpty)
        // A second check in the same wait gives nothing.
        jump(timer, seconds: 1)
        #expect(output.vibrations == 1)
        // Repetition 2 of the step is not its start either.
        jump(timer, seconds: 1)
        #expect(output.vibrations == 2)
        #expect(output.sounds.isEmpty)
    }

    @Test func aGapOverSeveralChangesGivesOneCue() throws {
        let timer = try start()
        jump(timer, seconds: 24.5)
        #expect(output.vibrations == 1)
        #expect(output.sounds.count == 1)
    }

    // MARK: Pause, leaving and ending

    @Test func pauseAndResumeGiveNone() throws {
        let timer = try start()
        run(timer, seconds: 9)
        timer.pauseOrResume()
        follow(timer)
        run(timer, seconds: 30)
        timer.pauseOrResume()
        follow(timer)
        #expect(output.vibrations == 0)
        run(timer, seconds: 1)
        #expect(output.vibrations == 1)
        #expect(output.sounds.count == 1)
    }

    @Test func nothingPlaysWhileAwayOrOnReturn() throws {
        let timer = try start()
        player.deactivate()
        run(timer, seconds: 12)
        clock.advance(by: 4)
        // The order used by the app: catch up first, then take the position.
        timer.activate()
        let removals = output.removals
        player.activate(at: timer.guidedPosition)
        follow(timer)
        #expect(output.vibrations == 0)
        #expect(output.sounds.isEmpty)
        #expect(output.removals == removals + 1)
        run(timer, seconds: 1)
        #expect(output.vibrations == 1)
    }

    @Test func cancelGivesNone() throws {
        let timer = try start()
        timer.cancel()
        follow(timer)
        run(timer, seconds: 30)
        #expect(output.vibrations == 0)
    }

    // MARK: Late step sounds

    enum Interruption: CaseIterable { case pause, cancel, completion, nextChange, leaving }

    @Test(arguments: Interruption.allCases)
    func aStepSoundIsAllowedOnlyWhileItsStepIsCurrent(_ interruption: Interruption) throws {
        let timer = try start()
        run(timer, seconds: 10)
        let id = try #require(output.sounds.last)
        #expect(player.allowsStepSound(id, at: timer.guidedPosition))
        #expect(!player.allowsStepSound(UUID(), at: timer.guidedPosition))
        #expect(!player.allowsStepSound(nil, at: timer.guidedPosition))
        // The player has not heard about the timer's change yet, as between two screen updates.
        switch interruption {
        case .pause: timer.pauseOrResume()
        case .cancel: timer.cancel()
        case .completion:
            clock.advance(by: 50)
            timer.reconcileWithCurrentTime()
        case .nextChange:
            clock.advance(by: 5)
            timer.reconcileWithCurrentTime()
        case .leaving: player.deactivate()
        }
        #expect(!player.allowsStepSound(id, at: timer.guidedPosition))
        // Nor once it has, including after Resume at the same position.
        follow(timer)
        if interruption == .pause {
            timer.pauseOrResume()
            follow(timer)
        }
        #expect(!player.allowsStepSound(id, at: timer.guidedPosition))
    }

    /// PR #41 review: the time can pass a change before the next check notices it.
    @Test(arguments: [5.5, 20, 50])
    func aStepSoundIsRejectedAfterItsSegmentEvenBeforeTheNextCheck(_ seconds: Double) throws {
        let timer = try start()
        run(timer, seconds: 10)
        let id = try #require(output.sounds.last)
        clock.advance(by: 4.5)
        #expect(player.allowsStepSound(id, at: timer.guidedPositionNow))
        let state = timer.state
        let calls = alerts.calls

        // Into the first wait, into rest, and past the Break deadline, all without reconciling.
        clock.advance(by: seconds - 4.5)

        #expect(player.allowsStepSound(id, at: timer.guidedPosition))
        #expect(!player.allowsStepSound(id, at: timer.guidedPositionNow))
        #expect(timer.state == state)
        #expect(alerts.calls == calls)
    }

    @Test func theStepSoundRequestIsSeparateFromTheAlerts() {
        let id = UUID()
        let request = StepSound.request(id: id)
        #expect(![NotificationScheduler.focusIdentifier, NotificationScheduler.breakIdentifier].contains(request.identifier))
        #expect(StepSound.id(in: request.content.userInfo) == id)
        #expect(NotificationScheduler.cycleID(in: request.content.userInfo) == nil)
        #expect(request.content.sound == .default)
        #expect(request.content.title.isEmpty && request.content.body.isEmpty && request.content.categoryIdentifier.isEmpty)
        #expect(request.trigger == nil)
    }

    // MARK: The timer is unaffected

    @Test func cuesChangeNoStateSaveOrAlert() throws {
        let timer = try start()
        let state = timer.state
        let calls = alerts.calls
        let writes = records.writtenKeys
        run(timer, seconds: 40)
        #expect(output.vibrations == 6)
        #expect(timer.state == state)
        #expect(alerts.calls == calls)
        #expect(records.writtenKeys == writes)
    }

    @Test(arguments: [UNError.Code.notificationsNotAllowed, .notificationInvalidNoDate])
    func aRefusedStepSoundKeepsTheVibrationAndTheTimer(_ code: UNError.Code) throws {
        final class Counter { var vibrations = 0; var refused = 0 }
        let counter = Counter()
        let refusing = CuePlayer(output: SystemCueOutput(
            playVibration: { counter.vibrations += 1 },
            submit: { _, onFailure in
                counter.refused += 1
                onFailure(UNError(code))
            }
        ))
        let timer = try start()
        refusing.activate(at: timer.guidedPosition)
        let state = timer.state
        let calls = alerts.calls
        let writes = records.writtenKeys
        for _ in 0..<160 {
            clock.advance(by: 0.25)
            timer.reconcileWithCurrentTime()
            refusing.update(to: timer.guidedPosition, choices: timer.cueChoices)
        }
        #expect(counter.vibrations == 6)
        #expect(counter.refused == 2)
        #expect(timer.notice == nil)
        #expect(timer.state == state)
        #expect(alerts.calls == calls)
        #expect(records.writtenKeys == writes)
    }

    @Test func guidanceMovesThroughOneSecondStepsWhileScrolling() throws {
        let timer = try start(Array(repeating: RoutineStep(durationSeconds: 1), count: 5), ticks: true)
        #expect(timer.ticker?.timeInterval == 0.25)
        for step in 1...4 {
            clock.advance(by: 1)
            let limit = Date().addingTimeInterval(0.6)
            while timer.guidedPosition != .segment(run: 1, stepIndex: step, kind: .whole), Date() < limit {
                // The mode the main run loop is in while a scroll view is dragged.
                RunLoop.main.run(mode: .tracking, before: Date().addingTimeInterval(0.05))
            }
            #expect(timer.guidedPosition == .segment(run: 1, stepIndex: step, kind: .whole))
            follow(timer)
        }
        #expect(output.vibrations == 4)
        #expect(output.sounds.count == 4)
    }
}
