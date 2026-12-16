# I62 On-screen guidance and guided notification entry

Status: verified

## Goal

Enable Start Guided Break at Focus complete and the matching Focus alert’s OK action. Show the current instruction, timing and next step through to Cycle complete.

The [roadmap exit check](../roadmap.md#stage-2-guided-break) combines a user-reported simulator walkthrough of both entry paths, guidance, recovery and completion with automated alert and screen-wake checks and a built-screen check of a 200-character instruction at the largest text size.

## Decisions

Agreed with the user on 2026-12-16.

- Keep the screen awake only while the app is active and showing a running guided step or timed wait. Restore normal locking on pause, rest, loss of activity, cancellation and completion. Reevaluate on resume and return to the app.
- Use one generic Focus complete alert for all choices. This supersedes I36’s routine-specific wording. Keep the choice at Focus start in the cycle state for validating OK. The notification scheduler needs only its existing inputs.
- Follow the [I36 alert table](I36-guided-break-design.md#behavior-table-for-starting-break). OK starts the matching runnable choice. A changed, unavailable or corrected choice opens confirmation without starting. A tap opens the app. Ignore stale and repeated actions and respect the launch reset.
- Use the [I39 execution rules](I39-guided-break-execution.md#decisions) and [I61 guidance designs](I61-guided-break-design-review.md). Show each wait with its repetition. With Repeat off, show rest only for spare time. With Repeat on, preview the next run only if it will start before Break ends.
- Scroll the instruction and next-step preview together. Keep both countdowns and controls fixed.
- During guidance and rest, show “Notifications are off” at the bottom once per guided Break when alerts are disabled. Fade it after three seconds without moving the timers. Omit the separate scheduling-failure message on both screens.

## Non-goals

New sound, vibration or speech cues, locked-screen guidance, Back or Skip controls, and a plain timer redesign belong outside I62. Defer the entire Help update, including selection, guidance, Repeat, rest and alert actions, to I58.

## Plan

Tick an item only when it is done.

- [x] Review [screens 06, 07, 08 and 09](../design/guided-break.md#screens), alert wording and affected recovery and completion states one at a time. Include pause, waits, Repeat, unnamed and long steps, the one-time notifications-off hint, dark appearance and largest text. Wait for each approval, record each outcome and update affected SVGs before code.
- [x] Connect both start paths to the existing guided execution logic. Reuse the current scheduling interface and one localized Focus alert body. Test the alert table, notification content and plain Break behavior.
- [x] Present step, run, repetition, wait, preview and rest from the current timeline. Derive both countdowns from one clock reading and pause them together. Use a dedicated guidance layout, reuse the Break card for rest and keep wording in `TimerPresentation`. Cover cancellation, recovery and completion. Use localized presentation text with translator comments.
- [x] Test the screen-wake rule for every timer state and scene phase. Verify the app applies `isIdleTimerDisabled` on launch, restoration and each transition.
- [x] Extend UI flows and accessibility audits. Run the checks below and record results and limitations.
- [x] Update design entries, statuses and built captures, mission, architecture and tech stack. Once verified, mark the phase verified and move I62 to Completed in the roadmap.
- [x] When requested, commit, push and open a PR with screenshots. Record review findings, fix correctness issues and rerun affected checks.

## Design review

- [06, guided confirmation](../design/mockups/guided-break/06-focus-complete-guided.svg) — updated and approved on 2026-12-16. Enable Start Guided Break for a fitting routine to begin the first step. Change still opens the picker. This replaces the [I40 disabled action](../design/mockups/guided-break/06-focus-complete-guided.I40.svg).

- [07, running step](../design/mockups/guided-break/07-step-running.svg) — approved as drawn on 2026-12-16. Show the run number when Repeat is on, the current instruction and repetition, both countdowns and the next step.

- [07, timed wait](../design/mockups/guided-break/overview-follow.svg) — approved as drawn on 2026-12-16. Identify the repetition just completed and show the wait in the same countdown position. Advance automatically when the wait ends.

- [07, paused](../design/mockups/guided-break/overview-follow.svg) — approved as drawn on 2026-12-16. Show Paused in bold amber on a lighter card, freeze both countdowns and replace Pause with Resume in place. Restore normal screen locking.

- [07, next run](../design/mockups/guided-break/overview-repeat.svg) — approved as drawn on 2026-12-16. On the last step, preview the next run number and its first instruction when Repeat is enabled and the next run starts before the Break ends.

- [07, final partial run](../design/mockups/guided-break/overview-repeat.svg) — approved as drawn on 2026-12-16. Cap the current countdown at the Break deadline, hide the preview when no further step can start and go directly to Cycle complete at zero.

- [08, rest](../design/mockups/guided-break/08-rest.svg) — approved as drawn on 2026-12-16. With Repeat off and time remaining after the routine, show Rest, the remaining Break time and Routine complete. Keep Pause and Cancel available and restore normal locking. An exact fit goes directly to Cycle complete.

- [09, routine too long](../design/mockups/guided-break/09-routine-too-long.svg) — approved as drawn on 2026-12-16. Explain the duration mismatch and offer Change or Start Plain Break. A plain start preserves the saved selection. OK on the matching alert opens confirmation and waits.

- [07, unnamed step](../design/mockups/guided-break/overview-return.svg) — approved as drawn on 2026-12-16. Use the timing summary in place of an empty instruction. At Once, omit the repetition label. Hide the preview when the final step leads to rest.

- [07, longer instruction](../design/mockups/guided-break/overview-return.svg) — approved with a sizing change on 2026-12-16. Wrap first. At standard Dynamic Type sizes, allow up to 10% reduction for the current instruction alone before scrolling. At accessibility sizes, keep the full chosen size.

- [07, largest accessibility text](../design/mockups/guided-break/overview-access.svg) — approved on 2026-12-16. Hide the routine title, stack the repetition and time labels, and keep the controls and countdowns fixed. The full-size instruction and next-step preview scroll together.

- [07, dark appearance](../design/mockups/guided-break/overview-access.svg) — approved as drawn on 2026-12-16. Use white instructions, sage countdowns and a bold amber Paused label. Keep controls in the same positions as in light appearance.

- [07 and 08, notifications disabled](../design/mockups/guided-break/overview-notifications-off.svg) — revised and approved on 2026-12-16. Show the brief bottom hint once per guided Break. Entering rest does not restart the three seconds.

- 07 and 08, scheduling failure — proposal declined on 2026-12-16. Keep guidance and rest free of additional scheduling warnings.

- Focus alert — approved on 2026-12-16 for all Break choices. Use “Focus complete” as the title and “It’s time for a break. Open the app or expand this notification and choose OK.” as the body.

- [07, return to the app](../design/mockups/guided-break/overview-return.svg) — approved on 2026-12-16. On return to a running Guided Break, show the current step or wait and both remaining times directly from the deadline. Skip elapsed segments without replay or an extra prompt.

- [Cycle complete](../design/screens/built/light-selected-complete.jpg) — approved on 2026-12-16. Reuse the existing screen after a Guided Break. Restore normal locking, allow edits, and keep the routine and Repeat setting. Restart begins Focus and Done returns to Ready.

- [31, routine recovery failure](../design/guided-break.md#31-routine-recovery-cancellation-notice) — approved on 2026-12-16. Reuse the I39 Ready notice when an active routine cannot be restored. Cancel the cycle, preserve saved durations and other routines, and clear the notice on Start.

- [30, clock change](../design/guided-break.md#30-clock-change-cancellation-notice) — approved on 2026-12-16. Keep the I39 explanation and reset behavior. Release the screen-wake override on cancellation.
- The large confirmation and waiting picker also reflect the enabled guided start from 06. Earlier I40 mockups are preserved in the design guide.

## Checks

**Agent-run.** Run `scripts/test.sh` and `scripts/test.sh --ui`. Test each I36 case through the OK handler, including an old alert after a choice changes or is corrected. Check the shared Focus alert text at scheduling and rescheduling. Check both countdowns at boundaries and after pause, exact fit, final wait and partial last run. Start guidance from Focus complete in UI tests and seed a step, wait, paused step and rest.

**Built layout.** Verify the [long-text layout](../design/visual-language.md#long-text-and-dynamic-type) on the smallest supported iPhone layout. At standard sizes, verify that only an overflowing instruction can shrink, by at most 10%. At the largest text size, scroll a 200-character instruction at full size through to the preview. Verify that both countdowns and controls stay fixed, the brief hint leaves the instruction readable and switching between short and long steps keeps the countdown in place.

**User-reported in Xcode.** Walk through one check at a time. Use real minutes (turn off Debug acceleration before launch), 1 minute of Focus, a 2-minute Break and a routine lasting about 1 minute. Start in the app with Repeat off and reach rest. Start via OK on a live expanded Focus alert with Repeat on and see the next run. Check steps, repetitions, waits, pause, resume, cancellation and completion. Background and relaunch during guidance and verify the current position on return.

**Deferred.** Alert edge cases use automated coverage. Verify actual auto-lock behavior on an iPhone in I29. Add new screens to `--allui` now. Run accessibility audits and manual VoiceOver and largest-text walkthroughs in I21.

## Review of the plan

Claude Code reviewed this plan on 2026-12-16, before implementation, against the [roadmap](../roadmap.md#stage-2-guided-break), the [I36 alert table](I36-guided-break-design.md#behavior-table-for-starting-break), [I39](I39-guided-break-execution.md), [I40](I40-routine-selection.md), [I61](I61-guided-break-design-review.md), the [screen entries](../design/guided-break.md#screens) and the current code. The scope and decisions match them. The user resolved all seven questions on 2026-12-16. The Decisions, Plan and Checks above supersede the original proposals below, including the suggested early accessibility audit.

### Original questions (resolved)

1. **Screen wake cannot be confirmed in the simulator.** To our knowledge the simulator does not auto-lock, so the user check for “normal locking during pause and rest” would pass even if the rule were wrong. Suggested: unit-test the rule for every state and scene phase, check that the app applies it, and move actual locking to [I29](../roadmap.md#supporting-quality-work-and-device-checks). The roadmap's I62 row asks for the same simulator check and needs the same correction.
2. **Use real minutes for the walkthrough.** The screen updates once a second. At 10 seconds per minute, a 5-second repetition lasts under a second and the screen skips segments. Suggested: turn `scripts/debug-minute.sh` off and use a 1-minute Focus, a 2-minute Break and a routine of about 1 minute. Run it once with Repeat off to reach rest, and once with Repeat on.
3. **Where the preview goes when the instruction scrolls.** Screen 7 scrolls only the instruction area, while the long text rules let the next-step preview sit below the fold. With a fixed countdown, the preview is then reachable only if it is inside the scrolling area. Suggested: scroll the instruction and preview together, and keep the controls and both times fixed. Review this at the largest text size on the smallest supported iPhone, because the fixed part may leave little room for the instruction.
4. **Notices during guidance.** Screens 07 and 08 have no place for the “alert couldn't be scheduled” notice or the alerts-off hint, which the plain Break screen shows today. Decide where both appear.
5. **Alert wording.** OK appears only after the alert is expanded, and tapping the alert itself only opens the app. “Tap OK to start” may lead people to tap the alert. Compare it with wording such as “Next: Desk stretches. Choose OK to start, or open the app.” Include a 50-character name.
6. **Help is missing from the plan.** Help covers designing routines, but not choosing or following one, and it names only Start Break as the in-app start. Add an update to [screen 28](../design/guided-break.md#28-help), its UI test and its capture, or record that it waits for I58.

### Original implementation notes (the generic alert decision supersedes choice-specific scheduling)

- **Start paths.** `canStart` is false for a runnable routine, and `startOrConfirmBreak()` always starts a plain Break. Change both, and replace the plain-only guard in `startBreakFromNotification`. Keep the cycle check, `namedChoiceCanStart` and the `routineChoiceFellBack` guard. An unavailable choice must still start a plain Break in the app. Update the I40 tests that expect the guided start to be refused.
- **Alert content is fixed when it is scheduled.** `content(for:cycleID:)` and `NotificationScheduling` carry no choice today. Pass it at Focus start, on resume and when the deadline is capped. If the choice changes later, or a relaunch corrects it, the alert can still name the old routine. That is acceptable because OK then starts nothing. Test it.
- **One clock reading per update.** `guidedProgress` reads the clock whenever the view asks, while `displayedSeconds` is set on the tick, so the two countdowns could disagree by a second. Take both from the same reading. Handle `.complete`, which can occur just before the store reconciles.
- **Separate layout.** `ContentView` puts everything in one `ScrollView`, so the guided step needs its own layout for the countdown to stay fixed. Put it in its own file, with wording in `TimerPresentation`. Reuse the plain Break card for rest.
- **Screen wake.** Keep the rule as a small testable value and apply `isIdleTimerDisabled` in the app layer, not in `TimerStore`. Apply it on launch too, since a relaunch can restore a running step.
- **Saved data.** `activeRoutineID` and `pausedRounding` already exist, so no schema change is expected.

### Original testing proposals

- **Unit.** Every row of the I36 table through the OK handler. Alert text for plain, runnable and unavailable choices, and after pause and resume. Both countdowns at a segment boundary and after a pause.
- **UI.** Seed a running step, a wait, a paused step and rest through launch arguments. Start a guided Break from Focus complete.
- **Accessibility.** Run a focused audit of the new screens once at default and largest text. The full `--allui` run can stay with I21, but new audit code should not go unrun until then.

## Results

### Agent-run, 2026-12-16

- `scripts/test.sh "iPhone 17" 26.5` passed. Total 408, passed 408, failed 0, skipped 0, expected failures 0. Covered step and wait boundaries, shared countdown sampling, pause, next-run preview, alert guards and screen wake across scene phases. Claude Code reran it after the last code edits with the same result.
- `scripts/test.sh --ui "iPhone 17" 26.5` passed on the same code. Total 13, passed 12, failed 0, skipped 0, expected failures 1 (the existing 60-minute wheel check).
- An isolated iPhone 17e UI test scrolled a 200-character instruction through to the next step at standard and largest accessibility sizes. The segment countdown frame stayed fixed. The initial largest-size capture split Paused across lines. Stacking it under the step number resolved this in the repeat capture.

- The short-to-long transition kept the countdown at the same coordinates. The first temporary test timed out during a seeded wait. After correcting the fixture, the transition passed. See [light, dark and long-text captures](../design/built-app.md#guided-break-i62).
- A temporary simulator build checked the UIKit idle timer property after each write during guided start, pause, resume and cancellation. The isolated run passed. Real auto-lock remains a device check.

### User-reported in Xcode, 2026-12-16

The user confirmed that Cmd+U passed, and that all four parts of the [walkthrough](#checks) passed with real minutes. The device, OS version and test count were not stated.

- Repeat off, started in the app: steps, repetitions and waits, then rest and Cycle complete.
- Repeat on, started with OK on a live expanded Focus alert: the next run started.
- Controls: pause froze both countdowns, then resume and cancel worked.
- Recovery: returning from the background and relaunching showed the current position.

### PR review fixes, 2026-12-16

Claude Code's review of [PR #33](https://github.com/evgenyb71/focustimer/pull/33) found no bugs in the timer logic and raised four points. The user asked to fix all except the VoiceOver one.

- [x] At accessibility sizes the notifications-off hint covered Break remaining. It now appears at the top of the scrolling instruction area. Other sizes and rest keep it at the bottom.
- [x] A long next step shrank a short current instruction and moved it up. The instruction now keeps its full size and position, and the next step scrolls below it. Scroll indicators flash when a step opens, because the next step can start below the fold.
- [x] The architecture guide's recovery row now names the bound in `displayedSeconds`.
- Not changed, at the user's choice: the hint is not announced to VoiceOver.

Agent-run on iOS 26.5:

- A temporary test rendered the old and new views at iPhone SE size (375 × 647 points below the status bar), because no SE simulator is installed for iOS 26.5. It reproduced both layout problems and showed them fixed at default, xxxLarge and largest accessibility text. The countdowns stayed in place, and scrolling reached the end of a 200-character next step.
- On iPhone 17, `scripts/test.sh` ran 408 tests with 408 passed. `scripts/test.sh --ui` ran 13 with 12 passed and the existing expected 60-minute wheel failure. The first UI run could not launch the test runner because the simulator was busy, and the rerun passed.

### Remaining limitations

The notifications-off hint disappears after three seconds without a VoiceOver announcement. The layout was not checked on a real or simulated iPhone SE.

Physical auto-lock verification remains with I29. The new accessibility audit coverage was not run. The full audits and the manual VoiceOver and largest-text walkthroughs remain with I21. Help does not cover guidance until I58.
