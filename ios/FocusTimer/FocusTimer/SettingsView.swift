import SwiftUI

/// Settings selects and edits independently. A damaged entry can only be removed.
struct SettingsView: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @State private var path = NavigationPath()
    @State private var creating = false
    /// The damaged entry the user asked to remove, by position, while its confirmation is shown.
    @State private var damagedToRemove: Int?

    var body: some View {
        NavigationStack(path: $path) {
            List {
                Section {
                    if timer.routines.isEmpty {
                        Button {
                            creating = true
                        } label: {
                            Text(.settingsNewRoutine)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(Palette.buttonFill(Palette.focus))
                        .controlSize(.large)
                        .accessibilityIdentifier("newRoutineButton")
                    } else {
                        RoutineChoiceRow(choice: .plain, title: String(localized: .choiceNone), detail: String(localized: .choiceNoneDetail))
                        ForEach(Array(timer.routines.enumerated()), id: \.offset) { index, entry in
                            row(entry, at: index)
                        }
                        Button {
                            creating = true
                        } label: {
                            Text(.settingsNewRoutineRow)
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(Palette.focus.color)
                        .accessibilityLabel(Text(.settingsNewRoutine))
                        .accessibilityIdentifier("newRoutineButton")
                    }
                } header: {
                    SectionHeader(.settingsRoutines)
                }
                .listRowBackground(Palette.card.color)
                // Sounds and vibration (I69), Help and About (I55), each a page inside Settings.
                Section {
                    NavigationLink(value: SettingsPage.cues) {
                        Text(.settingsCues)
                            .foregroundStyle(Palette.primaryText.color)
                    }
                    .accessibilityIdentifier("cuesRow")
                    NavigationLink(value: SettingsPage.help) {
                        Text(.settingsHelp)
                            .foregroundStyle(Palette.primaryText.color)
                    }
                    .accessibilityIdentifier("helpRow")
                    NavigationLink(value: SettingsPage.about) {
                        Text(.settingsAbout)
                            .foregroundStyle(Palette.primaryText.color)
                    }
                    .accessibilityIdentifier("aboutRow")
                }
                .listRowBackground(Palette.card.color)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .navigationTitle(Text(.settingsTitle))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text(.settingsDone)
                    }
                }
            }
            .navigationDestination(for: UUID.self) { id in
                RoutinePage(id: id)
            }
            .navigationDestination(for: SettingsPage.self) { page in
                switch page {
                case .cues: CueSettingsView()
                case .help: HelpView()
                case .about: AboutView()
                }
            }
            .sheet(isPresented: $creating) {
                NewRoutineView()
            }
            .confirmationDialog(
                Text(damagedTitle),
                isPresented: Binding(get: { damagedToRemove != nil }, set: { if !$0 { damagedToRemove = nil } }),
                titleVisibility: .visible,
                presenting: damagedToRemove
            ) { index in
                Button(role: .destructive) {
                    timer.deleteRoutine(at: index)
                } label: {
                    Text(.settingsRemoveRoutine)
                }
            }
        }
        .tint(Palette.focus.color)
    }

    @ViewBuilder
    private func row(_ entry: SavedRoutine, at index: Int) -> some View {
        switch entry {
        case .readable(let routine):
            HStack {
                RoutineChoiceRow(choice: .routine(routine.id), title: routine.name, detail: Self.summary(of: routine))
                Button {
                    path.append(routine.id)
                } label: {
                    Image(systemName: "info.circle")
                        .font(.title3)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel(Text(.choiceEdit(routine.name)))
            }
        case .damaged:
            // Never opened as a blank routine: tapping asks to remove it, and its data is kept until then.
            // A damaged routine that is still the choice keeps its checkmark, aligned like the other rows.
            let selected = entry.id != nil && entry.id == timer.configuration.breakRoutineID
            Button {
                damagedToRemove = index
            } label: {
                HStack(spacing: 10) {
                    SelectionMark(selected: selected)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name ?? String(localized: .settingsDamagedFallbackName))
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.secondaryText.color)
                        Text(.settingsDamaged)
                            .font(.footnote)
                            .foregroundStyle(Palette.focusComplete.color)
                    }
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(Palette.secondaryText.color)
                        .accessibilityHidden(true)
                }
            }
            .accessibilityHint(Text(.settingsRemoveHint))
            .accessibilityAddTraits(selected ? .isSelected : [])
        }
    }

    /// One catalog entry with the name, and one for a routine whose name can't be read either.
    private var damagedTitle: LocalizedStringResource {
        let name = damagedToRemove.flatMap { timer.routines.indices.contains($0) ? timer.routines[$0].name : nil }
        return name.map { .settingsRemoveNamedTitle($0) } ?? .settingsRemoveUnnamedTitle
    }

    /// "No steps yet" until a routine has steps (I56), then its steps and length, for example "4 steps · 3 min 20 sec".
    /// The count has plural forms in the catalog.
    static func summary(of routine: Routine) -> String {
        guard !routine.steps.isEmpty else { return String(localized: .settingsNoStepsYet) }
        let count = String(localized: .settingsStepCount(routine.steps.count))
        return routine.totalSeconds.map { String(localized: .settingsRoutineSummary(count, RoutineStep.shortDuration($0))) } ?? count
    }
}

