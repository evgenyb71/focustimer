# I61 Guided Break design review

Status: verified

## Goal

Make it easy to see what to do now, how long to do it, and what will start when Focus ends. Review the [Guided Break screens](../design/guided-break.md) against the [built app](../design/built-app.md) before I39 settles execution rules.

Roadmap exit check: the user has reviewed the redesigned step and rest screens, the confirmation variants and the selection flow. Each screen has a recorded outcome, the examples agree with I37, and I39 and I40 can tell which decisions are settled and which remain open.

## Decisions

User, 2026-12-12: likes the overall direction of the GPT-6.3 Astra iOS design review in the Codex conversation of 2026-12-12 and wants it planned next. The six reviews below record the final decisions.

**Screen 07, first review.** The user requested more emphasis on the word “Paused” and the original header buttons. The revised mockup uses bold 24 pt amber text for the status in the top right of the card. Both times stay in place. The user approved the revised running, waiting and paused states on 2026-12-12.

**Screen 08, second review.** On 2026-12-12 the user approved the final wait, the single Relax step and the rest countdown as drawn. An exact fit goes straight to Cycle complete. Both 07 and 08 use Pause or Resume and Cancel only. I39 settles the execution and recovery questions in the handoff below.

**Screens 06 and 09, third review.** On 2026-12-12 the user approved all three Focus complete variants as drawn. The shared layout hides duration controls and offers one explicit start action. Change opens the picker without starting Break. Screen 09 is the unavailable variant of 06. The alert cases below apply.

**Routine selection, fourth review.** On 2026-12-12 the user approved the waiting picker and the 3-, 5- and 15-minute examples as drawn. The main screen, Settings and idle picker retain the I52 designs. Selection takes effect immediately. Done dismisses the picker. Only Settings offers creation and editing.

**Accessibility, fifth review.** On 2026-12-12 the user approved the light, dark and largest-text layouts, wrapping and scrolling for long instructions, and the VoiceOver reading order below. I40 verifies these designs in the app.

