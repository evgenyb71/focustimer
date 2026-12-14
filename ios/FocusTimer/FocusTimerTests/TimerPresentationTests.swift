import Foundation
import Testing
@testable import FocusTimer

/// I48: what the main screen shows and VoiceOver reads, worked out from a state without a store. The English
/// values are the ones the screen showed before I48.
@MainActor
struct TimerPresentationTests {
    typealias Phase = TimerStore.Phase

    func presentation(_ phase: Phase, paused: Bool = false, seconds: Int? = nil,
                      notice: TimerStore.Notice? = nil, alertsDenied: Bool = false) -> TimerPresentation {
        TimerPresentation(phase: phase, paused: paused, displayedSeconds: seconds, notice: notice, alertsDenied: alertsDenied)
    }

    // MARK: Each state

    struct Expected: Sendable, CustomTestStringConvertible {
        var phase: Phase
        var paused: Bool
        var title: String
        var message: String
        var button: String
        var headline: String?
        var testDescription: String { "\(phase)\(paused ? ", paused" : "")" }
    }

    nonisolated static let states: [Expected] = [
        Expected(phase: .idle, paused: false, title: "Ready", message: "Set durations and press Start.", button: "Start"),
        Expected(phase: .runningA, paused: false, title: "Running", message: "Break Timer will wait for confirmation.", button: "Start"),
        Expected(phase: .runningA, paused: true, title: "Paused", message: "Resume to continue Focus.", button: "Start"),
        Expected(phase: .waitingForAConfirm, paused: false, title: "Focus Timer complete", message: "Take a break when you're ready.",
                 button: "Start Break", headline: "Focus complete"),
        Expected(phase: .runningB, paused: false, title: "Running", message: "Waiting for completion.", button: "Start"),
        Expected(phase: .runningB, paused: true, title: "Paused", message: "Resume to continue Break.", button: "Start"),
        Expected(phase: .completed, paused: false, title: "Cycle complete",
                 message: "Restart for another Focus, or press Done to finish.", button: "Restart", headline: "Cycle complete"),
    ]

    @Test(arguments: states)
    func eachStateHasItsText(_ expected: Expected) {
        let shown = presentation(expected.phase, paused: expected.paused)

        #expect(shown.statusTitle == expected.title)
        #expect(shown.statusMessage == expected.message)
        #expect(shown.primaryButtonTitle == expected.button)
        #expect(shown.endHeadline == expected.headline)
    }

    @Test func endStateAndActiveTimerFollowThePhase() {
        #expect(presentation(.idle).endState == nil)
        #expect(presentation(.idle).activeTimer == nil)
        #expect(presentation(.runningA, paused: true).activeTimer == .init(kind: .focus, paused: true))
        #expect(presentation(.runningA).activeTimer?.name == "Focus")
        #expect(presentation(.waitingForAConfirm).endState == .focusComplete)
        #expect(presentation(.waitingForAConfirm).activeTimer == nil)
        #expect(presentation(.runningB).activeTimer == .init(kind: .breakTime, paused: false))
        #expect(presentation(.runningB).activeTimer?.name == "Break")
        #expect(presentation(.completed).endState == .breakComplete)
        #expect(presentation(.completed).activeTimer == nil)
    }

    // MARK: Notices

    @Test(arguments: [
        (TimerStore.Notice.repair, "Saved timer data was corrected."),
        (.schedulingFailure, "The end-of-phase alert couldn't be scheduled. Keep the app open to see when it ends."),
        (.clockChange, "The device time changed. The timer has been cancelled."),
        (.routineRecovery, "The Break routine could not be restored. The timer has been cancelled."),
    ])
    func aNoticeReplacesTheMessageOnly(_ notice: TimerStore.Notice, _ text: String) {
        #expect(notice.text == text)
        for expected in Self.states {
            let shown = presentation(expected.phase, paused: expected.paused, notice: notice)
            #expect(shown.statusMessage == text)
            #expect(shown.statusTitle == expected.title)
            #expect(shown.primaryButtonTitle == expected.button)
        }
    }

