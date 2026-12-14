import Foundation

/// A named, ordered list of steps for a Guided Break. Its time comes only from its steps' segments.
nonisolated struct Routine: Codable, Equatable, Identifiable {
    /// The longest name, in characters as users see them (I38).
    static let nameLimit = 50

    var id: UUID
    var name: String
    var steps: [RoutineStep]
    var repeats = false

    /// A name as it will be saved: trimmed, or nil when empty or longer than `nameLimit`.
    static func validatedName(_ text: String) -> String? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.count <= nameLimit else { return nil }
        return trimmed
    }

    /// A step's segment with the position of its step in the routine.
    struct Segment: Equatable {
        var stepIndex: Int
        var segment: RoutineStep.Segment
    }

    var segments: [Segment] {
        steps.enumerated().flatMap { index, step in
            step.segments.map { Segment(stepIndex: index, segment: $0) }
        }
    }

    /// The routine's length, always worked out from its steps and never saved; nil if a step is invalid.
    /// Each step's own length comes from its segments, so the routine needs no flattened list.
    var totalSeconds: Int? {
        var total = 0
        for step in steps {
            guard let length = step.lengthSeconds else { return nil }
            total += length
        }
        return total
    }

    /// Why a routine cannot run.
    enum Unavailability: Equatable {
        /// Its saved data cannot be read by this version.
        case damaged
        /// The choice names a routine that no longer exists.
        case missing
        case noSteps
        case invalidStep(index: Int, problem: RoutineStep.Problem)
        case longerThanBreak(bySeconds: Int)
    }

    /// Why this routine cannot run in a Break of `breakSeconds`, or nil if it can. An exact fit can run.
    func unavailability(inBreakOf breakSeconds: Int) -> Unavailability? {
        guard !steps.isEmpty else { return .noSteps }
        var total = 0
        for (index, step) in steps.enumerated() {
            guard let length = step.lengthSeconds else {
                return .invalidStep(index: index, problem: step.problem ?? .durationOutOfRange)
            }
            total += length
        }
        return total > breakSeconds ? .longerThanBreak(bySeconds: total - breakSeconds) : nil
    }
}

/// One entry of the saved routines record. A routine this version cannot decode stays as its raw data, so it
/// is unusable without affecting the others, and saving the list does not lose it.
nonisolated enum SavedRoutine: Equatable {
    case readable(Routine)
    /// The ID, if the entry still has a readable one, and the entry's JSON as saved.
    case damaged(id: UUID?, raw: Data)

    var id: UUID? {
        switch self {
        case .readable(let routine): routine.id
        case .damaged(let id, _): id
        }
    }

    /// The name to list: the routine's, or for a damaged entry the name it still holds, if any.
    var name: String? {
        switch self {
        case .readable(let routine):
            return routine.name
        case .damaged(_, let raw):
            struct NameOnly: Decodable { var name: String? }
            let name = (try? JSONDecoder().decode(NameOnly.self, from: raw))?.name?
                .trimmingCharacters(in: .whitespacesAndNewlines)
            return name?.isEmpty == false ? name : nil
        }
    }
}

/// The Break routine choice: Plain Break or one routine. Saved as an optional routine ID, where none means
/// Plain Break, so records from before routines read as Plain Break.
nonisolated enum RoutineChoice: Equatable {
    case plain
    case routine(UUID)

    init(routineID: UUID?) {
        self = routineID.map { .routine($0) } ?? .plain
    }

    var routineID: UUID? {
        if case .routine(let id) = self { id } else { nil }
    }
}

/// What the current choice gives when Break starts.
nonisolated enum BreakOption: Equatable {
    case plain
    case guided(Routine)
    /// Only a plain Break can start; the reason is for the screens that explain it.
    case unavailable(routineID: UUID, reason: Routine.Unavailability)

    init(_ choice: RoutineChoice, routines: [SavedRoutine], breakSeconds: Int) {
        guard case .routine(let id) = choice else {
            self = .plain
            return
        }
        switch routines.first(where: { $0.id == id }) {
        case nil:
            self = .unavailable(routineID: id, reason: .missing)
        case .damaged:
            self = .unavailable(routineID: id, reason: .damaged)
        case .readable(let routine):
            if let reason = routine.unavailability(inBreakOf: breakSeconds) {
                self = .unavailable(routineID: id, reason: reason)
            } else {
                self = .guided(routine)
            }
        }
    }

    var isGuided: Bool {
        if case .guided = self { true } else { false }
    }

    /// True when the choice can start as chosen: Plain Break, or a routine that can run.
    var canStartAsChosen: Bool {
        if case .unavailable = self { false } else { true }
    }
}

extension Routine {
    nonisolated init(from decoder: Decoder) throws {
        let fields = try decoder.container(keyedBy: CodingKeys.self)
        id = try fields.decode(UUID.self, forKey: .id)
        name = try fields.decode(String.self, forKey: .name)
        steps = try fields.decode([RoutineStep].self, forKey: .steps)
        repeats = try fields.decodeIfPresent(Bool.self, forKey: .repeats) ?? false
    }
}
