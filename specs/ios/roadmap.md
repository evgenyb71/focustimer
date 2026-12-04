# iOS roadmap

## Next phases

Work from the top. The user can reorder or split phases; note why in the phase spec.

IDs are not renumbered, so the order is the table order, not the ID order. This is a planning outline, not a set of approved phase specs. When the user starts a phase, agree only the decisions it needs, write its acceptance checks, and split it if it is too large to review. The current behavior and invariants in the [mission](mission.md) stay in force until a verified phase changes them.

### Cleanup before Guided Break

From the code review of 2026-11-25. The existing architecture keeps one authoritative timer state and has useful injected boundaries for time, storage, and notifications. The cleanup fixes a ticker lifecycle defect and simplifies [TimerStore.swift](../../ios/FocusTimer/FocusTimer/TimerStore.swift) before Guided Break adds more responsibilities. The exact helpers and file boundaries are agreed when each phase starts.

I45 and I46 are [done](phases/I45-I46-ticker-and-reset.md) as one phase, and [I47](phases/I47-saved-records.md) is done. I47 and I48 preserve behavior but depend on what Guided Break needs, so they sit in the Stage 2 table after the I36 design: I47 before I37 adds saved data, and I48 before I40 adds screens and text.

Review baseline, not completion evidence for I45 to I48: all 258 unit tests passed on iPhone 17 Pro, iOS 26.5; a small Foundation reproduction confirmed a repeating timer survives its owner's release. The static security review found no concrete vulnerability or common credential patterns in tracked text files. Chrome's duplicated definitions and asynchronous state-change risks remain recorded in its [frozen baseline](../chrome/mission.md); Chrome work requires the user to reopen that scope.

### Stage 2: Guided Break

