import Foundation

/// A cue for a change during a Guided Break while the app is open (I41). Every cue vibrates; a new step also sounds.
nonisolated enum GuidanceCue: Equatable {
    case change
    case newStep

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

        /// The first segment of a step. A late check that lands further into a step is not at its start.
        var startsStep: Bool {
            switch self {
            case .segment(_, _, .whole), .segment(_, _, .repetition(index: 1, count: _)): true
            case .segment, .rest: false
            }
        }
    }

    /// The cue for moving between two positions. No position means that guidance is not running, so starting,
    /// resuming, pausing and ending give none.
    init?(from old: Position?, to new: Position?) {
        guard let old, let new, old != new else { return nil }
        self = new.startsStep ? .newStep : .change
    }
}
