# iOS design

One place for how FocusTimer looks and is meant to look: screenshots of the built app, mockups of planned screens with their text wireframes, and the visual language. Phase specs keep the decisions and evidence; this folder keeps the pictures, so a later phase can find every screen without reading old specs.

- [Built app screens](built-app.md): screenshots of today's app in light and dark and at the largest text size, captured by [capture-design-screens.sh](../../../scripts/capture-design-screens.sh).
- [Visual language](visual-language.md): colours, type, components, and accessibility rules of the built app.
- [Guided Break screens](guided-break.md): the flow and the planned screens from [I36](../phases/I36-guided-break-design.md), each with a mockup and a text wireframe.
- [mockups/](mockups/): the SVG files, one per screen plus overview boards, drawn by [make-design-mockups.py](../../../scripts/make-design-mockups.py).

The [I61 design review](../phases/I61-guided-break-design-review.md) approved the updated selection, confirmation, guidance and rest designs. I40 builds selection and confirmation. [I62](../phases/I62-guided-break.md) builds guidance and rest, and its Xcode walkthrough passed. The versioned entries preserve the previous drawings. The [I40 walkthrough](../phases/I40-routine-selection.md#results) passed all six user checks.

## Status

Every screen has one status, shown on its own entry in the screen document and in the catalogue below; the two must match. A screen document can hold screens in different states.

| Status | Meaning |
| --- | --- |
| Proposed | Drafted for review; not agreed |
| Agreed | The user approved it in a phase spec; not built |
| Revisit | Agreed in direction, but the user asked for a redesign; the phase named redesigns it, with the user, before building it |
| Built | In the app, in a verified phase; the app is now the reference and the mockup is history |
| Superseded | Replaced by a later design; kept for the record, with a link to its replacement |

A mockup is never evidence of behavior. Built screens are checked in the app, and the phase spec records that check.

## Design review before building

Every phase that builds or changes a screen or flow starts by reviewing its designs here with the user, before any code. For each screen it records one outcome in its phase spec: approved as drawn, updated (redraw and note what changed), or redesigned (new design agreed first). A screen with status Revisit can only be redesigned. A screen with no design yet gets one, agreed with the user, first. After the review, update the screen's status and its entry here.

For each screen, apply the [long text and Dynamic Type rules](visual-language.md#long-text-and-dynamic-type). Review wrapping, stacking, scrolling and the placement of primary information before implementation. Verify the same cases in the app when the screen is built.

## Screen IDs

Each screen has a stable ID, `<area>/<NN-name>`, such as `guided-break/07-step-running`. It is the mockup's file name without `.svg`, the key in the script's `SCREENS`, and the anchor phase specs and reviews use to refer to a screen. Numbers are never reused, and an ID keeps its meaning: a different screen gets a new number.

## Screen catalogue

| ID | Screen | Status | Decided in | Builds it |
| --- | --- | --- | --- | --- |
| [guided-break/01-main-routine-chosen](mockups/guided-break/01-main-routine-chosen.svg) | Main screen, routine chosen | Built (I40) | [I36](../phases/I36-guided-break-design.md), [I52](../phases/I52-settings-design.md), [I40](../phases/I40-routine-selection.md) | I38, I40 |
| [guided-break/01-cycle-complete](mockups/guided-break/01-cycle-complete.svg) | Cycle complete with a routine | Built (I40) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/01-focus-running](mockups/guided-break/01-focus-running.svg) | Focus with a locked routine choice | Built (I40) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/02-routine-picker](mockups/guided-break/02-routine-picker.svg) | Break routine picker, choose only | Built (I40) | [I36](../phases/I36-guided-break-design.md), [I52](../phases/I52-settings-design.md), [I39](../phases/I39-guided-break-execution.md), [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/03-settings-routines](mockups/guided-break/03-settings-routines.svg) | Settings: routine list, Sounds and vibration, Help and About | Built (I69) | [I36](../phases/I36-guided-break-design.md), [I52](../phases/I52-settings-design.md), [I69](../phases/I69-cue-switches.md) | I38, I40; Help and About I55; Sounds and vibration I69 |
| [guided-break/04-routine-editor](mockups/guided-break/04-routine-editor.svg) | Routine editor with Repeat routine | Built (I39) | [I56](../phases/I56-routine-editor.md), [I39](../phases/I39-guided-break-execution.md) | I39 |
| [guided-break/05-step-editor](mockups/guided-break/05-step-editor.svg) | Step editor (fields illustrative) | Superseded by guided-break/12 and 13 (I37) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/06-focus-complete-guided](mockups/guided-break/06-focus-complete-guided.svg) | Focus complete, guided Break next | Built (I62) | [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I39](../phases/I39-guided-break-execution.md), [I40](../phases/I40-routine-selection.md), [I62](../phases/I62-guided-break.md) | I62 |
| [guided-break/06-focus-complete-corrected](mockups/guided-break/06-focus-complete-corrected.svg) | Focus complete after missing choice | Built (I40) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/06-large-choice](mockups/guided-break/06-large-choice.svg) | Confirmation with a long routine name | Built (I62) | [I40](../phases/I40-routine-selection.md), [I62](../phases/I62-guided-break.md) | I62 |
| [guided-break/06-large-choice.I40](mockups/guided-break/06-large-choice.I40.svg) | I40 with disabled guided start | Superseded by guided-break/06-large-choice (I62) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/07-step-running](mockups/guided-break/07-step-running.svg) | Guided Break, a step running | Built (I62) | [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I39](../phases/I39-guided-break-execution.md), [I62](../phases/I62-guided-break.md) | I62 |
| [guided-break/08-rest](mockups/guided-break/08-rest.svg) | Rest after the routine | Built (I62) | [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I62](../phases/I62-guided-break.md) | I62 |
| [guided-break/09-routine-too-long](mockups/guided-break/09-routine-too-long.svg) | Routine longer than the Break | Built (I40) | [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/10-settings-empty](mockups/guided-break/10-settings-empty.svg) | Settings, no routines yet | Built (I69) | [I36](../phases/I36-guided-break-design.md), [I52](../phases/I52-settings-design.md), [I69](../phases/I69-cue-switches.md) | I38, I40; Help and About I55; Sounds and vibration I69 |
| [guided-break/11-picker-while-waiting](mockups/guided-break/11-picker-while-waiting.svg) | Picker while waiting for Break | Built (I62) | [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I39](../phases/I39-guided-break-execution.md), [I40](../phases/I40-routine-selection.md), [I62](../phases/I62-guided-break.md) | I62 |
| [guided-break/11-picker-while-waiting.I40](mockups/guided-break/11-picker-while-waiting.I40.svg) | I40 with disabled guided start | Superseded by guided-break/11-picker-while-waiting (I62) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/12-step-editor-proposed](mockups/guided-break/12-step-editor-proposed.svg) | Step editor, one form | Built (I56) | [I37](../phases/I37-step-timing-design.md), [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/13-new-timed-step-proposed](mockups/guided-break/13-new-timed-step-proposed.svg) | New step, placeholders | Built (I56) | [I37](../phases/I37-step-timing-design.md), [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/14-add-step-menu-proposed](mockups/guided-break/14-add-step-menu-proposed.svg) | Add step menu of kinds | Proposed, set aside until a second kind of step | [I37](../phases/I37-step-timing-design.md) | Not scheduled |
| [guided-break/15-main-plain-break](mockups/guided-break/15-main-plain-break.svg) | Main screen, Plain Break | Built (I38) | [I52](../phases/I52-settings-design.md) | I38 |
| [guided-break/16-main-routine-unavailable](mockups/guided-break/16-main-routine-unavailable.svg) | Main screen, chosen routine cannot run | Built (I40) | [I52](../phases/I52-settings-design.md), [I40](../phases/I40-routine-selection.md) | I38, I40 |
| [guided-break/17-settings-authoring](mockups/guided-break/17-settings-authoring.svg) | Settings, authoring only (interim until I40) | Superseded by guided-break/03-settings-routines (I40) | [I38](../phases/I38-routine-list.md), [I55](../phases/I55-help-about.md) | I38; Help and About I55 |
| [guided-break/18-settings-authoring-empty](mockups/guided-break/18-settings-authoring-empty.svg) | Settings, no routines (interim until I40) | Superseded by guided-break/10-settings-empty (I40) | [I38](../phases/I38-routine-list.md), [I55](../phases/I55-help-about.md) | I38; Help and About I55 |
| [guided-break/19-routine-new](mockups/guided-break/19-routine-new.svg) | New Break routine | Built (I38), updated (I39) | [I38](../phases/I38-routine-list.md), [I39](../phases/I39-guided-break-execution.md) | I38, I39 |
| [guided-break/20-routine-page](mockups/guided-break/20-routine-page.svg) | Routine page (grown into 4 in I56) | Built (I38); grown into 4 (I56) | [I38](../phases/I38-routine-list.md) | I38 |
| [guided-break/21-routine-delete-confirm](mockups/guided-break/21-routine-delete-confirm.svg) | Delete confirmation | Built (I38) | [I38](../phases/I38-routine-list.md) | I38 |
| [guided-break/22-damaged-remove-confirm](mockups/guided-break/22-damaged-remove-confirm.svg) | Remove a damaged routine | Built (I38) | [I38](../phases/I38-routine-list.md) | I38 |
| [guided-break/23-routine-editor-empty](mockups/guided-break/23-routine-editor-empty.svg) | Routine editor, no steps | Built (I56) | [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/24-step-duration-wheel](mockups/guided-break/24-step-duration-wheel.svg) | Setting a duration | Built (I56) | [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/25-step-invalid](mockups/guided-break/25-step-invalid.svg) | A step that can't be saved | Built (I56) | [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/26-step-discard-confirm](mockups/guided-break/26-step-discard-confirm.svg) | Discard changes to a step | Built (I56) | [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/27-routine-editor-reorder](mockups/guided-break/27-routine-editor-reorder.svg) | Reordering steps | Built (I39) | [I56](../phases/I56-routine-editor.md), [I39](../phases/I39-guided-break-execution.md) | I39 |
| [guided-break/28-help](mockups/guided-break/28-help.svg) | Help with a one-minute routine | Built (I53) | [I53](../phases/I53-help-example.md) | I55, I39, I53 |
| [guided-break/28-help.I39](mockups/guided-break/28-help.I39.svg) | Help with Repeat routine | Superseded by guided-break/28-help (I53) | [I39](../phases/I39-guided-break-execution.md) | I39 |
| [guided-break/29-about](mockups/guided-break/29-about.svg) | About | Built (I55) | [I55](../phases/I55-help-about.md) | I55 |
| [guided-break/30-clock-change](mockups/guided-break/30-clock-change.svg) | Clock-change cancellation notice | Built (I39) | [I39](../phases/I39-guided-break-execution.md) | I39 |
| [guided-break/31-routine-recovery](mockups/guided-break/31-routine-recovery.svg) | Routine recovery cancellation notice | Built (I39) | [I39](../phases/I39-guided-break-execution.md) | I39 |
| [guided-break/32-missing-choice](mockups/guided-break/32-missing-choice.svg) | Missing routine at launch | Built (I40) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/33-durations](mockups/guided-break/33-durations.svg) | Durations on Ready | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/34-durations-wheel](mockups/guided-break/34-durations-wheel.svg) | Durations, wheel open | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/35-durations-complete](mockups/guided-break/35-durations-complete.svg) | Cycle complete, durations | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/36-durations-locked](mockups/guided-break/36-durations-locked.svg) | Focus running, locked durations | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/37-large-durations](mockups/guided-break/37-large-durations.svg) | Largest text, durations | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/38-large-wheel](mockups/guided-break/38-large-wheel.svg) | Largest text, wheel open | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/39-large-focus-running](mockups/guided-break/39-large-focus-running.svg) | Largest text, Focus running | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/40-large-break-paused](mockups/guided-break/40-large-break-paused.svg) | Largest text, Break paused | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/41-large-running-scrolled](mockups/guided-break/41-large-running-scrolled.svg) | Largest text, Focus running, scrolled | Built (I31) | [I31](../phases/I31-duration-entry.md) | I31 |
| [guided-break/42-sounds-and-vibration](mockups/guided-break/42-sounds-and-vibration.svg) | Sounds and vibration: switches for cues in the app | Built (I69) | [I69](../phases/I69-cue-switches.md) | I69 |
| [guided-break/16-main-routine-unavailable.I52](mockups/guided-break/16-main-routine-unavailable.I52.svg) | Unavailable routine with clock, I52 version | Superseded by guided-break/16-main-routine-unavailable (I40) | [I52](../phases/I52-settings-design.md) | None |
| [guided-break/01-main-routine-chosen.I52](mockups/guided-break/01-main-routine-chosen.I52.svg) | Main screen, Repeat off | Built (I40), single run | [I52](../phases/I52-settings-design.md) | I40 |
| [guided-break/01-main-routine-chosen.I36](mockups/guided-break/01-main-routine-chosen.I36.svg) | Main screen, routine chosen, I36 version | Superseded by guided-break/01-main-routine-chosen (I52) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/02-routine-picker.I36](mockups/guided-break/02-routine-picker.I36.svg) | Break routine picker, I36 version | Superseded by guided-break/02-routine-picker (I52) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/02-routine-picker.I39](mockups/guided-break/02-routine-picker.I39.svg) | Break routine picker, I39 version | Superseded by guided-break/02-routine-picker (I40) | [I39](../phases/I39-guided-break-execution.md) | None |
| [guided-break/02-routine-picker.I52](mockups/guided-break/02-routine-picker.I52.svg) | Break routine picker, I52 version | Superseded by guided-break/02-routine-picker (I39) | [I52](../phases/I52-settings-design.md) | None |
| [guided-break/03-settings-routines.I40](mockups/guided-break/03-settings-routines.I40.svg) | Settings with routines, without the Sounds and vibration row | Superseded by guided-break/03-settings-routines (I69) | [I52](../phases/I52-settings-design.md) | I40 |
| [guided-break/03-settings-routines.I36](mockups/guided-break/03-settings-routines.I36.svg) | Settings with routines, I36 version | Superseded by guided-break/03-settings-routines (I52) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/04-routine-editor.I36](mockups/guided-break/04-routine-editor.I36.svg) | Routine editor, I36 version | Superseded by guided-break/04-routine-editor (I56) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/04-routine-editor.I56](mockups/guided-break/04-routine-editor.I56.svg) | Routine editor, I56 version | Built (I56) | [I56](../phases/I56-routine-editor.md) | I56 |
| [guided-break/10-settings-empty.I40](mockups/guided-break/10-settings-empty.I40.svg) | Settings, no routines yet, without the Sounds and vibration row | Superseded by guided-break/10-settings-empty (I69) | [I52](../phases/I52-settings-design.md) | I40 |
| [guided-break/10-settings-empty.I36](mockups/guided-break/10-settings-empty.I36.svg) | Settings, no routines yet, I36 version | Superseded by guided-break/10-settings-empty (I52) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/06-focus-complete-guided.I36](mockups/guided-break/06-focus-complete-guided.I36.svg) | Screen 6, I36 version | Superseded by guided-break/06-focus-complete-guided (I61) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/06-focus-complete-guided.I39](mockups/guided-break/06-focus-complete-guided.I39.svg) | Guided confirmation, I39 version | Superseded by guided-break/06-focus-complete-guided (I40) | [I39](../phases/I39-guided-break-execution.md) | None |
| [guided-break/06-focus-complete-guided.I40](mockups/guided-break/06-focus-complete-guided.I40.svg) | Guided confirmation with disabled start | Superseded by guided-break/06-focus-complete-guided (I62) | [I40](../phases/I40-routine-selection.md) | I40 |
| [guided-break/06-focus-complete-guided.I61](mockups/guided-break/06-focus-complete-guided.I61.svg) | Focus complete, single run | Built (I40) | [I61](../phases/I61-guided-break-design-review.md) | I40 |
| [guided-break/07-step-running.I36](mockups/guided-break/07-step-running.I36.svg) | Screen 7, I36 version | Superseded by guided-break/07-step-running (I61) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/07-step-running.I61](mockups/guided-break/07-step-running.I61.svg) | Guided Break, single run | Built (I62) | [I61](../phases/I61-guided-break-design-review.md), [I62](../phases/I62-guided-break.md) | I62 |
| [guided-break/08-rest.I36](mockups/guided-break/08-rest.I36.svg) | Screen 8, I36 version | Superseded by guided-break/08-rest (I61) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/09-routine-too-long.I61](mockups/guided-break/09-routine-too-long.I61.svg) | Unavailable confirmation, I61 version | Superseded by guided-break/09-routine-too-long (I40) | [I61](../phases/I61-guided-break-design-review.md) | None |
| [guided-break/09-routine-too-long.I36](mockups/guided-break/09-routine-too-long.I36.svg) | Screen 9, I36 version | Superseded by guided-break/09-routine-too-long (I61) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/11-picker-while-waiting.I36](mockups/guided-break/11-picker-while-waiting.I36.svg) | Screen 11, I36 version | Superseded by guided-break/11-picker-while-waiting (I61) | [I36](../phases/I36-guided-break-design.md) | None |
| [guided-break/11-picker-while-waiting.I39](mockups/guided-break/11-picker-while-waiting.I39.svg) | Waiting picker, I39 version | Superseded by guided-break/11-picker-while-waiting (I40) | [I39](../phases/I39-guided-break-execution.md) | None |
| [guided-break/11-picker-while-waiting.I61](mockups/guided-break/11-picker-while-waiting.I61.svg) | Waiting picker, I61 version | Superseded by guided-break/11-picker-while-waiting (I39) | [I61](../phases/I61-guided-break-design-review.md) | None |
| [guided-break/12-step-editor-proposed.I37](mockups/guided-break/12-step-editor-proposed.I37.svg) | Step editor, I37 version | Superseded by guided-break/12-step-editor-proposed (I56) | [I37](../phases/I37-step-timing-design.md) | None |
| [guided-break/13-new-timed-step-proposed.I37](mockups/guided-break/13-new-timed-step-proposed.I37.svg) | New step, I37 version | Superseded by guided-break/13-new-timed-step-proposed (I56) | [I37](../phases/I37-step-timing-design.md) | None |
| [guided-break/17-settings-authoring.I38](mockups/guided-break/17-settings-authoring.I38.svg) | Settings, authoring only, I38 version | Superseded by guided-break/17-settings-authoring (I55) | [I38](../phases/I38-routine-list.md) | None |
| [guided-break/18-settings-authoring-empty.I38](mockups/guided-break/18-settings-authoring-empty.I38.svg) | Settings, no routines, I38 version | Superseded by guided-break/18-settings-authoring-empty (I55) | [I38](../phases/I38-routine-list.md) | None |
| [guided-break/27-routine-editor-reorder.I56](mockups/guided-break/27-routine-editor-reorder.I56.svg) | Reordering steps, I56 version | Built (I56) | [I56](../phases/I56-routine-editor.md) | I56 |