Focus stays a plain timer. Break can optionally guide the user through a routine of their own steps. The [mission](mission.md#planned-guided-break-not-built) is the source of intent and user direction, which design can revise with the user: several named routines, user-written step names, timed progression, pause/skip/back, a fixed Break duration with spare time as rest, and all four requested forms of guidance.

I36 established the overall experience: its decisions are in the [I36 spec](phases/I36-guided-break-design.md), and its screens, with mockups and screenshots of the built app, are in the [design folder](design/README.md). Each later phase includes design for its own area before implementation. **Every phase that builds or changes a screen or flow starts with a design review:** it goes through the affected screens in the design folder with the user and records, for each, approved as drawn, updated, or redesigned, before any code ([rule](design/README.md#design-review-before-building)). Screens marked Revisit after the I36 walkthrough must be redesigned. Guided Break routines are short and fit inside a Break; FocusTimer is not an exercise app.

| Phase | Focus | Evidence needed to finish (to refine when starting) |
| --- | --- | --- |
| I38 | Settings and the routine list | Starts with a design review of the idle main screen, Settings, and Settings with no routines (`guided-break/15`, `03`, `10`, agreed in I52), and designs the states that have none yet: naming a new routine, confirming a routine delete, and a damaged routine's row with its remove action. Builds: Settings (a gear) instead of × in the idle and completed header; the Settings sheet with the routine list (None, each routine with its steps and length, New Break routine) and the Help and About rows as I55 decides; creating a named routine, which starts with no steps; deleting a routine after confirmation, where deleting the chosen routine returns the choice to None; a damaged routine shown with its reason and removed only by an explicit action, its raw data kept until then. Whether the edit control (ⓘ) waits for I56 or opens a small page with the name and Delete is agreed at the design review. The list's choose and edit controls follow the current Apple Human Interface Guidelines, checked at the review rather than copied from the mockup. Settings shows facts but makes no checks against the Break (I52). Settings closes, or stops allowing changes, as soon as the phase leaves idle and completed, even when it is already open. **Rollout gate (I52 review):** choosing a routine must not suggest a working guided Break before one exists, so until I39 and I40 deliver guidance and the main-screen checks, I38 keeps routine selection unavailable and ships authoring only, or brings the dependent behavior forward; agreed when I38 starts. Evidence: routines survive relaunch (the first phase to save the `routines` record); unit tests for creating, deleting, damaged entries, and the lock; the UI tests and accessibility audit extended to Settings and the changed header; the [I36 accessibility and theme handoff](phases/I36-guided-break-design.md#accessibility-and-theme-handoff) checks for the new screens; the built app screens recaptured. |
| I56 | Routine and step editor | Starts with a design review of the routine editor (`guided-break/04`, which needs rework: I37 step lengths, no fit line, no Share until I51), the step editor and new step (`12`, `13`, from I37), and designs the states that have none yet: how an invalid step is shown, discarding unsaved changes, and reordering. Builds, from a routine's edit control in Settings: renaming the routine; adding a step (Add step opens the new-step form directly), editing, duplicating, reordering, and deleting steps; the routine total from its segments, with no check against the Break. A step is saved only when it meets I37's bounds; a routine with no steps can be saved. Cancel with unsaved changes asks before discarding; a cycle starting while an editor is open follows I38's lock and the agreed unsaved-edit policy. Evidence: routines and steps survive relaunch; unit tests for step editing, ordering, duplication, validation, and the lock in the editors; the UI tests and accessibility audit extended to the editors; the [I36 accessibility and theme handoff](phases/I36-guided-break-design.md#accessibility-and-theme-handoff) checks for the new screens; the built app screens recaptured. |
| I55 | Help and About | Starts by designing both pages with the user; I52 leaves them as Settings rows only. Help explains a Focus → Break cycle, alerts, and Break routines briefly, with no seeded data; About shows the app's name, version, and that data stays on the device. Both are reachable from Settings and from the Help link in Settings with no routines; text is checked with VoiceOver and at the largest text size, and the UI tests cover the new screens. |
| I39 | Guided Break execution and recovery | Decides with the user whether Back and Skip exist at all (the user sees no need, 2026-12-01) before any rule for them. The agreed progression, pause, skip, back, and rest behavior works within one Break. Tests cover boundaries, relaunch, clock changes, and damaged saved state; manual lifecycle checks are recorded. Focus and plain Break still work. |
| I48 | Separate timer presentation from state ownership | Display titles, messages, action labels, and spoken-duration formatting currently sit beside transitions and persistence. Extract focused presentation helpers while keeping `TimerStore` authoritative and the existing view behavior. Presentation tests, the accessibility audit with its recorded I28 limitations, and a user-reported screen/VoiceOver check confirm labels, controls, notices, and states are preserved. The scheduling-failure notice is still cleared when its phase ends, which today compares its message. Consider thin forwarding properties, since tests in many files read this text. |
| I40 | Routine selection and on-screen guidance | Starts with a design review: redesign the step and rest screens (`guided-break/07`, `08`) more simply, decide whether `09` is needed, review `01`, `02`, and `16` as agreed in I52, and `06` and `11`, aligning `11` with I52's checkmark list and None and updating the 2:40 examples on both. Then a user-reported simulator cycle covers choosing a routine on the Break row (choose-only while waiting for Break), explicit Break start in the app and through the Focus alert's OK as the I36 behavior table sets out, with the I15 launch reset unchanged, following the steps with the screen awake, controls, rest, and completion. Overlong or unavailable routines follow the agreed path; the I36 states still to draw are designed; the I36 accessibility and theme handoff and the notification-entry paths are checked. |
| I49 | Exercise library | Starts by designing its screens with the user. Only short Break exercises. Built-in steps can be added to a routine as editable copies. Their wording is agreed with the user and checked with VoiceOver; routines made from them behave like any other. |
| I53 | Example or demo routines | Designed first with the user: whether and how to offer an example or demo routine, as help, a note, or a separate feature, now that it is not a main action in Settings. Short routines only. |
| I50 | Images on steps | Starts by designing its screens with the user. A user can attach a picture from the system picker to a step and see it during guidance. Storage size, a missing or unreadable file, and removal are handled without affecting the timer; saved-format changes follow the migration policy. |
| I51 | Sharing routines | Starts by designing the export and import flow with the user. A routine can be sent as a file through the share sheet and opened to preview and add it. Imported files are treated as untrusted, with size and bounds checks and a clear rejection; no account or server. Images join shared files only after I50. |
| I41 | Sound and vibration guidance while the app is open | Starts by designing the guidance settings with the user. Agreed cues and controls work with progression and user actions, without obsolete cues after a state change. Timing remains correct without cues. Sound checks are recorded; physical vibration stays unverified until a real iPhone check. |
| I42 | Spoken guidance while the app is open | Starts by reviewing the guidance settings design with the user. Agreed spoken content and controls work during a routine and respond correctly to pause, navigation, and cancellation. VoiceOver, interruptions, and other audio are checked as agreed, with device-dependent limits recorded. |
| I43 | Locked/background guidance feasibility (experiment, no production integration) | Current Apple documentation and real-device experiments establish which requested guidance can work while locked or in another app. Record limits, effects on the existing timer/alerts, and a user go/no-go decision for I44. |
| I44 | Locked/background guidance, conditional on I43 | Implement only the supported, user-agreed approach. Real-device checks cover a full routine, interruptions, return to the app, state changes, and obsolete-cue cleanup. Record any gap from the mission explicitly. |

#### Order

The sequence is design → persistence cleanup (I47) → step-timing design (I37) → model and storage (I54) → Settings and main-screen design (I52) → Settings and the routine list (I38) → routine and step editor (I56) → Help and About (I55) → execution → presentation cleanup (I48) → on-screen use → library, example routines, images, and sharing (I49, I53, I50, I51) → foreground cues → locked/background guidance. I36 confirmed it and added I49 to I53, and I37 split off the model as I54; the extras do not block the cues, and the user can move them later. I52 is docs only and can run earlier if convenient. later design can send a decision back to an earlier phase before code depends on it. Split broad rows into smaller phases when their scope is known, preserving existing IDs and recording dependencies.

Guided Break takes priority over the earlier proposals, retained as Stage 3 below. Simulator-verifiable work comes first. I36 lists I43's feasibility questions; hardware evidence and I44 wait for a test iPhone. Do not choose a background mechanism or promise delivery in the meantime.

#### Design topics by phase

These are questions to resolve with the user when needed, not decisions made now. If a choice affects an earlier dependency, agree it before implementing that dependency.

- **I36 — Overall experience (decided):** routines live in a Settings sheet from a gear in the header, open in idle and completed; the routine choice is saved and shown on the Break row, and can change while waiting for Break in a choose-only picker; the Focus alert's OK starts Break only if the choice still matches what it named and can run; an unusable routine leaves only a plain Break; the I15 launch reset is unchanged. An example or demo routine is its own phase (I53); the exercise library, images, and sharing are I49 to I51, and video is a later candidate. Details and the remaining questions per phase are in the [I36 spec](phases/I36-guided-break-design.md#questions-for-later-phases). The walkthrough sent several screens back for redesign and moved the example routine to I53; see its [walkthrough table](phases/I36-guided-break-design.md#walkthrough).
- **I37 — Step timing (decided):** one step form: an optional name or description, a duration, a repeat count starting at Once, and a wait after each repetition, shown from 2 repetitions. Length = repeat × (duration + wait after each), so N repetitions have N waits; at Once there is no wait. Every repetition is timed; no both-sides option (Duplicate makes the second side); whole seconds, every duration 1 s to 60 min, wait 0 s to 60 min, repeat 1 to 100, name up to 200 characters; no built-in get-ready time; examples as placeholders. One place owns a step's rules, and steps become timed segments that totals, the fits-the-Break check, guidance, and cues read. See the [I37 spec](phases/I37-step-timing-design.md).
- **I54 — Model and storage:** builds the one step form and its segments, keeping a step's rules in one place so a second kind of step can be added later. Still open: where the routine choice is saved; whether a run keeps its own copy of the routine, brought forward from I39 and agreed before storing anything; how the Once rule holds for saved data (no effective wait at repeat 1, even if a record holds a leftover wait). Keep two failure policies apart: an unsupported overall `schemaVersion` keeps today's `SavedRecords` policy (defaults in memory, no launch writes, claimed on the first save) unless the user agrees a change, while an unreadable or damaged routine makes only that routine unusable. Follow the repository's schema-version and migration policy for saved-format changes.
- **I38 — Settings and the routine list:** the rollout gate (authoring only, or bring guidance forward); the list's choose and edit controls against the current Apple Human Interface Guidelines (the I52 mockup uses the Wi-Fi pattern: checkmark, then ⓘ to edit), and whether ⓘ waits for I56; how a new routine is named (for example an alert with a text field, or the routine page); delete confirmation, and deleting the chosen routine; how a damaged routine shows its reason and is removed, keeping its raw data until the user acts, not a blank editor; whether Settings closes or locks when a cycle starts while it is open (for example a Break alert's Restart), with mutation guards, which keeps I54's no-copy decision sound; if selection ships, a choice is saved as soon as it is made and survives dismissing Settings and relaunching without starting Focus. Settings makes no checks against the Break (I52): only the main screen's routine line, its picker, and starting Break check.
- **I56 — Routine and step editor:** screen 4's rework (drop the fit line and Share, show I37 lengths, keep the total); create/edit/save/cancel behavior and the unsaved-edit policy, including a cycle starting while an editor is open (I38's lock); ordering (drag handles or Edit mode, per the current guidelines) and Duplicate; how an invalid step is shown, since "no checks in Settings" covers only Break fit and I37's field validation still applies when saving a step; whether an unnamed routine is allowed. Settle any remaining model choices before storing them.
- **I39 — Execution rules:** the exact meaning of pause, skip, and back within the fixed Break length, especially with no spare time; edits or deletion during a run; rest and completion; saved recovery after navigation, suspension, relaunch, or clock changes. Candidates include a per-run routine copy, skipped time becoming final rest, and Back restarting a step; compare them rather than assume them. Decide treatment of missed steps and cues without replaying missed timer ticks. Design how Debug short minutes apply consistently to Break and its steps.
- **I40 — Guidance screen and entry paths:** current/next step information, side/repetition/time displays, control placement, rest/completion presentation, and when the screen stays awake. Integrate the I36 selection and alert-entry decisions, including a changed or unavailable routine; preserve explicit confirmation and stale-action protection. From the I52 review: the main-screen picker cannot change the choice while a timer runs or is paused; test choosing and relaunching, deleting the chosen routine, switching from None while waiting, and changing the choice while waiting before an older alert's OK, against the I36 behavior table.
- **I52 — Settings and main screen (decided):** Settings replaces × in the idle and completed header; one list of None and routines, chosen with a checkmark and edited with a separate control, then Help and About (I55); Settings makes no checks against the Break, which happen only on the main screen and its choose-only picker; no routine line in Plain mode. See the [I52 spec](phases/I52-settings-design.md).
- **I55 — Help and About:** what Help covers and how long it is, whether it is one page or sections, and what About shows; whether I38 ships the two rows before I55 fills them, or leaves them out until then.
- **I53 — Examples:** whether an example or demo routine is worth offering, and in what form.
- **I49–I51 — Library, images, sharing:** the library's contents and wording; image size limits and where files live; the shared file's format, version, and validation. Each stays local, with no server.
- **I41 — Nonverbal cues:** which events need sound or vibration, their controls, system-setting and permission behavior, and how cues are invalidated on pause, skip, back, Cancel, or completion. Custom sounds remain outside this roadmap unless the user reopens that boundary.
- **I42 — Speech:** what text is spoken and when, repetition verbosity, controls, language, overlap, VoiceOver coexistence, interruptions, and interaction with other audio. Agree whether missed instructions are skipped or summarized without changing timer correctness.
- **I43–I44 — Away from the app:** which cues are required under lock or in another app, acceptable delays and fallbacks, permissions, supported platform mechanisms, and real-device test scenarios. Research notification scheduling, supported audio behavior, and any relationship to Stage 3's Live Activity/AlarmKit work; do not assume those mechanisms are interchangeable or solve step guidance. If the evidence requires a Stage 3 prerequisite, revise the order explicitly.

#### Supporting quality work and device checks

These retained phases support Stage 2 without becoming prerequisites for its initial design. Agree their placement when starting the affected work.

| Phase | Scope | Evidence needed |
| --- | --- | --- |
| I30 | Resolve the contrast-audit allowance left by [I28](phases/I28-accessibility-audit.md) | Investigate the subtitle and no-element findings and aim to remove both allowances. Any exception that remains is explained and user-agreed; it is not recorded as a clean audit. Keep new screens covered as they are added. |
| I29 | Real-iPhone verification, when a device is available | Recheck deferred suspension cases from [I02](phases/I02-exercise-lifecycle-notifications.md) against today's mission, alert actions and background launches, clock changes, VoiceOver, and Release behavior. Include Guided Break behavior built by then; each result is user-reported or explicitly unverified. Defects become scoped follow-up work. |

The user has no test iPhone now. I29 and hardware-dependent checks in I41–I44 remain pending; simulator results cannot close them. If the device remains unavailable or I43 is a no-go, ask the user whether to defer that work or revise Stage 2's scope. Foreground progress is not evidence that locked/background guidance is complete.

#### Stage 2 review

Before moving on, review the implemented experience against the mission: plain and guided Break, all agreed step capabilities, fixed-length execution, editing, recovery, accessibility, and each requested guidance mode. Record verified behavior and remaining limits in the phase specs and update the mission/tech stack to match. The user decides whether any device-blocked or infeasible work can be deferred; do not silently move it to Stage 3 or call it delivered.

### Stage 3: Locked iPhone and everyday use

Deliverables, exit checks, and order are drafts, agreed when each phase starts. Phases with screens (I31 to I34) start with a design review, as in Stage 2, and add their designs to the design folder.

| Phase | Deliverable | Exit check |
| --- | --- | --- |
| I31 | Quicker duration entry, with a decision on the defaults | Setting 25 and 5 minutes from a first launch takes far fewer than today's 28 one-minute steps, also with VoiceOver and the largest text; ranges and whole minutes hold; an upgrade keeps saved durations |
| I32 | Duration presets | A preset sets both durations, only in idle and completed. If users can save their own, they survive relaunch, with the next `schemaVersion` and a migration test |
| I33 | Live Activity that shows the countdown on the Lock Screen and Dynamic Island, without buttons | On a real iPhone it matches the app while running, paused, at both ends, and after Cancel, Done, and relaunch; it is never wrong after a phase ends while the app is suspended; with Live Activities off, the timer is unchanged |
| I34 | Live Activity buttons: Pause, Resume, Start Break, Restart, Done | Each acts as the in-app button, only for the matching cycle; a stale or repeated tap changes nothing; Break starts only on an explicit tap |
| I35 | AlarmKit experiment, with no production code | The AlarmKit questions in the notes below are answered on a real iPhone, and the user records go or no-go |
| I21 | Prepare local release notes and verification checklist (last) | Record version/build, privacy behavior, known limits, device checks, and reproducible build steps; write the changelog from Git history since 2026-11-02 |

### Other open decisions

- **Test iPhone:** I29, I33, I34, I35, I43, I44, and the vibration check in I41 need one on iOS 26 or later. The user may have one later; availability is checked when one of these starts.
- **Own use or App Store:** asked at the Stage 2 review. It decides whether the release items below are scheduled, and whether I21 moves ahead of the features.
- **Defaults:** decided in I31, which may replace one minute each with 25 and 5. One minute stays an invariant until the user revises it.

### Notes for I33 to I35

Research questions carried forward from the draft of 2026-11-23. The links are leads, not verified findings or architecture decisions. Recheck current Apple documentation for the target OS and SDK, then record real-device evidence in the relevant phase before choosing an approach. I43 can use the same research where it overlaps, without treating a candidate API as a prerequisite.

- **State ownership:** how can an activity display timer state and route actions through the existing cycle-checked methods while keeping `TimerStore` authoritative?
- **Phase expiry while suspended:** without a push server, what can the activity reliably show when a phase expires and the app cannot update it? Investigate [`staleDate`](https://developer.apple.com/documentation/activitykit/activitycontent/staledate), including this [developer report](https://developer.apple.com/forums/thread/740406), and test the fallback display before committing to the feature.
- **Background Restart:** can the Break alert's Restart start an activity without opening the app, reuse an existing one, or require another user action? What happens if the activity is unavailable?
- **Lifetime:** what are the current activity lifetime and dismissal limits, and how should a long timer pause be represented when they are reached? This [lifetime discussion](https://developer.apple.com/forums/thread/797676) is a starting point to verify.
- **Process and data:** which process runs each button intent, and what access to saved state does it need? Decide whether any data-sharing change is necessary only after establishing this.
- **AlarmKit:** can a fixed-date alarm provide the required completion behavior while leaving the timer authoritative? Start with [Apple's AlarmKit session](https://developer.apple.com/videos/play/wwdc2025/230/). Verify silent-mode and Focus behavior, Pause/Cancel cleanup, authorization, signing and entitlement requirements (including this [developer report](https://developer.apple.com/forums/thread/797950)), and compatibility with existing alert actions before a go/no-go decision.

### Later candidates

Not scheduled and without IDs. Promote one to a phase when the user chooses it.

- **Timer**
  - Local history: completed cycles and daily totals. Needs the next `schemaVersion`, stays on the device, and is not analytics.
  - Add time to a running phase. The deadline cap would undo it unless each run saves its own length.
  - A longer Break after several cycles, still confirmed each time.
  - Keep the screen awake during Focus or a plain Break; confirm or undo an accidental Cancel; a haptic or in-app sound when alerts are denied; hours in the time display above 60 minutes.
- **System:** Shortcuts, Siri, and Action button through App Intents, reusing the I34 actions; a Control Center control; a Home Screen widget; AlarmKit alerts if I35 is a go.
- **Guidance and polish:** an Open Settings button and a later permission prompt (I18); animations between states (I23); a layered Icon Composer icon (I20); video on routine steps, after images (I50).
- **Quality:** UI tests of the full flow, now that the target exists (I28); Switch Control and Voice Control; a colour-blind check; localization, since the spoken durations are built in English.
- **Chores:** align the test targets' `com.boch` bundle IDs with the app's.
- **Release, if the App Store is the target:** a privacy manifest covering UserDefaults (confirm against Apple's current rules), App Store submission, store screenshots and privacy forms, signing and distribution automation, and release policy.

Not part of this roadmap: custom sound, fractional-minute input, broader device or OS support, sync, and analytics. Alternative defaults left this list on 2026-11-23 and are decided in I31.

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
