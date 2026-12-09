import SwiftUI

/// The fields of the step editor while the user changes them. The step's rules stay in `RoutineStep`; this only
/// adds what a form needs: a duration or wait not set yet, whether anything changed, and the line explaining why
/// Save is unavailable (I56, screens 12, 13, 25).
nonisolated struct StepDraft: Equatable {
    var name = ""
    /// Nil until the user sets one; a new step starts without, showing a placeholder.
    var durationSeconds: Int?
    var repeatCount = 1
    /// Nil shows the "0 s" placeholder and saves as 0.
    var waitSeconds: Int?
    /// The step being edited, or nil for a new one.
    let original: RoutineStep?

    init() {
        original = nil
    }

    init(editing step: RoutineStep) {
        name = step.name
        durationSeconds = step.durationSeconds
        repeatCount = step.repeatCount
        waitSeconds = step.waitSeconds
        original = step
    }

    var isNew: Bool { original == nil }

    /// The step these fields describe. A duration not set yet reads as 0, which the step rules reject.
    var step: RoutineStep {
        RoutineStep(name: name, durationSeconds: durationSeconds ?? 0, repeatCount: repeatCount, waitSeconds: waitSeconds ?? 0)
    }

    var canSave: Bool { step.isValid }

    /// Whether Cancel should ask before discarding.
    var hasChanges: Bool {
        if let original { return step != original }
        return self != StepDraft()
    }

    /// Why Save is unavailable, or nil when the step can be saved. `isProblem` is false for a new step that only
    /// needs a duration, which is shown in secondary text rather than amber.
    var message: (text: String, isProblem: Bool)? {
        if durationSeconds == nil { return (String(localized: .stepMessageSetDuration), false) }
        switch step.problem {
        case nil: return nil
        case .nameTooLong: return (String(localized: .stepMessageNameTooLong(RoutineStep.nameLimit)), true)
        case .durationOutOfRange: return (String(localized: .stepMessageDurationRange), true)
        case .repeatOutOfRange: return (String(localized: .stepMessageRepeatRange), true)
        case .waitOutOfRange: return (String(localized: .stepMessageWaitRange), true)
        }
    }

    /// "Once", or "10 ×".
    static func repeatText(_ count: Int) -> String {
        count == 1 ? String(localized: .stepOnce) : String(localized: .stepRepeatCount(count))
    }

    /// The seconds a wheel shows as minutes and seconds. 60 minutes allows only 0 seconds, so a wheel can't go past
    /// the 60 min limit.
    static func seconds(minutes: Int, seconds: Int) -> Int {
        let minutes = min(max(minutes, 0), 60)
        return minutes == 60 ? 3600 : minutes * 60 + min(max(seconds, 0), 59)
    }
}

/// Adding or editing one step, in a sheet over Settings with Cancel and Save (screens 12, 13, 24 to 26). Save is
/// unavailable while the step breaks a rule. Cancel asks before discarding changes; swiping down discards them. Duplicate saves the step and adds a copy after it; Delete removes it
/// without asking. Every change goes through `TimerStore`, which refuses it once a cycle has started; Settings
/// then closes and the draft is discarded.
struct StepEditorView: View {
    let routineID: UUID
    /// The step's position, or nil for a new step.
    let index: Int?
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @State private var draft: StepDraft
    @State private var openWheel: TimeField?
    @State private var confirmingDiscard = false
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private enum TimeField {
        case duration
        case wait
    }