/// A routine's page, the routine editor (screens 4, 23, 27): its name, saved when the user goes back, its steps
/// with their timing and length, Add step, the total, and Delete. Edit reorders and deletes steps, which save as
/// they happen; a step opens in its own editor (screens 12, 13). The total is never checked against the Break (I52).
private struct RoutinePage: View {
    let id: UUID
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var confirmingDelete = false
    @State private var editMode: EditMode = .inactive
    @State private var stepSheet: StepSheet?

    private var routine: Routine? {
        for entry in timer.routines {
            if case .readable(let routine) = entry, routine.id == id { return routine }
        }
        return nil
    }

    private var steps: [RoutineStep] { routine?.steps ?? [] }

    var body: some View {
        List {
            Section {
                TextField(text: $name, prompt: Text(.routineName).foregroundStyle(Palette.secondaryText.color)) {
                    Text(.routineName)
                }
                    .foregroundStyle(Palette.primaryText.color)
                    .accessibilityIdentifier("routineNameField")
                    .onChange(of: name) { _, new in
                        if new.count > Routine.nameLimit {
                            name = String(new.prefix(Routine.nameLimit))
                        }
                    }
            } header: {
                SectionHeader(.routineName)
            }
            .listRowBackground(Palette.card.color)
            RoutineStepsSection(steps: steps, isEditing: editMode.isEditing) { sheet in
                stepSheet = sheet
            } move: { offsets, destination in
                timer.moveSteps(inRoutine: id, from: offsets, to: destination)
            } delete: { offsets in
                timer.deleteSteps(at: offsets, inRoutine: id)
            }
            if let routine {
                RoutineSummarySection(routine: routine, repeats: Binding(
                    get: { self.routine?.repeats ?? false },
                    set: { timer.setRepeats($0, forRoutine: id) }
                ))
            }
            Section {
                Button(role: .destructive) {
                    confirmingDelete = true
                } label: {
                    Text(.routineDelete)
                }
                .foregroundStyle(Palette.destructive.color)
            }
            .listRowBackground(Palette.card.color)
        }
        .environment(\.editMode, $editMode)
        .scrollContentBackground(.hidden)
        .background(Palette.backgroundTop.color)
        // Keeps the first header clear of the fade under an inline title, which failed the contrast audit.
        .contentMargins(.top, 24, for: .scrollContent)
        .navigationTitle(routine?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if !steps.isEmpty || editMode.isEditing {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        withAnimation {
                            editMode = editMode.isEditing ? .inactive : .active
                        }
                    } label: {
                        Text(editMode.isEditing ? .routineDoneEditing : .routineEdit)
                    }
                    .fontWeight(editMode.isEditing ? .semibold : .regular)
                    .accessibilityIdentifier("editStepsButton")
                }
            }
        }
        .onChange(of: steps.isEmpty) { _, empty in
            if empty {
                editMode = .inactive
            }
        }
        .onAppear {
            name = routine?.name ?? ""
        }
        // Going back saves the name. An empty name, a deleted routine, or a cycle that started meanwhile is refused
        // by `TimerStore`, so the last saved name stays.
        .onDisappear {
            timer.renameRoutine(id: id, to: name)
        }
        .sheet(item: $stepSheet) { sheet in
            switch sheet {
            case .new:
                StepEditorView { step in
                    timer.addStep(step, toRoutine: id)
                }
            case .edit(let index):
                if steps.indices.contains(index) {
                    StepEditorView(original: steps[index]) { step in
                        timer.updateStep(at: index, inRoutine: id, to: step)
                    } duplicate: { step in
                        if timer.updateStep(at: index, inRoutine: id, to: step) {
                            timer.duplicateStep(at: index, inRoutine: id)
                        }
                    } delete: {
                        timer.deleteSteps(at: IndexSet(integer: index), inRoutine: id)
                    }
                }
            }
        }
        .confirmationDialog(
            Text(.routineDeleteTitle(routine?.name ?? "")),
            isPresented: $confirmingDelete,
            titleVisibility: .visible
        ) {
            Button(role: .destructive) {
                if let index = timer.routines.firstIndex(where: { $0.id == id }) {
                    timer.deleteRoutine(at: index)
                }
                dismiss()
            } label: {
                Text(.routineDelete)
            }
        } message: {
            Text(.routineDeleteMessage)
        }
    }
}

