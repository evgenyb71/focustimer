import Foundation
import Testing
@testable import FocusTimer

@MainActor
struct TimerStoreCompletedStateTests {
    let clock = FakeClock()
    let store = InMemoryStore()
    let notifications = RecordingNotificationScheduler()

    func makeTimer() -> TimerStore {
        TimerStore(clock: clock, store: store, notifications: notifications, ticksAutomatically: false)
            .withOneMinutePhases(unlessSavedIn: store)
    }

    func makeBreakRunning() -> TimerStore {
        let timer = makeTimer()
        timer.startFocus()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        timer.startBreak()
        return timer
    }

    func makeCompleted() -> TimerStore {
        let timer = makeBreakRunning()
        clock.advance(by: 60)
        timer.reconcileWithCurrentTime()
        return timer
    }

    func savedState() -> TimerStore.TimerState? {
        store.values["state"].flatMap { try? JSONDecoder().decode(TimerStore.TimerState.self, from: $0) }
    }

    func seed(state: Data, version: Int = TimerStore.currentSchemaVersion) {
        store.setData(state, forKey: "state")
        if let data = try? JSONEncoder().encode(version) {
            store.setData(data, forKey: "schemaVersion")
        }
    }

    func encoded(_ state: TimerStore.TimerState) -> Data {
        (try? JSONEncoder().encode(state)) ?? Data()
    }

    // MARK: Entering completed

    @Test func breakExpiryEntersCompletedWithTheCycleID() {
        let timer = makeBreakRunning()
        let cycleID = timer.state.cycleID
        clock.advance(by: 60)

        timer.reconcileWithCurrentTime()

        let completed = TimerStore.TimerState(phase: .completed, cycleID: cycleID)
        #expect(timer.state == completed)
        #expect(savedState() == completed)
        #expect(timer.displayedSeconds == nil)
        #expect(timer.endState == .breakComplete)
    }

    @Test func completedIsEnteredOnce() {
        let timer = makeCompleted()
        let completed = timer.state
        let writes = store.writtenKeys.count
        let calls = notifications.calls.count

        clock.advance(by: 3_600)
        timer.reconcileWithCurrentTime()
        timer.reconcileWithCurrentTime()

        #expect(timer.state == completed)
        #expect(store.writtenKeys.count == writes)
        #expect(notifications.calls.count == calls)
    }

    @Test func activationAndLaunchEnterCompletedAfterAFinishedBreak() {
        let timer = makeBreakRunning()
        let cycleID = timer.state.cycleID
        clock.advance(by: 86_400)

        let relaunched = makeTimer()

        #expect(relaunched.state == TimerStore.TimerState(phase: .completed, cycleID: cycleID))

        let other = makeBreakRunning()
        clock.advance(by: 86_400)
        other.activate()
        #expect(other.state.phase == .completed)
    }

    @Test func pausedBreakWithoutTimeLeftIsRepairedToCompleted() {
        seed(state: encoded(TimerStore.TimerState(phase: .runningB, paused: true, remainingSeconds: 0, cycleID: UUID())))

        let timer = makeTimer()

        #expect(timer.state.phase == .completed)
        #expect(timer.statusMessage == TimerStore.Notice.repair.text)
    }

    // MARK: Relaunch and repair

    @Test func relaunchResetsCompletedWithoutNotice() {
        _ = makeCompleted()

        let relaunched = makeTimer()

        #expect(relaunched.state == TimerStore.TimerState())
        #expect(relaunched.endState == nil)
        #expect(relaunched.statusMessage != TimerStore.Notice.repair.text)
        #expect(savedState() == relaunched.state)
    }

    @Test func completedWithStrayTimingFieldsResetsWithNotice() {
        seed(state: encoded(TimerStore.TimerState(phase: .completed, endTimestamp: clock.now.addingTimeInterval(30), paused: true, remainingSeconds: 10, cycleID: UUID())))

        let timer = makeTimer()

        #expect(timer.state == TimerStore.TimerState())
        #expect(savedState() == timer.state)
        #expect(timer.statusMessage == TimerStore.Notice.repair.text)
    }

