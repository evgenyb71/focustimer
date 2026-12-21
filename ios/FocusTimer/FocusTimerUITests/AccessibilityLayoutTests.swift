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
                "-schemaVersion", plistData(5), "-routines", plistData([routine])]
    }

    fileprivate func label(containing text: String, in app: XCUIApplication) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }
}
