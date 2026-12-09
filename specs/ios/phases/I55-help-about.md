# I55 Help and About

Status: verified

## Goal

Add the second Settings section that I52 agreed: a Help row and an About row, each opening its own page. The pages hold minimal content for now. Final content, checked against Apple's guidance for an App Store app, is a later phase (I58).

Roadmap exit check: both pages are designed with the user first; I52 left them as Settings rows only. Help briefly explains a Focus → Break cycle, alerts, and Break routines, with no seeded data. About shows the app's name, version, and that data stays on the device. Both are reachable from Settings with and without routines. The UI tests and accessibility audit cover the new screens, and the built app screens are recaptured.

## Decisions

User, 2026-12-09:

- **Placeholders now, final content later:** I55 builds the places for Help and About with minimal content. A new phase, I58, updates both before an App Store submission, once the app's features are ready, and checks what Apple expects on such pages.
- **Help layout:** one scrolling page with short headed sections, a few sentences each.
- **About:** the minimum, namely the app's name, its version and build, and one line saying everything stays on this iPhone, with no account or tracking. No links.
- **Checks:** Cmd+U and a walkthrough, listed below. VoiceOver and the largest text size are left to the automated audit, as in I56.
- **Architecture guide (after verification):** the user asked for a docs-only phase, I59, which writes one guide to the app's architecture, UI flows, data flows and storage, and major types for new engineers. It is added to the roadmap in this PR and placed first in Next phases.
- **Translation-ready text (during the PR):** the user asked for a phase, I60, that routes every user-visible text through Apple's localization system (one String Catalog, plurals, formatters), so later translation needs no code changes. English stays the only language. It is added to the roadmap after I59 and before I39.
- **UI test split (during the build):** `scripts/test.sh --ui` now runs only the screen flows, in about two minutes. The accessibility audits, at the default and the largest text size, run only with `--allui`, before an App Store submission. The default-size audit had taken more than half of each `--ui` run, about 156 s of 271 s. `AGENTS.md`, `scripts/test.sh`, and the roadmap's I21 note say so.

Agent decisions, confirmed at the design review (2026-12-09):

- **Help content:** only what works today: the Focus → Break cycle with its explicit Break start, alerts and what happens when they are off, and designing Break routines in Settings. It does not describe choosing or following a routine, which arrives with I40, and promises no future feature.
- **Pages:** both are pushed inside the Settings sheet, like a routine's page, and close with Settings when a cycle starts.
- **Version:** read from the app bundle, so it never needs a manual edit.
- **Interim Settings:** screens 17 and 18 gain the Help and About section, as in the I52 targets 3 and 10. Choosing a routine stays with I40.

## Non-goals

- Final Help and About wording, links, support or privacy pages, and App Store requirements (I58).
- Help for guided Breaks, examples or demo routines (I40, I53).
- Choosing a routine and the None row (I40).

## Plan

Tick an item only when it is done.

- [x] Design review: update screens 17 and 18 with the Help and About section, draw the Help and About pages, and record each screen as approved, updated, or redesigned.
- [x] Add the Help and About section to Settings, with and without routines.
- [x] Build the Help page and the About page as approved.
- [x] Add Swift Testing tests for any logic added, such as the version text; existing tests keep passing.
- [x] Extend the UI tests and accessibility audit to the Help and About pages and the changed Settings.
- [x] Add I58, final Help and About for the App Store, to the roadmap.
- [x] Run `scripts/test.sh` and `scripts/test.sh --ui`; record the output in Results.
- [x] User: run Cmd+U and the walkthrough; record in Results as user-reported.
- [x] Update the design folder (statuses, entries, recaptured built app screens), the tech stack, and the mission.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR with screenshots; fix correctness findings from the Codex review and rerun the affected checks.

## Design review

Round 1, 2026-12-09. User, the same day: every recommendation accepted and every screen approved. Drawn in the [design folder](../design/guided-break.md): board [Help and About](../design/mockups/guided-break/overview-help.svg). The I38 versions of screens 17 and 18 are kept as `17-settings-authoring.I38.svg` and `18-settings-authoring-empty.I38.svg`.

### Topic 1: where Help and About go (screens 17 and 18)

A second section under the routines, with Help and About rows that each open a page inside Settings, as I52 drew in screens 3 and 10. The interim screens keep their routine list as built; only the section is added.

| Option | For | Against |
| --- | --- | --- |
| **A. Pages pushed inside Settings, with Back to Settings** (recommended) | Like a routine's page and the iOS Settings app; closes with Settings when a cycle starts | None found |
| B. Each opens its own sheet | Separate from Settings | A third stacked sheet, and I38 saw console noise from stacked sheets |

Decision: A, accepted.

### Topic 2: Help's text (screen 28)

One page, three short sections, describing only what works today:

- **Focus and Break:** Set how long Focus and Break last, then tap Start. When Focus ends, the timer waits: Break starts only when you tap Start Break, or OK on the Focus alert. When Break ends, Restart begins another cycle and Done finishes.
- **Alerts:** FocusTimer alerts you when Focus or Break ends, even when the app is closed. If alerts are off, turn them on in Settings > Notifications > FocusTimer.
- **Break routines:** Here in Settings you can design Break routines: named lists of short timed steps, such as stretches. A step can repeat, with a wait after each repetition.