    @Test func completedWithoutACycleIDResetsWithNotice() {
        seed(state: encoded(TimerStore.TimerState(phase: .completed)))

        let timer = makeTimer()

        #expect(timer.state == TimerStore.TimerState())
        #expect(savedState() == timer.state)
        #expect(timer.statusMessage == TimerStore.Notice.repair.text)
    }

    // MARK: Schema version 3

    @Test func version2RecordsMigrateToTheCurrentVersionUnchanged() {
        let state = encoded(TimerStore.TimerState(phase: .runningA, endTimestamp: clock.now.addingTimeInterval(30), cycleID: UUID()))
        seed(state: state, version: 2)
        let mark = store.writtenKeys.count

        let timer = makeTimer()

        #expect(timer.state.phase == .runningA)
        #expect(store.values["state"] == state)
        #expect(Array(store.writtenKeys.dropFirst(mark)) == ["schemaVersion"])
        #expect(store.values["schemaVersion"] == (try? JSONEncoder().encode(TimerStore.currentSchemaVersion)))
        #expect(timer.statusMessage != TimerStore.Notice.repair.text)
    }

    @Test func version2IdleStaysIdle() {
        seed(state: encoded(TimerStore.TimerState()), version: 2)

        let timer = makeTimer()

        #expect(timer.state == TimerStore.TimerState())
        #expect(timer.endState == nil)
    }

    // MARK: Leaving completed

    @Test func startFocusFromCompletedStartsANewCycle() {
        let timer = makeCompleted()
        let oldCycle = timer.state.cycleID
        let mark = notifications.calls.count

        timer.startOrConfirmBreak()

        #expect(timer.state.phase == .runningA)
        #expect(timer.state.cycleID != nil)
        #expect(timer.state.cycleID != oldCycle)
        #expect(Array(notifications.calls.dropFirst(mark)).prefix(2) == [.cancelAll, .removeAllDelivered])
    }

    @Test func cancelFromCompletedReturnsToIdleAndRemovesAlerts() {
        let timer = makeCompleted()
        let mark = notifications.calls.count

        timer.cancel()

        #expect(timer.state == TimerStore.TimerState())
        #expect(savedState() == TimerStore.TimerState())
        #expect(Array(notifications.calls.dropFirst(mark)) == [.cancelAll, .removeAllDelivered])
    }

    @Test func durationsCanBeEditedInCompletedAndStartUsesThem() {
        let timer = makeCompleted()
        #expect(timer.canEditDurations)
        #expect(timer.canStart)
        #expect(!timer.canPause)

        timer.configuration = TimerStore.Configuration(durationASeconds: 300, durationBSeconds: 120)
        #expect(timer.state.phase == .completed)

        let start = clock.now
        timer.startFocus()
        #expect(timer.state.endTimestamp == start.addingTimeInterval(300))
    }

    @Test func pauseAndTheFocusActionDoNothingInCompleted() {
        let timer = makeCompleted()
        let completed = timer.state
        let mark = notifications.calls.count

        timer.pauseOrResume()
        timer.startBreakFromNotification(cycleID: completed.cycleID)

        #expect(timer.state == completed)
        #expect(notifications.calls.count == mark)
    }

    // MARK: Alerts

    @Test func breakCompletionCancelsOnlyThePendingBreakRequest() {
        let timer = makeBreakRunning()
        let mark = notifications.calls.count
        clock.advance(by: 60)

        timer.reconcileWithCurrentTime()

        #expect(Array(notifications.calls.dropFirst(mark)) == [.cancel(phase: .runningB)])
    }

    @Test func activationInCompletedKeepsTheBreakAlert() {
        let timer = makeCompleted()
        let mark = notifications.calls.count

        timer.activate()

        #expect(Array(notifications.calls.dropFirst(mark)) == [.removeDelivered(phase: .runningA)])
    }
}
