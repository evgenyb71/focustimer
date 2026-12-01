# I36 Guided Break product and interaction design

Status: in review, waiting for the user's walkthrough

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
- [ ] User: walk through the screens against the example routine and a 15-minute Break; record in Results as user-reported.
- [ ] Set `Status: verified` and move the roadmap row to Completed.
- [ ] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Checks

Agent-run: relative links resolve and `git diff --check` is clean; the mockup script regenerates the same files. No `scripts/test.sh`, because no Swift or project files change; the screenshot script builds the app only to capture it.

User-reported:

1. Approve the design in the PR.
2. Walk through the wireframes and mockups with the example routine (neck, shoulders, left hand, relax) and a 15-minute Break: create the routine, select it, finish Focus, start Break from the app and from the Focus alert, follow the routine, and reach rest and completion. Also walk the failure paths: no routine, a routine longer than the Break, and a routine changed or removed before Break starts.

Stays unverified: everything about real behavior, since nothing is built; feasibility of locked or background guidance until I43.

## Design proposal

Drafted 2026-11-26; review round 1 on 2026-12-01 accepted every recommendation. Each topic keeps its options for the record. Times use the user's example: Focus 45 min, Break 15 min, and the routine "Desk stretches" with four steps taking 2 min 40 s (the shoulder repetitions at 3 s, an illustration only).

### Flow and screens

The flow at a glance, nine screens with text wireframes, and their mockups are in the design folder: [Guided Break screens](../design/guided-break.md). They follow the recommendations below.

### Topic 1: where routines are managed

| Option | For | Against |
| --- | --- | --- |
| **A. Settings sheet from a gear in the header** (recommended) | One home for routines now and for the guidance controls I41 and I42 add later; the main screen stays a timer | One more tap to reach routines |
| B. Only from the Break routine picker | No new header button | No natural place for sound, vibration, and speech settings later |
| C. A tab bar: Timer and Routines | Routines always one tap away | Changes the app's single-screen structure; a tab while a timer runs invites edits mid-run |

Recommendation: A, also reachable through Manage routines in the picker. Settings opens in idle and completed only, like the duration steppers, so a routine cannot change during its own run. I39 can revisit this.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 2: choosing a plain or guided Break and the routine

| Option | For | Against |
| --- | --- | --- |
| **A. A saved choice on the Break row, also changeable while waiting for Break** (recommended) | Set once, used every cycle; can still switch to plain when tired | Changing it while waiting is a new edit in a state where durations are locked today |
| B. A saved choice on the Break row only | Simplest; matches when durations can change | Cannot switch after Focus without cancelling |
| C. Choose each time, on "Focus complete" | Always deliberate | An extra decision every cycle; the Focus alert's OK cannot know the choice |

Recommendation: A. The choice is saved with the configuration (a saved-format change in I37). The picker lists Plain Break first, then routines by name with their length and the rest left over; routines that cannot run are shown dimmed with the reason. Durations stay locked while waiting; only the routine choice changes.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 3: what the Focus alert's OK does

| Option | For | Against |
| --- | --- | --- |
| **A. OK starts the chosen Break, guided or plain, and opens the guidance screen** (recommended) | Keeps one explicit action, as today; no new alert actions | If the routine cannot run at that moment, OK must not start a different Break silently |
| B. OK only opens the app; the user starts Break there | No risk of a surprise | Removes today's one-tap start; a behavior regression |
| C. Two actions: Start Break and Start Guided Break | Choice from the alert | Two buttons in a hidden menu, and a second category to keep in step |

Recommendation: A. The alert names the next Break, for example "Next: Desk stretches, then rest". If the chosen routine cannot run when OK arrives, Break does not start; the app opens on "Focus complete" with the reason, as in topic 4. Stale-action and cycle checks are unchanged.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 4: when no usable routine fits

