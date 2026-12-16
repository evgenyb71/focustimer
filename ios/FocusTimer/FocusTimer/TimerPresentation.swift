import Foundation

/// What the main screen shows and VoiceOver reads for the timer (I48). `TimerStore` owns the state and builds this
/// value from it; this type only words it. Every text comes from Localizable.xcstrings by key (I60).
struct TimerPresentation: Equatable {
    var phase: TimerStore.Phase
    var paused: Bool
    /// The countdown in seconds, or nil in idle, where the card shows dashes.
    var displayedSeconds: Int?
    var notice: TimerStore.Notice?
    var alertsDenied: Bool
    var correctedChoice = false
    var confirmation: BreakOption = .plain
    /// The configured Break length, for the line at the bottom of Focus complete.
    var breakSeconds = 0

    var correction: String? {
        guard correctedChoice, notice != .routineRecovery, notice != .clockChange else { return nil }
        return String(localized: .choiceCorrection)
    }

    /// What Focus complete shows below the choice.
    enum ConfirmationNote: Equatable {
        /// The missing-choice correction, in place of the choice's detail and any notice.
        case correction(String)
        /// The choice's detail, then the current notice if there is one.
        case detail(notice: String?)
    }

    var confirmationNote: ConfirmationNote {
        if let correction { return .correction(correction) }
        return .detail(notice: notice?.text)
    }

    /// The Break length line on Focus complete, for example "Break · 5 min".
    var breakLength: String { String(localized: .choiceDuration(Self.minutesText(breakSeconds))) }

    /// The picker and confirmation share a summary. The compact row omits spare time.
    struct BreakSummary {
        let title: String
        let detail: String
        let length: String?
        let repeats: Bool
        let unavailable: Bool

        init(option: BreakOption, name: String?, seconds: Int) {
            unavailable = !option.canStartAsChosen
            switch option {
            case .plain:
                title = String(localized: .choicePlain)
                detail = String(localized: .choiceCountdown)
                length = nil
                repeats = false
            case .guided(let routine):
                title = routine.name
                let total = routine.totalSeconds ?? 0
                let duration = RoutineStep.shortDuration(total)
                length = duration
                repeats = routine.repeats
                if routine.repeats {
                    detail = String(localized: .choiceRepeating(duration))
                } else if total < seconds {
                    detail = String(localized: .choiceRest(duration, RoutineStep.shortDuration(seconds - total)))
                } else {
                    detail = duration
                }
            case .unavailable(_, let reason):
                title = name ?? String(localized: .settingsDamagedFallbackName)
                length = nil
                repeats = false
                detail = switch reason {
                case .damaged, .missing: String(localized: .settingsDamaged)
                case .noSteps: String(localized: .settingsNoStepsYet)
                case .invalidStep: String(localized: .choiceInvalidStep)
                case .longerThanBreak(let extra):
                    String(localized: .choiceTooLong(RoutineStep.shortDuration(seconds + extra), TimerPresentation.minutesText(seconds)))
                }
            }
        }

        var compact: String {
            String(localized: .choiceCompact(title, length ?? detail))
        }
    }

    /// How the status card presents the end of a phase.
    enum EndState: Equatable {
        case focusComplete
        case breakComplete
    }

    /// The timer that is running or paused, for the active presentation.
    struct ActiveTimer: Equatable {
        enum Kind: Equatable {
            case focus
            case breakTime
        }

        var kind: Kind
        var paused: Bool

        var name: String {
            switch kind {
            case .focus: String(localized: .timerFocus)
            case .breakTime: String(localized: .timerBreak)
            }
        }
    }

    var endState: EndState? {
        switch phase {
        case .waitingForAConfirm: .focusComplete
        case .completed: .breakComplete
        case .idle, .runningA, .runningB: nil
        }
    }

    /// The headline shown instead of the time at the end of a phase.
    var endHeadline: String? {
        switch endState {
        case .focusComplete: String(localized: .timerHeadlineFocusComplete)
        case .breakComplete: String(localized: .timerHeadlineCycleComplete)
        case nil: nil
        }
    }

    /// Focus or Break while it runs or is paused; nil in idle and at either end.
    var activeTimer: ActiveTimer? {
        switch phase {
        case .runningA: ActiveTimer(kind: .focus, paused: paused)
        case .runningB: ActiveTimer(kind: .breakTime, paused: paused)
        case .idle, .waitingForAConfirm, .completed: nil
        }
    }

    /// The small label on the status card. While a timer is active it sits under the phase name.
    var statusTitle: String {
        switch phase {
        case .idle: String(localized: .timerStatusReady)
        case .completed: String(localized: .timerStatusCycleComplete)
        case .runningA, .runningB: String(localized: paused ? .timerStatusPaused : .timerStatusRunning)
        case .waitingForAConfirm: String(localized: .timerStatusFocusTimerComplete)
        }
    }

