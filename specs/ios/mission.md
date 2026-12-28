# iOS mission

## Purpose and boundaries

A small, reliable offline iPhone timer for Focus followed by an explicitly confirmed Break. Remaining time stays correct across suspension and relaunch using persisted deadlines and local notifications. The app stays usable when notifications are denied; sound and delivery timing are subject to system settings.

The [architecture guide](architecture.md) explains how the code implements this. Native SwiftUI, iPhone-only portrait, iOS 26 minimum. No accounts, analytics, cloud sync, network backend, shared cross-platform code, or Chrome changes. Version 1 is for personal use (user, 2026-12-17). App Store delivery is a later possibility, revisited after daily use.

Focus stays a plain timer, and Break can optionally guide the user through their own exercises. Routine authoring, selection, confirmation, on-screen guidance, and cues in the open app with their switches are built. For version 1, cues on a locked iPhone and in another app, routine duplication and reordering, and a backup of the routines are planned; spoken guidance comes after version 1. The [roadmap](roadmap.md#version-1) lists the order. See [Guided Break](#guided-break-intent-and-decisions).

## Current behavior

- **Durations:** defaults are Focus 25 and Break 5 minutes, used only when no saved durations can be read. Whole minutes: Focus 1–240, Break 1–120. Tapping a duration opens a minutes wheel under it, and − and + change it by one minute. Only a tap opens a wheel, one at a time. Saved and started durations are rounded and clamped to the same ranges. They can be edited only in idle and completed, and persist when Focus starts or on Done.
- **Flow:** `idle → runningA → waitingForAConfirm → runningB → completed`. Pause is a flag on either running phase. Break never starts automatically. From completed, Done returns to idle and Restart begins a new cycle with the durations shown; repeating either changes nothing. Cancel (×) returns to idle from every other phase and keeps the configuration; it is not offered in completed.
- **Saved data:** configuration and timer state are saved locally with a schema version. Running phases save absolute deadlines; paused phases save remaining seconds. Older versions migrate at launch and keep their data, apart from the relaunch reset below. Invalid saved state is repaired with a correction notice. An unreadable record is replaced with defaults or idle, with the same notice, and the other record is kept. A newer or unreadable version loads defaults and is replaced on the first save. The cue choices stand apart: they are read and saved whatever the version is, and changing one saves nothing else (I69).
- **Relaunch:** a running phase and a paused phase are restored. A phase whose deadline passed while the app was closed shows its end screen once. A saved waiting or completed state resets to idle at launch with no notice, keeping the saved durations and removing alerts; edits not yet started are lost. A launch cannot tell the user's close from iOS ending the app. Returning from the background is not a launch.
- **Time:** the app checks the time four times a second in the foreground, and the countdown shows whole seconds. Launch and activation reconcile expired deadlines. Pausing at or after expiry completes the phase. A system clock adjustment reported by iOS cancels any non-idle cycle, including paused and end screens, clears its alerts and explains the cancellation on Ready. Calendar and time zone changes alone do nothing. After an unreported backward jump, the timer caps the remaining time at the full phase length without a notice. An unreported forward jump past the deadline completes the phase on the next reconcile and never skips Break confirmation. A saved paused time longer than the phase is clamped at launch with the notice.
- **Notifications:** completion alerts use the default sound. When a phase ends while the app is open, only the sound plays: no banner and no Notification Center entry, since the screen already shows the end. Each Focus → Break cycle has a saved cycle ID that alerts carry. The Focus alert's OK opens the app and starts Break only for the matching cycle with an unchanged runnable choice and no fallback correction; a stale, missing, or repeated action changes nothing, and that includes an action after a relaunch reset. OK appears only when the alert is expanded. A plain tap on the alert opens the app without starting Break. If Focus ended while the app was closed, it opens "Focus complete" and waits for Start Break; if the app was already waiting for Break when it closed, the launch resets to idle. The Break alert offers Restart and Done, which act as the in-app buttons do, without opening the app, only for the matching completed cycle; a stale, missing, or repeated action, or one after a relaunch reset, changes nothing, and Restart never starts more than one Focus. When the app is closed, iOS launches it in the background for them, and the relaunch rules apply first. Alert titles match the in-app headlines, "Focus complete" and "Cycle complete". Pending requests are removed on pause and cancel. Permission is requested at launch. While alerts are denied, a one-line hint under the controls points to Settings; it is rechecked when the prompt is answered and on each activation. Outside guided steps, waits and rest, if iOS rejects an alert request for another reason, the status line says the alert could not be scheduled until the next transition or the phase ends; a failure for a run that has already ended is ignored. Neither blocks the timer. Delivered alerts are removed once they no longer match the timer: starting Break removes the Focus alert, and Cancel, Done, or a new Focus removes all. Launch and activation keep the Focus alert only while waiting for Break, and the Break alert only while Break runs or the cycle is completed.
- **Settings and routines (I38, I56, I55, I53):** in idle and completed the header offers Settings (a gear) instead of ×; × appears only while a timer runs or waits for Break. Settings lists the user's Break routines, each with its step count and total, or "No steps yet". New Break routine lets the user name a routine (up to 50 characters) and add steps in the same form. Save keeps the name, steps, and Repeat setting together. Cancel discards the draft. A routine's page is its editor: it renames the routine (saved on going back), lists its steps with their timing and length, shows the total (never checked against the Break), and deletes the routine after confirming. Add step opens a step form with a name or description, a duration and a wait set on minutes-and-seconds wheels, and a repeat count from Once; Save is available only for a step within the I37 bounds, and a line explains why not. A step can be edited, duplicated (the copy goes right after it), reordered and deleted through Edit, or deleted by swiping, without a confirmation. Cancel asks before discarding a changed step; swiping its sheet down discards without asking. A routine may have no steps, and a routine whose saved data can't be read is listed as "Can't be read" and can only be removed. Routines are saved locally and survive relaunch. A second section holds Help, a short page on the Focus → Break cycle, alerts, and designing routines, including a one-minute example to enter manually, and About, with the app's name, version, and a note that data stays on the iPhone (I55; final versions in I58). Settings closes when a cycle starts while it is open, and routine changes are refused outside idle and completed. Repeat routine appears below Total whenever steps exist. It defaults to off, saves immediately when editing an existing routine, and turns off when the last step is deleted. Selecting a row changes the saved choice immediately. The info button edits independently. Creating a routine preserves the choice.
- **Routine selection and confirmation (I40):** Ready and Cycle complete show a selected routine under Break. Tap it or use Change at Focus complete to select without editing. Both pickers disable unavailable choices and show the reason. Focus locks selection until it ends. A missing choice at launch returns to Plain Break with an explanation. At Focus complete the duration controls disappear. None offers Start Break and an unavailable choice offers Start Plain Break without replacing the selection. For a fitting routine, Start Guided Break begins the first step. To start a countdown instead, use Change and select None.
- **Guidance (I62).** The current step or wait and Break time count down together. Pause freezes both. Repeat starts the next run while time remains. With Repeat off, spare time becomes rest. Only unpaused guided steps and waits keep the foreground screen awake. Guidance and rest share a three-second notifications-off hint and omit the scheduling failure message.
- **Cues in the open app (I41).** Each new step, repetition and wait, and the start of rest, can vibrate once, always in the same way. A new step can also play the default alert sound if notifications are allowed. Sounds and vibration in Settings has a switch for each of the five; only the two for a new step start on (I69). Starting, Resume, relaunch and returning to the app give no cue, missed changes are not replayed, and the end of the Break has only its alert. Cues and their switches never affect the timer. The vibration is not yet verified on an iPhone.
- **Text:** English only, every text from the String Catalogs, so translations need no code changes (I60). Step times read in short words ("45 sec", "1 min 10 sec") and spoken times as Apple formats them ("12 minutes, 30 seconds").
- **UI:** warm card-based design with native symbols and accessibility labels for pause and cancel. Light and dark themes share one palette that meets WCAG AA contrast in both. Text scales to the largest accessibility size: the header buttons move above the title, and each duration and its − and + sit under the label. There, a running or paused plain timer shows its countdown first, without the title, subtitle, status sentence and disabled Start; a problem notice still shows. While a timer runs or is paused, the durations are plain text. A running Focus is teal and a running Break is sage: the status card shows the phase name, a symbol, "Running", and the time in that colour, and the matching duration row is highlighted. Paused keeps the colour, lighter, with a pause symbol and "Paused". VoiceOver reads the card as the phase, running or paused, and the time left; the idle card reads "No timer running", and the duration rows read their minutes. Focus end is amber with a cup, "Focus complete", and Start Break. Break end is green with a checkmark, "Cycle complete", Restart, and Done. The app icon shows two overlapping timer rings, teal Focus behind sage Break, with light, dark, and tinted versions.

Not yet verified: behavior on a physical device, and the deferred suspension checks from [I02](phases/I02-exercise-lifecycle-notifications.md).

## Guided Break: intent and decisions

Stage 2 adds an optional guided routine inside Break. Focus stays a plain timer. This section records the user's intent and decisions, starting on 2026-11-23, including parts not built yet. [I62](phases/I62-guided-break.md) completed on-screen guidance. The current behavior and invariants in this document stay in force until a verified phase changes them.

The Guided Break work started with product design in [I36](phases/I36-guided-break-design.md), whose agreed direction is below; its screens are in the [design folder](design/guided-break.md). Detailed decisions belong to the phase that needs them.

### Request

After a Focus session, the user can follow a sequence of activities they define themselves, such as 45 minutes of studying followed by a 15-minute Break with stretches and rest. Each activity has user-written text and timing expressed as a total duration, repetitions, a duration per repetition, or a supported combination. The app guides the user through the sequence.

Whether this is configured in Settings, on the main screen, or through another flow is a design question. Plan broad phases first, then agree each phase's settings and behavior before building it.

The user's example items, spelling corrected:

- "Stretch your neck, move it back to the max. Hold for 5 secs, do it 10 times"
- "Stretch your shoulders, move them up, repeat 10 times"
- "Move your left hand down, hold for 5 secs, repeat 10 times"
- "Relax for 30 secs"
- and so on

### Terms

- **Step:** one activity, such as a stretch or a rest, with a name the user writes.
- **Routine:** a named, ordered list of steps.
- **Repetition:** one of several equal, timed parts of a step. **Wait after each:** a timed wait after every repetition, the last one included. (I36 used "hold" for a repetition's time; I37 calls it the step's duration.)
- **Guided Break:** a Break that follows a routine. **Plain Break:** today's Break.
- **Timer pause:** the user's Pause action stops the countdown; Resume creates a new deadline from the remaining time, as it does today.
- **Between-repetition pause:** a timed gap inside a routine, which uses Break time while the timer is running. Gaps between sides or before steps, if supported, also use Break time; their rules are left for design.
- **Rest after the routine:** the remaining Break time after one run with Repeat off. A user-written rest step such as "Relax for 30 secs" is part of the routine instead.
- **Fixed Break duration:** the configured countdown duration, including routine steps, timed gaps, and rest afterward. Time spent in a user-initiated timer pause does not consume it, so the wall-clock finish can move later on Resume.

### User direction

The user's answers so far, as the starting point for design. The phase that designs each item confirms or revises it with the user; none is a final specification.

- **Optional:** Break can be guided or plain. Focus does not change.
- **Explicit start:** a guided Break, like a plain one, starts only on the user's action.
- **Routines:** several from the first version, each with a name.
- **Step names:** written by the user; the user marked this as important. Since I37 a name is optional: the user names a step when it makes sense.
- **Step capabilities:** the four below were the starting point. [I37](phases/I37-step-timing-design.md) replaced them with one step form; see [Agreed step timing](#agreed-step-timing-i37). The table is kept for the record.
- **Advance:** every step is timed and the next one starts by itself. I61 settles the controls as Pause or Resume and Cancel only.
- **Length:** Break keeps its fixed duration. With Repeat off, spare time after the routine is rest. A routine longer than the Break cannot be started.
- **Guidance:** on screen with the screen kept awake, sounds and vibration, spoken instructions, and guidance while the phone is locked or another app is open. All four are wanted. Their controls, cue behavior, and technical approach are left for design; locked/background guidance also needs feasibility evidence. For version 1, both situations away from the app are required and tested on an iPhone (user, 2026-12-17). There, a cue at each new step is enough, with system sounds only, so all cues may sound the same ([I64](phases/I64-locked-cue-research.md), user, 2026-12-25). Speech comes after version 1.
- **Device:** no iPhone for testing now, maybe later, so on-screen work comes first.
- **Order:** Guided Break comes before the other Stage 2 proposals, which become Stage 3.

| Capability | Information to support | Base length, excluding timed gaps | Example |
| --- | --- | --- | --- |
| Total time | Name, time | The time | "Relax", 30 s: 30 s |
| Repetitions with a hold | Name, count, hold, optional pause between repetitions | Count × hold | "Stretch your neck", 10 × 5 s: 50 s without pauses |
| Repetitions with no hold (timing to be designed in I37: the user counts, and the duration is not known) | Name, count, time per repetition or a default | Count × time per repetition | "Move your shoulders up", 10 × 3 s (3 s is only an illustration): 30 s |
| Both sides | Any suitable step, entered once, run left then right | Twice the step | "Move your hand down", 10 × 5 s on each side: 100 s |

If the shoulder repetitions take 3 seconds each, the four example steps take 2 min 40 s without pauses, using only the left hand as requested. That leaves 12 min 20 s of rest in a 15-minute Break. This illustrates the fixed Break length; 3 seconds is not an agreed default, and the example assumes Repeat routine is off.

### Agreed direction (I36)

Agreed with the user on 2026-12-01 as the overall experience; later phases refine the details with the user. Every phase that builds a screen first reviews its design with the user and approves, updates, or redesigns it.

- **Scope:** routines are short and fit inside a Break, such as a few stretches and a rest. Long sessions belong in an exercise app, which FocusTimer is not. Examples stay short.
- **Managing routines:** Settings, open in idle and completed only, so a routine cannot change during its own run. It becomes a general screen with the routine list, Help and About, and later the guidance controls; in idle the header offers Settings instead of ×. [I52](#agreed-settings-and-main-screen-i52) designed it.
- **Choosing:** the choice of Plain Break or a routine is saved; the main screen shows the chosen routine, and shows no routine line in Plain mode. The choice is made in Settings or from the main screen's routine line ([I52](#agreed-settings-and-main-screen-i52)). It can change in idle and completed, and while waiting for Break, not while a timer runs. While waiting, the picker is choose-only: no managing or creating routines until the cycle ends, and durations stay locked.
- **Starting:** "Focus complete" names the next Break, and one explicit action starts it: Start Guided Break or Start Break in the app, or the Focus alert's OK. OK starts Break only if the current choice is the one saved at Focus start and it can run; otherwise it starts nothing and opens "Focus complete" with the reason. The [I36 behavior table](phases/I36-guided-break-design.md#behavior-table-for-starting-break) lists the cases.
- **When a routine cannot run** (none, no steps, deleted, damaged, or longer than the Break): the main screen and its picker show why (Settings does not check, since I52), a deleted choice returns to Plain Break, and the only start offered is Start Plain Break.
- **Relaunch:** the launch reset stays as it is. A Focus that expired while the app was closed shows "Focus complete" once, with the routine's reason if it cannot run; a state already waiting when the app closed resets to idle, and a later OK changes nothing.
- **Guidance and rest:** the guidance screen shows the current step and the Break's time left, with Pause, and keeps the screen awake; after a single run with Repeat off, the Break continues as rest, shown simply, close to today's countdown. Completion is unchanged. The [I61 design review](phases/I61-guided-break-design-review.md) settled the step and rest layouts. I39 covers execution, I40 selection and confirmation, and I62 on-screen guidance.
- **Extras:** Help includes a [one-minute example](phases/I53-help-example.md). Version 1 adds duplicating and reordering routines and a backup file of the whole collection. User-picked images (I50) and sharing single routines (I51) come after version 1. Video may follow.

### Agreed step timing (I37)

Agreed with the user on 2026-12-01; I54 built the model, and I56 designs and builds the editor.

- **One step form:** an optional name or description, a duration, a repeat count, and a wait after each repetition. Repeat starts at Once, which makes a plain timed step such as "Relax", 30 s; Wait after each appears only from 2 repetitions.
- **Length:** repeat × (duration + wait after each): N repetitions have N waits, so totals are round and easy to predict. Every repetition is timed, so nothing in a routine is untimed. The user's example routine (neck 10 × 5 s with a 2 s wait, shoulders 10 × 3 s, left hand 10 × 5 s with a 2 s wait, relax 30 s) takes 3:20 and fits a 5- or 15-minute Break.
- **No both sides:** left and right are two steps; Duplicate makes the second.
- **Bounds:** whole seconds; every duration 1 s to 60 min, wait after each 0 s to 60 min, repeat 1 to 100, name up to 200 characters. Empty fields show examples as placeholders. The Break, not the field limits, keeps routines short.
- **Get-ready time:** none built in; a step such as "Get ready", 5 s, does it.
- **Extensible:** one place owns a step's rules, and steps become timed segments that totals, guidance, and cues read. A second kind of step would add a type choice when adding (a menu, kept as a set-aside design) and a migration, without changing those.

### Agreed Settings and main screen (I52)

Agreed with the user on 2026-12-04; I38 builds Settings and the header, I56 the routine and step editors, and I40 the main-screen picker. Screens are in the [design folder](design/guided-break.md).

- **Header:** Settings (a gear) in idle and completed, × while a timer runs or waits for Break, never both.
- **Settings:** one list in two sections. Routines starts with None (Plain Break), which can be chosen but not edited, then each routine, chosen with a checkmark and edited through its own control, then New Break routine. The second section holds Help and About, which [I55](roadmap.md) designs and builds. The choose and edit controls follow the current Apple Human Interface Guidelines. With no routines, Settings shows only New Break routine, Help, and About.
- **No checks in Settings:** Settings is for designing routines. It shows each routine's steps and length but never checks it against the Break, so a routine can be designed first and the Break length set afterwards.
- **Main screen:** no routine line in Plain mode. With a routine chosen, the Break row shows its name and length, and opens a choose-only copy of the Settings list that disables a routine that cannot run in this Break. A chosen routine that cannot run shows its reason in amber on the main screen; only a plain Break can start.

### Agreed Guided Break screens (I61)

The user approved [I61](phases/I61-guided-break-design-review.md) on 2026-12-12. I40 builds selection and confirmation. I62 covers guidance.

- Focus complete uses one layout for plain, guided and unavailable choices. It hides duration controls. Change only selects. One explicit start action confirms the displayed outcome. The I36 notification rules still apply.
- The current instruction wraps at the chosen text size. Scroll the instruction when needed while keeping the segment countdown stationary and visible. Show Break remaining separately. Pause freezes both times and displays “Paused” in bold amber. On return show the current segment without replaying missed steps.
- Wait follows each repetition when configured, including the last. With Repeat off, rest uses the remaining Break time after the routine. An exact fit goes straight to Cycle complete.

### Execution and recovery ([I39](phases/I39-guided-break-execution.md))

One complete run must fit. Repeat starts the next run immediately after the final wait. The Break deadline wins even mid-step. Pause freezes both countdowns. Resume, activation and relaunch find the current segment directly from the time left. If the active routine cannot be restored, the app cancels the cycle, clears alerts and explains why on Ready. That explanation takes precedence over a generic repair notice. I40 connects these rules to the picker and I62 to the guidance screens.

### Design still to do

The [design topics by phase](roadmap.md#design-topics-by-phase) cover editing, pause, recovery, cues, and locked/background behavior; the overall flow was settled in I36, step fields and timing in I37, and Settings and the main screen in I52 ([above](#agreed-step-timing-i37)). **User direction** above is where design starts; every other topic is open unless the current invariants govern it. Earlier agent suggestions are options to consider, not approved requirements.

Later phases choose mechanisms for sounds and locked/background guidance, and, after version 1, speech.

### Boundaries for the design

Preserve one active phase, explicit Break confirmation on every cycle, `TimerStore` as the only state owner, wall-clock deadlines, local-only data, and correctness without continuous background execution. A guided routine belongs to the active Break, with one authoritative Break deadline; it does not start an independent timer or, under the current direction, extend the fixed Break duration.

Design how to save enough information to recover an active routine, including paused progress, and how invalid routine data is handled without breaking the timer. Keep the existing accessibility standard and usability when alerts are denied. These need acceptance checks in the relevant phase specs, not a new implementation model in this mission.

On-screen guidance comes first because no test iPhone is available, and all iPhone work comes last in version 1. Cues on a locked iPhone and in another app are required for version 1, not a delivery guarantee: their phases must establish what is supported and verify it on a real device. Any limitation or proposed reduction in scope comes back to the user before version 1 is declared complete.

## Still to build

Guided Break, described above; the other roadmap phases; local release documentation; a TODO to clear the contrast allowance in the accessibility audit ([I28](phases/I28-accessibility-audit.md)). The allowance covers the header subtitle and also any contrast issue the audit reports without naming an element, so a passing audit does not prove the subtitle is the only one. See the [roadmap](roadmap.md).

## Invariants

- At most one phase is active. An unpaused running phase has a deadline and no saved paused duration; a paused phase has positive remaining time and no deadline. Idle, waiting, and completed have neither.
- A delayed launch or callback performs only the applicable transition; it does not skip the user's Break confirmation or replay missed ticks. Break requires explicit confirmation on every cycle.
- Repeated or stale actions cannot start extra phases or change a later cycle.
- A launch restores a running or paused phase. A phase that expired while the app was closed shows its end screen once. A state already waiting or completed when the app closed resets to idle at launch, keeping the saved durations. Returning from the background is not a launch and keeps every state.
- Pause at or after expiry completes the phase rather than adding time. Deadlines remain wall-clock.
- Invalid stored durations cannot bypass the agreed bounds. One-minute defaults and whole-minute ranges stay unless explicitly revised.
- Denied alerts do not block in-app completion or actions. Correctness does not depend on continuous background execution.
