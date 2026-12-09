# Guided Break screens

Planned screens from [I36](../phases/I36-guided-break-design.md) (1 to 11), [I37](../phases/I37-step-timing-design.md) (12 to 14), [I52](../phases/I52-settings-design.md) (15 and 16, and the redesigns of 1, 2, 3, and 10), [I38](../phases/I38-routine-list.md) (17 to 22, its authoring-only screens), [I56](../phases/I56-routine-editor.md) (23 to 27, the editor states, and the updates to 4, 12, and 13), and [I55](../phases/I55-help-about.md) (28 and 29, Help and About, and the updates to 17 and 18). Screens 4, 12, 13, and 15 to 29 are built (I38, I56, I55); the others are not, and several were marked Revisit after the user's walkthrough: their phase redesigns them before building. Every phase that builds a screen reviews its design with the user first ([rule](README.md#design-review-before-building)). Each screen has its own status line; the [catalogue](README.md#screen-catalogue) lists the same values. Wording, layout, and controls are refined by the phase that builds each screen, and the decisions behind them are in the I36 spec.

The example throughout: Focus 45 min, Break 15 min, and the routine "Desk stretches" with four steps taking 2 min 40 s (the shoulder repetitions at 3 s, an illustration only), which leaves 12 min 20 s of rest. Times on different screens are consistent with one Break deadline. Screens redesigned or added in I52 use the I37 timing instead: the same routine takes 3 min 20 s, leaving 11 min 40 s of rest.

Overview boards: [main screen](mockups/guided-break/overview-main.svg), [authoring routines (I38)](mockups/guided-break/overview-authoring.svg), [I38 states](mockups/guided-break/overview-authoring-states.svg), [choosing a routine](mockups/guided-break/overview-choose.svg), [managing routines](mockups/guided-break/overview-manage.svg), [following a routine](mockups/guided-break/overview-follow.svg), [step editor](mockups/guided-break/overview-steps.svg), [routine editor (I56)](mockups/guided-break/overview-editor.svg), [step editor states (I56)](mockups/guided-break/overview-step-states.svg), [Help and About (I55)](mockups/guided-break/overview-help.svg).

## Flow

1. **Set up, once.** Settings (gear in the header, in idle and completed) → New Break routine. Name it, add steps, see the total. With no routines, Settings offers only New Break routine, Help, and About.
2. **Choose.** Settings lists None (Plain Break) and each routine; tapping a row moves the checkmark, and ⓘ edits a routine. With a routine chosen, the main screen's Break row shows it ("Desk stretches · 3 min 20 s"), and tapping it opens the same list to choose only, which disables a routine that cannot run in this Break; in Plain mode the row shows only the duration, as today. Settings makes no such checks. Agreed in I52.
3. **Focus.** Unchanged: Start, the countdown, Pause and Cancel.
4. **Confirm Break.** "Focus complete" names what comes next ("Next: Desk stretches, 2 min 40 s, then rest") with Change, which opens the picker in choose-only form. One button starts it: "Start Guided Break" or "Start Break". The Focus alert's OK starts it only if the choice still matches what the alert named and can run; see the [behavior table](../phases/I36-guided-break-design.md#behavior-table-for-starting-break).
5. **Follow.** The guidance screen shows the current step and the Break's time left, with Pause, and keeps the screen awake. Screens 7 and 8 are being redesigned more simply; whether Back and Skip exist is decided in I39.
6. **Rest.** When the routine ends, the Break keeps counting: "Rest, routine done", 12:20 left.
7. **Finish.** Unchanged: "Cycle complete" with Restart and Done. Restart runs the same choice again.

## Screens

Each screen fixes only what it must offer. The mockup shows intent in the light theme; notes under the phone are design annotations, not app text. The collapsed text wireframe is the same screen in plain text, for diffs and quick reading.

### 1. Main screen, idle, routine chosen

**ID** `guided-break/01-main-routine-chosen` · **Status** Agreed: redesigned in I52 · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md) · **Builds it** I38, I40 · **Superseded by** none