    /// The sentence on the status card: the current notice if there is one, otherwise what the phase means.
    var statusMessage: String {
        if let correction { return correction }
        if let notice { return notice.text }
        return switch phase {
        case .idle: String(localized: .timerMessageIdle)
        case .completed: String(localized: .timerMessageCompleted)
        case .runningA: String(localized: paused ? .timerMessageFocusPaused : .timerMessageFocusRunning)
        case .waitingForAConfirm: String(localized: .timerMessageWaiting)
        case .runningB: String(localized: paused ? .timerMessageBreakPaused : .timerMessageBreakRunning)
        }
    }

    var primaryButtonTitle: String {
        switch endState {
        case .focusComplete:
            switch confirmation {
            case .plain: String(localized: .timerButtonStartBreak)
            case .guided: String(localized: .choiceStartGuided)
            case .unavailable: String(localized: .choiceStartPlain)
            }
        case .breakComplete: String(localized: .timerButtonRestart)
        case nil: String(localized: .timerButtonStart)
        }
    }

    /// The hint shown while alerts are off, or nil.
    var alertsHint: String? { alertsDenied ? Self.alertsDeniedHint : nil }

    static var alertsDeniedHint: String { String(localized: .timerHintAlertsDenied) }

    /// What VoiceOver reads for an active timer, for example "Focus, running, 12 minutes, 30 seconds
    /// remaining"; nil when no timer is active. One catalog entry per phase and state, so no sentence is built
    /// from pieces.
    var activeTimerAccessibilityLabel: String? {
        guard let activeTimer else { return nil }
        let remaining = Self.spokenDuration(displayedSeconds ?? 0)
        return switch (activeTimer.kind, activeTimer.paused) {
        case (.focus, false): String(localized: .timerAccessibilityFocusRunning(remaining))
        case (.focus, true): String(localized: .timerAccessibilityFocusPaused(remaining))
        case (.breakTime, false): String(localized: .timerAccessibilityBreakRunning(remaining))
        case (.breakTime, true): String(localized: .timerAccessibilityBreakPaused(remaining))
        }
    }

    /// What VoiceOver reads for the time on the status card outside an active timer: the time in words, or
    /// "No timer running" in idle, where the card shows dashes.
    var statusTimeAccessibilityLabel: String {
        displayedSeconds.map { Self.spokenDuration($0) } ?? String(localized: .timerAccessibilityNoTimer)
    }

    // MARK: Durations

    /// What VoiceOver reads as a duration row's value, for example "25 minutes" or "25 minutes, active".
    nonisolated static func durationAccessibilityValue(seconds: Int, active: Bool) -> String {
        let duration = spokenDuration(seconds)
        return active ? String(localized: .mainDurationActive(duration)) : duration
    }

    /// Whole minutes and seconds in words, leaving out a zero part, from Apple's duration formatting in the
    /// user's language: "12 minutes, 30 seconds", "1 minute", "5 seconds" in English (I60).
    nonisolated static func spokenDuration(_ seconds: Int) -> String {
        Duration.seconds(max(0, seconds)).formatted(.units(allowed: [.minutes, .seconds], width: .wide, zeroValueUnits: .hide))
    }

    /// The countdown on the status card, minutes and seconds with minutes padded to two digits: "12:30", "00:05",
    /// "240:00".
    nonisolated static func countdownText(_ seconds: Int) -> String {
        Duration.seconds(max(0, seconds)).formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
    }

    /// A configured duration in whole minutes, abbreviated: "25 min".
    nonisolated static func minutesText(_ seconds: Int) -> String {
        Duration.seconds(max(0, seconds) / 60 * 60).formatted(.units(allowed: [.minutes], width: .abbreviated))
    }
}

extension TimerStore.Notice {
    /// The sentence the status card shows for this notice.
    var text: String {
        switch self {
        case .repair: String(localized: .timerNoticeRepair)
        case .schedulingFailure: String(localized: .timerNoticeSchedulingFailure)
        case .clockChange: String(localized: .timerNoticeClockChange)
        case .routineRecovery: String(localized: .timerNoticeRoutineRecovery)
        }
    }
}

extension TimerPresentation {
    static func guidedTime(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.time(pattern: .minuteSecond))
    }

    struct GuidedStep {
        struct Identity: Hashable {
            let run: Int
            let step: Int
        }
        let identity: Identity
        let routineTitle: String
        let position: String
        let instruction: String
        let detail: String?
        let preview: (heading: String, title: String)?

        init(routine: Routine, run: Int, current: Routine.Segment, next: Int?) {
            identity = Identity(run: run, step: current.stepIndex)
            routineTitle = routine.repeats ? String(localized: .guidanceRun(routine.name, run)) : routine.name
            position = String(localized: .guidanceStep(current.stepIndex + 1, routine.steps.count))
            instruction = routine.steps[current.stepIndex].title
            detail = switch current.segment.kind {
            case .whole: nil
            case let .repetition(index, count): String(localized: .guidanceRepetition(index, count))
            case let .wait(index, count): String(localized: .guidanceWait(index, count))
            }
            preview = next.map { index in
                let heading = String(localized: index == 0 ? .guidanceNextRun(run + 1) : .guidanceNext)
                return (heading, routine.steps[index].title)
            }
        }
    }
}
