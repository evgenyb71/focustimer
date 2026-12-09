import SwiftUI

/// Help (screen 28, I55): one page of short sections about what the app does today. It does not describe choosing
/// or following a routine, which arrives with I40; I58 writes the final wording.
struct HelpView: View {
    static let sections: [(title: String, text: String)] = [
        ("Focus and Break",
         "Set how long Focus and Break last, then tap Start. When Focus ends, the timer waits: Break starts only when you tap Start Break, or OK on the Focus alert. When Break ends, Restart begins another cycle and Done finishes."),
        ("Alerts",
         "FocusTimer alerts you when Focus or Break ends, even when the app is closed. If alerts are off, turn them on in Settings > Notifications > FocusTimer."),
        ("Break routines",
         "Here in Settings you can design Break routines: named lists of short timed steps, such as stretches. A step can repeat, with a wait after each repetition."),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ForEach(Self.sections, id: \.title) { section in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(section.title)
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        Text(section.text)
                    }
                }
            }
            .foregroundStyle(Palette.primaryText.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(Palette.backgroundTop.color)
        .navigationTitle("Help")
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("helpPage")
    }
}

/// About (screen 29, I55): the minimum until I58, namely the app's name, its version and build from the bundle,
/// and where the data stays.
struct AboutView: View {
    static let dataNote = "Your timers and routines stay on this iPhone. No account, no tracking."

    /// "Version 1.0 (1)" from the bundle's version and build; either part is left out if missing.
    static func versionText(info: [String: Any]?) -> String {
        let version = info?["CFBundleShortVersionString"] as? String
        let build = info?["CFBundleVersion"] as? String
        switch (version, build) {
        case let (version?, build?): return "Version \(version) (\(build))"
        case let (version?, nil): return "Version \(version)"
        case let (nil, build?): return "Build \(build)"
        case (nil, nil): return ""
        }
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 4) {
                    Text("FocusTimer")
                        .font(.title2.bold())
                        .foregroundStyle(Palette.primaryText.color)
                    Text(Self.versionText(info: Bundle.main.infoDictionary))
                        .foregroundStyle(Palette.secondaryText.color)
                        .accessibilityIdentifier("aboutVersion")
                }
                .frame(maxWidth: .infinity)
                .multilineTextAlignment(.center)
                .accessibilityElement(children: .combine)
                .listRowBackground(Color.clear)
            }
            Section {
                Text(Self.dataNote)
                    .foregroundStyle(Palette.primaryText.color)
            }
            .listRowBackground(Palette.card.color)
        }
        .scrollContentBackground(.hidden)
        .background(Palette.backgroundTop.color)
        .contentMargins(.top, 24, for: .scrollContent)
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }
}
