import XCTest

/// I38's Settings flows, driven through the app with routines seeded by launch arguments, as the audit does:
/// creating a routine, renaming it, deleting it after confirming, and removing a damaged entry.
@MainActor
final class SettingsFlowTests: XCTestCase {
    override func setUp() {
        continueAfterFailure = false
    }

    private func launch(routines: [[String: Any]]) -> XCUIApplication {
        let app = XCUIApplication()
        var arguments = [
            "-config", Self.plistData(["durationASeconds": 25 * 60, "durationBSeconds": 5 * 60]),
            "-state", Self.plistData(["phase": "idle", "paused": false]),
            "-schemaVersion", Self.plistData(4),
        ]
        arguments += ["-routines", Self.plistData(routines)]
        app.launchArguments = arguments
        app.launch()
        let settings = app.buttons["settingsButton"]
        XCTAssertTrue(settings.waitForExistence(timeout: 5))
        settings.tap()
        XCTAssertTrue(app.buttons["newRoutineButton"].waitForExistence(timeout: 5))
        return app
    }

    private func row(_ name: String, in app: XCUIApplication) -> XCUIElement {
        app.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }

    func testCreateRenameAndDeleteARoutine() {
        let app = launch(routines: [])

        app.buttons["newRoutineButton"].tap()
        let field = app.textFields["newRoutineNameField"]
        XCTAssertTrue(field.waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["Save"].isEnabled, "Save should wait for a name")
        field.typeText("Desk stretches")
        app.buttons["Save"].tap()
        XCTAssertTrue(row("Desk stretches", in: app).waitForExistence(timeout: 5))

        row("Desk stretches", in: app).tap()
        let name = app.textFields["routineNameField"]
        XCTAssertTrue(name.waitForExistence(timeout: 5))
        name.tap()
        name.typeText(" 2")
        app.navigationBars.buttons.element(boundBy: 0).tap()
        XCTAssertTrue(row("Desk stretches 2", in: app).waitForExistence(timeout: 5))

        row("Desk stretches 2", in: app).tap()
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

    private static func plistData(_ value: Any) -> String {
        let data = (try? JSONSerialization.data(withJSONObject: value, options: [.fragmentsAllowed])) ?? Data()
        return "<" + data.map { String(format: "%02x", $0) }.joined() + ">"
    }
}
