import SwiftUI

/// Screen 28 includes a one-minute example users can enter manually (I53).
struct HelpView: View {
    static var sections: [(title: String, paragraphs: [String])] {
        [
            (String(localized: .helpFocusAndBreakTitle), [String(localized: .helpFocusAndBreakBody)]),
            (String(localized: .helpAlertsTitle), [String(localized: .helpAlertsBody)]),
            (String(localized: .helpRoutinesTitle), [String(localized: .helpRoutinesBody)]),
            (String(localized: .helpExampleTitle), [
                String(localized: .helpExampleCreate),
                String(localized: .helpExampleStep),
                String(localized: .helpExampleTotal),
            ]),
        ]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ForEach(Self.sections, id: \.title) { section in
                    VStack(alignment: .leading, spacing: 6) {
                        Text(section.title)
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        VStack(alignment: .leading, spacing: 12) {
                            ForEach(section.paragraphs, id: \.self) { paragraph in
                                Text(paragraph)
                            }
                        }
                    }
                }
            }
            .foregroundStyle(Palette.primaryText.color)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
        }
        .background(Palette.backgroundTop.color)
        .navigationTitle(Text(.helpTitle))
        .navigationBarTitleDisplayMode(.inline)
        .accessibilityIdentifier("helpPage")
    }
}

/// About (screen 29, I55): the minimum until I58, namely the app's name, its version and build from the bundle,
/// and where the data stays.
struct AboutView: View {
    static var dataNote: String { String(localized: .aboutDataNote) }

    /// "Version 1.0 (1)" from the bundle's version and build; either part is left out if missing.
    static func versionText(info: [String: Any]?) -> String {
        let version = info?["CFBundleShortVersionString"] as? String
        let build = info?["CFBundleVersion"] as? String
        switch (version, build) {
        case let (version?, build?): return String(localized: .aboutVersionBuild(version, build))
        case let (version?, nil): return String(localized: .aboutVersion(version))
        case let (nil, build?): return String(localized: .aboutBuild(build))
        case (nil, nil): return ""
        }
    }

    var body: some View {
        List {
            Section {
                VStack(spacing: 4) {
                    Text(.aboutAppName)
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
        .navigationTitle(Text(.aboutTitle))
        .navigationBarTitleDisplayMode(.inline)
    }
}
