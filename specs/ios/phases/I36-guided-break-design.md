# I36 Guided Break product and interaction design

Status: verified

## Goal

Agree the overall Guided Break experience before any code: how the user creates and selects a routine, chooses a plain or guided Break, enters Break from the app and from the Focus alert, and what happens on the main failure paths. The result is a design record in this spec, with rough screens, that later phases build on. Nothing in the app changes.

Roadmap exit check: a user-agreed flow for creating and selecting a routine and choosing a plain or guided Break, with rough screens and the main failure paths. Dependencies and feasibility questions are identified, and the later phases are revised without deciding their internals.

## Decisions

User, 2026-11-26:

- **Screens:** text wireframes as the record, plus graphical mockup images of the key screens.
- **Process:** the agent drafts options with a recommendation for each design topic, together with the screens; the user decides in one or two review rounds before the spec is final.
- **Extras to consider for the first version:** a starting example routine built from the user's four example steps, an exercise library, images or video on steps, and sharing routines. All four are in scope for this design. Earlier roadmap text treated them as unconfirmed, so the design should say what each costs, which phase owns it, and whether it belongs in the first version or a later one; the user confirms in review.
- **Exit check:** user approval of this spec in the PR, plus a user walkthrough of the screens against the example routine and a 15-minute Break.

User, 2026-12-01:

- **Review round 1:** "Looks good to me for the first iterations." The recommendations for all five topics below are accepted; the topics may still be refined in a second round or by the phases that build them.
- **Design folder:** all mockups and wireframes live in one place, [specs/ios/design/](../design/README.md), for later reference by the user and agents, with anything else that makes it useful. The agent added a visual-language reference, a screen catalogue with a status for each screen, and, at the user's request, simulator screenshots of the built app. The screenshots showed the mockups' buttons were wrong: the app's buttons fit their label, idle shows × and is labelled Start. The mockups were corrected to match.

User, 2026-12-01, on the Codex review's three open interaction questions (each the recommended option):