    @Test func alertsHintOnlyWhileDenied() {
        #expect(presentation(.idle).alertsHint == nil)
        #expect(presentation(.runningA, alertsDenied: true).alertsHint == TimerPresentation.alertsDeniedHint)
        #expect(TimerPresentation.alertsDeniedHint
            == "Alerts are off, so you won't be told when a phase ends. Turn them on in Settings > Notifications > FocusTimer.")
    }

    // MARK: Spoken labels

    @Test func spokenLabelsUseTheTimeLeft() {
        #expect(presentation(.runningA, seconds: 750).activeTimerAccessibilityLabel
            == "Focus, running, 12 minutes, 30 seconds remaining")
        #expect(presentation(.runningB, paused: true, seconds: 1).activeTimerAccessibilityLabel
            == "Break, paused, 1 second remaining")
        #expect(presentation(.runningA).activeTimerAccessibilityLabel == "Focus, running, 0 seconds remaining")
        #expect(presentation(.idle).activeTimerAccessibilityLabel == nil)
        #expect(presentation(.idle).statusTimeAccessibilityLabel == "No timer running")
        #expect(presentation(.waitingForAConfirm, seconds: 0).statusTimeAccessibilityLabel == "0 seconds")
    }

    // MARK: Durations

    @Test(arguments: [
        (0, "0 seconds"),
        (1, "1 second"),
        (59, "59 seconds"),
        (60, "1 minute"),
        (61, "1 minute, 1 second"),
        (750, "12 minutes, 30 seconds"),
        (240 * 60, "240 minutes"),
        (-5, "0 seconds"),
    ])
    func spokenDuration(seconds: Int, expected: String) {
        #expect(TimerPresentation.spokenDuration(seconds) == expected)
    }

    /// I60: the countdown and the duration rows come from Apple's formatters, with the same English as before.
    @Test(arguments: [(0, "00:00"), (5, "00:05"), (750, "12:30"), (3600, "60:00"), (240 * 60, "240:00"), (-3, "00:00")])
    func countdownText(seconds: Int, expected: String) {
        #expect(TimerPresentation.countdownText(seconds) == expected)
    }

    @Test(arguments: [(0, "0 min"), (60, "1 min"), (25 * 60, "25 min"), (240 * 60, "240 min")])
    func minutesText(seconds: Int, expected: String) {
        #expect(TimerPresentation.minutesText(seconds) == expected)
    }

    @Test func durationRowsSpeakMinutesAndActive() {
        #expect(TimerPresentation.durationAccessibilityValue(seconds: 25 * 60, active: false) == "25 minutes")
        #expect(TimerPresentation.durationAccessibilityValue(seconds: 60, active: true) == "1 minute, active")
    }

    @Test func breakSummariesUseConfiguredTimeAndPreferUnavailableReasons() {
        var routine = Routine(id: UUID(), name: "Stretch", steps: [RoutineStep(name: "", durationSeconds: 180)])
        func summary() -> TimerPresentation.BreakSummary {
            let option = BreakOption(.routine(routine.id), routines: [.readable(routine)], breakSeconds: 180)
            return .init(option: option, name: routine.name, seconds: 180)
        }
        #expect(summary().detail == "3 min")
        routine.steps[0].durationSeconds = 120
        #expect(summary().detail == "2 min · 1 min rest")
        routine.repeats = true
        #expect(summary().detail == "2 min · Repeats until Break ends")
        routine.steps[0].durationSeconds = 181
        #expect(summary().detail == "Needs 3 min 1 sec. Break is 3 min.")
        #expect(!summary().repeats)
    }

    @Test func confirmationNotePutsTheCorrectionFirst() {
        var shown = presentation(.waitingForAConfirm)
        #expect(shown.confirmationNote == .detail(notice: nil))
        shown.notice = .repair
        #expect(shown.confirmationNote == .detail(notice: "Saved timer data was corrected."))
        shown.correctedChoice = true
        #expect(shown.confirmationNote == .correction(
            "The selected routine is no longer available. Plain Break has been selected."))
    }

    @Test func breakLengthUsesWholeMinutes() {
        var shown = presentation(.waitingForAConfirm)
        shown.breakSeconds = 5 * 60
        #expect(shown.breakLength == "Break · 5 min")
    }
}
