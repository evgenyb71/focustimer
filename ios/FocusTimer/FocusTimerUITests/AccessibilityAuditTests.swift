import XCTest

/// Runs Apple's accessibility audit, the checks the Accessibility Inspector runs, on each main screen at the
/// default and the largest accessibility text size. Each screen is reached by seeding the saved timer through
/// launch arguments, which override the app's stored values for that launch only; the app has no test code.
@MainActor
final class AccessibilityAuditTests: XCTestCase {
    enum Screen: CaseIterable {
        case idle
        /// I31: Ready with the Focus wheel open.
        case durationWheel
        case guidedStep, guidedWait, guidedPaused, guidedRest
        case routineRecovery
        case focusRunning
        case focusPaused
        case waitingForBreak
        case choiceReady, choicePicker, guidedConfirmation, waitingPicker, unavailableConfirmation
        case correctedReady, correctedConfirmation
        case cycleComplete
        /// I38: Settings with two routines and a damaged entry, opened from the idle header.
        case settingsWithRoutines
        case settingsEmpty
        /// I56: the routine editor with no steps (screen 23), with steps (4), and a step's editors (12, 13).
        case routinePage
        case newRoutine
        case routineEditor
        case stepEditor
        case newStep
        /// I55: Help and About, opened from Settings with no routines.
        case help
        case about
        /// I69: the switches for sounds and vibration.
        case cues

        /// Settings screens are sheets: they are reached by taps after launch and audited in one part, except Help.
        var isSettings: Bool {
            switch self {
            case .settingsWithRoutines, .settingsEmpty, .routinePage, .newRoutine, .routineEditor, .stepEditor, .newStep, .help, .about, .cues: true
            case .choiceReady, .choicePicker, .guidedConfirmation, .waitingPicker, .unavailableConfirmation,
                 .guidedStep, .guidedWait, .guidedPaused, .guidedRest,
                 .correctedReady, .correctedConfirmation, .idle, .durationWheel, .routineRecovery, .focusRunning, .focusPaused, .waitingForBreak, .cycleComplete: false
            }
        }

        /// Screens audited in several scrolled parts at the largest text size, where their content runs below the
        /// fold: the main screens, and Help, a page of text inside Settings (Codex review of I55).
        /// I30: the step forms too, whose wait and later rows start below the fold.
        var scrollsAtLargerSizes: Bool {
            !isSettings || self == .settingsWithRoutines || self == .cues || self == .help || self == .routineEditor || self == .stepEditor || self == .newStep
        }

        /// I30: sheets audited in several parts, where swiping back to the top would close the sheet.
        var reopensForEachPart: Bool {
            switch self {
            case .choicePicker, .waitingPicker, .settingsWithRoutines, .routineEditor, .stepEditor, .newStep, .cues: true
            default: false
            }
        }
    }

    static let largestTextSize = "UICTContentSizeCategoryAccessibilityXXXL"

    /// I63: the screens to audit. Every screen, unless `AUDIT_SCREENS` names some, comma-separated, for investigating
    /// one screen quickly: `TEST_RUNNER_AUDIT_SCREENS=guidedPaused xcodebuild … test`. `scripts/test.sh` never sets it.
    /// Names that match no screen are returned apart, so a typo fails the run instead of auditing nothing (PR #38 review).
    static var requestedScreens: (screens: [Screen], unknown: [String]) {
        let names = (ProcessInfo.processInfo.environment["AUDIT_SCREENS"] ?? "")
            .split(separator: ",").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        guard !names.isEmpty else { return (Screen.allCases, []) }
        let known = Set(Screen.allCases.map { "\($0)" })
        return (Screen.allCases.filter { names.contains("\($0)") }, names.filter { !known.contains($0) })
    }

    override func setUp() {
        continueAfterFailure = true
    }

    func testAuditAtDefaultTextSize() {
        auditAll(textSize: nil)
    }

    func testAuditAtLargestTextSize() {
        auditAll(textSize: Self.largestTextSize)
    }

    /// Why one screen's audit stopped before it covered the screen: it did not load, did not open, or closed part way.
    struct AuditStop: Error, CustomStringConvertible {
        let description: String
    }

    /// The screen stayed open for every part, but these elements it is about were never on screen, so the audit did
    /// not cover them (PR #37 review: such a screen must not count as reached).
    struct AuditIncomplete: Error, CustomStringConvertible {
        let missing: [String]
        var description: String { "never brought into view, so the audit did not cover them: \(missing.joined(separator: ", "))" }
    }

