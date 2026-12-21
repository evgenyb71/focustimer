# I30 — Reliable accessibility audits

Status: verified

## Goal

Make the accessibility audits in `scripts/test.sh --allui` trustworthy, so I63 can fix real defects from a known baseline. Start from the [app-wide audit findings from I53](I53-help-example.md#app-wide-audit-findings-for-i30), including the test fault that stopped the largest-size run at the Ready routine picker.

The [roadmap](../roadmap.md) exit check: a failure on one screen no longer stops the checks on the others, and both text sizes reach every intended screen. The spec records which screens each size reached and a reproducible baseline, with test faults separated from confirmed app defects.

## Decisions

- **Isolation: catch per screen (user, 2026-12-21).** Keep the two audit tests, one per text size. Each screen runs in its own named activity with a fresh launch. A failure on that screen is recorded and the loop moves on to the next screen. The run reports which screens each size reached.
- **Reproducible baseline: two identical runs (user, 2026-12-21).** Run `scripts/test.sh --allui` twice on iPhone 17 Pro, iOS 26.5. Both runs must reach the same screens and give the same reports. A report that differs between the runs is a test fault, to be fixed or explained here.
- **Confirmed defect: named element plus screenshot (user, 2026-12-21).** A report counts as a confirmed app defect only when it names the element and an attached screenshot shows the problem. Where the audit names no element, as on the guided screens, the test adds what is needed to identify it. A report without both pieces of evidence is recorded as unconfirmed and passed to I63 to investigate.
- **No app changes.** Confirmed defects and existing allowances stay for I63. I30 changes only the UI tests and, if needed, `scripts/test.sh`. Worth revisiting only if a fault cannot be separated from a defect without touching the app.

## Non-goals

No fixes to app layout, text or colour. No removal or widening of the existing audit allowances, which I63 revisits. No new screens in the audit and no VoiceOver walkthrough (I29).

## Plan

- [x] Run each screen in its own activity, record a failure and continue with the next screen at both text sizes.
- [x] Fix the largest-size scrolling fault, where returning to the top closes the routine picker sheet, and any other test fault the runs reveal on sheets and pushed pages.
- [x] Collect evidence for each remaining report: a screenshot, and the element tree for each report that names no element (guided step, wait and pause). Identifying those elements is carried into I63 (Codex review).
- [x] Run `scripts/test.sh`, `scripts/test.sh --ui` and `scripts/test.sh --allui` twice; confirm that both sizes reach every screen in both runs.
- [x] Record the baseline: screens reached at each size, test faults fixed, confirmed defects and unconfirmed reports for I63.
- [x] Record results, mark the phase verified, move I30 to Completed and update the tech stack and [architecture guide](../architecture.md) if the audit's structure changed. Hand I63 its list in the roadmap row.
- [x] Open [PR #37](https://github.com/evgenyb71/focustimer/pull/37) with this spec and the validation.
- [x] Record review findings and rerun the affected checks after any fix.

## Checks

**Agent-run.** `scripts/test.sh` and `scripts/test.sh --ui` stay green; the UI tests changed, but the screen flows must not. `scripts/test.sh --allui` twice on iPhone 17 Pro, iOS 26.5, with the screens reached and the reports compared between the runs.

**User-reported.** None: the app does not change (user, 2026-12-21). The user reviews the baseline in the PR.

Unverified in this phase: VoiceOver use (I29), any device behavior, and whether unconfirmed reports are real defects (I63).

## Results

### What changed in the tests

- **Isolation.** Each screen runs on its own launch inside its own activity. A screen that does not load, does not open, or closes part way throws a stop, which records a failure with a screenshot and the element tree, and the loop goes on. Each size ends with an `AUDIT-SUMMARY` line in the log listing the screens reached and any that stopped. A screen that stays open but never brings one of its required elements into view is listed as incomplete, not reached (Codex review); Apple's audit reports alone do not make a covered screen unreached.
- **Test faults fixed.**
  - The routine pickers, Settings with routines, the routine editor and both step forms are sheets. Swiping back to the top closed them at the largest size, so they now relaunch for each part instead of swiping. This was the I53 stop at the Ready picker.
  - At the largest size, Settings and the routine editor build rows only once they come into view. Opening Settings waited for New Break routine, below the fold, and New Break routine and Add step could not be tapped. Settings now waits for its navigation bar, and both buttons are scrolled into view first.
  - At the largest size the step editor was audited in one part, so Wait after each was never on screen. It is now audited in several parts, like the other editors. Its form is found by position, because a query through the name field stops matching once that field scrolls away. It waits up to three seconds for Save before treating the sheet as closed: in one run of three it stopped there without it.
  - The guided screens have no scroll view at the default size, so the "screen closed" check applies only to screens audited in several parts.
- **Evidence.** Every report the audit does not allow is logged as `AUDIT REPORT` with Apple's detailed description and has a screenshot attached; a report without an element also has the element tree. Allowed reports are logged as `AUDIT allowed`.
- No allowance was added, removed or widened, and the app did not change.

### Baseline (agent-run, 2026-12-21)

Two `scripts/test.sh --allui` runs on iPhone 17 Pro, iOS 26.5, with the same configuration. Their screen reach is complete and the same; their report sets differ only as listed below. Both reached **26 of 26 screens at both sizes**: idle, guidedStep, guidedWait, guidedPaused, guidedRest, routineRecovery, focusRunning, focusPaused, waitingForBreak, choiceReady, choicePicker, guidedConfirmation, waitingPicker, unavailableConfirmation, correctedReady, correctedConfirmation, cycleComplete, settingsWithRoutines, settingsEmpty, routinePage, newRoutine, routineEditor, stepEditor, newStep, help and about. Both runs give these reports, which still fail the two audit tests:

| Screens | Size | Report | Element | Status |
| --- | --- | --- | --- | --- |
| Routine picker, Ready and waiting | Default and largest | Text clipped | “Plain Break, countdown only” | Unconfirmed: the screenshots show the whole text, on one line at the default size and wrapping over three lines at the largest. |
| Guided step, wait and pause | Default | Text clipped, once | None | Unconfirmed: nothing is clipped in the screenshot. |
| Guided step, wait and pause | Largest | Text clipped, seven or eight in each audited part | None | Unconfirmed: the screenshots show no clipping. The element tree shows the step, repetition and Next step in a scroll area inside the card that ends above the step time, so Next step is out of view; the reports probably concern text in that scroll area. |
| Settings with routines | Default | Dynamic Type partly unsupported | The damaged routine's “Morning set” and “Can't be read” | Unconfirmed: at the largest size both visibly grow and wrap, like the other rows. |

**Confirmed app defects: none.** No report both names its element and shows the problem in a screenshot, so every report above goes to I63 as unconfirmed, to investigate.

**Reports that differ between runs (test faults, explained, not fixed).** Each depends on where a swipe happens to stop. They are not counted as defects.

- Guided pause at the largest size: “Contrast failed” on “Shoulders up”, in run A and an earlier run, not in run B. In the screenshot the Next step line is scrolled out of the card's inner area and not drawn, so the audit measured hidden text.
- Routine editor at the largest size, part 2: “Text clipped” and “Dynamic Type unsupported” without an element; Settings with routines at the largest size: “Dynamic Type partly unsupported” without an element. In run A, not run B. The screenshots show a row half under the blurred top edge of the list behind the navigation bar.
- The number of unnamed guided reports varies (21 to 32 per screen) because it repeats in every audited part; the screens and kind are the same.

### Checks

Agent-run on iPhone 17 Pro, iOS 26.5:

```text
scripts/test.sh
FocusTimer on iPhone 17 Pro, iOS 26.5: total 408, passed 408, failed 0, skipped 0, expected failures 0
PASSED

scripts/test.sh --ui
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 13, passed 12, failed 0, skipped 0, expected failures 1
PASSED

scripts/test.sh --allui   (run A, then run B)
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 15, passed 12, failed 2, skipped 0, expected failures 1
FAILED: xcodebuild exit 65
```

In both `--allui` runs the two failures are the audit tests, failing on the reports in the baseline above; all 13 flow tests pass. A first `--ui` attempt straight after the unit tests could not start the test runner (“Busy”, “Application failed preflight checks”) and ran no test; the rerun passed.

User-reported: none, as agreed; the app did not change.

### Limitations

- `--allui` still fails until I63 resolves or accepts the unconfirmed reports.
- The audit cannot name the element behind the unnamed guided reports; the evidence points at the card's inner scroll area but does not prove it. Identifying it is carried into I63.
- VoiceOver use (I29) and device behavior are unverified.

### PR review

Codex reviewed [PR #37](https://github.com/evgenyb71/focustimer/pull/37) on 2026-12-21. Both findings are fixed.

- **Medium: incomplete coverage counted as reached.** A screen whose required element never came into view failed the test but was still listed as reached in `AUDIT-SUMMARY`. Such a screen now throws `AuditIncomplete` and is listed as `incomplete`, separately from stopped screens. Apple's audit reports still do not affect reach. Checked with a temporary copy that required an element missing from the idle screen, at the default size: the summary read `reached 25 of 26 … | incomplete: idle`, every later screen ran, and the file was then restored unchanged.
- **Low: the records overstated the evidence.** The plan step now says that evidence was collected and element identification moves to I63. The roadmap calls the runs two runs with the same configuration rather than identical, and the I63 row adds identifying the unnamed guided element.

Rerun after the fix (agent-run): `scripts/test.sh --allui` gave `total 15, passed 12, failed 2, skipped 0, expected failures 1`. It reached 26 of 26 screens at both sizes with none incomplete. All 13 flow tests passed, and the two audit tests failed on the same baseline reports. The routine editor's scroll-dependent reports were present, as in run A. The unit tests were not rerun, because the change touches only the UI test target.
