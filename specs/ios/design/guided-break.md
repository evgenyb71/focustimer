# Guided Break screens

Planned screens from [I36](../phases/I36-guided-break-design.md) (1 to 11) and [I37](../phases/I37-step-timing-design.md) (12 to 14). **None is built**, and several are marked Revisit after the user's walkthrough: their phase redesigns them before building. Every phase that builds a screen reviews its design with the user first ([rule](README.md#design-review-before-building)). Each screen has its own status line; the [catalogue](README.md#screen-catalogue) lists the same values. Wording, layout, and controls are refined by the phase that builds each screen, and the decisions behind them are in the I36 spec.

The example throughout: Focus 45 min, Break 15 min, and the routine "Desk stretches" with four steps taking 2 min 40 s (the shoulder repetitions at 3 s, an illustration only), which leaves 12 min 20 s of rest. Times on different screens are consistent with one Break deadline.

Overview boards: [choosing a routine](mockups/guided-break/overview-choose.svg), [managing routines](mockups/guided-break/overview-manage.svg), [following a routine](mockups/guided-break/overview-follow.svg), [step editor](mockups/guided-break/overview-steps.svg).

## Flow

1. **Set up, once.** Settings (gear in the header, in idle and completed) → Routines → New routine, or Add example routine. Name it, add steps, see the total.
2. **Choose.** On the main screen, the Break row shows the chosen routine ("Desk stretches · 2 min 40 s") or "Plain Break". Tapping it opens a picker: Plain Break, each routine with its length, and Manage routines.
3. **Focus.** Unchanged: Start, the countdown, Pause and Cancel.
4. **Confirm Break.** "Focus complete" names what comes next ("Next: Desk stretches, 2 min 40 s, then rest") with Change, which opens the picker in choose-only form. One button starts it: "Start Guided Break" or "Start Break". The Focus alert's OK starts it only if the choice still matches what the alert named and can run; see the [behavior table](../phases/I36-guided-break-design.md#behavior-table-for-starting-break).
5. **Follow.** The guidance screen shows the current step and the Break's time left, with Pause, and keeps the screen awake. Screens 7 and 8 are being redesigned more simply; whether Back and Skip exist is decided in I39.
6. **Rest.** When the routine ends, the Break keeps counting: "Rest, routine done", 12:20 left.
7. **Finish.** Unchanged: "Cycle complete" with Restart and Done. Restart runs the same choice again.

## Screens

Each screen fixes only what it must offer. The mockup shows intent in the light theme; notes under the phone are design annotations, not app text. The collapsed text wireframe is the same screen in plain text, for diffs and quick reading.

### 1. Main screen, idle, routine chosen

**ID** `guided-break/01-main-routine-chosen` · **Status** Revisit: I52 redesigns · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I38, I40 · **Superseded by** none

Walkthrough note (2026-12-01): in idle the header should offer Settings instead of ×, since there is nothing to cancel, and the routine line should be hidden when Plain Break is chosen.

The Break row gains a routine line; the gear opens Settings.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus / Break Timer         [⚙] [×] │
│ Run Focus, confirm, then run Break. │
├─────────────────────────────────────┤
│ FOCUS TIMER                [−] [+]  │
│ 45 min                              │
│ ─────────────────────────────────── │
│ BREAK TIMER                [−] [+]  │
│ 15 min                              │
│ ⟳ Desk stretches · 2 min 40 s     › │
├─────────────────────────────────────┤
│                READY                │
│                --:--                │
│     Set durations and press Start.  │
├─────────────────────────────────────┤
│              [ Start ]              │
└─────────────────────────────────────┘
```

</details>

![Screen 1 mockup](mockups/guided-break/01-main-routine-chosen.svg)

### 2. Break routine picker

**ID** `guided-break/02-routine-picker` · **Status** Revisit: I52 redesigns · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I40 · **Superseded by** none

Walkthrough note (2026-12-01): Settings becomes a general screen with Break routine as one item, plus Help and About; I52 decides how this picker fits.

A sheet from the routine line in idle and completed. Annotation: an unavailable routine dims its control and name, never its reason.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break routine                  Done │
├─────────────────────────────────────┤
│ ○ Plain Break                       │
│   Countdown only                    │
│ ● Desk stretches        2 min 40 s  │
│   4 steps · 12 min 20 s rest        │
│ ○ Morning mobility        18 min    │  control and name dimmed
│   Needs 18 min; Break is 15 min     │  reason at full contrast
├─────────────────────────────────────┤
│ Manage routines                   › │
└─────────────────────────────────────┘
```

