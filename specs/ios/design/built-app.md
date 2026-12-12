# Built app screens

Screenshots of the app as it is today, for comparing with the [mockups](README.md#screen-catalogue). The creation form, editor, reorder, routine recovery and Help captures are from [I39](../phases/I39-guided-break-execution.md), 2026-12-12. The remaining screens show the app after [I60](../phases/I60-translation-ready.md), captured 2026-12-07 and, for Settings, the editors, Help, and About, 2026-12-09 (I60 recaptured Settings and the editors for its new step-time wording) on the iPhone 17 Pro simulator, iOS 26.5, with Focus 25 min and Break 5 min. Status: **Built**.

Each screen was reached by seeding saved data through launch arguments, as the accessibility audit does; the times on running screens are whatever had elapsed at capture. The original captures use 9:41. The I39 captures show simulator time. A screenshot shows only the top of the screen, so at the largest text size the status card and buttons are below the fold.

| Screen | Light | Dark |
| --- | --- | --- |
| **Idle**<br>Ready, durations editable. Start, and Settings (a gear) in the header. | <img src="screens/built/light-idle.jpg" width="200" alt="Idle, light"> | <img src="screens/built/dark-idle.jpg" width="200" alt="Idle, dark"> |
| **Focus running**<br>Teal card and highlighted Focus row; Pause and ×; Start disabled. | <img src="screens/built/light-focus-running.jpg" width="200" alt="Focus running, light"> | <img src="screens/built/dark-focus-running.jpg" width="200" alt="Focus running, dark"> |
| **Focus paused**<br>Lighter teal with a pause symbol and "Paused"; Resume and ×. | <img src="screens/built/light-focus-paused.jpg" width="200" alt="Focus paused, light"> | <img src="screens/built/dark-focus-paused.jpg" width="200" alt="Focus paused, dark"> |
| **Focus complete (waiting for Break)**<br>Amber card with a cup; the duration card fades; Start Break and ×. | <img src="screens/built/light-focus-complete.jpg" width="200" alt="Focus complete (waiting for Break), light"> | <img src="screens/built/dark-focus-complete.jpg" width="200" alt="Focus complete (waiting for Break), dark"> |
| **Break running**<br>Sage card and highlighted Break row; Pause and ×. | <img src="screens/built/light-break-running.jpg" width="200" alt="Break running, light"> | <img src="screens/built/dark-break-running.jpg" width="200" alt="Break running, dark"> |
| **Cycle complete**<br>Green card with a checkmark; Restart and Done; Settings in the header. | <img src="screens/built/light-cycle-complete.jpg" width="200" alt="Cycle complete, light"> | <img src="screens/built/dark-cycle-complete.jpg" width="200" alt="Cycle complete, dark"> |

## Largest text size

The header buttons move above the title and the steppers move under their labels.

| Idle | Focus running |
| --- | --- |
| <img src="screens/built/light-largest-text-idle.jpg" width="200" alt="Idle at the largest text size"> | <img src="screens/built/light-largest-text-focus-running.jpg" width="200" alt="Focus running at the largest text size"> |

## Settings, the routine editor, Help, and About (I38, I56, I55)

Reached by seeding routines through launch arguments, as the accessibility audit does, then tapping through with a temporary UI test; `capture-design-screens.sh` captures only the main screens. The example routine has three steps, the last unnamed. Help and About follow the routines (I55). Choosing a routine arrives with I40.

| Settings | New Break routine | Routine editor, no steps | Routine editor |
| --- | --- | --- | --- |
| <img src="screens/built/light-settings.jpg" width="200" alt="Settings listing Desk stretches with its steps and total, then Help and About"> | <img src="screens/built/light-new-routine.jpg" width="200" alt="New Break routine on entry with Name, Add step, Cancel and disabled Save"> | <img src="screens/built/light-routine-page.jpg" width="200" alt="A routine with no steps: its name, Add step, and Delete Break routine"> | <img src="screens/built/light-routine-editor.jpg" width="200" alt="The routine editor with three steps, Add step, the total, Repeat routine off and Delete Break routine"> |

| Step editor | New step | Settings, dark | Routine editor, dark | Step editor, dark |
| --- | --- | --- | --- | --- |
| <img src="screens/built/light-step-editor.jpg" width="200" alt="Editing a step: name, duration, repeat, wait after each, step length, Duplicate and Delete"> | <img src="screens/built/light-new-step.jpg" width="200" alt="A new step with placeholders, Repeat at Once, and Save unavailable until a duration is set"> | <img src="screens/built/dark-settings.jpg" width="200" alt="Settings in dark appearance"> | <img src="screens/built/dark-routine-editor.jpg" width="200" alt="The routine editor in dark appearance"> | <img src="screens/built/dark-step-editor.jpg" width="200" alt="The step editor in dark appearance"> |

| Help | About | About, dark |
| --- | --- | --- |
| <img src="screens/built/light-help.jpg" width="200" alt="Help with three short sections: Focus and Break, Alerts, Break routines"> | <img src="screens/built/light-about.jpg" width="200" alt="About with the app name, version 1.0 (1), and the data note"> | <img src="screens/built/dark-about.jpg" width="200" alt="About in dark appearance"> |

## Repeat and recovery (I39)

The editor above shows Repeat off. Edit keeps the switch available. The recovery example starts with a paused Break whose saved routine has an unreadable step.

| Screen | Light | Dark |
| --- | --- | --- |
| Reordering with Repeat on | <img src="screens/built/light-routine-reorder.jpg" width="200" alt="Light editor with reorder handles and Repeat on"> | <img src="screens/built/dark-routine-reorder.jpg" width="200" alt="Dark editor with reorder handles and Repeat on"> |
| Routine recovery | <img src="screens/built/light-routine-recovery.jpg" width="200" alt="Light Ready card explaining the routine could not be restored"> | <img src="screens/built/dark-routine-recovery.jpg" width="200" alt="Dark Ready card explaining the routine could not be restored"> |

### Largest text size (I39)

These captures show the scrolled content. The editor places the duration below Total and the switch below its explanation. The full cancellation reason stays visible above Start.

| Repeat routine | Routine recovery |
| --- | --- |
| <img src="screens/built/light-largest-text-routine-editor.jpg" width="200" alt="Repeat routine, its wrapped explanation and the switch underneath"> | <img src="screens/built/light-largest-text-routine-recovery.jpg" width="200" alt="The recovery reason wraps in the Ready card above Start"> |

### New Break routine (I39)

Add step is visible when the form opens. At the largest text size the title wraps below the toolbar and step lengths appear below their descriptions. The last capture shows the stacked Total and Repeat rows after scrolling.

| Dark | Largest text on entry | Largest text after scrolling |
| --- | --- | --- |
| <img src="screens/built/dark-new-routine.jpg" width="200" alt="New Break routine in dark appearance with Add step visible"> | <img src="screens/built/light-largest-text-new-routine.jpg" width="200" alt="The full title, Name field and Add step at the largest text size"> | <img src="screens/built/light-largest-text-new-routine-with-step.jpg" width="200" alt="Total and Repeat routine below the steps at the largest text size"> |

## Not shown

The [clock-change notice](mockups/guided-break/30-clock-change.svg) has unit coverage only. Actual device delivery is deferred to I29.

The alerts-denied hint, the scheduling-failure notice, the correction notice after repaired data, and the notifications themselves. The [mission](../mission.md#current-behavior) describes them.

## Refreshing

Recapture after a phase changes what the app looks like, from the repository root, on a simulator you are not using (it takes about a minute and overwrites these files):

```sh
scripts/capture-design-screens.sh
scripts/capture-design-screens.sh "iPhone 17" 26.5
```

Then update the date and phase above, and check the new images before committing.