    init(routineID: UUID, index: Int?, original: RoutineStep?) {
        self.routineID = routineID
        self.index = original == nil ? nil : index
        _draft = State(initialValue: original.map(StepDraft.init(editing:)) ?? StepDraft())
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(text: $draft.name, prompt: Text(.stepNamePlaceholder).foregroundStyle(Palette.secondaryText.color),
                              axis: .vertical) {
                        Text(.stepNameField)
                    }
                        .lineLimit(1...6)
                        .foregroundStyle(Palette.primaryText.color)
                        .accessibilityIdentifier("stepNameField")
                        .onChange(of: draft.name) { _, new in
                            if new.count > RoutineStep.nameLimit {
                                draft.name = String(new.prefix(RoutineStep.nameLimit))
                            }
                        }
                } header: {
                    SectionHeader(.stepNameSection)
                }
                .listRowBackground(Palette.card.color)
                Section {
                    timeRow(.stepDuration, field: .duration, seconds: draft.durationSeconds, placeholder: RoutineStep.shortDuration(0),
                            invalid: draft.durationSeconds.map { !RoutineStep.durationRange.contains($0) } ?? false)
                    if openWheel == .duration {
                        TimeWheel(label: String(localized: .stepDuration), seconds: Binding(
                            get: { draft.durationSeconds ?? 0 },
                            set: { draft.durationSeconds = $0 }))
                    }
                    Stepper(value: $draft.repeatCount, in: RoutineStep.repeatRange) {
                        // At accessibility sizes the count goes under the label, so the stepper doesn't squeeze
                        // "Repeat" into a hyphenated word.
                        let layout = dynamicTypeSize.isAccessibilitySize
                            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout())
                        layout {
                            Text(.stepRepeat)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                            if !dynamicTypeSize.isAccessibilitySize {
                                Spacer()
                            }
                            Text(StepDraft.repeatText(draft.repeatCount))
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(Palette.primaryText.color)
                        // The stepper itself reads "Repeat" and the count, once.
                        .accessibilityHidden(true)
                    }
                    .accessibilityLabel(Text(.stepRepeat))
                    .accessibilityValue(StepDraft.repeatText(draft.repeatCount))
                    .accessibilityIdentifier("repeatStepper")
                    // Wait after each shows only from 2 repetitions (I37).
                    if draft.repeatCount > 1 {
                        timeRow(.stepWaitAfterEach, field: .wait, seconds: draft.waitSeconds, placeholder: RoutineStep.shortDuration(0),
                                invalid: draft.waitSeconds.map { !RoutineStep.waitRange.contains($0) } ?? false)
                        if openWheel == .wait {
                            TimeWheel(label: String(localized: .stepWaitAfterEach), seconds: Binding(
                                get: { draft.waitSeconds ?? 0 },
                                set: { draft.waitSeconds = $0 }))
                        }
                    }
                }
                .listRowBackground(Palette.card.color)
                Section {
                    HStack {
                        Text(.stepLength)
                        Spacer()
                        if let length = draft.step.lengthSeconds {
                            Text(RoutineStep.shortDuration(length))
                        } else {
                            // A dash for the eye; VoiceOver reads the row's value, "Not set", instead.
                            Text(.routineNoValue)
                                .accessibilityHidden(true)
                        }
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.primaryText.color)
                    .accessibilityElement(children: .combine)
                    .accessibilityValue(draft.step.lengthSeconds == nil ? String(localized: .stepNotSet) : "")
                    .accessibilityIdentifier("stepLength")
                } footer: {
                    if let message = draft.message {
                        Text(message.text)
                            .foregroundStyle(message.isProblem ? Palette.focusComplete.color : Palette.secondaryText.color)
                            .accessibilityIdentifier("stepMessage")
                    }
                }
                .listRowBackground(Palette.card.color)
                if let index {
                    Section {
                        Button {
                            if timer.updateStep(at: index, inRoutine: routineID, to: draft.step) {
                                timer.duplicateStep(at: index, inRoutine: routineID)
                            }
                            dismiss()
                        } label: {
                            Text(.stepDuplicate)
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(draft.canSave ? Palette.focus.color : Palette.secondaryText.color)
                        .disabled(!draft.canSave)
                        Button(role: .destructive) {
                            timer.deleteSteps(at: IndexSet(integer: index), inRoutine: routineID)
                            dismiss()
                        } label: {
                            Text(.stepDelete)
                        }
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.destructive.color)
                    }
                    .listRowBackground(Palette.card.color)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .contentMargins(.top, 24, for: .scrollContent)
            .navigationTitle(Text(index == nil ? .stepNewTitle : .stepEditTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        if draft.hasChanges {
                            confirmingDiscard = true
                        } else {
                            dismiss()
                        }
                    } label: {
                        Text(.commonCancel)
                    }
                    .confirmationDialog(
                        Text(.stepDiscardTitle),
                        isPresented: $confirmingDiscard,
                        titleVisibility: .visible
                    ) {
                        Button(role: .destructive) {
                            dismiss()
                        } label: {
                            Text(.stepDiscardChanges)
                        }
                        Button(role: .cancel) {} label: {
                            Text(.stepKeepEditing)
                        }
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        if let index {
                            timer.updateStep(at: index, inRoutine: routineID, to: draft.step)
                        } else {
                            timer.addStep(draft.step, toRoutine: routineID)
                        }
                        dismiss()
                    } label: {
                        Text(.commonSave)
                    }
                    .disabled(!draft.canSave)
                }
            }
        }
        .tint(Palette.focus.color)
        // Swiping the sheet down closes it like Cancel and discards the draft without asking (user, 2026-12-07);
        // only the Cancel button asks first.
    }

    /// A time field: its label and value, which opens or closes its wheel in place.
    private func timeRow(_ label: LocalizedStringResource, field: TimeField, seconds: Int?, placeholder: String, invalid: Bool) -> some View {
        Button {
            withAnimation {
                openWheel = openWheel == field ? nil : field
            }
        } label: {
            HStack {
                Text(label)
                    .foregroundStyle(Palette.primaryText.color)
                Spacer()
                Text(seconds.map(RoutineStep.shortDuration) ?? placeholder)
                    .fontWeight(seconds == nil ? .regular : .semibold)
                    .foregroundStyle(seconds == nil ? Palette.secondaryText.color
                                     : invalid ? Palette.focusComplete.color : Palette.primaryText.color)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 6)
                    .background(Palette.backgroundBottom.color, in: .rect(cornerRadius: 10))
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityValue(seconds.map(RoutineStep.shortDuration) ?? String(localized: .stepNotSet))
        .accessibilityHint(Text(openWheel == field ? .stepClosesPicker : .stepOpensPicker))
        .accessibilityIdentifier(field == .duration ? "durationField" : "waitField")
    }
}