private struct RoutineStepsSection: View {
    let steps: [RoutineStep]
    var isEditing = false
    let open: (StepSheet) -> Void
    var move: ((IndexSet, Int) -> Void)?
    let delete: (IndexSet) -> Void
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        Section {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                stepRow(step, at: index)
            }
            .onMove(perform: move)
            .onDelete(perform: delete)
            if !isEditing {
                Button {
                    open(.new)
                } label: {
                    Text(.routineAddStepRow)
                        .fontWeight(.semibold)
                }
                .foregroundStyle(Palette.focus.color)
                .accessibilityLabel(Text(.routineAddStep))
                .accessibilityIdentifier("addStepButton")
            }
        } header: {
            SectionHeader(.routineSteps)
        }
        .listRowBackground(Palette.card.color)
    }

    /// A step's name, then its timing when it has a name, and its length. A step saved out of range shows why it
    /// can't run instead of a length.
    private func stepRow(_ step: RoutineStep, at index: Int) -> some View {
        Button {
            open(.edit(index))
        } label: {
            let layout = textSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline))
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(step.title)
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.primaryText.color)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    if step.title != step.timeSummary {
                        Text(step.timeSummary)
                            .font(.footnote)
                            .foregroundStyle(Palette.secondaryText.color)
                    }
                }
                if !textSize.isAccessibilitySize {
                    Spacer(minLength: 12)
                }
                if let length = step.lengthSeconds {
                    Text(RoutineStep.shortDuration(length))
                        .font(.subheadline)
                        .foregroundStyle(Palette.secondaryText.color)
                } else {
                    Text(.routineCantRun)
                        .font(.subheadline)
                        .foregroundStyle(Palette.focusComplete.color)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("stepRow")
    }
}

private struct RoutineSummarySection: View {
    let routine: Routine
    @Binding var repeats: Bool
    @Environment(\.dynamicTypeSize) private var textSize