I52 design, approved: in idle the header offers only Settings, since there is nothing to cancel. The Break row's routine line shows the chosen routine and its length, and opens the Break routine picker (screen 2). Plain mode is screen 15, and a chosen routine that cannot run is screen 16. The [I36 version](#1-i36-version) is kept below.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus / Break Timer             [⚙] │
│ Run Focus, confirm, then run Break. │
├─────────────────────────────────────┤
│ FOCUS TIMER                [−] [+]  │
│ 45 min                              │
│ ─────────────────────────────────── │
│ BREAK TIMER                [−] [+]  │
│ 15 min                              │
│ ◷ Desk stretches · 3 min 20 s     › │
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

**ID** `guided-break/02-routine-picker` · **Status** Agreed: redesigned in I52 · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md) · **Builds it** I40 · **Superseded by** none

I52 design, approved: the picker only chooses. It is the Settings list (screen 3) without its edit buttons: None (Plain Break) and each routine, with its length and the rest it leaves, and a checkmark on the current choice. Choosing takes effect at once, and Done closes the sheet. It has no Manage routines row: routines are managed in Settings, one tap away in the header. Only the main screen's routine line opens it; in Settings, choosing is part of the list itself (screen 3). Unlike Settings, it checks each routine against the current Break: one that cannot run is disabled, with its name dimmed and its reason at full contrast. The [I36 version](#2-i36-version) is kept below.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break routine                  Done │
├─────────────────────────────────────┤
│   None                              │
│   Plain Break, countdown only       │
│ ✓ Desk stretches                    │
│   3 min 20 s · 11 min 40 s rest     │
│   Eye rest                          │
│   1 min · 14 min rest               │
│   Neck reset                        │  name dimmed
│   No steps yet                      │  reason at full contrast
└─────────────────────────────────────┘
```

</details>

![Screen 2 mockup](mockups/guided-break/02-routine-picker.svg)

### 3. Settings with routines

**ID** `guided-break/03-settings-routines` · **Status** Agreed: redesigned in I52 · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md) · **Builds it** I38; Help and About I55 · **Superseded by** none

I52 design, approved (the user's layout): one general Settings list, opened from the gear in idle and completed, with two sections. **Routines** starts with None (Plain Break), which can be chosen but not edited, then lists each routine with its steps and length, and ends with New Break routine. Tapping a row chooses it and moves the checkmark; the info button (ⓘ) on a routine opens it for editing. Round 2: Settings is for designing routines, so it makes no checks against the Break. Any routine, even one with no steps or longer than the Break, can be chosen or edited here, and its row shows only facts such as its steps and length. A user can design a routine first and set the Break length afterwards. The checks happen on the main screen: the routine line (screens 1 and 16), its picker (screen 2), and starting Break. The second section holds Help and About, whose content I55 designs. The choose and edit controls follow the current Apple Human Interface Guidelines, checked at I38's design review; the mockup uses the Wi-Fi list pattern (checkmark on the left, ⓘ on the right). Guidance settings join later as their own section (I41, I42). Choosing may stay unavailable in I38 until guided Breaks exist ([rollout gate](../roadmap.md#stage-2-guided-break), I38's row). Screen 10 is the same sheet before any routine exists. The [I36 version](#3-i36-version) is kept below.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│   None                              │
│   Plain Break, countdown only       │
│ ✓ Desk stretches                (i) │
│   4 steps · 3 min 20 s              │
│   Eye rest                      (i) │
│   2 steps · 1 min                   │
│   Neck reset                    (i) │
│   No steps                          │  a fact, not a warning
│ + New Break routine                 │
├─────────────────────────────────────┤
│ Help                              › │
│ About                             › │
└─────────────────────────────────────┘
```

</details>

![Screen 3 mockup](mockups/guided-break/03-settings-routines.svg)

### 4. Routine editor

