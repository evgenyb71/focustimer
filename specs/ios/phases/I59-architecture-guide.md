# I59 System architecture guide

Status: planned

## Goal

Write one guide that a new engineer can read in about 30 to 40 minutes and come away understanding the iOS app well enough to change any part of it safely. It is written from the code and checked against it, not copied from older specs. Docs only: no app, test, or project change.

Roadmap exit check: every type, file, and flow the guide names exists in the code; its links resolve; the user reads it and agrees it explains the system.

## Decisions

User, 2026-12-09:

- **Location:** a new `specs/ios/architecture.md`. `tech-stack.md` keeps the stack and its short source map and links to the guide, so each document has one job. The mission and `AGENTS.md` link to it too.
- **Depth:** about a 30 to 40 minute read. It covers every major type, flow, and invariant, with diagrams and links into the code, but it is not a line-by-line walkthrough.
- **Diagrams:** Mermaid inside the Markdown, which GitHub renders, kept as text so later phases can update them easily.
- **Checks:** the user reads the guide and agrees it explains the system, and also takes a short quiz: questions that only the guide answers, such as what happens when the Focus alert's OK arrives after a relaunch reset. Codex reviews the PR for accuracy.

Agent decisions, open to revision:

- **Contents:**
  - the app's purpose in two lines, the source layout, and how the main types relate;
  - `TimerStore` as the single owner of timer state, and the phase state machine: idle, Focus, waiting for Break, Break, completed, pause, cancel, and cycle IDs;
  - the screen map and navigation: the main screen, Settings, the routine and step editors, Help and About;
  - data and storage: the saved records, `SavedRecords`, schema versions and migrations, damaged-data recovery, the launch reset, and deadline-based recovery;
  - notifications and the app lifecycle: scheduling, alert actions, activation and reconcile, the injected clock, and Debug short minutes;
  - the routine model: routines, steps, segments, the routine choice, and what the Focus alert named;
  - the test layout: unit tests, UI flows, `--ui` and `--allui`, seeding through launch arguments, and the test doubles;
  - the invariants, each with the code that enforces it;
  - a "where to change what" section for common tasks.
- **Keeping it current:** `AGENTS.md` gains a rule that a phase that changes the architecture updates the guide in its Record step.
- **Planned parts:** guided Break execution and the later phases are mentioned only as planned, with links to the roadmap; the guide describes the code as it is.

## Non-goals

- Any change to app code, tests, or the project.
- Documenting the frozen Chrome extension.
- Translation-ready text (I60) and planned Guided Break behavior beyond a pointer.

## Plan

Tick an item only when it is done.

- [x] Read the app and test sources end to end and outline the guide.
- [x] Write the guide with Mermaid diagrams for the state machine, the screen map, and the data flow, and relative links into the code.
- [x] Add the "where to change what" section and the invariant-to-code table.
- [x] Verify every named type, file, method, and flow against the code, and check every link and Mermaid block.
- [x] Link the guide from `tech-stack.md`, the mission, and `AGENTS.md`, and add the rule that keeps it current.
- [x] Write the quiz questions, with answers held back for checking.
- [ ] User: read the guide and take the quiz; record in Results as user-reported.
- [ ] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and recheck the affected parts.

## Quiz

Answer from the [architecture guide](../architecture.md), without reading the code. The agent keeps the answers until you have replied, then records both here.

1. The Focus alert arrives while the app is closed. You open the app with a plain tap, see "Focus complete", and quit the app from the app switcher. Later you choose OK on the same alert. What happens, and why?
2. Break was running with its deadline in five minutes when the app was closed. You open it an hour later. What does the screen show, and which code decides that?
3. The phone's clock is set back two hours during a 25-minute Focus. What does the timer do?
4. A newer build of the app saved data with schema version 5, then you install this build again. What happens at launch, and when are the records rewritten?
5. One saved routine contains a step this version cannot decode. What does Settings show, and what happens to that routine's data when another routine is renamed?
6. A step editor is open with unsaved changes when a Break alert's Restart starts Focus in the background. What happens to the sheet and the changes, and which two pieces of code guarantee it?
7. You want a step's longest duration to be 30 minutes instead of 60. Which type do you change, and what else must follow?
8. You add a field to `TimerState`. What three things does the change need besides the field itself?

## Checks

Agent-run: every relative link and heading anchor resolves; every type, file, and method named exists (a script searches the sources); Mermaid blocks render in the GitHub preview; `git diff --check`. No build or test run is needed, since no Swift or project file changes.

User-reported: the user reads the guide and agrees it explains the system; the user answers the quiz from the guide.

Stays unverified: whether the guide helps an engineer who has never seen the code. The user and Codex both know the project.

## Results

Agent-run, 2026-12-09:

- A script checked every code name the guide puts in backticks against the app, test, and script sources: all exist. Spot checks confirmed the claims about the test doubles.
- All 60 relative links and heading anchors in the guide resolve, and `git diff --check` is clean.
- The guide is about 4,700 words, with six Mermaid diagrams: the type map, launch, the phase state machine, the screen map, the data flow, and a Focus alert's OK.
- Mermaid rendering, checked on GitHub's file view of the PR branch: all six diagrams render, with no "unable to render" errors. The state machine was inspected by eye, multi-line labels included. No Mermaid tool runs locally, under the no-npm rule.

No build or test run: no Swift or project file changed.

### Review

Codex review of the PR, posted 2026-12-09. It found the structure and depth right and no major area missing, and asked for corrections to how the guide describes the code. All are fixed in the guide; no code changed:

- **[P2] Changing a step bound:** `RoutineStep` is the validation authority, but the editor repeats the 60-minute limit in `TimeWheel`, in `StepDraft.seconds(minutes:seconds:)`, and in the `StepDraft.message` texts. The routine section and the "where to change what" row now name all of them, plus the boundary UI test. This also corrects the kept answer to quiz question 7.
- **[P2] View restrictions and store guarantees:** the guide now says which protections are the store's. `configuration` is publicly writable, and the stepper restriction is the view's. Normalization happens at launch, in `startFocus()`, and in `done()`, not on every save. `cancel()` has no phase guard. Only some `can…` properties are checked inside the store. The invariant table follows.
- **[P2] Duplicate saves:** the editor's saving rules now say that Duplicate step first saves the draft with `updateStep`, then copies it.
- **[P3] Launch diagram:** it now shows the unsupported-version branch as an `alt` block.
- **[P3] Test hosts:** unit tests load into the app (`TEST_HOST`, `BUNDLE_LOADER`); UI tests run in a separate runner (`TEST_TARGET_NAME`) and drive the app through `XCUIApplication`.
- **Optional, taken:** a five-minute reading path at the top.

Agent-run after the fixes: every code name in the guide exists in the sources, including the project file for the test-host settings; all 65 relative links and anchors resolve; `git diff --check` is clean. The guide is now about 5,100 words.

Codex re-review, posted 2026-12-09: all five findings are addressed, there are no remaining correctness findings, and Codex approved the documentation. It noted that the user's read-through and quiz, then `Status: verified` and the roadmap move, must come before the merge.
