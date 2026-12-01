# Guided Break screens

Status: **agreed** in [I36](../phases/I36-guided-break-design.md) review round 1, 2026-12-01. **Not built.** Wording, layout, and controls are refined by the phases that build each screen (see the [catalogue](README.md#screen-catalogue)); the decisions behind these screens are in the I36 spec.

The example throughout: Focus 45 min, Break 15 min, and the routine "Desk stretches" with four steps taking 2 min 40 s (the shoulder repetitions at 3 s, an illustration only), which leaves 12 min 20 s of rest.

Overview boards: [choosing a routine](mockups/guided-break/overview-choose.svg), [managing routines](mockups/guided-break/overview-manage.svg), [following a routine](mockups/guided-break/overview-follow.svg).

## Flow

1. **Set up, once.** Settings (gear in the header) → Routines → New routine, or Add example routine. Name it, add steps, see the total.
2. **Choose.** On the main screen, the Break row shows the chosen routine ("Desk stretches · 2 min 40 s") or "Plain Break". Tapping it opens a picker: Plain Break, each routine with its length, and Manage routines.
3. **Focus.** Unchanged: Start, the countdown, Pause and Cancel.
4. **Confirm Break.** "Focus complete" names what comes next ("Next: Desk stretches, 2 min 40 s, then rest") with Change. One button starts it: "Start Guided Break" or "Start Break". The Focus alert's OK does the same.
5. **Follow.** The guidance screen shows the step, repetition, side, the step's time, the Break's time left, and Back, Pause, and Skip. The screen stays awake.
6. **Rest.** When the routine ends, the Break keeps counting: "Rest, routine done", 12:20 left.
7. **Finish.** Unchanged: "Cycle complete" with Restart and Done. Restart runs the same choice again.

## Screens

Each screen fixes only what it must offer. The mockup shows intent in the light theme. The collapsed text wireframe is the same screen in plain text, for diffs and quick reading.

### 1. Main screen, idle, routine chosen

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

A sheet from the routine line, also from Change on "Focus complete".

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Break routine                  Done │
├─────────────────────────────────────┤
│ ○ Plain Break                       │
│   Countdown only                    │
│ ● Desk stretches        2 min 40 s  │
│   4 steps · 12 min 20 s rest        │
│ ○ Morning mobility        18 min    │  dimmed
│   Needs 18 min; Break is 15 min     │
├─────────────────────────────────────┤
│ Manage routines                   › │
└─────────────────────────────────────┘
```

</details>

![Screen 2 mockup](mockups/guided-break/02-routine-picker.svg)

### 3. Settings: routines, and the empty state

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐   ┌─────────────────────────────────────┐
│ Settings                       Done │   │ Settings                       Done │
├─────────────────────────────────────┤   ├─────────────────────────────────────┤
│ ROUTINES                            │   │ ROUTINES                            │
│ Desk stretches   4 steps · 2:40   › │   │ No routines yet. A routine guides   │
│ Morning mobility 9 steps · 18:00  › │   │ your Break with your own steps.     │
│ + New routine                       │   │ [ Add example routine ]             │
├─────────────────────────────────────┤   │ [ New routine ]                     │
│ GUIDANCE                 (I41, I42) │   ├─────────────────────────────────────┤
│ Sounds, vibration, speech         › │   │ GUIDANCE                 (I41, I42) │
└─────────────────────────────────────┘   └─────────────────────────────────────┘
```

</details>

![Screen 3 mockup](mockups/guided-break/03-settings-routines.svg)

### 4. Routine editor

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
│ Share routine             (I51)     │
│ Delete routine                      │
└─────────────────────────────────────┘
```

</details>

![Screen 4 mockup](mockups/guided-break/04-routine-editor.svg)

### 5. Step editor

The fields illustrate the four capabilities; I37 decides the real ones.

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

<details><summary>Text wireframe</summary>

```text
┌─────────────────────────────────────┐
│ Guided Break                [⏸] [×] │
├─────────────────────────────────────┤
│ STEP 1 OF 4          13:58 left     │
│ Stretch your neck, move it back to  │
│ the max                             │
│                                     │
│        Repetition 3 of 10 · Hold    │
│                0:03                 │
│        ▓▓▓▓▓▓░░░░░░░░░░░░           │
├─────────────────────────────────────┤
│ NEXT  Shoulders up · 10 × 3 s       │
├─────────────────────────────────────┤
│  [ ◀ Back ]              [ Skip ▶ ] │
└─────────────────────────────────────┘
```

</details>

![Screen 7 mockup](mockups/guided-break/07-step-running.svg)

### 8. Rest after the routine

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