**ID** `guided-break/04-routine-editor` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I36](../phases/I36-guided-break-design.md); reworked in [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

The routine page (screen 20) grown into the editor, inside Settings. Each step shows its name, its I37 timing, and its length; an unnamed step shows its timing as its title. Add step ends the list and opens the new-step form (screen 13). A Total row follows, with no check against the Break (I52), then Delete Break routine as built in I38. Edit in the navigation bar reorders and deletes steps (screen 27). A routine with no steps shows only Add step (screen 23). Share routine waits for I51. The I36 version, with the fit line, Share, and always-visible handles, is [kept below](#4-i36-version).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings   Desk stretches    Edit │
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │
├─────────────────────────────────────┤
│ STEPS                               │
│ Stretch your neck              1:10 │
│ 10 × 5 s, wait 2 s                  │
│ Shoulders up                   30 s │
│ 10 × 3 s                            │
│ Left hand down                 1:10 │
│ 10 × 5 s, wait 2 s                  │
│ Relax                          30 s │
│ 30 s                                │
│ + Add step                          │
├─────────────────────────────────────┤
│ Total                          3:20 │
├─────────────────────────────────────┤
│ Delete Break routine                │  red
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

**ID** `guided-break/10-settings-empty` · **Status** Agreed: redesigned in I52 · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md) · **Builds it** I38; Help and About I55 · **Superseded by** none

I52 design, approved, from the user's direction: a New Break routine button and the Help row, with no explanation, no extra link, and no example action, since that information would be used once. Demo routines are I53. None is not listed until a routine exists, because it would be the only choice. The [I36 version](#10-i36-version) is kept below.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│ [ New Break routine ]               │
├─────────────────────────────────────┤
│ Help                              › │
│ About                             › │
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

**ID** `guided-break/12-step-editor-proposed` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I37](../phases/I37-step-timing-design.md); updated in [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

An existing step, opened from its row as a sheet over Settings with Cancel and Save. One form for every step (I37): an optional name or description, a duration, a repeat count, and a wait after each repetition, which shows only when Repeat is 2 or more. Tapping a time opens a minutes-and-seconds wheel in place (screen 24); Repeat uses a stepper from Once to 100 ×. Step length is its own row. Duplicate step saves the step and adds a copy right after it; Delete step removes it without asking. Cancel after a change asks first (screen 26). Annotation: 10 × (5 s + 2 s wait) is 1:10; N repetitions have N waits. The I37 sketch is [kept below](#12-i37-version).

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
│ Repeat                 10 ×  [− +]  │
│ Wait after each             [ 2 s ] │
├─────────────────────────────────────┤
│ Step length                    1:10 │
├─────────────────────────────────────┤
│ Duplicate step                      │
│ Delete step                         │  red
└─────────────────────────────────────┘
```

</details>

![Screen 12 mockup](mockups/guided-break/12-step-editor-proposed.svg)

### 13. New step (proposed)

**ID** `guided-break/13-new-timed-step-proposed` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I37](../phases/I37-step-timing-design.md); updated in [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

A new step from Add step: placeholders show in grey, not values. The name's placeholder is the example "Relax"; Duration's is "0 s", because an example such as I37's "30 s" read as a default (user, 2026-12-07, after the Codex review). Repeat starts at Once, so Wait after each is hidden until the user raises the count. Save is unavailable until a duration is set, and a grey line under Step length says so. A new step has no Duplicate or Delete. Annotation: placeholders in the wireframe are in angle brackets. The ID predates the single form. The I37 sketch is [kept below](#13-i37-version).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel        New step         Save │  Save unavailable
├─────────────────────────────────────┤
│ NAME OR DESCRIPTION (OPTIONAL)      │
│ <Relax>                             │
├─────────────────────────────────────┤
│ Duration                    [ <0 s>]│
│ Repeat                 Once  [− +]  │
├─────────────────────────────────────┤
│ Step length                       — │
│ Set a duration to save this step.   │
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

### 15. Main screen, Plain Break

**ID** `guided-break/15-main-plain-break` · **Status** Built in [I38](../phases/I38-routine-list.md) · **Decided in** [I52](../phases/I52-settings-design.md) · **Builds it** I38 · **Superseded by** none

Today's idle screen with Settings in place of ×; the only visible change to the built app from I52. No routine line in Plain mode: the choice is made in Settings. The completed screen ("Cycle complete") also gains Settings in its header; it has no × today. While a timer runs or waits for Break, the header keeps ×, as today, and offers no Settings.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus / Break Timer             [⚙] │
│ Run Focus, confirm, then run Break. │
├─────────────────────────────────────┤
│ FOCUS TIMER                [−] [+]  │
│ 45 min                              │
│ ─────────────────────────────────── │
│ BREAK TIMER                [−] [+]  │
│ 15 min                              │
├─────────────────────────────────────┤
│                READY                │
│                --:--                │
│     Set durations and press Start.  │
├─────────────────────────────────────┤
│              [ Start ]              │
└─────────────────────────────────────┘
```

</details>

![Screen 15 mockup](mockups/guided-break/15-main-plain-break.svg)

### 16. Main screen, chosen routine cannot run

**ID** `guided-break/16-main-routine-unavailable` · **Status** Agreed · **Decided in** [I52](../phases/I52-settings-design.md) · **Builds it** I38, I40 · **Superseded by** none

The routine line when the chosen routine cannot run in the current Break, here after Break was shortened to 3 minutes: the name and the reason in amber, for example "Desk stretches needs 3 min 20 s", or "Neck reset has no steps". Start still runs Focus. At Focus complete only Plain Break can start, as the [I36 behavior table](../phases/I36-guided-break-design.md#behavior-table-for-starting-break) sets out. Tapping the line opens the picker.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus / Break Timer             [⚙] │
│ Run Focus, confirm, then run Break. │
├─────────────────────────────────────┤
│ FOCUS TIMER                [−] [+]  │
│ 45 min                              │
│ ─────────────────────────────────── │
│ BREAK TIMER                [−] [+]  │
│ 3 min                               │
│ ◷ Desk stretches needs 3 min 20 s › │  amber
├─────────────────────────────────────┤
│                READY                │
│                --:--                │
│     Set durations and press Start.  │
├─────────────────────────────────────┤
│              [ Start ]              │
└─────────────────────────────────────┘
```

</details>

![Screen 16 mockup](mockups/guided-break/16-main-routine-unavailable.svg)

### 17. Settings, authoring only (I38)

**ID** `guided-break/17-settings-authoring` · **Status** Built in [I38](../phases/I38-routine-list.md); Help and About built in [I55](../phases/I55-help-about.md) · **Decided in** [I38](../phases/I38-routine-list.md); updated in [I55](../phases/I55-help-about.md) · **Builds it** I38; Help and About I55 · **Superseded by** none

The interim Settings for the authoring-only rollout: the routine list without None or checkmarks, since choosing arrives with I40, then a second section with Help and About (I55), each opening its own page inside Settings (screens 28 and 29). Each row shows the routine's name and its steps and total, or "No steps yet", and opens its routine editor (screen 4) with a chevron, the standard control for a row that opens details. A damaged routine shows its name if it can be read, with "Can't be read" in amber; tapping it asks to remove it (screen 22). New Break routine ends the list (screen 19). Screen 3 stays the target that I40 and I55 complete.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│ Desk stretches                    › │
│ 4 steps · 3:20                      │
│ Eye rest                          › │
│ No steps yet                        │
│ Morning set                       › │  damaged
│ Can't be read                       │  amber
│ + New Break routine                 │
├─────────────────────────────────────┤
│ Help                              › │
│ About                             › │
└─────────────────────────────────────┘
```

</details>

![Screen 17 mockup](mockups/guided-break/17-settings-authoring.svg)

### 18. Settings, no routines (I38)

**ID** `guided-break/18-settings-authoring-empty` · **Status** Built in [I38](../phases/I38-routine-list.md); Help and About built in [I55](../phases/I55-help-about.md) · **Decided in** [I38](../phases/I38-routine-list.md); updated in [I55](../phases/I55-help-about.md) · **Builds it** I38; Help and About I55 · **Superseded by** none

The interim version of screen 10: New Break routine, then Help and About (I55). It matches screen 10, which has no None row either until a routine exists.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│ [ New Break routine ]               │
├─────────────────────────────────────┤
│ Help                              › │
│ About                             › │
└─────────────────────────────────────┘
```

</details>

![Screen 18 mockup](mockups/guided-break/18-settings-authoring-empty.svg)

### 19. New Break routine

**ID** `guided-break/19-routine-new` · **Status** Built in [I38](../phases/I38-routine-list.md) · **Decided in** [I38](../phases/I38-routine-list.md) · **Builds it** I38 · **Superseded by** none

Creating a routine: a modal page over Settings with Cancel and Save. Save is unavailable until the name has text other than spaces. The placeholder is an example, not a value. The routine is created with no steps and listed at the end.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel    New Break routine    Save │  Save unavailable
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │  placeholder
└─────────────────────────────────────┘
```

</details>

![Screen 19 mockup](mockups/guided-break/19-routine-new.svg)

### 20. Routine page (I38)

**ID** `guided-break/20-routine-page` · **Status** Built in [I38](../phases/I38-routine-list.md); grown into screen 4 by [I56](../phases/I56-routine-editor.md) · **Decided in** [I38](../phases/I38-routine-list.md) · **Builds it** I38; I56 grows it into screen 4 · **Superseded by** none

An existing routine in I38, opened from its row: its name and Delete Break routine. A changed name is saved when the user goes back; an empty name reverts to the last one. I56 adds the steps, the total, and Duplicate, growing this page into the routine editor (screen 4).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings     Desk stretches       │
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │
├─────────────────────────────────────┤
│ Delete Break routine                │  red
└─────────────────────────────────────┘
```

</details>

![Screen 20 mockup](mockups/guided-break/20-routine-page.svg)

### 21. Delete confirmation

**ID** `guided-break/21-routine-delete-confirm` · **Status** Built in [I38](../phases/I38-routine-list.md) · **Decided in** [I38](../phases/I38-routine-list.md) · **Builds it** I38 · **Superseded by** none

Delete Break routine asks first, with the standard iOS confirmation: the routine's name, that it can't be undone, the destructive action, and Cancel. Deleting returns to Settings.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│     Delete "Desk stretches"?        │
│      This can't be undone.          │
│       Delete Break routine          │  red
├─────────────────────────────────────┤
│              Cancel                 │
└─────────────────────────────────────┘
```

</details>

![Screen 21 mockup](mockups/guided-break/21-routine-delete-confirm.svg)

### 22. Remove a damaged routine

**ID** `guided-break/22-damaged-remove-confirm` · **Status** Built in [I38](../phases/I38-routine-list.md) · **Decided in** [I38](../phases/I38-routine-list.md) · **Builds it** I38 · **Superseded by** none

Tapping a damaged routine never opens it as a blank routine. It asks to remove it, with the same confirmation pattern. Until the user removes it, its saved data is kept unchanged, and saving the other routines writes it back as found (I54).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ "Morning set" can't be read, so it  │
│    can't be opened. Remove it?      │
│          Remove routine             │  red
├─────────────────────────────────────┤
│              Cancel                 │
└─────────────────────────────────────┘
```

</details>

![Screen 22 mockup](mockups/guided-break/22-damaged-remove-confirm.svg)

### 23. Routine editor, no steps

**ID** `guided-break/23-routine-editor-empty` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

Screen 4 for a routine with no steps, such as one just created: the Steps section holds only Add step. There is no Edit and no total until it has a step. A routine with no steps can be kept; it cannot run in a Break (I36), which the main screen explains, not Settings.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings   Desk stretches         │
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │
├─────────────────────────────────────┤
│ STEPS                               │
│ + Add step                          │
├─────────────────────────────────────┤
│ Delete Break routine                │  red
└─────────────────────────────────────┘
```

</details>

![Screen 23 mockup](mockups/guided-break/23-routine-editor-empty.svg)

### 24. Setting a duration

**ID** `guided-break/24-step-duration-wheel` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

Tapping a time field opens a wheel in place with minutes (0 to 60) and seconds (0 to 59); tapping the field again, or another field, closes it. Choosing 60 minutes sets the seconds to 0, so only 0 can be out of range. Wait after each uses the same wheel, where 0 is allowed.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel        New step         Save │
├─────────────────────────────────────┤
│ NAME OR DESCRIPTION (OPTIONAL)      │
│ <Relax>                             │
├─────────────────────────────────────┤
│ Duration                    [ 30 s ]│
│            0 min   30 s             │  wheel
│ Repeat                 Once  [− +]  │
├─────────────────────────────────────┤
│ Step length                    30 s │
└─────────────────────────────────────┘
```

</details>

![Screen 24 mockup](mockups/guided-break/24-step-duration-wheel.svg)

### 25. A step that can't be saved

**ID** `guided-break/25-step-invalid` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

An existing step whose duration was wheeled to 0: the value shows in amber, Step length shows a dash, and one amber line under it gives the reason. Save and Duplicate step are unavailable; Delete step still works. The rules come from the step model (I54), not the screen.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel          Step           Save │  Save unavailable
├─────────────────────────────────────┤
│ NAME OR DESCRIPTION (OPTIONAL)      │
│ Stretch your neck, move it back to  │
│ the max and hold                    │
├─────────────────────────────────────┤
│ Duration                    [ 0 s ] │  amber
│ Repeat                 10 ×  [− +]  │
│ Wait after each             [ 2 s ] │
├─────────────────────────────────────┤
│ Step length                       — │
│ Duration must be 1 s to 60 min.     │  amber
├─────────────────────────────────────┤
│ Duplicate step                      │  unavailable
│ Delete step                         │  red
└─────────────────────────────────────┘
```

</details>

![Screen 25 mockup](mockups/guided-break/25-step-invalid.svg)

### 26. Discard changes

**ID** `guided-break/26-step-discard-confirm` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

Cancel after any change to a step asks first, with the standard iOS confirmation. Without changes the sheet closes at once. Swiping the sheet down closes it and discards the changes without asking (user, 2026-12-07, during I56). A cycle starting closes Settings without asking and discards the changes (I38's lock).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│   Discard your changes to this      │
│   step?                             │
│   Discard Changes                   │  red
├─────────────────────────────────────┤
│   Keep Editing                      │
└─────────────────────────────────────┘
```

</details>

![Screen 26 mockup](mockups/guided-break/26-step-discard-confirm.svg)

### 27. Reordering steps

**ID** `guided-break/27-routine-editor-reorder` · **Status** Built in [I56](../phases/I56-routine-editor.md) · **Decided in** [I56](../phases/I56-routine-editor.md) · **Builds it** I56 · **Superseded by** none

Edit on screen 4 shows a delete control and a reorder handle on each step, and Done ends it. Swiping left on a step outside Edit also deletes it. Deleting a step does not ask; reordering and deleting save as they happen.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings   Desk stretches    Done │
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │
├─────────────────────────────────────┤
│ STEPS                               │
│ ⊖ Stretch your neck               ≡ │
│ ⊖ Shoulders up                    ≡ │
│ ⊖ Left hand down                  ≡ │
│ ⊖ Relax                           ≡ │
├─────────────────────────────────────┤
│ Total                          3:20 │
├─────────────────────────────────────┤
│ Delete Break routine                │  red
└─────────────────────────────────────┘
```

</details>

![Screen 27 mockup](mockups/guided-break/27-routine-editor-reorder.svg)

### 28. Help

**ID** `guided-break/28-help` · **Status** Built in [I55](../phases/I55-help-about.md) · **Decided in** [I55](../phases/I55-help-about.md) · **Builds it** I55 · **Superseded by** none

Help, opened from Settings: one scrolling page of short headed sections about what the app does today, namely the Focus → Break cycle, alerts, and designing Break routines. It does not describe choosing or following a routine, which arrives with I40. The final wording, checked against Apple's guidance, is I58.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings        Help              │
├─────────────────────────────────────┤
│ Focus and Break                     │  heading
│ Set how long Focus and Break last,  │
│ then tap Start. When Focus ends …   │
│ Alerts                              │  heading
│ FocusTimer alerts you when Focus …  │
│ Break routines                      │  heading
│ Here in Settings you can design …   │
└─────────────────────────────────────┘
```

</details>

![Screen 28 mockup](mockups/guided-break/28-help.svg)

### 29. About

**ID** `guided-break/29-about` · **Status** Built in [I55](../phases/I55-help-about.md) · **Decided in** [I55](../phases/I55-help-about.md) · **Builds it** I55 · **Superseded by** none

About, opened from Settings: the minimum until I58, namely the app's name, its version and build read from the app, and a card saying the data stays on this iPhone, with no account and no tracking. No icon and no links.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings        About             │
├─────────────────────────────────────┤
│             FocusTimer              │
│          Version 1.0 (1)            │
├─────────────────────────────────────┤
│ Your timers and routines stay on    │
│ this iPhone. No account, no         │
│ tracking.                           │
└─────────────────────────────────────┘
```

</details>

![Screen 29 mockup](mockups/guided-break/29-about.svg)

## Earlier versions

Designs replaced by a later phase, kept so that older specs and reviews stay readable. Their wireframes are in Git history.

### 1. I36 version

**ID** `guided-break/01-main-routine-chosen.I36` · **Status** Superseded by `guided-break/01-main-routine-chosen` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

The gear and × side by side, and a routine line with the 2:40 example. Walkthrough note: Settings instead of × in idle; hide the routine line in Plain mode. ![Screen 1, I36 version](mockups/guided-break/01-main-routine-chosen.I36.svg)

### 2. I36 version

**ID** `guided-break/02-routine-picker.I36` · **Status** Superseded by `guided-break/02-routine-picker` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

The picker with a Manage routines row and the out-of-scope "Morning mobility". ![Screen 2, I36 version](mockups/guided-break/02-routine-picker.I36.svg)

### 3. I36 version

**ID** `guided-break/03-settings-routines.I36` · **Status** Superseded by `guided-break/03-settings-routines` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

Settings with only Routines and a dimmed Guidance row. ![Screen 3, I36 version](mockups/guided-break/03-settings-routines.I36.svg)

### 4. I36 version

**ID** `guided-break/04-routine-editor.I36` · **Status** Superseded by `guided-break/04-routine-editor` (I56) · **Decided in** [I36](../phases/I36-guided-break-design.md)

Always-visible drag handles, I36 step lengths, a fits-the-Break line, and Share routine. ![Screen 4, I36 version](mockups/guided-break/04-routine-editor.I36.svg)

### 10. I36 version

**ID** `guided-break/10-settings-empty.I36` · **Status** Superseded by `guided-break/10-settings-empty` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

The empty state with an explanation, Add example routine, and New routine. ![Screen 10, I36 version](mockups/guided-break/10-settings-empty.I36.svg)

### 12. I37 version

**ID** `guided-break/12-step-editor-proposed.I37` · **Status** Superseded by `guided-break/12-step-editor-proposed` (I56) · **Decided in** [I37](../phases/I37-step-timing-design.md)

The I37 sketch: value boxes for every field, a tinted step-length card, and Duplicate and Delete as plain text. ![Screen 12, I37 version](mockups/guided-break/12-step-editor-proposed.I37.svg)

### 13. I37 version

**ID** `guided-break/13-new-timed-step-proposed.I37` · **Status** Superseded by `guided-break/13-new-timed-step-proposed` (I56) · **Decided in** [I37](../phases/I37-step-timing-design.md)

The I37 sketch of a new step, with "Step length appears when filled in". ![Screen 13, I37 version](mockups/guided-break/13-new-timed-step-proposed.I37.svg)

### 17. I38 version

**ID** `guided-break/17-settings-authoring.I38` · **Status** Superseded by `guided-break/17-settings-authoring` (I55) · **Decided in** [I38](../phases/I38-routine-list.md)

The routine list without Help and About, each routine with "No steps yet". ![Screen 17, I38 version](mockups/guided-break/17-settings-authoring.I38.svg)

### 18. I38 version

**ID** `guided-break/18-settings-authoring-empty.I38` · **Status** Superseded by `guided-break/18-settings-authoring-empty` (I55) · **Decided in** [I38](../phases/I38-routine-list.md)

Only New Break routine. ![Screen 18, I38 version](mockups/guided-break/18-settings-authoring-empty.I38.svg)
