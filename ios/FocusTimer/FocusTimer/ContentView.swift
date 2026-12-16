import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    /// The time and end symbol grow with Dynamic Type, capped so the time stays on one line.
    @ScaledMetric(relativeTo: .largeTitle) private var timeSize: CGFloat = 48
    @ScaledMetric(relativeTo: .largeTitle) private var endSymbolSize: CGFloat = 56
    @State private var showingPicker = false
    @State private var showingSettings = false

    private var isAccessibilitySize: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Palette.backgroundTop.color, Palette.backgroundBottom.color],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            if let routine = timer.activeRoutine, let progress = timer.guidedProgress {
                GuidedBreakView(routine: routine, progress: progress, controls: headerButtons, restCard: statusPanel)
                    .id(timer.state.cycleID)
            } else {
                timerScreen
            }
        }
        .sheet(isPresented: $showingPicker) {
            RoutinePicker()
        }
        .onChange(of: timer.state.phase) { _, _ in showingPicker = false }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
        // Settings exists only in idle and completed. When a cycle starts while it is open, for example from a Break
        // alert's Restart, it closes; `TimerStore` already refuses routine changes, so unsaved edits are dropped.
        .onChange(of: timer.canEditRoutines) { _, canEdit in
            if !canEdit {
                showingSettings = false
            }
        }
    }

    private var timerScreen: some View {
        ScrollView {
            VStack(spacing: 20) {
                header
                if timer.endState != .focusComplete { durationPanel }
                statusPanel
                Button {
                    timer.startOrConfirmBreak()
                } label: {
                    Text(timer.primaryButtonTitle)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .buttonStyle(.borderedProminent)
                .tint(Palette.buttonFill(timer.endState?.accent ?? Palette.focus))
                .controlSize(.large)
                .frame(maxWidth: .infinity)
                .disabled(!timer.canStart)
                .accessibilityIdentifier("primaryTimerButton")
                if timer.canFinish {
                    Button {
                        timer.done()
                    } label: {
                        Text(.mainDone)
                    }
                    // A solid neutral fill: text on a bordered button's light glass failed the contrast audit (I28).
                    .buttonStyle(.borderedProminent)
                    .tint(Palette.buttonFill(Palette.secondaryText))
                    .controlSize(.large)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("doneButton")
                }
                if let hint = timer.alertsHint {
                    Label(hint, systemImage: "bell.slash")
                        .font(.footnote)
                        .foregroundStyle(Palette.secondaryText.color)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .accessibilityIdentifier("alertsDeniedHint")
                }
            }
            .padding(20)
        }
    }

    // MARK: Header

    /// At accessibility sizes the buttons move above the title, so the title gets the full width.
    @ViewBuilder
    private var header: some View {
        if isAccessibilitySize {
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 12) {
                    Spacer()
                    headerButtons
                }
                headerTitle
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .top, spacing: 12) {
                headerTitle
                Spacer()
                headerButtons
            }
        }
    }

    private var headerTitle: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(.mainTitle)
                .font(.title2.bold())
            Text(.mainSubtitle)
                .font(.subheadline)
                .foregroundStyle(Palette.secondaryText.color)
        }
    }

    private var headerButtons: some View {
        HStack(spacing: 12) {
            if timer.canPause {
                Button {
                    timer.pauseOrResume()
                } label: {
                    Image(systemName: timer.state.paused ? "play.fill" : "pause.fill")
                }
                .accessibilityLabel(Text(timer.state.paused ? .mainResumeTimer : .mainPauseTimer))
            }
            // Idle and completed offer Settings; × appears only while there is a timer to cancel (I52).
            if timer.canEditRoutines {
                Button {
                    showingSettings = true
                } label: {
                    Image(systemName: "gearshape")
                }
                .accessibilityLabel(Text(.mainSettings))
                .accessibilityIdentifier("settingsButton")
            } else if timer.canCancel {
                Button {
                    timer.cancel()
                } label: {
                    Image(systemName: "xmark")
                }
                .accessibilityLabel(Text(.mainCancelAndReset))
            }
        }
        // Solid fills: a teal icon on the light glass of a bordered button failed the contrast audit (I28).
        .buttonStyle(.borderedProminent)
        .tint(Palette.buttonFill(Palette.focus))
    }

    // MARK: Durations

    private var durationPanel: some View {
        VStack(spacing: 16) {
            durationRow(
                title: .mainFocusTimer,
                seconds: $timer.configuration.durationASeconds,
                range: TimerStore.Configuration.focusRange,
                kind: .focus
            )
            Divider()
            durationRow(
                title: .mainBreakTimer,
                seconds: $timer.configuration.durationBSeconds,
                range: TimerStore.Configuration.breakRange,
                kind: .breakTime
            )
            if timer.state.phase != .runningB, timer.configuration.routineChoice != .plain {
                let summary = timer.summary(for: timer.configuration.routineChoice)
                if timer.canSelectRoutine {
                    Button { showingPicker = true } label: { routineLine(summary) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("routinePickerButton")
                } else {
                    routineLine(summary)
                }
            }
        }
        .padding()
        .background(Palette.card.color, in: RoundedRectangle(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16).stroke(Palette.cardBorder.color)
        }
    }

    private func routineLine(_ summary: TimerPresentation.BreakSummary) -> some View {
        let color = summary.unavailable ? Palette.focusComplete.color : Palette.breakTime.color
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                routineLineParts(summary, text: Text(summary.compact).fixedSize())
            }
            VStack(alignment: .leading, spacing: 6) {
                Text(summary.title)
                HStack {
                    routineLineParts(summary, text: Text(summary.length ?? summary.detail))
                }
                .font(.footnote)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .multilineTextAlignment(.leading)
        .font(.subheadline.weight(.semibold))
        .foregroundStyle(color)
        .padding(10)
        .frame(minHeight: 44)
        .background(color.opacity(0.10), in: RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
        .accessibilityLabel(summary.title)
        .accessibilityValue(summary.detail)
    }

    /// The symbol, text, repeat mark and chevron shared by both layouts of the routine line.
    @ViewBuilder
    private func routineLineParts(_ summary: TimerPresentation.BreakSummary, text: some View) -> some View {
        Image(systemName: summary.unavailable ? "exclamationmark.triangle" : "clock")
            .accessibilityHidden(true)
        text
        if summary.repeats {
            Image(systemName: "arrow.clockwise").accessibilityHidden(true)
        }
        Spacer(minLength: 0)
        if timer.canSelectRoutine {
            Image(systemName: "chevron.right").accessibilityHidden(true)
        }
    }

    private var confirmation: some View {
        let summary = timer.summary(for: timer.configuration.routineChoice)
        let presentation = timer.presentation
        let layout = isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
        return VStack(alignment: .leading, spacing: 14) {
            Divider()
            layout {
                Text(summary.title)
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !timer.routines.isEmpty {
                    Button { showingPicker = true } label: {
                        Text(.choiceChange).fontWeight(.semibold).frame(minHeight: 44)
                    }
                    .foregroundStyle(Palette.focus.color)
                    .fixedSize(horizontal: !isAccessibilitySize, vertical: true)
                    .accessibilityIdentifier("changeRoutineButton")
                }
            }
            switch presentation.confirmationNote {
            case .correction(let correction):
                Text(correction)
                    .foregroundStyle(Palette.message.color)
                    .multilineTextAlignment(.center)
                    .frame(maxWidth: .infinity)
            case .detail(let notice):
                RoutineDetail(text: summary.detail, unavailable: summary.unavailable, repeats: summary.repeats)
                if let notice { Text(notice).foregroundStyle(Palette.message.color) }
            }
            Text(presentation.breakLength)
                .fontWeight(.semibold)
                .foregroundStyle(Palette.focusComplete.color)
        }
        .font(.subheadline)
        .padding(.top, 8)
    }

    private func durationRow(
        title: LocalizedStringResource,
        seconds: Binding<Int>,
        range: ClosedRange<Int>,
        kind: TimerPresentation.ActiveTimer.Kind
    ) -> some View {
        let active = timer.activeTimer?.kind == kind ? timer.activeTimer : nil
        let label = VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .textCase(.uppercase)
                .font(.caption.weight(.semibold))
                .foregroundStyle(active.map { $0.kind.accent.color } ?? Palette.secondaryText.color)
            Text(TimerPresentation.minutesText(seconds.wrappedValue))
                .font(.headline)
        }
        let stepper = Stepper(value: seconds, in: range, step: 60) { label }
            .disabled(!timer.canEditDurations)
            .accessibilityLabel(title)
            .accessibilityValue(TimerPresentation.durationAccessibilityValue(seconds: seconds.wrappedValue, active: active != nil))

        return Group {
            // At accessibility sizes the stepper sits under its label instead of beside it.
            if isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    label.accessibilityHidden(true)
                    stepper.labelsHidden()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                stepper
            }
        }
        // The active row is tinted with a bar at its leading edge, lighter while paused.
        .padding(.vertical, 6)
        .padding(.leading, 12)
        .padding(.trailing, 6)
        .background {
            if let active {
                RoundedRectangle(cornerRadius: 10)
                    .fill(active.kind.accent.color.opacity(active.paused ? 0.06 : 0.12))
                    .overlay(alignment: .leading) {
                        Capsule()
                            .fill(active.kind.accent.color.opacity(active.paused ? 0.45 : 1))
                            .frame(width: 4)
                            .padding(.vertical, 6)
                    }
            }
        }
    }

    // MARK: Status card

    private var statusPanel: some View {
        VStack(spacing: 10) {
            if let endState = timer.endState, let headline = timer.endHeadline {
                Image(systemName: endState.symbolName)
                    .font(.system(size: min(endSymbolSize, 112)))
                    .foregroundStyle(endState.accent.color)
                    .accessibilityHidden(true)
                if endState == .focusComplete {
                    Text(headline)
                        .font(.title.bold())
                        .foregroundStyle(endState.accent.color)
                        .multilineTextAlignment(.center)
                    confirmation
                } else {
                    VStack(spacing: 6) {
                        Text(headline)
                            .font(.title.bold())
                        statusMessageText
                    }
                    .accessibilityElement(children: .combine)
                }
            } else if case .rest = timer.guidedProgress {
                Image(systemName: "leaf.fill")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                Text(.guidanceRest).font(.title.bold())
                if timer.state.paused {
                    Text(.timerStatusPaused).font(.title2.bold()).foregroundStyle(Palette.focusComplete.color)
                }
                timeText.accessibilityLabel(timer.statusTimeAccessibilityLabel)
                Text(.guidanceComplete).font(.headline).foregroundStyle(Palette.message.color)
            } else if let active = timer.activeTimer {
                VStack(spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: active.paused ? "pause.circle.fill" : active.kind.symbolName)
                            .font(.title2)
                        Text(active.name)
                            .font(.title.bold())
                    }
                    .foregroundStyle(active.kind.accent.color)
                    Text(timer.statusTitle.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText.color)
                    timeText
                        .foregroundStyle(active.paused ? Palette.secondaryText.color : active.kind.accent.color)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(timer.activeTimerAccessibilityLabel ?? active.name)
                .accessibilityIdentifier("activeTimerStatus")
                statusMessageText
            } else {
                VStack(spacing: 10) {
                    Text(timer.statusTitle.uppercased())
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText.color)
                    timeText
                        .accessibilityLabel(timer.statusTimeAccessibilityLabel)
                    statusMessageText
                }
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .padding(.horizontal)
        .background {
            RoundedRectangle(cornerRadius: 16)
                .fill(Palette.card.color)
                .overlay {
                    if let accent = timer.endState?.accent {
                        RoundedRectangle(cornerRadius: 16).fill(accent.color.opacity(Palette.endTint))
                    } else if let active = timer.activeTimer {
                        RoundedRectangle(cornerRadius: 16)
                            .fill(active.kind.accent.color.opacity(active.paused ? Palette.pausedTint : Palette.runningTint))
                    }
                }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(cardBorderColor, lineWidth: cardBorderWidth)
        }
    }

    private var timeText: some View {
        Text(formattedTime)
            .font(.system(size: min(timeSize, 96), weight: .semibold, design: .rounded))
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(.numericText())
    }

    private var cardBorderColor: Color {
        if let accent = timer.endState?.accent { return accent.color.opacity(0.5) }
        if let active = timer.activeTimer { return active.kind.accent.color.opacity(active.paused ? 0.35 : 0.6) }
        return Palette.cardBorder.color
    }

    /// 2 at either end and while a timer runs; 1 while paused and in idle.
    private var cardBorderWidth: CGFloat {
        if timer.endState != nil { return 2 }
        if let active = timer.activeTimer { return active.paused ? 1 : 2 }
        return 1
    }

    private var statusMessageText: some View {
        Text(timer.statusMessage)
            .font(.subheadline)
            .foregroundStyle(Palette.message.color)
            .multilineTextAlignment(.center)
            .frame(minHeight: 20)
    }

    private var formattedTime: String {
        guard let total = timer.displayedSeconds else { return String(localized: .mainCountdownPlaceholder) }
        return TimerPresentation.countdownText(total)
    }
}

private extension TimerPresentation.EndState {
    var symbolName: String {
        switch self {
        case .focusComplete: "cup.and.saucer.fill"
        case .breakComplete: "checkmark.circle.fill"
        }
    }

    /// Amber for Focus end, green for Break end (see `Palette`).
    var accent: Palette.Pair {
        switch self {
        case .focusComplete: Palette.focusComplete
        case .breakComplete: Palette.breakComplete
        }
    }
}

private extension TimerPresentation.ActiveTimer.Kind {
    var symbolName: String {
        switch self {
        case .focus: "brain.head.profile"
        case .breakTime: "leaf.fill"
        }
    }

    /// Teal for Focus, sage for Break (see `Palette`).
    var accent: Palette.Pair {
        switch self {
        case .focus: Palette.focus
        case .breakTime: Palette.breakTime
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(TimerStore.shared)
}
