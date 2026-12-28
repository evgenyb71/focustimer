import XCTest

/// I63: layout checks at larger text sizes. They extend `AccessibilityAuditTests`, so they run with the audits in
/// `scripts/test.sh --allui` and stay out of the quick `--ui` flow tests (PR #38 review).
extension AccessibilityAuditTests {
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
                let preview = label(containing: "MMM!", in: app)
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

    /// I31: at the largest text size a running or paused plain timer shows its whole countdown without scrolling, also
    /// the longest one, and nothing but the buttons comes before it.
    func testCountdownIsOnScreenAtTheLargestTextSize() {
        for (phase, paused, seconds) in [("runningA", false, 240 * 60), ("runningA", true, 240 * 60), ("runningB", false, 120 * 60), ("runningB", true, 272)] {
            let name = "\(phase) paused=\(paused)"
            let app = XCUIApplication()
            app.launchArguments = Self.plainTimer(phase: phase, paused: paused, seconds: seconds)
                + ["-UIPreferredContentSizeCategoryName", Self.largestTextSize]
            app.launch()
            let status = app.descendants(matching: .any)["activeTimerStatus"].firstMatch
            XCTAssertTrue(status.waitForExistence(timeout: 5), "\(name): no countdown")
            XCTAssertTrue(app.windows.firstMatch.frame.contains(status.frame), "\(name): the countdown is not wholly on screen: \(status.frame)")
            XCTAssertFalse(app.staticTexts["Focus / Break Timer"].exists, "\(name): the title is shown")
            XCTAssertFalse(app.buttons["primaryTimerButton"].exists, "\(name): the disabled Start is shown")
            let focus = app.descendants(matching: .any)["focusDuration"].firstMatch
            XCTAssertTrue(focus.exists && focus.frame.minY >= status.frame.maxY, "\(name): the locked durations are not below the countdown")
            app.terminate()
        }
    }

    /// I31 (PR review): at the largest text size Start and Start Break are reached by scrolling, and tapping them must
    /// bring the whole countdown on screen, not keep the scroll offset.
    func testStartShowsTheCountdownAtTheLargestTextSize() {
        let id = UUID().uuidString
        let routine: [String: Any] = ["id": id, "name": "Morning stretches for shoulders, neck and forearms", "repeats": true,
                                      "steps": [["name": "Stretch", "durationSeconds": 120, "repeatCount": 1, "waitSeconds": 0]]]
        let ready = ["-debugSecondsPerMinute", "60", "-schemaVersion", Self.plistData(6), "-routines", Self.plistData([routine]),
                     "-config", Self.plistData(["durationASeconds": 1500, "durationBSeconds": 300, "breakRoutineID": id]),
                     "-state", Self.plistData(["phase": "idle", "paused": false])]
        for (name, seed) in [("Start", ready), ("Start Break", Self.plainTimer(phase: "waitingForAConfirm", paused: false, seconds: 0))] {
            let app = XCUIApplication()
            app.launchArguments = seed + ["-UIPreferredContentSizeCategoryName", Self.largestTextSize]
            app.launch()
            let start = app.buttons["primaryTimerButton"]
            XCTAssertTrue(start.waitForExistence(timeout: 5), "\(name): did not load")
            let window = app.windows.firstMatch.frame
            for _ in 0..<8 where !window.contains(start.frame) { app.swipeUp() }
            app.swipeUp()
            start.tap()
            let status = app.descendants(matching: .any)["activeTimerStatus"].firstMatch
            XCTAssertTrue(status.waitForExistence(timeout: 5), "\(name): no countdown")
            let pause = app.buttons["Pause timer"]
            // Give a scroll animation time to end.
            _ = pause.wait(for: \.isHittable, toEqual: true, timeout: 3)
            Thread.sleep(forTimeInterval: 1)
            XCTAssertTrue(window.contains(status.frame), "\(name): the countdown is not wholly on screen: \(status.frame)")
            XCTAssertTrue(pause.isHittable && pause.frame.minY >= 40, "\(name): Pause is not on screen: \(pause.frame)")
            app.terminate()
        }
    }

