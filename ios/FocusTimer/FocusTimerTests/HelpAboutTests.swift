import Foundation
import Testing
@testable import FocusTimer

/// I55: About's version text, read from the bundle, and Help's agreed sections.
@MainActor
struct HelpAboutTests {
    @Test func versionShowsVersionAndBuild() {
        #expect(AboutView.versionText(info: ["CFBundleShortVersionString": "1.0", "CFBundleVersion": "1"]) == "Version 1.0 (1)")
    }

    @Test func aMissingPartIsLeftOut() {
        #expect(AboutView.versionText(info: ["CFBundleShortVersionString": "1.2"]) == "Version 1.2")
        #expect(AboutView.versionText(info: ["CFBundleVersion": "7"]) == "Build 7")
        #expect(AboutView.versionText(info: [:]) == "")
        #expect(AboutView.versionText(info: nil) == "")
    }

    @Test func theAppBundleHasAVersion() {
        #expect(AboutView.versionText(info: Bundle.main.infoDictionary).hasPrefix("Version "))
    }

    @Test func helpHasTheAgreedSections() {
        #expect(HelpView.sections.map(\.title) == [
            "Focus and Break", "Alerts", "Break routines", "Try a one-minute routine",
        ])
    }
}
