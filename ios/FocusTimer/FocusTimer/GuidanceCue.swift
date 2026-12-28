import Foundation

/// A change during a Guided Break while the app is open, named after where guidance arrives (I41, I69).
/// `CueChoices` decides what plays for it.
nonisolated enum GuidanceCue: Equatable {
    /// The first segment of a step, also in a new run.
    case step
    /// A later repetition of the same step.
    case repetition
    /// A wait, also the last one of a step.
    case wait
    case rest

    /// Where guidance is, without the time left. A new position is what gives a cue.
    enum Position: Equatable {
        case segment(run: Int, stepIndex: Int, kind: RoutineStep.Segment.Kind)
        case rest

        /// Nil while paused and outside a Guided Break.
        init?(_ progress: Routine.Progress?, paused: Bool) {
            guard let progress, !paused else { return nil }
            switch progress {
            case let .segment(run, current, _, _):
                self = .segment(run: run, stepIndex: current.stepIndex, kind: current.segment.kind)
            case .rest:
                self = .rest
            case .complete:
                return nil
            }
        }

        /// The cue for arriving here. A late check that lands further into a step is not at its start.
        var cue: GuidanceCue {
            switch self {
            case .segment(_, _, .whole), .segment(_, _, .repetition(index: 1, count: _)): .step
            case .segment(_, _, .repetition): .repetition
            case .segment(_, _, .wait): .wait
            case .rest: .rest
            }
        }
    }

    /// The cue for moving between two positions. No position means that guidance is not running, so starting,
    /// resuming, pausing and ending give none.
    init?(from old: Position?, to new: Position?) {
        guard let old, let new, old != new else { return nil }
        self = new.cue
    }
}

/// Which cues play, set in Settings (I69). Only a new step has a sound.
nonisolated struct CueChoices: Codable, Equatable {
    var stepSound = true
    var stepVibration = true
    var repetitionVibration = false
    var waitVibration = false
    var restVibration = false

    func sounds(for cue: GuidanceCue) -> Bool {
        cue == .step && stepSound
    }

    func vibrates(for cue: GuidanceCue) -> Bool {
        switch cue {
        case .step: stepVibration
        case .repetition: repetitionVibration
        case .wait: waitVibration
        case .rest: restVibration
        }
    }
}

extension CueChoices {
    /// Keeps every choice the record holds. One that is missing or cannot be read takes its default.
    nonisolated init(from decoder: any Decoder) throws {
        let record = try decoder.container(keyedBy: CodingKeys.self)
        let defaults = CueChoices()
        func choice(_ key: CodingKeys, _ fallback: Bool) -> Bool {
            (try? record.decode(Bool.self, forKey: key)) ?? fallback
        }
        self.init(
            stepSound: choice(.stepSound, defaults.stepSound),
            stepVibration: choice(.stepVibration, defaults.stepVibration),
            repetitionVibration: choice(.repetitionVibration, defaults.repetitionVibration),
            waitVibration: choice(.waitVibration, defaults.waitVibration),
            restVibration: choice(.restVibration, defaults.restVibration)
        )
    }
}
