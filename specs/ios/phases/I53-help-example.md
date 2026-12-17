# I53 — A one-minute Break example in Help

Status: verified

## Goal

Show how repeats and waits contribute to a routine’s length. The [roadmap](../roadmap.md) exit check passes when a user can follow Help to create a routine manually, see a one-minute total and run it through the final wait in a one-minute Break.

## Decisions

- Put one short example in Settings → Help. The user creates the routine in the existing editor and chooses its name.
- Add one step named “Look into the distance”. Set Duration to 10 seconds, Repeat to 3 and Wait after each to 10 seconds. Explain that the third repetition also ends with a wait. Three rounds of 20 seconds make one minute.
- **Screen 28 updated and approved (2026-12-17).** The new design replaces [I39’s three-section Help](../design/mockups/guided-break/28-help.I39.svg) to show how waits affect the total. The user approved the standard and largest-text mockups. Append “Try a one-minute routine” after Break routines in the same scrolling page. Keep the existing sections. Use three wrapping paragraphs with the approved wording.

  In Settings, tap New Break routine. Name your routine, then tap Add step.

  Name the step “Look into the distance”. Set Duration to 10 seconds, Repeat to 3, and Wait after each to 10 seconds.

  Save the step, then save the routine. Each of the three repeats includes a 10-second wait, even the last one. That adds up to one minute.

## Non-goals

No preloaded routine, automatic creation, demo mode, new Settings action or changes to timing and storage. The broader Help rewrite stays in I58.

## Plan

- [x] Review [Help screen 28](../design/mockups/guided-break/28-help.svg) with the user, including long text and the largest Dynamic Type size. Record the design as approved, updated or redesigned before coding.
- [x] Add the agreed example to Help using localized text and the editor’s field labels. Make the final wait explicit.
- [x] Extend the Help UI flow to check the example. Keep accessibility checks in the audit suite.
- [x] Run the automated checks below and verify the built layout with long text and the largest text size.
- [x] Record the user’s Simulator walkthrough and any limitations.
- [x] Update the [design entries and statuses](../design/README.md) and [recapture affected screens](../design/built-app.md#refreshing).
- [x] Record results, mark the phase verified, move I53 to Completed and update the mission and any affected technical documentation.
- [x] Open [PR #35](https://github.com/evgenyb71/focustimer/pull/35) with this spec, validation and screenshots.
- [x] Record review findings and rerun affected checks after fixes.

## Checks

**Agent-run.** Run `scripts/test.sh`, `scripts/test.sh --ui` and `scripts/test.sh --allui`. Record the outputs. Confirm Help scrolls to the full example without clipping and that the instructions match the editor.

**User-reported in Xcode Simulator.** Read Help, recreate and save the routine, and confirm the total is one minute. Select it for a one-minute Break, finish Focus and start the guided Break. Verify three step-and-wait pairs, with the last 10-second wait ending at Break completion.

Physical-device behavior and a VoiceOver listening pass remain unverified in this phase.

## Results

User-reported in Xcode Simulator on 2026-12-17. The user recreated the routine from Help, confirmed the one-minute total and saw the Break end after the third wait.

Agent-run on iOS 26.5. The unit and UI flow scripts succeeded.

```text
FocusTimer on iPhone 17e, iOS 26.5: total 408, passed 408, failed 0, skipped 0, expected failures 0
Result bundle: /tmp/FocusTimerTests-20261217-161123.xcresult
PASSED
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 13, passed 12, failed 0, skipped 0, expected failures 1
Result bundle: /tmp/FocusTimerUITests-20261217-161204.xcresult
PASSED
```

The existing seconds-wheel check at 60 minutes accounts for the expected failure. Help passed with and without saved routines.

The initial narrow-screen audit dismissed Settings by swiping down. A single forward swipe per pass then kept returning to the same text because the audit reset the scroll position. The corrected Help audit advances from the top to each successive screenful. Both sizes passed in an isolated UI test copy on iPhone 17e. The [captures](../design/built-app.md#one-minute-example-in-help-i53) show the heading, step settings and full final paragraph wrapping and scrolling without clipping.

For a longer-text check, a temporary copy repeated the first sentence of each example paragraph. Both Help audits passed again. The expanded text wrapped through the end at both sizes. This simulates longer translations. No translated build or physical-device VoiceOver session was tested.

The app-wide `scripts/test.sh --allui` run failed outside Help. It reported clipping on guided steps, waits, pause and the pickers, and Dynamic Type issues in Settings with routines. At the largest size the audit lost a collection view during a swipe before reaching Help. This run began before the final Help scrolling fix. The focused runs above cover the corrected Help audit. The app-wide issues remain open for I30. No audit exceptions were added.

```text
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 15, passed 12, failed 2, skipped 0, expected failures 1
Result bundle: /tmp/FocusTimerAllUITests-20261217-161720.xcresult
FAILED: xcodebuild exit 65. Log: /tmp/FocusTimerAllUITests-20261217-161720.log
```

### App-wide audit findings for I30

From the log of the failed run, on iPhone 17 Pro, iOS 26.5. Reports that the audit already allows are left out.

| Screens | Text size | Report |
| --- | --- | --- |
| Guided step, wait and pause (I62) | Default and largest | Text clipped. No element is named, so it is not known whether the clipping is real. |
| Routine picker, when Ready and while waiting (I40) | Default | Text clipped on “Plain Break, countdown only”. |
| Settings with routines | Default | Dynamic Type partly unsupported on the damaged routine's name and “Can't be read”. |

The largest-size run stopped at the Ready routine picker. The audit swipes down to return to the top, and the second swipe closed the sheet, so this is a fault in the test. The screens that follow the Ready picker in the audit's list were not checked at that size in this run: the confirmations, the waiting picker, Cycle complete, Settings, the editors, Help and About. Help passed separately.

### PR review

Claude Code's [review](https://github.com/evgenyb71/focustimer/pull/35) on 2026-12-17 found nothing blocking. It suggested recording the audit findings above, correcting an outdated I53 mention in the design guide, and rewording the I30 roadmap row. All three are done. The fixes are documentation only, so no tests were rerun. For I58, it noted that the example does not say to select the routine and start Focus.
