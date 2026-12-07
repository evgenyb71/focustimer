# I56 Routine and step editor

Status: verified

## Goal

Grow the I38 routine page into the routine editor (screen 4) and build the step editor and new-step form (screens 12 and 13). From a routine's row in Settings the user can rename the routine, add a step (Add step opens the new-step form directly), edit, duplicate, reorder, and delete steps, and see the routine's total from its segments. Settings still makes no check against the Break. Nothing chooses or runs a routine yet: Break stays plain until I39 and I40.

Roadmap exit check: the design review records screens `guided-break/04`, `12`, and `13` as approved, updated, or redesigned, and designs the states with no design yet (how an invalid step is shown, discarding unsaved changes, reordering) before any code. A step is saved only when it meets I37's bounds; a routine with no steps can be saved. Cancel with unsaved changes asks before discarding. A cycle starting while an editor is open follows I38's lock. Routines and steps survive relaunch. Unit tests cover step editing, ordering, duplication, validation, and the lock; the UI tests and accessibility audit cover the editors; the [I36 accessibility and theme handoff](I36-guided-break-design.md#accessibility-and-theme-handoff) checks are done for the new screens; the built app screens are recaptured.

## Decisions

User, 2026-12-07:

- **One phase:** the routine editor and the step editors ship together, because they share the save, cancel, and lock rules.
- **Lock:** if a cycle starts while any editor is open, for example through a Break alert's Restart, Settings closes and edits since the open editor was opened are discarded, as in I38. Steps already saved stay. `TimerStore` refuses step changes outside idle and completed, so the lock does not depend on the view.
- **Routine name:** stays required, trimmed, 1 to 50 characters; an emptied name reverts on going back (I38). No unnamed routines.
- **Checks:** Cmd+U and an editor walkthrough, listed below. VoiceOver and the largest text size are left to the automated audit.

Agent decisions, open to revision at the design review:

- **Screen 4 rework:** drop the "Fits your Break" line (I52) and Share routine (I51); show each step's I37 length and keep the routine total. Delete Break routine stays as built in I38.
- **Saving:** the routine page keeps I38's pattern (the name saves on going back). A step saves only through the step form's Save; reorder and delete from the list save as they happen.
- **Step rules:** the I54 step type stays the one owner of bounds, length, validity, and an unnamed step's text; the editor reads it rather than repeating the rules. No saved-format change is expected; if one becomes necessary, it takes the next `schemaVersion` and a migration test.

User, design review, 2026-12-07 (details under [Design review](#design-review)):

- **Routine editor:** step rows with I37 timing and length, Add step as the last row, and a Total row; a routine with no steps shows only Add step, with no "No steps yet" row (changed from the proposal).
- **Step editor:** a sheet with Cancel and Save for new and existing steps; times through an inline minutes-and-seconds wheel, Repeat through a stepper.
- **Invalid step:** Save unavailable, with one line under Step length giving the reason.
- **Reorder and delete:** Edit in the navigation bar, swipe also deletes, and deleting a step does not ask.
- **Duplicate:** in the step editor; it saves the step and adds a copy right after it.
- **Discard:** Cancel after a change asks "Discard your changes to this step?" Swiping the sheet down closes it like Cancel and discards the draft without asking (user, 2026-12-07, after the build; it replaces "swiping down asks").

User, after the agent-run results, 2026-12-07:

- **Audit allowances:** both accepted for now. Dynamic Type and VoiceOver polish can wait for a late phase, so they join [I30](../roadmap.md#supporting-quality-work-and-device-checks), which aims to remove them.

## Non-goals

- Choosing a routine, the None row, and the main-screen line and picker (I40).
- Running a guided Break, pause, Back, and Skip (I39).
- Help and About (I55), the library, examples, images, and sharing (I49, I53, I50, I51).
- A second kind of step (screen 14) and any cap on routine length.

## Plan

Tick an item only when it is done.

- [x] Design review: go through screens 4, 12, and 13 with the user; draw the invalid-step, discard-confirmation, and reordering states; record each screen as approved, updated, or redesigned.
- [x] Add step adding, editing, duplicating, reordering, and deleting to `TimerStore`, validated by the I54 step rules, saved through `SavedRecords`, and refused outside idle and completed.
- [x] Grow the routine page into the routine editor: steps with their lengths, the total, Add step, reordering, as approved.
- [x] Build the step editor and new-step form: placeholders, Repeat at Once with Wait after each hidden, the step length, Save only for a valid step, Duplicate and Delete.
- [x] Ask before discarding unsaved changes on Cancel; close Settings and discard on a cycle start.
- [x] Add Swift Testing tests for step editing, ordering, duplication, validation, the lock, and relaunch; existing tests keep passing.
- [x] Extend the UI tests and accessibility audit to the routine editor and step editors, seeding routines through launch arguments.
- [x] Check the I36 accessibility and theme handoff items for the new screens.
- [x] Run `scripts/test.sh` and `scripts/test.sh --ui`; record the output in Results.
- [x] User: run Cmd+U and the walkthrough; record in Results as user-reported.
- [x] Update the design folder (statuses, entries, recaptured built app screens), the tech stack, and the mission.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR with screenshots; fix correctness findings from the Codex review and rerun the affected checks.

## Design review

Round 1, 2026-12-07. User, the same day: every recommendation accepted except the empty routine in topic 1, which shows an empty Steps section with Add step only. Proposals are drawn in the [design folder](../design/guided-break.md): boards [routine editor](../design/mockups/guided-break/overview-editor.svg), [step editor](../design/mockups/guided-break/overview-steps.svg), and [step editor states](../design/mockups/guided-break/overview-step-states.svg). The agreed versions of screens 4, 12, and 13 are kept as `04-routine-editor.I36.svg`, `12-step-editor-proposed.I37.svg`, and `13-new-timed-step-proposed.I37.svg`.

### Topic 1: the routine editor (screens 4 and 23)

| Point | Recommendation | Alternative |
| --- | --- | --- |
| Step rows | Name, then I37 timing ("10 × 5 s, wait 2 s"), with the step length on the right; an unnamed step shows its timing as its title (I54) | Timing only on the right, one line per step |
| Add step | The last row of Steps, opening the new-step form directly (screen 13) | A + button in the navigation bar |
| Total | Its own row under Steps, "Total 3:20"; hidden with no steps | Footer text under Steps; or I36's tinted card, which reads like a check |
| No steps | "No steps yet" and Add step; no Edit and no total (screen 23) | An empty Steps section with Add step only (**chosen**; still no Edit and no total) |

Decision: accepted, except no steps, which shows an empty Steps section with Add step only.

### Topic 2: how a step opens

| Option | For | Against |
| --- | --- | --- |
| **A. A sheet with Cancel and Save, for new and existing steps** (recommended) | Matches New Break routine (screen 19); a step is saved deliberately, which I37's "saved only when valid" needs | A second sheet over Settings (I38 saw "Conversion error!" console noise from stacked sheets) |
| B. A page pushed inside Settings, saved on going back | No stacked sheet; like the routine name | An invalid step has nowhere clear to go when the user taps back |

Decision: A, accepted.

### Topic 3: entering times (screens 12 and 24)

| Option | For | Against |
| --- | --- | --- |
| **A. Tap a time to open a minutes-and-seconds wheel in place; Repeat uses a stepper showing Once, 2 ×, … 100 ×** (recommended) | Like Clock's timer and Calendar's inline pickers; the wheel only offers 0–60 min and 0–59 s, so most bad values can't be entered | Long waits take a few spins; 60 min must force seconds to 0 |
| B. Number fields with the number pad | Quick for people who type | Needs a unit rule (seconds? m:ss?) and more ways to be invalid |
| C. Steppers for everything | One control | Far too slow for minutes |

Decision: A, accepted.

### Topic 4: a step that can't be saved (screens 13 and 25)

| Point | Recommendation | Alternative |
| --- | --- | --- |
| Save | Unavailable while the step is invalid; with A in topic 3, that means a duration of 0 or no duration yet | Always available, showing the problem on tap |
| The reason | One line under Step length: "Set a duration to save this step." for a new step (grey); "Duration must be 1 s to 60 min." for a duration set to 0 (amber, with the value in amber) | Red text beside the field |
| Name | Stops at 200 characters as you type, as the routine name stops at 50 | A counter |

Decision: recommendation accepted.

### Topic 5: reordering and deleting steps (screen 27)

| Option | For | Against |
| --- | --- | --- |
| **A. Edit in the navigation bar shows − and ≡ on each step; Done ends it; swipe left also deletes** (recommended) | The standard iOS list pattern (Reminders, Health); clear handles; works with VoiceOver's move actions | One extra tap to reorder |
| B. Handles always visible, as in I36's screen 4 | Reorder at once | The handles crowd every row and suggest editing even when browsing |

Deleting a step needs no confirmation in either option: a step is quick to recreate, and the routine's own delete keeps its confirmation. Reordering and deleting save as they happen, like the routine name.

Decision: A, accepted.

### Topic 6: Duplicate (screen 12)

| Option | For | Against |
| --- | --- | --- |
| **A. Duplicate step in the step editor saves the step and adds a copy right after it, then closes** (recommended) | Supports I37's "Duplicate makes the second side": edit "Left hand", duplicate, rename the copy; unavailable while the step is invalid | Saves without tapping Save |
| B. A swipe or long-press action on the step row | No sheet needed | Hidden; a second place for row actions |

Decision: A, accepted.

### Topic 7: discarding changes (screen 26)

Cancel, or swiping the sheet down, after a change asks "Discard your changes to this step?" with **Discard Changes** and **Keep Editing**, the standard iOS pattern. Without changes the sheet just closes. A cycle starting closes everything without asking (decided above).

Decision: accepted. Later the same day the user changed the swipe: it closes the sheet and discards, without asking (see Decisions).

### Screens to review

User, 2026-12-07. The earlier versions of 4, 12, and 13 are Superseded and kept under their versioned names.

| Screen | What to check | Outcome |
| --- | --- | --- |
| [4 Routine editor](../design/guided-break.md#4-routine-editor) (Agreed in I36) | Reworked: I37 timing and lengths, Total row, no fit line or Share | Updated (I56) |
| [12 Step editor](../design/guided-break.md#12-step-editor-proposed) (Agreed in I37) | Sheet, time fields, stepper, Step length row, Duplicate and Delete | Updated (I56) |
| [13 New step](../design/guided-break.md#13-new-step-proposed) (Agreed in I37) | Placeholders, Save unavailable, the hint | Updated (I56) |
| [23 Routine editor, no steps](../design/guided-break.md#23-routine-editor-no-steps) | New screen | Approved, changed: no "No steps yet" row |
| [24 Setting a duration](../design/guided-break.md#24-setting-a-duration) | New screen: the inline wheel | Approved (new screen) |
| [25 A step that can't be saved](../design/guided-break.md#25-a-step-that-cant-be-saved) | New screen: the invalid state | Approved (new screen) |
| [26 Discard changes](../design/guided-break.md#26-discard-changes) | New screen: wording | Approved (new screen) |
| [27 Reordering steps](../design/guided-break.md#27-reordering-steps) | New screen: Edit mode | Approved (new screen) |

## Checks

Agent-run: `scripts/test.sh` and `scripts/test.sh --ui`.

User-reported, in Xcode, with `scripts/debug-minute.sh 10`:

1. Cmd+U passes.
2. Open a routine with no steps, add a step through Add step: placeholders show, Repeat starts at Once, and Wait after each appears only from 2 repetitions. Save is unavailable for an invalid step.
3. Edit a step and check its length and the routine total; duplicate a step, reorder steps, and delete one.
4. Change a step and tap Cancel: the app asks before discarding.
5. Relaunch: routines, steps, and their order are unchanged.
6. Open a step editor in Cycle complete, then use the Break alert's Restart: Focus starts, Settings closes, and the unsaved step is discarded.
7. Light and dark appearance look right on the new screens.

Stays unverified: VoiceOver and the largest text size by hand (the automated audit covers them); a physical device.

## Results

Agent-run, 2026-12-07, on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 367, passed 367, failed 0, skipped 0, expected failures 0
PASSED
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 4, passed 4, failed 0, skipped 0, expected failures 0
PASSED
```

The unit tests are I38's 336 plus 31 new ones: `TimerStoreStepEditingTests` (adding, trimming, invalid steps and the bounds, editing, a step saved out of range, duplicating, ordering, deleting down to no steps, the lock, Cycle complete, relaunch, and the total and summary) and `StepDraftTests` (the new step's empty state, when Save is available and the reason when not, unsaved changes, the hidden wait at Once, and the wheels' 60-minute limit). The UI run adds `testAddDiscardDuplicateAndDeleteSteps` (a step through the wheel, Save waiting for a duration, the discard question, Duplicate, swipe to delete, and the count in Settings) and audits three new screens at the default size: the routine editor with steps, an existing step, and a new step. The empty routine editor is the existing routinePage audit. `--allui` was not run.

Reordering is covered by unit tests only: dragging in XCUITest is unreliable, so no UI test drags a step.

What the audit and screenshots found, and what changed:

- **Repeat at the largest sizes:** the stepper squeezed the label into "Re-peat". At accessibility sizes the count now sits under the label.
- **The Repeat stepper** now reads "Repeat" and the count once, instead of the label and count as separate texts and again inside the stepper.
- **The navigation-bar allowance** looked only at the first navigation bar. A step's sheet sits over Settings, so the test now checks every bar for the button.

Two allowances were added to the audit, each with its reason in the test. The user accepted both on 2026-12-07, with their removal moved to roadmap I30; the audit is not recorded as clean:

1. **Dynamic Type, "partially unsupported", on the editor's conditionally shown rows:** Total and its value, Wait after each and its value, Duplicate step, Delete step, and the line under Step length. The audit gives only "User will not be able to change the font size of this SwiftUI.AccessibilityNode". Screenshots at accessibility sizes L and XXXL show their text growing like the rows beside it. Those rows are built the same way but always shown, and are not reported. Removing the semibold weight did not change the report.
2. **"Potentially inaccessible text", with no element, on a new step:** it comes from the word "Once" beside the Repeat stepper. The report goes away when the count shows "1 ×" (and "10 ×" on an existing step passes). It stays with "Once" in regular or semibold weight, and with the stepper as the count's only label. "Once" is the agreed I37 wording, so it was kept.

**Changed from the design review:** screen 26 had swiping down ask, like Cancel, but SwiftUI offers no supported way to ask on a swipe. The first build disabled the swipe while there were changes. The user then decided (2026-12-07) that swiping down closes the sheet and discards the draft, like a Cancel without the question; Cancel itself still asks.

After the swipe change, both suites were rerun with the same counts: 367 of 367 unit tests and 4 of 4 UI tests.

The simulator sometimes refused to launch the UI test runner ("Busy, Application failed preflight checks"), usually right after another run on the same booted simulator; a rerun from a shut-down simulator worked each time. No device was reset.

User-reported, 2026-12-07: Cmd+U and the editor walkthrough passed (the Checks above, light and dark included). The user did not list each check, the device, or the OS.

[I36 accessibility and theme handoff](I36-guided-break-design.md#accessibility-and-theme-handoff) for the new screens:

- **Long names wrap:** checked in screenshots at accessibility size L, where a long step name wraps over three lines.
- **Largest text size:** screenshots at XXXL; the Repeat label no longer hyphenates. The audit at that size (`--allui`) was not run.
- **Dark mode:** user-reported in the walkthrough and recaptured below.
- **VoiceOver reads each step with its timing:** each step row is one element, for example "Shoulders up, 10 × 3 s, 30 s", as the UI tests' accessibility tree shows. Not checked by hand with VoiceOver.
- **Validation messages readable:** the line under Step length is in secondary text or amber, both checked against the palette's contrast rules; the audit passed at the default size.

Design folder: screens 4, 12, 13, and 23 to 27 are marked Built (I56); screen 20 is noted as grown into 4. The earlier versions of 4, 12, and 13 stay as Superseded. The main screens were recaptured with `scripts/capture-design-screens.sh`, and the Settings and editor screens, light and dark, with a temporary UI test that was removed afterwards.

Remaining limitations:

- The two audit allowances wait for I30; the audit is not clean.
- Swiping a step's sheet down discards changes without asking (user's decision).
- Reordering is tested by unit tests only.
- VoiceOver was not used by hand; `--allui` was not run; no physical device.

### Review

Codex review of the PR, posted 2026-12-07. It found the flow, reuse, and data handling sound, and raised one finding, fixed:

- **[P2] The seconds wheel disagreed with the 60-minute limit.** On a time wheel at 60 min, choosing 30 s left the wheel showing 30 s while the field, Step length, and the saved step said 60 min. A seconds change at 60 min clamped to the same 3600, so SwiftUI never redrew the wheel. The same wheel serves Wait after each. Fixed:
  - At 60 min the seconds wheel offers only 0 and is dimmed.
  - The wheels keep their own selection and snap seconds back to 0 at 60 min.
  - `StepDraft.seconds` still clamps as a backstop.
  - The new UI test `testSixtyMinutesKeepsTheSecondsWheelAtZero` follows Codex's steps. It chooses 30 s then 60 min, tries 30 s at 60 min, returns to 59 min 30 s, saves, and checks that the wheels, the field, and the saved step agree. Trying 30 s at 60 min may fail inside XCUITest because the wheel has no 30 s; the test expects that failure without requiring it. With the fix removed, the test fails.

Also changed after the review, at the user's request: a new step's Duration placeholder is now "0 s" instead of I37's example "30 s", which read as a default. The duration still starts unset (VoiceOver reads "Not set"), and Save waits for one. Screen 13's mockup and wireframe, and the new-step screenshot, were updated.

Agent-run after the fixes, 2026-12-07, iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 367, passed 367, failed 0, skipped 0, expected failures 0
PASSED
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 5, passed 4, failed 0, skipped 0, expected failures 1
PASSED
```

The expected failure is the tolerated wheel adjust above.

Codex re-review, posted 2026-12-07: the finding is resolved and there are no new actionable findings; Codex approved the PR for merge. Its independent run on iPhone 17, iOS 26.5, matched: 367 unit tests passed, and 5 UI tests ran (4 passed, 1 expected failure).
