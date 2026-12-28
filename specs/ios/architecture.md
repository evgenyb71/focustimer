# FocusTimer iOS architecture

A guide for an engineer new to the iOS app: what the parts are, how they talk to each other, where data lives, and which rules the code must keep. Read it top to bottom once (about 30 to 40 minutes), then use [Where to change what](#where-to-change-what) as a map. It describes the code as it is; planned work is only pointed to in the [roadmap](roadmap.md).

**In a hurry?** Read these first, in about five minutes: [the app in two paragraphs](#the-app-in-two-paragraphs), the type diagram in [Map of the code](#map-of-the-code), the [phase diagram](#phases), the [screen map](#screens-and-navigation), and [Where to change what](#where-to-change-what). The rest is reference.

Related documents: the [mission](mission.md) is the product's behavior and invariants, [tech-stack.md](tech-stack.md) the stack and a short source map, the [design folder](design/README.md) the screens, and [`AGENTS.md`](../../AGENTS.md) the working agreement. Links to code are relative, so they open the file at the current revision.

## Contents

1. [The app in two paragraphs](#the-app-in-two-paragraphs)
2. [Map of the code](#map-of-the-code)
3. [Launch and composition](#launch-and-composition)
4. [The timer: one state, one owner](#the-timer-one-state-one-owner)
5. [Screens and navigation](#screens-and-navigation)
6. [Data and storage](#data-and-storage)
7. [Notifications and the app lifecycle](#notifications-and-the-app-lifecycle)
8. [Break routines](#break-routines)
9. [Presentation, text, and accessibility](#presentation-text-and-accessibility)
10. [Testing](#testing)
11. [Invariants and the code that keeps them](#invariants-and-the-code-that-keeps-them)
12. [Where to change what](#where-to-change-what)
13. [Keeping this guide current](#keeping-this-guide-current)

## The app in two paragraphs

FocusTimer runs one cycle at a time: a **Focus** countdown, then a **Break** countdown that starts only when the user confirms it. When either ends, iOS delivers a local notification, even if the app is closed. The Focus alert can start Break (its OK action). The Break alert offers Restart and Done without opening the app. Everything is stored on the device in `UserDefaults`. There is no server, account, or analytics.

Since Stage 2, Settings also lets the user design **Break routines**: named lists of short timed steps. The timer remembers the selection at Focus start. The app and the generic Focus alert can both start a guided Break.

The code is small and uses only Apple frameworks: SwiftUI, Foundation, UserNotifications, AudioToolbox for the cue vibration, and a little UIKit for the app delegate. It targets iPhone, portrait, iOS 26.0 and later, with Swift 6 strict concurrency.

## Map of the code

All app code is in [`ios/FocusTimer/FocusTimer/`](../../ios/FocusTimer/FocusTimer/).

| File | What it owns |
| --- | --- |
| [`FocusTimerApp.swift`](../../ios/FocusTimer/FocusTimer/FocusTimerApp.swift) | The `@main` app, the window, the scene-phase hook (`activate()`), and `AppDelegate`: notification categories, the permission request, and routing notification actions to the store |
| [`TimerStore.swift`](../../ios/FocusTimer/FocusTimer/TimerStore.swift) | The single owner of timer state and routines: phases, transitions, deadlines, reconcile, the ticker, notification scheduling, persistence calls, and the typed notice; thin forwarders to the main screen's presentation |
| [`SavedRecords.swift`](../../ios/FocusTimer/FocusTimer/SavedRecords.swift) | The saved records' keys, schema version, migrations, decoding, and saving; per-routine decoding that keeps damaged entries |
| [`KeyValueStore.swift`](../../ios/FocusTimer/FocusTimer/KeyValueStore.swift) | The storage boundary (`data(forKey:)`, `setData(_:forKey:)`), implemented by `UserDefaults` |
| [`Clock.swift`](../../ios/FocusTimer/FocusTimer/Clock.swift) | The time boundary (`now`), implemented by `SystemClock` |
| [`NotificationScheduler.swift`](../../ios/FocusTimer/FocusTimer/NotificationScheduler.swift) | Notification identifiers, categories, actions, and content (`NotificationScheduler`); the scheduling boundary (`NotificationScheduling`) and its system implementation (`SystemNotificationScheduler`) |
| [`TimerPresentation.swift`](../../ios/FocusTimer/FocusTimer/TimerPresentation.swift) | What the main screen shows and VoiceOver reads for a state (I48): titles, messages, the button label, end and active states, notice text, the alerts hint, spoken labels, and the duration formatters |
| [`GuidedBreakView.swift`](../../ios/FocusTimer/FocusTimer/GuidedBreakView.swift) | Step and wait layouts, upcoming step, rest and the brief notifications-off hint. Reuses the main controls and rest card. |
| [`RoutineProgress.swift`](../../ios/FocusTimer/FocusTimer/RoutineProgress.swift) | Run, segment, next step and rest derived from the Break time left |
| [`GuidanceCue.swift`](../../ios/FocusTimer/FocusTimer/GuidanceCue.swift) | What a change of guidance position is (new step, repetition, wait or rest), and `CueChoices`, which decides what plays for it (I41, I69) |
| [`CuePlayer.swift`](../../ios/FocusTimer/FocusTimer/CuePlayer.swift) | Plays the chosen cues while the app is active: the vibration, and the step sound's notification request (I41) |
| [`Routine.swift`](../../ios/FocusTimer/FocusTimer/Routine.swift) | `Routine`, `SavedRoutine` (readable or damaged), `RoutineChoice`, and `BreakOption` (what Break would run) |
| [`RoutineStep.swift`](../../ios/FocusTimer/FocusTimer/RoutineStep.swift) | `RoutineStep`, the one owner of a step's rules: bounds, validity, the Once rule, length, segments, and an unnamed step's title |
| [`ContentView.swift`](../../ios/FocusTimer/FocusTimer/ContentView.swift) | The main screen: header (Pause, Settings or ×), duration rows, status card, primary button, Done, the alerts-off hint, and the Settings sheet with its lock |
| [`DurationRow.swift`](../../ios/FocusTimer/FocusTimer/DurationRow.swift) | One duration on the main screen: the tappable duration, its minutes wheel, and − and +; plain text while locked (I31) |
| [`RoutinePicker.swift`](../../ios/FocusTimer/FocusTimer/RoutinePicker.swift) | Choose-only sheet, selection rows shared with Settings and summary details shared with confirmation |
| [`SettingsView.swift`](../../ios/FocusTimer/FocusTimer/SettingsView.swift) | The Settings sheet: routine list, New Break routine, the routine editor (`RoutinePage`), Sounds and vibration, Help and About rows, and the remove and delete confirmations |
| [`StepEditorView.swift`](../../ios/FocusTimer/FocusTimer/StepEditorView.swift) | The step editor sheet, its form state `StepDraft`, and the minutes-and-seconds `TimeWheel` |
| [`HelpAboutView.swift`](../../ios/FocusTimer/FocusTimer/HelpAboutView.swift) | The Help and About pages |
| [`CueSettingsView.swift`](../../ios/FocusTimer/FocusTimer/CueSettingsView.swift) | The Sounds and vibration page: one switch for each cue (I69) |
| [`Localizable.xcstrings`](../../ios/FocusTimer/FocusTimer/Localizable.xcstrings), [`InfoPlist.xcstrings`](../../ios/FocusTimer/FocusTimer/InfoPlist.xcstrings) | Every text a user sees or hears, by key, with a comment for translators; the app's Home Screen name (I60) |
| [`Palette.swift`](../../ios/FocusTimer/FocusTimer/Palette.swift) | Every colour, as light and dark pairs that meet WCAG AA, and the button fill |

How the main types relate. Arrows read "uses":

```mermaid
flowchart LR
    App[FocusTimerApp] -->|creates, observes| Store[TimerStore.shared]
    Delegate[AppDelegate] -->|notification actions| Store
    Delegate --> NS[NotificationScheduler<br/>categories, content]
    Views[ContentView<br/>SettingsView<br/>RoutinePicker<br/>StepEditorView<br/>CueSettingsView<br/>Help, About] -->|EnvironmentObject:<br/>read state, call methods| Store
    Store --> Records[SavedRecords]
    Records --> KV[(KeyValueStore<br/>UserDefaults)]
    Store --> Clock[Clock<br/>SystemClock]
    Store --> Sched[NotificationScheduling<br/>SystemNotificationScheduler]
    Sched --> NS
    Sched --> UN[(UNUserNotificationCenter)]
    Store -->|builds| Presentation[TimerPresentation<br/>main-screen text]
    Views -->|duration formatters| Presentation
    Store --> Model[Routine, RoutineStep<br/>SavedRoutine, BreakOption]
    Views --> Model
```

Three boundaries are injected through `TimerStore.init`, which is what makes the store testable: `Clock`, `KeyValueStore`, and `NotificationScheduling`. The app uses the real ones; unit tests pass `FakeClock`, `InMemoryStore`, and `RecordingNotificationScheduler` (see [Testing](#testing)).

Code style that matters when reading: 4-space indentation, camelCase values, PascalCase types, no formatter or linter. Comments explain why, often with the phase that decided it (for example "(I38)"); those IDs lead to the phase specs in [`phases/`](phases/).

## Launch and composition

```mermaid
sequenceDiagram
    participant iOS
    participant App as FocusTimerApp
    participant Delegate as AppDelegate
    participant Store as TimerStore.shared
    participant Records as SavedRecords
    participant UN as Notification center
    iOS->>App: launch
    App->>Store: first use of TimerStore.shared
    Store->>Records: load()
    alt saved version 0 to 5 (the usual path)
        Records->>Records: migrate to version 6
        Records-->>Store: loaded: config and state records
        Store->>Records: loadRoutines()
        Store->>Store: normalize, repair, clamp, fall back a missing routine choice
        Store->>Store: cancel if active routine cannot run
        Store->>Store: launch reset of a saved waiting or completed state
    else newer or unreadable version
        Records-->>Store: unsupportedVersion (nothing read or written)
        Store->>Store: defaults, repair notice, no routines
    end
    Store->>Store: reconcileWithCurrentTime()
    Store->>UN: remove obsolete delivered alerts
    Store->>Store: start the ticker (4 times a second), check alert permission
    iOS->>Delegate: didFinishLaunching
    Delegate->>Store: observe system clock adjustments
    Delegate->>UN: set delegate, register categories, request permission
    Delegate->>Store: checkAlertPermission() after the answer
    App->>Store: activate() whenever the scene becomes active
```

- **One store for the whole app.** [`TimerStore.shared`](../../ios/FocusTimer/FocusTimer/TimerStore.swift) is created once, with the Debug-only seconds-per-minute setting. `FocusTimerApp` holds it as a `@StateObject` and injects it with `.environmentObject`. `AppDelegate` reaches the same instance through `TimerStore.shared` for notification actions, which can arrive before or without any view.
- **Main actor.** `TimerStore` and `SavedRecords` are `@MainActor`. Model types (`Routine`, `RoutineStep`, `StepDraft`, and the enums in `Routine.swift`) are `nonisolated`, so tests and helpers use them anywhere. The notification center's completion handler runs on a background queue; only its failure report hops back to the main actor.
- **Activation.** When the scene becomes active, `activate()` reconciles with the clock, removes delivered alerts that no longer match, and rereads the alert permission. Returning from the background is not a launch, so the launch reset does not run then.

## The timer: one state, one owner

### State

[`TimerStore`](../../ios/FocusTimer/FocusTimer/TimerStore.swift) publishes the state that every screen reads:

| Property | Meaning |
| --- | --- |
| `configuration: Configuration` | `durationASeconds` (Focus), `durationBSeconds` (Break), and `breakRoutineID` (nil is Plain Break). Saved as `config`. |
| `state: TimerState` | `phase`, `endTimestamp` (running), `paused` and `remainingSeconds` (paused), `cycleID`, `namedRoutineID`, plus `activeRoutineID` for a guided Break and optional `pausedRounding` for precise resume. Saved as `state`. |
| `displayedRemaining` | Exact time left at the latest update. Both `displayedSeconds` and `guidedProgress` read this sample so the two countdowns agree at boundaries. |
| `notice` | At most one typed `Notice`: repair, scheduling failure, clock change, or routine recovery. Not saved; `TimerPresentation` words it |
| `routines: [SavedRoutine]` | The saved routines, in order. Saved as `routines`. |
| `routineChoiceFellBack` | Launch found the chosen routine gone and fell back to Plain Break (for I40's notice) |
| `alertsDenied` | Alerts are off; not saved, reread on launch and activation |

`state` and `routines` are `private(set)`: views can only read them and must call methods to change them. `configuration` is publicly writable, because the duration rows bind to it directly. What keeps it sane is split between the view and the store, so know which one you rely on:

- **The view** shows the durations as plain text outside idle and completed (`canEditDurations`), and the wheel, − and + offer only whole minutes within `focusRange` and `breakRange`. The store does not refuse a write to `configuration` from other code.
- **The store** normalizes the configuration (whole minutes, clamped to its range) at launch, in `startFocus()`, and in `done()`, which are the points where durations take effect or are kept. Selecting or deleting a choice writes only its ID into the saved configuration.

### Phases

The phase names come from the original Chrome extension: A is Focus, B is Break.

```mermaid
stateDiagram-v2
    [*] --> idle
    idle --> runningA: startFocus()
    runningA --> waitingForAConfirm: deadline passes (reconcile)
    waitingForAConfirm --> runningB: startOrConfirmBreak()<br/>or Focus alert OK
    runningB --> completed: deadline passes (reconcile)
    completed --> runningA: Restart (startFocus)<br/>or Break alert Restart
    completed --> idle: done()<br/>or Break alert Done
    runningA --> idle: cancel()
    waitingForAConfirm --> idle: cancel()
    runningB --> idle: cancel()
    runningA --> runningA: pauseOrResume()
    runningB --> runningB: pauseOrResume()
```

| Phase | Fields set | What the user sees |
| --- | --- | --- |
| `idle` | none | "Ready", Start, Settings |
| `runningA`, `runningB`, running | `endTimestamp`, `cycleID` | The countdown, Pause, × |
| `runningA`, `runningB`, paused | `paused`, `remainingSeconds`, `cycleID` | "Paused", Resume, × |
| `waitingForAConfirm` | `cycleID` | "Focus complete", Start Break, × |
| `completed` | `cycleID` | "Cycle complete", Restart, Done, Settings |

Every transition goes through a `TimerStore` method. All of them except `cancel()` check the current phase first and do nothing in the wrong one, which is why repeated or late actions are harmless. `cancel()` deliberately resets from any phase; the view offers it only outside completed (`canCancel`).

- `startOrConfirmBreak()` is the primary button: it checks `canStart` first. In `waitingForAConfirm` plain and unavailable choices can start a plain countdown. A runnable choice starts the selected routine. Ready and Cycle complete start Focus.
- `startFocus()` runs only from idle or completed. It normalizes and saves the configuration, removes every pending and delivered alert, and starts `runningA` with a new `cycleID`. It also records `namedRoutineID`, the choice at Focus start.
- `startBreak()` runs only from `waitingForAConfirm`. It keeps the cycle's ID and named routine, and removes the delivered Focus alert.
- `pauseOrResume()`: pausing first reconciles, so pausing at or after expiry completes the phase instead. It then stores rounded-up seconds left (at least 1) and cancels that phase's pending alert. For guided Breaks, `pausedRounding` preserves the fractional difference. Resuming subtracts that difference and sets a new deadline from now and schedules the alert again.
- `cancel()` and `done()` share `resetToIdle()`, which clears the state and every pending and delivered alert. `cancel()` has no phase guard. `done()` runs only in `completed`, and also normalizes and saves the configuration.

### Deadlines, not ticks

A running phase is stored as an absolute deadline (`endTimestamp`), never as a count of ticks. That is what makes the timer survive suspension, termination, and relaunch: the answer to "how long is left" is always `deadline − now`.

- **`reconcileWithCurrentTime()`** is the one place time moves the state forward. If the deadline has passed, it calls `handlePhaseCompletion()` (`runningA` → `waitingForAConfirm`, `runningB` → `completed`). If the deadline is further away than the phase is long, which happens after the clock is set back, it caps the deadline at now + the phase length, saves it, and reschedules the alert. It runs at launch, on activation, four times a second from the ticker, before notification actions, and before pausing.
- **The ticker** is a repeating `Timer` that calls only `reconcileWithCurrentTime()`, four times a second (I41) and in the common run loop modes, so it also runs while the user scrolls. The exact time left is published at each check while a timer runs, and not while idle, waiting or paused. Missing ticks costs the countdown nothing, because the deadline decides the time; cues for changes passed in between are skipped on purpose. The store's isolated `deinit` invalidates it, because the run loop would otherwise keep it alive. Tests create the store with `ticksAutomatically: false` and drive time with `FakeClock`.
- **Clock adjustments.** The app delegate registers a main-queue observer for `NSSystemClockDidChange` at launch. The default `clockChangeToleranceSeconds = 0` accepts every event. A positive tolerance compares wall time since the previous sample with `ContinuousClock` elapsed time, including sleep. Calendar and time zone notifications alone do nothing. Outside idle an accepted adjustment cancels the cycle and replaces the status hint with the reason. Without an event, the deadline and cap above still apply.

### Cycle IDs

Each Focus → Break cycle has a `UUID` saved in `state.cycleID`, and every scheduled alert carries it in `userInfo`. Notification actions (`startBreakFromNotification`, `doneFromNotification`, `restartFromNotification`) first check that the action's ID equals the current cycle's, and only then reconcile and act. An action from an earlier cycle, without an ID (alerts scheduled before version 2), after a relaunch reset, or repeated after it already worked changes nothing. Restart also requires `completed`, so it never starts a second Focus.

### What the main screen reads

The main screen's text comes from [`TimerPresentation`](../../ios/FocusTimer/FocusTimer/TimerPresentation.swift) (I48), a value the store builds from the phase, paused flag, time left, notice, alert permission, correction flag, confirmation option and Break length. It owns `statusTitle`, `statusMessage`, `primaryButtonTitle`, `endHeadline`, `endState`, `activeTimer`, `alertsHint`, the Focus complete `confirmationNote` (the correction in place of the detail, otherwise the detail and any notice) and `breakLength`, `BreakSummary` for the picker and routine line, the VoiceOver labels, and the duration formatters; its wording comes from the catalog (see [Presentation, text, and accessibility](#presentation-text-and-accessibility)). `TimerStore.presentation` builds it, and the store's properties of the same names forward to it, so `ContentView` reads them from the store. Add new main-screen text to `TimerPresentation`, not to the store, and test it in `TimerPresentationTests` without a store.

The `can…` properties are `canSelectRoutine`, `canStart`, `canPause`, `canFinish`, `canCancel`, `canEditDurations`, and `canEditRoutines`; the last two are both "idle or completed". The views use all of them to show, hide, or disable controls. The store itself checks `canStart`, `canSelectRoutine`, `canPause`, `canFinish`, and `canEditRoutines` inside its methods, and the start methods check the phase directly. `canCancel` and `canEditDurations` are only view restrictions.

## Screens and navigation

```mermaid
flowchart TD
    Main[Main screen<br/>ContentView] -->|gear, idle or completed| Settings[Settings sheet<br/>SettingsView]
    Main -->|× while a timer runs or waits| Main
    Settings -->|New Break routine| New[New Break routine sheet<br/>NewRoutineView]
    Main -->|routine line or Change| Picker[Break routine picker]
    Settings -->|info button| Editor[Routine editor page<br/>RoutinePage]
    Settings -->|damaged row| Remove[Remove confirmation]
    Settings -->|Help| Help[Help page]
    Settings -->|About| About[About page]
    Editor -->|Add step or a step row| Step[Step editor sheet<br/>StepEditorView]
    New -->|Add step or a step row| Step
    Editor -->|Edit| Reorder[Edit mode: reorder, delete]
    Editor -->|Delete Break routine| Delete[Delete confirmation]
    Step -->|Cancel with changes| Discard[Discard confirmation]
```

- **Main screen** ([`ContentView`](../../ios/FocusTimer/FocusTimer/ContentView.swift)): a scroll view with the header, the duration card (two `DurationRow`s bound to `configuration`, in whole minutes, plain text outside idle and completed), the status card (phase colour, symbol, time, message), the primary button, Done in `completed`, and the alerts-off hint. The header shows Pause or Resume while a timer runs, then Settings in idle and completed, or × in every other phase. `openWheel` holds the one open duration wheel. Only a tap sets it; every phase change, Settings and the routine picker clear it. At accessibility text sizes `showsCountdownFirst` puts the status card of a running or paused plain timer above the durations and hides the title, subtitle, disabled Start and status sentence, except when the sentence is a notice. Entering this layout scrolls to the top, because Start is reached by scrolling there.
- **Settings** ([`SettingsView`](../../ios/FocusTimer/FocusTimer/SettingsView.swift)) is a sheet holding its own `NavigationStack`. Tapping a readable row selects immediately, even if the routine does not fit. Its separate info button pushes `RoutinePage` by the routine's `UUID`; Sounds and vibration, Help and About push by a private `SettingsPage` value. New Break routine and each step's editor are further sheets. Damaged routines can only be removed, never opened.
- **Routine selection.** `TimerStore.selectRoutine` accepts changes in Ready, Cycle complete and Focus complete. The first two show a tappable row for a selected routine. Running and paused Focus show the same row without a chevron. Focus complete replaces the duration panel with a confirmation and Change when alternatives exist. Both entry points use `RoutinePicker`, which disables unavailable options, saves a tap immediately and dismisses on Done or phase change. `TimerPresentation.BreakSummary` shares the reason, run length, repetition and rest wording. A missing choice at launch shows a correction until explicit selection or timer start. A damaged choice with an ID stays unavailable.
- **Saving a choice.** `SavedRecords.saveChoice` updates the routine ID in the last saved configuration, preserving uncommitted duration edits in memory. Deleting the selected routine uses the same path. Schema 5 is unchanged.
- **The Settings lock.** `ContentView` closes the sheet as soon as `canEditRoutines` turns false, for example when a Break alert's Restart starts Focus while Settings is open. Any unsaved text in an editor is dropped with it. `TimerStore` refuses routine changes outside idle and completed as well, so the lock never depends on the view alone.
- **Creating a routine.** The new-routine sheet keeps the name, steps, and Repeat setting in memory. The step editor returns actions to the form that opened it. Cancel drops the routine draft. Save calls `createRoutine`, which validates the entire draft and writes the routines list once.
- **Saving rules for an existing routine.** A routine's name saves when you leave its page (`onDisappear` calls `renameRoutine`, and an empty name keeps the old one). Reordering and deleting steps save at once. A step saves through the step editor's Save, which is available only for a valid step, and also through **Duplicate step**: it first saves the current draft with `updateStep`, then inserts a copy after it with `duplicateStep`, and closes. Unsaved valid edits therefore update both the original and its copy. Cancel asks before discarding a changed step; swiping the sheet down discards without asking.
- **Accessibility identifiers** such as `primaryTimerButton`, `settingsButton`, `newRoutineButton`, `addStepButton`, `stepRow`, `durationField`, `helpRow`, and `aboutRow` exist for the UI tests. Keep them when you change a view.

The design for every screen, with its status (Proposed, Agreed, Built, Superseded), is in [`design/guided-break.md`](design/guided-break.md) and the [catalogue](design/README.md#screen-catalogue). Screenshots of the built app are in [`built-app.md`](design/built-app.md).

## Data and storage

### Records

Everything is JSON in `UserDefaults`, behind the `KeyValueStore` protocol, under five keys owned by [`SavedRecords`](../../ios/FocusTimer/FocusTimer/SavedRecords.swift):

| Key | Content | Written when |
| --- | --- | --- |
| `config` | `TimerStore.Configuration` | Focus starts, Done, a routine choice changes or is cleared, a repair at launch |
| `state` | `TimerStore.TimerState` | Every transition, pause and resume, a capped deadline, a repair or reset at launch |
| `routines` | A JSON array, one object per routine | Every routine or step change |
| `cues` | `CueChoices`, five on/off choices (I69) | A switch on Sounds and vibration changes |
| `schemaVersion` | An integer, currently `6` | After a migration, or on the first save after an unsupported version |

Durations are not saved as they are edited: an edit that is never started is lost on relaunch, by design.

```mermaid
flowchart LR
    UI[Views] -->|call methods| Store[TimerStore]
    Store -->|persistConfiguration<br/>persistState<br/>persistRoutines<br/>saveCues| Records[SavedRecords]
    Records -->|JSON| KV[(UserDefaults:<br/>config, state,<br/>routines, cues,<br/>schemaVersion)]
    KV -->|launch: load, migrate, decode| Records
    Records -->|LoadResult, Record values,<br/>SavedRoutine list| Store
    Store -->|published state| UI
```

### Loading and versions

`SavedRecords.load()` reads `schemaVersion`; a missing key counts as 0. Then:

- **Older version:** it runs the migrations in order, one per version step, and saves the new version. Today's steps are 0 → 1 (version only), 1 → 2 (gives an active cycle a `cycleID`), 2 → 3 (marks the new `completed` phase), 3 → 4 (adds routines and optional choice IDs), 4 → 5 (adds per-routine Repeat and guided Break state), and 5 → 6 (adds the `cues` record). Missing fields mean Repeat off and no guided run. The last two leave the record bytes intact. Each record is then decoded once and returned as `Record.missing`, `.unreadable`, or `.valid`.
- **Newer or unreadable version:** it returns `.unsupportedVersion` and writes nothing. The store starts from defaults with a repair notice. The first save then claims the records: it writes both `config` and `state` and the current version (`claimsVersionOnNextSave`).
- **Routines** are read separately by `loadRoutines()`, entry by entry. An entry that does not decode becomes `SavedRoutine.damaged(id:raw:)`, keeping its JSON, so one bad routine never hides the others, and saving the list writes it back unchanged until the user removes it.

- **Cue choices** stand apart (I69). `loadCues()` reads them whatever the saved version is. A choice that is missing or can't be read takes its default, without a notice. `saveCues(_:)` writes only this record and never claims an unsupported version, so a switch can't save edited durations or timer state, and the timer's first save leaves the choices alone. Saving replaces the whole record, so an older build would drop a field it doesn't know. Don't extend it: give later settings, such as I68's, their own record.

**Changing the saved format** needs the next `schemaVersion`, a migration step appended to `migrations`, and a migration test (`TimerStoreMigrationTests`). The `assert` in `migrate` checks that the number of steps matches the version.

### Repairs and recovery at launch

`TimerStore.init` decides what the loaded data means:

1. The configuration is normalized. A chosen routine that no longer exists falls back to Plain Break (`routineChoiceFellBack`); a damaged one keeps its ID and stays chosen.
2. The state is repaired (`TimerState.repaired`): fields that don't belong to the phase are dropped; a running phase with no deadline becomes idle; a paused phase with no time left counts as expired; any non-idle phase without a cycle ID gets one. A paused time longer than the phase is clamped.
3. Anything that changed, or a record that could not be read, is saved back and shows "Saved timer data was corrected." An unreadable or changed phase also cancels pending alerts.
4. **The launch reset:** a state saved as `waitingForAConfirm` or `completed` becomes idle, with no notice, and every alert is removed. A phase that expired while the app was closed is not reset: the reset looks at the saved phase before reconciling, so such a phase still shows its end screen once.
5. Reconcile, then remove obsolete delivered alerts.

## Notifications and the app lifecycle

[`NotificationScheduler`](../../ios/FocusTimer/FocusTimer/NotificationScheduler.swift) holds the fixed parts:

| Phase | Request identifier | Category | Title | Actions |
| --- | --- | --- | --- | --- |
| Focus (`runningA`) | `focusComplete` | `FOCUS_COMPLETE` | Focus complete | OK (`START_BREAK`, opens the app) |
| Break (`runningB`) | `breakComplete` | `BREAK_COMPLETE` | Cycle complete | Restart (`RESTART`), Done (`DONE`), both in the background |

- **Scheduling.** Starting or resuming a phase schedules one time-interval request at the deadline, replacing any request with the same identifier, with the cycle ID in `userInfo`. A failure other than "alerts not allowed" shows a notice, but only if the same run is still current (same phase, cycle, and deadline, not paused), so a late failure cannot mark a newer phase. The timer goes on either way.
- **While the app is open,** `AppDelegate` presents an arriving alert with sound only (`foregroundPresentation`): no banner, no Notification Center entry, since the screen already shows the end.
- **Actions.** `AppDelegate.userNotificationCenter(_:didReceive:)` reads the cycle ID and calls the matching `…FromNotification` method; a plain tap only opens the app. See [Cycle IDs](#cycle-ids).
- **Delivered alerts that no longer apply are removed:** the Focus alert outside `waitingForAConfirm`, and the Break alert outside `runningB` and `completed`. This runs at launch and on activation, and is keyed on the phase alone, so it also clears alerts from before cycle IDs.
- **Permission.** The app asks at first launch. `checkAlertPermission()` rereads the status at launch, after the prompt's answer, and on activation; a generation counter drops an older read that finishes late. While alerts are off, the main screen shows a hint pointing to Settings. Nothing in the timer waits for permission.

```mermaid
sequenceDiagram
    participant User
    participant UN as Notification center
    participant Delegate as AppDelegate
    participant Store as TimerStore
    Note over Store: runningA, cycle C, deadline D
    UN-->>User: "Focus complete" at D (app closed)
    User->>UN: chooses OK
    UN->>Delegate: didReceive START_BREAK, userInfo cycleID = C
    Delegate->>Store: startBreakFromNotification(cycleID: C)
    Store->>Store: C == state.cycleID? (otherwise stop)
    Store->>Store: reconcile: runningA → waitingForAConfirm
    Store->>Store: same runnable choice and no correction? (otherwise stop)
    Store->>Store: startOrConfirmBreak(): runningB, same cycle, new deadline
    Store->>UN: schedule "Cycle complete", remove delivered Focus alert
```

**Debug short minutes.** In Debug builds, `TimerStore.shared` reads `debugSecondsPerMinute` from `UserDefaults` (set by [`scripts/debug-minute.sh`](../../scripts/debug-minute.sh)), so a configured minute runs for fewer seconds. It scales both `Configuration.runLength(of:secondsPerMinute:)` and cumulative segment boundaries. Saved durations and fit checks stay in configured time. Finish or cancel before changing speed. Release builds compile it out.

## Break routines

The model is in [`Routine.swift`](../../ios/FocusTimer/FocusTimer/Routine.swift) and [`RoutineStep.swift`](../../ios/FocusTimer/FocusTimer/RoutineStep.swift). The rules come from the I37 design ([spec](phases/I37-step-timing-design.md)).

- **`RoutineStep`** is the authority on a step's rules, and the only place that validates them: an optional name up to 200 characters, a duration of 1 s to 60 min, a repeat count of 1 to 100, and a wait after each repetition of 0 s to 60 min. `problem` names the first broken rule, and `isValid` is `problem == nil`. **The Once rule:** at repeat 1 the effective wait is 0, even if the record holds a leftover wait. `segments` turns a valid step into timed parts (the whole step, or each repetition and its wait), and `lengthSeconds` adds them up: repeat × (duration + wait). `title` is the name, or for an unnamed step its timing, for example "10 × 5 s, wait 2 s".
- **`Routine`** has an `id`, a `name` (1 to 50 characters after trimming, checked by `validatedName`), ordered `steps` and a `repeats` flag. Its `totalSeconds` and `segments` come only from its steps; nothing about time is saved. `unavailability(inBreakOf:)` says why it cannot run: no steps, an invalid step, or longer than the Break.
- **`SavedRoutine`** is `.readable(Routine)` or `.damaged(id:raw:)`, as described under [Loading and versions](#loading-and-versions).
- **`RoutineChoice`** is `.plain` or `.routine(UUID)`; it's saved as the optional `breakRoutineID`.
- **`BreakOption`** combines the choice, the routines, and the Break length into `.plain`, `.guided(Routine)`, or `.unavailable(routineID:reason:)`. `startGuidedBreak()` requires a guided option. Focus alert OK requires `namedChoiceCanStart` and no fallback correction.
- **Editing saved routines** goes through `TimerStore`: `createRoutine`, `renameRoutine`, `setRepeats`, and `deleteRoutine(at:)`, then `addStep`, `updateStep`, `duplicateStep`, `moveSteps`, and `deleteSteps`. The step methods share one private helper, `changeRoutine(id:_:)`, which refuses changes outside idle and completed and for a missing or damaged routine, and saves only when something changed. Invalid steps are refused, with names trimmed first. Deleting the last step turns Repeat off, in a saved routine and in the new-routine draft alike. Deleting the chosen routine returns the choice to Plain Break.
- **The step editor's form state** is `StepDraft` in [`StepEditorView.swift`](../../ios/FocusTimer/FocusTimer/StepEditorView.swift). It adds only what a form needs: a duration not set yet (shown as a "0 s" placeholder), whether anything changed, and the line explaining why Save is unavailable. Validation stays in `RoutineStep`. Three editor details repeat the 60-minute limit and must follow any change to the bounds: `TimeWheel` offers 0 to 60 minutes and 0 to 59 seconds, with only 0 seconds at 60 minutes; `StepDraft.seconds(minutes:seconds:)` clamps to 60 minutes; and the messages in `StepDraft.message` name the limits ("Duration must be 1 s to 60 min.").
- **Guided execution ([I39](phases/I39-guided-break-execution.md)).** After explicit confirmation, `startGuidedBreak()` records the chosen ID in `activeRoutineID`. The running Break uses that routine even if the selection changes or needs repair. A missing, damaged, empty, invalid or overlong active routine cancels the cycle on restore. Its notice takes precedence over generic repair. Settings locks routine edits throughout the cycle.
- **Timing.** `Routine.progress` divides elapsed time by the duration of one run, then locates the segment within that run. It includes the final wait. Repeat off gives rest after one run. Repeat on previews another step only if it starts before the deadline. Debug scales cumulative boundaries in sixtieths of a second. The Break deadline cuts off the last segment. No routine copy, separate position or step deadline is saved.
- **Guidance.** [I62](phases/I62-guided-break.md) uses `TimerPresentation.GuidedStep` for the instruction, repetition or wait, and preview. `FocusTimerApp` applies the idle timer override on initial display and when its value changes. Only an active scene showing an unpaused guided segment keeps the screen awake. The brief alerts-off hint belongs to the guided view across step and rest transitions. Scheduling failures still reach the store but have no separate guided message.
- **Entry points.** I40 connects selection and confirmation. I62 connects guided starts and on-screen guidance. [I41](phases/I41-in-app-cues.md) adds cues in the open app. I42 covers speech.
- **Cues (I41, I69).** `TimerStore.guidedPosition` is the current run, step and segment, or nil while paused or outside a Guided Break. `FocusTimerApp` passes changes and the store's `cueChoices` to `CuePlayer`. `GuidanceCue` names the change after where guidance arrives (new step, later repetition, wait or rest), and `CueChoices` decides whether it vibrates and, for a new step, sounds (I69). A cue that is off still moves the position on. It plays only while the scene is active and never changes the timer. On activation the store catches up first, then the player takes the position without a cue. The step sound is a text-free notification with its own identifier, because iOS plays the default alert sound only for notifications. On delivery, `AppDelegate` compares its position with `guidedPositionNow`, read from the deadline at that moment, and silences one that is no longer current.

## Presentation, text, and accessibility

- **Colours** come only from [`Palette`](../../ios/FocusTimer/FocusTimer/Palette.swift): light and dark pairs, checked for WCAG AA contrast by `PaletteContrastTests` against every background they are drawn on. Focus is teal, Break sage, Focus complete amber, Cycle complete green. Buttons use `Palette.buttonFill(_:)`.
- **Dynamic Type:** text scales to the largest accessibility size. The main screen moves its header buttons above the title and each duration with its − and + under the label, and Change below long names, at accessibility sizes, and shows a running plain timer's countdown first, and the step editor moves the Repeat count under its label. The [visual language](design/visual-language.md) lists the components and rules.
- **VoiceOver:** the status card and duration rows have composed labels (`activeTimerAccessibilityLabel`, `durationAccessibilityValue`), and editor rows combine their parts into one element.
- **Text (I60): none is written in code.** Every text a user sees or hears is an entry in [`Localizable.xcstrings`](../../ios/FocusTimer/FocusTimer/Localizable.xcstrings), keyed by area (for example `timer.status.ready` or `step.timingRepeatWait`), with its English value and a comment for translators. Xcode generates a Swift name for each entry (`STRING_CATALOG_GENERATE_SYMBOLS`, on by default), so code uses `Text(.timerStatusReady)` or `String(localized: .timerStatusReady)`; entries with placeholders become functions such as `.settingsStepCount(4)`, and a mistyped key fails to build. Counts use the catalog's plural forms; sentences are single entries with placeholders, never joined from pieces. User-written routine and step names are shown as typed. The Home Screen name is in [`InfoPlist.xcstrings`](../../ios/FocusTimer/FocusTimer/InfoPlist.xcstrings).
- **Durations** come from Apple's formatters, which follow the user's language: `TimerPresentation.countdownText` ("12:30"), `minutesText` ("25 min"), and `spokenDuration` ("12 minutes, 30 seconds"), and `RoutineStep.shortDuration` ("45 sec", "1 min 10 sec"). Translating the app means adding languages to the two catalogs; no code changes. To check a change, launch with `-NSDoubleLocalizedStrings YES` (every catalog text appears twice) or the right-to-left arguments `-AppleTextDirection YES -NSForceRightToLeftWritingDirection YES`.

## Testing

Two test targets, both in synchronized folders, so a new file needs no project edit. They run the app differently:

- **Unit tests** are loaded into the app process (`TEST_HOST` and `BUNDLE_LOADER` point at FocusTimer.app), so they can use `@testable import FocusTimer` and create stores directly.
- **UI tests** run in a separate runner process (`TEST_TARGET_NAME` = FocusTimer) and drive the app from outside through `XCUIApplication`. They cannot touch app objects, which is why they seed state through launch arguments.

| Target | Framework | Runs with |
| --- | --- | --- |
| [`FocusTimerTests`](../../ios/FocusTimer/FocusTimerTests/) | Swift Testing (`import Testing`) | `scripts/test.sh`, or Cmd+U on the FocusTimer scheme |
| [`FocusTimerUITests`](../../ios/FocusTimer/FocusTimerUITests/) | XCTest UI tests | `scripts/test.sh --ui` (flows only) or `--allui` (flows plus the accessibility audits), in the "FocusTimer UI Tests" scheme |

**Unit tests** have one suite per file, named after the area: for example `TimerPresentationTests` (main-screen text without a store), `TimerStoreTransitionTests`, `TimerStoreRecoveryTests`, `TimerStoreMigrationTests`, `TimerStoreNotificationRestartTests`, `TimerStoreRoutineEditingTests`, `TimerStoreStepEditingTests`, `RoutineStepTests`, `StepDraftTests`, and `PaletteContrastTests`. They build a store with the doubles from [`TestDoubles.swift`](../../ios/FocusTimer/FocusTimerTests/TestDoubles.swift):

- `FakeClock`: a settable `now`, with `advance(by:)`.
- `InMemoryStore`: a dictionary standing in for `UserDefaults`, which also records the keys written (`writtenKeys`), so tests can prove that nothing was saved.
- `RecordingNotificationScheduler`: records every schedule, cancel, and removal, and can simulate failures and permission states.

The usual pattern is `TimerStore(clock:store:notifications:ticksAutomatically: false)`, then act, `clock.advance(by:)`, `reconcileWithCurrentTime()`, and check `state`, the saved records, and the recorded notifications. Relaunch is simulated by creating a second store on the same `InMemoryStore`.

**UI tests** never add test code to the app. They reach a screen by seeding saved data through launch arguments: `-config`, `-state`, `-schemaVersion`, `-routines`, and `-cues`, each JSON written as a property-list data literal. Launch arguments form `UserDefaults`' argument domain, which overrides the stored values for that launch only. Every launch states its routines explicitly, so data an earlier test saved cannot leak in.

- [`SettingsFlowTests`](../../ios/FocusTimer/FocusTimerUITests/SettingsFlowTests.swift) cover routine selection, independent editing, both picker paths, exact and overlong routines, plain and unavailable confirmation, creating, renaming, and deleting routines; setting durations with the wheel and buttons, and that no wheel opens by itself during a cycle (I31); removing a damaged one; the step editor; the 60-minute wheel, Repeat across relaunch, a damaged active routine, the one-minute Help example and About; the cue switches across relaunch, and each switch against its saved key (I69).
- [`AccessibilityAuditTests`](../../ios/FocusTimer/FocusTimerUITests/AccessibilityAuditTests.swift) run Apple's accessibility audit on every screen at the default and the largest text size, scrolling in parts where content runs below the fold. They check that each screen's key elements were brought into view, and allow a few known issues, each with its reason in the test and each approved by the user in I63: I28's subtitle contrast reading, Dynamic Type reports on some editor and Settings rows (I56, I55, the damaged routine row) and the two Repeat labels at default size (I39), I56's "Once" text report, the picker's "Plain Break, countdown only" while it is a half-height sheet (checked from the sheet's position), navigation-bar buttons, disabled buttons, which WCAG exempts, and, approved in I69, Dynamic Type reports on the Sounds and vibration row and page, whose growth `testSoundsAndVibrationTextGrows` measures. A report on a named element that is not wholly on screen (hidden by its scroll area, outside the window, or partly under a navigation bar) is skipped and logged as `AUDIT off-screen`, and in sheets audited in parts the list is settled after each swipe so no row or section header straddles the bar, where the audit reports text without naming it (I63). `TEST_RUNNER_AUDIT_SCREENS=name,…` audits only the named screens (an unknown name fails the run) and `TEST_RUNNER_AUDIT_SCREENSHOTS=1` keeps a screenshot of every part, for investigating; `scripts/test.sh` sets neither. Since I30 each screen runs on its own launch in its own activity, so one screen that fails to load or closes part way is recorded and the rest still run; sheets audited in several parts relaunch for each part, because swiping back to the top would close them. Each failing report carries a screenshot (and the element tree when the audit names no element), and the log ends each size with an `AUDIT-SUMMARY` line listing the screens reached, and apart from them any screen that stopped or left a required element unseen. The [I30 spec](phases/I30-reliable-audits.md#results) holds the baseline. `AccessibilityLayoutTests.swift` extends the same class with the I62 long-next-step layout test (I63) and the I31 largest-text tests of the countdown and the wheel, so they run with the audits in `--allui`.

Since I55, `--ui` runs only the flows (about two minutes) and `--allui` adds both audits, run in accessibility phases and before each release. Build, test, and verification rules are in [`AGENTS.md`](../../AGENTS.md#build-and-verification).

## Invariants and the code that keeps them

The [mission](mission.md) states the product rules. This table shows where each is enforced.

| Invariant | Enforced by |
| --- | --- |
| One authoritative timer state | `TimerStore` is the only owner; `state` and `routines` are `private(set)`; one shared instance; notification actions go through it |
| Break never starts by itself | `handlePhaseCompletion()` stops at `waitingForAConfirm`; `beginBreak(activeRoutineID:)` requires that phase after explicit confirmation |
| A reported clock change cancels any non-idle cycle | `systemClockDidChange()` uses `resetToIdle()`, clearing pending and delivered alerts and invalidating the cycle ID even after reconciliation |
| A guided Break keeps one deadline | `guidedProgress` derives the position from remaining time and the locked routine. Recovery validates `activeRoutineID` independently of the current choice |
| Deadline-based recovery | `endTimestamp` or `remainingSeconds` is saved on every change; `reconcileWithCurrentTime()` derives everything from the clock; `displayedSeconds` is bounded before its `Int` conversion |
| A stale or repeated action changes nothing | Phase guards in every transition except `cancel()`, which is idempotent; the cycle-ID check before reconciling in the `…FromNotification` methods; Restart requires `completed` |
| The timer never shows more than the phase length | The clock-jump cap in `reconcileWithCurrentTime()`; `clampingPausedTime` at launch |
| Durations are whole minutes in range | `Configuration.normalized` at launch, in `startFocus()`, and in `done()`; `DurationRow`'s wheel, − and + offer whole minutes within `focusRange` and `breakRange`, and are absent outside idle and completed (a view restriction only) |
| Local persistence only | `KeyValueStore` backed by `UserDefaults`; no networking code |
| Saved data survives upgrades | `SavedRecords.migrations` and `schemaVersion`; `unsupportedVersion` leaves newer data untouched until the first save |
| Damaged data never crashes or spreads | `Record.unreadable` and repairs with a notice; `SavedRoutine.damaged` keeps a bad routine's JSON and isolates it |
| A routine never changes during its cycle | `canEditRoutines` guards every routine and step method; `ContentView` closes Settings when it turns false |
| A step is saved only within the I37 bounds | `RoutineStep.problem`; `TimerStore.savable` refuses invalid steps; the editor disables Save and Duplicate for an invalid draft |
| Alerts match the timer | Cancel on pause, cancel, done, and new cycles; `removeObsoleteDeliveredCompletions()`; the failure notice checks the run is current |

## Where to change what

| Task | Start here | Also |
| --- | --- | --- |
| Change a transition or add a phase rule | `TimerStore` methods and `reconcileWithCurrentTime()` | `TimerState.repaired`; the transition, recovery, and notification test suites; the mission |
| Add or change a saved field | `Configuration`, `TimerState`, or `Routine` (Codable) | Next `schemaVersion`, a step in `SavedRecords.migrations`, `TimerStoreMigrationTests`; a manual check per `AGENTS.md` |
| Change an alert's text or actions | `NotificationScheduler.content(for:cycleID:)` and `configureCategories()` | `AppDelegate` routing; `TimerStoreNotification…Tests` |
| Change or add any text | The entry in `Localizable.xcstrings` (key, English value, comment); code refers to it by its generated name | Never write user-visible text in Swift; the design folder for screens; tests that check English |
| Change main-screen layout or text | `ContentView`, `DurationRow`; `TimerPresentation` for its wording | `TimerPresentationTests`; a forwarding property on `TimerStore` if the view needs it; the design folder |
| Add a Settings page | `SettingsView` (a new `SettingsPage` case or a `navigationDestination`) | A design review first; `SettingsFlowTests` and the audit's `Screen` list |
| Change a step rule or bound | `RoutineStep` (the validation authority) | The editor's copies of the limits: `TimeWheel`'s ranges, `StepDraft.seconds(minutes:seconds:)`, and the texts in `StepDraft.message`; `RoutineStepTests`, `StepDraftTests`, and the boundary UI test (`testSixtyMinutesKeepsTheSecondsWheelAtZero`); the I37 decisions |
| Edit routines from new UI | Call the `TimerStore` routine and step methods | Never mutate `routines` elsewhere; respect `canEditRoutines` |
| Add a colour | `Palette` | `PaletteContrastTests` for every background it appears on |
| Seed a screen in a UI test | `AccessibilityAuditTests.seed(_:)` or `SettingsFlowTests.launch(routines:)` | Always pass `-routines` explicitly |
| Check timing by hand quickly | `scripts/debug-minute.sh 10`, then relaunch | Debug builds only |

## Keeping this guide current

A phase that changes the architecture, such as a new type or file, a new saved record or schema version, a new screen or navigation path, a new boundary, or a changed invariant, updates this guide in its Record step, together with the mission and tech stack. Keep names in step with the code; a later reader trusts this page.
