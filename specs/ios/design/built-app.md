# Built app screens

Screenshots of the app as it is today, for comparing with the [mockups](README.md#screen-catalogue). They show the app after [I60](../phases/I60-translation-ready.md), captured 2026-12-07 and, for Settings, the editors, Help, and About, 2026-12-09 (I60 recaptured Settings and the editors for its new step-time wording) on the iPhone 17 Pro simulator, iOS 26.5, with Focus 25 min and Break 5 min. Status: **Built**.

Each screen was reached by seeding saved data through launch arguments, as the accessibility audit does; the times on running screens are whatever had elapsed at capture. The status bar is fixed at 9:41. A screenshot shows only the top of the screen, so at the largest text size the status card and buttons are below the fold.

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
| <img src="screens/built/light-settings.jpg" width="200" alt="Settings listing Desk stretches with its steps and total, then Help and About"> | <img src="screens/built/light-new-routine.jpg" width="200" alt="New Break routine with Cancel and Save"> | <img src="screens/built/light-routine-page.jpg" width="200" alt="A routine with no steps: its name, Add step, and Delete Break routine"> | <img src="screens/built/light-routine-editor.jpg" width="200" alt="The routine editor with three steps, Add step, the total, and Delete Break routine"> |

| Step editor | New step | Settings, dark | Routine editor, dark | Step editor, dark |
| --- | --- | --- | --- | --- |
| <img src="screens/built/light-step-editor.jpg" width="200" alt="Editing a step: name, duration, repeat, wait after each, step length, Duplicate and Delete"> | <img src="screens/built/light-new-step.jpg" width="200" alt="A new step with placeholders, Repeat at Once, and Save unavailable until a duration is set"> | <img src="screens/built/dark-settings.jpg" width="200" alt="Settings in dark appearance"> | <img src="screens/built/dark-routine-editor.jpg" width="200" alt="The routine editor in dark appearance"> | <img src="screens/built/dark-step-editor.jpg" width="200" alt="The step editor in dark appearance"> |

| Help | About | About, dark |
| --- | --- | --- |
| <img src="screens/built/light-help.jpg" width="200" alt="Help with three short sections: Focus and Break, Alerts, Break routines"> | <img src="screens/built/light-about.jpg" width="200" alt="About with the app name, version 1.0 (1), and the data note"> | <img src="screens/built/dark-about.jpg" width="200" alt="About in dark appearance"> |

## Not shown

The alerts-denied hint, the scheduling-failure notice, the correction notice after repaired data, and the notifications themselves. The [mission](../mission.md#current-behavior) describes them.

## Refreshing

Recapture after a phase changes what the app looks like, from the repository root, on a simulator you are not using (it takes about a minute and overwrites these files):

```sh
scripts/capture-design-screens.sh
scripts/capture-design-screens.sh "iPhone 17" 26.5
```

Then update the date and phase above, and check the new images before committing.
