import SwiftUI

/// Settings, authoring only: the routine list (screens 17 and 18), a page to name a new routine (19), and the routine
/// editor (4, 21, 23, 27, from I56), whose steps open in `StepEditorView`. A damaged routine can only be removed (22).
/// Help and About (28, 29, from I55) follow the routines. Choosing a routine arrives with I40. Every change goes through `TimerStore`, which refuses
/// it outside idle and completed.
struct SettingsView: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @State private var creating = false
    /// The damaged entry the user asked to remove, by position, while its confirmation is shown.
    @State private var damagedToRemove: Int?

    var body: some View {
        NavigationStack {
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
                // Help and About (I55), each a page inside Settings.
                Section {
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
            NavigationLink(value: routine.id) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(routine.name)
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.primaryText.color)
                    Text(Self.summary(of: routine))
                        .font(.footnote)
                        .foregroundStyle(Palette.secondaryText.color)
                }
            }
        case .damaged:
            // Never opened as a blank routine: tapping asks to remove it, and its data is kept until then.
            Button {
                damagedToRemove = index
            } label: {
                HStack {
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
            Section {
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    stepRow(step, at: index)
                }
                .onMove { offsets, destination in
                    timer.moveSteps(inRoutine: id, from: offsets, to: destination)
                }
                .onDelete { offsets in
                    timer.deleteSteps(at: offsets, inRoutine: id)
                }
                if !editMode.isEditing {
                    Button {
                        stepSheet = .new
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
            if !steps.isEmpty {
                Section {
                    HStack {
                        Text(.routineTotal)
                        Spacer()
                        Text(routine?.totalSeconds.map(RoutineStep.shortDuration) ?? String(localized: .routineNoValue))
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.primaryText.color)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("routineTotal")
                }
                .listRowBackground(Palette.card.color)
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
                StepEditorView(routineID: id, index: nil, original: nil)
            case .edit(let index):
                StepEditorView(routineID: id, index: index, original: steps.indices.contains(index) ? steps[index] : nil)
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

    /// A step's name, then its timing when it has a name, and its length. A step saved out of range shows why it
    /// can't run instead of a length.
    private func stepRow(_ step: RoutineStep, at index: Int) -> some View {
        Button {
            stepSheet = .edit(index)
        } label: {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(step.title)
                        .fontWeight(.semibold)
                        .foregroundStyle(Palette.primaryText.color)
                        .multilineTextAlignment(.leading)
                    if step.title != step.timeSummary {
                        Text(step.timeSummary)
                            .font(.footnote)
                            .foregroundStyle(Palette.secondaryText.color)
                    }
                }
                Spacer(minLength: 12)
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

/// A Settings page other than a routine's.
private enum SettingsPage: Hashable {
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

/// Naming a new routine (screen 19). Save stays unavailable until the name has text other than spaces.
private struct NewRoutineView: View {
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @FocusState private var nameFocused: Bool

    var body: some View {
        NavigationStack {
            List {
                Section {
                    TextField(text: $name, prompt: Text(.routineNamePlaceholder).foregroundStyle(Palette.secondaryText.color)) {
                        Text(.routineName)
                    }
                        .foregroundStyle(Palette.primaryText.color)
                        .focused($nameFocused)
                        .accessibilityIdentifier("newRoutineNameField")
                        .onChange(of: name) { _, new in
                            if new.count > Routine.nameLimit {
                                name = String(new.prefix(Routine.nameLimit))
                            }
                        }
                } header: {
                    SectionHeader(.routineName)
                }
                .listRowBackground(Palette.card.color)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .contentMargins(.top, 24, for: .scrollContent)
            .navigationTitle(Text(.routineNewTitle))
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
                        timer.createRoutine(named: name)
                        dismiss()
                    } label: {
                        Text(.commonSave)
                    }
                    .disabled(Routine.validatedName(name) == nil)
                }
            }
            .onAppear {
                nameFocused = true
            }
        }
        .tint(Palette.focus.color)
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