**Return and step names, sixth review.** On 2026-12-12 the user approved the current segment on return, the timing summary for unnamed steps and the full instruction for long steps. The user also requested the [long text and Dynamic Type rules](../design/visual-language.md#long-text-and-dynamic-type) for all iOS designs and implementations. The countdown stays visible in the same position as instructions change. Scroll the instruction area only if the full text cannot fit.

I39 settles execution and recovery, I48 preserves the current UI while separating presentation, and I40 checks the designs against the agreed rules before building. If I39 changes a visible assumption, revisit that design with the user before implementation.

## Approved design

### 1. Follow a routine (07, 08)

Keep the [existing palette and type](../design/visual-language.md). Start with one sage card. Give the current instruction and segment countdown the most space. Label the smaller countdown “Break remaining”. Show step position, one repetition count when relevant, and a quiet preview of the next step. Omit progress dots and the extra progress bar. Keep the countdown in place as the text changes.

- **Controls.** Pause or Resume and Cancel only. Omit Back and Skip.
- **Wait and pause.** Distinguish “Wait” after a repetition from “Rest” after the whole routine. Include the final wait. Keep the instruction, repetition, and both times in place when paused. I39 settles resume and recovery rules.
- **Rest.** Reuse the plain Break countdown with “Routine complete”. Drop the next-step preview. An exact fit goes directly to Cycle complete.
- **Edge cases.** Draw a single unrepeated step, an unnamed step, a long instruction, and a return partway through a routine. A returning user should see the current action immediately.

Use [I37 timing](I37-step-timing-design.md) for Desk stretches throughout the new drawings. The table uses a 15-minute Break. The first step repeats 5 seconds of activity and 2 seconds of waiting ten times.

| Elapsed | What the user sees | Break remaining |
| --- | --- | --- |
| 0:12 | Wait after repetition 2 of 10, 0:02 left | 14:48 |
| 0:14 | Repetition 3 of 10, 0:05 left | 14:46 |
| 3:20 | Routine complete, rest | 11:40 |

### 2. Confirm Break (06, 09, 11)

Use one “Focus complete” layout with variants for Plain Break, a runnable routine, and an unavailable routine. 09 is the unavailable variant of 06. Show one explicit start action and keep Change reachable from Plain Break when alternatives exist. Choosing a row never starts Break.

Walk through the [I36 alert cases](I36-guided-break-design.md#behavior-table-for-starting-break) in the app and from the notification. An older OK cannot start a changed or unusable choice. Show why a selected routine cannot run and offer Start Plain Break. Distinguish a damaged selection from a missing one corrected to Plain Break under [I54](I54-routine-model.md).

### 3. Choose or edit (01, 02, 03, 10, 11, 15, 16)

Keep [I52's agreed selection model](I52-settings-design.md). Today's editor-only row is interim. A row tap moves the checkmark immediately. A separate edit control opens the routine without selecting it. Use ⓘ with a VoiceOver label, for example “Edit Desk stretches”.

Use the same checkmarked None and routine rows in both choose-only pickers. Keep fit checks out of Settings. Keep unavailable reasons at full contrast in the picker. Show the 3:20 routine against a 3-minute Break, then a 5-minute Break with 1:40 rest. Preserve the plain idle screen without a routine line and keep selection locked while running or paused.

## Screen walkthrough

The [main screens](../design/mockups/guided-break/overview-main.svg) show the three idle states. In [Settings](../design/mockups/guided-break/03-settings-routines.svg), choose Desk stretches. Follow the [selection board](../design/mockups/guided-break/overview-choose.svg) through Focus complete. Change opens the picker. Done closes it. Start Guided Break begins the first step.

| Screen | Review outcome | Reason |
| --- | --- | --- |
| 01, 15, 16 | Approved as drawn, including built Plain Break | Show the routine line only with a selection. An unavailable choice still allows Focus. |
| 02 | Approved as drawn in I52 | Display time left for rest or the reason a routine is unavailable. |
| 03, 10 | Approved as drawn in I52 | Retain the trailing ⓘ with a separate target labelled “Edit Desk stretches”. Opening the editor keeps the checkmark in place. |
| 06 | Updated and approved | Put the upcoming choice and length inside the amber card above one start action. Compare the [three variants](../design/mockups/guided-break/overview-confirm.svg). |
| 07 | Redesigned and approved | Replace dots, progress bar and navigation buttons with the [current segment and time](../design/mockups/guided-break/overview-follow.svg). “Next step” means the next distinct step. |
| 08 | Redesigned and approved | The [same Break continues](../design/mockups/guided-break/overview-rest.svg) after Relax. Show only the remaining time and “Routine complete”. At zero, show the built [Cycle complete](../design/screens/built/light-cycle-complete.jpg). |
| 09 | Updated and approved | Retain its ID as the unavailable variant of 06, with a reason and Start Plain Break. |
| 11 | Updated and approved | Use 02’s checkmarks and None. The [fit board](../design/mockups/guided-break/overview-fit.svg) compares separate cycles with locked durations. |

The [earlier versions](../design/guided-break.md#earlier-versions) preserve 06, 07, 08, 09 and 11 as drawn in I36. The replacement drawings use I37 timing and I52 selection.

### Confirmation walkthrough

Apply the [I36 table](I36-guided-break-design.md#behavior-table-for-starting-break) to one cycle at a time. “OK” below means the Focus alert action.

| Choice at confirmation | In the app | OK |
| --- | --- | --- |
| None, unchanged | Start Break. Offer Change if there are alternatives. | Start plain. |
| Desk stretches, unchanged and runnable | Start Guided Break. Omit “then rest” on an exact fit. | Start guided and open 07. |
| Too long, no steps, or damaged and still selected | 09 explains the reason at full contrast. Change or Start Plain Break. | Open 09 without starting. |
| Missing routine corrected to None | Show the correction notice and Start Break. | Show the correction without starting. |
| Switch between routines, to None, or from None after Focus | Show the current choice and its matching start action. | The old choice no longer matches. Show the current choice without starting. |
| Repeated action, stale cycle or launch reset | Keep the current state. | Ignore. |

### Accessibility walkthrough

- [Light, dark and largest text](../design/mockups/guided-break/overview-access.svg). Use one status group in reading order, for example “Step 1 of 4. Stretch your neck. Repetition 3 of 10. 5 seconds remaining. Break remaining, 14 minutes, 46 seconds.” Include Paused when applicable. For a wait, say which repetition just ended. Keep Pause or Resume, Cancel and the next step separately reachable. Avoid announcing every tick.
- [Return, unnamed and long steps](../design/mockups/guided-break/overview-return.svg). At 1:13 the second shoulder repetition starts. At Once omit the repetition count. Wrap user text, preserve the timing summary for an unnamed step, and scroll when necessary. At large sizes put controls and current information before the preview.
- Read the selected and unavailable states along with each picker row and its reason. Keep the edit button independent. At confirmation read the choice, reason or rest, and total Break duration before Change and the start action.

### Handoff

- **I39** decides how Resume continues a segment, how clock changes and recovery affect progress, how to handle invalid data during a run, and how Debug minutes scale segments. Include the wait after the last repetition. Compare a 3:20 total with 3:20 and 3:19 available in a model test, using second-level inputs. In the actual whole-minute UI use 3:00 and 3:01 routines against a 3-minute Break.
- **I40** rechecks the drawings against I39 before coding. Use one String Catalog entry with placeholders for the required and available durations on 09 and 11. Verify selection persistence, editing without selecting, unavailable reasons, alert entry, screen wake behavior and the exact-fit transition. Check a 50-character routine name and a 200-character step at default and largest text sizes. Switch between short and long steps and scroll the full instruction while the countdown stays in place. Verify VoiceOver and dark mode. Keep accessibility audits in `--allui`.

## Non-goals

- App code, saved data, notification changes, execution rules, sounds, speech or background guidance.
- Changes to the built editors or the plain timer. Reserve the [largest-text countdown issue](../design/screens/built/light-largest-text-focus-running.jpg) for a later timer review. Compare putting the countdown above locked setup controls and removing the running subtitle, redundant status sentence and disabled Start button.

## Plan

Tick an item only when it is done.

- [x] Walk through 07 and 08 with the user and record the proposed controls and any questions for I39.
- [x] Redraw step, wait, pause and rest, including the timing and recovery examples.
- [x] Review the confirmation variants and decide the role of 09 against the alert cases.
- [x] Review Settings, both pickers and main-screen entry points, including None, empty and unavailable states.
- [x] Review dark and largest-text variants and the proposed VoiceOver reading order.
- [x] Review return to the app, unnamed steps and the long instruction example.
- [x] Record the user's outcome per screen under the [design review rule](../design/README.md#design-review-before-building). Update the mockups, wireframes, flow, catalogue and overview boards together. Preserve historical drawings.
- [x] Record the checks and remaining decisions for I39 and I40. Update the mission and roadmap, mark this phase verified and move it to Completed once approved.
- [x] Open the requested draft PR.
- [x] Address any correctness findings and repeat affected checks after fixes.

## Checks

**Agent-run.** Regenerate and inspect the proposed drawings and boards. Check the timing table, exact fit, one second over, long and unnamed steps, final wait, and the changed-choice alert path. Verify relative links, matching screen statuses and `git diff --check`.

**User review.** Walk through a complete example from selection to Cycle complete. Check that the current instruction, both times, pause state and next action are clear in light and dark appearances and at the largest text size. Confirm each outcome before recording approval.

**Deferred verification.** No Xcode checks for this docs-only phase. I39 owns timing and lifecycle checks. I40 owns simulator flows, notification entry, UI tests, accessibility audits and user-reported VoiceOver checks. Drawings cannot verify runtime behavior.

## Review of the plan

Claude Code reviewed this plan on 2026-12-12, before implementation. The plan is accurate:

- The timing example matches I37 exactly (0:12 is the wait after repetition 2 with 2 s left; 0:14 starts repetition 3; the routine totals 3:20).
- Both side corrections match the code: the header controls in `visual-language.md`, and screen 16 not being built.
- All 327 links resolve, and the screen statuses match between the catalogue and the entries.
- Nothing moved out of I40 is lost.

The largest-text countdown issue is real: at the largest text size, the title and subtitle push the running countdown below the fold.

All six notes below were addressed in this PR. The original review is preserved here.

1. **Don't reopen I52's selection model.** Section 3 says "Compare today's Settings row … with I52's selection model", which reads as choosing between them. I52 already agreed the checkmark with a separate edit control; today's row, which opens the editor, is I38's interim. Reword it to confirm I52's model and review only the edit control's appearance and its VoiceOver label, for example "Edit Desk stretches".
2. **Give the plain-timer suggestions a home.** Moving the countdown above the locked setup controls, and removing the running subtitle, the extra status sentence, and the disabled Start button, appear only as a non-goal here and in one roadmap bullet. Add a "Later candidates" entry or a phase ID to the roadmap so they aren't lost, citing the largest-text screenshot.
3. **Align the branch with the phase.** The branch is `chore/I61-guided-break-plan`, but this is a numbered phase with a spec and a roadmap row. `AGENTS.md` keeps `chore/` for docs changes without a spec, and I59, also docs only, used `feat/`. Rename it to `feat/I61-guided-break-design-review` (`git branch -m`, while it is local only).

Small:

4. **Name the review's source.** The Decisions credit "the iOS review" without saying what or where it is; add the source and date.
5. **State the Break length.** The timing table assumes a 15-minute Break; say so in its heading or lead-in.
6. **Match the other phase specs.** Add "Tick an item only when it is done." above the Plan, and "Empty until verified." under Results.

## Results

**User-reported, 2026-12-12.** All six design reviews approved. The revised Paused label retains the original controls. The design now covers long instructions with a stationary countdown.

**Agent-run.** Inspected the rendered review boards. Regenerating all 44 SVGs twice gave identical files. Checked SVG parsing and references, five preserved originals against main, 389 relative links, 43 catalogue statuses and Git whitespace. All passed. Checked the alert cases against I36 and the timing examples against I37, including the last wait, recovery, exact fit and one second over. Addressed Claude’s six planning notes, including the [later timer candidate](../roadmap.md#later-candidates).

**PR review.** [Claude Code approved the design](https://github.com/evgenyb71/focustimer/pull/29#issuecomment-7652803697) with no correctness findings. Screens 09 and 11 now share “Needs 3 min 20 sec. Break is 3 min.” The planning notes above are resolved. After the wording change, all 44 generated drawings reproduced exactly, all 58 SVGs parsed, and the shared wording, relative links, statuses, timing, preserved originals and whitespace checks passed.

**Limits.** Design and documentation only. No Swift changes or Xcode runs. Runtime verification remains with I39 and I40 as described above.
