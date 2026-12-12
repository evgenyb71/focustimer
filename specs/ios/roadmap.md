# iOS roadmap

## Next phases

Work from the top. The user can reorder or split phases; note why in the phase spec.

IDs are not renumbered, so the order is the table order, not the ID order. This is a planning outline, not a set of approved phase specs. When the user starts a phase, agree only the decisions it needs, write its acceptance checks, and split it if it is too large to review. The current behavior and invariants in the [mission](mission.md) stay in force until a verified phase changes them.

### Cleanup before Guided Break

From the code review of 2026-11-25. The existing architecture keeps one authoritative timer state and has useful injected boundaries for time, storage, and notifications. The cleanup fixes a ticker lifecycle defect and simplifies [TimerStore.swift](../../ios/FocusTimer/FocusTimer/TimerStore.swift) before Guided Break adds more responsibilities. The exact helpers and file boundaries are agreed when each phase starts.

I45 and I46 are [done](phases/I45-I46-ticker-and-reset.md) as one phase, and [I47](phases/I47-saved-records.md) is done. I47 and I48 preserve behavior but depend on what Guided Break needs, so they sit in the Stage 2 table after the I36 design: I47 before I37 adds saved data, and I48 before I40 adds screens and text.

Review baseline, not completion evidence for I45 to I48: all 258 unit tests passed on iPhone 17 Pro, iOS 26.5; a small Foundation reproduction confirmed a repeating timer survives its owner's release. The static security review found no concrete vulnerability or common credential patterns in tracked text files. Chrome's duplicated definitions and asynchronous state-change risks remain recorded in its [frozen baseline](../chrome/mission.md); Chrome work requires the user to reopen that scope.

### Stage 2: Guided Break

