import Foundation

/// The saved records, `config`, `state`, `routines`, and `cues`, and the `schemaVersion` that describes their format.
/// Owns the keys, the migrations, decoding, and saving. What the loaded data means (repairs, the launch
/// reset, alerts, a routine choice that no longer exists) stays with `TimerStore`.
@MainActor
struct SavedRecords {
    /// One saved record as launch found it.
    enum Record<Value> {
        case missing
        /// Saved, but it cannot be decoded.
        case unreadable
        case valid(Value)

        var value: Value? {
            if case .valid(let value) = self { value } else { nil }
        }

        var isUnreadable: Bool {
            if case .unreadable = self { true } else { false }
        }
    }

    enum LoadResult {
        /// The records were brought up to the current version and decoded once each.
        case loaded(configuration: Record<TimerStore.Configuration>, state: Record<TimerStore.TimerState>)
        /// The saved version is newer or unreadable. Nothing was read or written; the first save replaces
        /// both records and the version.
        case unsupportedVersion
    }

    /// Version of the saved records' format. Records saved before versioning are version 0.
    nonisolated static let currentSchemaVersion = 6

    static let configurationKey = "config"
    static let stateKey = "state"
    static let routinesKey = "routines"
    static let cuesKey = "cues"
    static let schemaVersionKey = "schemaVersion"

    /// Steps that update saved records by one version, in order: the step at index n migrates version n to n + 1.
    private static let migrations: [@MainActor (any KeyValueStore) -> Void] = [
        // 0 → 1: unversioned records already have the version 1 format; only the version is added.
        { _ in },
        // 1 → 2: an active cycle gets a cycle ID and keeps its timer. Alerts scheduled before the
        // upgrade carry no ID, so their action is ignored. An unreadable state is left for recovery.
        { store in
            guard let data = store.data(forKey: stateKey),
                  var state = try? JSONDecoder().decode(TimerStore.TimerState.self, from: data),
                  state.phase != .idle, state.cycleID == nil else { return }
            state.cycleID = UUID()
            if let data = try? JSONEncoder().encode(state) {
                store.setData(data, forKey: stateKey)
            }
        },
        // 2 → 3: adds the `completed` phase. No record changes; the new version makes builds that predate it
        // treat such data as a newer version instead of failing to decode the state.
        { _ in },
        // 3 → 4: adds the `routines` record and the optional routine IDs in `config` and `state`; a missing ID
        // is Plain Break and a missing record means no routines, so no record changes. The new version keeps
        // older builds from saving over a routine choice they would drop.
        { _ in },
        // 4 → 5: missing repeats means off. Existing Breaks have no active routine.
        // Decode defaults in place so even damaged entries retain their original bytes.
        { _ in },
        // 5 → 6: adds the `cues` record. A missing record means the default cue choices, so no record changes.
        { _ in },
    ]

    private let store: any KeyValueStore
    /// True after loading found a newer or unreadable version, until the first save claims the records.
    private(set) var claimsVersionOnNextSave = false

    init(store: any KeyValueStore) {
        self.store = store
    }

    /// Brings the saved records up to the current version, saving the new version, then decodes each once.
    /// A newer or unreadable version is left untouched.
    mutating func load() -> LoadResult {
        guard Self.migrate(store) else {
            claimsVersionOnNextSave = true
            return .unsupportedVersion
        }
        return .loaded(
            configuration: Self.read(TimerStore.Configuration.self, key: Self.configurationKey, from: store),
            state: Self.read(TimerStore.TimerState.self, key: Self.stateKey, from: store)
        )
    }