Pause, Cancel (×), and the relaunch reset are left out to keep it short. I40 and I58 revise it.

Decision: accepted as drafted.

### Topic 3: About (screen 29)

The app's name, "Version 1.0 (1)" read from the app bundle, and a card: "Your timers and routines stay on this iPhone. No account, no tracking." No icon and no links: the app icon, a support link, and a privacy policy are for I58 to decide.

Decision: accepted.

### Screens to review

| Screen | What to check | Outcome |
| --- | --- | --- |
| [17 Settings, authoring only](../design/guided-break.md#17-settings-authoring-only-i38) (Built in I38) | The Help and About section after the routines | Updated (I55) |
| [18 Settings, no routines](../design/guided-break.md#18-settings-no-routines-i38) (Built in I38) | The same section under New Break routine | Updated (I55) |
| [28 Help](../design/guided-break.md#28-help) | New screen: the text | Approved (new screen) |
| [29 About](../design/guided-break.md#29-about) | New screen: the contents | Approved (new screen) |

## Checks

Agent-run: `scripts/test.sh` and `scripts/test.sh --ui` (the flows only; the audits run with `--allui`).

User-reported, in Xcode:

1. Cmd+U passes.
2. With no routines, Settings shows New Break routine, then Help and About. Each opens its page, and Back returns to Settings.
3. With routines, the same section follows the routine list.
4. Help reads clearly and matches what the app does today. About shows the app's name, version, and the data note.
5. Dropped by the user (2026-12-09): opening Help in Cycle complete, then using the Break alert's Restart. Help and About sit inside Settings, which already closes when a cycle starts (I38).
6. Light and dark appearance look right on both pages.

Stays unverified: check 5 (dropped by the user); VoiceOver and the largest text size by hand (the automated audit covers them); a physical device.

## Results

Agent-run, 2026-12-09, on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 371, passed 371, failed 0, skipped 0, expected failures 0
PASSED
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 5, passed 4, failed 0, skipped 0, expected failures 1
PASSED
```

That is `scripts/test.sh` and the new flows-only `scripts/test.sh --ui`, which took 134 s including the build. The expected failure is I56's tolerated wheel adjust. The unit tests add `HelpAboutTests`: the version text from the bundle, with missing parts left out, and Help's three sections. The UI flows add `testHelpAndAboutOpenFromSettings`, which opens both pages and returns with Back, with and without routines.

The accessibility audit gained the Help and About pages and checks the Settings rows. In a run before the split, the new pages passed at the default size. The only new reports were the Dynamic Type "partially unsupported" ones on the Help and About row labels, and only when routines are listed above them; with no routines the same rows passed. They join I56's accepted allowance, to be removed in I30 (user, 2026-12-07). The audit with that addition has not been rerun, since it now runs only with `--allui`.

User-reported, 2026-12-09: checks 1 to 4 and 6 pass ("All works"). The user did not list the device or OS. Check 5 was dropped as unnecessary, so the closing of Help or About when a cycle starts is not checked by hand; it relies on I38's Settings lock, which closes the whole sheet.

Design folder: screens 17 and 18 are marked Built, with Help and About from I55, and screens 28 and 29 Built (I55). The I38 versions of 17 and 18 stay as Superseded. The Settings screenshots, light and dark, were recaptured with the new section, and Help, About, and About in dark appearance were added, with a temporary UI test that was removed afterwards. The main screens did not change, so they were not recaptured.

Remaining limitations:

- The Dynamic Type allowance for the Help and About rows waits for I30, and the audit with it has not been rerun since it moved to `--allui`.
- Check 5, Help or About closing when a cycle starts, was dropped by the user.
- VoiceOver and the largest text size were not checked by hand; no physical device.

### Review

Codex review of the PR, posted 2026-12-09. It found the app change sound (flows, scope, reuse, and data handling), and raised one test-coverage finding, fixed:

- **[P2] The Help audit never scrolled at the largest text size.** Help was audited as one part, like the other Settings screens. At accessibility XXXL its last section is below the fold, so the audit's check that "Break routines" was brought into view failed. Fixed: Help is now audited in scrolled parts, like the main screens, using its own scroll view (`helpPage`). The other Settings screens stay in one part. The check that both sections were brought into view is kept. The audit stays in `--allui`.

Agent-run after the fix, 2026-12-09, iPhone 17 Pro, iOS 26.5: the largest-text audit, restricted temporarily to the Help case, passed in 49 s with no issues reported, and both sections were brought into view. The restriction was removed afterwards. As Codex suggested, this targeted run is the verification; the full `--allui` suite was not run, and no app code changed, so the unit tests and `--ui` were not rerun.

Codex re-review, posted 2026-12-09: the finding is resolved and there are no new actionable findings; Codex approved the PR for merge. Its own run of the Help case at the largest text size passed on iPhone 17, iOS 26.5.
