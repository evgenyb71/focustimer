import SwiftUI

/// Settings for I38, authoring only: the routine list (screens 17 and 18), a page to name a new routine (19), and a
/// page to rename or delete one (20, 21). A damaged routine can only be removed (22). Choosing a routine arrives
/// with I40, steps with I56, and Help and About with I55. Every change goes through `TimerStore`, which refuses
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

/// A routine's page in I38: its name, saved when the user goes back, and Delete. I56 grows it into the editor.
private struct RoutinePage: View {
    let id: UUID
    @EnvironmentObject private var timer: TimerStore
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var confirmingDelete = false

    private var routine: Routine? {
        for entry in timer.routines {
            if case .readable(let routine) = entry, routine.id == id { return routine }
        }
        return nil
    }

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
                Button("Delete Break routine", role: .destructive) {
                    confirmingDelete = true
                }
                .foregroundStyle(Palette.destructive.color)
            }
            .listRowBackground(Palette.card.color)
        }
        .scrollContentBackground(.hidden)
        .background(Palette.backgroundTop.color)
        // Keeps the first header clear of the fade under an inline title, which failed the contrast audit.
        .contentMargins(.top, 24, for: .scrollContent)
        .navigationTitle(routine?.name ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            name = routine?.name ?? ""
        }
        // Going back saves the name. An empty name, a deleted routine, or a cycle that started meanwhile is refused
        // by `TimerStore`, so the last saved name stays.
        .onDisappear {
            timer.renameRoutine(id: id, to: name)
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
private struct SectionHeader: View {
    let title: String

    init(_ title: String) {
        self.title = title
    }

    var body: some View {
        Text(title)
            .foregroundStyle(Palette.secondaryText.color)
    }
}
