import SwiftUI

struct GuidedBreakView<Controls: View, RestCard: View>: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var hintShown = false
    @State private var showingHint = false
    @ScaledMetric(relativeTo: .title2) private var instructionSize = 22
    @ScaledMetric(relativeTo: .largeTitle) private var clockSize = 72

    let routine: Routine
    let progress: Routine.Progress
    let controls: Controls
    let restCard: RestCard

    private var accent: Color { Palette.breakTime.color }
    private var large: Bool { textSize.isAccessibilitySize }
    private var paused: Bool { timer.state.paused }

    var body: some View {
        VStack(spacing: large ? 8 : 16) {
            switch progress {
            case let .segment(run, current, seconds, next):
                let step = TimerPresentation.GuidedStep(routine: routine, run: run, current: current, next: next)
                HStack {
                    if !large {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(.guidanceTitle).font(.title2.bold())
                            Text(step.routineTitle).font(.subheadline).foregroundStyle(Palette.secondaryText.color)
                        }
                    }
                    Spacer()
                    controls.fixedSize()
                }
                stepPanel(step, seconds: seconds)
            case .rest:
                HStack {
                    Text(.timerBreak).font(.title2.bold())
                    Spacer()
                    controls
                }
                ScrollView {
                    restCard
                        .foregroundStyle(accent)
                        .accessibilityElement(children: .combine)
                        .accessibilityIdentifier("guidedRest")
                        .padding(2)
                }
            case .complete:
                EmptyView()
            }
        }
        .padding(large ? 10 : 20)
        .frame(maxHeight: .infinity, alignment: .top)
        .overlay(alignment: .bottom) {
            if showingHint && !hintScrolls { hint }
        }
        .task(id: timer.alertsDenied) {
            guard timer.alertsDenied, !hintShown else {
                showingHint = false
                return
            }
            hintShown = true
            showingHint = true
            try? await Task.sleep(for: .seconds(3))
            withAnimation { showingHint = false }
        }
    }

    /// At accessibility sizes the step card fills the screen, so a hint at the bottom would cover a countdown.
    /// It goes above the scrolling instruction instead.
    private var hintScrolls: Bool {
        if large, case .segment = progress { true } else { false }
    }

    private var hint: some View {
        Text(.guidanceAlertsOff)
            .font(.footnote)
            .foregroundStyle(Palette.secondaryText.color)
            .padding(8)
            .background(Palette.backgroundBottom.color, in: RoundedRectangle(cornerRadius: 12))
            .allowsHitTesting(false)
            .accessibilityIdentifier("notificationsOffHint")
    }

    // The upper pane scrolls as a unit on small screens. Keep the same clock
    // position for short and long steps, including when the preview disappears.
    // Only an instruction that overflows by itself may shrink; a long preview scrolls below a full-size one.
    private func stepPanel(_ step: TimerPresentation.GuidedStep, seconds: Int) -> some View {
        GeometryReader { space in
            let height = large ? space.size.height : min(space.size.height * 0.72, 410)
            Group {
                // I63: accessibility sizes have one layout only. Measured inside ViewThatFits, every text in it was
                // reported by the accessibility audit as clipped, though none is.
                if large {
                    card(seconds: seconds) {
                        scroller(step, scale: 1)
                    }
                    .frame(height: height)
                } else {
                    ViewThatFits(in: .vertical) {
                        fitted(step, seconds: seconds, scale: 1, height: height, available: space.size.height)
                        previewScrolls(step, seconds: seconds, height: height, available: space.size.height)
                        fitted(step, seconds: seconds, scale: 0.9, height: height, available: space.size.height)
                        card(seconds: seconds) {
                            scroller(step, scale: 0.9)
                        }
                        .frame(height: height)
                    }
                }
            }
            .frame(height: space.size.height, alignment: .top)
        }
    }

    // Count overflow in either area when ViewThatFits measures the layout.
    private func fitted(_ step: TimerPresentation.GuidedStep, seconds: Int, scale: CGFloat,
                        height: CGFloat, available: CGFloat) -> some View {
        VStack(spacing: 0) {
            card(seconds: seconds) {
                instruction(step, scale: scale)
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            .frame(minHeight: height)
            VStack { preview(step) }
                .padding(.top, 12)
                .frame(minHeight: available - height, alignment: .top)
        }
    }

    /// Fits when the full-size instruction does, whatever the preview needs. The hidden copy is what
    /// ViewThatFits measures; the scrolling copy starts at the same position.
    private func previewScrolls(_ step: TimerPresentation.GuidedStep, seconds: Int,
                                height: CGFloat, available: CGFloat) -> some View {
        card(seconds: seconds) {
            instruction(step, scale: 1)
                .frame(maxHeight: .infinity)
                .hidden()
                .overlay {
                    GeometryReader { pane in
                        scroller(step, scale: 1, instructionHeight: pane.size.height)
                    }
                }
        }
        .frame(minHeight: height)
        .padding(.bottom, available - height)
    }

    private func scroller(_ step: TimerPresentation.GuidedStep, scale: CGFloat,
                          instructionHeight: CGFloat? = nil) -> some View {
        ScrollView {
            VStack {
                if showingHint && hintScrolls { hint }
                instruction(step, scale: scale)
                    .frame(height: instructionHeight)
                preview(step)
            }
        }
        // The preview can start below the fold, so show briefly that there is more.
        .scrollIndicatorsFlash(onAppear: true)
        .id(step.identity)
        .accessibilityIdentifier("guidedInstructions")
    }

    private func instruction(_ step: TimerPresentation.GuidedStep, scale: CGFloat) -> some View {
        VStack(spacing: 12) {
            let heading = large ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
            heading {
                Text(step.position).font(.headline).fixedSize(horizontal: false, vertical: true)
                if !large { Spacer() }
                if paused {
                    Text(.timerStatusPaused).font(.title2.bold()).foregroundStyle(Palette.focusComplete.color)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .foregroundStyle(accent)
            Spacer(minLength: 0)
            Text(step.instruction)
                .font(.system(size: instructionSize * scale, weight: .bold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let detail = step.detail {
                Text(detail).font(.headline).foregroundStyle(accent).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func preview(_ step: TimerPresentation.GuidedStep) -> some View {
        if let preview = step.preview {
            VStack(alignment: .leading) {
                Text(preview.heading).font(.caption.bold()).textCase(.uppercase)
                Text(preview.title).font(.headline)
            }
            .foregroundStyle(Palette.secondaryText.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.top, 8)
            .accessibilityElement(children: .combine)
        }
    }

    private func card<Content: View>(seconds: Int, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: large ? 6 : 12) {
            content()
            Text(TimerPresentation.guidedTime(seconds))
                .font(.system(size: min(clockSize, 96), weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .foregroundStyle(accent)
                .accessibilityLabel(TimerPresentation.spokenDuration(seconds))
                .accessibilityIdentifier("segmentTime")
            Divider()
            let layout = large ? AnyLayout(VStackLayout(alignment: .leading)) : AnyLayout(HStackLayout())
            let remaining = timer.displayedSeconds ?? 0
            layout {
                Text(.guidanceRemaining).font(.subheadline).foregroundStyle(Palette.secondaryText.color)
                if !large { Spacer() }
                Text(TimerPresentation.guidedTime(remaining))
                    .font(.title2.bold().monospacedDigit())
                    .foregroundStyle(accent)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            // I63: one label and value for the row. A spoken label on the time inside a combined row made the
            // accessibility audit measure "4 minutes, 50 seconds" against the width of "4:50" and report it as clipped.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text(.guidanceRemaining))
            .accessibilityValue(TimerPresentation.spokenDuration(remaining))
            .accessibilityIdentifier("breakRemaining")
        }
        .padding(large ? 10 : 18)
        .background {
            RoundedRectangle(cornerRadius: 16).fill(Palette.card.color)
                .overlay { RoundedRectangle(cornerRadius: 16).fill(accent.opacity(paused ? Palette.pausedTint : Palette.runningTint)) }
        }
        .overlay {
            RoundedRectangle(cornerRadius: 16).stroke(accent, lineWidth: paused ? 1 : 2)
        }
    }
}
