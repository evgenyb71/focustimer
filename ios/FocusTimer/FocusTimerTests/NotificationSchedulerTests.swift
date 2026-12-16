import Foundation
import Testing
import UserNotifications
@testable import FocusTimer

/// The completion alert content, built without the system notification center.
@MainActor
struct NotificationSchedulerTests {
    @Test func focusAlertOffersOKWithTheNewWording() throws {
        let cycleID = UUID()

        let content = try #require(NotificationScheduler.content(for: .runningA, cycleID: cycleID))

        #expect(content.title == "Focus complete")
        #expect(content.body == "It’s time for a break. Open the app or expand this notification and choose OK.")
        #expect(content.categoryIdentifier == NotificationScheduler.focusCategory)
        #expect(NotificationScheduler.cycleID(in: content.userInfo) == cycleID)
    }

    @Test func breakAlertOffersRestartAndDoneWithTheNewWording() throws {
        let cycleID = UUID()

        let content = try #require(NotificationScheduler.content(for: .runningB, cycleID: cycleID))

        #expect(content.title == "Cycle complete")
        #expect(content.body == "Choose Restart for another Focus, or Done to finish.")
        #expect(content.categoryIdentifier == NotificationScheduler.breakCategory)
        #expect(NotificationScheduler.cycleID(in: content.userInfo) == cycleID)
    }

    @Test func theTwoAlertsUseDifferentCategoriesAndActions() {
        #expect(NotificationScheduler.focusCategory != NotificationScheduler.breakCategory)
        let actions = [NotificationScheduler.startBreakAction, NotificationScheduler.doneAction, NotificationScheduler.restartAction]
        #expect(Set(actions).count == actions.count)
    }

    @Test func alertWithoutACycleIDCarriesNone() throws {
        let content = try #require(NotificationScheduler.content(for: .runningB, cycleID: nil))

        #expect(NotificationScheduler.cycleID(in: content.userInfo) == nil)
    }

    @Test(arguments: [TimerStore.Phase.idle, .waitingForAConfirm, .completed])
    func phasesWithoutAnAlertHaveNoContent(_ phase: TimerStore.Phase) {
        #expect(NotificationScheduler.content(for: phase, cycleID: UUID()) == nil)
    }

    @Test func deniedAlertsAreNotAReportableFailure() {
        #expect(!NotificationScheduler.isReportableFailure(UNError(.notificationsNotAllowed)))
    }

    @Test func otherErrorsAreReportableFailures() {
        #expect(NotificationScheduler.isReportableFailure(UNError(.attachmentInvalidURL)))
        #expect(NotificationScheduler.isReportableFailure(CocoaError(.fileNoSuchFile)))
    }

    @Test func alertsWhileTheAppIsOpenPlayOnlyTheSound() {
        let options = NotificationScheduler.foregroundPresentation

        #expect(options == [.sound])
        #expect(!options.contains(.banner))
        #expect(!options.contains(.list))
    }
}
