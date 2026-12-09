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
                            Text("New Break routine")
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
                            Text("+  New Break routine")
                                .fontWeight(.semibold)
                        }
                        .foregroundStyle(Palette.focus.color)
                        .accessibilityLabel("New Break routine")
                        .accessibilityIdentifier("newRoutineButton")
                    }
                } header: {
                    SectionHeader("Routines")
                }
                .listRowBackground(Palette.card.color)
                // Help and About (I55), each a page inside Settings.
                Section {
                    NavigationLink(value: SettingsPage.help) {
                        Text("Help")
                            .foregroundStyle(Palette.primaryText.color)
                    }
                    .accessibilityIdentifier("helpRow")
                    NavigationLink(value: SettingsPage.about) {
                        Text("About")
                            .foregroundStyle(Palette.primaryText.color)
                    }
                    .accessibilityIdentifier("aboutRow")
                }
                .listRowBackground(Palette.card.color)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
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
                damagedTitle,
                isPresented: Binding(get: { damagedToRemove != nil }, set: { if !$0 { damagedToRemove = nil } }),
                titleVisibility: .visible,
                presenting: damagedToRemove
            ) { index in
                Button("Remove routine", role: .destructive) {
                    timer.deleteRoutine(at: index)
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
                        Text(entry.name ?? "Routine")
                            .fontWeight(.semibold)
                            .foregroundStyle(Palette.secondaryText.color)
                        Text("Can't be read")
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
            .accessibilityHint("Asks to remove it")
        }
    }

    private var damagedTitle: String {
        let name = damagedToRemove.flatMap { timer.routines.indices.contains($0) ? timer.routines[$0].name : nil }
        return "\u{201C}\(name ?? "This routine")\u{201D} can't be read, so it can't be opened. Remove it?"
    }

    /// "No steps yet" until a routine has steps (I56), then its steps and length.
    static func summary(of routine: Routine) -> String {
        guard !routine.steps.isEmpty else { return "No steps yet" }
        let count = routine.steps.count == 1 ? "1 step" : "\(routine.steps.count) steps"
        return routine.totalSeconds.map { "\(count) · \(RoutineStep.shortDuration($0))" } ?? count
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
                TextField("Name", text: $name, prompt: Text("Name").foregroundStyle(Palette.secondaryText.color))
                    .foregroundStyle(Palette.primaryText.color)
                    .accessibilityIdentifier("routineNameField")
                    .onChange(of: name) { _, new in
                        if new.count > Routine.nameLimit {
                            name = String(new.prefix(Routine.nameLimit))
                        }
                    }
            } header: {
                SectionHeader("Name")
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
                        Text("+  Add step")
                            .fontWeight(.semibold)
                    }
                    .foregroundStyle(Palette.focus.color)
                    .accessibilityLabel("Add step")
                    .accessibilityIdentifier("addStepButton")
                }
            } header: {
                SectionHeader("Steps")
            }
            .listRowBackground(Palette.card.color)
            if !steps.isEmpty {
                Section {
                    HStack {
                        Text("Total")
                        Spacer()
                        Text(routine?.totalSeconds.map(RoutineStep.shortDuration) ?? "\u{2014}")
                    }
                    .fontWeight(.semibold)
                    .foregroundStyle(Palette.primaryText.color)
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("routineTotal")
                }
                .listRowBackground(Palette.card.color)
            }
            Section {
                Button("Delete Break routine", role: .destructive) {
                    confirmingDelete = true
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
                    Button(editMode.isEditing ? "Done" : "Edit") {
                        withAnimation {
                            editMode = editMode.isEditing ? .inactive : .active
                        }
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
            "Delete \u{201C}\(routine?.name ?? "")\u{201D}?",
            isPresented: $confirmingDelete,
            titleVisibility: .visible
        ) {
            Button("Delete Break routine", role: .destructive) {
                if let index = timer.routines.firstIndex(where: { $0.id == id }) {
                    timer.deleteRoutine(at: index)
                }
                dismiss()
            }
        } message: {
            Text("This can't be undone.")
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
                    Text("Can't run")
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
                    TextField("Name", text: $name, prompt: Text("Desk stretches").foregroundStyle(Palette.secondaryText.color))
                        .foregroundStyle(Palette.primaryText.color)
                        .focused($nameFocused)
                        .accessibilityIdentifier("newRoutineNameField")
                        .onChange(of: name) { _, new in
                            if new.count > Routine.nameLimit {
                                name = String(new.prefix(Routine.nameLimit))
                            }
                        }
                } header: {
                    SectionHeader("Name")
                }
                .listRowBackground(Palette.card.color)
            }
            .scrollContentBackground(.hidden)
            .background(Palette.backgroundTop.color)
            .contentMargins(.top, 24, for: .scrollContent)
            .navigationTitle("New Break routine")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        timer.createRoutine(named: name)
                        dismiss()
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
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .foregroundStyle(Palette.secondaryText.color)
    }
}