| Case | Recommended behavior |
| --- | --- |
| No routines yet | The picker shows Plain Break and "Create a routine". Settings → Routines shows an empty state with Add example routine and New routine. |
| A routine with no steps | Can be saved as a draft; the picker shows it dimmed, "No steps yet". |
| Longer than the Break | The picker shows it dimmed: "Needs 18 min; Break is 15 min". If it is already chosen and the Break is shortened, the Break row warns. On "Focus complete" the button becomes "Start Plain Break", with "Change routine"; a guided Break never starts. |
| Chosen routine deleted | The choice returns to Plain Break, and the Break row says so once. |
| Chosen routine edited | The choice follows the routine; its length is recalculated before Break starts. |
| Saved routine data damaged | The timer keeps working; the choice falls back to Plain Break with the existing correction notice. Details in I37. |

Alternative for "longer than the Break": offer "Lengthen Break to 18 min" on "Focus complete". It would allow a duration change while waiting, which today is not allowed, so it is not recommended for the first version.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 5: the four extras

| Extra | What it means for the user | Cost and risks | Recommended placement |
| --- | --- | --- | --- |
| Starting example routine | "Add example routine" in the empty state creates "Desk stretches" from the user's four steps, editable and removable | Small; nothing is created without the tap, so no data is seeded on upgrade | First version, in I38 |
| Exercise library | A built-in list of steps to add to a routine, copied in and then editable | Content must be written and checked (wording, safety, VoiceOver); English only until localization; the model needs no link back if steps are copied | After the first version: new phase **I49**, after I40. Until then the example routine is the starting point |
| Images or video | A picture, or a short clip, shown with a step during guidance | Files outside UserDefaults, a new storage area with its own size limits and missing-file handling; photos come from the system picker, which needs no permission; video adds playback during Break; makes sharing heavier | Images, picked by the user: new phase **I50**, after I49. Video: Later candidates |
| Sharing routines | Send a routine as a file through the share sheet (AirDrop, Messages, Files); open one to preview and add it | A new file type in the app's settings; imported files are untrusted and need size and bounds checks; stays local, no server | New phase **I51**, after I40. Media in shared files only after I50 |

Recommendation: the example routine in the first version; the library, images, and sharing as I49 to I51 after on-screen guidance (I40), and before the sound, speech, and background phases unless the user prefers otherwise. I37 does not need to model them now; a later schema version can add fields.

Decision: recommendation accepted, round 1, 2026-12-01.

### Questions for later phases

Raised by this design and left to the owning phase:

- **I37:** whether a step has instructions besides its name; how both sides is represented; a get-ready time before the routine or each step; whether a routine can repeat to fill the Break; where the routine choice is saved.
- **I38:** reordering by drag; whether a draft with no steps is worth keeping; the total-versus-Break hint.
- **I39:** whether a run keeps a copy of the routine; what Skip and Back do to the time; editing during a run, if Settings ever opens then; Debug short minutes for steps.
- **I40:** the guidance screen's layout at the largest text sizes; whether the main screen's Break row stays visible during guidance.

### Dependencies and feasibility

Must be agreed before I37 starts: topic 2 (the routine choice is saved data), topic 4 (which invalid states the model has to represent), and whether a run keeps its own copy of the routine (I39, but it shapes the saved state).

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
- `python3 scripts/make-design-mockups.py` writes 12 SVGs, and running it again produces identical files. The text wireframes keep their box widths.
- `scripts/capture-design-screens.sh` built the Debug app and captured 14 screenshots on iPhone 17 Pro, iOS 26.5, then restored the simulator's appearance and status bar; the agent shut the simulator down afterwards. The images were checked by eye: each shows the intended state in the intended theme. They showed three mockup errors (button width, × in idle, the Start label), fixed before this record.
- No Swift, project, or test files changed, so `scripts/test.sh` was not run.

User-reported, 2026-12-01: review round 1 accepted the five recommendations ("Looks good to me for the first iterations").

Pending before `Status: verified`: the user's walkthrough of the screens against the example routine and a 15-minute Break, including the failure paths, and the Codex review of the PR.

Remaining limitations: nothing is built, so no behavior is verified; the mockups show only the light theme at the default text size; locked or background guidance stays unknown until I43.