</details>

![Screen 2 mockup](mockups/guided-break/02-routine-picker.svg)

### 3. Settings with routines

**ID** `guided-break/03-settings-routines` · **Status** Revisit: I52 redesigns · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I38 · **Superseded by** none

Walkthrough note (2026-12-01): routines are short Break routines. "Morning mobility" (18 min) is out of scope, since FocusTimer is not an exercise app; redesigns use short examples.

Annotations: opens in idle and completed only. The Guidance rows arrive with I41 and I42. Screen 10 is the same sheet before any routine exists.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│ Desk stretches   4 steps · 2:40   › │
│ Morning mobility 9 steps · 18:00  › │
│ + New routine                       │
├─────────────────────────────────────┤
│ GUIDANCE                            │
│ Sounds, vibration, speech         › │
└─────────────────────────────────────┘
```

</details>

![Screen 3 mockup](mockups/guided-break/03-settings-routines.svg)

### 4. Routine editor

**ID** `guided-break/04-routine-editor` · **Status** Agreed; reviewed again in I38 · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I38 · **Superseded by** none

Walkthrough note (2026-12-01): not reviewed in detail; I38 reviews it before building.

Annotation: Share routine arrives with I51.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings      Desk stretches      │
├─────────────────────────────────────┤
│ NAME   Desk stretches               │
├─────────────────────────────────────┤
│ STEPS                               │
│ ≡ Stretch your neck   10 × 5 s  50 s│
│ ≡ Shoulders up        10 × 3 s  30 s│
│ ≡ Left hand down      10 × 5 s  50 s│
│ ≡ Relax               30 s      30 s│
│ + Add step                          │
├─────────────────────────────────────┤
│ Total 2 min 40 s                    │
│ Fits your 15 min Break: 12:20 rest  │
├─────────────────────────────────────┤
│ Share routine                       │
│ Delete routine                      │
└─────────────────────────────────────┘
```

</details>

![Screen 4 mockup](mockups/guided-break/04-routine-editor.svg)

### 5. Step editor

