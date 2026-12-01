import Foundation
import Testing
@testable import FocusTimer

@MainActor
struct SavedRecordsTests {
    let store = InMemoryStore()

    let configuration = TimerStore.Configuration(durationASeconds: 25 * 60, durationBSeconds: 5 * 60)
    let garbage = Data("not json".utf8)

    func encoded<T: Encodable>(_ value: T) -> Data {
        (try? JSONEncoder().encode(value)) ?? Data()
    }

    func seed(config: Data? = nil, state: Data? = nil, version: Data?) {
        if let config { store.setData(config, forKey: "config") }
        if let state { store.setData(state, forKey: "state") }
        if let version { store.setData(version, forKey: "schemaVersion") }
    }

    var currentVersion: Data { encoded(SavedRecords.currentSchemaVersion) }

    var runningFocus: TimerStore.TimerState {
        TimerStore.TimerState(
            phase: .runningA,
            endTimestamp: Date(timeIntervalSinceReferenceDate: 1_000_000),
            paused: false,
            remainingSeconds: nil,
            cycleID: UUID()
        )
    }

    /// Loads, returning the result and the keys written while loading.
    func load(_ records: inout SavedRecords) -> (SavedRecords.LoadResult, [String]) {
        let mark = store.writtenKeys.count
        let result = records.load()
        return (result, Array(store.writtenKeys.dropFirst(mark)))
    }

    func loaded(_ result: SavedRecords.LoadResult)
        -> (SavedRecords.Record<TimerStore.Configuration>, SavedRecords.Record<TimerStore.TimerState>)? {
        if case .loaded(let configuration, let state) = result { (configuration, state) } else { nil }
    }

    // MARK: Loading

    @Test func validRecordsLoadAsValidWithoutWrites() throws {
        let state = runningFocus
        seed(config: encoded(configuration), state: encoded(state), version: currentVersion)
        var records = SavedRecords(store: store)

        let (result, writes) = load(&records)

        let (configurationRecord, stateRecord) = try #require(loaded(result))
        #expect(configurationRecord.value == configuration)
        #expect(stateRecord.value == state)
        #expect(writes.isEmpty)
        #expect(!records.claimsVersionOnNextSave)
    }

    @Test func missingRecordsLoadAsMissing() throws {
        seed(version: currentVersion)
        var records = SavedRecords(store: store)

        let (configurationRecord, stateRecord) = try #require(loaded(records.load()))

        guard case .missing = configurationRecord, case .missing = stateRecord else {
            Issue.record("expected both records missing")
            return
        }
    }

    @Test func undecodableRecordsLoadAsUnreadable() throws {
        seed(config: garbage, state: garbage, version: currentVersion)
        var records = SavedRecords(store: store)

        let (configurationRecord, stateRecord) = try #require(loaded(records.load()))

        #expect(configurationRecord.isUnreadable)
        #expect(stateRecord.isUnreadable)
        #expect(configurationRecord.value == nil)
    }

    @Test func oneUnreadableRecordLeavesTheOtherValid() throws {
        seed(config: encoded(configuration), state: garbage, version: currentVersion)
        var records = SavedRecords(store: store)

        let (configurationRecord, stateRecord) = try #require(loaded(records.load()))

        #expect(configurationRecord.value == configuration)
        #expect(stateRecord.isUnreadable)
    }

    // MARK: Versions

    @Test(arguments: [nil, 1, 2])
    func olderVersionMigratesAndSavesTheCurrentVersion(_ version: Int?) throws {
        let state = runningFocus
        seed(config: encoded(configuration), state: encoded(state), version: version.map { encoded($0) })
        var records = SavedRecords(store: store)

        let (result, writes) = load(&records)

        let (configurationRecord, stateRecord) = try #require(loaded(result))
        #expect(configurationRecord.value == configuration)
        #expect(stateRecord.value == state)
        #expect(writes.last == "schemaVersion")
        #expect(store.values["schemaVersion"] == currentVersion)
    }

    @Test func versionOneGivesAnActiveCycleAnID() throws {
        var state = runningFocus
        state.cycleID = nil
        seed(state: encoded(state), version: encoded(1))
        var records = SavedRecords(store: store)

        let (_, stateRecord) = try #require(loaded(records.load()))

        let migrated = try #require(stateRecord.value)
        #expect(migrated.cycleID != nil)
        #expect(migrated.phase == .runningA)
        #expect(migrated.endTimestamp == state.endTimestamp)
    }

    @Test(arguments: [SavedRecords.currentSchemaVersion + 1, -1])
    func unsupportedVersionReadsAndWritesNothing(_ version: Int) {
        seed(config: encoded(configuration), state: encoded(runningFocus), version: encoded(version))
        let saved = store.values
        var records = SavedRecords(store: store)

        let (result, writes) = load(&records)

        guard case .unsupportedVersion = result else {
            Issue.record("expected an unsupported version")
            return
        }
        #expect(writes.isEmpty)
        #expect(store.values == saved)
        #expect(records.claimsVersionOnNextSave)
    }

    @Test func unreadableVersionIsUnsupported() {
        seed(config: encoded(configuration), version: garbage)
        var records = SavedRecords(store: store)

        guard case .unsupportedVersion = records.load() else {
            Issue.record("expected an unsupported version")
            return
        }
    }

    // MARK: Saving

    @Test func saveWritesOnlyTheRecordAskedFor() {
        seed(version: currentVersion)
        var records = SavedRecords(store: store)
        _ = records.load()
        let mark = store.writtenKeys.count

        records.save(.state, configuration: configuration, state: runningFocus)
        records.save(.configuration, configuration: configuration, state: runningFocus)

        #expect(Array(store.writtenKeys.dropFirst(mark)) == ["state", "config"])
        // JSON key order is not fixed, so compare decoded values rather than bytes.
        #expect(store.values["config"].flatMap { try? JSONDecoder().decode(TimerStore.Configuration.self, from: $0) } == configuration)
    }

    @Test(arguments: [SavedRecords.Kind.configuration, .state])
    func firstSaveAfterUnsupportedVersionReplacesBothRecordsAndTheVersion(_ kind: SavedRecords.Kind) throws {
        seed(config: garbage, state: garbage, version: encoded(SavedRecords.currentSchemaVersion + 1))
        var records = SavedRecords(store: store)
        _ = records.load()
        let state = runningFocus
        let mark = store.writtenKeys.count

        records.save(kind, configuration: configuration, state: state)

        let expectedLast = kind == .configuration ? "config" : "state"
        #expect(Array(store.writtenKeys.dropFirst(mark)) == ["config", "state", "schemaVersion", expectedLast])
        #expect(store.values["schemaVersion"] == currentVersion)
        #expect(!records.claimsVersionOnNextSave)

        var reloaded = SavedRecords(store: store)
        let (configurationRecord, stateRecord) = try #require(loaded(reloaded.load()))
        #expect(configurationRecord.value == configuration)
        #expect(stateRecord.value == state)
    }

    @Test func laterSavesAfterTheClaimWriteOneRecord() {
        seed(version: encoded(SavedRecords.currentSchemaVersion + 1))
        var records = SavedRecords(store: store)
        _ = records.load()
        records.save(.state, configuration: configuration, state: runningFocus)
        let mark = store.writtenKeys.count

        records.save(.state, configuration: configuration, state: TimerStore.TimerState())

        #expect(Array(store.writtenKeys.dropFirst(mark)) == ["state"])
    }
}