    /// I31: the wheel works at the largest text size, where it opens below the fold and is scrolled into view.
    func testWheelSetsDurationsAtTheLargestTextSize() {
        let app = XCUIApplication()
        app.launchArguments = Self.plainTimer(phase: "idle", paused: false, seconds: 0, focus: 1, rest: 1)
            + ["-UIPreferredContentSizeCategoryName", Self.largestTextSize]
        app.launch()
        for (id, value) in [("focusDuration", "25 min"), ("breakDuration", "5 min")] {
            let duration = app.buttons[id]
            XCTAssertTrue(duration.waitForExistence(timeout: 5))
            for _ in 0..<4 where !duration.isHittable { app.swipeUp() }
            duration.tap()
            let wheel = app.pickerWheels.firstMatch
            XCTAssertTrue(wheel.waitForExistence(timeout: 5), "\(id): the wheel did not open")
            XCTAssertTrue(wheel.wait(for: \.isHittable, toEqual: true, timeout: 5), "\(id): the wheel is not in view")
            wheel.adjust(toPickerWheelValue: value)
        }
        XCTAssertEqual(app.buttons["focusDuration"].value as? String, "25 minutes")
        XCTAssertEqual(app.buttons["breakDuration"].value as? String, "5 minutes")
    }

    /// I69: every text on Sounds and vibration, and its row in Settings with routines above it, grows with the text
    /// size. Apple's audit reports some of them as not growing, so this measures their height at both sizes.
    func testSoundsAndVibrationTextGrows() {
        let texts = ["Sounds and vibration", "During a Guided Break", "Sound at each new step", "Vibrate at each new step",
                     "Vibrate at each repetition", "Vibrate at each wait", "Vibrate when rest begins", "These play only while"]
        var heights: [[String: CGFloat]] = []
        for size in ["UICTContentSizeCategoryL", Self.largestTextSize] {
            let app = XCUIApplication()
            app.launchArguments = Self.seed(.settingsWithRoutines) + ["-UIPreferredContentSizeCategoryName", size]
            app.launch()
            app.buttons["settingsButton"].tap()
            let row = app.buttons["cuesRow"]
            XCTAssertTrue(app.navigationBars["Settings"].waitForExistence(timeout: 5), "Settings did not open")
            var measured: [String: CGFloat] = [:]
            for text in texts {
                let list = app.collectionViews.firstMatch
                let element = text == texts[0] ? row.staticTexts[text]
                    : app.staticTexts.matching(NSPredicate(format: "label BEGINSWITH %@", text)).firstMatch
                for _ in 0..<8 where !(element.exists && element.isHittable) { list.swipeUp() }
                XCTAssertTrue(element.exists && element.isHittable, "\(text) can't be reached at \(size)")
                measured[text] = element.exists ? element.frame.height : 0
                if text == texts[0] {
                    row.tap()
                    XCTAssertTrue(app.navigationBars[text].waitForExistence(timeout: 5), "the page did not open")
                }
            }
            heights.append(measured)
            app.terminate()
        }
        for text in texts {
            let (normal, largest) = (heights[0][text] ?? 0, heights[1][text] ?? 0)
            print("GROWTH \(text): \(normal) to \(largest)")
            XCTAssertGreaterThan(largest, normal * 2, "\(text) does not grow")
        }
    }

    private static func plainTimer(phase: String, paused: Bool, seconds: Int, focus: Int = 240, rest: Int = 120) -> [String] {
        var state: [String: Any] = ["phase": phase, "paused": paused]
        if phase != "idle" {
            state["cycleID"] = UUID().uuidString
            if paused {
                state["remainingSeconds"] = seconds
            } else {
                state["endTimestamp"] = Date().timeIntervalSinceReferenceDate + Double(seconds)
            }
        }
        return ["-debugSecondsPerMinute", "60", "-config", plistData(["durationASeconds": focus * 60, "durationBSeconds": rest * 60]),
                "-state", plistData(state), "-schemaVersion", plistData(6), "-routines", plistData([Any]())]
    }

    /// A guided Break paused 5 seconds into the first of the named one-minute steps, in a 5-minute Break.
    fileprivate static func pausedGuidedBreak(steps: [String]) -> [String] {
        let id = UUID().uuidString
        let routine: [String: Any] = ["id": id, "name": "Layout", "steps": steps.map {
            ["name": $0, "durationSeconds": 60, "repeatCount": 1, "waitSeconds": 0] as [String: Any]
        }]
        let config: [String: Any] = ["durationASeconds": 25 * 60, "durationBSeconds": 5 * 60, "breakRoutineID": id]
        let state: [String: Any] = ["phase": "runningB", "paused": true, "remainingSeconds": 295, "cycleID": UUID().uuidString,
                                    "activeRoutineID": id, "namedRoutineID": id]
        return ["-debugSecondsPerMinute", "60", "-config", plistData(config), "-state", plistData(state),
                "-schemaVersion", plistData(6), "-routines", plistData([routine])]
    }

    fileprivate func label(containing text: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }
}
