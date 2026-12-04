# I52 Settings and main-screen design

Status: verified

## Goal

Redesign, with the user, the screens the I36 walkthrough sent back: the main screen with a routine chosen (`guided-break/01`), the Break routine picker (`02`), Settings with routines (`03`), and Settings with no routines (`10`). Settings becomes a general screen: the routine list, where the Break routine is chosen, with Help and About. In idle the header offers Settings instead of ×, the routine line is hidden when Plain Break is chosen, and "Add example routine" stops being a main action. Docs only: nothing in the app changes. I38 builds the header change and Settings.

Roadmap exit check: `01`, `02`, `03`, and `10` are redesigned with the user, the decisions are recorded, and the design folder is updated. The user approves each screen in the PR, and the phase records each one as approved, updated, or redesigned.

## Decisions

User, 2026-12-04:

- **Where the choice is made:** in Settings, the routine list itself (round 1, below). When a routine is chosen, the main screen's routine line opens the same picker. While waiting for Break, Change on "Focus complete" still opens the choose-only picker (`11`, Agreed, unchanged).
- **Help and About:** placeholders only. Settings shows a Help row and an About row. Their content and building them are a new phase, **I55**, added to the roadmap after I38 (user, 2026-12-04); no design for them is part of I52.
- **Empty state (`10`):** a New Break routine button and the Help row only. No explanation text and no example action, since that information would be used once. Demo routines stay in I53.
- **Review:** as in I36 and I37, the agent drafts options with a recommendation and redrawn mockups, the user decides in review rounds, and then approves each screen in the PR.

Agent decisions, open to revision:

