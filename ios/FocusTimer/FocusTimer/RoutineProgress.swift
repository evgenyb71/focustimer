import Foundation

extension Routine {
    nonisolated enum Progress: Equatable {
        case segment(run: Int, current: Segment, secondsLeft: Int, nextStepIndex: Int?)
        case rest(secondsLeft: Int)
        case complete
    }

    /// Measure boundaries in sixtieths of a real second. Debug changes the scale of the
    /// whole timeline, including waits. Round only the countdown presented to the user.
    nonisolated func progress(breakSeconds: Int, remaining: TimeInterval, secondsPerMinute: Int = 60) -> Progress? {
        guard (1...60).contains(secondsPerMinute), remaining.isFinite,
              let totalSeconds, totalSeconds > 0, totalSeconds <= breakSeconds else { return nil }
        guard remaining > 0 else { return .complete }

        let end = breakSeconds * secondsPerMinute
        let length = totalSeconds * secondsPerMinute
        let elapsed = max(0, Double(end) - remaining * 60)
        let completedRuns = Int(elapsed) / length
        if completedRuns > 0 && !repeats {
            return .rest(secondsLeft: Int(ceil(remaining)))
        }

        var boundary = completedRuns * length
        for (index, step) in steps.enumerated() {
            let segments = step.segments
            let stepEnd = boundary + segments.reduce(0) { $0 + $1.seconds } * secondsPerMinute
            if Double(stepEnd) <= elapsed {
                boundary = stepEnd
                continue
            }
            var next: Int?
            if stepEnd < end {
                if index + 1 < steps.count {
                    next = index + 1
                } else if repeats {
                    next = 0
                }
            }
            for segment in segments {
                boundary += segment.seconds * secondsPerMinute
                if Double(boundary) > elapsed {
                    let left = (Double(min(boundary, end)) - elapsed) / 60
                    return .segment(run: completedRuns + 1, current: Segment(stepIndex: index, segment: segment),
                                    secondsLeft: Int(ceil(left)), nextStepIndex: next)
                }
            }
        }
        return nil
    }
}
