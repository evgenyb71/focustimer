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

    @Test(arguments: [nil, 1, 2, 3])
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

    // MARK: Routines

    func loadedRoutines() -> SavedRecords.Record<[SavedRoutine]> {
        var records = SavedRecords(store: store)
        _ = records.load()
        return records.loadRoutines()
    }

    @Test func missingRoutinesRecordIsMissing() {
        seed(version: currentVersion)
        guard case .missing = loadedRoutines() else {
            Issue.record("expected the routines record missing")
            return
        }
    }

    @Test func routinesRoundTrip() throws {
        seed(version: currentVersion)
        var records = SavedRecords(store: store)
        _ = records.load()
        let routines: [SavedRoutine] = [.readable(RoutineExamples.deskStretches), .readable(Routine(id: UUID(), name: "Empty", steps: []))]

        records.saveRoutines(routines, configuration: configuration, state: TimerStore.TimerState())

        #expect(try #require(SavedRecords(store: store).loadRoutines().value) == routines)
    }

    @Test func aDamagedRoutineLeavesTheOthersReadable() throws {
        let damagedID = UUID()
        let good = String(decoding: encoded(RoutineExamples.deskStretches), as: UTF8.self)
        let json = "[\(good), {\"id\": \"\(damagedID.uuidString)\", \"name\": \"Broken\", \"steps\": [{\"kind\": \"video\"}]}, 42]"
        seed(version: currentVersion)
        store.setData(Data(json.utf8), forKey: "routines")
        let mark = store.writtenKeys.count

        let routines = try #require(loadedRoutines().value)

        #expect(routines.count == 3)
        #expect(routines[0] == .readable(RoutineExamples.deskStretches))
        #expect(routines[1].id == damagedID)
        guard case .damaged = routines[1], case .damaged(nil, _) = routines[2] else {
            Issue.record("expected two damaged entries")
            return
        }
        #expect(Array(store.writtenKeys.dropFirst(mark)).isEmpty)
    }

    @Test func savingKeepsDamagedEntriesAsFound() throws {
        let damagedID = UUID()
        let json = "[{\"id\": \"\(damagedID.uuidString)\", \"name\": \"Broken\"}]"
        seed(version: currentVersion)
        store.setData(Data(json.utf8), forKey: "routines")
        var records = SavedRecords(store: store)
        _ = records.load()
        let loaded = try #require(records.loadRoutines().value)

        records.saveRoutines(loaded + [.readable(RoutineExamples.deskStretches)], configuration: configuration, state: TimerStore.TimerState())

        let reloaded = try #require(SavedRecords(store: store).loadRoutines().value)
        #expect(reloaded.count == 2)
        #expect(reloaded[0].id == damagedID)
        guard case .damaged = reloaded[0] else {
            Issue.record("expected the damaged entry kept")
            return
        }
        #expect(reloaded[1] == .readable(RoutineExamples.deskStretches))
    }

    @Test func aRoutinesRecordThatIsNotAListIsUnreadable() {
        seed(version: currentVersion)
        store.setData(Data("{\"id\": 1}".utf8), forKey: "routines")
        #expect(loadedRoutines().isUnreadable)
        store.setData(garbage, forKey: "routines")
        #expect(loadedRoutines().isUnreadable)
    }

    @Test func versionThreeRecordsLoadWithPlainBreakAndNoWritesButTheVersion() throws {
        seed(config: encoded(configuration), state: encoded(runningFocus), version: encoded(3))
        let savedConfig = store.values["config"]
        let savedState = store.values["state"]
        var records = SavedRecords(store: store)

        let (result, writes) = load(&records)

        let (configurationRecord, stateRecord) = try #require(loaded(result))
        #expect(configurationRecord.value?.routineChoice == .plain)
        #expect(stateRecord.value?.namedChoice == .plain)
        #expect(writes == ["schemaVersion"])
        #expect(store.values["config"] == savedConfig)
        #expect(store.values["state"] == savedState)
    }

    @Test func plainBreakIsSavedWithoutARoutineID() {
        seed(version: currentVersion)
        var records = SavedRecords(store: store)
        _ = records.load()

        records.save(.configuration, configuration: configuration, state: runningFocus)
        records.save(.state, configuration: configuration, state: runningFocus)

        let config = String(decoding: store.values["config"] ?? Data(), as: UTF8.self)
        let state = String(decoding: store.values["state"] ?? Data(), as: UTF8.self)
        #expect(!config.contains("breakRoutineID"))
        #expect(!state.contains("namedRoutineID"))
    }

    @Test func routineChoiceAndNamedRoutineRoundTrip() throws {
        seed(version: currentVersion)
        var records = SavedRecords(store: store)
        _ = records.load()
        var chosen = configuration
        chosen.routineChoice = .routine(RoutineExamples.deskStretches.id)
        var state = runningFocus
        state.namedRoutineID = RoutineExamples.deskStretches.id

        records.save(.configuration, configuration: chosen, state: state)
        records.save(.state, configuration: chosen, state: state)

        var reloaded = SavedRecords(store: store)
        let (configurationRecord, stateRecord) = try #require(loaded(reloaded.load()))
        #expect(configurationRecord.value == chosen)
        #expect(stateRecord.value?.namedChoice == .routine(RoutineExamples.deskStretches.id))
    }
}
