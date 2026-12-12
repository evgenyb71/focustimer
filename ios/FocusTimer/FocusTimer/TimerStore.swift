import Foundation
import SwiftUI
import UserNotifications

@MainActor
final class TimerStore: ObservableObject {
    enum Phase: String, Codable {
        case idle
        case runningA
        case waitingForAConfirm
        case runningB
        /// Break has ended; the cycle is finished until the user starts a new Focus or presses Done.
        case completed
    }

    struct Configuration: Codable, Equatable {
        static let focusRange = 60...(240 * 60)
        static let breakRange = 60...(120 * 60)

        var durationASeconds: Int = 60
        var durationBSeconds: Int = 60
        /// The chosen Break routine; nil is Plain Break. Missing from records saved before version 4, and left
        /// out when saving Plain Break, so a plain configuration saves as it did before routines.
        var breakRoutineID: UUID?

        var routineChoice: RoutineChoice {
            get { RoutineChoice(routineID: breakRoutineID) }
            set { breakRoutineID = newValue.routineID }
        }

        /// Each duration rounded to the nearest whole minute, then clamped to its range. The routine choice is kept.
        var normalized: Configuration {
            Configuration(
                durationASeconds: Self.normalize(durationASeconds, to: Self.focusRange),
                durationBSeconds: Self.normalize(durationBSeconds, to: Self.breakRange),
                breakRoutineID: breakRoutineID
            )
        }

        /// The full length of a timed phase, or nil for idle and waiting.
        func duration(of phase: Phase) -> Int? {
            switch phase {
            case .runningA: durationASeconds
            case .runningB: durationBSeconds
            case .idle, .waitingForAConfirm, .completed: nil
            }
        }

        /// How long a timed phase runs when a minute lasts `secondsPerMinute` seconds. With 60 it equals
        /// `duration(of:)`; a shorter minute exists only in Debug builds, for manual checks.
        func runLength(of phase: Phase, secondsPerMinute: Int) -> Int? {
            duration(of: phase).map { $0 * secondsPerMinute / 60 }
        }

        private static func normalize(_ seconds: Int, to range: ClosedRange<Int>) -> Int {
            let wholeMinutes = (Double(seconds) / 60).rounded() * 60
            return Int(min(max(wholeMinutes, Double(range.lowerBound)), Double(range.upperBound)))
        }
    }

    struct TimerState: Codable, Equatable {
        var phase: Phase = .idle
        var endTimestamp: Date?
        var paused = false
        var remainingSeconds: Int?
        /// Identifies one Focus → Break cycle. Idle has none; every other phase has one.
        var cycleID: UUID?
        /// The routine chosen when this cycle's Focus started, which its alert named; nil is Plain Break,
        /// including cycles saved before version 4. Kept for the whole cycle; idle has none.
        var namedRoutineID: UUID?

        /// Set only for an explicitly started guided Break, independent of selection and alert.
        var activeRoutineID: UUID?
        /// Fraction to subtract from the rounded paused seconds for a precise guided resume.
        var pausedRounding: TimeInterval?

        var namedChoice: RoutineChoice { RoutineChoice(routineID: namedRoutineID) }

        /// Fields that do not belong to the phase are removed. A running phase without a
        /// deadline falls back to idle; a paused phase without positive remaining time is
        /// treated as expired, so Focus waits for Break confirmation and Break is completed.
        /// Every phase except idle gets a new cycle ID if it has none, and keeps its named routine.
        var repaired: TimerState {
            let cycleID = cycleID ?? UUID()
            let named = namedRoutineID
            switch phase {
            case .idle:
                return TimerState()
            case .waitingForAConfirm, .completed:
                return TimerState(phase: phase, cycleID: cycleID, namedRoutineID: named)
            case .runningA, .runningB:
                let active = phase == .runningB ? activeRoutineID : nil
                if paused {
                    guard let remainingSeconds, remainingSeconds > 0 else {
                        return TimerState(phase: phase == .runningA ? .waitingForAConfirm : .completed, cycleID: cycleID, namedRoutineID: named)
                    }
                    let rounding = pausedRounding.flatMap { active != nil && (0..<1).contains($0) ? $0 : nil }
                    return TimerState(phase: phase, paused: true, remainingSeconds: remainingSeconds,
                                      cycleID: cycleID, namedRoutineID: named, activeRoutineID: active, pausedRounding: rounding)
                }
                guard let endTimestamp else { return TimerState() }
                return TimerState(phase: phase, endTimestamp: endTimestamp, cycleID: cycleID, namedRoutineID: named, activeRoutineID: active)
            }
        }