    /// I30: each screen runs on its own launch inside its own activity. A screen that stops records a failure, and the
    /// loop goes on to the next screen, so one failure never hides the screens after it. The summary line in the log
    /// lists which screens this size reached in full; a screen that stopped or left a required element unseen is listed
    /// apart. Apple's audit reports on a covered screen fail the test but do not make the screen unreached.
    private func auditAll(textSize: String?) {
        let size = textSize ?? "default"
        var reached: [String] = []
        var stopped: [String] = []
        var incomplete: [String] = []
        let (screens, unknown) = Self.requestedScreens
        guard unknown.isEmpty else {
            XCTFail("AUDIT_SCREENS names no such screen: \(unknown.joined(separator: ", "))")
            return
        }
        for screen in screens {
            XCTContext.runActivity(named: "Audit \(screen) at \(size)") { _ in
                let app = XCUIApplication()
                defer { app.terminate() }
                do {
                    try audit(screen, textSize: textSize, in: app)
                    reached.append("\(screen)")
                } catch let error as AuditIncomplete {
                    incomplete.append("\(screen)")
                    XCTFail("\(screen) at \(size): \(error)")
                } catch {
                    stopped.append("\(screen)")
                    attach(app, named: "\(screen) \(size) stopped")
                    XCTFail("\(screen) at \(size) stopped: \(error)")
                }
            }
        }
        print("AUDIT-SUMMARY size=\(size) reached \(reached.count) of \(screens.count): \(reached.joined(separator: " "))"
              + (stopped.isEmpty ? "" : " | stopped: \(stopped.joined(separator: " "))")
              + (incomplete.isEmpty ? "" : " | incomplete: \(incomplete.joined(separator: " "))"))
    }


    // MARK: Helpers

