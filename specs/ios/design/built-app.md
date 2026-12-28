# Built app screens

Screenshots of the app as it is today, for comparing with the [mockups](README.md#screen-catalogue). The guided confirmation, waiting picker and guidance screens are from [I62](../phases/I62-guided-break.md), 2026-12-16, on iPhone 17e, iOS 26.5. The other Settings, Focus complete and selection captures are from [I40](../phases/I40-routine-selection.md), 2026-12-14, on iPhone 17e, iOS 26.5. Help was captured for [I53](../phases/I53-help-example.md) on 2026-12-17 on iPhone 17e, iOS 26.5. The creation form, editor, reorder and routine recovery captures are from [I39](../phases/I39-guided-break-execution.md), 2026-12-12. The remaining screens show the app after [I60](../phases/I60-translation-ready.md), captured 2026-12-07 and 2026-12-09 on the iPhone 17 Pro simulator, iOS 26.5, with Focus 25 min and Break 5 min. Every screen that shows the duration rows was recaptured for [I31](../phases/I31-duration-entry.md) on 2026-12-25 on iPhone 17 Pro, iOS 26.5. Settings (light, dark, and with a selected damaged routine) and Sounds and vibration were captured for [I69](../phases/I69-cue-switches.md) on 2026-12-28 on iPhone 17 Pro, iOS 26.5. Status: **Built**.

Each screen was reached by seeding saved data through launch arguments, as the accessibility audit does; the times on running screens are whatever had elapsed at capture. The original captures use 9:41. The I39 and I40 captures show simulator time. A screenshot shows only the top of the screen, so at the largest text size the status card and buttons of Ready and Cycle complete are below the fold.

| Screen | Light | Dark |
| --- | --- | --- |
| **Idle**<br>Ready, durations editable. Start, and Settings (a gear) in the header. | <img src="screens/built/light-idle.jpg" width="200" alt="Idle, light"> | <img src="screens/built/dark-idle.jpg" width="200" alt="Idle, dark"> |
| **Focus running**<br>Teal card and highlighted Focus row; Pause and ×; Start disabled. | <img src="screens/built/light-focus-running.jpg" width="200" alt="Focus running, light"> | <img src="screens/built/dark-focus-running.jpg" width="200" alt="Focus running, dark"> |
| **Focus paused**<br>Lighter teal with a pause symbol and "Paused"; Resume and ×. | <img src="screens/built/light-focus-paused.jpg" width="200" alt="Focus paused, light"> | <img src="screens/built/dark-focus-paused.jpg" width="200" alt="Focus paused, dark"> |
| **Focus complete (waiting for Break)**<br>Amber card with a cup; the confirmation replaces the duration card; Start Break and ×. | <img src="screens/built/light-focus-complete.jpg" width="200" alt="Focus complete (waiting for Break), light"> | <img src="screens/built/dark-focus-complete.jpg" width="200" alt="Focus complete (waiting for Break), dark"> |
| **Break running**<br>Sage card and highlighted Break row; Pause and ×. | <img src="screens/built/light-break-running.jpg" width="200" alt="Break running, light"> | <img src="screens/built/dark-break-running.jpg" width="200" alt="Break running, dark"> |
| **Cycle complete**<br>Green card with a checkmark; Restart and Done; Settings in the header. | <img src="screens/built/light-cycle-complete.jpg" width="200" alt="Cycle complete, light"> | <img src="screens/built/dark-cycle-complete.jpg" width="200" alt="Cycle complete, dark"> |

## Duration wheel (I31)

Tapping a duration opens its minutes wheel under the row.

<img src="screens/built/light-duration-wheel.jpg" width="200" alt="Ready with the Focus wheel open">

## Routine selection and confirmation (I40 and I62)

These captures use a 50-character name, a 3-minute Break and routines lasting 2:00, 3:00 and 3:01. The picker keeps the reason for a disabled choice readable. I62 enables Start Guided Break when one run fits. The last group shows the largest text size after scrolling.

| Ready | Picker from Ready | Paused Focus | Cycle complete |
| --- | --- | --- | --- |
| <img src="screens/built/light-selected.jpg" width="200" alt="Ready"> | <img src="screens/built/light-selected-picker.jpg" width="200" alt="Picker from Ready"> | <img src="screens/built/light-locked.jpg" width="200" alt="Paused Focus"> | <img src="screens/built/light-selected-complete.jpg" width="200" alt="Cycle complete"> |

| Guided choice | Change after Focus | Guided choice, dark | Change, dark |
| --- | --- | --- | --- |
| <img src="screens/built/light-guided.jpg" width="200" alt="Guided choice"> | <img src="screens/built/light-guided-picker.jpg" width="200" alt="Change after Focus"> | <img src="screens/built/dark-guided.jpg" width="200" alt="Guided choice, dark"> | <img src="screens/built/dark-guided-picker.jpg" width="200" alt="Change, dark"> |

| Routine exceeds Break | Correction on Ready | Correction after Focus |
| --- | --- | --- |
| <img src="screens/built/light-unavailable.jpg" width="200" alt="Routine exceeds Break"> | <img src="screens/built/light-corrected.jpg" width="200" alt="Correction on Ready"> | <img src="screens/built/light-corrected-confirmation.jpg" width="200" alt="Correction after Focus"> |

| Routine row | Confirmation | Scrolled to the action |
| --- | --- | --- |
| <img src="screens/built/large-selected-middle.jpg" width="200" alt="Routine row"> | <img src="screens/built/large-guided-middle.jpg" width="200" alt="Confirmation"> | <img src="screens/built/large-guided-bottom.jpg" width="200" alt="Scrolled to the action"> |

## Guided Break (I62)

Pause freezes both countdowns. The wait follows its repetition. Rest uses the time left after the last step when Repeat is off.

| Step (light) | Wait (light) | Paused (light) | Rest (light) |
| --- | --- | --- | --- |
| <img src="screens/built/light-guidance-step.jpg" width="200" alt="Step (light)"> | <img src="screens/built/light-guidance-wait.jpg" width="200" alt="Wait (light)"> | <img src="screens/built/light-guidance-paused.jpg" width="200" alt="Paused (light)"> | <img src="screens/built/light-guidance-rest.jpg" width="200" alt="Rest (light)"> |

| Step (dark) | Wait (dark) | Paused (dark) | Rest (dark) |
| --- | --- | --- | --- |
| <img src="screens/built/dark-guidance-step.jpg" width="200" alt="Step (dark)"> | <img src="screens/built/dark-guidance-wait.jpg" width="200" alt="Wait (dark)"> | <img src="screens/built/dark-guidance-paused.jpg" width="200" alt="Paused (dark)"> | <img src="screens/built/dark-guidance-rest.jpg" width="200" alt="Rest (dark)"> |

The first pair shows the transition to a 200-character step. The next two pairs show the instruction area before and after scrolling at standard and largest text sizes.

| Short step | Long step |
| --- | --- |
| <img src="screens/built/guidance-short.jpg" width="200" alt="Short step"> | <img src="screens/built/guidance-long.jpg" width="200" alt="Long step"> |

| Standard | Standard, scrolled | Largest | Largest, scrolled |
| --- | --- | --- | --- |
| <img src="screens/built/guidance-standard.jpg" width="200" alt="Standard"> | <img src="screens/built/guidance-standardBottom.jpg" width="200" alt="Standard, scrolled"> | <img src="screens/built/guidance-large.jpg" width="200" alt="Largest"> | <img src="screens/built/guidance-largeBottom.jpg" width="200" alt="Largest, scrolled"> |

## Largest text size

The header buttons move above the title, and each duration and its − / + move under the label. A running or paused plain timer shows its countdown first (I31).

| Idle | Wheel open | Focus running |
| --- | --- | --- |
| <img src="screens/built/light-largest-text-idle.jpg" width="200" alt="Idle at the largest text size"> | <img src="screens/built/light-largest-text-duration-wheel.jpg" width="200" alt="The Focus wheel open at the largest text size"> | <img src="screens/built/light-largest-text-focus-running.jpg" width="200" alt="Focus running at the largest text size"> |

## Settings, the routine editor, Help, and About (I38, I56, I55)

Reached by seeding routines through launch arguments, as the accessibility audit does, then tapping through with a temporary UI test; `capture-design-screens.sh` captures only the main screens. The example routine has three steps, the last unnamed. Help and About follow the routines (I55). Tap the row to select or ⓘ to edit.

| Settings | New Break routine | Routine editor, no steps | Routine editor |
| --- | --- | --- | --- |
| <img src="screens/built/light-settings.jpg" width="200" alt="Settings with separate checkmarks and edit controls"> | <img src="screens/built/light-new-routine.jpg" width="200" alt="New Break routine on entry with Name, Add step, Cancel and disabled Save"> | <img src="screens/built/light-routine-page.jpg" width="200" alt="A routine with no steps: its name, Add step, and Delete Break routine"> | <img src="screens/built/light-routine-editor.jpg" width="200" alt="The routine editor with three steps, Add step, the total, Repeat routine off and Delete Break routine"> |

| Step editor | New step | Settings, dark | Routine editor, dark | Step editor, dark |
| --- | --- | --- | --- | --- |
| <img src="screens/built/light-step-editor.jpg" width="200" alt="Editing a step: name, duration, repeat, wait after each, step length, Duplicate and Delete"> | <img src="screens/built/light-new-step.jpg" width="200" alt="A new step with placeholders, Repeat at Once, and Save unavailable until a duration is set"> | <img src="screens/built/dark-settings.jpg" width="200" alt="Settings in dark appearance"> | <img src="screens/built/dark-routine-editor.jpg" width="200" alt="The routine editor in dark appearance"> | <img src="screens/built/dark-step-editor.jpg" width="200" alt="The step editor in dark appearance"> |

| Help | About | About, dark |
| --- | --- | --- |
| <img src="screens/built/light-help.jpg" width="200" alt="Help on entry with the one-minute example below Break routines"> | <img src="screens/built/light-about.jpg" width="200" alt="About with the app name, version 1.0 (1), and the data note"> | <img src="screens/built/dark-about.jpg" width="200" alt="About in dark appearance"> |

### Sounds and vibration (I69)

Opened from the row above Help. These are the switches as they start.

| Light | Dark | Largest text |
| --- | --- | --- |
| <img src="screens/built/light-cues.jpg" width="200" alt="Sounds and vibration with the two new-step switches on and the other three off"> | <img src="screens/built/dark-cues.jpg" width="200" alt="Sounds and vibration in dark appearance"> | <img src="screens/built/light-largest-text-cues.jpg" width="200" alt="The switch labels wrap at the largest text size"> |

### One-minute example in Help (I53)

The example follows Break routines on the same page. At the largest text size, scroll to read the three paragraphs through the last wait.

| Default after scrolling | Largest text, heading | Step settings | Final wait | End of Help |
| --- | --- | --- | --- | --- |
| <img src="screens/built/light-help-scrolled.jpg" width="175" alt="Full one-minute example"> | <img src="screens/built/light-largest-text-help-start.jpg" width="175" alt="Try a one-minute routine below Break routines"> | <img src="screens/built/light-largest-text-help-step.jpg" width="175" alt="Step name, duration and repeat count"> | <img src="screens/built/light-largest-text-help-wait.jpg" width="175" alt="Wait after each and save instructions"> | <img src="screens/built/light-largest-text-help-end.jpg" width="175" alt="The third wait counts toward the one-minute total"> |


### Selected damaged routine in Settings (I40)

The saved choice keeps its checkmark when the routine cannot be read. Its name lines up with the other rows. Tapping it opens the removal confirmation.

<img src="screens/built/light-settings-selected-damaged.jpg" width="240" alt="Settings with a selected damaged routine. Morning stretch has a checkmark and a warning that it cannot be opened.">

## Repeat and recovery (I39)

The editor above shows Repeat off. Edit keeps the switch available. The recovery example starts with a paused Break whose saved routine has an unreadable step.

| Screen | Light | Dark |
| --- | --- | --- |
| Reordering with Repeat on | <img src="screens/built/light-routine-reorder.jpg" width="200" alt="Light editor with reorder handles and Repeat on"> | <img src="screens/built/dark-routine-reorder.jpg" width="200" alt="Dark editor with reorder handles and Repeat on"> |
| Routine recovery | <img src="screens/built/light-routine-recovery.jpg" width="200" alt="Light Ready card explaining the routine could not be restored"> | <img src="screens/built/dark-routine-recovery.jpg" width="200" alt="Dark Ready card explaining the routine could not be restored"> |

## Largest text size (I39)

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

The alerts-denied hint, the line on Sounds and vibration while notifications are off, the scheduling-failure notice, the correction notice after repaired data, and the notifications themselves. The [mission](../mission.md#current-behavior) describes them.

## Refreshing

Recapture after a phase changes what the app looks like, from the repository root, on a simulator you are not using (it takes about a minute and overwrites these files):

```sh
scripts/capture-design-screens.sh
scripts/capture-design-screens.sh "iPhone 17" 26.5
```

For I40, use the launch seeds in [AccessibilityAuditTests](../../../ios/FocusTimer/FocusTimerUITests/AccessibilityAuditTests.swift) with a temporary screenshot test. Open the sheet from Ready or Change and scroll the largest text views to the routine and the action. Capture dark appearance on the simulator.

For I53, attach screenshots before each Help audit in a temporary UI test copy, at both text sizes. Export the attachments and retain the example through the final sentence.

Then update the date and phase above, and check the new images before committing.
