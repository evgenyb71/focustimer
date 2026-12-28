# iOS roadmap

## Next phases

Work from the top. The user can reorder or split phases; note why in the phase spec. IDs are not renumbered, so the order is the table order, not the ID order. This is a planning outline, not a set of approved phase specs. When the user starts a phase, agree only the decisions it needs, write its acceptance checks, and split it if it is too large to review. The current behavior and invariants in the [mission](mission.md) stay in force until a verified phase changes them.

The user agreed this plan on 2026-12-17 and 2026-12-21. The [roadmap review](roadmap-review.md) records the reasoning.

### Version 1

**Version 1 is for personal use.** Revisit the App Store after using FocusTimer day to day. Public release preparation is outside version 1.

Finish all work that can be done without an iPhone first, even if a device becomes available earlier. Each of these phases records its pending hardware checks explicitly. **Every phase that builds or changes a screen or flow starts with a design review:** it goes through the affected screens in the [design folder](design/README.md) with the user and records, for each, approved as drawn, updated, or redesigned, before any code ([rule](design/README.md#design-review-before-building)). Phases that change screens add them to the accessibility audit and run the normal UI flows. The audits themselves run only in accessibility phases (I30, I63) and in the release checks (I21).

| Phase | Focus | Evidence needed to finish (to refine when starting) |
| --- | --- | --- |
| I65 | Duplicate and reorder routines | Duplicating a routine makes an independent copy of its name, steps, timings and Repeat setting; editing or deleting either leaves the other intact. The user can reorder saved routines, and Settings and both pickers use the same order. Duplication and reordering keep the selected routine, also after relaunch. Editor details are agreed in the design review. |
| I66 | Back up and restore the routine collection | The user saves one file to a location of their choice in Files and restores it from inside FocusTimer. Decide in design what the file contains, how it is validated, how routine order is kept and how it treats existing routines. A file that fails validation leaves the saved routines and selection unchanged. |
| I67 | Complete-cycle UI tests | After the version 1 features are built, UI tests run a plain cycle and a guided cycle from setup to completion, including pause, relaunch and recovery. Live alerts stay manual checks. |
| I58 | Help for everyday use | Help describes the features in use, including selecting a routine and starting Focus, as noted in the [I53 review](phases/I53-help-example.md#pr-review). Starts with a design review of [screens 28 and 29](design/guided-break.md#28-help). Device-dependent parts are finished in the final stage. [I55](phases/I55-help-about.md) built the minimal versions. |
| I21 | Version 1 verification checklist | Before the final stage: record version and build, privacy behavior, known limits and reproducible build steps; write the changelog from Git history since 2026-11-02; run `scripts/test.sh --allui`, including the accessibility audits at both text sizes; and complete a manual largest-text walkthrough of the version 1 flows. List the checks the final stage must add, including the VoiceOver walkthrough. |

### Final iPhone stage

Every phase here needs a real iPhone on iOS 26 or later. The user has no test iPhone now. Version 1 is complete only when the required cues on a locked iPhone and in another app are verified. If they prove infeasible, revisit the scope with the user before declaring version 1 complete. Freeze the scope only after this stage.

| Phase | Focus | Evidence needed to finish |
| --- | --- | --- |
| I29 | Real-iPhone verification | Recheck the deferred suspension cases from [I02](phases/I02-exercise-lifecycle-notifications.md) against today's mission: alert actions and background launches, clock changes, VoiceOver, and Release behavior. Verify that active guided steps and waits prevent auto-lock and that pause, rest, leaving the app and ending the Break restore normal locking. Check physical vibration and sound from [I41](phases/I41-in-app-cues.md): whether the vibration is noticed in the hand and with the phone on a desk, whether the step sound adds a second vibration, all four combinations of step sound and step vibration, whether each switch in Sounds and vibration does what it says and its default is right ([I69](phases/I69-cue-switches.md)), whether one pattern is enough, and silent mode, Focus modes and other audio. Complete a manual VoiceOver walkthrough of the version 1 flows, including duration entry from I31. Each result is user-reported or explicitly unverified. Defects become scoped follow-up work. |
| I43 | Experiment for cues on a locked iPhone and in another app (no production code) | Real-device tests, starting from the [I64 test list](phases/I64-locked-cue-research.md#i43-test-list), establish which cues work while locked or in another app, with what delays and fallbacks, and their effect on the timer and alerts. Scheduled notifications with a cue at each new step are the candidate; all cues may sound the same (user, 2026-12-25). The user records a go or no-go for I44. |
| I44 | Cues on a locked iPhone and in another app | Implement only the supported, user-agreed approach. Real-device checks cover a full routine, interruptions, a return to the app, state changes and the cleanup of obsolete cues. Record any gap from the mission explicitly. |
| I68 | Alert switches in Settings | A second group on the [Sounds and vibration](design/guided-break.md#42-sounds-and-vibration) page, with three switches for when the iPhone is locked or another app is open: step cues, the Focus and Break end alerts, and sound for both (user, 2026-12-25). A line explains that vibration follows the iPhone's own settings, because an app cannot control it for notifications ([I64](phases/I64-locked-cue-research.md#scheduled-local-notifications)). Starts with a design review. The choices survive relaunch, and changing one never affects the timer or the in-app screens. On a real iPhone each switch does what it says, and nothing already scheduled ignores it. Follows I44, because the first switch needs the step cues. |
| I33 | Live Activity countdown, if accurate | Included in version 1 only if real-device testing shows the countdown stays accurate. On a real iPhone it matches the app while running, paused, at both ends, and after Cancel, Done and relaunch; it is never wrong after a phase ends while the app is suspended; with Live Activities off, the timer is unchanged. |
| I34 | Live Activity controls, if I33 is reliable | Pause, Resume, Start Break, Restart and Done each act as the in-app button, only for the matching cycle. A stale or repeated tap changes nothing, and Break starts only on an explicit tap. |
| I21, I58 | Finish the version 1 records | Add the device results to the I21 checklist, finish the device-dependent Help, and record what version 1 delivers and what it leaves out. |

### Design topics by phase

Questions to resolve with the user when each phase starts. The phase specs hold the decisions of finished phases.

- **I43–I44:** how cues away from the app work (only each new step, and not the start of rest: I64) alongside the [cues in the app](phases/I41-in-app-cues.md), system settings and permissions, and how cues are invalidated on pause, Cancel or completion. Research notification scheduling, supported audio behavior and any relationship to the Live Activity and AlarmKit work; do not assume those mechanisms are interchangeable or solve step guidance. Custom sounds stay outside this roadmap unless the user reopens that boundary.
- **I68:** its choices go in their own saved record, not in `cues` ([why](architecture.md#loading-and-versions)). Revisit I69's audit exception for unnamed text reports, which covers the whole page. Open: the group's name on the Sounds and vibration page, the defaults, how the switches relate to the iPhone's own notification settings and to the hint shown while alerts are denied, what a user who turns off the end alerts is told, and whether an alert without sound still vibrates (tested in I43). The switches for cues inside the app are the page's first group (I69); its note says that they play only while the app is open, so check the wording once both groups are there.
- **I65:** where Duplicate appears, how the copy's name stays distinct within the 50-character limit, whether the copy opens for editing, how reordering works, and what happens to damaged routines.
- **I66:** the file's own format version, separate from the app's `schemaVersion`; whether it also holds the durations and the selected routine; size, bounds and version checks for an untrusted file; damaged routines; and replacing or merging existing routines.

### Notes for I33 to I35

Research questions carried forward from the draft of 2026-11-23. The links are leads, not verified findings or architecture decisions. Recheck current Apple documentation for the target OS and SDK, then record real-device evidence in the relevant phase before choosing an approach. I43 and I64 can use the same research where it overlaps, without treating a candidate API as a prerequisite.

- **State ownership:** how can an activity display timer state and route actions through the existing cycle-checked methods while keeping `TimerStore` authoritative?
- **Phase expiry while suspended:** without a push server, what can the activity reliably show when a phase expires and the app cannot update it? Investigate [`staleDate`](https://developer.apple.com/documentation/activitykit/activitycontent/staledate), including this [developer report](https://developer.apple.com/forums/thread/740406), and test the fallback display before committing to the feature.
- **Background Restart:** can the Break alert's Restart start an activity without opening the app, reuse an existing one, or require another user action? What happens if the activity is unavailable?
- **Lifetime:** what are the current activity lifetime and dismissal limits, and how should a long timer pause be represented when they are reached? This [lifetime discussion](https://developer.apple.com/forums/thread/797676) is a starting point to verify.
- **Process and data:** which process runs each button intent, and what access to saved state does it need? Decide whether any data-sharing change is necessary only after establishing this.
- **AlarmKit:** can a fixed-date alarm provide the required completion behavior while leaving the timer authoritative? Start with [Apple's AlarmKit session](https://developer.apple.com/videos/play/wwdc2025/230/). Verify silent-mode and Focus behavior, Pause/Cancel cleanup, authorization, signing and entitlement requirements (including this [developer report](https://developer.apple.com/forums/thread/797950)), and compatibility with existing alert actions before a go/no-go decision.

## After version 1

Not scheduled. Promote a phase or candidate when the user chooses it.

| Phase | Focus | Notes |
| --- | --- | --- |
| I42 | Spoken guidance | Deferred beyond version 1 (user, 2026-12-17). Decide what is spoken and when, controls, language (step names can be in any language, while the app's own words are English), VoiceOver, interruptions and other audio. |
| I50 | Images on steps | Deferred until the user has tried text instructions and cues in daily use. A picture from the system picker on a step, shown during guidance; storage, missing files and removal never affect the timer. |
| I51 | Sharing one routine | Deferred; I66 covers backing up the whole collection. A routine sent as a file and opened to preview and add it, treated as untrusted. |
| I32 | Duration presets | Left out of version 1 after trying the I31 duration entry (user, 2026-12-25). Reopen if switching between duration pairs feels slow. A preset sets both durations, only in idle and completed; saved presets need the next `schemaVersion` and a migration test. |
| I35 | AlarmKit experiment, with no production code | Not part of the version 1 decisions. Answers the AlarmKit questions above on a real iPhone, with a go or no-go from the user. |
| I57 | Xcode console log cleanup and the iOS 27 UI-test launch failure, research | The simulator console noise recorded in [I38](phases/I38-routine-list.md#results) is hidden by local Xcode console filters. Research whether each message can be removed at its source, check newer Xcode and iOS releases and Apple's feedback status first, and find why the UI tests fail to launch on iOS 27.0. A Settings design without the system navigation bar or a modal sheet needs the user's design review. |
| — | App Store release | Revisit after daily use. If publishing: a dedicated preparation phase for privacy documentation and manifest, support information, store screenshots and forms, signing and distribution; final About; the notification permission prompt. Check Apple's current requirements then. |

### Later candidates

Not scheduled and without IDs. Promote one to a phase when the user chooses it.

- **Timer**
  - Local history: completed cycles and daily totals. Needs the next `schemaVersion`, stays on the device, and is not analytics.
  - Add time to a running phase. The deadline cap would undo it unless each run saves its own length.
  - A longer Break after several cycles, still confirmed each time.
  - Keep the screen awake during Focus or a plain Break; confirm or undo an accidental Cancel; a haptic or in-app sound when alerts are denied; hours in the time display above 60 minutes.
- **System:** Shortcuts, Siri, and Action button through App Intents, reusing the I34 actions; a Control Center control; a Home Screen widget; AlarmKit alerts if I35 is a go.
- **Guidance and polish:** an Open Settings button and a later permission prompt (I18); animations between states (I23); a layered Icon Composer icon (I20); video on routine steps, after images (I50); a cue preview or a full routine rehearsal.
- **Quality:** Switch Control and Voice Control; a colour-blind check; translations into other languages, once I60 has made every text translation-ready.
- **Chores:** align the test targets' `com.boch` bundle IDs with the app's.
- **After version 1 only.** Consider a library of short Break exercises (formerly I49; see [I36 topic 5](phases/I36-guided-break-design.md#topic-5-the-four-extras)). Users can already duplicate individual steps within a routine.

Not part of this roadmap: custom sound, fractional-minute input, broader device or OS support, sync, and analytics. Alternative defaults left this list on 2026-11-23 and were decided in I31: 25 and 5 minutes.

## Completed

Each spec holds the evidence and limitations. The app before I01 is in Git history and [the archived status](../history/focustimer_ios_spec.md).

| Phase | Result | Spec |
| --- | --- | --- |
| I01 | Recorded the build and manual Focus → Break flow | [I01](phases/I01-record-baseline-flow.md) |
| I02 | Exercised pause, cancel, and relaunch; suspension and notification rows deferred | [I02](phases/I02-exercise-lifecycle-notifications.md) |
| I03-I04 | Injected clock and key-value store | [I03-I04](phases/I03-I04-inject-clock-and-store.md) |
| I05 | Notification boundary and unit-test target | [I05](phases/I05-notification-boundary-tests.md) |
| I06 | Baseline transition tests | [I06](phases/I06-baseline-transition-tests.md) |
| I07 | Enforced duration bounds and repaired invalid saved state | [I07](phases/I07-enforce-invariants.md) |
| I08 | Schema versioning and migration | [I08](phases/I08-schema-versioning.md) |
| I09 | Recovery from unreadable saved records | [I09](phases/I09-recover-saved-records.md) |
| I10 | Cycle identity for notification actions | [I10](phases/I10-cycle-identity.md) |
| I11 | Removal of obsolete delivered alerts; fixed the notification OK crash | [I11](phases/I11-clean-up-alerts.md) |
| I12 | Expiry and clock-jump edge cases | [I12](phases/I12-expiry-clock-edges.md) |
| I13 | Saved completed state | [I13](phases/I13-completed-state.md) |
| I24 | Distinct Focus-end and Break-end presentation | [I24](phases/I24-end-states.md) |
| I25 | Unit tests split into one file per suite | [I25](phases/I25-split-unit-tests.md) |
| I14 | In-app Done from completed, which saves the durations; × hidden there | [I14](phases/I14-in-app-done.md) |
| I15 | In-app Restart, and the launch-state policy (absorbed I22): working states restored, finished states reset | [I15](phases/I15-in-app-restart.md) |
| I16 | Done on the Break alert, without opening the app; both alerts reworded | [I16](phases/I16-notification-done.md) |
| I26 | Debug-only short minutes for manual checks, set with `scripts/debug-minute.sh`; Release unaffected | [I26](phases/I26-debug-short-durations.md) |
| I17 | Restart on the Break alert, without opening the app; starts one Focus, ignored after a reset | [I17](phases/I17-notification-restart.md) |
| I18 | Hint while alerts are denied, pointing to Settings; notice when an alert cannot be scheduled; timer flow unaffected | [I18](phases/I18-permission-guidance.md) |
| I23 | Teal Focus and sage Break on the status card and duration row while running or paused; VoiceOver names the timer | [I23](phases/I23-active-timer.md) |
| I20 | App icon of two timer rings, teal Focus behind sage Break, in light, dark, and tinted versions, drawn by `scripts/make-app-icon.swift` | [I20](phases/I20-app-icon.md) |
| I19 | Light and dark themes from one contrast-tested palette; layout adapts to the largest text sizes; clearer VoiceOver labels; Inspector and VoiceOver check deferred to I28 | [I19](phases/I19-accessibility.md) |
| I27 | Alerts that arrive while the app is open play only the sound, with no banner or Notification Center entry; background alerts unchanged | [I27](phases/I27-quiet-foreground-alerts.md) |
| I28 | Accessibility audit as UI tests in their own scheme, with four contrast fixes; one subtitle allowance left as a TODO; VoiceOver walk user-reported | [I28](phases/I28-accessibility-audit.md) |
| I45-I46 | Releasing a store stops its ticker, and unit tests run without automatic ticks; duplicate display refresh removed; Cancel and Done share one reset | [I45-I46](phases/I45-I46-ticker-and-reset.md) |
| I36 | Guided Break overall experience agreed: routines in Settings, the saved routine choice, choose-only while waiting, the Focus alert's OK only for a matching choice, I15 reset kept; the design folder; seven screens marked Revisit after the walkthrough, with I52 and I53 added | [I36](phases/I36-guided-break-design.md) |
| I47 | Saved records moved into `SavedRecords`: keys, schema version, migrations, and saves; launch decodes each record once as missing, unreadable, or valid; behavior and saved format unchanged | [I47](phases/I47-saved-records.md) |
| I37 | Step timing agreed: one step form (name optional, duration, repeat from Once, wait after each); N repetitions have N waits; every repetition timed; 1 s to 60 min; extensible through segments; model and storage split off as I54 | [I37](phases/I37-step-timing-design.md) |
| I54 | Routine and step model, segments, and the fits-the-Break check; the routine choice in `config` and the alert's named choice in `state`; a `routines` record read routine by routine (schema version 4); no visible change; the UI-test and design-folder rule for screen phases | [I54](phases/I54-routine-model.md) |
| I52 | Settings and main screen agreed: Settings in the idle and completed header instead of ×; one Settings list of None and routines (checkmark to choose, a control to edit, New Break routine), then Help and About; no checks against the Break in Settings, only on the main screen and its choose-only picker; no routine line in Plain mode; Help and About content split off as I55 | [I52](phases/I52-settings-design.md) |
| I38 | Settings and the routine list, authoring only: Settings (a gear) replaces × in the idle and completed header; Settings lists routines, New Break routine names one, a routine page renames or deletes it after confirming, and a damaged entry can only be removed; saved and closed when a cycle starts; no choosing until I40; UI tests split into `--ui` and `--allui` | [I38](phases/I38-routine-list.md) |
| I56 | Routine and step editor: the routine page grows into the editor (steps with timing and length, Add step, Edit to reorder and delete, swipe to delete, the total with no Break check); the step editor sheet (minutes-and-seconds wheels, Repeat from Once, Save only within the I37 bounds with the reason shown, Duplicate, Delete, a question before discarding on Cancel); step changes in `TimerStore`, refused outside idle and completed | [I56](phases/I56-routine-editor.md) |
| I55 | Help and About, minimal: a second Settings section after the routines; Help is one page on the Focus → Break cycle, alerts, and designing routines; About shows the name, the version from the bundle, and that data stays on the iPhone. Final versions are I58. Also: `scripts/test.sh --ui` now runs only the screen flows, and the accessibility audits moved to `--allui` | [I55](phases/I55-help-about.md) |
| I59 | Architecture guide for new engineers: [`architecture.md`](architecture.md) covers the code map, launch, the timer's single state and phases, screens, storage and migrations, notifications and lifecycle, Break routines, testing, each invariant with its enforcing code, and where to change what, with six Mermaid diagrams; `AGENTS.md` asks phases that change the architecture to keep it current | [I59](phases/I59-architecture-guide.md) |
| I60 | Translation-ready text: every user-visible text lives only in the String Catalogs, used through generated symbols; plurals and single-entry sentences; durations from Apple's formatters (step times in short words, spoken times with a comma); English only. `AGENTS.md` has the rule | [I60](phases/I60-translation-ready.md) |
| I61 | Approved Guided Break selection, confirmation, step and rest designs. Added shared iOS rules for long text and Dynamic Type. | [I61](phases/I61-guided-break-design-review.md) |
| I39 | Guided Break progression and recovery from one Break deadline. Routine creation supports adding steps and setting Repeat in the same form. A reported clock change or an unusable active routine cancels the cycle and explains why. Selection arrives in I40 and on-screen guidance in I62. | [I39](phases/I39-guided-break-execution.md) |
| I48 | The main screen's text, notices, VoiceOver labels and duration formatting moved from `TimerStore` to `TimerPresentation`; notices are typed. No visible change. The full accessibility audit and a VoiceOver pass were not run. | [I48](phases/I48-timer-presentation.md) |
| I40 | Routine selection and Break confirmation. The user verified saved selection, unavailable reasons, switching to Plain Break and completing the cycle. Guided starts remain disabled until I62. | [I40](phases/I40-routine-selection.md) |
| I62 | On-screen guidance for steps, waits, repeats and rest, started in the app or with the Focus alert's OK. The screen stays awake during active steps and waits. The user verified both starts, the controls, recovery and completion. Auto-lock on an iPhone waits for I29 and the accessibility audits for I21. | [I62](phases/I62-guided-break.md) |
| I53 | Help explains one minute with three 10-second repetitions and three 10-second waits. The user verified the total and final wait. Both focused Help audits passed. App-wide audit failures remain open for I30. | [I53](phases/I53-help-example.md) |
| I30 | Accessibility audits run every screen at both text sizes, each on its own launch, so one failure no longer stops the rest; sheets relaunch per part instead of closing on a swipe. Two runs with the same configuration both reached all 26 screens at both sizes. No app defect confirmed; four unconfirmed reports and three scroll-dependent ones go to I63. No app change. | [I30](phases/I30-reliable-audits.md) |
| I63 | `--allui` passes, twice in a row, at both text sizes. Two layout measurement faults on the Guided Break screens were fixed with no visible change. The audit now skips reports on elements not wholly on screen and settles scrolled lists. The user approved every remaining exception. A permanent test covers the I62 long-next-step layout. The user skipped the simulator check of the guided screens. | [I63](phases/I63-accessibility-fixes.md) |
| I31 | Tapping a duration opens a minutes wheel, with − and + kept for one-minute changes; only a tap opens a wheel. Defaults are 25 and 5 minutes, and saved durations are kept. Durations are plain text while a timer runs or is paused. At the largest text sizes a running plain timer shows its countdown first. The user verified entry, layout and upgrade. Not checked on an iPhone SE. Presets (I32) were left out of version 1. | [I31](phases/I31-duration-entry.md) |
| I64 | Research, documentation only: scheduled notifications are the one candidate for cues on a locked iPhone and in another app that fits. The user chose a cue at each new step only, and system sounds only, so all cues there sound the same. What happens above the limit of 64 pending notifications, timing and vibration wait for I43, which has a test list. | [I64](phases/I64-locked-cue-research.md) |
| I41 | Cues in the open app during a Guided Break: one vibration at every change, plus the default alert sound at each new step. The time is checked four times a second, also while scrolling. No cue on start, Resume or return, and only the Break alert at the end. The user verified the sound. Vibration waits for I29; I69 added the switches. | [I41](phases/I41-in-app-cues.md) |
| I69 | A Sounds and vibration page in Settings with five switches for the cues in the open app: sound and vibration at each new step, and vibration at each repetition, each wait and the start of rest. Only the two new-step switches start on. The choices have their own saved record (schema version 6), so changing one never saves timer data. The user verified Cmd+U and a quick run. Vibration waits for I29. | [I69](phases/I69-cue-switches.md) |
