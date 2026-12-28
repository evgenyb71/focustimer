import SwiftUI

/// Sounds and vibration (screen 42, I69): one switch for each cue of a Guided Break in the open app. Each saves at once.
struct CueSettingsView: View {
    @EnvironmentObject private var timer: TimerStore

    var body: some View {
        List {
            Section {
                // The switch keeps working while notifications are off, so the choice is ready when they return.
                cue(.cuesStepSound, \.stepSound, note: timer.alertsDenied ? .cuesStepSoundAlertsOff : nil)
                    .accessibilityIdentifier("stepSoundSwitch")
                cue(.cuesStepVibration, \.stepVibration)
                    .accessibilityIdentifier("stepVibrationSwitch")
                cue(.cuesRepetitionVibration, \.repetitionVibration)
                    .accessibilityIdentifier("repetitionVibrationSwitch")
                cue(.cuesWaitVibration, \.waitVibration)
                    .accessibilityIdentifier("waitVibrationSwitch")
                cue(.cuesRestVibration, \.restVibration)
                    .accessibilityIdentifier("restVibrationSwitch")
            } header: {
                SectionHeader(.cuesGuidedBreak)
            } footer: {
                Text(.cuesNote)
                    .foregroundStyle(Palette.secondaryText.color)
            }
            .listRowBackground(Palette.card.color)
        }
        .scrollContentBackground(.hidden)
        .background(Palette.backgroundTop.color)
        .navigationTitle(Text(.settingsCues))
        .navigationBarTitleDisplayMode(.inline)
    }

    private func cue(_ title: LocalizedStringResource, _ choice: WritableKeyPath<CueChoices, Bool>,
                     note: LocalizedStringResource? = nil) -> some View {
        Toggle(isOn: Binding(get: { timer.cueChoices[keyPath: choice] }, set: { timer.setCue(choice, to: $0) })) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundStyle(Palette.primaryText.color)
                if let note {
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Palette.focusComplete.color)
                }
            }
        }
        .tint(Palette.buttonFill(Palette.focus))
    }
}