    /// The routines record, read entry by entry: an entry this version cannot decode becomes `.damaged` and
    /// leaves the others readable. Unreadable only if the record is not a list. Call after `load()` returned
    /// `.loaded`; nothing is written.
    func loadRoutines() -> Record<[SavedRoutine]> {
        guard let data = store.data(forKey: Self.routinesKey) else { return .missing }
        guard let entries = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) as? [Any] else {
            return .unreadable
        }
        return .valid(entries.map(Self.decodeRoutine))
    }

    /// Saves the routines, keeping each damaged entry's JSON as it was found.
    mutating func saveRoutines(_ routines: [SavedRoutine], configuration: TimerStore.Configuration, state: TimerStore.TimerState) {
        claimUnsupportedVersion(configuration: configuration, state: state)
        let entries: [Any] = routines.compactMap { entry in
            let data: Data? = switch entry {
            case .readable(let routine): try? JSONEncoder().encode(routine)
            case .damaged(_, let raw): raw
            }
            return data.flatMap { try? JSONSerialization.jsonObject(with: $0, options: [.fragmentsAllowed]) }
        }
        if let data = try? JSONSerialization.data(withJSONObject: entries) {
            store.setData(data, forKey: Self.routinesKey)
        }
    }

    /// The cue choices. This record stands apart from the others (I69): it is read whatever the saved version is,
    /// and one that is missing or cannot be read gives the defaults without a notice.
    func loadCues() -> CueChoices {
        Self.read(CueChoices.self, key: Self.cuesKey, from: store).value ?? CueChoices()
    }

    /// Saves only the cue choices. It never claims an unsupported version, so it cannot save timer data.
    /// It replaces the whole record, also one from a newer version, so this record keeps its five fields: a later
    /// setting gets its own record, which an older build then leaves alone (PR #42 review).
    func saveCues(_ choices: CueChoices) {
        write(choices, key: Self.cuesKey)
    }

    private struct RoutineIdentity: Decodable {
        var id: UUID
    }

    private static func decodeRoutine(_ entry: Any) -> SavedRoutine {
        guard let raw = try? JSONSerialization.data(withJSONObject: entry, options: [.fragmentsAllowed]) else {
            return .damaged(id: nil, raw: Data("null".utf8))
        }
        if let routine = try? JSONDecoder().decode(Routine.self, from: raw) {
            return .readable(routine)
        }
        return .damaged(id: (try? JSONDecoder().decode(RoutineIdentity.self, from: raw))?.id, raw: raw)
    }

    /// Save only the choice. The durations on screen can contain edits that have not been started or confirmed.
    mutating func saveChoice(_ choice: RoutineChoice, state: TimerStore.TimerState) {
        var saved = TimerStore.Configuration()
        if !claimsVersionOnNextSave {
            saved = Self.read(TimerStore.Configuration.self, key: Self.configurationKey, from: store).value ?? saved
        }
        saved.routineChoice = choice
        save(.configuration, configuration: saved, state: state)
    }

    /// Which record a save is for.
    enum Kind {
        case configuration
        case state
    }

    /// Saves one record. Both current values are passed because the first save after an unsupported version
    /// replaces both records and the version before saving the one asked for.
    mutating func save(_ kind: Kind, configuration: TimerStore.Configuration, state: TimerStore.TimerState) {
        claimUnsupportedVersion(configuration: configuration, state: state)
        switch kind {
        case .configuration: write(configuration, key: Self.configurationKey)
        case .state: write(state, key: Self.stateKey)
        }
    }

    /// On the first save after loading ignored an unsupported version, replaces both records and writes the
    /// current version, so the next launch reads what this app saved.
    private mutating func claimUnsupportedVersion(configuration: TimerStore.Configuration, state: TimerStore.TimerState) {
        guard claimsVersionOnNextSave else { return }
        claimsVersionOnNextSave = false
        write(configuration, key: Self.configurationKey)
        write(state, key: Self.stateKey)
        write(Self.currentSchemaVersion, key: Self.schemaVersionKey)
    }

    private func write<T: Encodable>(_ value: T, key: String) {
        if let data = try? JSONEncoder().encode(value) {
            store.setData(data, forKey: key)
        }
    }

    /// Returns false, writing nothing, when the saved version is newer or unreadable.
    private static func migrate(_ store: any KeyValueStore) -> Bool {
        let savedVersion: Int?
        if let data = store.data(forKey: schemaVersionKey) {
            savedVersion = try? JSONDecoder().decode(Int.self, from: data)
        } else {
            savedVersion = 0
        }
        guard let savedVersion, (0...currentSchemaVersion).contains(savedVersion) else { return false }
        guard savedVersion < currentSchemaVersion else { return true }

        assert(migrations.count == currentSchemaVersion)
        for migrate in migrations[savedVersion...] {
            migrate(store)
        }
        if let data = try? JSONEncoder().encode(currentSchemaVersion) {
            store.setData(data, forKey: schemaVersionKey)
        }
        return true
    }

    private static func read<T: Decodable>(_ type: T.Type, key: String, from store: any KeyValueStore) -> Record<T> {
        guard let data = store.data(forKey: key) else { return .missing }
        guard let value = try? JSONDecoder().decode(type, from: data) else { return .unreadable }
        return .valid(value)
    }
}