/// Minutes (0 to 60) and seconds (0 to 59) side by side as wheels, editing a number of seconds. At 60 minutes the
/// seconds wheel offers only 0 and is dimmed, and the wheels keep their own selection so seconds snap back to 0: what the wheels show
/// always matches the time saved (Codex review of I56). Without its own selection, a seconds change at 60 minutes
/// clamps to the same 3600 and SwiftUI never redraws the wheel. `StepDraft.seconds` still clamps as a backstop.
private struct TimeWheel: View {
    let label: String
    @Binding var seconds: Int
    @State private var minuteSelection = 0
    @State private var secondSelection = 0

    /// A wheel row: "25 min", "0 min", from Apple's duration formatting in the user's language.
    static func minutesText(_ minutes: Int) -> String {
        Duration.seconds(minutes * 60).formatted(.units(allowed: [.minutes], width: .condensedAbbreviated, zeroValueUnits: .show(length: 1)))
    }

    /// A wheel row: "30 sec", "0 sec".
    static func secondsText(_ seconds: Int) -> String {
        Duration.seconds(seconds).formatted(.units(allowed: [.seconds], width: .condensedAbbreviated, zeroValueUnits: .show(length: 1)))
    }

    var body: some View {
        HStack(spacing: 0) {
            Picker(selection: $minuteSelection) {
                ForEach(0...60, id: \.self) { Text(Self.minutesText($0)).tag($0) }
            } label: {
                Text(.stepMinutes)
            }
            .pickerStyle(.wheel)
            .accessibilityLabel(Text(.stepWheelMinutes(label)))
            // At 60 minutes the seconds wheel offers only 0; rebuilding it on that change keeps its rows current.
            Picker(selection: $secondSelection) {
                ForEach(minuteSelection == 60 ? [0] : Array(0...59), id: \.self) { Text(Self.secondsText($0)).tag($0) }
            } label: {
                Text(.stepSeconds)
            }
            .pickerStyle(.wheel)
            .id(minuteSelection == 60)
            .disabled(minuteSelection == 60)
            .accessibilityLabel(Text(.stepWheelSeconds(label)))
        }
        .frame(height: 150)
        .accessibilityIdentifier("timeWheel")
        .onAppear {
            minuteSelection = min(seconds / 60, 60)
            secondSelection = minuteSelection == 60 ? 0 : seconds % 60
        }
        .onChange(of: minuteSelection) { _, _ in apply() }
        .onChange(of: secondSelection) { _, _ in apply() }
    }

    /// Saves the wheels' time, first snapping seconds to 0 at 60 minutes.
    private func apply() {
        if minuteSelection == 60, secondSelection != 0 {
            secondSelection = 0
            return
        }
        seconds = StepDraft.seconds(minutes: minuteSelection, seconds: secondSelection)
    }
}