    var body: some View {
        if !routine.steps.isEmpty {
            Section {
                let totalLayout = textSize.isAccessibilitySize
                    ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                    : AnyLayout(HStackLayout())
                totalLayout {
                    Text(.routineTotal)
                    if !textSize.isAccessibilitySize {
                        Spacer()
                    }
                    Text(routine.totalSeconds.map(RoutineStep.shortDuration) ?? String(localized: .routineNoValue))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .fontWeight(.semibold)
                .foregroundStyle(Palette.primaryText.color)
                .accessibilityElement(children: .combine)
                .accessibilityIdentifier("routineTotal")
                Group {
                    if textSize.isAccessibilitySize {
                        VStack(alignment: .leading, spacing: 8) {
                            repeatLabel.accessibilityHidden(true)
                            Toggle(isOn: $repeats) { Text(.routineRepeatLabel) }
                                .labelsHidden()
                                .accessibilityHint(Text(.routineRepeatHint))
                        }
                    } else {
                        Toggle(isOn: $repeats) { repeatLabel }
                    }
                }
                .tint(Palette.focus.color)
                .accessibilityIdentifier("repeatRoutine")
            }
            .listRowBackground(Palette.card.color)
        }
    }

    private var repeatLabel: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(.routineRepeatLabel)
                .foregroundStyle(Palette.primaryText.color)
            Text(.routineRepeatHint)
                .font(.subheadline)
                .foregroundStyle(Palette.secondaryText.color)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// A Settings page other than a routine's.
private enum SettingsPage: Hashable {
    case cues
    case help
    case about
}

/// Which step editor the routine editor shows.
private enum StepSheet: Identifiable {
    case new
    case edit(Int)

    var id: Int {
        switch self {
        case .new: -1
        case .edit(let index): index
        }
    }
}

/// A new routine stays in this draft until Save (screen 19).
private struct NewRoutineView: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var textSize
    @State private var draft = Routine(id: UUID(), name: "", steps: [])
    @State private var stepSheet: StepSheet?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(text: $draft.name, prompt: Text(.routineNamePlaceholder).foregroundStyle(Palette.secondaryText.color)) {
                        Text(.routineName)
                    }
                        .foregroundStyle(Palette.primaryText.color)
                        .accessibilityIdentifier("newRoutineNameField")
                        .onChange(of: draft.name) { _, new in
                            if new.count > Routine.nameLimit {
                                draft.name = String(new.prefix(Routine.nameLimit))
                            }
                        }
                } header: {
                    SectionHeader(.routineName)
                }
                .listRowBackground(Palette.card.color)
                RoutineStepsSection(steps: draft.steps) { sheet in
                    stepSheet = sheet
                } delete: { offsets in
                    removeSteps(at: offsets)
                }
                RoutineSummarySection(routine: draft, repeats: $draft.repeats)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .safeAreaInset(edge: .top, spacing: 0) {
                if textSize.isAccessibilitySize {
                    Text(.routineNewTitle)
                        .font(.title2.weight(.semibold))
                        .foregroundStyle(Palette.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)
                        .background(Palette.backgroundTop.color)
                }
            }
            .contentMargins(.top, 24, for: .scrollContent)
            .navigationTitle(textSize.isAccessibilitySize ? Text(verbatim: "") : Text(.routineNewTitle))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Text(.commonCancel)
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button {
                        if timer.createRoutine(named: draft.name, steps: draft.steps, repeats: draft.repeats) != nil {
                            dismiss()
                        }
                    } label: {
                        Text(.commonSave)
                    }
                    .disabled(Routine.validatedName(draft.name) == nil)
                }
            }
            .sheet(item: $stepSheet) { sheet in
                switch sheet {
                case .new:
                    StepEditorView { step in
                        draft.steps.append(step)
                    }
                case .edit(let index):
                    StepEditorView(original: draft.steps[index]) { step in
                        draft.steps[index] = step
                    } duplicate: { step in
                        draft.steps[index] = step
                        draft.steps.insert(step, at: index + 1)
                    } delete: {
                        removeSteps(at: IndexSet(integer: index))
                    }
                }
            }
        }
        .tint(Palette.focus.color)
    }

    /// Like `TimerStore.deleteSteps`: a draft left with no steps turns Repeat off.
    private func removeSteps(at offsets: IndexSet) {
        draft.steps.remove(atOffsets: offsets)
        if draft.steps.isEmpty { draft.repeats = false }
    }
}

/// A list section header in the app's secondary text colour: the system grey falls below the contrast the audit
/// requires on the cream background.
struct SectionHeader: View {
    let title: LocalizedStringResource

    init(_ title: LocalizedStringResource) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .foregroundStyle(Palette.secondaryText.color)
    }
}