        /// A paused remaining time longer than the phase's full length is shortened to that length.
        func clampingPausedTime(to configuration: Configuration, secondsPerMinute: Int = 60) -> TimerState {
            guard paused, let remainingSeconds,
                  let duration = configuration.runLength(of: phase, secondsPerMinute: secondsPerMinute),
                  remainingSeconds > duration else { return self }
            var state = self
            state.remainingSeconds = duration
            state.pausedRounding = nil
            return state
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

    // Every text a user sees or hears comes from Localizable.xcstrings by key (I60); none is written here.
    static var repairNotice: String { String(localized: .timerNoticeRepair) }
    static var schedulingFailureNotice: String { String(localized: .timerNoticeSchedulingFailure) }
    static var clockChangeNotice: String { String(localized: .timerNoticeClockChange) }
    static var routineRecoveryNotice: String { String(localized: .timerNoticeRoutineRecovery) }
    static var alertsDeniedHint: String { String(localized: .timerHintAlertsDenied) }

    /// Version of the saved `config` and `state` format; `SavedRecords` owns it and the migrations.
    nonisolated static let currentSchemaVersion = SavedRecords.currentSchemaVersion

    static let shared = TimerStore(secondsPerMinute: launchSecondsPerMinute())

    /// Seconds in a minute for the app's store. Debug builds read an optional setting so that manual checks
    /// finish quickly (`scripts/debug-minute.sh`); a missing or invalid value means 60. Release builds always
    /// use 60 and contain neither the setting nor its key.
    private static func launchSecondsPerMinute() -> Int {
        #if DEBUG
        UserDefaults.standard.integer(forKey: "debugSecondsPerMinute")
        #else
        60
        #endif
    }

    @Published var configuration: Configuration
    @Published private(set) var state: TimerState
    @Published private(set) var displayedSeconds: Int?
    @Published private(set) var noticeMessage: String?
    /// The saved routines, in order. Settings changes them (I38, I56), only in idle and completed.
    @Published private(set) var routines: [SavedRoutine] = []
    /// True when launch found that the chosen routine no longer exists and chose Plain Break instead, for the
    /// correction notice of the Break screens (I40).
    @Published private(set) var routineChoiceFellBack = false
    /// True while the user has turned alerts off. Not saved; read at launch and on each activation.
    @Published private(set) var alertsDenied = false
    /// The latest permission read, kept so tests can wait for it.
    private(set) var alertPermissionCheck: Task<Void, Never>?
    /// Counts permission reads, so only the latest one is applied.
    private var alertPermissionGeneration = 0

    static let clockChangeToleranceSeconds: TimeInterval = 0
    private var clockSample: (wall: Date, continuous: ContinuousClock.Instant)
    private let clock: any Clock
    private var records: SavedRecords
    private let notifications: any NotificationScheduling
    /// The scheduled one-second timer; nil when the store does not tick by itself. Readable so tests can check it.
    private(set) var ticker: Timer?
    /// How many seconds each configured minute runs for: 60, or 1–59 in a Debug build set up for quick checks.
    let secondsPerMinute: Int

    init(
        clock: any Clock = SystemClock(),
        store: any KeyValueStore = UserDefaults.standard,
        notifications: any NotificationScheduling = SystemNotificationScheduler(),
        secondsPerMinute: Int = 60,
        ticksAutomatically: Bool = true
    ) {
        self.clock = clock
        clockSample = (clock.now, .now)
        self.notifications = notifications
        self.secondsPerMinute = (1...60).contains(secondsPerMinute) ? secondsPerMinute : 60
        var records = SavedRecords(store: store)
        let loaded = records.load()
        self.records = records
        switch loaded {
        case .loaded(let configurationRecord, let stateRecord):
            let configurationUnreadable = configurationRecord.isUnreadable
            let stateUnreadable = stateRecord.isUnreadable
            let savedConfiguration = configurationRecord.value ?? Configuration()
            let savedState = stateRecord.value ?? TimerState()
            let loadedRoutines = records.loadRoutines().value ?? []
            routines = loadedRoutines
            var normalizedConfiguration = savedConfiguration.normalized
            // A choice of a routine that no longer exists returns to Plain Break, and is saved as a repair.
            // A damaged routine keeps its ID, so it stays chosen and cannot run.
            if let chosen = normalizedConfiguration.breakRoutineID, !loadedRoutines.contains(where: { $0.id == chosen }) {
                normalizedConfiguration.breakRoutineID = nil
                routineChoiceFellBack = true
            }
            configuration = normalizedConfiguration
            state = savedState.repaired.clampingPausedTime(to: normalizedConfiguration, secondsPerMinute: self.secondsPerMinute)
            if configuration != savedConfiguration || configurationUnreadable {
                persistConfiguration()
            }
            if state != savedState || stateUnreadable {
                persistState()
                // An unreadable state may have been a running phase whose alert is still pending.
                if state.phase != savedState.phase || stateUnreadable {
                    notifications.cancelAllPendingCompletions()
                }
            }
            if configuration != savedConfiguration || state != savedState || configurationUnreadable || stateUnreadable {
                noticeMessage = Self.repairNotice
            }
            if state.activeRoutineID != nil && activeRoutine == nil {
                resetToIdle()
                noticeMessage = Self.routineRecoveryNotice
            }
            // An end screen the user already had when the app closed does not come back. Going by the saved
            // phase, before reconciling, lets a phase that expired while closed still show its end screen once.
            if savedState.phase == .waitingForAConfirm || savedState.phase == .completed {
                state = TimerState()
                persistState()
                notifications.cancelAllPendingCompletions()
                notifications.removeAllDeliveredCompletions()
            }
        case .unsupportedVersion:
            // Records from a newer or unreadable version are not interpreted and are left untouched at
            // launch. The first save replaces them and writes the current version.
            configuration = Configuration()
            state = TimerState()
            noticeMessage = Self.repairNotice
        }
        // Reconcile before anything reads the countdown: it caps or completes a saved deadline that is out
        // of range, and it updates the display itself.
        reconcileWithCurrentTime()
        removeObsoleteDeliveredCompletions()
        if ticksAutomatically {
            startTicker()
        }
        checkAlertPermission()
    }

    /// The run loop keeps a scheduled timer, so releasing the store must stop it. Isolated, because the timer
    /// belongs to the main actor.
    isolated deinit {
        ticker?.invalidate()
    }

    /// What the current routine choice gives in a Break of the configured length.
    var breakOption: BreakOption { option(for: configuration.routineChoice) }

    /// The routine the running guided Break follows, or nil when it can no longer run.
    private var activeRoutine: Routine? {
        guard let id = state.activeRoutineID, case .guided(let routine) = option(for: .routine(id)) else { return nil }
        return routine
    }

    private func option(for choice: RoutineChoice) -> BreakOption {
        BreakOption(choice, routines: routines, breakSeconds: configuration.normalized.durationBSeconds)
    }

    /// Whether the Focus alert's OK may start Break: the choice it named is still the current choice, and that
    /// choice can run. Nothing acts on it yet (I40).
    var namedChoiceCanStart: Bool {
        state.namedChoice == configuration.routineChoice && breakOption.canStartAsChosen
    }

    var canEditDurations: Bool { state.phase == .idle || state.phase == .completed }
    /// Settings, and every routine change, are available only in idle and completed, so a routine never changes
    /// during its cycle (I36, I54). The header offers Settings exactly when this is true.
    var canEditRoutines: Bool { state.phase == .idle || state.phase == .completed }
    var canStart: Bool { state.phase == .idle || state.phase == .waitingForAConfirm || state.phase == .completed }
    var canPause: Bool { state.phase == .runningA || state.phase == .runningB }
    var canFinish: Bool { state.phase == .completed }
    /// A finished cycle ends with Done, so Cancel is not offered in completed.
    var canCancel: Bool { state.phase != .completed }

    var endState: EndState? {
        switch state.phase {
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
        switch state.phase {
        case .runningA: ActiveTimer(kind: .focus, paused: state.paused)
        case .runningB: ActiveTimer(kind: .breakTime, paused: state.paused)
        case .idle, .waitingForAConfirm, .completed: nil
        }
    }

    /// The small label on the status card. While a timer is active it sits under the phase name.
    var statusTitle: String {
        switch state.phase {
        case .idle: String(localized: .timerStatusReady)
        case .completed: String(localized: .timerStatusCycleComplete)
        case .runningA, .runningB: String(localized: state.paused ? .timerStatusPaused : .timerStatusRunning)
        case .waitingForAConfirm: String(localized: .timerStatusFocusTimerComplete)
        }
    }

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

    var statusMessage: String {
        if let noticeMessage { return noticeMessage }
        return switch state.phase {
        case .idle: String(localized: .timerMessageIdle)
        case .completed: String(localized: .timerMessageCompleted)
        case .runningA: String(localized: state.paused ? .timerMessageFocusPaused : .timerMessageFocusRunning)
        case .waitingForAConfirm: String(localized: .timerMessageWaiting)
        case .runningB: String(localized: state.paused ? .timerMessageBreakPaused : .timerMessageBreakRunning)
        }
    }

    var primaryButtonTitle: String {
        switch endState {
        case .focusComplete: String(localized: .timerButtonStartBreak)
        case .breakComplete: String(localized: .timerButtonRestart)
        case nil: String(localized: .timerButtonStart)
        }
    }

    func startOrConfirmBreak() {
        noticeMessage = nil
        if state.phase == .waitingForAConfirm {
            startBreak()
            return
        }
        startFocus()
    }

    func startFocus() {
        guard state.phase == .idle || state.phase == .completed else { return }

        configuration = configuration.normalized
        persistConfiguration()
        // A new cycle makes every earlier alert obsolete. Idle does not prove that no request is pending:
        // launch can ignore an unsupported saved version while a Break request is still scheduled.
        notifications.cancelAllPendingCompletions()
        notifications.removeAllDeliveredCompletions()
        // The cycle remembers the choice its Focus alert names.
        startPhase(.runningA, durationSeconds: runLength(of: .runningA), cycleID: UUID(), namedRoutineID: configuration.breakRoutineID)
    }

    var guidedProgress: Routine.Progress? {
        guard let routine = activeRoutine else { return nil }
        let remaining: TimeInterval
        if let paused = state.remainingSeconds {
            remaining = Double(paused) - (state.pausedRounding ?? 0)
        } else if let deadline = state.endTimestamp {
            remaining = deadline.timeIntervalSince(clock.now)
        } else {
            return nil
        }
        return routine.progress(breakSeconds: configuration.normalized.durationBSeconds, remaining: remaining,
                                secondsPerMinute: secondsPerMinute)
    }

    func startGuidedBreak() {
        guard case .guided(let routine) = breakOption else { return }
        beginBreak(activeRoutineID: routine.id)
    }

    func startBreak() {
        beginBreak(activeRoutineID: nil)
    }

    private func beginBreak(activeRoutineID: UUID?) {
        guard state.phase == .waitingForAConfirm else { return }
        startPhase(.runningB, durationSeconds: runLength(of: .runningB), cycleID: state.cycleID ?? UUID(),
                   namedRoutineID: state.namedRoutineID, activeRoutineID: activeRoutineID)
        notifications.removeDeliveredCompletion(for: .runningA)
    }

    /// Starts Break from a Focus notification's action, only when the action belongs to the current
    /// cycle. An action from an earlier cycle, without an ID, or repeated after Break started does nothing.
    func startBreakFromNotification(cycleID: UUID?) {
        // Checked before reconciling, as in `doneFromNotification`.
        guard let cycleID, cycleID == state.cycleID else { return }
        reconcileWithCurrentTime()
        startBreak()
    }

    /// Ends a finished cycle from the Break notification's Done, only when the action belongs to the
    /// current cycle. An action from an earlier cycle, without an ID, after a launch reset, or repeated after
    /// Done does nothing.
    func doneFromNotification(cycleID: UUID?) {
        // Check the cycle before reconciling, so a rejected action cannot complete or reschedule a newer
        // cycle. Reconciling keeps the cycle ID, so a matching action still finds a Break that has ended.
        guard let cycleID, cycleID == state.cycleID else { return }
        reconcileWithCurrentTime()
        done()
    }

    /// Starts a new Focus from the Break notification's Restart, only when the action belongs to the current
    /// cycle and that cycle is complete. An action from an earlier cycle, without an ID, after a launch reset,
    /// or repeated after Restart does nothing.
    func restartFromNotification(cycleID: UUID?) {
        // Checked before reconciling, as in `doneFromNotification`.
        guard let cycleID, cycleID == state.cycleID else { return }
        reconcileWithCurrentTime()
        // `startFocus()` also starts from idle, so the completed check keeps Restart to a finished cycle.
        guard state.phase == .completed else { return }
        startFocus()
    }

    func pauseOrResume() {
        guard canPause else { return }
        noticeMessage = nil

        if state.paused {
            guard let remaining = state.remainingSeconds, remaining > 0 else { return }
            let now = clock.now
            let deadline = now.addingTimeInterval(TimeInterval(remaining) - (state.pausedRounding ?? 0))
            state.pausedRounding = nil
            state.endTimestamp = deadline
            state.remainingSeconds = nil
            state.paused = false
            persistState()
            scheduleCompletion(for: state.phase, at: deadline, now: now, cycleID: state.cycleID)
        } else {
            // At or after expiry the phase completes instead of pausing.
            reconcileWithCurrentTime()
            guard canPause, !state.paused, let deadline = state.endTimestamp else { return }
            let exact = deadline.timeIntervalSince(clock.now)
            guard exact > 0 else {
                handlePhaseCompletion()
                return
            }
            let remaining = Int(ceil(exact))
            if state.activeRoutineID != nil {
                state.pausedRounding = Double(remaining) - exact
            }
            state.endTimestamp = nil
            state.remainingSeconds = remaining
            state.paused = true
            notifications.cancelPendingCompletion(for: state.phase)
            persistState()
        }
        updateDisplayedTime()
    }

    /// Returns to idle from any phase and keeps the configuration.
    func cancel() {
        resetToIdle()
    }

    /// Ends a finished cycle: saves the durations and returns to idle. In any other phase, including
    /// after an earlier Done, it does nothing.
    func done() {
        guard canFinish else { return }

        configuration = configuration.normalized
        persistConfiguration()
        resetToIdle()
    }

    // MARK: Routines

    /// Validates the whole draft before adding it to the end of the list and saving it. Returns its ID on success.
    @discardableResult
    func createRoutine(named name: String, steps: [RoutineStep] = [], repeats: Bool = false) -> UUID? {
        guard canEditRoutines, let name = Routine.validatedName(name) else { return nil }
        let validatedSteps = steps.compactMap { Self.savable($0) }
        guard validatedSteps.count == steps.count else { return nil }
        let routine = Routine(id: UUID(), name: name, steps: validatedSteps, repeats: repeats && !steps.isEmpty)
        routines.append(.readable(routine))
        persistRoutines()
        return routine.id
    }

    /// Renames a readable routine and saves it. Returns false, changing nothing, when routines cannot change now,
    /// the routine is gone or damaged, or the name is empty or too long.
    @discardableResult
    func renameRoutine(id: UUID, to name: String) -> Bool {
        guard canEditRoutines, let name = Routine.validatedName(name),
              let index = routines.firstIndex(where: { $0.id == id }),
              case .readable(var routine) = routines[index] else { return false }
        guard routine.name != name else { return true }
        routine.name = name
        routines[index] = .readable(routine)
        persistRoutines()
        return true
    }

    /// Removes one entry, readable or damaged, and saves the rest. Removing the routine the configuration names
    /// returns the choice to Plain Break. Damaged entries are removed only here, by the user's explicit action.
    func deleteRoutine(at index: Int) {
        guard canEditRoutines, routines.indices.contains(index) else { return }
        let removed = routines.remove(at: index)
        if let id = removed.id, configuration.breakRoutineID == id {
            configuration.breakRoutineID = nil
            persistConfiguration()
        }
        persistRoutines()
    }

    func setRepeats(_ repeats: Bool, forRoutine id: UUID) {
        changeRoutine(id: id) { routine in
            guard !routine.steps.isEmpty else { return false }
            routine.repeats = repeats
            return true
        }
    }

    // MARK: Steps (I56)

    /// Adds a valid step at the end of a readable routine and saves it. The name is trimmed first. Returns false,
    /// changing nothing, when routines cannot change now, the routine is gone or damaged, or the step is invalid.
    @discardableResult
    func addStep(_ step: RoutineStep, toRoutine id: UUID) -> Bool {
        guard let step = Self.savable(step) else { return false }
        return changeRoutine(id: id) { routine in
            routine.steps.append(step)
            return true
        }
    }

    /// Replaces the step at `index` with a valid step and saves it. Returns false, changing nothing, as for
    /// `addStep`, or when there is no step at `index`.
    @discardableResult
    func updateStep(at index: Int, inRoutine id: UUID, to step: RoutineStep) -> Bool {
        guard let step = Self.savable(step) else { return false }
        return changeRoutine(id: id) { routine in
            guard routine.steps.indices.contains(index) else { return false }
            guard routine.steps[index] != step else { return true }
            routine.steps[index] = step
            return true
        }
    }

    /// Inserts a copy of the step at `index` right after it and saves. An invalid step is not copied.
    @discardableResult
    func duplicateStep(at index: Int, inRoutine id: UUID) -> Bool {
        changeRoutine(id: id) { routine in
            guard routine.steps.indices.contains(index), routine.steps[index].isValid else { return false }
            routine.steps.insert(routine.steps[index], at: index + 1)
            return true
        }
    }

    /// Moves steps as a list's move action describes and saves the new order.
    func moveSteps(inRoutine id: UUID, from offsets: IndexSet, to destination: Int) {
        changeRoutine(id: id) { routine in
            guard !offsets.isEmpty, offsets.allSatisfy(routine.steps.indices.contains),
                  (0...routine.steps.count).contains(destination) else { return false }
            let before = routine.steps
            routine.steps.move(fromOffsets: offsets, toOffset: destination)
            return routine.steps != before
        }
    }

    /// Removes steps, without asking (I56), and saves the rest. A routine may be left with no steps, which turns Repeat off.
    func deleteSteps(at offsets: IndexSet, inRoutine id: UUID) {
        changeRoutine(id: id) { routine in
            guard !offsets.isEmpty, offsets.allSatisfy(routine.steps.indices.contains) else { return false }
            routine.steps.remove(atOffsets: offsets)
            if routine.steps.isEmpty { routine.repeats = false }
            return true
        }
    }

    /// A step as it will be saved, with its name trimmed, or nil if it breaks a rule.
    private static func savable(_ step: RoutineStep) -> RoutineStep? {
        var step = step
        step.name = step.name.trimmingCharacters(in: .whitespacesAndNewlines)
        return step.isValid ? step : nil
    }

    /// Applies `change` to a readable routine and saves the list if it returns true. Refused outside idle and
    /// completed, and for a missing or damaged routine.
    @discardableResult
    private func changeRoutine(id: UUID, _ change: (inout Routine) -> Bool) -> Bool {
        guard canEditRoutines, let index = routines.firstIndex(where: { $0.id == id }),
              case .readable(var routine) = routines[index] else { return false }
        let before = routine
        guard change(&routine) else { return false }
        if routine != before {
            routines[index] = .readable(routine)
            persistRoutines()
        }
        return true
    }

    /// The reset shared by Cancel and Done. Alerts are removed from every phase, because a request can outlive
    /// the state (see `startFocus()`).
    private func resetToIdle() {
        state = TimerState()
        noticeMessage = nil
        notifications.cancelAllPendingCompletions()
        notifications.removeAllDeliveredCompletions()
        persistState()
        updateDisplayedTime()
    }

    /// Register at launch, including launches for background notification actions.
    func observeClockChanges(in center: NotificationCenter) -> NSObjectProtocol {
        center.addObserver(forName: .NSSystemClockDidChange, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated { self?.systemClockDidChange() }
        }
    }

    /// The notification carries no delta. Continuous time includes sleep but ignores wall-clock edits.
    func systemClockDidChange() {
        let now = clock.now
        let instant = ContinuousClock.now
        let elapsed = clockSample.continuous.duration(to: instant).components
        let adjustment = now.timeIntervalSince(clockSample.wall)
            - Double(elapsed.seconds) - Double(elapsed.attoseconds) / 1e18
        clockSample = (now, instant)
        guard state.phase != .idle, Self.cancelsForClockChange(adjustment) else { return }
        resetToIdle()
        noticeMessage = Self.clockChangeNotice
    }

    static func cancelsForClockChange(_ adjustment: TimeInterval,
                                      tolerance: TimeInterval = clockChangeToleranceSeconds) -> Bool {
        tolerance <= 0 || abs(adjustment) > tolerance
    }

    /// Runs when the app becomes active: catches up with the current time, then removes delivered
    /// alerts that no longer match the timer.
    func activate() {
        reconcileWithCurrentTime()
        removeObsoleteDeliveredCompletions()
        checkAlertPermission()
    }

    /// The hint shown while alerts are off, or nil.
    var alertsHint: String? { alertsDenied ? Self.alertsDeniedHint : nil }

    /// Reads the permission to alert and updates the denied hint. Timer flow never waits for it.
    /// Reads can overlap (launch, the prompt's answer, activation); one that finishes after a newer read
    /// started is dropped, so an older snapshot cannot overwrite a newer one.
    func checkAlertPermission() {
        alertPermissionGeneration += 1
        let generation = alertPermissionGeneration
        alertPermissionCheck?.cancel()
        alertPermissionCheck = Task {
            let status = await notifications.authorizationStatus()
            guard generation == alertPermissionGeneration else { return }
            alertsDenied = NotificationScheduler.isDenied(status)
        }
    }

    func reconcileWithCurrentTime() {
        guard !state.paused,
              state.phase == .runningA || state.phase == .runningB,
              let deadline = state.endTimestamp else {
            updateDisplayedTime()
            return
        }
        let now = clock.now
        if deadline <= now {
            handlePhaseCompletion()
            return
        }
        // After a backward clock jump the deadline can be further away than the phase is long;
        // it is moved to now + the full length, so the timer never shows more than its length.
        if let duration = configuration.normalized.runLength(of: state.phase, secondsPerMinute: secondsPerMinute),
           deadline.timeIntervalSince(now) > TimeInterval(duration) {
            let capped = now.addingTimeInterval(TimeInterval(duration))
            state.endTimestamp = capped
            persistState()
            scheduleCompletion(for: state.phase, at: capped, now: now, cycleID: state.cycleID)
        }
        updateDisplayedTime()
    }

    /// The current configuration's run length for a timed phase; 0 for any other phase.
    private func runLength(of phase: Phase) -> Int {
        configuration.runLength(of: phase, secondsPerMinute: secondsPerMinute) ?? 0
    }

    private func startPhase(_ phase: Phase, durationSeconds: Int, cycleID: UUID, namedRoutineID: UUID?, activeRoutineID: UUID? = nil) {
        let now = clock.now
        let deadline = now.addingTimeInterval(TimeInterval(durationSeconds))
        state = TimerState(
            phase: phase, endTimestamp: deadline, paused: false, remainingSeconds: nil,
            cycleID: cycleID, namedRoutineID: namedRoutineID, activeRoutineID: activeRoutineID
        )
        noticeMessage = nil
        persistState()
        updateDisplayedTime()
        scheduleCompletion(for: phase, at: deadline, now: now, cycleID: cycleID)
    }

    /// Schedules the completion alert. A failure shows the notice only while the same run is still current,
    /// so a late failure cannot show it for a later phase, cycle, or deadline. The timer goes on either way.
    private func scheduleCompletion(for phase: Phase, at deadline: Date, now: Date, cycleID: UUID?) {
        notifications.scheduleCompletion(for: phase, at: deadline, now: now, cycleID: cycleID) { [weak self] in
            guard let self,
                  !self.alertsDenied,
                  self.state.phase == phase,
                  self.state.cycleID == cycleID,
                  !self.state.paused,
                  self.state.endTimestamp == deadline else { return }
            self.noticeMessage = Self.schedulingFailureNotice
        }
    }

    private func handlePhaseCompletion() {
        // The run the failure was about has ended. A repair notice stays until the user acts, as before.
        if noticeMessage == Self.schedulingFailureNotice {
            noticeMessage = nil
        }
        switch state.phase {
        case .runningA:
            state = TimerState(phase: .waitingForAConfirm, cycleID: state.cycleID, namedRoutineID: state.namedRoutineID)
        case .runningB:
            state = TimerState(phase: .completed, cycleID: state.cycleID, namedRoutineID: state.namedRoutineID)
            // The delivered Break alert is the current alert while completed; leaving completed removes it.
            notifications.cancelPendingCompletion(for: .runningB)
        case .idle, .waitingForAConfirm, .completed:
            return
        }
        persistState()
        updateDisplayedTime()
    }

    /// Keeps the delivered Focus alert only while Break waits for confirmation, and the Break alert only while
    /// Break runs or the cycle is completed. Uses the phase alone, so it also clears alerts from before cycle IDs
    /// or a recovery reset.
    private func removeObsoleteDeliveredCompletions() {
        if state.phase != .waitingForAConfirm {
            notifications.removeDeliveredCompletion(for: .runningA)
        }
        if state.phase != .runningB && state.phase != .completed {
            notifications.removeDeliveredCompletion(for: .runningB)
        }
    }

    private func startTicker() {
        ticker?.invalidate()
        ticker = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.reconcileWithCurrentTime()
            }
        }
    }

    /// Whole seconds until the deadline, rounded up. Bounded before the `Int` conversion, which would trap
    /// on an extreme saved date.
    private func wholeSecondsUntil(_ deadline: Date) -> Int {
        let seconds = ceil(deadline.timeIntervalSince(clock.now))
        return Int(min(max(seconds, Double(Int32.min)), Double(Int32.max)))
    }

    private func updateDisplayedTime() {
        if state.paused, let remaining = state.remainingSeconds {
            displayedSeconds = max(0, remaining)
        } else if let deadline = state.endTimestamp {
            displayedSeconds = max(0, wholeSecondsUntil(deadline))
        } else if state.phase == .waitingForAConfirm {
            displayedSeconds = 0
        } else {
            displayedSeconds = nil
        }
    }

    private func persistConfiguration() {
        records.save(.configuration, configuration: configuration, state: state)
    }

    private func persistRoutines() {
        records.saveRoutines(routines, configuration: configuration, state: state)
    }

    private func persistState() {
        records.save(.state, configuration: configuration, state: state)
    }
}
