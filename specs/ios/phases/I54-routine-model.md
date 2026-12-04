# I54 Routine model, timing, and storage

Status: verified

## Goal

Build the I37 step rules as a model with no screens. Routines and their steps can be represented, validated, timed, saved, and loaded. The Break routine choice (Plain Break or a routine) is saved with the configuration, and the timer state records which choice the Focus alert named. Nothing the user sees changes. Today's timer data survives the upgrade.

Roadmap exit check: the agreed examples can be represented, validated, and timed. The routine choice is saved with the configuration. The states I36 needs can be represented: no routines; a routine with no steps; a chosen routine that was deleted, is damaged, or is longer than the Break; and whether the current choice matches what the Focus alert named ([behavior table](I36-guided-break-design.md#behavior-table-for-starting-break)). Tests cover the duration calculations (repeat 1 and 2, zero wait, the final wait, an exact fit and one second too long, the largest allowed values), invalid data, migration, and recovery. Existing timer data survives an upgrade.

## Decisions

User, 2026-12-04:

- **Process rule, in this PR (later the same day):** a phase that changes a screen, text, or flow also runs `scripts/test.sh --ui` and updates the design folder. The rule is added to `AGENTS.md` and the start-phase skill, and ships with I54 instead of on its own `chore/` branch.
- **Routine storage:** one new `routines` record holds the list. Each routine is decoded on its own, so a damaged routine is unusable and the others and the timer are unaffected. This changes the saved format, so the schema version goes from 3 to 4, with a migration test.
- **No per-run copy:** a Guided Break does not keep its own copy of the routine. Settings stays closed from Focus start until the cycle ends, so a routine cannot change during its run. I39 can add a copy through a later migration if its recovery design needs one.
- **What the alert named:** when Focus starts, the timer state saves the named choice (Plain Break, or a routine ID) next to the cycle ID. An ID is enough, because the picker is choose-only while waiting for Break, so routines cannot be edited then. Revisit if a later phase allows editing while a cycle is active.
- **Checks:** Cmd+U and an upgrade relaunch, listed below.

Agent decisions, open to revision:

- **Design review:** none is needed, because no screen or flow changes. I38 and I40 review the screens that use this model.
- **One rule owner:** one type owns a step's fields, bounds, length, validity, and the text of an unnamed step. Steps become timed segments, and totals and the fits-the-Break check read only those segments (I37 topic 4).
- **Once rule for saved data:** at repeat 1 the effective wait is 0 whatever the record holds. A leftover wait is kept as saved but never counted or turned into a segment.
- **Two failure policies:** an unsupported overall `schemaVersion` keeps today's `SavedRecords` policy: defaults in memory, nothing written at launch, and the records claimed on the first save. A routine that cannot be read, or that breaks a bound, is marked unusable with its reason, and its record is not rewritten at launch.
- **Upgrade default:** a configuration saved before version 4 loads with Plain Break chosen, and a missing `routines` record means there are no routines. Nothing is seeded.
- **Deleted choice:** a choice that names a routine ID that no longer exists loads as Plain Break, with a flag for the correction notice I40 shows. A damaged routine keeps its ID, so it stays chosen but cannot run.

## Non-goals

- Any screen, text, or flow change: Settings and the main screen (I52, I38), the picker and guidance (I40).
- Running a routine during Break, pause or recovery inside one, Back and Skip (I39).
- Acting on the named choice at the alert's OK, beyond saving and comparing it (I40).
- Example routines, the library, images, sharing, and cues (I53, I49 to I51, I41 to I44).
- A second kind of step, or a cap on routine length.

## Plan

Tick an item only when it is done.

- [x] Add the step model with I37's fields and bounds, its validity and reason, the Once rule, its length, and its timed segments.
- [x] Add the routine model: name, ordered steps, total from segments, and whether it can run in a given Break, with the reason (no steps, a step that breaks a bound, damaged, longer than the Break).
- [x] Add the routine choice to the configuration and the named choice to the timer state, with a comparison that says whether the current choice matches what was named and can run.
- [x] Add the `routines` record to `SavedRecords`, decoded routine by routine, plus the 3 → 4 migration and the deleted-choice fallback. The unsupported-version policy stays unchanged.
- [x] Record the named choice when Focus starts. Plain Break is the only possible choice for now, so behavior is unchanged.
- [x] Add Swift Testing suites: the four example steps and the 3:20 routine in 3-, 5-, and 15-minute Breaks; repeat 1 and 2; zero wait; the final wait; an exact fit and one second too long; the largest allowed values; invalid and damaged data; migration from each older version; recovery; and the choice match cases. Existing tests keep passing.
- [x] Run `scripts/test.sh` and record the output in Results.
- [x] User: run Cmd+U and the upgrade relaunch; record in Results as user-reported.
- [x] Update the [tech stack](../tech-stack.md) source map and saved-format notes, and the [mission](../mission.md) only if built behavior changes.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Checks

Agent-run: `scripts/test.sh`.

User-reported, in Xcode, with `scripts/debug-minute.sh 10`:

1. Cmd+U passes.
2. On `main`, set Focus 3 min and Break 2 min, start Focus, and stop the app before Focus ends. Switch to this branch and run it: Focus is still running with the right time left, and the durations are kept.
3. On `main`, start Focus and Pause it, then stop the app. Run this branch: Focus is paused with the same time left, and Resume continues.
4. Let one full cycle run on this branch (Focus, Start Break, Break, completion), then relaunch: it behaves as today, the durations are kept, and nothing new appears on screen.

Stays unverified: a physical device; data saved by older versions on a device, which is covered only by seeded-record tests; anything about how routines are shown or run, since nothing uses them yet.

## Results

Agent-run, 2026-12-04, `scripts/test.sh` on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 317, passed 317, failed 0, skipped 0, expected failures 0
PASSED
```

That is the 276 earlier test runs plus 41 new ones, in the new suites `RoutineStepTests`, `RoutineTests`, and `TimerStoreRoutineChoiceTests`, and in `SavedRecordsTests`. Two existing tests changed only for the version bump: `SavedRecordsTests` also migrates from version 3, and the version 2 migration test in `TimerStoreCompletedStateTests` now expects the current version instead of a literal 3. On the first run that test was the only failure, because it still expected 3.

Agent-run, 2026-12-04, `scripts/test.sh --ui` on iPhone 17 Pro, iOS 26.5. I54 changes no screen, but the audit's seeded screens now load through the 3 → 4 migration:

```text
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 2, passed 2, failed 0, skipped 0, expected failures 0
PASSED
```

No design-folder update is needed, because nothing the user sees changed.

User-reported, 2026-12-04: Cmd+U passes (check 1). A full cycle on this branch, including a pause, went fine (check 4). The device, OS version, and test count were not stated. Checks 2 and 3, the upgrade relaunches from `main` with Focus running and with Focus paused, were skipped at the user's choice, because the user is the app's only user. Instead the user asked for a check that their data was not corrupted after their run.

Agent-run, 2026-12-04, read-only, the app's saved preferences on the user's booted iPhone 18 Pro Max simulator (iOS 27.0) after that run: `schemaVersion` 4; `config` `{"durationASeconds":60,"durationBSeconds":60}`; `state` `{"phase":"idle","paused":false}`; no `routines` record. Each record is valid JSON in the version 4 format, decodes, and holds no routine IDs, as expected for Plain Break. `debugSecondsPerMinute` is still 10.

Implementation notes:

- Plain Break is saved as no routine ID (`Configuration.breakRoutineID`, `TimerState.namedRoutineID`). With Plain Break, `config` and `state` save exactly as before, and existing state comparisons are unchanged. Version 3 records load as Plain Break, and only `schemaVersion` is written.
- A deleted choice is saved as a repair and shows today's repair notice, "Saved timer data was corrected.", as well as setting the flag for I40. An unreadable `routines` record counts as no routines, so a routine chosen from it falls back in the same way.
- A damaged entry keeps its raw JSON, and `saveRoutines` writes it back unchanged. Nothing in the app saves routines yet; I38 will. The first save after an unsupported version leaves `routines` alone, and any entries it cannot read become damaged ones.
- The fits-the-Break check uses the configured Break length. How the Debug short minute applies to steps is left to I39.
- The model types are `nonisolated` value types, so they do not take on the app target's MainActor default.
- The accessibility UI tests and `scripts/capture-design-screens.sh` still seed version 3, which migrates to 4 without changing any record.
- The mission is unchanged, because no behavior the user can see changed.

Remaining limitations: an upgrade over a running or paused cycle saved by `main` is covered only by the seeded-record tests, because checks 2 and 3 were skipped. A physical device is untested. No screen uses routines yet, so how they are shown and run is unverified.

### Review

Codex review of the PR, posted 2026-12-04: no blocking correctness findings; approved for merge. Codex ran `scripts/test.sh` (317 passed) and `scripts/test.sh --ui` (2 passed), and checked the Markdown links and `git diff --check`.

One optional efficiency note was taken: `Routine.unavailability` validated the steps twice and built the whole routine's segment list only to add it up. Now the total and the fit check go through the steps once and add each step's `lengthSeconds`, which still comes from that step's segments, so `RoutineStep` stays the one owner of the rules. The routine total is still worked out every time it is read and is never saved, so a damaged record cannot leave a wrong total behind (the user's question in review).

Agent-run after the change, 2026-12-04, `scripts/test.sh` on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 317, passed 317, failed 0, skipped 0, expected failures 0
PASSED
```

No screen changed, so the UI tests were not rerun.
