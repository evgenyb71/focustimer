import Foundation
import Testing
@testable import FocusTimer

@MainActor
struct GuidedBreakTests {
    let clock = FakeClock()
    let records = InMemoryStore()
    let alerts = RecordingNotificationScheduler()
    // 200 seconds, including the last two-second wait.
    let routine = Routine(id: UUID(), name: "Desk", steps: [
        RoutineStep(durationSeconds: 180),
        RoutineStep(durationSeconds: 8, repeatCount: 2, waitSeconds: 2)
    ], repeats: true)

    func load(speed: Int = 60) -> TimerStore {
        TimerStore(clock: clock, store: records, notifications: alerts, secondsPerMinute: speed, ticksAutomatically: false)
    }

    func start(speed: Int = 60, repeats: Bool = true) throws -> TimerStore {
        records.setData(try JSONEncoder().encode([routine]), forKey: "routines")
        let timer = load(speed: speed)
        timer.configuration.durationBSeconds = 900
        timer.configuration.breakRoutineID = routine.id
        timer.setRepeats(repeats, forRoutine: routine.id)
        timer.startFocus()
        timer.startGuidedBreak()
        #expect(timer.state.phase == .runningA)
        clock.advance(by: Double(speed))
        timer.activate()
        timer.startGuidedBreak()
        #expect(timer.state.activeRoutineID == routine.id)
        return timer
    }

