import SwiftUI

/// One duration on the main screen (I31). While it can be edited, the duration is a button that opens a minutes wheel
/// under the row, with − and + for one-minute changes. While a timer runs it is plain text, and the running or paused
/// row is tinted with a bar at its leading edge.
struct DurationRow: View {
    let title: LocalizedStringResource
    let kind: TimerPresentation.ActiveTimer.Kind
    @Binding var seconds: Int
    let range: ClosedRange<Int>
    /// The running or paused timer, when it is this row's.
    let active: TimerPresentation.ActiveTimer?
    let canEdit: Bool
    /// Whether this row's wheel is open. The main screen owns it, so only one is open at a time.
    let isOpen: Bool
    let toggleWheel: () -> Void

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    /// Identifies this row's wheel, so the main screen can scroll to it.
    static func wheelID(_ kind: TimerPresentation.ActiveTimer.Kind) -> String {
        kind == .focus ? "focusWheel" : "breakWheel"
    }

    var body: some View {
        Group {
            if canEdit { editable } else { locked }
        }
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

    // MARK: Locked

    private var locked: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 3))
            : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            Text(title)
                .foregroundStyle(active.map { $0.kind.accent.color } ?? Palette.secondaryText.color)
            if !dynamicTypeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Text(TimerPresentation.minutesText(seconds))
        }
        .font(.headline)
        .frame(maxWidth: .infinity, minHeight: 32, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(title))
        .accessibilityValue(TimerPresentation.durationAccessibilityValue(seconds: seconds, active: active != nil))
        .accessibilityIdentifier(kind == .focus ? "focusDuration" : "breakDuration")
    }

    // MARK: Editable

    private var editable: some View {
        VStack(alignment: .leading, spacing: 8) {
            if dynamicTypeSize.isAccessibilitySize {
                stacked
            } else {
                // Side by side where it fits; larger standard sizes on a narrow iPhone stack instead.
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 12) {
                        wheelButton(HStackLayout(spacing: 12))
                        Spacer(minLength: 0)
                        stepper
                    }
                    stacked
                }
            }
            if isOpen {
                wheel
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var stacked: some View {
        VStack(alignment: .leading, spacing: 8) {
            wheelButton(VStackLayout(alignment: .leading, spacing: 8))
            stepper
        }
    }

    /// As wide as the wider of the two labels, so both rows line up and take the same layout.
    private var label: some View {
        ZStack(alignment: .leading) {
            Text(.mainFocusTimer).hidden()
            Text(.mainBreakTimer).hidden()
            Text(title).foregroundStyle(Palette.secondaryText.color)
        }
        .font(.headline)
    }

    /// The label and the duration are one button, so VoiceOver reads them together and the label can be tapped too.
    private func wheelButton(_ layout: some Layout) -> some View {
        Button(action: toggleWheel) {
            layout {
                label
                value
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isButton)
        .accessibilityLabel(Text(title))
        .accessibilityValue(TimerPresentation.spokenDuration(seconds))
        .accessibilityHint(Text(isOpen ? .stepClosesPicker : .stepOpensPicker))
        .accessibilityAction { toggleWheel() }
        .accessibilityIdentifier(kind == .focus ? "focusDuration" : "breakDuration")
    }

    private var value: some View {
        HStack(spacing: 8) {
            // As wide as the longest duration, so the row does not move while the minutes change.
            ZStack(alignment: .leading) {
                Text(TimerPresentation.minutesText(TimerStore.Configuration.focusRange.upperBound)).hidden()
                Text(TimerPresentation.minutesText(seconds))
            }
            .monospacedDigit()
            Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                .imageScale(.small)
        }
        .font(.headline)
        .foregroundStyle(isOpen ? Color.white : Palette.focus.color)
        .padding(.horizontal, 12)
        .frame(minHeight: 44)
        .background(isOpen ? Palette.buttonFill(Palette.focus) : Palette.focus.color.opacity(0.12),
                    in: RoundedRectangle(cornerRadius: 12))
    }

    private var stepper: some View {
        Stepper(value: $seconds, in: range, step: 60) { Text(title) }
            .labelsHidden()
            .accessibilityValue(TimerPresentation.spokenDuration(seconds))
            .accessibilityIdentifier(kind == .focus ? "focusStepper" : "breakStepper")
    }

    /// Whole minutes only, within the row's range. It follows − and +, because both edit the same duration.
    private var wheel: some View {
        Picker(selection: $seconds) {
            ForEach(Array(stride(from: range.lowerBound, through: range.upperBound, by: 60)), id: \.self) { value in
                Text(TimerPresentation.minutesText(value)).tag(value)
            }
        } label: {
            Text(.stepWheelMinutes(String(localized: title)))
        }
        .pickerStyle(.wheel)
        .labelsHidden()
        .frame(maxWidth: .infinity)
        .frame(height: 150)
        .accessibilityLabel(Text(.stepWheelMinutes(String(localized: title))))
        .accessibilityIdentifier(Self.wheelID(kind))
        .id(Self.wheelID(kind))
    }
}