    /// Audits the whole screen: the visible part, then each further part as the scroll view moves down. The audit
    /// checks only what is on screen, and at the largest text size the status card and buttons start below the fold.
    /// Each element the screen is about must be brought into view during one of the audited parts, which proves the
    /// parts covered it.
    ///
    /// XCUITest reports stale frames for these SwiftUI elements once the view has scrolled. So the number of parts is
    /// fixed rather than detected (the largest-size content is about twice the screen height), and scrolled parts skip
    /// the contrast category: there it attributes issues to off-screen elements, such as the black title, and samples
    /// the wrong pixels (an all-black picture of the Done button). Contrast below the fold is covered by
    /// `PaletteContrastTests`, which checks every text colour against every background it is drawn on.
    private func audit(_ screen: Screen, textSize: String?, in app: XCUIApplication) throws {
        try launchAndOpen(screen, textSize: textSize, in: app)

        let size = textSize ?? "default"
        let required = Self.requiredElements(screen, in: app)
        var seen = Set<String>()
        // Help scrolls on its own page inside the Settings sheet, over the main screen's scroll view.
        let scrollView = switch screen {
        case .help: app.scrollViews["helpPage"]
        case .routineEditor, .choicePicker, .waitingPicker, .settingsWithRoutines, .cues: app.collectionViews.firstMatch
        // The step form is a sheet over the routine editor's list.
        case .stepEditor, .newStep: Self.stepForm(in: app)
        default: app.scrollViews.firstMatch
        }
        let parts: Int
        if screen == .help {
            // The one-minute example extends below the fold even at the default size.
            parts = textSize == nil ? 2 : 12
        } else {
            parts = textSize == nil || !screen.scrollsAtLargerSizes ? 1 : Self.largestTextParts
        }

        var finishHelpOnNextPass = false
        for part in 1...parts {
            // The audit itself can move the scroll view, so each part scrolls to its place from the top instead of
            // continuing from the last one (I38: Done on Cycle complete moved two swipes down).
            if parts > 1 {
                if screen.reopensForEachPart {
                    // I30: swiping down at the top of a sheet closes it, so a sheet starts each part from a new launch.
                    if part > 1 {
                        app.terminate()
                        try launchAndOpen(screen, textSize: textSize, in: app)
                    }
                } else if screen != .help {
                    // The Help audit returns to the top. Swiping down there can dismiss Settings.
                    for _ in 0..<parts { scrollView.swipeDown() }
                }
                guard scrollView.exists else { throw AuditStop(description: "the screen closed before part \(part)") }
                for _ in 0..<(part - 1) { scrollView.swipeUp() }
                if part > 1, screen.reopensForEachPart { Self.settleRows(in: scrollView, app: app) }
            }
            // Screens audited in one part need no scroll view: the guided screens have none when everything fits.
            // The step form is found through its name field, which scrolls away, so its Save button shows it is open.
            let stillOpen = screen == .stepEditor || screen == .newStep ? app.buttons["Save"] : scrollView
            // Wait briefly: right after a swipe the sheet can still be settling (I30: one run in three stopped here).
            if parts > 1, !stillOpen.waitForExistence(timeout: 3) { throw AuditStop(description: "the screen closed during part \(part)") }
            for (name, element) in required where element.exists && element.isHittable {
                seen.insert(name)
            }
            if ProcessInfo.processInfo.environment["AUDIT_SCREENSHOTS"] != nil {
                // I63: with `TEST_RUNNER_AUDIT_SCREENSHOTS=1`, every audited part is kept as a screenshot.
                attach(app, named: "\(screen) \(size) part \(part)", withTree: false)
            }
            let categories: XCUIAccessibilityAuditType = part == 1 ? .all : .all.subtracting(.contrast)
            try app.performAccessibilityAudit(for: categories) { issue in
                let element = issue.element.map { "\($0.elementType.rawValue) label=\"\($0.label)\" id=\"\($0.identifier)\" frame=\($0.frame)" } ?? "none"
                // I39: the two Repeat labels grow and wrap in the largest-size captures, yet at the default size the audit
                // says their font size can't change. Approved exception (user, I63, 2026-12-21).
                let repeatLabel = screen == .routineEditor && textSize == nil && issue.auditType == .dynamicType
                    && issue.element.map { $0.elementType == .staticText && ["Repeat routine", "Repeat until the Break ends."].contains($0.label) } == true
                    && app.switches["repeatRoutine"].firstMatch.exists
                // I63: the damaged routine's name and "Can't be read" in Settings, at the default size only: the audit says
                // their font size can't change, but at the largest size both grow and wrap and are not reported. A
                // `fixedSize` and a plain button style made no difference. Approved exception (user, I63, 2026-12-21).
                let damagedRow = screen == .settingsWithRoutines && textSize == nil && issue.auditType == .dynamicType
                    && issue.element.map { $0.elementType == .staticText && ["Morning set", "Can't be read"].contains($0.label) } == true
                // I63: the picker's "Plain Break, countdown only", reported as possibly clipped at both sizes, only while the
                // picker is a half-height sheet: at full height the report goes away. Screenshots show the whole text, and
                // the half-height sheet is the agreed design. Approved exception (user, I63, 2026-12-21).
                // Only while the sheet is at half height, so a report at full height still fails (PR #38 review).
                let pickerDetail = (screen == .choicePicker || screen == .waitingPicker) && issue.auditType == .textClipped
                    && issue.element?.label == "Plain Break, countdown only" && Self.isHalfHeightSheet(in: app)
                // I69: the cue row in Settings and the last texts on its page, which the audit says can't change size, as it
                // does for Help and About (I55); at the largest size it names no element. `testSoundsAndVibrationTextGrows`
                // measures that each text grows. Approved exception (user, I69, 2026-12-28). Caution: the no-element
                // branch lets through ANY unidentified Dynamic Type report on these two screens at the largest size.
                let cueText = (screen == .cues || screen == .settingsWithRoutines) && issue.auditType == .dynamicType
                    && (issue.element.map { element in
                        ["Sounds and vibration", "Vibrate at each wait", "Vibrate when rest begins"].contains(element.label)
                            || element.label.hasPrefix("These play only while")
                    } ?? (textSize != nil))
                // I63: a report on an element not wholly on screen measured something the user does not see there.
                let offScreen = issue.element.map { !Self.isWhollyOnScreen($0, in: app) } ?? false
                let allowed = offScreen || repeatLabel || damagedRow || pickerDetail || cueText || Self.isAllowed(issue, in: app)
                // I30: the baseline is read from these lines; REPORT lines are the failures.
                print("AUDIT \(offScreen ? "off-screen" : allowed ? "allowed" : "REPORT") \(screen) size=\(size) part=\(part) type=\(issue.auditType.rawValue) \(issue.compactDescription) | element: \(element) | \(issue.detailedDescription)")
                if !allowed {
                    self.attachEvidence(for: issue, screen: screen, size: size, part: part, in: app)
                }
                return allowed
            }
            if screen == .help {
                // Include the bottom of the final paragraph even when only its start was visible.
                if finishHelpOnNextPass { break }
                finishHelpOnNextPass = seen.contains("final wait")
            }
        }

        let missing = required.keys.filter { !seen.contains($0) }.sorted()
        if !missing.isEmpty { throw AuditIncomplete(missing: missing) }
    }

    /// Launches the app seeded for `screen` and opens it; throws if it does not load or open.
    private func launchAndOpen(_ screen: Screen, textSize: String?, in app: XCUIApplication) throws {
        app.launchArguments = Self.seed(screen)
        if let textSize {
            app.launchArguments += ["-UIPreferredContentSizeCategoryName", textSize]
        }
        app.launch()
        let entry = switch screen {
        // Running and paused plain timers leave out the disabled Start at the largest text size (I31).
        case .guidedStep, .guidedWait, .guidedRest, .focusRunning: app.buttons["Pause timer"]
        case .guidedPaused, .focusPaused: app.buttons["Resume timer"]
        default: app.buttons["primaryTimerButton"]
        }
        try Self.require(entry, "\(screen) did not load")
        try open(screen, in: app)
    }

