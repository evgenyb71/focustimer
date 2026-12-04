import Foundation

/// One step of a Guided Break routine, and the one place that owns a step's rules (I37): its fields and
/// bounds, validity, the Once rule, its length, its timed segments, and the text shown for an unnamed step.
/// Nothing else calculates step time; totals and the fits-the-Break check read `segments`.
nonisolated struct RoutineStep: Codable, Equatable {
    static let nameLimit = 200
    static let durationRange = 1...3600
    static let repeatRange = 1...100
    static let waitRange = 0...3600

    /// An optional name or description, which may be a sentence.
    var name: String = ""
    /// The length of each repetition, in whole seconds.
    var durationSeconds: Int
    /// 1 reads "Once".
    var repeatCount: Int = 1
    /// The wait after every repetition, the last one included. Kept as saved, but at Once it is not counted;
    /// see `effectiveWaitSeconds`.
    var waitSeconds: Int = 0

    /// The first rule a step breaks.
    enum Problem: Equatable {
        case nameTooLong
        case durationOutOfRange
        case repeatOutOfRange
        case waitOutOfRange
    }

    var problem: Problem? {
        if name.count > Self.nameLimit { return .nameTooLong }
        if !Self.durationRange.contains(durationSeconds) { return .durationOutOfRange }
        if !Self.repeatRange.contains(repeatCount) { return .repeatOutOfRange }
        if !Self.waitRange.contains(waitSeconds) { return .waitOutOfRange }
        return nil
    }

    var isValid: Bool { problem == nil }

    /// The wait that counts: none at Once, whatever the record holds.
    var effectiveWaitSeconds: Int { repeatCount == 1 ? 0 : waitSeconds }

    /// A timed part of a step. Guidance and cues move through these.
    struct Segment: Equatable {
        enum Kind: Equatable {
            /// The whole step, at Once.
            case whole
            /// Repetition `index` of `count`, counted from 1.
            case repetition(index: Int, count: Int)
            /// The wait after repetition `index` of `count`.
            case wait(afterRepetition: Int, count: Int)
        }

        var kind: Kind
        var seconds: Int
    }

    /// The step as timed segments: the whole duration at Once; otherwise each repetition, each followed by
    /// its wait unless the wait is 0. Empty for an invalid step.
    var segments: [Segment] {
        guard isValid else { return [] }
        guard repeatCount > 1 else { return [Segment(kind: .whole, seconds: durationSeconds)] }
        var segments: [Segment] = []
        for index in 1...repeatCount {
            segments.append(Segment(kind: .repetition(index: index, count: repeatCount), seconds: durationSeconds))
            if effectiveWaitSeconds > 0 {
                segments.append(Segment(kind: .wait(afterRepetition: index, count: repeatCount), seconds: effectiveWaitSeconds))
            }
        }
        return segments
    }

    /// repeat × (duration + wait after each), from the segments; nil for an invalid step.
    var lengthSeconds: Int? {
        isValid ? segments.reduce(0) { $0 + $1.seconds } : nil
    }

    /// The name, or for an unnamed step its time, for example "30 s" or "10 × 5 s, wait 2 s".
    var title: String {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? timeSummary : trimmed
    }

    var timeSummary: String {
        let duration = Self.shortDuration(durationSeconds)
        guard repeatCount > 1 else { return duration }
        let repeated = "\(repeatCount) × \(duration)"
        return effectiveWaitSeconds > 0 ? "\(repeated), wait \(Self.shortDuration(effectiveWaitSeconds))" : repeated
    }

    /// "45 s" under a minute, "2 min" for whole minutes, otherwise "1:30".
    static func shortDuration(_ seconds: Int) -> String {
        if seconds < 60 { return "\(seconds) s" }
        let minutes = seconds / 60
        let rest = seconds % 60
        return rest == 0 ? "\(minutes) min" : String(format: "%d:%02d", minutes, rest)
    }
}
