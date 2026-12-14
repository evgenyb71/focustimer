# I40 Routine selection and Break confirmation

Status: verified

## Goal

Choose a saved routine or Plain Break, see what fits, and confirm the choice when Focus ends. The user split the [roadmap phase](../roadmap.md#stage-2-guided-break) into two PRs so selection and confirmation can be reviewed before guidance.

**I40 exit check.** The simulator walkthrough below shows a saved choice, an unavailable choice with a reason, and a change at Focus complete followed by an explicitly started plain Break. Verify that Focus alert OK can start only an unchanged plain choice. **I62 follows immediately** and completes the original exit check with guided starts from the app and alert, steps, waits, repeat, pause, recovery, rest, screen-awake behavior and completion. It also verifies a stationary countdown with a 200-character instruction at the largest text size.

## Decisions

- In Settings, tapping a row selects immediately. The separate edit control opens the editor without selecting. Saving a new routine keeps the previous choice. Settings does no Break-length checks.
- In Ready and Cycle complete, show the routine line only for a selected routine. Allow Focus even if the routine cannot run. Lock selection during running and paused timers.
- Share the choose-only picker between the Break row and Focus complete. Keep the checkmark on an unavailable choice, disable that row and explain why at full contrast. Selecting saves immediately. Done dismisses. While waiting, keep durations locked and omit editing and creation.
- Use the [I61 confirmation variants](I61-guided-break-design-review.md#confirmation-walkthrough) and [I39 repeat summaries](I39-guided-break-execution.md#design-review). Show rest only when applicable. Change never starts Break. Plain and unavailable choices retain their working plain start actions.
- For this internal build, leave Start Guided Break disabled. No temporary copy, placeholder screen or simulated run. To take a plain Break instead, choose Change → None → Done → Start Break.
- Focus alert OK starts a plain Break only when both the choice at Focus start and the current choice are Plain Break. For a matching cycle with any other combination, open Focus complete without starting. Keep cycle checks, stale-action handling and launch reset. A matching runnable routine also passes `namedChoiceCanStart`, so require Plain Break explicitly in I40.
- If launch corrects a missing choice to None, show “The selected routine is no longer available. Plain Break has been selected.” on the main screen, including Focus complete when applicable. Clear it on explicit selection or the next timer start. A damaged routine with a known ID stays selected and unavailable.
- Save the choice immediately without committing pending duration edits. Preserve the existing duration save points on Focus start and Done.

## Non-goals

No guidance UI, guided alert starts, new timing rules, cues or plain timer redesign. I62 completes the [alert behavior table](I36-guided-break-design.md#behavior-table-for-starting-break), including changed and unavailable choices.

## Design review

- [03, Settings with routines](../design/mockups/guided-break/03-settings-routines.svg) — approved as drawn. Tap a row to select or ⓘ to edit independently. Keep fit checks out of Settings and wrap long names.
- [10, Settings with no routines](../design/mockups/guided-break/10-settings-empty.svg) — approved as drawn. Keep New Break routine, Help and About. After the first save, show 03 with None selected.
- [01, Main screen with a routine](../design/mockups/guided-break/01-main-routine-chosen.svg) — updated and approved. Show ↻ next to the duration of one run only when Repeat routine is on. Include the repeat status in the accessible label. Wrap long names. Tap the row to choose while Ready or Cycle complete. Lock selection while running or paused.
- [15, Main screen with Plain Break](../design/mockups/guided-break/15-main-plain-break.svg) — approved unchanged. Hide the routine row when None is selected. Choose a routine through Settings.
- [16, Unavailable routine](../design/mockups/guided-break/16-main-routine-unavailable.svg) — updated and approved. Show an amber warning triangle and reason, hiding ↻. Keep the picker and Start Focus available. Restore the normal row as soon as the routine fits.
- [02, Break routine picker](../design/mockups/guided-break/02-routine-picker.svg) — updated and approved. Show ↻ beside the repeat description and ⚠ beside unavailable reasons. A reason takes precedence over Repeat. Save immediately and close on Done.
- [11, Picker after Focus](../design/mockups/guided-break/11-picker-while-waiting.svg) — approved with the updated symbols. Reuse 02. Change allows selection only, durations stay locked and Done returns to Focus complete without starting Break.
- [06, Guided confirmation](../design/mockups/guided-break/06-focus-complete-guided.svg) — approved with ↻ for Repeat and Start Guided Break disabled until I62. For a single run show remaining rest only when positive. Change opens 11.
- [06, Plain Break confirmation](../design/mockups/guided-break/overview-confirm.svg) — approved as shown. Show Change only when saved routines exist. Keep durations hidden and Start Break active.
- [09, Unavailable confirmation](../design/mockups/guided-break/09-routine-too-long.svg) — approved with ⚠ and the reason. Change opens 11. Start Plain Break keeps the selected routine. Alert OK opens confirmation without starting.
- [32, Missing routine at launch](../design/mockups/guided-break/32-missing-choice.svg) — approved as shown. Replace the Ready hint with the correction until the next selection or timer start.
- [06, Corrected choice](../design/mockups/guided-break/06-focus-complete-corrected.svg) — approved as shown. Replace Countdown only with the missing-choice explanation. Offer Change when alternatives exist. Require explicit Start Break.
- [01, Cycle complete](../design/mockups/guided-break/01-cycle-complete.svg) — approved as shown. Allow selection, Settings and duration changes for the next cycle. Keep Restart and Done.
- [01, Running and paused Focus](../design/mockups/guided-break/01-focus-running.svg) — approved as shown. Keep the upcoming routine and its repeat or warning symbol readable. Remove the chevron and disable selection without adding a lock icon.
- [Long names and largest text](../design/mockups/guided-break/06-large-choice.svg) — approved. Wrap names, reasons and controls, stack secondary actions and scroll as needed.

## Plan

Tick an item only when it is done.

- [x] Review [screens](../design/guided-break.md) 03/10, 01/15/16, 02/11 and 06/09 with the user one at a time before code. Include completed, locked and unavailable states, long names and largest text. Record each outcome and update changed SVGs.
- [x] Guard selection in the store separately from editing. Reuse existing availability and storage. Cover selection, editing, creation, deletion, relaunch and phase restrictions with Swift Testing.
- [x] Build Settings selection, the Break row and both picker entry points. Use `TimerPresentation` for main-screen wording. Share localized reasons across screens and include translator comments.
- [x] Build Focus complete variants and test plain starts, disabled guided start, fit boundaries, Repeat, missing and damaged choices.
- [x] Add the missing-choice notice and guard Focus alert OK. Test both plain, both guided, changed, unavailable, corrected, stale and repeated actions, plus launch reset.
- [x] Extend plain and guided selection flow tests and accessibility audits. Run the agent checks below and record results and limitations.
- [x] Update design entries and screenshots, including plain Focus complete. Mark 17/18 superseded by 03/10 and keep the originals. Update mission, architecture, tech stack and the roadmap split.
- [x] Record the user’s Xcode walkthrough. When it passes, mark verified and move only I40 to Completed, leaving I62 next.
- [x] Commit, push and open [I40 PR #32](https://github.com/evgenyb71/focustimer/pull/32) with screenshots.
- [x] Review feedback, address correctness findings, rerun affected checks and record results.

## Checks

**Agent-run.** Run `scripts/test.sh` and `scripts/test.sh --ui`. Cover both pickers, independent selection and editing, and changing to Plain Break. Use unit and UI tests for 3:00 and 3:01 routines against a 3-minute Break. Unit-test the Focus alert OK handler for the cases in the Plan. Verify after relaunch that selection and deleting a selected routine preserve saved durations despite unfinished edits. Add coverage for wrapped names, readable reasons and separate VoiceOver targets to the `--allui` suite. Check the built layout with long names at the largest size during screen capture.

**User-reported in Xcode.** Create a routine, confirm the previous choice stays selected, select the routine and relaunch. Shorten Break below one run and check the reason in the picker. Restore enough time and start Focus. At Focus complete, change choices without starting, verify Start Guided Break is inactive for a fitting routine, then choose None, start Plain Break and finish the cycle.

**Deferred to [I21](../roadmap.md#stage-3-locked-iphone-and-everyday-use).** Before App Store submission, run the full accessibility audits and the manual VoiceOver and largest-text walkthrough. These are excluded from the I40 user checks, including the additional checks proposed in the review below.

The original Xcode walkthrough above is the only manual check for I40. Live iOS notification delivery and OK handling remain unverified until the I62 simulator walkthrough. Physical-device checks remain with I29.

### PR review fixes, 2026-12-14

[Claude Code's review](https://github.com/evgenyb71/focustimer/pull/32#issuecomment-7705627491) found no blocking correctness or security issues. The user asked for all five suggestions to be fixed:

- Focus complete reads `TimerPresentation.confirmationNote` and `breakLength` instead of choosing between the correction, the detail and the notice in the view. New tests: `confirmationNotePutsTheCorrectionFirst`, `breakLengthUsesWholeMinutes`.
- Both layouts of the main-screen routine line share one helper for the symbol, text, repeat mark and chevron.
- A selected damaged routine in Settings uses the shared `SelectionMark`, so its text lines up with the other rows, and it has the selected trait for VoiceOver.
- The [roadmap's I62 row](../roadmap.md#stage-2-guided-break) now lists rewording the Focus alert body, which says OK starts Break although it starts nothing for a routine choice.
- The user-reported check above now names the plain start action correctly. With None selected it reads Start Break.

Agent-run on iPhone 17, iOS 26.5: `scripts/test.sh` ran 405 tests with 405 passed. `scripts/test.sh --ui` ran 11 with 10 passed and the existing expected 60-minute wheel failure. The first UI run could not launch the test runner because the simulator was busy, and the immediate rerun passed.

A temporary UI test on iPhone 17e, iOS 26.5 verified the damaged routine was selected and None was unselected. The [Settings capture](../design/built-app.md#selected-damaged-routine-in-settings-i40) shows the aligned checkmark and warning.

## Review of the plan

Claude Code reviewed this plan on 2026-12-14, before implementation. It checked it against the [roadmap row](../roadmap.md#stage-2-guided-break), the [I36 alert table](I36-guided-break-design.md#behavior-table-for-starting-break), the [I61 handoff](I61-guided-break-design-review.md#handoff), [I39](I39-guided-break-execution.md), [I48](I48-timer-presentation.md), the [design catalogue](../design/README.md#screen-catalogue) and the current code. The split into I40 and I62 is sound, and the screens it lists are the right ones. The notes below are for the user to settle before code and for the model that implements it.

### Review outcome

The user approved the plain-only alert guard, the specific correction notice and the immediate roadmap split. The earlier decision to leave guided start inactive stands. The original questions below are retained for context. The user chose the original functional walkthrough only. The Decisions, Plan and Checks above supersede the review proposals below.

### Original questions (resolved)

1. **The Focus alert's OK still starts a plain Break.** Today `startBreakFromNotification` calls `startBreak()` whatever the choice is. Once I40 lets the user select a routine, OK on the Focus alert would start a plain Break while the app shows a guided choice. That contradicts the I36 table, where OK starts nothing when the choice is a routine that cannot run or no longer matches, and the in-app Start Guided Break, which this plan disables. Suggested: in I40, OK starts a plain Break only when the named and current choice are both Plain Break. Otherwise it opens Focus complete without starting. `namedChoiceCanStart` already provides the check. This is a small change to alert routing, now listed as a non-goal, so it needs the user's decision. The alternative is to accept and record the mismatch until I62.
2. **A runnable routine leaves no way to start Break in the app.** With Start Guided Break disabled, a user who selects a fitting routine must tap Change and pick None to take a Break. The user is the app's only daily user, so either accept this as an internal-build limitation and say so in the spec, or show Start Plain Break as a secondary action on the runnable variant until I62. Either choice changes 06, so settle it in the design review.
3. **Where the correction notice appears.** The I61 table shows "Missing routine corrected to None" with a correction notice at Focus complete. Today `routineChoiceFellBack` is set at launch and only the generic repair notice is shown. Decide where the correction notice appears (main screen, Focus complete or both), and when the flag clears: on the next choice, the next cycle or Done.
4. **Roadmap split now or at Record.** The plan adds I62 to the roadmap only when I40 is recorded. Because the split moves part of the roadmap's I40 exit check, the I62 row could be added now. Then any agent reading the roadmap sees where guided starts, the 200-character check and screen-wake behavior went.

### Notes for the implementer

- **Enforce the lock in the store.** `configuration` is publicly settable, so nothing stops a view from changing the choice while Focus runs. I36 relies on the choice not changing then, because the named choice is compared later. Add one store method that selects a routine or Plain Break and refuses it in `runningA` and `runningB`, like the `canEditRoutines` checks. Test the refusal directly, not only through disabled UI.
- **Choosing is not editing.** Selection is allowed while waiting for Break, but routine editing and creation are not, so keep the two rules separate. `canEditRoutines` stays "idle or completed".
- **Main-screen text goes in `TimerPresentation`.** I48 made it the place for main-screen wording. Put the routine line, Focus complete variants, start-action titles, unavailable reasons and the correction notice there, and test them in `TimerPresentationTests`. Settings and picker text stays in its views, as today.
- **One sentence for the unavailable reason.** I61 asks for one String Catalog entry with placeholders for the required and available durations, shared by 09 and 11 (“Needs 3 min 20 sec. Break is 3 min.”). The ⓘ control's VoiceOver label (“Edit Desk stretches”) is also one entry with a placeholder for the routine name, never joined from pieces.
- **Fit boundaries in the real UI.** I61 asks for 3:00 and 3:01 routines against a 3-minute Break in the whole-minute UI, in addition to the model tests at second level. Use them in the unit and user checks.
- **The plain flow changes visibly.** The Plain Break variant of 06 replaces today's waiting screen. Update the main-flow UI tests, the waiting-state captures in [built-app](../design/built-app.md), and the related audit screens, not only the new ones.
- **Interim screens.** Screens 17 and 18 are marked "interim until I40". Mark them superseded by 03 and 10 in the catalogue and keep their drawings.
- **Saved data.** Selection writes the existing `config.breakRoutineID`, and the named choice is already recorded at Focus start. No schema change is expected; if one becomes necessary, follow the migration policy.
- **Spec conventions.** Add “Tick an item only when it is done.” above the Plan and “Empty until verified.” under Results, as in other phase specs.

### Original testing recommendations

- **Unit.** Selection refused while running or paused and allowed while waiting. Changing the choice while waiting makes `namedChoiceCanStart` false. Deleting or damaging the selected routine. The 3:00 and 3:01 boundary. If question 1 is accepted: OK with each row of the I36 table.
- **User-reported.** Dark appearance and the largest text size for the picker, the routine line and Focus complete. A 50-character routine name in each. Check VoiceOver on the ⓘ control and on an unavailable row with its reason if time allows. Otherwise record both as unverified.

## Results

### Agent-run, 2026-12-14

- `scripts/test.sh 'iPhone 17' 26.5` passed. Total 403, passed 403, failed 0, skipped 0, expected failures 0.
- `scripts/test.sh --ui 'iPhone 17' 26.5` passed. Total 11, passed 10, failed 0, skipped 0, expected failures 1. At 60 minutes the seconds wheel correctly refuses 30 seconds. An initial selection test matched a button behind the sheet. Scoping the query to the picker fixed the test, which passed alone and in the full flow suite.
- Reviewed [light and dark captures](../design/built-app.md) on iPhone 17e, iOS 26.5. Spot-checked a 50-character name at the largest text size and confirmed the start action remained reachable by scrolling. Full audits and manual accessibility checks remain with I21.
- Verified translator comments for 16 choice entries, reproduced 53 generated designs and parsed all 80 guided-break SVGs. Documentation links and `git diff --check` passed.

### User-reported Xcode checks, 2026-12-14

- Creating and saving a routine preserved the previous selection.
- The newly selected routine stayed checked after relaunch.
- With a 1-minute Break, the 2-minute routine stayed checked and disabled in the picker. The warning explained both durations.
- With a 2-minute Break, Focus complete showed the selected routine, its duration, Change and a disabled Start Guided Break button.
- Choosing None at Focus complete enabled the plain start action, labelled Start Break, without starting the countdown.
- Tapping Start Break started the 2-minute countdown, which finished on Cycle complete.

All six [Xcode checks](#checks) passed. Start Guided Break stays inactive until I62. Focus alert OK is covered by handler tests only. Live delivery and the notification wording for guided choices still need review in I62.
