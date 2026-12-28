import AudioToolbox
import Foundation
import UserNotifications

/// Plays cues as guidance moves, only while the app is active. It follows the timer and never changes it.
@MainActor
final class CuePlayer {
    static let shared = CuePlayer(output: SystemCueOutput())

    private let output: any CueOutput
    private var isActive = false
    private var position: GuidanceCue.Position?
    /// The latest step sound and the position it belongs to, until guidance moves on.
    private var stepSound: (id: UUID, position: GuidanceCue.Position)?

    init(output: any CueOutput) {
        self.output = output
    }

    /// Takes the current position without a cue, so nothing missed while away is replayed.
    func activate(at position: GuidanceCue.Position?) {
        isActive = true
        self.position = position
        stepSound = nil
        output.removeDeliveredStepSound()
    }

    func deactivate() {
        isActive = false
        position = nil
        stepSound = nil
    }

    /// Follows guidance to a new position and plays what the user chose for that change. A cue that is off still
    /// moves the position on.
    func update(to newPosition: GuidanceCue.Position?, choices: CueChoices) {
        guard isActive, newPosition != position else { return }
        let cue = GuidanceCue(from: position, to: newPosition)
        position = newPosition
        stepSound = nil
        guard let cue, let newPosition else { return }
        if choices.vibrates(for: cue) {
            output.vibrate()
        }
        if choices.sounds(for: cue) {
            let id = UUID()
            stepSound = (id, newPosition)
            output.playStepSound(id: id)
        }
    }

    /// Whether an arriving step sound still belongs to the timer's current position. One that arrives after
    /// Pause, Cancel, completion or a further change does not.
    func allowsStepSound(_ id: UUID?, at current: GuidanceCue.Position?) -> Bool {
        guard isActive, let stepSound else { return false }
        return stepSound.id == id && stepSound.position == current
    }
}

protocol CueOutput {
    func vibrate()
    func playStepSound(id: UUID)
    /// Removes a step sound's notification that was delivered after the app was left.
    func removeDeliveredStepSound()
}

/// The step sound is the default alert sound, which iOS plays only for notifications. Its request has no trigger,
/// so it is delivered at once and cannot be withdrawn; `AppDelegate` silences one that arrives late.
enum StepSound {
    nonisolated static let identifier = "guidanceStep"
    /// `userInfo` key holding the sound's ID as a UUID string.
    nonisolated static let idKey = "stepSoundID"

    nonisolated static func id(in userInfo: [AnyHashable: Any]) -> UUID? {
        (userInfo[idKey] as? String).flatMap(UUID.init(uuidString:))
    }

    /// Sound only: no text, actions or cycle ID.
    static func request(id: UUID) -> UNNotificationRequest {
        let content = UNMutableNotificationContent()
        content.sound = .default
        content.userInfo = [idKey: id.uuidString]
        return UNNotificationRequest(identifier: identifier, content: content, trigger: nil)
    }
}

struct SystemCueOutput: CueOutput {
    /// The two system calls, replaced in tests.
    var playVibration: () -> Void = { AudioServicesPlaySystemSoundWithCompletion(kSystemSoundID_Vibrate, nil) }
    var submit: (UNNotificationRequest, @escaping @Sendable (any Error) -> Void) -> Void = { request, onFailure in
        UNUserNotificationCenter.current().add(request) { @Sendable error in
            if let error { onFailure(error) }
        }
    }

    func vibrate() {
        playVibration()
    }

    func playStepSound(id: UUID) {
        // A failure, such as denied notifications, only means no sound.
        submit(StepSound.request(id: id)) { _ in }
    }

    func removeDeliveredStepSound() {
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [StepSound.identifier])
    }
}
