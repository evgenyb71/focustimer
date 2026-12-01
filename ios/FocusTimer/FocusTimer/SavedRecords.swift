import Foundation

/// The timer's saved records, `config` and `state`, and the `schemaVersion` that describes their format.
/// Owns the keys, the migrations, decoding, and saving. What the loaded data means (repairs, the launch
/// reset, alerts) stays with `TimerStore`.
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

    /// Version of the saved `config` and `state` format. Records saved before versioning are version 0.
    nonisolated static let currentSchemaVersion = 3

    static let configurationKey = "config"
    static let stateKey = "state"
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
