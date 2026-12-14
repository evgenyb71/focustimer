import SwiftUI

/// Both entry points use the same picker. The caller dismisses it if the timer changes phase.
struct RoutinePicker: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                RoutineChoiceRow(choice: .plain, title: String(localized: .choiceNone), detail: String(localized: .choiceNoneDetail))
                    .listRowBackground(Palette.card.color)
                ForEach(Array(timer.routines.enumerated()), id: \.offset) { _, entry in
                    if let id = entry.id {
                        let choice = RoutineChoice.routine(id)
                        let summary = timer.summary(for: choice)
                        RoutineChoiceRow(choice: choice, title: summary.title, detail: summary.detail,
                                         unavailable: summary.unavailable, repeats: summary.repeats)
                    } else {
                        RoutineChoiceRow(choice: nil, title: entry.name ?? String(localized: .settingsDamagedFallbackName),
                                         detail: String(localized: .settingsDamaged), unavailable: true)
                    }
                }
                .listRowBackground(Palette.card.color)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .navigationTitle(Text(.choicePicker))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button { dismiss() } label: { Text(.settingsDone) }
                }
            }
        }
        .tint(Palette.focus.color)
        .presentationDetents([.medium, .large])
    }
}

struct RoutineChoiceRow: View {
    @EnvironmentObject private var timer: TimerStore
    let choice: RoutineChoice?
    let title: String
    let detail: String
    var unavailable = false
    var repeats = false

    var body: some View {
        let selected = choice == timer.configuration.routineChoice
        Button {
            if let choice { timer.selectRoutine(choice) }
        } label: {
            HStack(spacing: 10) {
                SelectionMark(selected: selected)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .fontWeight(.semibold)
                        .foregroundStyle(unavailable ? Palette.secondaryText.color : Palette.primaryText.color)
                    RoutineDetail(text: detail, unavailable: unavailable, repeats: repeats)
                        .font(.footnote)
                }
                .fixedSize(horizontal: false, vertical: true)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(ChoiceStyle())
        .disabled(unavailable)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// The checkmark column of a choice row. Its space is kept when unselected, so every row's text lines up.
struct SelectionMark: View {
    let selected: Bool

    var body: some View {
        Image(systemName: "checkmark")
            .foregroundStyle(Palette.focus.color)
            .opacity(selected ? 1 : 0)
            .accessibilityHidden(true)
    }
}

/// Preserve the full-contrast reason and checkmark even when the action is disabled.
private struct ChoiceStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.opacity(configuration.isPressed ? 0.6 : 1)
    }
}

struct RoutineDetail: View {
    let text: String
    let unavailable: Bool
    let repeats: Bool

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 5) {
            if unavailable || repeats {
                Image(systemName: unavailable ? "exclamationmark.triangle" : "arrow.clockwise")
                    .accessibilityHidden(true)
            }
            Text(text)
                .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(unavailable ? Palette.focusComplete.color : Palette.secondaryText.color)
    }
}
