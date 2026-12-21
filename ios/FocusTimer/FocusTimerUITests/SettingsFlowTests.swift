import XCTest

/// Settings flows, driven through the app with routines seeded by launch arguments, as the audit does. I38:
/// creating a routine, renaming it, deleting it after confirming, and removing a damaged entry. I56: adding a step
/// through the wheel, discarding a change, duplicating, and deleting a step by swiping.
@MainActor
final class SettingsFlowTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(routines: [[String: Any]]?) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-config", Self.plistData(["durationASeconds": 25 * 60, "durationBSeconds": 5 * 60]),
            "-state", Self.plistData(["phase": "idle", "paused": false]),
            "-schemaVersion", Self.plistData(5),
        ]
        if let routines { arguments += ["-routines", Self.plistData(routines)] }
        app.launchArguments = arguments
        app.launch()
        let settings = app.buttons["settingsButton"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        XCTAssertTrue(app.buttons["newRoutineButton"].waitForExistence(timeout: 5))
        return app
    }

    private func row(_ name: String, in app: XCUIApplication) -> XCUIElement {
        // The selected routine is also visible behind the sheet on the main screen.
        app.collectionViews.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }

    func testSelectingAndEditingAreIndependent() {
        let app = launch(routines: [["id": UUID().uuidString, "name": "Desk stretches", "steps": [] as [Any]]])
        XCTAssertTrue(row("None", in: app).isSelected)
        app.buttons["Edit Desk stretches"].tap()
        XCTAssertTrue(app.textFields["routineNameField"].waitForExistence(timeout: 5))
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(row("None", in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(row("None", in: app).isSelected)
        row("Desk stretches", in: app).tap()
        XCTAssertTrue(row("Desk stretches", in: app).wait(for: \.isSelected, toEqual: true, timeout: 5))
        app.buttons["Done"].tap()
        let picker = app.buttons["routinePickerButton"]
        XCTAssertTrue(picker.waitForExistence(timeout: 5))
        picker.tap()
        XCTAssertTrue(row("None", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(row("Desk stretches", in: app).isEnabled)
        row("None", in: app).tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(picker.waitForNonExistence(timeout: 5))
    }

    func testChangeAtFocusCompleteAndConfirmPlainBreak() {
        let app = XCUIApplication()
        app.launchArguments = AccessibilityAuditTests.seed(.guidedConfirmation)
        app.launch()
        let change = app.buttons["changeRoutineButton"]
        XCTAssertTrue(change.waitForExistence(timeout: 5))
        XCTAssertEqual(app.steppers.count, 0)
        XCTAssertTrue(app.buttons["primaryTimerButton"].isEnabled)
        change.tap()
        let exact = row("Exact fit", in: app)
        XCTAssertTrue(exact.waitForExistence(timeout: 5))
        XCTAssertTrue(exact.isEnabled)
        XCTAssertFalse(row("Too long", in: app).isEnabled)
        XCTAssertTrue(Self.label(containing: "Needs 3 min 1 sec. Break is 3 min.", in: app).exists)
        XCTAssertFalse(app.buttons["newRoutineButton"].exists)
        exact.tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(change.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Exact fit"].exists)
        XCTAssertTrue(app.buttons["primaryTimerButton"].isEnabled)
        change.tap()
        row("None", in: app).tap()
        app.buttons["Done"].tap()
        XCTAssertTrue(app.staticTexts["Plain Break"].waitForExistence(timeout: 5))
        app.buttons["primaryTimerButton"].tap()
        XCTAssertTrue(app.descendants(matching: .any)["activeTimerStatus"].waitForExistence(timeout: 5))
    }

    func testGuidedStartPauseResumeAndCancel() {
        let app = XCUIApplication()
        app.launchArguments = AccessibilityAuditTests.seed(.guidedConfirmation)
        app.launch()
        let start = app.buttons["primaryTimerButton"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertEqual(start.label, "Start Guided Break")
        start.tap()
        XCTAssertTrue(app.staticTexts["Stretch"].waitForExistence(timeout: 5))
        XCTAssertTrue(Self.label(containing: "Run 2", in: app).exists)
        app.buttons["Pause timer"].tap()
        XCTAssertTrue(app.staticTexts["Paused"].waitForExistence(timeout: 5))
        app.buttons["Resume timer"].tap()
        XCTAssertTrue(app.buttons["Pause timer"].waitForExistence(timeout: 5))
        app.buttons["Cancel and reset"].tap()
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertEqual(start.label, "Start")
    }

    func testGuidedRecoveryScreens() {
        let app = XCUIApplication()
        let scenarios: [(AccessibilityAuditTests.Screen, String)] = [
            (.guidedStep, "Repetition 1 of 2"), (.guidedWait, "Wait after repetition 1 of 2"),
            (.guidedPaused, "Paused"), (.guidedRest, "Routine complete")
        ]
        for (screen, label) in scenarios {
            app.launchArguments = AccessibilityAuditTests.seed(screen)
            app.launch()
            XCTAssertTrue(Self.label(containing: label, in: app).waitForExistence(timeout: 5), label)
            app.terminate()
        }
    }

    /// I62's layout fixes, kept by a permanent test (I63): at a larger text size, a 200-character next step must not
    /// shrink or move a short current step, nor move its countdown, and the whole next step must be reachable by
    /// scrolling the instruction area. 200 characters is the longest name; wide letters make it overflow the space
    /// below the card on this simulator, as ordinary words do on a smaller iPhone.
    func testLongNextStepKeepsTheCurrentStepInPlace() {
        let longName = String(String(repeating: "WWW MMM ", count: 26).prefix(199)) + "!"
        XCTAssertEqual(longName.count, 200)
        let app = XCUIApplication()
        var frames: [String: (instruction: CGRect, time: CGRect)] = [:]
        for (key, next) in [("short", "Rest"), ("long", longName)] {
            app.launchArguments = Self.pausedGuidedBreak(steps: ["Breathe", next])
                + ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryXXXL"]
            app.launch()
            let instruction = app.staticTexts["Breathe"]
            let time = app.descendants(matching: .any)["segmentTime"].firstMatch
            XCTAssertTrue(instruction.waitForExistence(timeout: 5), "\(key): the current step is not shown")
            XCTAssertTrue(time.exists, "\(key): the step time is not shown")
            frames[key] = (instruction.frame, time.frame)
            if key == "long" {
                let preview = Self.label(containing: "MMM!", in: app)
                let area = app.scrollViews["guidedInstructions"]
                XCTAssertTrue(area.exists, "the long next step does not scroll")
                for _ in 0..<6 where !(preview.exists && preview.frame.maxY <= area.frame.maxY + 1) { area.swipeUp() }
                XCTAssertTrue(preview.exists && preview.frame.maxY <= area.frame.maxY + 1, "the end of the long next step can't be scrolled into view")
            }
            app.terminate()
        }
        guard let short = frames["short"], let long = frames["long"] else { return }
        XCTAssertEqual(long.instruction.height, short.instruction.height, accuracy: 1, "the current step changed size")
        XCTAssertEqual(long.instruction.minY, short.instruction.minY, accuracy: 1, "the current step moved")
        XCTAssertEqual(long.time.minY, short.time.minY, accuracy: 1, "the step time moved")
    }

    func testUnavailableConfirmationStartsPlain() {
        let app = XCUIApplication()
        app.launchArguments = AccessibilityAuditTests.seed(.unavailableConfirmation)
        app.launch()
        let start = app.buttons["primaryTimerButton"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        XCTAssertEqual(start.label, "Start Plain Break")
        start.tap()
        XCTAssertTrue(app.descendants(matching: .any)["activeTimerStatus"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["routinePickerButton"].exists)
    }

    func testRepeatPersistsAcrossRelaunchAndHidesWithNoSteps() {
        let step: [String: Any] = ["name": "Stretch", "durationSeconds": 15, "repeatCount": 1, "waitSeconds": 0]
        let app = launch(routines: [["id": UUID().uuidString, "name": "Stretching", "steps": [step]]])
        app.buttons["Edit Stretching"].tap()
        let toggle = app.switches["repeatRoutine"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "0")
        // SwiftUI exposes the whole row as a switch. Tap the control at its trailing edge.
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        XCTAssertEqual(toggle.value as? String, "1")
        app.terminate()

        // Omit the routines override to read what the app actually saved.
        let restored = launch(routines: nil)
        restored.buttons["Edit Stretching"].tap()
        let saved = restored.switches["repeatRoutine"].firstMatch
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        XCTAssertEqual(saved.value as? String, "1")
        restored.buttons["stepRow"].swipeLeft()
        restored.buttons["Delete"].tap()
        XCTAssertTrue(saved.waitForNonExistence(timeout: 5))
    }

    func testDamagedGuidedBreakReturnsToIdleWithReason() {
        let app = XCUIApplication()
        app.launchArguments = AccessibilityAuditTests.seed(.routineRecovery)
        app.launch()
        XCTAssertTrue(Self.label(containing: "The Break routine could not be restored. The timer has been cancelled.",
                                 in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["settingsButton"].exists)
    }

    func testCreateRenameAndDeleteARoutine() {
        let app = launch(routines: [])

        app.buttons["newRoutineButton"].tap()
        let field = app.textFields["newRoutineNameField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Save"].isEnabled, "Save should wait for a name")
        field.tap()
        field.typeText("Desk stretches")
        app.buttons["Save"].tap()
        XCTAssertTrue(row("Desk stretches", in: app).waitForExistence(timeout: 5))

        app.buttons["Edit Desk stretches"].tap()
        let name = app.textFields["routineNameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText(" 2")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(row("Desk stretches 2", in: app).waitForExistence(timeout: 5))

        app.buttons["Edit Desk stretches 2"].tap()
        XCTAssertTrue(app.buttons["Delete Break routine"].waitForExistence(timeout: 5))
        app.buttons["Delete Break routine"].tap()
        let confirm = app.sheets.buttons["Delete Break routine"].exists
            ? app.sheets.buttons["Delete Break routine"]
            : app.buttons.matching(identifier: "Delete Break routine").element(boundBy: 1)
        XCTAssertTrue(confirm.waitForExistence(timeout: 5), "no delete confirmation")
        confirm.tap()
        XCTAssertTrue(app.buttons["newRoutineButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(row("Desk stretches", in: app).exists)
    }

    func testCreateRoutineWithStepsAndRepeatFromTheFirstForm() {
        let app = launch(routines: [])
        app.buttons["newRoutineButton"].tap()
        let add = app.buttons["addStepButton"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        XCTAssertTrue(add.isHittable)
        XCTAssertFalse(app.switches["repeatRoutine"].exists)

        func addThirtySecondStep() {
            add.tap()
            let duration = app.buttons["durationField"]
            XCTAssertTrue(duration.waitForExistence(timeout: 5))
            duration.tap()
            let seconds = app.pickerWheels.element(boundBy: 1)
            XCTAssertTrue(seconds.waitForExistence(timeout: 5))
            seconds.adjust(toPickerWheelValue: "30 sec")
            app.navigationBars["New step"].buttons["Save"].tap()
        }

        addThirtySecondStep()
        let step = app.buttons["stepRow"]
        XCTAssertTrue(step.waitForExistence(timeout: 5))
        XCTAssertTrue(app.descendants(matching: .any)["routineTotal"].exists)
        XCTAssertFalse(app.navigationBars["New Break routine"].buttons["Save"].isEnabled)
        let name = app.textFields["newRoutineNameField"]
        name.tap()
        name.typeText("Discard me")
        app.navigationBars["New Break routine"].buttons["Cancel"].tap()
        XCTAssertTrue(app.buttons["newRoutineButton"].waitForExistence(timeout: 5))
        XCTAssertFalse(row("Discard me", in: app).exists)

        app.buttons["newRoutineButton"].tap()
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        XCTAssertFalse(step.exists)
        addThirtySecondStep()

        let toggle = app.switches["repeatRoutine"].firstMatch
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.value as? String, "0")
        toggle.coordinate(withNormalizedOffset: CGVector(dx: 0.92, dy: 0.5)).tap()
        XCTAssertEqual(toggle.value as? String, "1")
        name.tap()
        name.typeText("Desk stretches")
        app.navigationBars["New Break routine"].buttons["Save"].tap()
        XCTAssertTrue(row("Desk stretches", in: app).waitForExistence(timeout: 5))
        app.terminate()

        let restored = launch(routines: nil)
        restored.buttons["Edit Desk stretches"].tap()
        XCTAssertTrue(restored.buttons["stepRow"].waitForExistence(timeout: 5))
        XCTAssertEqual(restored.switches["repeatRoutine"].firstMatch.value as? String, "1")
    }

    func testRemoveADamagedRoutine() {
        let app = launch(routines: [
            ["id": UUID().uuidString, "name": "Eye rest", "steps": [] as [Any]],
            ["id": UUID().uuidString, "name": "Morning set", "steps": [["kind": "video"]]],
        ])

        row("Morning set", in: app).tap()
        let remove = app.buttons["Remove routine"]
        XCTAssertTrue(remove.waitForExistence(timeout: 5), "no remove confirmation")
        remove.tap()
        XCTAssertTrue(row("Eye rest", in: app).waitForExistence(timeout: 5))
        XCTAssertFalse(row("Morning set", in: app).exists)
    }

    func testAddDiscardDuplicateAndDeleteSteps() {
        let app = launch(routines: [["id": UUID().uuidString, "name": "Desk stretches", "steps": [] as [Any]]])
        let steps = app.buttons.matching(identifier: "stepRow")

        app.buttons["Edit Desk stretches"].tap()
        let add = app.buttons["addStepButton"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["editStepsButton"].exists, "Edit should wait for a step")
        XCTAssertFalse(app.switches["repeatRoutine"].exists)
        add.tap()
        XCTAssertTrue(app.textFields["stepNameField"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Save"].isEnabled, "Save should wait for a duration")
        XCTAssertFalse(app.buttons["waitField"].exists, "Wait after each should be hidden at Once")
        app.buttons["durationField"].tap()
        let seconds = app.pickerWheels.element(boundBy: 1)
        XCTAssertTrue(seconds.waitForExistence(timeout: 5), "no seconds wheel")
        seconds.adjust(toPickerWheelValue: "30 sec")
        XCTAssertTrue(app.buttons["Save"].isEnabled, "a duration should be enough to save")
        app.buttons["Save"].tap()
        XCTAssertTrue(steps.firstMatch.waitForExistence(timeout: 5), "the new step is not listed")
        XCTAssertEqual(steps.count, 1)
        XCTAssertTrue(app.descendants(matching: .any)["routineTotal"].exists, "no total once a step exists")

        XCTAssertTrue(app.switches["repeatRoutine"].firstMatch.exists)

        // A change asks before it is discarded.
        steps.firstMatch.tap()
        let increment = app.steppers["repeatStepper"].buttons.element(boundBy: 1)
        XCTAssertTrue(increment.waitForExistence(timeout: 5))
        increment.tap()
        XCTAssertTrue(app.buttons["waitField"].waitForExistence(timeout: 5), "Wait after each should appear at 2 ×")
        app.buttons["Cancel"].tap()
        let discard = app.buttons["Discard Changes"]
        XCTAssertTrue(discard.waitForExistence(timeout: 5), "no discard confirmation")
        discard.tap()
        XCTAssertTrue(steps.firstMatch.waitForExistence(timeout: 5))
        XCTAssertFalse(Self.label(containing: "2 ×", in: app).exists, "the discarded change was saved")

        // Duplicate adds a copy after the step.
        steps.firstMatch.tap()
        let duplicate = app.buttons["Duplicate step"]
        XCTAssertTrue(duplicate.waitForExistence(timeout: 5))
        duplicate.tap()
        XCTAssertTrue(app.buttons["addStepButton"].waitForExistence(timeout: 5))
        XCTAssertEqual(steps.count, 2)

        // Swiping deletes a step without asking.
        steps.firstMatch.swipeLeft()
        let delete = app.buttons["Delete"]
        XCTAssertTrue(delete.waitForExistence(timeout: 5), "no swipe Delete")
        delete.tap()
        XCTAssertTrue(app.buttons["addStepButton"].waitForExistence(timeout: 5))
        XCTAssertEqual(steps.count, 1)

        // Going back lists the routine with its steps.
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(row("Desk stretches", in: app).waitForExistence(timeout: 5))
        XCTAssertTrue(Self.label(containing: "1 step", in: app).exists, "Settings should show the step count")
    }

    /// Codex review of I56: at 60 minutes the seconds wheel must show 0 and the saved time must match the wheels,
    /// also after going back below 60 minutes. A new step's duration starts unset, with a "0 s" placeholder.
    func testSixtyMinutesKeepsTheSecondsWheelAtZero() {
        let app = launch(routines: [["id": UUID().uuidString, "name": "Desk stretches", "steps": [] as [Any]]])

        app.buttons["Edit Desk stretches"].tap()
        let add = app.buttons["addStepButton"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        let duration = app.buttons["durationField"]
        XCTAssertTrue(duration.waitForExistence(timeout: 5))
        XCTAssertEqual(duration.value as? String, "Not set", "a new step's duration should start unset")
        XCTAssertTrue(duration.label.contains("0 sec"), "the placeholder should read 0 sec, not \(duration.label)")

        duration.tap()
        let minutes = app.pickerWheels.element(boundBy: 0)
        let seconds = app.pickerWheels.element(boundBy: 1)
        XCTAssertTrue(seconds.waitForExistence(timeout: 5), "no seconds wheel")
        seconds.adjust(toPickerWheelValue: "30 sec")
        minutes.adjust(toPickerWheelValue: "60 min")
        XCTAssertEqual(seconds.value as? String, "0 sec", "60 min should set the seconds wheel to 0")
        XCTAssertEqual(duration.value as? String, "60 min")
        // At 60 min the seconds wheel offers only 0, so turning it changes nothing and it matches the saved time.
        // Codex's steps: try 30 s at 60 min. With no 30 s on the wheel the adjust itself may fail, which is expected.
        XCTExpectFailure("At 60 min the seconds wheel offers only 0 sec", strict: false) {
            seconds.adjust(toPickerWheelValue: "30 sec")
        }
        XCTAssertEqual(seconds.value as? String, "0 sec", "the seconds wheel moved at 60 min")
        XCTAssertEqual(duration.value as? String, "60 min")

        minutes.adjust(toPickerWheelValue: "59 min")
        seconds.adjust(toPickerWheelValue: "30 sec")
        XCTAssertEqual(seconds.value as? String, "30 sec")
        XCTAssertEqual(duration.value as? String, "59 min 30 sec")

        app.buttons["Save"].tap()
        let step = app.buttons.matching(identifier: "stepRow").firstMatch
        XCTAssertTrue(step.waitForExistence(timeout: 5), "the step is not listed")
        XCTAssertTrue(step.label.contains("59 min 30 sec"), "the saved step should be 59 min 30 sec, not \(step.label)")
    }

    /// I55: Help and About open from Settings, with and without routines, and Back returns to Settings.
    func testHelpAndAboutOpenFromSettings() {
        for routines in [[], [["id": UUID().uuidString, "name": "Eye rest", "steps": [] as [Any]]]] as [[[String: Any]]] {
            let app = launch(routines: routines)

            app.buttons["helpRow"].tap()
            XCTAssertTrue(app.staticTexts["Focus and Break"].waitForExistence(timeout: 5), "Help did not open")
            XCTAssertTrue(app.staticTexts["Break routines"].exists)
            XCTAssertTrue(Self.label(containing: "Turn on Repeat routine", in: app).exists, "Help does not explain Repeat routine")
            app.scrollViews["helpPage"].swipeUp()
            XCTAssertTrue(app.staticTexts["Try a one-minute routine"].exists)
            XCTAssertTrue(Self.label(containing: "Look into the distance", in: app).exists)
            XCTAssertTrue(Self.label(containing: "even the last one", in: app).isHittable)
            app.navigationBars.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(app.buttons["aboutRow"].waitForExistence(timeout: 5), "Back did not return to Settings")

            app.buttons["aboutRow"].tap()
            XCTAssertTrue(Self.label(containing: "Version", in: app).waitForExistence(timeout: 5), "About shows no version")
            XCTAssertTrue(Self.label(containing: "stay on this iPhone", in: app).exists, "About shows no data note")
            app.navigationBars.buttons.element(boundBy: 0).tap()
            XCTAssertTrue(app.buttons["newRoutineButton"].waitForExistence(timeout: 5))
            app.terminate()
        }
    }

    /// A guided Break paused 5 seconds into the first of the named one-minute steps, in a 5-minute Break.
    private static func pausedGuidedBreak(steps: [String]) -> [String] {
        let id = UUID().uuidString
        let routine: [String: Any] = ["id": id, "name": "Layout", "steps": steps.map {
            ["name": $0, "durationSeconds": 60, "repeatCount": 1, "waitSeconds": 0] as [String: Any]
        }]
        let config: [String: Any] = ["durationASeconds": 25 * 60, "durationBSeconds": 5 * 60, "breakRoutineID": id]
        let state: [String: Any] = ["phase": "runningB", "paused": true, "remainingSeconds": 295, "cycleID": UUID().uuidString,
                                    "activeRoutineID": id, "namedRoutineID": id]
        return ["-debugSecondsPerMinute", "60", "-config", plistData(config), "-state", plistData(state),
                "-schemaVersion", plistData(5), "-routines", plistData([routine])]
    }

    private static func label(containing text: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    private static func plistData(_ value: Any) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: value, options: [.fragmentsAllowed])) ?? Data()
        return "<" + data.map { String(format: "%02x", $0) }.joined() + ">"
    }
}
