import SwiftUI
import UIKit
import UserNotifications

@main
struct FocusTimerApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var timer = TimerStore.shared

    static func keepsScreenAwake(scene: ScenePhase, paused: Bool, progress: Routine.Progress?) -> Bool {
        guard scene == .active, !paused, case .segment = progress else { return false }
        return true
    }

    var body: some Scene {
        WindowGroup {
            let progress = timer.guidedProgress
            ContentView()
                .environmentObject(timer)
                .onChange(of: Self.keepsScreenAwake(scene: scenePhase, paused: timer.state.paused,
                                                     progress: progress), initial: true) { _, awake in
                    UIApplication.shared.isIdleTimerDisabled = awake
                }
                .onChange(of: GuidanceCue.Position(progress, paused: timer.state.paused)) { _, position in
                    CuePlayer.shared.update(to: position, choices: timer.cueChoices)
                }
                .onChange(of: scenePhase, initial: true) { _, newPhase in
                    if newPhase == .active {
                        timer.activate()
                        // After catching up, so changes missed while away give no cue.
                        CuePlayer.shared.activate(at: timer.guidedPosition)
                    } else {
                        CuePlayer.shared.deactivate()
                    }
                }
        }
    }
}

// The delegate methods run on the main actor, so the system completion handlers that Swift calls when they
// finish also run on the main thread; UIKit requires that after a notification response.
final class AppDelegate: NSObject, UIApplicationDelegate, @preconcurrency UNUserNotificationCenterDelegate {
    private var clockObserver: NSObjectProtocol?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        clockObserver = TimerStore.shared.observeClockChanges(in: .default)
        let center = UNUserNotificationCenter.current()
        center.delegate = self
        NotificationScheduler.configureCategories()
        Task {
            await NotificationScheduler.requestAuthorization()
            // The answer to the launch prompt may change the denied hint.
            TimerStore.shared.checkAlertPermission()
        }
        return true
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification
    ) async -> UNNotificationPresentationOptions {
        let request = notification.request
        guard request.identifier == StepSound.identifier else { return NotificationScheduler.foregroundPresentation }
        let isCurrent = CuePlayer.shared.allowsStepSound(StepSound.id(in: request.content.userInfo),
                                                         at: TimerStore.shared.guidedPositionNow)
        return isCurrent ? NotificationScheduler.foregroundPresentation : []
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let cycleID = NotificationScheduler.cycleID(in: response.notification.request.content.userInfo)
        switch response.actionIdentifier {
        case NotificationScheduler.startBreakAction:
            TimerStore.shared.startBreakFromNotification(cycleID: cycleID)
        case NotificationScheduler.doneAction:
            TimerStore.shared.doneFromNotification(cycleID: cycleID)
        case NotificationScheduler.restartAction:
            TimerStore.shared.restartFromNotification(cycleID: cycleID)
        default:
            // A plain tap only opens the app.
            break
        }
    }
}