Focus stays a plain timer. Break can optionally guide the user through a routine of their own steps. The [mission](mission.md#planned-guided-break-not-built) is the source of intent and user direction, which design can revise with the user: several named routines, user-written step names, timed progression, pause and resume, a fixed Break duration with spare time as rest, and all four requested forms of guidance.

I36 established the overall experience: its decisions are in the [I36 spec](phases/I36-guided-break-design.md), and its screens, with mockups and screenshots of the built app, are in the [design folder](design/README.md). Each later phase includes design for its own area before implementation. **Every phase that builds or changes a screen or flow starts with a design review:** it goes through the affected screens in the design folder with the user and records, for each, approved as drawn, updated, or redesigned, before any code ([rule](design/README.md#design-review-before-building)). Screens marked Revisit after the I36 walkthrough must be redesigned. Guided Break routines are short and fit inside a Break; FocusTimer is not an exercise app.

| Phase | Focus | Evidence needed to finish (to refine when starting) |
| --- | --- | --- |
| I39 | Guided Break execution and recovery | Implement progression, waits, pause, resume, cancel and rest within one Break using the [I61 handoff](phases/I61-guided-break-design-review.md#handoff). Tests cover boundaries, relaunch, clock changes, and damaged saved state; manual lifecycle checks are recorded. Focus and plain Break still work. |
| I48 | Separate timer presentation from state ownership | Display titles, messages, action labels, and spoken-duration formatting currently sit beside transitions and persistence. Extract focused presentation helpers while keeping `TimerStore` authoritative and the existing view behavior. Presentation tests, the accessibility audit with its recorded I28 limitations, and a user-reported screen/VoiceOver check confirm labels, controls, notices, and states are preserved. The scheduling-failure notice is still cleared when its phase ends, which today compares its message. Consider thin forwarding properties, since tests in many files read this text. |
| I40 | Routine selection and on-screen guidance | Review the I61 designs against I39 before code, resolving any open or changed states with the user. Confirm the Settings selection and edit controls, both pickers, main-screen entry, confirmation, steps, waits, pause and rest. Then a user-reported simulator cycle covers choosing a routine on the Break row (choose-only while waiting for Break), explicit Break start in the app and through the Focus alert's OK as the I36 behavior table sets out, with the I15 launch reset unchanged, following the steps with the screen awake, controls, rest, and completion. Overlong or unavailable routines follow the agreed path; verify notification entry and the [long text rules](design/visual-language.md#long-text-and-dynamic-type), including a 200-character instruction with a stationary countdown at the largest text size. |
| I49 | Exercise library | Starts by designing its screens with the user. Only short Break exercises. Built-in steps can be added to a routine as editable copies. Their wording is agreed with the user and checked with VoiceOver; routines made from them behave like any other. |
| I53 | Example or demo routines | Designed first with the user: whether and how to offer an example or demo routine, as help, a note, or a separate feature, now that it is not a main action in Settings. Short routines only. |
| I50 | Images on steps | Starts by designing its screens with the user. A user can attach a picture from the system picker to a step and see it during guidance. Storage size, a missing or unreadable file, and removal are handled without affecting the timer; saved-format changes follow the migration policy. |
| I51 | Sharing routines | Starts by designing the export and import flow with the user. A routine can be sent as a file through the share sheet and opened to preview and add it. Imported files are treated as untrusted, with size and bounds checks and a clear rejection; no account or server. Images join shared files only after I50. |
| I41 | Sound and vibration guidance while the app is open | Starts by designing the guidance settings with the user. Agreed cues and controls work with progression and user actions, without obsolete cues after a state change. Timing remains correct without cues. Sound checks are recorded; physical vibration stays unverified until a real iPhone check. |
| I42 | Spoken guidance while the app is open | Starts by reviewing the guidance settings design with the user. Agreed spoken content and controls work during a routine and respond correctly to pause, navigation, and cancellation. VoiceOver, interruptions, and other audio are checked as agreed, with device-dependent limits recorded. |
| I43 | Locked/background guidance feasibility (experiment, no production integration) | Current Apple documentation and real-device experiments establish which requested guidance can work while locked or in another app. Record limits, effects on the existing timer/alerts, and a user go/no-go decision for I44. |
| I44 | Locked/background guidance, conditional on I43 | Implement only the supported, user-agreed approach. Real-device checks cover a full routine, interruptions, return to the app, state changes, and obsolete-cue cleanup. Record any gap from the mission explicitly. |

#### Order

I59, the architecture guide, and I60, translation-ready text, are done ([I59](phases/I59-architecture-guide.md), [I60](phases/I60-translation-ready.md)). The sequence is design → persistence cleanup (I47) → step-timing design (I37) → model and storage (I54) → Settings and main-screen design (I52) → Settings and the routine list (I38) → routine and step editor (I56) → Help and About (I55) → Guided Break design review (I61) → execution (I39) → presentation cleanup (I48) → on-screen use (I40) → library, example routines, images, and sharing (I49, I53, I50, I51) → foreground cues → locked/background guidance. I36 confirmed it and added I49 to I53, and I37 split off the model as I54; the extras do not block the cues, and the user can move them later. Later design can send a decision back to an earlier phase before code depends on it. Split broad rows into smaller phases when their scope is known, preserving existing IDs and recording dependencies.

Guided Break takes priority over the earlier proposals, retained as Stage 3 below. Simulator-verifiable work comes first. I36 lists I43's feasibility questions; hardware evidence and I44 wait for a test iPhone. Do not choose a background mechanism or promise delivery in the meantime.

#### Design topics by phase

These are questions to resolve with the user when needed, not decisions made now. If a choice affects an earlier dependency, agree it before implementing that dependency.

- **I36 — Overall experience (decided):** routines live in a Settings sheet from a gear in the header, open in idle and completed; the routine choice is saved and shown on the Break row, and can change while waiting for Break in a choose-only picker; the Focus alert's OK starts Break only if the choice still matches what it named and can run; an unusable routine leaves only a plain Break; the I15 launch reset is unchanged. An example or demo routine is its own phase (I53); the exercise library, images, and sharing are I49 to I51, and video is a later candidate. Details and the remaining questions per phase are in the [I36 spec](phases/I36-guided-break-design.md#questions-for-later-phases). The walkthrough sent several screens back for redesign and moved the example routine to I53; see its [walkthrough table](phases/I36-guided-break-design.md#walkthrough).
- **I37 — Step timing (decided):** one step form: an optional name or description, a duration, a repeat count starting at Once, and a wait after each repetition, shown from 2 repetitions. Length = repeat × (duration + wait after each), so N repetitions have N waits; at Once there is no wait. Every repetition is timed; no both-sides option (Duplicate makes the second side); whole seconds, every duration 1 s to 60 min, wait 0 s to 60 min, repeat 1 to 100, name up to 200 characters; no built-in get-ready time; examples as placeholders. One place owns a step's rules, and steps become timed segments that totals, the fits-the-Break check, guidance, and cues read. See the [I37 spec](phases/I37-step-timing-design.md).
- **I54 — Model and storage:** builds the one step form and its segments, keeping a step's rules in one place so a second kind of step can be added later. Still open: where the routine choice is saved; whether a run keeps its own copy of the routine, brought forward from I39 and agreed before storing anything; how the Once rule holds for saved data (no effective wait at repeat 1, even if a record holds a leftover wait). Keep two failure policies apart: an unsupported overall `schemaVersion` keeps today's `SavedRecords` policy (defaults in memory, no launch writes, claimed on the first save) unless the user agrees a change, while an unreadable or damaged routine makes only that routine unusable. Follow the repository's schema-version and migration policy for saved-format changes.
- **I38 — Settings and the routine list:** the rollout gate (authoring only, or bring guidance forward); the list's choose and edit controls against the current Apple Human Interface Guidelines (the I52 mockup uses the Wi-Fi pattern: checkmark, then ⓘ to edit), and whether ⓘ waits for I56; how a new routine is named (for example an alert with a text field, or the routine page); delete confirmation, and deleting the chosen routine; how a damaged routine shows its reason and is removed, keeping its raw data until the user acts, not a blank editor; whether Settings closes or locks when a cycle starts while it is open (for example a Break alert's Restart), with mutation guards, which keeps I54's no-copy decision sound; if selection ships, a choice is saved as soon as it is made and survives dismissing Settings and relaunching without starting Focus. Settings makes no checks against the Break (I52): only the main screen's routine line, its picker, and starting Break check.
- **I56 — Routine and step editor (done):** screen 4's rework (drop the fit line and Share, show I37 lengths, keep the total); create/edit/save/cancel behavior and the unsaved-edit policy, including a cycle starting while an editor is open (I38's lock); ordering (drag handles or Edit mode, per the current guidelines) and Duplicate; how an invalid step is shown, since "no checks in Settings" covers only Break fit and I37's field validation still applies when saving a step; whether an unnamed routine is allowed. Settle any remaining model choices before storing them.
- **[I61 — Guided Break design review](phases/I61-guided-break-design-review.md):** the user approved one confirmation layout, selection, guidance, rest and accessible text layouts. Keep the plain timer hierarchy suggestions for a separate review after I40.
- **I39 — Execution rules:** settle pause, rest, completion and recovery after navigation, suspension, relaunch or clock changes. I61 excludes Back and Skip. Respect the I54 no-copy decision and I38 editing lock. Decide treatment of missed steps and cues without replaying missed timer ticks. Design how Debug short minutes apply consistently to Break and its steps.
- **I40 — Guidance screen and entry paths:** current/next step information, repetition and wait displays, control placement, rest/completion presentation, and when the screen stays awake. Integrate the I36 selection and alert-entry decisions, including a changed or unavailable routine; preserve explicit confirmation and stale-action protection. From the I52 review: the main-screen picker cannot change the choice while a timer runs or is paused; test choosing and relaunching, deleting the chosen routine, switching from None while waiting, and changing the choice while waiting before an older alert's OK, against the I36 behavior table.
- **I52 — Settings and main screen (decided):** Settings replaces × in the idle and completed header; one list of None and routines, chosen with a checkmark and edited with a separate control, then Help and About (I55); Settings makes no checks against the Break, which happen only on the main screen and its choose-only picker; no routine line in Plain mode. See the [I52 spec](phases/I52-settings-design.md).
- **I55 — Help and About (done; final versions in I58):** what Help covers and how long it is, whether it is one page or sections, and what About shows; whether I38 ships the two rows before I55 fills them, or leaves them out until then.
- **I53 — Examples:** whether an example or demo routine is worth offering, and in what form.
- **I49–I51 — Library, images, sharing:** the library's contents and wording; image size limits and where files live; the shared file's format, version, and validation. Each stays local, with no server.
- **I41 — Nonverbal cues:** which events need sound or vibration, their controls, system-setting and permission behavior, and how cues are invalidated on pause, Cancel or completion. Custom sounds remain outside this roadmap unless the user reopens that boundary.
- **I42 — Speech:** what text is spoken and when, repetition verbosity, controls, language, overlap, VoiceOver coexistence, interruptions, and interaction with other audio. Agree whether missed instructions are skipped or summarized without changing timer correctness.
- **I43–I44 — Away from the app:** which cues are required under lock or in another app, acceptable delays and fallbacks, permissions, supported platform mechanisms, and real-device test scenarios. Research notification scheduling, supported audio behavior, and any relationship to Stage 3's Live Activity/AlarmKit work; do not assume those mechanisms are interchangeable or solve step guidance. If the evidence requires a Stage 3 prerequisite, revise the order explicitly.

#### Supporting quality work and device checks

These retained phases support Stage 2 without becoming prerequisites for its initial design. Agree their placement when starting the affected work.

| Phase | Scope | Evidence needed |
| --- | --- | --- |
| I30 | Resolve the accessibility-audit allowances left by [I28](phases/I28-accessibility-audit.md) and [I56](phases/I56-routine-editor.md#results) | Investigate the subtitle and no-element contrast findings (I28), and I56's two: Dynamic Type reported as partly unsupported on the editors' conditionally shown rows (and, from [I55](phases/I55-help-about.md#results), on the Help and About rows when routines are listed above them), and "Potentially inaccessible text" from "Once" on a new step. Aim to remove every allowance; any that remains is explained and user-agreed, not recorded as a clean audit. Keep new screens covered as they are added. The user is fine with this waiting until one of the last phases (2026-12-07). |
| I29 | Real-iPhone verification, when a device is available | Recheck deferred suspension cases from [I02](phases/I02-exercise-lifecycle-notifications.md) against today's mission, alert actions and background launches, clock changes, VoiceOver, and Release behavior. Include Guided Break behavior built by then; each result is user-reported or explicitly unverified. Defects become scoped follow-up work. |
| I57 | Xcode console log cleanup, research (later) | The simulator console noise recorded in [I38](phases/I38-routine-list.md#results) is hidden for now by local Xcode console filters. Research whether each message can be removed at its source instead: "cannot add handler to 0 from 0 - dropping" from any iOS 27 navigation bar or sheet, the keyboard renderer and missing haptics file (Apple's FB18465343), keyboard prediction constraints, and "Conversion error!". Check newer Xcode and iOS releases and Apple's feedback status first. A Settings without the system navigation bar or a modal sheet would remove the first message but changes the design, so it needs the user's design review. Also find why the UI tests fail to launch on iOS 27.0. Evidence: each message's sender and trigger, what was tried, and the user's decision to fix in the app, keep the filters, or wait for Apple. |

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
| I58 | Final Help and About for the App Store, after the features are ready (user, 2026-12-09) | Help describes every feature that ships, guided Breaks included; About holds what Apple's current guidance and review expect for a local-only app (for example the app icon, version, a support link, and a privacy policy), checked against Apple's documentation first. Starts with a design review of [screens 28 and 29](design/guided-break.md#28-help); text checked with VoiceOver and at the largest text size; the UI tests cover any new pages. [I55](phases/I55-help-about.md) built the minimal versions. |
| I21 | Prepare local release notes and verification checklist (last) | Record version/build, privacy behavior, known limits, device checks, and reproducible build steps; write the changelog from Git history since 2026-11-02 Before an App Store submission, run `scripts/test.sh --allui` once: every UI test, including the accessibility audits at the default and largest text sizes that `--ui` skips (user, 2026-12-04; the default-size audit moved out of `--ui` on 2026-12-09). |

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
  - **Plain timer after I40.** The [largest-text running screen](design/screens/built/light-largest-text-focus-running.jpg) pushes the countdown below the fold. Review moving it above locked setup controls and removing the running subtitle, extra status sentence and disabled Start button.
  - Local history: completed cycles and daily totals. Needs the next `schemaVersion`, stays on the device, and is not analytics.
  - Add time to a running phase. The deadline cap would undo it unless each run saves its own length.
  - A longer Break after several cycles, still confirmed each time.
  - Keep the screen awake during Focus or a plain Break; confirm or undo an accidental Cancel; a haptic or in-app sound when alerts are denied; hours in the time display above 60 minutes.
- **System:** Shortcuts, Siri, and Action button through App Intents, reusing the I34 actions; a Control Center control; a Home Screen widget; AlarmKit alerts if I35 is a go.
- **Guidance and polish:** an Open Settings button and a later permission prompt (I18); animations between states (I23); a layered Icon Composer icon (I20); video on routine steps, after images (I50).
- **Quality:** UI tests of the full flow, now that the target exists (I28); Switch Control and Voice Control; a colour-blind check; translations into other languages, once I60 has made every text translation-ready.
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
| I38 | Settings and the routine list, authoring only: Settings (a gear) replaces × in the idle and completed header; Settings lists routines, New Break routine names one, a routine page renames or deletes it after confirming, and a damaged entry can only be removed; saved and closed when a cycle starts; no choosing until I40; UI tests split into `--ui` and `--allui` | [I38](phases/I38-routine-list.md) |
| I56 | Routine and step editor: the routine page grows into the editor (steps with timing and length, Add step, Edit to reorder and delete, swipe to delete, the total with no Break check); the step editor sheet (minutes-and-seconds wheels, Repeat from Once, Save only within the I37 bounds with the reason shown, Duplicate, Delete, a question before discarding on Cancel); step changes in `TimerStore`, refused outside idle and completed | [I56](phases/I56-routine-editor.md) |
| I55 | Help and About, minimal: a second Settings section after the routines; Help is one page on the Focus → Break cycle, alerts, and designing routines; About shows the name, the version from the bundle, and that data stays on the iPhone. Final versions are I58. Also: `scripts/test.sh --ui` now runs only the screen flows, and the accessibility audits moved to `--allui` | [I55](phases/I55-help-about.md) |
| I59 | Architecture guide for new engineers: [`architecture.md`](architecture.md) covers the code map, launch, the timer's single state and phases, screens, storage and migrations, notifications and lifecycle, Break routines, testing, each invariant with its enforcing code, and where to change what, with six Mermaid diagrams; `AGENTS.md` asks phases that change the architecture to keep it current | [I59](phases/I59-architecture-guide.md) |
| I60 | Translation-ready text: every user-visible text lives only in the String Catalogs, used through generated symbols; plurals and single-entry sentences; durations from Apple's formatters (step times in short words, spoken times with a comma); English only. `AGENTS.md` has the rule | [I60](phases/I60-translation-ready.md) |
| I61 | Approved Guided Break selection, confirmation, step and rest designs. Added shared iOS rules for long text and Dynamic Type. | [I61](phases/I61-guided-break-design-review.md) |