    /// I30: the evidence that tells a test fault from an app defect: a screenshot of the part audited, and, when the
    /// audit names no element, the element tree, so the reported element can be identified.
    private func attachEvidence(for issue: XCUIAccessibilityAuditIssue, screen: Screen, size: String, part: Int, in app: XCUIApplication) {
        let name = "\(screen) \(size) part \(part) \(issue.compactDescription)"
        attach(app, named: name, withTree: issue.element == nil)
    }

    /// Attaches a screenshot of the app and, if asked, its element tree.
    private func attach(_ app: XCUIApplication, named name: String, withTree: Bool = true) {
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = name
        screenshot.lifetime = .keepAlways
        add(screenshot)
        if withTree {
            let tree = XCTAttachment(string: app.debugDescription)
            tree.name = name + " element tree"
            tree.lifetime = .keepAlways
            add(tree)
        }
    }

    /// The step editor's form: the last list, as its sheet lies over the routine editor's. Bound by position, because
    /// a query through the step's name field stops matching once that field scrolls away and the list drops it.
    private static func stepForm(in app: XCUIApplication) -> XCUIElement {
        let lists = app.collectionViews
        return lists.element(boundBy: max(lists.count - 1, 0))
    }

    /// Swipes `list` up until `element` can be tapped. Lists build their rows only when they come into view, so a
    /// row below the fold at the largest text size does not exist until then.
    private static func reveal(_ element: XCUIElement, in list: XCUIElement, _ reason: String) throws {
        try require(list, reason)
        for _ in 0..<8 {
            if element.exists && element.isHittable { return }
            list.swipeUp()
        }
        guard element.exists && element.isHittable else { throw AuditStop(description: reason) }
    }

    /// Waits for `element`, or stops this screen's audit with `reason`.
    private static func require(_ element: XCUIElement, _ reason: String) throws {
        guard element.waitForExistence(timeout: 5) else { throw AuditStop(description: reason) }
    }

    /// Reaches a Settings screen by tapping from the idle main screen; other screens are reached by seeding alone.
    private func open(_ screen: Screen, in app: XCUIApplication) throws {
        if screen == .choicePicker || screen == .waitingPicker {
            let button = app.buttons[screen == .choicePicker ? "routinePickerButton" : "changeRoutineButton"]
            try Self.require(button, "\(screen): no button to open the picker")
            button.tap()
            try Self.require(app.navigationBars["Break routine"], "\(screen): the picker did not open")
            return
        }
        if screen == .durationWheel {
            let duration = app.buttons["focusDuration"]
            try Self.reveal(duration, in: app.scrollViews.firstMatch, "durationWheel: no Focus duration to tap")
            duration.tap()
            try Self.require(app.pickerWheels.firstMatch, "durationWheel: the wheel did not open")
            return
        }
        guard screen.isSettings else { return }
        let settings = app.buttons["settingsButton"]
        try Self.require(settings, "\(screen): no Settings button in idle")
        settings.tap()
        switch screen {
        case .routinePage:
            let row = app.buttons["Edit Desk stretches"]
            try Self.require(row, "routinePage: no Desk stretches row")
            row.tap()
            try Self.require(app.textFields["routineNameField"], "routinePage did not open")
        case .newRoutine:
            let new = app.buttons["newRoutineButton"]
            try Self.reveal(new, in: app.collectionViews.firstMatch, "newRoutine: no New Break routine button")
            new.tap()
            try Self.require(app.textFields["newRoutineNameField"], "newRoutine did not open")
        case .routineEditor, .stepEditor, .newStep:
            let row = app.buttons["Edit Desk stretches"]
            try Self.require(row, "\(screen): no Desk stretches row")
            row.tap()
            try Self.require(app.textFields["routineNameField"], "\(screen): the routine editor did not open")
            if screen == .stepEditor {
                app.buttons.matching(identifier: "stepRow").firstMatch.tap()
                try Self.require(app.textFields["stepNameField"], "stepEditor did not open")
            } else if screen == .newStep {
                let add = app.buttons["addStepButton"]
                try Self.reveal(add, in: app.collectionViews.firstMatch, "newStep: no Add step button")
                add.tap()
                try Self.require(app.textFields["stepNameField"], "newStep did not open")
            }
        case .help, .about:
            let row = app.buttons[screen == .help ? "helpRow" : "aboutRow"]
            try Self.require(row, "\(screen): no row in Settings")
            row.tap()
            try Self.require(app.navigationBars[screen == .help ? "Help" : "About"], "\(screen) did not open")
        case .cues:
            let row = app.buttons["cuesRow"]
            try Self.reveal(row, in: app.collectionViews.firstMatch, "cues: no row in Settings")
            row.tap()
            try Self.require(app.navigationBars["Sounds and vibration"], "cues did not open")
        case .settingsWithRoutines:
            // I30: at the largest size New Break routine is below the fold and not built yet, so wait for the bar.
            try Self.require(app.navigationBars["Settings"], "\(screen) did not open")
            XCTAssertTrue(Self.anyLabel(containing: "No steps yet", in: app).exists, "settingsWithRoutines: the seeded routines are not listed")
        case .settingsEmpty:
            try Self.require(app.buttons["newRoutineButton"], "\(screen) did not open")
            // The empty state, not a list left by an earlier test: no routine rows at all.
            XCTAssertFalse(Self.anyLabel(containing: "No steps yet", in: app).exists, "settingsEmpty: routines are listed")
            XCTAssertFalse(Self.anyLabel(containing: "Can't be read", in: app).exists, "settingsEmpty: a damaged routine is listed")
        case .choiceReady, .choicePicker, .guidedConfirmation, .waitingPicker, .unavailableConfirmation,
                 .guidedStep, .guidedWait, .guidedPaused, .guidedRest,
                 .correctedReady, .correctedConfirmation, .idle, .durationWheel, .routineRecovery, .focusRunning, .focusPaused, .waitingForBreak, .cycleComplete:
            break
        }
    }

