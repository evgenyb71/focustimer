# Guided Break screens

The [catalogue](README.md#screen-catalogue) tracks each screen. For built screens use the [app screenshots](built-app.md). The [I61](../phases/I61-guided-break-design-review.md) approved designs cover choosing, confirming and following a routine. I40 implements the approved selection and confirmation screens. I62 adds guidance and rest.

Desk stretches has four steps. In a 15-minute Break the [I37 example](../phases/I37-step-timing-design.md#topic-3-the-example-routine-as-timelines) takes 3:20 and leaves 11:40 for rest. Earlier I36 drawings use 2:40 and are preserved [below](#earlier-versions).

Overview boards: [main screen](mockups/guided-break/overview-main.svg), [authoring routines (I38)](mockups/guided-break/overview-authoring.svg), [I38 states](mockups/guided-break/overview-authoring-states.svg), [choosing a routine](mockups/guided-break/overview-choose.svg), [managing routines](mockups/guided-break/overview-manage.svg), [following a routine](mockups/guided-break/overview-follow.svg), [step editor](mockups/guided-break/overview-steps.svg), [routine editor](mockups/guided-break/overview-editor.svg), [step editor states (I56)](mockups/guided-break/overview-step-states.svg), [Help and About](mockups/guided-break/overview-help.svg).

I39 variants: [repeating a routine](mockups/guided-break/overview-repeat.svg), [Ready and cancellation notices](mockups/guided-break/overview-notices.svg).

I61 variants: [confirmation](mockups/guided-break/overview-confirm.svg), [three Break lengths](mockups/guided-break/overview-fit.svg), [final wait and rest](mockups/guided-break/overview-rest.svg), [return and step names](mockups/guided-break/overview-return.svg), [dark mode and largest text](mockups/guided-break/overview-access.svg).

## Flow

1. **Set up, once.** Settings (gear in the header, in idle and completed) → New Break routine. Name it, add steps, see the total. With no routines, Settings offers only New Break routine, Help, and About.
2. **Choose.** Settings lists None (Plain Break) and each routine; tapping a row moves the checkmark, and ⓘ edits a routine. With a routine chosen, the main screen's Break row shows it ("Desk stretches · 3 min 20 s"), and tapping it opens the same list to choose only, which disables a routine that cannot run in this Break; in Plain mode the row shows only the duration, as today. Settings makes no such checks. Agreed in I52.
3. **Focus.** Unchanged: Start, the countdown, Pause and Cancel.
4. **Confirm Break.** Focus complete shows the choice and Break length. Change opens the choose-only picker when alternatives exist. Confirm with Start Break or Start Plain Break. Start Guided Break is enabled for a fitting routine and starts its first step immediately. The [alert rules](../phases/I36-guided-break-design.md#behavior-table-for-starting-break) also apply when the user changes their selection.
5. **Follow (I62).** Read the instruction and segment countdown, with Break remaining below. Each timed wait belongs to its repetition. Pause freezes both times. Active steps and waits keep the foreground screen awake. Pause, rest and leaving the app restore normal locking.
6. **Rest or repeat (I62).** With Repeat off, the 3:20 routine leaves 11:40 of rest. With Repeat on, run 2 starts immediately and the Break ends 1:40 into run 5. An exact fit goes directly to Cycle complete.
7. **Finish.** Unchanged: "Cycle complete" with Restart and Done. Restart runs the same choice again.

## Screens

Each screen fixes only what it must offer. The mockup shows intent in the light theme; notes under the phone are design annotations, not app text. The collapsed text wireframe is the same screen in plain text, for diffs and quick reading.

### 1. Main screen, idle, routine chosen

**ID** `guided-break/01-main-routine-chosen` · **Status** Built (I40) · **Decided in** [I36](../phases/I36-guided-break-design.md), [I52](../phases/I52-settings-design.md), [I40](../phases/I40-routine-selection.md) · **Builds it** I38, I40 · **Superseded by** none

In Ready and Cycle complete, tap the routine line to open the picker (screen 2). Show the name and length of one run. Add ↻ beside the duration only when Repeat routine is on. With Repeat off, keep the [I52 layout](mockups/guided-break/01-main-routine-chosen.I52.svg). Plain mode is screen 15, and a chosen routine that cannot run is screen 16. The [I36 version](#1-i36-version) is kept below.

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
│ ◷ Desk stretches · 3 min 20 s ↻   › │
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

Cycle complete uses the same selectable row. The choice applies to the next cycle. Restart starts Focus and Done returns to Ready.

![Cycle complete with a selected routine](mockups/guided-break/01-cycle-complete.svg)

During running and paused Focus, keep the routine readable with its repeat or warning symbol. Hide the chevron and make the row read-only until Focus ends.

![Focus with a locked routine choice](mockups/guided-break/01-focus-running.svg)

### 2. Break routine picker

**ID** `guided-break/02-routine-picker` · **Status** Built (I40) · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md), [I39](../phases/I39-guided-break-execution.md), [I40](../phases/I40-routine-selection.md) · **Builds it** I40 · **Superseded by** none

The routine line on the idle screen opens this choose-only sheet. Tapping a row moves the checkmark immediately. Done closes the picker. Editing stays in Settings. The [I52 picker](#2-i52-version) shows the duration and remaining rest for a routine that runs once.

Show ↻ before the repeat description and ⚠ before an unavailable reason. See the [I39 version](mockups/guided-break/02-routine-picker.I39.svg) for the earlier layout. For a repeating routine, show the duration of one run and “Repeats until Break ends”. Wrap the description when needed. One full run must fit. If a routine cannot run, dim its name and show the reason at full contrast in place of the summary.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break routine                  Done │
├─────────────────────────────────────┤
│   None                              │
│   Plain Break, countdown only       │
│ ✓ Desk stretches                    │
│   3 min 20 sec · ↻ Repeats until    │
│   Break ends                        │
│   Eye rest                          │
│   1 min · 14 min rest               │
│   Neck reset                        │  name dimmed
│   ⚠ No steps yet                    │  reason at full contrast
└─────────────────────────────────────┘
```

</details>

![Screen 2 mockup](mockups/guided-break/02-routine-picker.svg)

### 3. Settings with routines

**ID** `guided-break/03-settings-routines` · **Status** Built (I69) · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md); cue row in [I69](../phases/I69-cue-switches.md) · **Builds it** I38, I40; Help and About I55; Sounds and vibration I69 · **Superseded by** none

I52 design, approved (the user's layout): one general Settings list, opened from the gear in idle and completed, with two sections. **Routines** starts with None (Plain Break), which can be chosen but not edited, then lists each routine with its steps and length, and ends with New Break routine. Tapping a row chooses it and moves the checkmark; the info button (ⓘ) on a routine opens it for editing. Round 2: Settings is for designing routines, so it makes no checks against the Break. Any routine, even one with no steps or longer than the Break, can be chosen or edited here, and its row shows only facts such as its steps and length. A user can design a routine first and set the Break length afterwards. The checks happen on the main screen: the routine line (screens 1 and 16), its picker (screen 2), and starting Break. The second section holds Help and About, whose content I55 designs. The choose and edit controls follow the current Apple Human Interface Guidelines, checked at I38's design review; the mockup uses the Wi-Fi list pattern (checkmark on the left, ⓘ on the right). I69 adds Sounds and vibration above Help, which opens screen 42. The [layout before it](mockups/guided-break/03-settings-routines.I40.svg) is kept. Screen 10 is the same sheet before any routine exists. The [I36 version](#3-i36-version) is kept below.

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
│ Sounds and vibration              › │
│ Help                              › │
│ About                             › │
└─────────────────────────────────────┘
```

</details>

![Screen 3 mockup](mockups/guided-break/03-settings-routines.svg)

### 4. Routine editor

**ID** `guided-break/04-routine-editor` · **Status** Built (I39) · **Decided in** [I56](../phases/I56-routine-editor.md), [I39](../phases/I39-guided-break-execution.md) · **Builds it** I39 · **Superseded by** none

The [built I56 editor](#4-i56-version) gains one switch below Total in the same group. Total measures one run. Repeat routine starts off for new and existing routines. Its explanation wraps at the selected text size. At accessibility sizes the duration sits below Total, and the switch sits below its label and hint. The full list scrolls so Delete stays reachable. Settings never checks whether the routine fits a Break.

Tap a row to edit a step or Add step to create one (13). Edit reorders and deletes steps (27). With no steps (23), hide both Total and Repeat routine. An unnamed step keeps its timing as its title.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹ Settings   Desk stretches    Edit │
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │
├─────────────────────────────────────┤
│ STEPS                               │
│ Stretch your neck      1 min 10 sec │
│ 10 × 5 sec, wait 2 sec              │
│ Shoulders up                 30 sec │
│ 10 × 3 sec                          │
│ Left hand down         1 min 10 sec │
│ 10 × 5 sec, wait 2 sec              │
│ Relax                        30 sec │
│ 30 sec                              │
│ + Add step                          │
├─────────────────────────────────────┤
│ Total                  3 min 20 sec │
├─────────────────────────────────────┤
│ Repeat routine              [ Off ] │
│ Repeat until the Break ends.        │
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

**ID** `guided-break/06-focus-complete-guided` · **Status** Built (I62) · **Decided in** [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I39](../phases/I39-guided-break-execution.md), [I40](../phases/I40-routine-selection.md), [I62](../phases/I62-guided-break.md) · **Builds it** I62 · **Superseded by** none

Show the choice and total Break length in the amber card. I40 adds ↻ to the [I39 design](mockups/guided-break/06-focus-complete-guided.I39.svg) when Repeat is on. Start Guided Break is enabled for a fitting routine and starts its first step immediately. When Repeat is on and a full run fits, show the length of one run and “Repeats until Break ends”, as in both pickers. Wrap the summary at larger text sizes. When Repeat is off, keep the [single-run summary](#6-i61-version) with any remaining rest. Durations remain locked. Change opens 11 without starting Break. With None selected, show “Plain Break”, “Countdown only” and Start Break. Omit Change when there are no alternatives. See the [three variants](mockups/guided-break/overview-confirm.svg).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────────┐
│ Focus / Break Timer              [×]    │
│ Run Focus, confirm, then run Break.     │
├─────────────────────────────────────────┤
│              [cup]                      │
│           Focus complete                │
├─────────────────────────────────────────┤
│ Desk stretches              Change      │
│ 3 min 20 sec · ↻ Repeats until          │
│ Break ends                              │
│ Break · 15 min                          │
├─────────────────────────────────────────┤
│         [ Start Guided Break ]          │
└─────────────────────────────────────────┘
```

</details>

![Screen 6 mockup](mockups/guided-break/06-focus-complete-guided.svg)

If launch corrects a missing choice to Plain Break and Focus has expired, replace “Countdown only” with the [same correction as Ready](#32-missing-routine-at-launch). Require an explicit Start Break. The old alert cannot start the corrected choice.

![Screen 6 with a corrected choice](mockups/guided-break/06-focus-complete-corrected.svg)

At the largest text size, wrap the entire 50-character name and put Change below it. Allow the description and button to wrap and the page to scroll.

![Large-text confirmation](mockups/guided-break/06-large-choice.svg)

### 7. Guided Break, a step running

**ID** `guided-break/07-step-running` · **Status** Built (I62) · **Decided in** [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I39](../phases/I39-guided-break-execution.md), [I62](../phases/I62-guided-break.md) · **Builds it** I62 · **Superseded by** none

Since [I41](../phases/I41-in-app-cues.md), changes on this screen can vibrate, and a new step can play the default alert sound. The switches on [screen 42](#42-sounds-and-vibration) decide which; only the new-step ones start on (I69). The user approved the screen unchanged on 2026-12-28.

When notifications are disabled, show [“Notifications are off”](mockups/guided-break/overview-notifications-off.svg) at the bottom once per guided Break. At accessibility sizes the step card fills the screen, so show it at the top of the scrolling instruction area instead. Fade it after three seconds without covering or moving a countdown. Guidance and rest share this limit and omit the separate scheduling-failure message.

At 0:12, show “Wait after repetition 2 of 10” with 0:02 left and 14:48 remaining. At 0:14 the third repetition starts. When paused, keep both values, show “Paused” in bold amber at the top right of the card and replace Pause with Resume. [Compare all three states](mockups/guided-break/overview-follow.svg).

With Repeat on, show the run number beside the routine name, separate from the repetition count. Include the run in the VoiceOver status. With Repeat off, keep the [single-run design](#7-i61-version).

[Repeating example](mockups/guided-break/overview-repeat.svg). At 3:15, Relax has five seconds left. Preview “Next · Run 2” with “Stretch your neck”. At 3:34, run 2 is on repetition 3 with 11:26 of Break left. At 14:57, run 5 has three seconds left in Shoulders up. The Break ends before another step starts, so omit the preview.

“Next step” previews the next step in the current run. On the last step, preview the first step of the following run only if it will start before the deadline. Never preview a step beyond the Break. Omit repetition text at Once. Use the timing summary for an unnamed step and wrap long instructions. On return, show the current segment, with no replay of missed steps. [Examples](mockups/guided-break/overview-return.svg).

At the [largest text size](mockups/guided-break/overview-access.svg), keep the controls above the instruction and stack both time labels. Follow the [long text rules](visual-language.md#long-text-and-dynamic-type). Wrap the instruction first. At standard text sizes only, the current instruction may shrink by up to 10% if it overflows by itself. If only the next step is too long, keep the current instruction at full size in its usual position and scroll to the next step below it. At accessibility sizes, keep the full chosen size. Scroll the instruction and next-step preview together as needed while both countdowns and controls stay fixed.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────────┐
│ Guided Break                 [Ⅱ] [×]    │
│ Desk stretches · Run 2                  │
├─────────────────────────────────────────┤
│ STEP 1 OF 4                             │
│           Stretch your neck             │
│          Repetition 3 of 10             │
│                 0:05                    │
├─────────────────────────────────────────┤
│ Break remaining                 11:26   │
├─────────────────────────────────────────┤
│ NEXT STEP                               │
│ Shoulders up                            │
└─────────────────────────────────────────┘
```

</details>

![Screen 7 mockup](mockups/guided-break/07-step-running.svg)

### 8. Rest after the routine

**ID** `guided-break/08-rest` · **Status** Built (I62) · **Decided in** [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I62](../phases/I62-guided-break.md) · **Builds it** I62 · **Superseded by** none

The start of rest can vibrate once, without a sound ([I41](../phases/I41-in-app-cues.md)). Its switch starts off ([I69](../phases/I69-cue-switches.md)). The user approved the screen unchanged on 2026-12-28.

[The last wait, Once and rest](mockups/guided-break/overview-rest.svg) are distinct states. Step 1 includes a wait after repetition 10. The last step, Relax, runs once for 30 seconds. Rest shows the time remaining until the same Break deadline. Skip this screen on an exact fit. Cycle complete keeps Restart and Done.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────────┐
│ Break                        [Ⅱ] [×]    │
├─────────────────────────────────────────┤
│                [leaf]                   │
│                 Rest                    │
│                11:40                    │
│           Routine complete              │
└─────────────────────────────────────────┘
```

</details>

![Screen 8 mockup](mockups/guided-break/08-rest.svg)

### 9. Failure: the chosen routine is longer than the Break

**ID** `guided-break/09-routine-too-long` · **Status** Built (I40) · **Decided in** [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I40](../phases/I40-routine-selection.md) · **Builds it** I40 · **Superseded by** none

This is the unavailable variant of 06. Show ⚠ beside the reason in the [I61 layout](mockups/guided-break/09-routine-too-long.I61.svg). A selected routine that is too long, empty or damaged stays selected with a reason. Only an explicit Start Plain Break can start Break without changing the choice. A missing routine instead falls back to None with a correction notice. An older alert never starts a different choice. See the [I61 cases](../phases/I61-guided-break-design-review.md#confirmation-walkthrough).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────────┐
│ Focus / Break Timer              [×]    │
│ Run Focus, confirm, then run Break.     │
├─────────────────────────────────────────┤
│              [cup]                      │
│           Focus complete                │
├─────────────────────────────────────────┤
│ Desk stretches              Change      │
│ ⚠ Needs 3 min 20 sec. Break is 3 min.   │
│ Break · 3 min                           │
├─────────────────────────────────────────┤
│          [ Start Plain Break ]          │
└─────────────────────────────────────────┘
```

</details>

![Screen 9 mockup](mockups/guided-break/09-routine-too-long.svg)

### 10. Settings, no routines yet

**ID** `guided-break/10-settings-empty` · **Status** Built (I69) · **Decided in** [I36](../phases/I36-guided-break-design.md), redesigned in [I52](../phases/I52-settings-design.md); cue row in [I69](../phases/I69-cue-switches.md) · **Builds it** I38, I40; Help and About I55; Sounds and vibration I69 · **Superseded by** none

I52 design, approved, from the user's direction: a New Break routine button and the Help row, with no explanation, no extra link, and no example action, since that information would be used once. I53 later added an example to [Help](#28-help). None is not listed until a routine exists, because it would be the only choice. The [I36 version](#10-i36-version) is kept below.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Settings                       Done │
├─────────────────────────────────────┤
│ ROUTINES                            │
│ [ New Break routine ]               │
├─────────────────────────────────────┤
│ Sounds and vibration              › │
│ Help                              › │
│ About                             › │
└─────────────────────────────────────┘
```

</details>

![Screen 10 mockup](mockups/guided-break/10-settings-empty.svg)

### 11. Routine picker while waiting for Break

**ID** `guided-break/11-picker-while-waiting` · **Status** Built (I62) · **Decided in** [I36](../phases/I36-guided-break-design.md), [I61](../phases/I61-guided-break-design-review.md), [I39](../phases/I39-guided-break-execution.md), [I40](../phases/I40-routine-selection.md), [I62](../phases/I62-guided-break.md) · **Builds it** I62 · **Superseded by** none

Change opens the same choose-only list as 02. Add ↻ for repeat and ⚠ for unavailable reasons to the [I39 layout](mockups/guided-break/11-picker-while-waiting.I39.svg). Selection is immediate. Done dismisses the sheet. Neither starts Break. Repeat replaces the rest estimate only when a full run fits. Otherwise the reason takes priority. No creation, editing or duration changes during the cycle. If opened with no routines, only None is available. The [fit examples](mockups/guided-break/overview-fit.svg) show separate 3-, 5- and 15-minute cycles. A checkmark identifies the saved choice even if it is now unavailable. Dim the name and keep the explanation readable.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────────┐
│ Break routine                    Done   │
├─────────────────────────────────────────┤
│    None                                 │
│    Plain Break, countdown only          │
│  ✓ Desk stretches                       │
│    3 min 20 sec · ↻ Repeats until       │
│    Break ends                           │
│    Eye rest                             │
│    1 min · 14 min rest                  │
│    Neck reset                           │
│    ⚠ No steps yet                       │
└─────────────────────────────────────────┘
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

**ID** `guided-break/16-main-routine-unavailable` · **Status** Built (I40) · **Decided in** [I52](../phases/I52-settings-design.md), [I40](../phases/I40-routine-selection.md) · **Builds it** I38, I40 · **Superseded by** none

Replace the [I52 clock](mockups/guided-break/16-main-routine-unavailable.I52.svg) with a warning triangle and hide ↻ while unavailable. Show the name and reason in amber, for example "Desk stretches needs 3 min 20 s", or "Neck reset has no steps". Start still runs Focus. At Focus complete only Plain Break can start, as the [I36 behavior table](../phases/I36-guided-break-design.md#behavior-table-for-starting-break) sets out. Tapping the line opens the picker.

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
│ ⚠ Desk stretches needs 3 min 20 s › │  amber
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

**ID** `guided-break/17-settings-authoring` · **Status** Superseded by `guided-break/03-settings-routines` (I40) · **Decided in** [I38](../phases/I38-routine-list.md); updated in [I55](../phases/I55-help-about.md) · **Builds it** I38; Help and About I55 · **Superseded by** `guided-break/03-settings-routines` (I40)

The former Settings list before I40 had no None row or checkmarks. A second section with Help and About (I55), each opening its own page inside Settings (screens 28 and 29). Each row shows the routine's name and its steps and total, or "No steps yet", and opens its routine editor (screen 4) with a chevron, the standard control for a row that opens details. A damaged routine shows its name if it can be read, with "Can't be read" in amber; tapping it asks to remove it (screen 22). New Break routine ends the list (screen 19). Screen 3 stays the target that I40 and I55 complete.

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

**ID** `guided-break/18-settings-authoring-empty` · **Status** Superseded by `guided-break/10-settings-empty` (I40) · **Decided in** [I38](../phases/I38-routine-list.md); updated in [I55](../phases/I55-help-about.md) · **Builds it** I38; Help and About I55 · **Superseded by** `guided-break/10-settings-empty` (I40)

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

**ID** `guided-break/19-routine-new` · **Status** Built and updated in [I39](../phases/I39-guided-break-execution.md) · **Decided in** I38, I39 · **Builds it** I38, I39 · **Superseded by** none

The creation sheet opens with Name and Add step visible. Tap Name to bring up the keyboard. Add step opens the step editor and returns the step to the draft. Total and Repeat routine appear below the steps after the first one is added. At accessibility text sizes the sheet title is a wrapping heading below the toolbar. Step lengths sit below their descriptions. The duration sits below Total, the switch sits below its label and hint, and the form scrolls. Save becomes available once the name contains text other than spaces. It adds the routine at the end of the list with its steps and Repeat setting. Cancel discards the draft. See the [original I38 mockup](mockups/guided-break/19-routine-new.I38.svg).

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Cancel    New Break routine    Save │  Save unavailable
├─────────────────────────────────────┤
│ NAME                                │
│ Desk stretches                      │  placeholder
│ STEPS                               │
│ + Add step                          │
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

A damaged routine that remains the saved choice has an aligned checkmark and exposes its selected state to VoiceOver. See the [built Settings row](built-app.md#selected-damaged-routine-in-settings-i40).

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

Screen 4 for a routine with no steps, such as one just created: the Steps section holds only Add step. Edit, Total and Repeat routine stay hidden until the first step is saved. Removing the last step returns to this layout. A routine with no steps can be kept; it cannot run in a Break (I36), which the main screen explains, not Settings.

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

**ID** `guided-break/27-routine-editor-reorder` · **Status** Built (I39) · **Decided in** [I56](../phases/I56-routine-editor.md), [I39](../phases/I39-guided-break-execution.md) · **Builds it** I39 · **Superseded by** none

The switch below Total stays available while editing. This example shows Repeat already on. Entering Edit or moving a step leaves the saved setting unchanged. Removing the last step returns to screen 23.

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
│ Total                  3 min 20 sec │
├─────────────────────────────────────┤
│ Repeat routine               [ On ] │
│ Repeat until the Break ends.        │
├─────────────────────────────────────┤
│ Delete Break routine                │  red
└─────────────────────────────────────┘
```

</details>

![Screen 27 mockup](mockups/guided-break/27-routine-editor-reorder.svg)

### 28. Help

**ID** `guided-break/28-help` · **Status** Built (I53) · **Decided in** [I55](../phases/I55-help-about.md), [I39](../phases/I39-guided-break-execution.md), [I53](../phases/I53-help-example.md) · **Builds it** I55, I39, I53 · **Superseded by** none

Help opens from Settings. The [overview](mockups/guided-break/overview-help.svg) shows the top and bottom of one scrolling page. After Focus and Break, Alerts and Break routines, “Try a one-minute routine” explains how to enter one step manually. Each of its three repetitions includes a wait. The heading and three paragraphs wrap at the chosen text size. I58 covers final Help wording.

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
│ Turn on Repeat routine to run the   │
│ whole routine again until the Break │
│ ends.                               │
│ Try a one-minute routine            │  heading
│ In Settings, tap New Break routine. │
│ Name your routine, then tap Add     │
│ step.                               │
│                                     │
│ Name the step “Look into the        │
│ distance”. Set Duration to 10       │
│ seconds, Repeat to 3, and Wait      │
│ after each to 10 seconds.           │
│                                     │
│ Save the step, then save the        │
│ routine. Each of the three repeats  │
│ includes a 10-second wait, even the │
│ last one. That adds up to one       │
│ minute.                             │
└─────────────────────────────────────┘
```

</details>

![Screen 28 mockup](mockups/guided-break/28-help.svg)

**ID** [guided-break/28-help.I39](mockups/guided-break/28-help.I39.svg) · **Status** Superseded by `guided-break/28-help` (I53). The earlier three-section page ended with Repeat routine.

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

### 30. Clock-change cancellation notice

**ID** `guided-break/30-clock-change` · **Status** Built (I39) · **Decided in** [I39](../phases/I39-guided-break-execution.md) · **Builds it** I39 · **Superseded by** none

When a detected clock change cancels a cycle, return to the idle screen. Replace the usual hint in the Ready card with the reason. Keep the durations, Settings and Start available. The message wraps at the chosen text size and is part of the VoiceOver status group. Starting a new cycle clears it. A clock event while already idle does nothing.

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
│      The device time changed.       │
│    The timer has been cancelled.    │
├─────────────────────────────────────┤
│              [ Start ]              │
└─────────────────────────────────────┘
```

</details>

![Screen 30 mockup](mockups/guided-break/30-clock-change.svg)

### 31. Routine recovery cancellation notice

**ID** `guided-break/31-routine-recovery` · **Status** Built (I39) · **Decided in** [I39](../phases/I39-guided-break-execution.md) · **Builds it** I39 · **Superseded by** none

If an active Guided Break cannot resume because the routine is missing, damaged or unusable, cancel the cycle and return to Ready. Show this reason in place of the generic repair notice. Keep the saved durations and other routines. Let the full message wrap, include it in the VoiceOver status group and clear it on Start. Before Break starts, use the confirmation rules for 06 and 09 instead.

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
│ The Break routine could not be      │
│ restored.                           │
│    The timer has been cancelled.    │
├─────────────────────────────────────┤
│              [ Start ]              │
└─────────────────────────────────────┘
```

</details>

![Screen 31 mockup](mockups/guided-break/31-routine-recovery.svg)

### 32. Missing routine at launch

**ID** `guided-break/32-missing-choice` · **Status** Built (I40) · **Decided in** [I40](../phases/I40-routine-selection.md) · **Builds it** I40 · **Superseded by** none

If the saved choice is missing at launch, select Plain Break and replace the Ready hint with the explanation. Clear it on explicit selection or timer start. A damaged routine with a readable ID stays selected and unavailable.

![Screen 32 mockup](mockups/guided-break/32-missing-choice.svg)

## Duration entry and largest-text timer (I31)

Overview boards: [normal text](mockups/guided-break/overview-durations.svg), [largest text](mockups/guided-break/overview-durations-large.svg). They replace the duration rows drawn on the main, Cycle complete and Focus running screens above.

### 33. Durations on Ready

**ID** `guided-break/33-durations` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

Label, tappable duration and − / + on one line. Tapping the duration opens its minutes wheel; − and + change it by one minute. The duration is tinted teal in both rows, with a chevron. The labels are grey here, because colour marks the running timer.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus      [ 25 min ⌄ ]    [−] [+]  │
│ ─────────────────────────────────── │
│ Break      [  5 min ⌄ ]    [−] [+]  │
│ (clock) Desk stretches · 3 min 20 s›│
└─────────────────────────────────────┘
```

</details>

![Screen 33 mockup](mockups/guided-break/33-durations.svg)

### 34. Durations, wheel open

**ID** `guided-break/34-durations-wheel` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

The open duration is filled, its chevron points up, and the wheel sits under its row with the unit on each value. One wheel is open at a time. Tapping the duration again closes it; so do Start, Settings and the routine picker. The value counts when the wheel stops.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus      [ 25 min ⌃ ]    [−] [+]  │
│               24 min                │
│             > 25 min <              │
│               26 min                │
│ ─────────────────────────────────── │
│ Break      [  5 min ⌄ ]    [−] [+]  │
└─────────────────────────────────────┘
```

</details>

![Screen 34 mockup](mockups/guided-break/34-durations-wheel.svg)

### 35. Cycle complete, durations

**ID** `guided-break/35-durations-complete` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

The same rows as Ready, with both wheels closed. Only a tap on a duration opens a wheel; Restart and Done close it. The next action is Restart, not a duration.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus      [ 25 min ⌄ ]    [−] [+]  │
│ Break      [  5 min ⌄ ]    [−] [+]  │
├─────────────────────────────────────┤
│           Cycle complete            │
│          [Restart] [Done]           │
└─────────────────────────────────────┘
```

</details>

![Screen 35 mockup](mockups/guided-break/35-durations-complete.svg)

### 36. Focus running, locked durations

**ID** `guided-break/36-durations-locked` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

While a timer runs or is paused, the durations are plain text at every text size. The running or paused row keeps its coloured label, tint and side bar.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│┃Focus                        25 min │
│ ─────────────────────────────────── │
│ Break                         5 min │
│ (clock) Desk stretches · 3 min 20 s │
└─────────────────────────────────────┘
```

</details>

![Screen 36 mockup](mockups/guided-break/36-durations-locked.svg)

### 37. Largest text, durations

**ID** `guided-break/37-large-durations` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

At accessibility sizes the label, the duration and − / + stack, always. Drawn with 240 and 120 minutes and scrolled past the header.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Focus                               │
│ [ 240 min ⌄ ]                       │
│ [−] [+]                             │
│ ─────────────────────────────────── │
│ Break                               │
│ [ 120 min ⌄ ]                       │
│ [−] [+]                             │
└─────────────────────────────────────┘
```

</details>

![Screen 37 mockup](mockups/guided-break/37-large-durations.svg)

### 38. Largest text, wheel open

**ID** `guided-break/38-large-wheel` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

The wheel opens below − / +, so opening it never moves them. The app uses the system wheel, whose rows stay small at this text size (user, 2026-12-25); the large duration above shows the value.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break                               │
│ [ 120 min ⌃ ]                       │
│ [−] [+]                             │
│              119 min                │
│            > 120 min <              │
└─────────────────────────────────────┘
```

</details>

![Screen 38 mockup](mockups/guided-break/38-large-wheel.svg)

### 39. Largest text, Focus running

**ID** `guided-break/39-large-focus-running` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

At accessibility sizes a running plain timer shows its countdown right after the buttons. The title, subtitle, status sentence and disabled Start are hidden, and the locked durations and routine follow. Drawn with the longest countdown.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│                          [‖]  [×]   │
├─────────────────────────────────────┤
│               Focus                 │
│              RUNNING                │
│               240:00                │
├─────────────────────────────────────┤
│┃Focus                               │
│┃240 min                             │
│ Break                               │
│ 120 min                             │
└─────────────────────────────────────┘
```

</details>

![Screen 39 mockup](mockups/guided-break/39-large-focus-running.svg)

### 40. Largest text, Break paused

**ID** `guided-break/40-large-break-paused` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

The same layout while paused, here in a plain Break.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│                          [▶]  [×]   │
├─────────────────────────────────────┤
│               Break                 │
│               PAUSED                │
│               04:32                 │
├─────────────────────────────────────┤
│ Focus  25 min                       │
│┃Break  5 min                        │
└─────────────────────────────────────┘
```

</details>

![Screen 40 mockup](mockups/guided-break/40-large-break-paused.svg)

### 41. Largest text, Focus running, scrolled

**ID** `guided-break/41-large-running-scrolled` · **Status** Built (I31) · **Decided in** [I31](../phases/I31-duration-entry.md) · **Builds it** I31 · **Superseded by** none

The end of screen 39. A 50-character routine name wraps in full.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break                               │
│ 120 min                             │
│ Morning stretches for shoulders,    │
│ neck and forearms                   │
│ (clock) 3 min 20 sec ↻              │
└─────────────────────────────────────┘
```

</details>

![Screen 41 mockup](mockups/guided-break/41-large-running-scrolled.svg)

## Sounds and vibration (I69)

Overview boards: [the page](mockups/guided-break/overview-cues.svg), [dark and largest text](mockups/guided-break/overview-cues-access.svg), [Settings with the new row](mockups/guided-break/overview-cues-settings.svg).

### 42. Sounds and vibration

**ID** `guided-break/42-sounds-and-vibration` · **Status** Built (I69) · **Decided in** [I69](../phases/I69-cue-switches.md) · **Builds it** I69; the group for alerts away from the app I68 · **Superseded by** none

Opened from the row above Help in Settings, so only in idle and completed. Each switch works by itself and saves at once. Only the two new-step switches start on. While notifications are off, the sound switch keeps its choice and still works, and an amber line under it says why there is no sound. The note does not promise a silent phone, because the iPhone may add its own vibration to the alert sound. Labels wrap at larger text sizes, and the page scrolls. I68 adds its own group below.

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ ‹       Sounds and vibration        │
├─────────────────────────────────────┤
│ DURING A GUIDED BREAK               │
│ Sound at each new step       [ On ] │
│   Notifications are off, so there   │  amber, only while
│   is no sound. Turn them on in      │  notifications
│   Settings > Notifications >        │  are off
│   FocusTimer.                       │
│ Vibrate at each new step     [ On ] │
│ Vibrate at each repetition   [ Off ]│
│ Vibrate at each wait         [ Off ]│
│ Vibrate when rest begins     [ Off ]│
├─────────────────────────────────────┤
│ These play only while FocusTimer is │
│ open. Your iPhone may add its own   │
│ vibration to the sound.             │
└─────────────────────────────────────┘
```

</details>

![Screen 42 mockup](mockups/guided-break/42-sounds-and-vibration.svg)

## Earlier versions

[Former 03-settings-routines](mockups/guided-break/03-settings-routines.I40.svg) and [former 10-settings-empty](mockups/guided-break/10-settings-empty.I40.svg), without the Sounds and vibration row · Superseded by [03-settings-routines](mockups/guided-break/03-settings-routines.svg) and [10-settings-empty](mockups/guided-break/10-settings-empty.svg) in I69.

[Former 11-picker-while-waiting](mockups/guided-break/11-picker-while-waiting.I40.svg) · Superseded by [11-picker-while-waiting](mockups/guided-break/11-picker-while-waiting.svg) in I62.

[Former 06-large-choice](mockups/guided-break/06-large-choice.I40.svg) · Superseded by [06-large-choice](mockups/guided-break/06-large-choice.svg) in I62.

Designs replaced by a later phase, kept so that older specs and reviews stay readable. Their wireframes are in Git history.

### 1. I36 version

**ID** `guided-break/01-main-routine-chosen.I36` · **Status** Superseded by `guided-break/01-main-routine-chosen` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

The gear and × side by side, and a routine line with the 2:40 example. Walkthrough note: Settings instead of × in idle; hide the routine line in Plain mode. ![Screen 1, I36 version](mockups/guided-break/01-main-routine-chosen.I36.svg)

### 2. I36 version

**ID** `guided-break/02-routine-picker.I36` · **Status** Superseded by `guided-break/02-routine-picker` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

The picker with a Manage routines row and the out-of-scope "Morning mobility". ![Screen 2, I36 version](mockups/guided-break/02-routine-picker.I36.svg)

### 2. I52 version

**ID** `guided-break/02-routine-picker.I52` · **Status** Superseded by guided-break/02-routine-picker (I39) · **Decided in** [I52](../phases/I52-settings-design.md)

![Picker before Repeat routine](mockups/guided-break/02-routine-picker.I52.svg)

### 3. I36 version

**ID** `guided-break/03-settings-routines.I36` · **Status** Superseded by `guided-break/03-settings-routines` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

Settings with only Routines and a dimmed Guidance row. ![Screen 3, I36 version](mockups/guided-break/03-settings-routines.I36.svg)

### 4. I36 version

**ID** `guided-break/04-routine-editor.I36` · **Status** Superseded by `guided-break/04-routine-editor` (I56) · **Decided in** [I36](../phases/I36-guided-break-design.md)

Always-visible drag handles, I36 step lengths, a fits-the-Break line, and Share routine. ![Screen 4, I36 version](mockups/guided-break/04-routine-editor.I36.svg)

### 4. I56 version

**ID** `guided-break/04-routine-editor.I56` · **Status** Built (I56) · **Decided in** [I56](../phases/I56-routine-editor.md)

The I56 mockup shows the editor before Repeat routine.

![Screen 4, I56 version](mockups/guided-break/04-routine-editor.I56.svg)

### 10. I36 version

**ID** `guided-break/10-settings-empty.I36` · **Status** Superseded by `guided-break/10-settings-empty` (I52) · **Decided in** [I36](../phases/I36-guided-break-design.md)

The empty state with an explanation, Add example routine, and New routine. ![Screen 10, I36 version](mockups/guided-break/10-settings-empty.I36.svg)

### 6. I36 version

**ID** `guided-break/06-focus-complete-guided.I36` · **Status** Superseded by `guided-break/06-focus-complete-guided` (I61) · **Decided in** [I36](../phases/I36-guided-break-design.md)

![Screen 6, I36 version](mockups/guided-break/06-focus-complete-guided.I36.svg)

### 6. I40 version

[Guided confirmation with disabled start](mockups/guided-break/06-focus-complete-guided.I40.svg) · **Status** Superseded by [screen 06](#6-focus-complete-guided-break-next) in I62.

### 6. I61 version

**ID** `guided-break/06-focus-complete-guided.I61` · **Status** Agreed (I61) · **Decided in** [I61](../phases/I61-guided-break-design-review.md)

![Focus complete with Repeat off](mockups/guided-break/06-focus-complete-guided.I61.svg)

### 7. I36 version

**ID** `guided-break/07-step-running.I36` · **Status** Superseded by `guided-break/07-step-running` (I61) · **Decided in** [I36](../phases/I36-guided-break-design.md)

![Screen 7, I36 version](mockups/guided-break/07-step-running.I36.svg)

### 7. I61 version

**ID** `guided-break/07-step-running.I61` · **Status** Built (I62) · **Decided in** [I61](../phases/I61-guided-break-design-review.md)

![A step with Repeat off](mockups/guided-break/07-step-running.I61.svg)

### 8. I36 version

**ID** `guided-break/08-rest.I36` · **Status** Superseded by `guided-break/08-rest` (I61) · **Decided in** [I36](../phases/I36-guided-break-design.md)

![Screen 8, I36 version](mockups/guided-break/08-rest.I36.svg)

### 9. I36 version

**ID** `guided-break/09-routine-too-long.I36` · **Status** Superseded by `guided-break/09-routine-too-long` (I61) · **Decided in** [I36](../phases/I36-guided-break-design.md)

![Screen 9, I36 version](mockups/guided-break/09-routine-too-long.I36.svg)

### 11. I36 version

**ID** `guided-break/11-picker-while-waiting.I36` · **Status** Superseded by `guided-break/11-picker-while-waiting` (I61) · **Decided in** [I36](../phases/I36-guided-break-design.md)

![Screen 11, I36 version](mockups/guided-break/11-picker-while-waiting.I36.svg)

### 11. I61 version

**ID** `guided-break/11-picker-while-waiting.I61` · **Status** Superseded by guided-break/11-picker-while-waiting (I39) · **Decided in** [I61](../phases/I61-guided-break-design-review.md)

![Waiting picker before Repeat routine](mockups/guided-break/11-picker-while-waiting.I61.svg)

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

### 27. I56 version

**ID** `guided-break/27-routine-editor-reorder.I56` · **Status** Built (I56) · **Decided in** [I56](../phases/I56-routine-editor.md)

![Reordering before Repeat routine](mockups/guided-break/27-routine-editor-reorder.I56.svg)