The current screens (idle, Focus and Break running, paused, Focus complete, Cycle complete) are Built and have no mockups: see the [built app screens](built-app.md).

## Working with this folder

- **Changing a screen:** edit its drawing function in the script and its text wireframe together, regenerate, and record the decision in the current phase spec. Change the status if the change is agreed or built.
- **Adding a screen:** add a drawing function and a `SCREENS` entry in the script, an entry with its status line in the screen document, and a catalogue row here. Number screens in order within their area.
- **Annotations** (phase IDs, notes on rules, "illustrative") go in the `SCREENS` notes, drawn below the phone, and in the screen entry's text. Only text the app would show goes inside the phone. Alternative states, such as an empty list, get their own screen.
- **A new area** (for example Stage 3's Live Activity) gets its own screen document and its own folder under `mockups/`.
- **When a screen is built,** mark it Built here and in its entry, name the phase that built it and the design it implemented (its ID and the phase that agreed it), and recapture the [built app screens](built-app.md#refreshing) with it added. Keep the mockup.

## Revisions

Edits that keep what was agreed (wording, spacing, fixing an example) overwrite the drawing; Git history keeps the earlier one.

When a later phase replaces an agreed design, keep the old one referable:

1. Before regenerating, copy the old SVG to a versioned name, `NN-name.<phase that agreed it>.svg` (for example `07-step-running.I36.svg`). The script never writes versioned names, so the copy stays.
2. Add a catalogue row for the versioned file with status "Superseded by" the current ID, and set the same on a versioned entry in the screen document.
3. Record in the new phase spec which version it replaced and why.

The unversioned ID always shows the current design, so current links stay short.

From the repository root, regenerate every mockup (needs only Python 3), or recapture the screenshots (builds the app; use a simulator you are not using):

```sh
python3 scripts/make-design-mockups.py
```

```sh
scripts/capture-design-screens.sh
```

Check the result by opening the files, for example in Xcode, Safari, or on GitHub, and with `git diff`.