    /// Any element whose label contains `text`; a row's lines can be merged into its button's label.
    private static func anyLabel(containing text: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

    /// Screenfuls audited at the largest text size.
    static let largestTextParts = 4

    /// The elements each screen is about; each must be on screen during one of the audited parts.
    private static func requiredElements(_ screen: Screen, in app: XCUIApplication) -> [String: XCUIElement] {
        let primary = app.buttons["primaryTimerButton"]
        return switch screen {
        case .guidedStep, .guidedWait, .guidedPaused:
            ["Status": app.descendants(matching: .any)["segmentTime"],
             "Cancel": app.buttons["Cancel and reset"],
             "Pause or resume": app.buttons[screen == .guidedPaused ? "Resume timer" : "Pause timer"]]
        case .guidedRest:
            ["Rest": app.descendants(matching: .any)["guidedRest"], "Cancel": app.buttons["Cancel and reset"]]
        case .routineRecovery:
            ["reason": anyLabel(containing: "The Break routine could not be restored", in: app), "Start": primary]
        case .idle:
            [
                "Ready card": app.descendants(matching: .any).matching(NSPredicate(format: "label BEGINSWITH[c] 'ready'")).firstMatch,
                "Start": primary,
                "Settings": app.buttons["settingsButton"],
            ]
        case .durationWheel:
            ["wheel": app.pickerWheels.firstMatch, "Focus": app.buttons["focusDuration"], "Break": app.buttons["breakDuration"], "Start": primary]
        case .focusRunning, .focusPaused:
            [
                "status card": app.descendants(matching: .any)["activeTimerStatus"],
                "pause or resume": app.buttons.matching(NSPredicate(format: "label IN {'Pause timer', 'Resume timer'}")).firstMatch,
            ]
        case .waitingForBreak:
            ["Start Break": primary, "plain": app.staticTexts["Plain Break"]]
        case .choiceReady:
            ["routine": app.buttons["routinePickerButton"]]
        case .choicePicker, .waitingPicker:
            ["None": anyLabel(containing: "Plain Break, countdown only", in: app),
             "reason": anyLabel(containing: "Needs 3 min 1 sec", in: app)]
        case .guidedConfirmation, .unavailableConfirmation:
            ["Change": app.buttons["changeRoutineButton"], "start": primary]
        case .correctedReady, .correctedConfirmation:
            ["correction": anyLabel(containing: "Plain Break has been selected", in: app)]
        case .cycleComplete:
            ["Restart": app.buttons["Restart"], "Done": app.buttons["doneButton"], "Settings": app.buttons["settingsButton"]]
        case .settingsWithRoutines:
            [
                "Edit": app.buttons["Edit Desk stretches"],
                "a routine": app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Desk stretches'")).firstMatch,
                "the damaged routine": app.buttons.matching(NSPredicate(format: "label BEGINSWITH 'Morning set'")).firstMatch,
                "New Break routine": app.buttons["newRoutineButton"],
            ]
        case .settingsEmpty:
            ["New Break routine": app.buttons["newRoutineButton"], "Sounds and vibration": app.buttons["cuesRow"], "Help": app.buttons["helpRow"], "About": app.buttons["aboutRow"]]
        case .help:
            [
                "first section": app.staticTexts["Focus and Break"],
                "routines": app.staticTexts["Break routines"],
                "example": app.staticTexts["Try a one-minute routine"],
                "step": anyLabel(containing: "Look into the distance", in: app),
                "final wait": anyLabel(containing: "even the last one", in: app),
            ]
        case .about:
            [
                "name and version": Self.anyLabel(containing: "FocusTimer, Version", in: app),
                "data note": app.staticTexts["Your timers and routines stay on this iPhone. No account, no tracking."],
            ]
        case .cues:
            [
                "step sound": app.switches["stepSoundSwitch"],
                "step vibration": app.switches["stepVibrationSwitch"],
                "repetition": app.switches["repetitionVibrationSwitch"],
                "wait": app.switches["waitVibrationSwitch"],
                "rest": app.switches["restVibrationSwitch"],
                "note": anyLabel(containing: "These play only while", in: app),
            ]
        case .routinePage:
            ["name": app.textFields["routineNameField"], "Delete": app.buttons["Delete Break routine"]]
        case .newRoutine:
            ["name": app.textFields["newRoutineNameField"], "Add step": app.buttons["addStepButton"], "Cancel": app.buttons["Cancel"]]
        case .routineEditor:
            [
                "a step": app.buttons.matching(identifier: "stepRow").firstMatch,
                "Add step": app.buttons["addStepButton"],
                "Total": app.descendants(matching: .any)["routineTotal"].firstMatch,
                "Repeat routine": app.switches["repeatRoutine"].firstMatch,
                "Edit": app.buttons["editStepsButton"],
            ]
        case .stepEditor:
            [
                "name": app.textFields["stepNameField"],
                "Duration": app.buttons["durationField"],
                "Wait after each": app.buttons["waitField"],
            ]
        case .newStep:
            ["name": app.textFields["stepNameField"], "Duration": app.buttons["durationField"]]
        }
    }

    /// I63: after a swipe, a list row can stop half under the navigation bar, where the audit reports its text without
    /// naming it. Drag the list up slowly, without momentum, until the row that straddles the bar's lower edge is wholly
    /// above it, so every part starts on a row boundary. Upward, so the end of the list stays in view: there the drag
    /// cannot move the list. Section headers count as rows too. A short drag is lost in the list's touch slop (I63: a
    /// 10-point drag left "1 min 10 sec" under the bar), so each move goes past the target and comes back.
    private static func settleRows(in list: XCUIElement, app: XCUIApplication) {
        guard let bar = app.navigationBars.allElementsBoundByIndex.last(where: { $0.exists && $0.frame.height > 0 }) else { return }
        let edge = bar.frame.maxY
        let overshoot: CGFloat = 60
        for _ in 0..<3 {
            let rows = list.cells.allElementsBoundByIndex + list.staticTexts.allElementsBoundByIndex
            guard let row = rows.first(where: { $0.frame.minY < edge - 1 && $0.frame.maxY > edge + 1 }) else { return }
            let distance = row.frame.maxY - edge + 2
            let start = list.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.8))
            let past = start.withOffset(CGVector(dx: 0, dy: -(distance + overshoot)))
            start.press(forDuration: 0.1, thenDragTo: past, withVelocity: .slow, thenHoldForDuration: 0.3)
            past.press(forDuration: 0.1, thenDragTo: past.withOffset(CGVector(dx: 0, dy: overshoot)),
                       withVelocity: .slow, thenHoldForDuration: 0.5)
        }
    }

    /// I63: whether the front sheet is at half height (the picker's medium detent): its navigation bar starts in the
    /// lower part of the window, rather than at the top as at full height.
    private static func isHalfHeightSheet(in app: XCUIApplication) -> Bool {
        guard let bar = app.navigationBars.allElementsBoundByIndex.last(where: { $0.exists && $0.frame.height > 0 }) else { return false }
        return bar.frame.minY > app.windows.firstMatch.frame.height / 3
    }

    /// I63: whether the element is wholly on screen: it can be hit (not hidden or clipped by the area that scrolls it),
    /// lies inside the window, and is not partly under a navigation bar, whose blurred edge covers rows scrolled up to
    /// it. A bar's own buttons are on screen, also when a sheet's bar sits over the bar of the page behind it. Reports
    /// on other elements depend on where a swipe stopped (I30) and are skipped; they are measured on screen in another
    /// part.
    private static func isWhollyOnScreen(_ element: XCUIElement, in app: XCUIApplication) -> Bool {
        guard element.exists, element.isHittable else { return false }
        let frame = element.frame
        guard app.windows.firstMatch.frame.contains(frame) else { return false }
        let bars = app.navigationBars.allElementsBoundByIndex.map(\.frame)
        if bars.contains(where: { $0.contains(frame) }) { return true }
        return !bars.contains { $0.intersects(frame) }
    }

    /// Issues the app cannot fix, each with its reason here. The user approved each one in I63, after it was revisited
    /// with screenshots at both sizes (see specs/ios/phases/I63-accessibility-fixes.md). Return true to allow one.
    private static func isAllowed(_ issue: XCUIAccessibilityAuditIssue, in app: XCUIApplication) -> Bool {
        // I28: the audit flags the header subtitle for contrast, sometimes without naming the element. The subtitle is
        // dark grey on cream, well above 4.5:1 by the palette's own measurement, so the audit's reading is wrong. I63
        // found the same with iOS's scroll edge effect hidden; the unnamed report on Focus running and paused turned
        // into the named one when the disabled steppers were hidden. Approved exception, kept as broad as before
        // (user, I63, 2026-12-21). Caution: the no-element branch lets through ANY unidentified contrast issue, not
        // only the subtitle. Contrast issues that name another element still fail.
        if issue.auditType == .contrast, issue.element == nil || issue.element?.label == "Run Focus, confirm, then run Break." {
            return true
        }
        // I38: the navigation bar's buttons (Done, Cancel, Save) are drawn by iOS, which keeps their size and offers
        // the Large Content Viewer on a long press instead of growing them with Dynamic Type. Approved (user, I63).
        // I56: a step's sheet sits over Settings, so its own bar is not the first one; any bar holding the button counts.
        if issue.auditType == .dynamicType, let element = issue.element, element.elementType == .button,
           app.navigationBars.allElementsBoundByIndex.contains(where: { $0.frame.contains(element.frame) }) {
            return true
        }
        // I56: the audit reports the editor's conditionally shown rows (Total, Wait after each, Duplicate and Delete, the
        // line under Step length) as not changing size, with only the general reason ("User will not be able to change
        // the font size of this SwiftUI.AccessibilityNode"). Screenshots at accessibility sizes show their text growing
        // like the rows beside it, which are built the same way but always shown and are not reported; removing their
        // semibold weight did not change the report, nor did an explicit font in I63. A time value is the Total's or the
        // wait's, such as "2 min 10 sec", "2 sec", or "3 min" (I60's short words). I55: the same report on the Help and About rows, only when Settings
        // lists routines above them; with no routines the same rows pass. Both approved exceptions (user, I63, 2026-12-21).
        if issue.auditType == .dynamicType, let element = issue.element,
           ["Total", "Wait after each", "Duplicate step", "Delete step", "Help", "About"].contains(element.label)
            || element.identifier == "stepMessage"
            || (element.elementType == .staticText
                && element.label.wholeMatch(of: /\d+ (min|sec)( \d+ sec)?/) != nil
                && (app.buttons["waitField"].exists || app.descendants(matching: .any)["routineTotal"].exists)) {
            return true
        }
        // WCAG exempts inactive controls from contrast (approved, user, I63). I38's Save is unavailable while the new routine has no name,
        // which is how the audit sees it, but the navigation bar reports it as enabled, so the rule is checked here.
        if issue.auditType == .contrast, let element = issue.element, element.elementType == .button, element.label == "Save",
           app.textFields["newRoutineNameField"].exists, let field = app.textFields["newRoutineNameField"].value as? String, field.isEmpty || field == "Desk stretches" {
            return true
        }
        // I56: the same for the step editor's Save, unavailable while the step can't be saved, which the line under
        // Step length then explains.
        if issue.auditType == .contrast, let element = issue.element, element.elementType == .button, element.label == "Save",
           app.textFields["stepNameField"].exists, app.staticTexts["stepMessage"].exists {
            return true
        }
        // I56: on a new step the audit reports "Potentially inaccessible text" without naming an element. It comes from
        // the word "Once" beside the Repeat stepper, which the stepper reads as its value: the report goes away when the
        // count shows "1 ×", but stays with "Once" in either weight and with the stepper as its only label. "Once" is the
        // agreed I37 wording. Approved exception, keeping "Once" (user, I63, 2026-12-21).
        if issue.auditType == .elementDetection, issue.element == nil, app.textFields["stepNameField"].exists,
           (app.steppers["repeatStepper"].value as? String) == "Once" {
            return true
        }
        // WCAG exempts inactive controls from contrast: the Start button is disabled while a timer runs.
        if issue.auditType == .contrast, let element = issue.element, element.elementType == .button, !element.isEnabled {
            return true
        }
        return false
    }

    /// Launch arguments that set the saved configuration and timer for one launch. A phase that ended before
    /// launch shows its end screen once, which is how the waiting and completed screens are reached.
    static func seed(_ screen: Screen) -> [String] {
        let now = Date().timeIntervalSinceReferenceDate
        let cycle = UUID().uuidString
        let damagedID = UUID().uuidString
        var state: [String: Any] = switch screen {
        case .guidedStep, .guidedWait, .guidedRest:
            ["phase": "runningB", "paused": false, "cycleID": cycle,
             "endTimestamp": now + (screen == .guidedRest ? 120 : screen == .guidedWait ? 235 : 295)]
        case .guidedPaused:
            ["phase": "runningB", "paused": true, "remainingSeconds": 295, "cycleID": cycle]
        case .routineRecovery:
            ["phase": "runningB", "paused": true, "remainingSeconds": 75, "cycleID": cycle, "activeRoutineID": damagedID]
        case .idle, .durationWheel, .choiceReady, .choicePicker, .correctedReady: ["phase": "idle", "paused": false]
        case .focusRunning: ["phase": "runningA", "endTimestamp": now + 750, "paused": false, "cycleID": cycle]
        case .focusPaused: ["phase": "runningA", "paused": true, "remainingSeconds": 750, "cycleID": cycle]
        case .waitingForBreak, .waitingPicker, .guidedConfirmation, .unavailableConfirmation, .correctedConfirmation: ["phase": "runningA", "endTimestamp": now - 5, "paused": false, "cycleID": cycle]
        case .cycleComplete: ["phase": "runningB", "endTimestamp": now - 5, "paused": false, "cycleID": cycle]
        case .settingsWithRoutines, .settingsEmpty, .routinePage, .newRoutine, .routineEditor, .stepEditor, .newStep, .help, .about, .cues:
            ["phase": "idle", "paused": false]
        }
        var config: [String: Any] = ["durationASeconds": 25 * 60, "durationBSeconds": 5 * 60]
        // Every launch states its routines, because a missing argument would read whatever an earlier test saved in
        // the app's container. Settings screens with routines get two and one entry this version cannot read.
        let routines: [[String: Any]] = switch screen {
        case .guidedStep, .guidedWait, .guidedPaused, .guidedRest:
            [["id": UUID().uuidString, "name": "Desk stretches", "steps": [
                ["name": "Stretch your neck", "durationSeconds": 60, "repeatCount": 2, "waitSeconds": 25],
                ["name": "Shoulders up", "durationSeconds": 10, "repeatCount": 1, "waitSeconds": 0]
            ]]]
        case .choiceReady, .choicePicker, .guidedConfirmation, .waitingPicker, .unavailableConfirmation:
            [("Morning stretches for shoulders, neck and forearms", 120), ("Exact fit", 180), ("Too long", 181)].map { name, seconds in
                ["id": UUID().uuidString, "name": name, "repeats": seconds == 120, "steps": [
                    ["name": "Stretch", "durationSeconds": seconds, "repeatCount": 1, "waitSeconds": 0] as [String: Any]
                ]] as [String: Any]
            }
        case .correctedReady, .correctedConfirmation:
            []
        case .routineRecovery:
            [["id": damagedID, "name": "Morning set", "steps": [["kind": "video"]]]]
        case .settingsWithRoutines, .routinePage, .newRoutine:
            [
                ["id": UUID().uuidString, "name": "Desk stretches", "steps": [] as [Any]],
                ["id": UUID().uuidString, "name": "Eye rest", "steps": [] as [Any]],
                ["id": UUID().uuidString, "name": "Morning set", "steps": [["kind": "video"]]],
            ]
        case .routineEditor, .stepEditor, .newStep:
            [
                ["id": UUID().uuidString, "name": "Desk stretches", "steps": [
                    ["name": "Stretch your neck, move it back to the max and hold", "durationSeconds": 5, "repeatCount": 10, "waitSeconds": 2],
                    ["name": "Shoulders up", "durationSeconds": 3, "repeatCount": 10, "waitSeconds": 0],
                    ["name": "", "durationSeconds": 30, "repeatCount": 1, "waitSeconds": 0],
                ] as [Any]],
            ]
        case .idle, .durationWheel, .focusRunning, .focusPaused, .waitingForBreak, .cycleComplete, .settingsEmpty, .help, .about, .cues:
            []
        }
        switch screen {
        case .guidedStep, .guidedWait, .guidedPaused, .guidedRest:
            config["breakRoutineID"] = routines[0]["id"]
            state["activeRoutineID"] = routines[0]["id"]
            state["namedRoutineID"] = routines[0]["id"]
        case .choiceReady, .choicePicker, .guidedConfirmation, .waitingPicker, .unavailableConfirmation:
            config["breakRoutineID"] = routines[screen == .unavailableConfirmation ? 2 : 0]["id"]
            config["durationBSeconds"] = 180
        case .correctedReady, .correctedConfirmation:
            config["breakRoutineID"] = UUID().uuidString
        default: break
        }
        if state["phase"] as? String == "runningA" { state["namedRoutineID"] = config["breakRoutineID"] }
        return ["-debugSecondsPerMinute", "60", "-config", plistData(config), "-state", plistData(state), "-schemaVersion", plistData(6),
                "-routines", plistData(routines), "-cues", plistData([String: Any]())]
    }

    /// JSON, as the app saves it, written as an old-style property-list data literal for the argument domain.
    static func plistData(_ value: Any) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: value, options: [.fragmentsAllowed])) ?? Data()
        return "<" + data.map { String(format: "%02x", $0) }.joined() + ">"
    }
}