- **Header by phase:** Settings (gear) in idle and completed, where Settings may open. × in Focus, Break, paused, and waiting for Break, as today; completed keeps no ×, as today. The gear and × never appear together.
- **Plain mode:** with Plain Break chosen, the Break row shows only the duration, as today. The main screen in Plain mode is therefore today's screen with the gear in place of ×, and needs no new mockup beyond a note.
- **Examples:** redesigned screens use short routines only, such as "Desk stretches" (3:20, the I37 timing), and drop "Morning mobility".
- **Unavailable routines:** only the main screen checks (round 2). In its picker a routine that cannot run is disabled, with the name dimmed and the reason at full contrast, as I36 set out. A routine chosen in Settings that cannot run stays chosen and shows screen 16's line.
- **None wording:** the Plain Break row reads "None" in Settings (the user's word), with "Plain Break, countdown only" under it, and the picker uses the same row so the two lists match.

## Non-goals

- Swift, project, or test changes. Building the header, Settings, and picker (I38, I40).
- The content of Help and About.
- The routine and step editors (`04`, `12`, `13`; I38), guidance screens (I39, I40), demo routines (I53), and guidance settings (I41, I42).

## Plan

Tick an item only when it is done.

- [x] Draft the options with a recommendation for each topic: the general Settings layout (Break routine, routines, Help, About, room for guidance later), the Break routine row and picker, the main screen's routine line and header, and the empty state.
- [x] Redraw `01`, `02`, `03`, and `10` (text wireframes and mockups) and add any new screen the design needs, as Proposed.
- [x] User review, round 1; record the decisions. Round 2 if needed (round 2 done).
- [x] Record each screen as approved, updated, or redesigned; update its status, entry, and catalogue row in the design folder, and the I36 links that point to it.
- [x] Add I55, Help and About, to the roadmap after I38.
- [x] Update the mission's Guided Break section and the roadmap (I38, I40, and I53 rows and design topics) to match the approved design.
- [x] Regenerate the mockups, check links and `git diff --check`; record in Results.
- [x] User: approve each screen; record in Results as user-reported.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Design proposal

Round 1, drafted 2026-12-04, decided the same day; the round 1 decisions follow each topic. Each screen is redrawn as Proposed in the [design folder](../design/guided-break.md). The I36 drawings of 1, 2, 3, and 10 are kept as `.I36` versions there. Screens 6 and 11 (Agreed) are unchanged and still show I36's 2:40 example; I40 updates them when it reviews them.

### Topic 1: Settings layout

| Option | For | Against |
| --- | --- | --- |
| **A. One sheet with three groups: Break (the Break routine row), Routines (the list and New routine), then Help and About** (recommended) | Everything about routines in one place; one tap to the choice; few rows, so no extra levels | The sheet grows as guidance settings arrive (I41, I42), which can then become their own group |
| B. Top-level rows only: Break routine ›, Routines ›, Help ›, About › | Shortest top level; scales to many settings | One more tap to see or edit any routine |
| C. Routines list with a checkmark on the chosen one, no separate Break routine row | One list | Tapping a row would mean both "choose" and "edit"; Plain Break does not fit a list of routines |

Recommendation: A. Screen 3.

Decision, round 1 (user): none of the three as drawn. One list with two sections, **Routines**, then **Help and About**. Routines starts with **None**, which is not editable but can carry the checkmark; each routine can be chosen (checkmark) or edited. The choose and edit controls must follow Apple's Human Interface Guidelines, and I38 checks them against the current guidelines at its design review. Agent's application: the Wi-Fi list pattern, where tapping a row moves the checkmark on the left and an info button (ⓘ) on the right opens the routine for editing; New Break routine ends the section. The objection to option C (one tap meaning both choose and edit) is answered by giving editing its own control. Screen 3 redrawn.

Decision, round 2 (user, the same day): Settings is only for designing routines and makes no checks on whether a routine fits the Break or can run. Any routine can be chosen or edited there; rows show facts such as steps and length. Checks happen only on the main screen: the routine line (screen 16), its picker, which disables a routine that cannot run, and starting Break. The intended path is to design a routine first and set the Break length afterwards. Screen 3 updated; screen 4's fit line is left for I38 to drop.

### Topic 2: The Break routine picker

| Option | For | Against |
| --- | --- | --- |
| **A. Choose only, the same list from Settings › Break routine (a page) and from the main screen's routine line (a sheet); choosing takes effect at once** (recommended) | One way to manage routines (Settings) and one way to choose; matches screen 11, which is already choose only | Creating a routine from the main screen takes the gear, then New routine |
| B. Keep I36's Manage routines row in the sheet | A shortcut to editing | Two paths into management, and a sheet that opens Settings over itself |

Recommendation: A. Screen 2. An unavailable routine keeps I36's rule: its control and name are dimmed, its reason is not. The example shows a routine with no steps rather than a long one, since routines are short.

Decision, round 1 (user): A, agreed. With topic 1's list there is no separate Settings › Break routine page: the picker is the Settings list without its edit buttons, using checkmarks instead of I36's radio circles. Screen 2 updated to match.

### Topic 3: The main screen's routine line and header

| Option | For | Against |
| --- | --- | --- |
| **A. Name and length ("Desk stretches · 3 min 20 s"); when the routine cannot run, the name and reason in amber ("Desk stretches needs 3 min 20 s")** (recommended) | The length explains whether it fits before Focus starts; the problem is visible before Focus, not only at Focus complete | A slightly longer line |
| B. Name only | Shortest | A routine that will not fit is discovered only at Focus complete |
| C. Name and the rest it leaves ("11 min 40 s rest") | Shows the Break's shape | The number changes with the Break duration, which is noisier to read |

Recommendation: A. Screens 1 and 16. The header follows the decision above: Settings in idle and completed, × while a timer runs or waits for Break. Screen 15 shows Plain mode, which is today's idle screen with Settings in place of ×.

Decision, round 1 (user): A, agreed. Screens 1, 15, and 16 unchanged.

### Topic 4: Settings with no routines

From the user's direction: a New routine button and the Help link, nothing else. Two smaller points:

| Point | Recommendation | Alternative |
| --- | --- | --- |
| The Help link | The Help row in the last group is the link; nothing is repeated in the Routines group | A second "Help" link under New routine |
| The Break routine row | Hidden until a routine exists, since Plain Break would be the only choice | Shown, with Plain Break as its only option |

Screen 10.

Decision, round 1 (user): no extra Help link for now; the button is renamed **New Break routine**, here and at the end of the list on screen 3. With topic 1's list, None is not listed until a routine exists. Screen 10 updated.

### Screens to review

Each outcome is relative to the I36 design. The user approved all six on 2026-12-04, after round 2.

| Screen | What to check | Outcome |
| --- | --- | --- |
| [15 Main screen, Plain Break](../design/guided-break.md#15-main-screen-plain-break) (new) | Settings replaces × in idle and completed; no routine line in Plain mode | Approved (new screen) |
| [1 Main screen, routine chosen](../design/guided-break.md#1-main-screen-idle-routine-chosen) | Gear only; the routine line's wording; it opens the picker | Redesigned |
| [16 Main screen, routine cannot run](../design/guided-break.md#16-main-screen-chosen-routine-cannot-run) (new) | The amber line and its reason; whether this state is needed on the main screen | Approved (new screen) |
| [2 Break routine picker](../design/guided-break.md#2-break-routine-picker) | Choose only, no Manage routines; the Settings list without edit buttons; checkmarks; None; disables a routine that cannot run | Redesigned |
| [3 Settings with routines](../design/guided-break.md#3-settings-with-routines) | One list: None, routines with checkmark and ⓘ, New Break routine; then Help and About; no fit checks | Redesigned, to the user's layout |
| [10 Settings, no routines yet](../design/guided-break.md#10-settings-no-routines-yet) | Only New Break routine, Help, and About | Redesigned |

## Checks

Agent-run: `python3 scripts/make-design-mockups.py` regenerates every mockup identically on a second run; relative links and heading anchors resolve; `git diff --check` is clean. No Swift or project files change, so neither `scripts/test.sh` nor `scripts/test.sh --ui` runs, and the built app screens are not recaptured.

User-reported: each redesigned screen approved in the PR, and the review-round decisions.

Stays unverified: all behavior, since nothing is built; the mockups show the light theme at the default text size only.

## Results

User-reported, 2026-12-04: review round 1 decided the topics (topic 1 replaced by the user's one-list layout with checkmarks and an edit control; topics 2 and 3 agreed; topic 4 with no extra Help link and the button renamed New Break routine). Round 2 removed every check against the Break from Settings, leaving them to the main screen. The user then approved all six screens: 15 and 16 as new screens, and 1, 2, 3, and 10 as redesigns of their I36 versions. The approval was given in this session before the PR, and the PR shows the same design.

Agent-run, 2026-12-04: `python3 scripts/make-design-mockups.py` writes 21 SVGs, and a second run into another folder produces identical files. The I36 drawings of 1, 2, 3, and 10 are kept as `.I36` copies, which the script never writes. Every relative link and heading anchor in the changed Markdown resolves. The text wireframes keep their box width, and `git diff --check` is clean. No Swift or project files changed, so neither `scripts/test.sh` nor `scripts/test.sh --ui` ran, and the built app screens were not recaptured.

Follow-ups recorded elsewhere:
- I38 checks the Settings list's choose and edit controls against the current Apple Human Interface Guidelines, and drops screen 4's fit line.
- I40 aligns screen 11 with the checkmark list and None, and updates the 2:40 examples on screens 6 and 11.
- I55 designs and builds Help and About.

Remaining limitations: nothing is built, so no behavior is verified. The mockups show only the light theme at the default text size.

### Review

Codex review of the PR, posted 2026-12-04: supports the flow. Settings creates, edits, and chooses routines, the main screen checks Break suitability, None is today's plain timer, and Focus, Break confirmation, alert matching, and the I15 relaunch rule all stay in force. One finding, fixed:

- **[P2] Usable behavior between I38 and I40.** I38 builds the Settings checkmark, but guided execution comes in I39, and the main-screen checks and alert enforcement come in I40. An intermediate build could show a routine as chosen while Start Break runs only a countdown. Fixed: I38's roadmap row now has a rollout gate. Choosing a routine must not suggest a working guided Break before one exists, so I38 either ships authoring only, with selection unavailable, or brings the dependent behavior forward, agreed when I38 starts. Screen 3 points to the gate. The same finding noted that screen 2 still listed "I38 (from Settings)" as a builder. With selection now part of screen 3's list, only the main screen opens screen 2, so it is built by I40 alone, in its entry and the catalogue.

Its handoff notes, recorded in the roadmap's design topics, belong to later phases:

- **I38:**
  - Settings stops allowing routine changes as soon as the phase leaves idle and completed, even while open, with an agreed policy for unsaved edits.
  - "No checks" covers only Break fit; I37's field validation still applies when saving a step.
  - A damaged saved routine gets a recovery or remove path that keeps its raw data.
  - A choice is saved at once and survives dismissing Settings and relaunching.
- **I40:** the picker cannot change the choice while a timer runs or is paused. Tests cover choosing and relaunching, deleting the chosen routine, switching from None while waiting, and changing the choice before an older alert's OK.

Agent-run after the fix, 2026-12-04: every relative link and heading anchor in the changed Markdown resolves, and `git diff --check` is clean. No mockup changed.
