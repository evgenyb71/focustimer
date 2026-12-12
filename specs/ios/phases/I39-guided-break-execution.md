# I39 Guided Break execution and recovery

Status: verified

## Goal

Run a routine once or repeatedly within a Break. Add the repeat setting and cancellation notices now. Prepare the [I61 designs](I61-guided-break-design-review.md#handoff) for I40.

[Roadmap exit check](../roadmap.md#stage-2-guided-break): progression, waits, pause, resume, cancel and rest work through segment boundaries, suspension, relaunch, clock changes and damaged saved state. Record manual lifecycle checks. Focus and plain Break still work with the agreed clock-change rule.

## Decisions

User, 2026-12-12:

- **Repeat routine** is saved per routine, off for new and existing routines. Hide the switch whenever the routine has no steps (23). Once a step exists, place it below the total and above Delete, with “Repeat until the Break ends.” A complete run must fit even when enabled. Settings still makes no fit checks.
- **Off** runs once, then rests unless the routine fits exactly. **On** starts another run immediately after the last segment, including any final wait. Stop at the Break deadline even mid-step. A 3:20 routine in 15:00 runs four times plus 1:40 of run 5. At an exact boundary, completion wins.
- **Pause** freezes both times. Resume continues the same run, step, repetition, wait or rest from the exact time left. Recover the current segment directly without replay. Keep [I54’s no-copy decision](I54-routine-model.md) and editing lock.
- **Clock cancellation.** A detected clock change resets every non-idle state, including paused timers, Focus complete awaiting confirmation and Cycle complete. Cancellation takes priority even when activation already reconciled the timer to an end screen. Handle either delivery order. Ignore events while idle. Clear pending and delivered cycle alerts, keep settings and routines, and show “The device time changed. The timer has been cancelled.”
- **Clock detection.** Observe [NSSystemClockDidChange](https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nssystemclockdidchange). Set one code constant, `clockChangeToleranceSeconds = 0`, so every detected adjustment counts, including small automatic corrections. A positive value would ignore adjustments up to that many seconds. No user setting. Midnight, time zone and daylight-saving transitions alone do not count. Avoid `UIApplication.significantTimeChangeNotification`. If no clock event was received, use existing deadline recovery and caps.
- **Unusable active routine** on recovery cancels the guided cycle, clears its alerts and returns to idle with “The Break routine could not be restored. The timer has been cancelled.” Preserve settings and other routines. This overrides plain fallback during an active guided run. Before Break starts, keep the [I61 confirmation rules](I61-guided-break-design-review.md#confirmation-walkthrough).
- **Notice priority.** Show the cancellation notice alone if a generic data repair notice also applies.
- **Debug** scales the full timeline proportionally using the existing seconds per minute. Scale cumulative boundaries to avoid rounding short segments individually. Fit uses configured durations. Fast runs may pass several segments between screen updates. Changing Debug speed mid-cycle is unsupported. Finish or cancel first. Do not persist a separate speed. Release timing stays unchanged.
- **Verification.** Use unit tests only for the clock-change notice and automated tests only for the schema upgrade. Defer actual OS clock-change verification to [I29](../roadmap.md#supporting-quality-work-and-device-checks). No clock simulation hook or manual Mac time change.

## Non-goals

I40 builds routine selection, guided confirmation, notification entry and guidance screens. No Back, Skip, new cues, background execution mechanism or separate Debug speed.

## Design review

- [04, routine editor](../design/mockups/guided-break/04-routine-editor.svg) — updated and approved by the user on 2026-12-12. Total and Repeat routine share a group above Delete. The [I56 drawing](../design/mockups/guided-break/04-routine-editor.I56.svg) preserves the previous layout.
- [23, empty routine](../design/mockups/guided-break/23-routine-editor-empty.svg) — approved unchanged by the user on 2026-12-12. Hide Edit, Total and Repeat routine while there are no steps.
- [27, reordering steps](../design/mockups/guided-break/27-routine-editor-reorder.svg) — updated and approved by the user on 2026-12-12. Repeat stays available below Total in Edit mode. The example shows a routine with Repeat already on. [Previous drawing](../design/mockups/guided-break/27-routine-editor-reorder.I56.svg).
- [30, clock-change notice](../design/mockups/guided-break/30-clock-change.svg) — approved as drawn by the user on 2026-12-12. Use the idle status card in place of the usual hint.
- [31, routine recovery notice](../design/mockups/guided-break/31-routine-recovery.svg) — approved as drawn by the user on 2026-12-12. The cancellation reason replaces the idle hint and takes priority over the generic repair notice.
- [02, routine picker](../design/mockups/guided-break/02-routine-picker.svg) — updated and approved by the user on 2026-12-12 for I40. Replace rest with the repeat description when enabled and available. Keep the [I52 drawing](../design/mockups/guided-break/02-routine-picker.I52.svg) for the previous layout.
- [11, picker while waiting](../design/mockups/guided-break/overview-fit.svg) — updated and approved by the user on 2026-12-12 for I40. Use the same description as 02 when a full run fits. Otherwise show the reason. [I61 drawing](../design/mockups/guided-break/11-picker-while-waiting.I61.svg).
- [06, Focus complete](../design/mockups/guided-break/06-focus-complete-guided.svg) — updated and approved by the user on 2026-12-12 for I40. Use the same repeat description as both pickers and retain the [I61 summary](../design/mockups/guided-break/06-focus-complete-guided.I61.svg) for a single run.
- [07, repeating guidance](../design/mockups/guided-break/overview-repeat.svg) — updated and approved by the user on 2026-12-12 for I40. Show the run beside the name. At the last step preview the first step of the next run only if it starts before Break ends. Keep [single-run guidance](../design/mockups/guided-break/07-step-running.I61.svg) unchanged.

## Plan

Tick an item only when it is done.

- [x] Review [affected designs](../design/guided-break.md) with the user before code. Record each as approved, updated or redesigned. Preserve the earlier SVGs. Replace 04, review empty and reorder variants 23 and 27, and draw both cancellation notices. Update the picker and confirmation SVGs (02, 11, 06) with “3 min 20 sec · Repeats until Break ends” in place of rest. Show “Desk stretches · Run 2” on 07 only when repeating, separate from repetition count. Cover the next run at the last step. Update wireframes and boards.
- [x] Migrate schema 4 → 5 with repeat off. Preserve existing cycles and damaged records. Distinguish an active guided run from a plain Break even if the saved selection is repaired.
- [x] Implement progression from timed segments, pause and recovery, repeating runs, rest, completion and Debug scaling. Add clock-change handling and cancellation cleanup.
- [x] Build the editor setting and localized notices. Extend UI flows and accessibility coverage under the [long text rules](../design/visual-language.md#long-text-and-dynamic-type).
- [x] Add Swift Testing coverage, run the checks below and record results and limitations.
- [x] Update the mission, tech stack, architecture, design catalogue, screen entries and built screenshots. Mark verified and move I39 to Completed in the roadmap.
- [x] When requested, open the PR with screenshots, address correctness findings and repeat affected checks.

## Checks

**Agent-run.** Run `scripts/test.sh` and `scripts/test.sh --ui`. Cover migration, exact fit and one second over, final and zero waits, partial and exact runs, pause and relaunch mid-segment, rest, missed ticks, expiry, invalid routines, clock events versus undetected jumps, stale alerts and Debug scaling. Seed guided cases in tests.
- **Unit tests.** Check each timer state, both event orders around expiry, small corrections at zero tolerance, the positive tolerance boundary, ignored calendar-only changes, cancellation cleanup and the clock-change notice. Check notice priority and a repaired selection during a guided run. Migrate version 4 routines and active timers with Repeat off and existing progress intact.
- **UI tests.** Check that the switch appears with the first step, hides when the last step is removed and persists its value across relaunch for nonempty routines. Seed a damaged active routine to verify the recovery notice. Keep accessibility audits in `--allui`.

**User-reported in Xcode.** Run Cmd+U. Create and edit routines with repeat on and off, then relaunch and check both settings. Run a plain Focus → Break cycle with pause, resume, background return and relaunch. Guided visuals wait for I40. Simulated events cannot establish actual OS clock-change or notification delivery.

## Review of the plan

Claude Code reviewed this spec on 2026-12-12, before implementation, against [I54](I54-routine-model.md), [I61](I61-guided-break-design-review.md#handoff), the [roadmap](../roadmap.md), the [architecture guide](../architecture.md) and `TimerStore.swift`. The decisions match I61's handoff, including the final wait, exact fit, the 3:20 / 3:19 model test and Debug scaling.

### Review outcome

The user resolved all seven design and behavior questions and both verification choices on 2026-12-12. [Decisions](#decisions) and [Checks](#checks) reflect those answers. In particular, Cycle complete also resets, and there is no default grace period for small corrections.

### Notes for the implementer

- **One authoritative state.** Derive run, step, repetition, wait and rest from the Break's time used (configured Break run length minus `endTimestamp`-based or paused remaining time) and the routine's segments. Do not save a separate position, segment index or segment deadline. This is how “recover the current segment directly without replay” holds, and it keeps the [invariant](../architecture.md) of a single timer state and one Break deadline.
- **What the 4 → 5 migration adds.** A per-routine `repeats` flag, absent and therefore off in version 4 records, and a marker in the timer state that the running Break is guided, with its routine ID. Keep this marker apart from `namedRoutineID` (what the Focus alert named) and from `Configuration.breakRoutineID` (the current choice), so that a repaired selection never turns an active guided run into a plain one. With Plain Break, `config` and `state` should save exactly as before, as I54 did. Keep the unsupported-version policy and damaged-routine handling from I54 unchanged.
- **Segments and fit stay with the model.** `RoutineStep` remains the one owner of step rules. Add repetition and the “which segment at second N” lookup to the routine model as nonisolated value logic, testable without the store. The fit check keeps using configured (not Debug-scaled) durations.
- **Debug scaling.** Scale cumulative boundaries (`boundary * secondsPerMinute / 60`), not each segment, so short segments do not round to zero one by one. Test that the scaled timeline ends exactly at the scaled Break length.
- **Starting a guided Break in I39.** No screen starts one until I40. Add only the store method that starts a guided Break, and reach guided states through seeded tests. A seeded guided Break shows today's plain Break screen; say so in Results.
- **Clock change also changes plain Focus and Break.** Today a backward jump is capped without notice ([mission](../mission.md), [architecture](../architecture.md)). After this phase a detected change cancels, and only undetected jumps keep the cap. Update both documents, and the architecture invariants table. The existing clock-jump tests still apply to undetected jumps; keep them.
- **Cancellation cleanup.** Clear pending and delivered cycle alerts, end the ticker's effect on the cancelled cycle, and make a later notification action from that cycle a stale action that is ignored, like other stale cycles.
- **Notices and text.** Both notices are new `Localizable.xcstrings` entries with translator comments, used through generated symbols. Consider one sentence in the Help “Break routines” text about Repeat.
- **Roadmap.** At Record, update the I39 row to mention Repeat and the clock-change cancellation, and mark the I39 open items bullet (“Execution rules”) as settled.

## Results

### Agent-run, 2026-12-12

- `scripts/test.sh 'iPhone 17' 26.5` — total 387, passed 387, failed 0, skipped 0, expected failures 0. Corrected the scaled preview assertion. A seven-second run starts again at configured second 56 of 60. The partial last run has no next step.
- `scripts/test.sh --ui 'iPhone 17' 26.5` — total 7, passed 6, failed 0, skipped 0, expected failures 1 (the existing 60-minute wheel check). The Repeat test taps the switch, relaunches without overriding saved routines and verifies the switch disappears with the last step. The rerun with the stacked accessibility layout passed with the same counts.
- Focused accessibility checks in a temporary project copy on iPhone 17 Pro, iOS 26.5 covered the routine editor and recovery notice. The largest-size audit passed under the existing allowances. At default size, the editor reported partial Dynamic Type support for “Repeat routine” and “Repeat until the Break ends.” The [largest-size captures](../design/built-app.md#largest-text-size-i39) show both growing without truncation. The switch moves below the text. Changing the layout and moving the conditional inside the section did not clear the reports. This matches the [I56 finding](I56-routine-editor.md#results) on Total. On 2026-12-12 the user approved a temporary allowance until [I30](../roadmap.md#supporting-quality-work-and-device-checks). It applies only to Dynamic Type reports on those two static labels in the default-size routine editor while the switch exists. The focused default-size rerun passed with the two reports still logged under this allowance. The largest-size checks remain unchanged. The full `--allui` suite was not run.
- [Light and dark captures](../design/built-app.md#repeat-and-recovery-i39) show the editor, Edit mode and the recovery notice on iPhone 17 Pro, iOS 26.5. Seeded guided runs use the plain countdown until I40. Clock events use unit tests only. I29 covers actual device delivery.

### User-reported in Xcode

- [x] On 2026-12-12 the user confirmed that all 387 tests passed in Xcode with Cmd+U.
- [x] The user confirmed that both routines were still listed after relaunch and kept their separate Repeat settings, one on and one off.
- [x] The user confirmed that a plain Focus → Break cycle passed with pause, resume, background return, relaunch, explicit Break start, and completion.

### Creation form follow-up

During manual verification the user requested Add step on the first visit to New Break routine. [Revised screen 19](../design/mockups/guided-break/19-routine-new.svg) was approved by the user on 2026-12-12. The form keeps steps in the draft, shows Total and Repeat after the first step, saves the whole routine together, and discards the draft on Cancel. At the largest text size the title wraps below the toolbar, step lengths and the switch sit below their labels, and the form scrolls. The keyboard opens when Name is tapped so the Add step control is visible on entry.

- [x] Show Add step at entry and share the step editor with the saved routine page. Save validates and persists the entire draft in one write. Cancel discards the draft.
- [x] Add unit tests for atomic creation and invalid input. Add a UI flow for adding a step, cancelling and reopening, and saving a routine with Repeat enabled. Include Add step in the accessibility checks for the creation form.
- [x] Verify the updated form and refresh the built screenshots.

- Agent-run on iPhone 17, iOS 26.5. `scripts/test.sh 'iPhone 17' 26.5` ran 389 tests with 389 passed. `scripts/test.sh --ui 'iPhone 17' 26.5` ran 8 tests with 7 passed and the existing expected 60-minute wheel failure. The new flow verifies Add step before naming, Total after the first step, draft cancellation, and the saved step and Repeat setting after relaunch.
- Focused audits for the empty creation form passed at default and largest text sizes in a temporary project copy on iPhone 17 Pro, iOS 26.5. The existing rules accept the findings for the system toolbar controls and disabled Save. The accessibility layout was checked again after moving the wrapping title below the toolbar. The full `--allui` suite was not run.
- [Updated creation form captures](../design/built-app.md#new-break-routine-i39) show Add step on entry in both appearances and at the largest text size. A capture run added a 62-character step and scrolled to Total and Repeat.

### PR review fixes

Claude Code reviewed the draft PR on 2026-12-12 and found no blocking correctness issues. The user asked for all four findings to be fixed:

- [x] Deleting a saved routine's last step now turns Repeat off, matching the new-routine form, so the switch never returns already on. The form's two delete paths share one helper. New unit test: `deletingTheLastStepTurnsRepeatOff`.
- [x] The active routine and the current choice share one Break option lookup, both using the normalized Break length.
- [x] The Total and Repeat section is shown with a plain `if` instead of a one-element `ForEach`.
- [x] The clock-change and routine recovery notices are named like the other notices (`TimerStore.clockChangeNotice`, `TimerStore.routineRecoveryNotice`).

Agent-run after the fixes on iPhone 17, iOS 26.5: `scripts/test.sh 'iPhone 17' 26.5` ran 390 tests with 390 passed. `scripts/test.sh --ui 'iPhone 17' 26.5` ran 8 tests with 7 passed and the existing expected 60-minute wheel failure. The screens look the same, so the screenshots were not recaptured. The focused accessibility audits were not rerun; the `if` change could affect the two allowed Dynamic Type reports, which the full `--allui` run will show.

On 2026-12-12 the user also asked to explain Repeat routine in Help (screen 28). The Break routines section now ends with “Turn on Repeat routine to run the whole routine again until the Break ends.”, in the existing `help.routines.body` entry. `testHelpAndAboutOpenFromSettings` checks the new sentence. The [Help capture](../design/built-app.md#settings-the-routine-editor-help-and-about-i38-i56-i55) was retaken on iPhone 17 Pro, iOS 26.5, with a temporary UI test in a project copy. Agent-run afterwards on iPhone 17, iOS 26.5: `scripts/test.sh` ran 390 tests with 390 passed, and `scripts/test.sh --ui` ran 8 with 7 passed and the existing expected 60-minute wheel failure.

### Codex review follow-up

The largest-text routine editor audit on iPhone 17 Pro, iOS 26.5 reported clipping and unsupported Dynamic Type while the Total row was visible. XCTest did not identify an element. The shared summary now places the duration below Total at accessibility text sizes. The editor audit also checks that Total is reached while scrolling. Both focused routine editor audits passed on the same simulator with the existing allowances, and neither unidentified report returned. The Help mockup and catalogue now include the I39 copy change. The archived I56 editor entry points to its own mockup.

Agent-run on iPhone 17, iOS 26.5: all 390 unit tests passed. The UI suite ran 8 tests with 7 passed and the existing expected 60-minute wheel failure. [Updated largest-text captures](../design/built-app.md#largest-text-size-i39) show the two summaries after scrolling. The full `--allui` suite was not run.

Claude Code re-reviewed the follow-up and found no correctness issues. Before merging it fixed the Help wireframe text, which lacked “again”, and a blank line in this spec. Both are documentation only. The 48 generated mockups reproduced exactly, relative links resolved and `git diff --check` passed. At the user's request on 2026-12-12, the agent did not rerun the UI tests or the largest-text audit for this re-review. The audit results above remain the latest.
