# I63 — Fix accessibility defects and remove audit allowances

Status: verified (agent-run checks; the user skipped the simulator check)

## Goal

Make `scripts/test.sh --allui` pass, so the accessibility audits act as a regression check for I21. Start from the [I30 baseline](I30-reliable-audits.md#baseline-agent-run-2026-12-21). It confirmed no defect, but left four unconfirmed reports, three reports that depend on scroll position, and the existing allowances.

The [roadmap](../roadmap.md) exit check is in four parts:

- Investigate the unconfirmed reports, including the element behind the unnamed guided reports.
- Fix the defects this confirms.
- Revisit every existing allowance, aiming to remove each one: the [I28](I28-accessibility-audit.md) subtitle and unidentified contrast, the [I56](I56-routine-editor.md#results) conditional editor rows, [Help and About](I55-help-about.md#results) when routines are listed, the two [I39](I39-guided-break-execution.md#results) Repeat labels, and "Once" on a new step. Any remaining exception is documented and approved by the user.
- Add a permanent test for the [I62 layout fixes](I62-guided-break.md#pr-review-fixes-2026-12-16): a short step followed by a 200-character step at a larger text size.

## Decisions

- **Exit state: `--allui` passes (user, 2026-12-21).** Each report ends one of three ways: fixed in the app, removed as a test fault, or kept as an exception the user approved, with its reason in the test. Two consecutive `--allui` runs must pass.
- **Scroll-dependent reports: skip elements not fully on screen (user, 2026-12-21).** As a general test rule, the audit ignores a report whose named element is not fully visible when it is measured, and makes its scroll positions as stable as it can. Reports that name no element are still investigated. This is a test rule, not an exception for the app.
- **Exceptions: approved one by one, with evidence (user, 2026-12-21).** For each proposed exception, the agent shows the report, screenshots at both sizes and what was tried. The user approves or rejects it before it goes into the test. A rejected exception must be fixed.
- **Proof of a defect:** as in I30, the report must name its element and a screenshot must show the problem.
- **App changes:** where a fix changes a screen's layout or text, that screen's design is reviewed with the user first and recorded as approved, updated or redesigned, before any code ([rule](../design/README.md#design-review-before-building)).

## Non-goals

No new screens or features. No VoiceOver walkthrough (I29) and no device checks. No change to timing, storage or notifications.

## Plan

- [x] Investigate each unconfirmed I30 report and identify the element behind the unnamed guided reports. Classify each as a defect, a test fault or a false positive.
- [x] Add the general test rule that skips elements not fully on screen, and make the scroll positions stable.
- [x] Revisit each existing allowance: remove it, or prove it is still needed.
- [x] Review the design of each screen whose layout or text must change, with the user, before coding. None did: the fixes change no layout or text.
- [x] Fix the confirmed defects in the app.
- [x] Present each proposed exception to the user with its evidence. Record approvals and fix what is rejected.
- [x] Add the permanent I62 layout test: a short step, then a 200-character step, at a larger text size.
- [x] Run `scripts/test.sh`, `scripts/test.sh --ui`, and `scripts/test.sh --allui` twice; both `--allui` runs must pass.
- [x] If the app changed: update the design folder's statuses and entries and [recapture the built screens](../design/built-app.md#refreshing). Not needed: the app changed, but no screen looks different.
- [x] Record results, mark the phase verified, move I63 to Completed, and update the mission, tech stack and [architecture guide](../architecture.md) where they change.
- [x] Open a PR with this spec, the validation, and screenshots of any changed screen.
- [x] Record review findings and rerun the affected checks after any fix.

## Checks

**Agent-run.** `scripts/test.sh` whenever Swift changes. `scripts/test.sh --ui` whenever a screen, text or the tests change. Two consecutive passing `scripts/test.sh --allui` runs on iPhone 17 Pro, iOS 26.5. Screenshots of each changed screen at the default and largest text size.

**User-reported in the Xcode simulator (user, 2026-12-21).** Only if the app changes: each changed screen at the default and the largest text size. If only the tests change, there is no user check.

Unverified in this phase: VoiceOver use (I29), device behavior, and accessibility outside Apple's automated audit.

## Results

### Findings and fixes (agent-run, 2026-12-21)

Investigated one screen at a time with `TEST_RUNNER_AUDIT_SCREENS` (and `TEST_RUNNER_AUDIT_SCREENSHOTS=1` for a screenshot of every part), changing one thing per run. No report proved a defect a user can see; two were real measurement faults in the app's layout, fixed without a visible change.

- **Guided step, wait and pause: "Text clipped" without an element. Fixed in the app, no visible change.**
  - At accessibility sizes the step panel was measured inside a `ViewThatFits` with a single candidate, and the audit reported every text in it, seven or eight per part. That size now draws its one layout directly.
  - At the default size, one remaining report came from the "Break remaining" row. Its time carried a spoken label inside a combined element, so the audit measured "4 minutes, 50 seconds" against the width of "4:50". The row now has one label and one value. VoiceOver still reads "Break remaining, 4 minutes, 50 seconds".
  - Screenshots before and after are the same, so no design review was needed and the built screens were not recaptured.
- **Reports that depend on scroll position. Fixed in the test.**
  - A report on a named element that is not wholly on screen is skipped and logged as `AUDIT off-screen`. Examples are "Shoulders up" scrolled out of the guided card and rows half under the navigation bar. A navigation bar's own buttons count as on screen.
  - In the sheets audited in parts, rows and section headers are settled after each swipe so none straddles the bar's lower edge, where the audit reports their text without naming it. The first full runs still stopped on "1 min 10 sec" in the routine editor and the "Name or description" header in a new step: a 10-point drag was lost in the list's touch slop, and headers were not counted. The settle now overshoots and comes back, up to three times.
- **I28 subtitle contrast.** Hiding iOS's scroll edge effect changed nothing. On Focus running and paused, hiding the disabled steppers turned the unnamed report into the named subtitle report.
- **Damaged Settings row and "Dynamic Type partially unsupported" rows.** `fixedSize`, a plain button style and an explicit font changed nothing. Every screenshot at the largest size shows these rows grown. Changing the text size live in the simulator could not show the rows reliably: the test runner crashed once, and the list jumped to the top.
- **Permanent I62 layout test.** `testLongNextStepKeepsTheCurrentStepInPlace`, in `AccessibilityLayoutTests.swift` (part of the accessibility suite since the PR review), opens a paused Guided Break at the largest non-accessibility size, once with a short next step and once with a 200-character one. The current step's instruction and timer keep their place and size, and the long preview can be scrolled to its end. With the I62 fix removed it fails ("the current step changed size").

### Exceptions approved by the user (user, 2026-12-21)

Each was shown with its report, screenshots at both sizes and what was tried. The reasons are in `AccessibilityAuditTests.swift`.

| Exception | Decision |
| --- | --- |
| Routine picker: "Plain Break, countdown only" reported as clipped, only in the half-height sheet | Approved; the half-height sheet stays |
| Damaged routine row in Settings, default size: "Dynamic Type unsupported" | Approved |
| I56 conditional routine editor rows | Kept |
| I39 Repeat labels, default size | Kept |
| I55 Help and About when routines are listed | Kept |
| "Once" on a new step | Kept, wording unchanged |
| I28 subtitle contrast, including unnamed contrast reports | Kept as broad as before, not narrowed |
| Navigation bar buttons (Done, Edit, Cancel, Save) | Kept |
| Contrast of disabled buttons (WCAG exempts inactive controls) | Kept |

### Checks

- `scripts/test.sh` (agent-run, 2026-12-21): FocusTimer on iPhone 17 Pro, iOS 26.5: total 408, passed 408, failed 0.
- `scripts/test.sh --ui` (agent-run, 2026-12-21): total 14, passed 13, failed 0, expected failures 1.
- `scripts/test.sh --allui`, first pair (agent-run, 2026-12-21): both reached 26 of 26 screens at both sizes, and both failed at the largest size on the unnamed routine editor reports (and once on New step) fixed by the settle change above. Five list screens then passed alone at the largest size with no report.
- `scripts/test.sh --allui`, after the settle change (agent-run, 2026-12-21): total 16, passed 15, failed 0, expected failures 1, with all 26 screens reached at both sizes and no report. The next run did not start: the test runner failed at launch with a simulator container error ("Failed to create a bundle instance"), before any test ran. The run after it passed the same way: total 16, passed 15, failed 0, expected failures 1, 26 of 26 at both sizes. These are the two passing runs in a row, with no test run between them.

### User check

- **Skipped (user, 2026-12-21).** The guided step, wait and paused screens at the default and largest text size were not checked in the simulator. The changes are meant to leave them looking the same. The I62 layout test and both full audits pass, but how the screens look and how VoiceOver reads the Break remaining row remain unverified by the user.

### PR review (Codex, 2026-12-21)

All three findings were fixed in the tests. The app did not change.

1. **Unknown names in `AUDIT_SCREENS` (medium).** A typo audited nothing and passed with 0 of 0. Names are now trimmed, and any name that matches no screen fails the run and is listed. With no filter, every screen is still audited.
2. **Picker exception too broad (medium).** "Plain Break, countdown only" is now allowed only while the picker's navigation bar starts below the top third of the window, which is the half-height sheet. At full height the report would fail.
3. **Layout test in the flow suite (low).** The I62 layout test moved from `SettingsFlowTests` to `AccessibilityLayoutTests.swift`, an extension of `AccessibilityAuditTests`. It now runs in `--allui` and is skipped by `--ui`.

Checks after the fixes (agent-run, 2026-12-21):

- The moved layout test passed on its own.
- `choicePicker` and `waitingPicker` were audited at both sizes. Each reached 2 of 2 with no failing report. The picker report was allowed in part 1 (half height), and part 2 (full height) had none.
- `TEST_RUNNER_AUDIT_SCREENS="idle, choicePickr"` failed with "AUDIT_SCREENS names no such screen: choicePickr".
- At the user's request, `--ui` and `--allui` were not rerun after these test-only changes (user, 2026-12-21). The other audit screens and the remaining flow tests are covered by the earlier passing runs, not by a run of this final code.