**ID** `guided-break/05-step-editor` · **Status** Superseded by screens 12 and 13 (I37) · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** none · **Superseded by** [12](#12-step-editor-proposed) and [13](#13-new-step-proposed)

Walkthrough note (2026-12-01): this does not work. Counted repetitions have no known duration (the user counts and the timer only clicks), and holds are timed separately. I37 designs step timing with the user before any model, and I38 redraws the editor.

Annotation: the fields illustrate the four capabilities; I37 decides the real ones.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel          Step           Save │
├─────────────────────────────────────┤
│ NAME                                │
│ Stretch your neck, move it back to  │
│ the max                             │
├─────────────────────────────────────┤
│ TIMING [ Total time | Repetitions ] │
│ Repetitions            10   [−] [+] │
│ Hold each              5 s  [−] [+] │
│ Pause between          0 s  [−] [+] │
│ Both sides                    [ off]│
├─────────────────────────────────────┤
│ Step length 50 s                    │
└─────────────────────────────────────┘
```

</details>

![Screen 5 mockup](mockups/guided-break/05-step-editor.svg)

### 6. Focus complete, guided Break next

**ID** `guided-break/06-focus-complete-guided` · **Status** Agreed · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I40 · **Superseded by** none

Walkthrough note (2026-12-01): fine for now.

Annotation: durations and steppers are locked while waiting; Change opens screen 11.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│                [cup]                │
│           Focus complete            │
│   Take a break when you're ready.   │
├─────────────────────────────────────┤
│ NEXT  Desk stretches, then rest     │
│       2 min 40 s of 15 min   Change │
├─────────────────────────────────────┤
│        [ Start Guided Break ]       │
└─────────────────────────────────────┘
```

</details>

![Screen 6 mockup](mockups/guided-break/06-focus-complete-guided.svg)

### 7. Guided Break, a step running

**ID** `guided-break/07-step-running` · **Status** Revisit: I39 and I40 redesign, likely without Back and Skip · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I40 · **Superseded by** none

Walkthrough note (2026-12-01): too complicated, and Back and Skip are probably not needed. Redesign before implementing.

Annotations: 12 seconds into the routine (two 5-second holds done, 2 seconds into the third), so 14:48 of the 15:00 Break is left. The screen stays awake. Back and Skip are illustrative; I39 decides what they do to the time.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Guided Break                [⏸] [×] │
├─────────────────────────────────────┤
│ STEP 1 OF 4          14:48 left     │
│ Stretch your neck, move it back to  │
│ the max                             │
│                                     │
│        Repetition 3 of 10 · Hold    │
│                0:03                 │
│        ▓▓▓▓▓▓▓▓░░░░░░░░░░           │
├─────────────────────────────────────┤
│ NEXT  Shoulders up · 10 × 3 s       │
├─────────────────────────────────────┤
│  [ ◀ Back ]              [ Skip ▶ ] │
└─────────────────────────────────────┘
```

</details>

![Screen 7 mockup](mockups/guided-break/07-step-running.svg)

### 8. Rest after the routine

**ID** `guided-break/08-rest` · **Status** Revisit: I40 simplifies · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I40 · **Superseded by** none

Walkthrough note (2026-12-01): make it simpler, close to today's plain countdown.

Annotation: the 2:40 routine is done and the Break continues; Back is illustrative, as on screen 7.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Guided Break                [⏸] [×] │
├─────────────────────────────────────┤
│               [leaf]                │
│                REST                 │
│                12:20                │
│   Routine done. Rest until Break    │
│   ends.                             │
├─────────────────────────────────────┤
│  [ ◀ Back ]                         │
└─────────────────────────────────────┘
```

</details>

![Screen 8 mockup](mockups/guided-break/08-rest.svg)

### 9. Failure: the chosen routine is longer than the Break

**ID** `guided-break/09-routine-too-long` · **Status** Agreed; I40 reviews whether it is needed · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I40 · **Superseded by** none

Walkthrough note (2026-12-01): fine for now; I40 reviews whether this screen is needed at all.

Annotation: the Focus alert's OK starts nothing in this case; it opens this screen. The same screen, with its own reason, covers every row of the [behavior table](../phases/I36-guided-break-design.md#behavior-table-for-starting-break) where Break does not start.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│                [cup]                │
│           Focus complete            │
├─────────────────────────────────────┤
│ ⚠ Morning mobility needs 18 min;    │
│   Break is 15 min.                  │
│                     Change routine  │
├─────────────────────────────────────┤
│         [ Start Plain Break ]       │
└─────────────────────────────────────┘
```

</details>

![Screen 9 mockup](mockups/guided-break/09-routine-too-long.svg)

### 10. Settings, no routines yet

**ID** `guided-break/10-settings-empty` · **Status** Revisit: I52 redesigns; example feature in I53 · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I38 · **Superseded by** none

Walkthrough note (2026-12-01): "Add example routine" should not be a main action, since users nearly always create their own; it may become help or a note, and an example or demo feature is its own phase (I53).

Annotation: the alternative state of screen 3, before any routine exists.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│ No routines yet. A routine guides   │
│ your Break with your own steps.     │
│ [ Add example routine ]             │
│ [ New routine ]                     │
├─────────────────────────────────────┤
│ GUIDANCE                            │
│ Sounds, vibration, speech         › │
└─────────────────────────────────────┘
```

</details>

![Screen 10 mockup](mockups/guided-break/10-settings-empty.svg)

### 11. Routine picker while waiting for Break

**ID** `guided-break/11-picker-while-waiting` · **Status** Agreed · **Decided in** [I36](../phases/I36-guided-break-design.md) · **Builds it** I40 · **Superseded by** none

Walkthrough note (2026-12-01): fine.

Opened by Change on "Focus complete". Annotation: choose only. Manage routines and Create a routine are not offered until the cycle ends, so routines cannot change mid-cycle. With no routines, the sheet lists only Plain Break.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break routine                  Done │
├─────────────────────────────────────┤
│ ○ Plain Break                       │
│   Countdown only                    │
│ ● Desk stretches        2 min 40 s  │
│   4 steps · 12 min 20 s rest        │
│ ○ Morning mobility        18 min    │  control and name dimmed
│   Needs 18 min; Break is 15 min     │  reason at full contrast
└─────────────────────────────────────┘
```

</details>

![Screen 11 mockup](mockups/guided-break/11-picker-while-waiting.svg)

### 12. Step editor (proposed)

**ID** `guided-break/12-step-editor-proposed` · **Status** Agreed; I38 designs the real editor from it · **Decided in** [I37](../phases/I37-step-timing-design.md) · **Builds it** I38 · **Superseded by** none

One form for every step, from the user's direction in I37: an optional name or description, a duration, a repeat count, and a wait after each repetition, which shows only when Repeat is 2 or more. Add step opens this form directly. It replaces screen 5; I38 designs the real editor from it. Annotation: 10 × (5 s + 2 s wait) is 1:10; N repetitions have N waits.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel          Step           Save │
├─────────────────────────────────────┤
│ NAME OR DESCRIPTION (OPTIONAL)      │
│ Stretch your neck, move it back to  │
│ the max and hold                    │
├─────────────────────────────────────┤
│ Duration                    [ 5 s ] │
│ Repeat                      [ 10 ×] │
│ Wait after each             [ 2 s ] │
├─────────────────────────────────────┤
│ Step length 1:10                    │
├─────────────────────────────────────┤
│ Duplicate step                      │
│ Delete step                         │
└─────────────────────────────────────┘
```

</details>

![Screen 12 mockup](mockups/guided-break/12-step-editor-proposed.svg)

### 13. New step (proposed)

**ID** `guided-break/13-new-timed-step-proposed` · **Status** Agreed; I38 designs the real editor from it · **Decided in** [I37](../phases/I37-step-timing-design.md) · **Builds it** I38 · **Superseded by** none

A new step: examples show as placeholder text (grey), not values. Repeat starts at Once, so Wait after each is hidden and the step is a plain timed step until the user raises the count. Annotation: placeholders in the wireframe are in angle brackets. The ID predates the single form; at Once a new step is the timed step the ID names.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel        New step         Save │
├─────────────────────────────────────┤
│ NAME OR DESCRIPTION (OPTIONAL)      │
│ <Relax>                             │
├─────────────────────────────────────┤
│ Duration                   [ <30 s>]│
│ Repeat                     [ Once ] │
├─────────────────────────────────────┤
│ Step length appears when filled in  │
└─────────────────────────────────────┘
```

</details>

![Screen 13 mockup](mockups/guided-break/13-new-timed-step-proposed.svg)

### 14. Add step menu (for later)

**ID** `guided-break/14-add-step-menu-proposed` · **Status** Proposed, set aside until a second kind of step is needed · **Decided in** [I37](../phases/I37-step-timing-design.md) · **Builds it** not scheduled · **Superseded by** none

Choosing a kind when adding a step, for the day a second, different kind of step exists: Add step opens a menu of kinds, each with a symbol and a one-line description. Not part of the first version, where Add step opens screen 12 directly. Annotation: the routine editor behind it is screen 4 as agreed in I36, whose step lengths predate the I37 rules.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ STEPS                               │
│ ≡ Stretch your neck   10 × 5 s  1:10│
│ ≡ Relax               30 s      0:30│
│ + Add step                          │
│   ┌─────────────────────────────┐   │
│   │ Timed                    ◷  │   │
│   │ One duration                │   │
│   │ Repeat                   ⟳  │   │
│   │ Repetitions, with a wait    │   │
│   └─────────────────────────────┘   │
└─────────────────────────────────────┘
```

</details>

![Screen 14 mockup](mockups/guided-break/14-add-step-menu-proposed.svg)