    @Test func boundariesAndPreview() {
        let parts = routine.segments
        #expect(routine.progress(breakSeconds: 199, remaining: 199) == nil)
        #expect(routine.progress(breakSeconds: 200, remaining: 200) ==
                .segment(run: 1, current: parts[0], secondsLeft: 180, nextStepIndex: 1))
        #expect(routine.progress(breakSeconds: 200, remaining: 12) ==
                .segment(run: 1, current: parts[2], secondsLeft: 2, nextStepIndex: nil))
        #expect(routine.progress(breakSeconds: 400, remaining: 202) ==
                .segment(run: 1, current: parts[4], secondsLeft: 2, nextStepIndex: 0))
        #expect(routine.progress(breakSeconds: 400, remaining: 200) ==
                .segment(run: 2, current: parts[0], secondsLeft: 180, nextStepIndex: 1))
        #expect(routine.progress(breakSeconds: 400, remaining: 0) == .complete)
        #expect(routine.progress(breakSeconds: 900, remaining: 100) ==
                .segment(run: 5, current: parts[0], secondsLeft: 100, nextStepIndex: nil))
        #expect(routine.progress(breakSeconds: 900, remaining: 0) == .complete)
    }

    @Test func shortSegmentsScaleCumulativelyWithoutZeroWait() {
        let short = Routine(id: UUID(), name: "Test", steps: [
            RoutineStep(durationSeconds: 1, repeatCount: 7)
        ], repeats: true)
        #expect(short.progress(breakSeconds: 60, remaining: 9, secondsPerMinute: 10) ==
                .segment(run: 1, current: short.segments[6], secondsLeft: 1, nextStepIndex: 0))
        // With one real second left, run 9 still starts at configured second 56.
        #expect(short.progress(breakSeconds: 60, remaining: 1, secondsPerMinute: 10) ==
                .segment(run: 8, current: short.segments[5], secondsLeft: 1, nextStepIndex: 0))
        #expect(short.progress(breakSeconds: 60, remaining: 0.5, secondsPerMinute: 10) ==
                .segment(run: 9, current: short.segments[1], secondsLeft: 1, nextStepIndex: nil))
        #expect(short.progress(breakSeconds: 60, remaining: 0, secondsPerMinute: 10) == .complete)
    }

    @Test(arguments: [60, 10])
    func recoverWaitAndPartialLastRun(speed: Int) throws {
        let timer = try start(speed: speed)
        timer.setRepeats(false, forRoutine: routine.id)
        #expect(timer.routines == [.readable(routine)])
        let scale = Double(speed) / 60
        clock.advance(by: 399.5 * scale)
        let recovered = load(speed: speed)
        let wait = Routine.Progress.segment(run: 2, current: routine.segments[4], secondsLeft: 1, nextStepIndex: 0)
        #expect(recovered.guidedProgress == wait)
        recovered.pauseOrResume()
        clock.advance(by: 1_000)
        let paused = load(speed: speed)
        #expect(paused.guidedProgress == wait)
        paused.pauseOrResume()
        #expect(paused.guidedProgress == wait)
        clock.advance(by: 401 * scale)
        paused.activate()
        #expect(paused.guidedProgress == .segment(run: 5, current: routine.segments[0],
                                                  secondsLeft: Int(ceil(99.5 * scale)), nextStepIndex: nil))
        clock.advance(by: 99.51 * scale)
        let complete = load(speed: speed)
        #expect(complete.state.phase == .completed)
        #expect(complete.state.activeRoutineID == nil)
        #expect(complete.guidedProgress == nil)
    }

    @Test func restFreezesAndCancelClearsCycle() throws {
        let timer = try start(repeats: false)
        clock.advance(by: 200)
        timer.pauseOrResume()
        clock.advance(by: 800)
        let restored = load()
        #expect(restored.guidedProgress == .rest(secondsLeft: 700))
        restored.pauseOrResume()
        clock.advance(by: 30)
        #expect(restored.guidedProgress == .rest(secondsLeft: 670))
        restored.cancel()
        #expect(load().state == TimerStore.TimerState())
        #expect(alerts.pendingPhases.isEmpty)
    }

    @Test func versionFourKeepsPausedPlainBreakAndUnreadableEntries() throws {
        let id = routine.id.uuidString
        let old = Data(#"[{"id":"\#(id)","name":"Desk","steps":[]},{"broken":true}]"#.utf8)
        records.setData(Data("4".utf8), forKey: "schemaVersion")
        records.setData(old, forKey: "routines")
        let state = TimerStore.TimerState(phase: .runningB, paused: true, remainingSeconds: 17,
                                          cycleID: UUID(), namedRoutineID: routine.id)
        records.setData(try JSONEncoder().encode(state), forKey: "state")
        let timer = load()
        #expect(timer.state == state)
        #expect(timer.guidedProgress == nil)
        #expect(timer.routines.first == .readable(Routine(id: routine.id, name: "Desk", steps: [])))
        #expect(timer.routines.count == 2)
        #expect(records.values["routines"] == old)
        #expect(records.values["schemaVersion"] == Data("5".utf8))
    }

    @Test func versionFourKeepsRunningDeadlineAndSelection() throws {
        let id = routine.id.uuidString
        let old = Data(#"[{"id":"\#(id)","name":"Desk","steps":[{"name":"Stretch","durationSeconds":20,"repeatCount":1,"waitSeconds":0}]}]"#.utf8)
        let state = TimerStore.TimerState(phase: .runningA, endTimestamp: clock.now.addingTimeInterval(37),
                                          cycleID: UUID(), namedRoutineID: routine.id)
        let config = TimerStore.Configuration(breakRoutineID: routine.id)
        records.setData(Data("4".utf8), forKey: "schemaVersion")
        records.setData(old, forKey: "routines")
        records.setData(try JSONEncoder().encode(state), forKey: "state")
        records.setData(try JSONEncoder().encode(config), forKey: "config")
        let timer = load()
        #expect(timer.state == state)
        #expect(timer.configuration == config)
        #expect(timer.displayedSeconds == 37)
        #expect(timer.noticeMessage == nil)
        clock.advance(by: 37)
        timer.activate()
        timer.startGuidedBreak()
        clock.advance(by: 20)
        #expect(timer.guidedProgress == .rest(secondsLeft: 40))
    }

    @Test func changedChoiceStartsItsOwnRunAndClockCancellationKeepsRoutines() throws {
        records.setData(try JSONEncoder().encode([routine]), forKey: "routines")
        let timer = load()
        timer.configuration.durationBSeconds = 900
        timer.startFocus()
        clock.advance(by: 60)
        timer.activate()
        timer.configuration.breakRoutineID = routine.id
        timer.startGuidedBreak()
        #expect(timer.state.namedRoutineID == nil)
        #expect(timer.state.activeRoutineID == routine.id)
        clock.advance(by: 200.25)
        timer.pauseOrResume()
        let paused = load()
        #expect(paused.guidedProgress == .segment(run: 2, current: routine.segments[0],
                                                  secondsLeft: 180, nextStepIndex: 1))
        paused.systemClockDidChange()
        #expect(paused.guidedProgress == nil)
        #expect(paused.routines == [.readable(routine)])
        #expect(paused.state == TimerStore.TimerState())
        #expect(paused.statusMessage == String(localized: .timerNoticeClockChange))
        #expect(alerts.calls.suffix(2) == [.cancelAll, .removeAllDelivered])
    }

    @Test func repairedChoiceDoesNotReplaceActiveRoutine() throws {
        let timer = try start()
        var config = timer.configuration
        config.breakRoutineID = UUID()
        records.setData(try JSONEncoder().encode(config), forKey: "config")
        let restored = load()
        #expect(restored.configuration.breakRoutineID == nil)
        #expect(restored.guidedProgress == timer.guidedProgress)
        #expect(restored.guidedProgress != nil)
    }

    @Test(arguments: ["missing", "damaged", "empty", "invalid", "long", "unreadable"])
    func unusableRoutineCancels(reason: String) throws {
        let timer = try start()
        var bad = routine
        let other = Routine(id: UUID(), name: "Other", steps: [])
        var entries = [other]
        switch reason {
        case "empty": bad.steps = []
        case "invalid": bad.steps[0].durationSeconds = 0
        case "long": bad.steps[0].durationSeconds = 881
        default: break
        }
        if reason != "missing" { entries.append(bad) }
        var data = try JSONEncoder().encode(entries)
        if reason == "damaged" {
            var list = try #require(JSONSerialization.jsonObject(with: data) as? [[String: Any]])
            list[1]["steps"] = "invalid"
            data = try JSONSerialization.data(withJSONObject: list)
        }
        if reason == "unreadable" { data = Data("bad".utf8) }
        records.setData(data, forKey: "routines")
        let before = alerts.calls.count
        let restored = load()
        #expect(restored.state == TimerStore.TimerState())
        #expect(restored.statusMessage == String(localized: .timerNoticeRoutineRecovery))
        #expect(restored.configuration.durationBSeconds == timer.configuration.durationBSeconds)
        #expect(records.values["routines"] == data)
        #expect(alerts.pendingPhases.isEmpty)
        #expect(alerts.calls.dropFirst(before).contains(.removeAllDelivered))
        #expect(load().noticeMessage == nil)
    }
}
