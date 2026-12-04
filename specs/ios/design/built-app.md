# Built app screens

Screenshots of the app as it is today, for comparing with the [mockups](README.md#screen-catalogue). They show the app after [I38](../phases/I38-routine-list.md), captured 2026-12-04 on the iPhone 17 Pro simulator, iOS 26.5, with Focus 25 min and Break 5 min. Status: **Built**.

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

## Settings (I38)

Reached by seeding two routines and an unreadable entry into the simulator's saved data, then tapping through; `capture-design-screens.sh` captures only the main screens. Choosing a routine, Help, and About arrive with I40 and I55.

| Settings | Routine page | New Break routine | Settings, dark |
| --- | --- | --- | --- |
| <img src="screens/built/light-settings.jpg" width="200" alt="Settings with two routines and one that can't be read"> | <img src="screens/built/light-routine-page.jpg" width="200" alt="A routine's page with its name and Delete Break routine"> | <img src="screens/built/light-new-routine.jpg" width="200" alt="New Break routine with Cancel and Save"> | <img src="screens/built/dark-settings.jpg" width="200" alt="Settings in dark appearance"> |

## Not shown

The alerts-denied hint, the scheduling-failure notice, the correction notice after repaired data, and the notifications themselves. The [mission](../mission.md#current-behavior) describes them.

## Refreshing

Recapture after a phase changes what the app looks like, from the repository root, on a simulator you are not using (it takes about a minute and overwrites these files):

```sh
scripts/capture-design-screens.sh
scripts/capture-design-screens.sh "iPhone 17" 26.5
```

Then update the date and phase above, and check the new images before committing.
