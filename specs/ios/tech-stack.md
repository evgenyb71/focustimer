# iOS tech stack

Build and test commands are in [AGENTS.md](../../AGENTS.md#build-and-verification).

| Area | Choice |
| --- | --- |
| Platform | Native iPhone only, portrait, minimum iOS 26.0 |
| Toolchain | Swift 6 language mode; Xcode 26.5 or later |
| UI | SwiftUI `ContentView`, native SF Symbols, asset catalog |
| State | `@MainActor TimerStore: ObservableObject`; `TimerStore.shared` is the app's single instance |
| Persistence | Codable JSON in UserDefaults keys `config`, `state`, and `routines`, plus a JSON-encoded integer `schemaVersion` (current version 4) |
| Timing | Foundation `Date` deadlines; one-second `Timer` for display and reconciliation |
| Notifications | UserNotifications local requests, categories, and actions; UIKit app delegate bridge |
| Lifecycle | SwiftUI `scenePhase` activation and launch reconciliation |
| Dependencies | Apple frameworks only |
| Testing | `FocusTimerTests` target (Swift Testing, hosted by the app), scheme FocusTimer; `FocusTimerUITests` target (XCTest UI tests: the accessibility audit), scheme FocusTimer UI Tests |

## Source map

Under `ios/FocusTimer/`:

- `FocusTimer.xcodeproj`: scheme `FocusTimer`, bundle `com.ebochkarev.FocusTimer`, automatic signing for physical devices. Simulator builds need no signing.
- `FocusTimer/TimerStore.swift`: configuration, transitions, repair, the launch reset, countdown, and deadline reconciliation.
- `FocusTimer/SavedRecords.swift`: the saved keys, schema version and migrations, loading each record once as missing, unreadable, or valid, and saving, including claiming an unsupported version on the first save. The `routines` record is read entry by entry.
- `FocusTimer/RoutineStep.swift`: a Guided Break step and every rule about it (I37): fields, bounds, the Once rule, length, timed segments, and the text of an unnamed step. `FocusTimer/Routine.swift`: routines, their total and whether they fit a Break, saved entries that may be damaged, the routine choice, and what the choice gives when Break starts. Nothing on screen uses them yet.
- `FocusTimer/Clock.swift`, `KeyValueStore.swift`: the injected time and storage boundaries.
- `FocusTimer/NotificationScheduler.swift`: identifiers, categories, alert content, and authorization; the injected `NotificationScheduling` boundary and `SystemNotificationScheduler`.
- `FocusTimer/FocusTimerApp.swift`: entry point, scene lifecycle, notification response delegation.
- `FocusTimer/SettingsView.swift`: the Settings sheet (I38): the routine list, the new-routine page, Help and About (I55), and the routine editor (I56: rename, steps with Edit to reorder and delete, Add step, the total, delete), with the remove confirmation for damaged entries. Every change goes through `TimerStore`.
- `FocusTimer/StepEditorView.swift`: the step editor (I56), a sheet with Cancel and Save, and `StepDraft`, the form's state: a duration or wait not set yet, whether anything changed, and the line explaining why Save is unavailable. The step rules stay in `RoutineStep`.
- `FocusTimer/HelpAboutView.swift`: Help and About (I55), pages pushed inside Settings. About's version text comes from the bundle's version and build.
- `FocusTimer/ContentView.swift`: durations, status, and controls, with the end-state presentation driven by `TimerStore.endState` and the running or paused presentation by `TimerStore.activeTimer`; phase symbols live in the view. `FocusTimer/Palette.swift`: every colour with its light and dark value, and the contrast maths that `PaletteContrastTests` uses. Dynamic colours resolve on SwiftUI's background render thread too, so their provider must stay nonisolated. `Assets.xcassets`: accent colour, and the app icon in light, dark, and tinted PNGs.
- `FocusTimerUITests/AccessibilityAuditTests.swift`: Apple's accessibility audit on idle, Focus running, paused, waiting for Break, Cycle complete, and the Settings screens (list, empty, routine page, new routine), at the default and largest text size. `SettingsFlowTests.swift`: creating, renaming, and deleting a routine, and removing a damaged one, through the app. Each screen is reached by seeding `config`, `state`, and `schemaVersion` through launch arguments for that launch; the app has no test code.
- `FocusTimerTests/`: one `*Tests.swift` file per suite; `TestDoubles.swift` has the fake clock, in-memory store, recording notification scheduler, and test arguments shared across suites.

`scripts/test.sh` runs the unit tests and checks the executed count; `scripts/test.sh --ui` runs the UI tests the same way. `scripts/make-app-icon.swift` redraws the three icon PNGs with CoreGraphics (`swift scripts/make-app-icon.swift`); it is not part of the build. `scripts/make-design-mockups.py` draws the SVG mockups in [specs/ios/design/](design/README.md) (`python3 scripts/make-design-mockups.py`, standard library only); it is not part of the build either. `scripts/capture-design-screens.sh` builds the app and captures the screenshots in the same folder on a simulator. `scripts/debug-minute.sh` sets the Debug-only short minute on a simulator, or sets it back to 60 with `off`.

## Design notes

Things the code does not make obvious:

- `TimerStore` is the single owner of transitions. Time, storage, and notifications go through three small injected boundaries, so tests use doubles for all of them. Keep these small; do not add a framework. The app delegate's category setup and authorization request remain static.
- `SavedRecords` owns saved data; `TimerStore` decides what loaded data means and when to save. `schemaVersion` is read before decoding; a missing key means version 0. Migrations run step by step (`SavedRecords.migrations`). A step can change no records and only raise the version, which makes older builds leave newer data alone.
- Guided Break time comes only from `RoutineStep.segments`; totals and the fits-the-Break check add segments. At repeat 1 a saved wait is kept but never counted. The fit uses the configured Break length, not the Debug short minute (I39 decides how short minutes apply to steps).
- The routine choice is `Configuration.breakRoutineID` and the choice a cycle's Focus alert named is `TimerState.namedRoutineID`, kept through completed; nil is Plain Break in both and is left out when saving, so plain records save as they did before version 4. Launch turns a choice of a routine that no longer exists into Plain Break, saved as a repair with the repair notice, and sets `routineChoiceFellBack`. A routine entry that cannot be decoded stays as its raw JSON (`SavedRoutine.damaged`), keeps its ID if readable, and is written back unchanged by `saveRoutines`; the `routines` record is never rewritten at launch, and the first save after an unsupported version leaves it alone. A running Guided Break keeps no copy of its routine.
- Routine and step changes (`createRoutine`, `renameRoutine`, `deleteRoutine(at:)`, and from I56 `addStep`, `updateStep`, `duplicateStep`, `moveSteps`, `deleteSteps`) live in `TimerStore`, which refuses them outside idle and completed (`canEditRoutines`) and saves the whole `routines` record each time. Names go through `Routine.validatedName` (trimmed, 1 to 50 characters). Deleting the routine the configuration names returns the choice to Plain Break. The header shows Settings when `canEditRoutines` is true and × otherwise; the sheet closes when `canEditRoutines` turns false, and the routine page saves its name on disappearing, which `TimerStore` refuses once a cycle has started, so a half-typed name is dropped. Step changes go through one helper that applies them to a readable routine, refuses invalid steps (names trimmed first), and writes only when something changed; an open step editor is closed with Settings and its draft discarded.
- Settings rows use the palette on cards and section headers in `Palette.secondaryText`: the system grey failed the contrast audit on cream. Destructive text uses `Palette.destructive`. The audit allows Dynamic Type issues on navigation-bar buttons (iOS offers the Large Content Viewer there) and the disabled Save's contrast while the new routine has no name; each part of the largest-text audit scrolls to its place from the top, because the audit itself can move the scroll view.
- Known simulator console noise: on iOS 27 a navigation bar or sheet makes Core Animation print "cannot add handler to 0 from 0 - dropping", and the keyboard prints renderer, missing-haptics-file, and prediction-constraint messages. None comes from FocusTimer. They are hidden with local Xcode console filters; the strings, senders, and setup are in [I38's results](phases/I38-routine-list.md#results), and removing them at the source is the later research phase I57.
- `cycleID` is created on Focus start and kept through completed; it is removed on Cancel, Done, and a launch reset, and a new Focus replaces it.
- The launch reset goes by the saved phase, before reconciling. A saved waiting or completed state becomes idle, while a running phase that expired while closed reconciles to its end screen. That screen is saved, so the next launch resets it.
- Notification IDs `focusComplete` and `breakComplete` identify alerts for removal, not cycles. The cycle is in `userInfo["cycleID"]`.
- The delegate presents a foreground alert with `NotificationScheduler.foregroundPresentation`, the sound only. iOS asks only while the app is in the foreground, so background delivery needs no state check.
- Two categories are registered together, because setting categories replaces the whole set: `FOCUS_COMPLETE` with OK, which opens the app, and `BREAK_COMPLETE` with Restart and Done, which run in the background. `NotificationScheduler.content(for:cycleID:)` builds both alerts, so tests check the content without the notification center. The delegate routes each action to a cycle-checked `TimerStore` method, which checks the cycle before reconciling so that a rejected action cannot reconcile a newer cycle.
- `TimerStore` takes `secondsPerMinute`, 60 unless a Debug build reads `debugSecondsPerMinute` from the app's defaults at launch; values outside 1–60 mean 60. `Configuration.runLength(of:secondsPerMinute:)` turns minutes into the run length for starting a phase, the deadline cap, and the paused clamp. Configuration and saved values stay in whole minutes, and Release builds contain neither the setting nor its key.
- The deadline cap uses the current configuration. If an unreadable `config` was replaced with defaults while a longer phase ran, that phase shortens to the default length.
- The store's one-second ticker only reconciles. It is on by default and stops when the store is released (`isolated deinit`, because the run loop keeps a scheduled timer). Unit tests pass `ticksAutomatically: false`, except those about the ticker.
- Cancel and Done share `resetToIdle()`; Done first checks for completed and saves the durations.
- iOS can suspend the process, so no background timer is assumed. Persisted deadlines reconcile on return, and notification delivery does not update suspended in-memory state.
- Permission status comes from `NotificationScheduling.authorizationStatus()`, read without blocking at launch, after the launch prompt, and on activation, applying only the latest read; only `denied` shows the hint, and it is not saved. `scheduleCompletion` submits the add inline, so later removals reach the center after it, and takes an `onFailure` handler that runs on the main actor; `notificationsNotAllowed` is not reported. `TimerStore` shows the notice only if the phase, cycle, and deadline are still the ones scheduled and alerts are not known to be denied. Removal and category-setup failures are not surfaced.