- **Waiting for Break:** the picker is choose-only. Change on "Focus complete" lets the user switch between Plain Break and existing routines; Manage routines and Create a routine are not offered and the gear is hidden until the cycle ends, so routines never change mid-cycle.
- **The Focus alert's OK:** it starts Break only when the current choice is the one the alert named and that choice can run. Otherwise it starts nothing and opens "Focus complete" with the reason. An intentional Plain Break starts plain. See the [behavior table](#behavior-table-for-starting-break).
- **Launch reset:** I15's policy stays. A Focus that expired while the app was closed shows "Focus complete" once, now with the routine's reason if it cannot run; a state already waiting when the app closed resets to idle at launch with no notice, and a later OK changes nothing. See [relaunch](#relaunch-and-the-alert).

User, 2026-12-01, from the walkthrough (see [Walkthrough](#walkthrough) in Results for each screen):

- **Scope of routines:** Guided Break routines are short and fit inside a Break. A long session such as an 18-minute "Morning mobility" belongs in an exercise app, which FocusTimer is not. Future examples, library content, and designs use short routines.
- **Design review before building:** every phase that builds or changes a screen or flow starts by reviewing its designs with the user and either approves them as they are, updates them, or redesigns them, and records which. Several I36 screens are now marked Revisit and must be redesigned in their phase.
- **Settings and the main screen need their own design phase (I52):** in idle the header should offer Settings instead of × (there is nothing to cancel); the routine line should be hidden when Plain Break is chosen; Settings becomes a general screen in which Break routine is one item, with room for Help and About.
- **Example routine:** "Add example routine" should not be a main action, since users will create their own routines almost always. It may become help or a note; an example or demo feature gets its own phase (I53) instead of being part of I38.
- **Step timing needs design first:** counted repetitions have no known duration (the user counts, the timer only clicks), and holds are timed separately. I37 designs this with the user before any model is built.
- **Guidance screens need redesign:** the step screen is too complicated, and the user sees no need for Back and Skip; rest should be simpler, close to today's plain countdown. Whether the "routine longer than the Break" screen is needed at all is reviewed in I40.

Agent decisions, open to revision:

- **Mockup images:** SVG files drawn by [make-design-mockups.py](../../../scripts/make-design-mockups.py), which uses only Python's standard library and the light palette, one per screen plus overview boards, each labelled as a mockup. They show intent, not final visuals. The script is not part of the build, like `make-app-icon.swift`. No Swift or project files change.
- **Sharing:** must stay local, with no account, server, or sync, for example a file through the system share sheet. If a design option needs more, it goes back to the user as a boundary change.
- **Media:** whether images or video are bundled, picked by the user, or both is a design option to compare, including storage size and what happens when a file is missing.

## Non-goals

- Implementation, prototypes in the app, or changes to Swift, project, or test files.
- Settling internals owned by later phases: the step data model and timing fields (I37), editor details (I38), exact pause, skip, and back rules (I39), cue and speech behavior (I41, I42), and any background mechanism (I43, I44).
- Changing current behavior or the invariants in the mission.

## Plan

Tick an item only when it is done.

- [x] Draft the overall flow: where routines are managed, how plain or guided Break and a routine are chosen, the in-app and Focus-alert entry to Break, and Break completion.
- [x] Draft options with a recommendation for each I36 topic: Settings and routine management, plain or guided selection, the Focus alert's OK, and no usable routine (none, empty, longer than the Break, changed or removed).
- [x] Assess the four extras: what each means for the user, cost, dependencies, owning phase, and first version or later.
- [x] Write text wireframes for each key screen and failure path.
- [x] Produce graphical mockup images of the key screens and link them here.
- [x] List dependencies and feasibility questions, including those for I43, and anything that must be decided before I37.
- [x] User review, round 1; record decisions. Round 2 if needed.
- [x] Move the mockups and wireframes into the design folder, with a screen catalogue and the visual language.
- [x] Revise the later roadmap rows and design topics to match, without deciding their internals; place the extras in phases or Later candidates.
- [x] Update the mission's Guided Break section with the agreed direction, still marked as not built.
- [x] Check links and `git diff --check`; record in Results.
- [x] User: walk through the screens against the example routine and a 15-minute Break; record in Results as user-reported.
- [x] Track the walkthrough feedback: screen statuses, a design-review step in every phase that builds a screen, new design phases I52 and I53, and the scope of routines.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Checks

Agent-run: relative links resolve and `git diff --check` is clean; the mockup script regenerates the same files. No `scripts/test.sh`, because no Swift or project files change; the screenshot script builds the app only to capture it.

User-reported:

1. Approve the design in the PR.
2. Walk through the wireframes and mockups with the example routine (neck, shoulders, left hand, relax) and a 15-minute Break: create the routine, select it, finish Focus, start Break from the app and from the Focus alert, follow the routine, and reach rest and completion. Also walk the failure paths: no routine, a routine longer than the Break, a routine changed or removed before Break starts, changing the choice while waiting (screen 11), and the Focus alert's OK cases in the behavior table, including relaunch.

Stays unverified: everything about real behavior, since nothing is built; feasibility of locked or background guidance until I43.

## Design proposal

Drafted 2026-11-26; review round 1 on 2026-12-01 accepted every recommendation. Each topic keeps its options for the record. Times use the user's example: Focus 45 min, Break 15 min, and the routine "Desk stretches" with four steps taking 2 min 40 s (the shoulder repetitions at 3 s, an illustration only).

### Flow and screens

The flow at a glance, eleven screens with text wireframes, and their mockups are in the design folder: [Guided Break screens](../design/guided-break.md). They follow the decisions below. Screen IDs such as `guided-break/07-step-running` are stable; use them to refer to a screen.

### Topic 1: where routines are managed

| Option | For | Against |
| --- | --- | --- |
| **A. Settings sheet from a gear in the header** (recommended) | One home for routines now and for the guidance controls I41 and I42 add later; the main screen stays a timer | One more tap to reach routines |
| B. Only from the Break routine picker | No new header button | No natural place for sound, vibration, and speech settings later |
| C. A tab bar: Timer and Routines | Routines always one tap away | Changes the app's single-screen structure; a tab while a timer runs invites edits mid-run |

Recommendation: A, also reachable through Manage routines in the picker. Settings opens in idle and completed only, like the duration steppers, so a routine cannot change during its own run. I39 can revisit this.

Decision: recommendation accepted, round 1, 2026-12-01. Walkthrough: Settings becomes a general screen with Break routine as one item, plus Help and About, designed in I52. After the Codex review: while waiting for Break the picker is choose-only (screen `guided-break/11-picker-while-waiting`), with no Manage routines or Create a routine, so Settings is never reachable mid-cycle.

### Topic 2: choosing a plain or guided Break and the routine

| Option | For | Against |
| --- | --- | --- |
| **A. A saved choice on the Break row, also changeable while waiting for Break** (recommended) | Set once, used every cycle; can still switch to plain when tired | Changing it while waiting is a new edit in a state where durations are locked today |
| B. A saved choice on the Break row only | Simplest; matches when durations can change | Cannot switch after Focus without cancelling |
| C. Choose each time, on "Focus complete" | Always deliberate | An extra decision every cycle; the Focus alert's OK cannot know the choice |

Walkthrough: the routine line is hidden when Plain Break is chosen, and where the choice is made (the Break row or Settings) is redesigned in I52; the saved choice and the waiting-state rule stand.

Recommendation: A. The choice is saved with the configuration (a saved-format change in I37). The picker lists Plain Break first, then routines by name with their length and the rest left over; a routine that cannot run dims its control and name, with the reason at full contrast. The choice can change in idle, completed, and while waiting, not while a timer runs. Durations stay locked while waiting; only the routine choice changes.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 3: what the Focus alert's OK does

| Option | For | Against |
| --- | --- | --- |
| **A. OK starts the chosen Break, guided or plain, and opens the guidance screen** (recommended) | Keeps one explicit action, as today; no new alert actions | If the routine cannot run at that moment, OK must not start a different Break silently |
| B. OK only opens the app; the user starts Break there | No risk of a surprise | Removes today's one-tap start; a behavior regression |
| C. Two actions: Start Break and Start Guided Break | Choice from the alert | Two buttons in a hidden menu, and a second category to keep in step |

Recommendation: A. The alert names the next Break, for example "Next: Desk stretches, then rest". If the chosen routine cannot run when OK arrives, Break does not start; the app opens on "Focus complete" with the reason, as in topic 4. Stale-action and cycle checks are unchanged.

Decision: recommendation accepted, round 1, 2026-12-01. After the Codex review: OK starts Break only if the current choice still matches what the alert named and can run, as the table below sets out.

### Topic 4: when no usable routine fits

| Case | Recommended behavior |
| --- | --- |
| No routines yet | The picker shows Plain Break and "Create a routine". Settings → Routines shows an empty state with Add example routine and New routine. |
| A routine with no steps | Can be saved as a draft; the picker shows it dimmed, "No steps yet". |
| Longer than the Break | The picker shows it dimmed: "Needs 18 min; Break is 15 min". If it is already chosen and the Break is shortened, the Break row warns. On "Focus complete" the button becomes "Start Plain Break", with "Change routine"; a guided Break never starts. |
| Chosen routine deleted | The choice returns to Plain Break, and the Break row says so once. Only possible in idle or completed, since Settings is closed otherwise. |
| Chosen routine edited | The choice follows the routine; its length is recalculated before Break starts. Only possible in idle or completed. |
| Saved routine data damaged | The timer keeps working; the choice falls back to Plain Break with the existing correction notice. Details in I37. |

Alternative for "longer than the Break": offer "Lengthen Break to 18 min" on "Focus complete". It would allow a duration change while waiting, which today is not allowed, so it is not recommended for the first version.

Decision: recommendation accepted, round 1, 2026-12-01.

### Behavior table for starting Break

Observable behavior for I37 and I40. How the app remembers what the alert named (for example alongside the cycle ID the alert already carries) is theirs to decide. "Named" means the choice when Focus started and the alert was scheduled. The choice cannot change while Focus runs, and Settings is closed from Focus start to the end of the cycle, so a mismatch arises only from a change while waiting or from a recovery fallback.

| Situation | Start in the app ("Focus complete") | Focus alert's OK |
| --- | --- | --- |
| Plain Break chosen on purpose, and named | Start Break: plain | Starts a plain Break |
| A routine named and still chosen, and it can run | Start Guided Break | Starts the guided Break and opens the guidance screen |
| The named routine is still chosen but now has no steps or is longer than the Break (for example after a recovery repair) | Only Start Plain Break, with the reason and Change routine | Starts nothing; opens "Focus complete" with the reason |
| The named routine was lost to damaged data, so the choice fell back to Plain Break | Start Break: plain, with the correction notice | Starts nothing, because the choice no longer matches; opens "Focus complete" with the notice |
| While waiting, the user switched to another routine or to Plain Break, after the alert named the earlier choice | Starts the new choice, if it can run | Starts nothing; opens "Focus complete" showing the current choice |
| While waiting, the user switched from Plain Break to a routine | Start Guided Break | Starts nothing; opens "Focus complete" |
| A stale cycle, a repeated OK, or an OK after the launch reset | Not applicable | Changes nothing, as today |

### Relaunch and the alert

The launch reset from I15 is unchanged.

| How the app was closed | At launch | Focus alert's OK afterwards |
| --- | --- | --- |
| Focus still running, and it expired while the app was closed | "Focus complete" once, as today; if the chosen routine cannot run, it shows the reason and only Start Plain Break | If OK is what launched the app, the launch rules apply first, then the table above: Break starts only if the choice matches and can run, otherwise the app stays on "Focus complete" with the reason |
| Already waiting for Break when it closed | Idle, keeping the durations and the routine choice; no notice | Changes nothing |
| Guided Break running when it closed | Restored from the one Break deadline; which step shows is I39's recovery design | Not applicable |

### Topic 5: the four extras

| Extra | What it means for the user | Cost and risks | Recommended placement |
| --- | --- | --- | --- |
| Starting example routine | "Add example routine" in the empty state creates "Desk stretches" from the user's four steps, editable and removable | Small; nothing is created without the tap, so no data is seeded on upgrade | First version, in I38 |
| Exercise library | A built-in list of steps to add to a routine, copied in and then editable | Content must be written and checked (wording, safety, VoiceOver); English only until localization; the model needs no link back if steps are copied | After the first version: new phase **I49**, after I40. Until then the example routine is the starting point |
| Images or video | A picture, or a short clip, shown with a step during guidance | Files outside UserDefaults, a new storage area with its own size limits and missing-file handling; photos come from the system picker, which needs no permission; video adds playback during Break; makes sharing heavier | Images, picked by the user: new phase **I50**, after I49. Video: Later candidates |
| Sharing routines | Send a routine as a file through the share sheet (AirDrop, Messages, Files); open one to preview and add it | A new file type in the app's settings; imported files are untrusted and need size and bounds checks; stays local, no server | New phase **I51**, after I40. Media in shared files only after I50 |

Walkthrough: the example routine is no longer a first-version main action; an example or demo feature is its own phase, I53. The library holds only short Break exercises.

Recommendation: the example routine in the first version; the library, images, and sharing as I49 to I51 after on-screen guidance (I40), and before the sound, speech, and background phases unless the user prefers otherwise. I37 does not need to model them now; a later schema version can add fields.

Decision: recommendation accepted, round 1, 2026-12-01.

### Questions for later phases

Raised by this design and left to the owning phase:

- **I37:** whether a step has instructions besides its name; how both sides is represented; a get-ready time before the routine or each step; whether a routine can repeat to fill the Break; where the routine choice is saved.
- **I38:** reordering by drag; whether a draft with no steps is worth keeping; the total-versus-Break hint.
- **I39:** whether a run keeps a copy of the routine; what Skip and Back do to the time; editing during a run, if Settings ever opens then; Debug short minutes for steps.
- **I40:** the guidance screen's layout at the largest text sizes; whether the main screen's Break row stays visible during guidance.

### States still to draw, for I39 and I40

The eleven screens cover the main flow. These states need a screen or an annotated variant in the phase that owns them; none is decided here, and Back and Skip on screens 7 and 8 are illustrative until I39 sets their effect on the fixed Break.

| State | What the screen must make clear | Owner | Open question |
| --- | --- | --- | --- |
| Guidance paused | Paused, the step and repetition, both remaining times frozen, Resume | I40, rules I39 | Does a paused hold continue or restart on Resume? |
| Side change in a both-sides step | Which side, and that the side changed | I40, model I37 | Is there a gap between sides, and does it use Break time? |
| Gap between repetitions | That it is a gap, and the time to the next repetition | I40, rules I39 | Do Skip and Back count a gap as part of the repetition? |
| Get-ready time, if I37 adds it | What is about to start and in how long | I40, model I37 | Before the routine only, or before each step? |
| Return from another app or the Lock Screen | The step derived from the one Break deadline; no missed cue replayed | I39 | How are missed steps shown? |
| Relaunch during a guided Break | The same, from saved progress | I39 | Does a run keep its own copy of the routine? |
| Routine ends exactly at the Break's end, or Skip with no spare time | Straight to "Cycle complete" | I39 | What does Skip do on the last step with no rest left? |

### Accessibility and theme handoff

The mockups use the light theme at the default text size, which is enough for this phase. The phases that build the screens check:

- **I38:** long user-written routine and step names wrap rather than being cut off; the largest text size; dark mode; VoiceOver reads each step with its timing; validation messages are readable.
- **I40:** VoiceOver announces the selected routine and why an unavailable one cannot be chosen, with the reason at full contrast while the control is dimmed; the guidance screen's step, repetition, side, and both times have labels; long names; the largest text size; dark mode.
- **Both:** new screens join the accessibility audit, with the [audit's limits](../design/visual-language.md#accessibility) in mind.

### Dependencies and feasibility

Must be agreed before I37 starts: topic 2 (the routine choice is saved data), topic 4 and the behavior table (which invalid states the model has to represent, and what the alert named), and whether a run keeps its own copy of the routine (I39, but it shapes the saved state).

Questions for I43, the locked and background experiment, to answer with Apple's current documentation and a real iPhone:

- Can scheduled local notifications carry step cues while locked? A routine of 10 repetitions on both sides, several steps long, can exceed the 64 pending requests iOS keeps, and alert sounds are limited to 30 seconds.
- How would Pause, Skip, and Back cancel and replace those requests while the phone is locked, if the user cannot reach the controls? A Live Activity with buttons (I34) may be needed.
- Is spoken guidance in the background allowed, which needs an audio background mode and a reason App Review accepts, and how does it mix with other audio?
- Do Focus modes and silent mode suppress step cues, and does a time-sensitive interruption level need an entitlement?
- Can a Live Activity show the current step without a push server, given how often steps change?

Sequence check: the roadmap order holds (I47, I37, I38, I39, I48, I40, then cues). The new phases I49 to I51 fit after I40; they do not block cues.

## Results

Agent-run, 2026-12-01:

- Every relative link and image path in the changed Markdown files resolves, including heading anchors (10 files checked by a script); `git diff --check` is clean.
- `python3 scripts/make-design-mockups.py` writes 12 SVGs (14 after the review fixes below), and running it again produces identical files. The text wireframes keep their box widths.
- `scripts/capture-design-screens.sh` built the Debug app and captured 14 screenshots on iPhone 17 Pro, iOS 26.5, then restored the simulator's appearance and status bar; the agent shut the simulator down afterwards. The images were checked by eye: each shows the intended state in the intended theme. They showed three mockup errors (button width, × in idle, the Start label), fixed before this record.
- No Swift, project, or test files changed, so `scripts/test.sh` was not run.

User-reported, 2026-12-01: review round 1 accepted the five recommendations ("Looks good to me for the first iterations").

Pending before `Status: verified`: the user's walkthrough of the screens against the example routine and a 15-minute Break, including the failure paths, and the Codex review of the PR.

Remaining limitations: nothing is built, so no behavior is verified; the mockups show only the light theme at the default text size; locked or background guidance stays unknown until I43.

### Review

Codex review of the PR, posted 2026-12-01: the first-iteration direction is sound, with three interaction ambiguities to resolve before verifying, four design corrections, and three design-folder conventions. All ten were addressed:

1. **Managing routines while waiting.** User decision: the picker is choose-only while waiting. New screen `guided-break/11-picker-while-waiting`; topic 1, the mission, and the roadmap updated.
2. **Intentional Plain Break versus a fallback, and stale alert content.** User decision: OK starts Break only if the current choice matches what the alert named and can run. Added the [behavior table](#behavior-table-for-starting-break) for I37 and I40, leaving the representation to them.
3. **Launch reset.** User decision: I15's reset stays. Added [relaunch and the alert](#relaunch-and-the-alert); the mission says so.
4. **State checklist.** Added [states still to draw](#states-still-to-draw-for-i39-and-i40) with owners and open questions; Back and Skip are marked illustrative.
5. **Screen 7 timing.** Changed 13:58 to 14:48 (12 seconds into the routine) in the mockup and wireframe, with the arithmetic as an annotation.
6. **Annotations.** Phase IDs and design notes moved out of the phones into notes below them and into each screen's text. Settings' empty state became its own screen, `guided-break/10-settings-empty`.
7. **Accessibility and theme handoff.** Added [handoff checks](#accessibility-and-theme-handoff) for I38 and I40, referenced from the roadmap rows. An unavailable routine now dims only its control and name; the reason stays at full contrast.
8. **Stable IDs and per-screen status.** Each screen has an ID (`guided-break/NN-name`) and its own status line, and the catalogue matches it. The README defines the IDs.
9. **Revisions.** The design README explains how to keep a replaced design (`NN-name.<phase>.svg`, marked Superseded by its replacement) and to record which design a built screen implemented. Commit hashes are not used, as the working agreement asks.
10. **Accessibility evidence.** The visual-language page now states the audit's limits: the anonymous-contrast allowance and contrast skipped on scrolled screenfuls. It points to I28 and I30.

Agent-run after the fixes, 2026-12-01: 14 SVGs regenerate identically and parse as XML; every relative link, image path, and heading anchor in the changed Markdown resolves; the wireframes keep their box widths; the capture script passes `zsh -n`; `git diff --check` is clean. Two boards and two single screens were checked by eye. The screenshots were not recaptured, because the app did not change.

The user's walkthrough is still pending, and it now includes screens 10 and 11 and the behavior table.

### Walkthrough

User-reported, 2026-12-01: the user walked through screens 1 to 11 with the example routine and a 15-minute Break and gave the notes below, then judged the rest not worth reviewing in detail at this stage. The overall flow, the behavior table, and the relaunch rules stand; the screens marked Revisit are redesigned in the phase named before they are built. The design folder records each status.

| Screen | User's note | Outcome | Where |
| --- | --- | --- | --- |
| 1 Main screen | Settings instead of × in idle, since there is nothing to cancel; hide the routine line in Plain mode | Revisit | I52 designs, I38 builds the header change |
| 2 Routine picker | Settings becomes a general screen with Break routine as one item, plus Help or About | Revisit | I52 |
| 3 Settings | Routines are short Break routines; "Morning mobility" belongs in an exercise app | Revisit; scope recorded in the mission | I52, I38 |
| 4 Routine editor | Not reviewed in detail | Agreed, with the design review in I38 | I38 |
| 5 Step editor | Does not make sense: counted repetitions have no known duration, and holds are timed separately | Revisit; design before implementing | I37, then I38 |
| 6 Focus complete | Fine for now | Agreed | I40 |
| 7 A step running | Too complicated; Back and Skip probably not needed | Revisit; design before implementing | I39, I40 |
| 8 Rest | Needs to be simpler, close to today's plain countdown | Revisit | I40 |
| 9 Routine too long | Fine for now, but review whether it is needed at all | Agreed; need reviewed in I40 | I40 |
| 10 Settings, empty | "Add example routine" is rarely used; make it help or a note, or a separate demo feature | Revisit | I52, I53 |
| 11 Picker while waiting | Fine | Agreed | I40 |

Later: [I52](I52-settings-design.md) redesigned screens 1, 2, 3, and 10 and added 15 and 16.

### Verification

User, 2026-12-01: verified I36 with the walkthrough outcome above. The overall experience, the behavior table, and the relaunch rules are the baseline for later phases; screens marked Revisit are redesigned in their phases, each of which starts with a design review.

Codex re-review of the follow-up, posted 2026-12-01: the earlier findings are addressed, with no new blocking findings, and the design is accepted as the first-iteration baseline. The walkthrough changes came after that re-review and are documentation only.

Remaining limitations: nothing is built, so no behavior is verified; seven screens await redesign; the mockups show only the light theme at the default text size; locked or background guidance stays unknown until I43.
