# I47 Separate saved records from timer transitions

Status: verified

## Goal

Saved-data handling moves out of `TimerStore` into a small, focused type, so Guided Break can add its records in one place. Launch decodes each record once and knows whether it is missing, unreadable, or valid. Nothing the user sees or the app saves changes.

Roadmap exit check: focused persistence and migration helpers whose load result distinguishes missing, unreadable, and valid data without decoding twice; transition decisions stay in `TimerStore`. Saved keys, encoded format, schema version, repairs, and unsupported-version behavior stay compatible. Migration and recovery tests and a user-reported saved-data relaunch check confirm behavior is preserved. The launch order (migrate, repair, clear alerts, reset finished states, reconcile) and the first save after an unsupported version, which rewrites both records and the version, stay the same.

## Decisions

User, 2026-12-01:

- **Shape:** a small records type in its own file owns the saved keys, the schema version and migrations, loading each record once as missing, unreadable, or valid, saving, and claiming an unsupported version on the first save. `TimerStore` keeps repair, the launch reset, alert cleanup, and reconciling. The user chose this over moving the same helpers into a `TimerStore` extension or only fixing the double decode.
- **Tests:** a new suite for the records type, and every existing migration, recovery, and launch-policy test kept passing unchanged as evidence that behavior is preserved.
- **Checks:** Cmd+U and the relaunch set below.

Agent decisions, open to revision:

- **Design review:** none needed; no screen or flow changes.
- **Boundary:** the records type works on the existing `KeyValueStore` boundary; no new injected dependency. `TimerStore` creates it from the store it is given, so tests keep passing a store.
- **Saved data:** no format change and no new `schemaVersion`.

## Non-goals

- Any change to what is saved, its keys, or the schema version.
- Moving repair, the launch reset, notification cleanup, or reconcile out of `TimerStore`.
- Routine records (I37) or presentation helpers (I48).
- Any visible, notification, or timing change.

## Plan

Tick an item only when it is done.

- [x] Add the records type with its load result (missing, unreadable, valid), migrations, saves, and unsupported-version claim, behind the existing store boundary.
- [x] Add its test suite: each load result for both records, migration from each older version, newer and unreadable versions, saves, and the first save after an unsupported version rewriting both records and the version.
- [x] Switch `TimerStore` launch and saves to it, decoding each record once, with the launch order unchanged.
- [x] Remove the helpers it replaces from `TimerStore`; existing tests pass without changes.
- [x] Run `scripts/test.sh` and record the output in Results.
- [x] User: run Cmd+U and the relaunch set; record in Results as user-reported.
- [x] Update the [tech stack](../tech-stack.md) source map and design notes. The [mission](../mission.md) changes only if behavior does.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Checks

Agent-run: `scripts/test.sh`.

User-reported, in Xcode, with `scripts/debug-minute.sh 10` and two-minute durations (20 seconds each). Relaunch means stopping the app in Xcode and running it again:

1. Cmd+U passes.
2. Set Focus 3 min and Break 2 min, start Focus, then Cancel. Relaunch: the durations are kept and the app is idle.
3. Start Focus. Relaunch before it ends: Focus is still running with the right time left.
4. Pause Focus. Relaunch: Focus is paused with the same time left; Resume continues.
5. Let Focus end with the app open ("Focus complete"). Relaunch: the app is idle, the durations are kept, and Break has not started.
6. Start Focus and stop the app. Relaunch after its end time: "Focus complete" is shown once; relaunch again: idle.

Stays unverified: a physical device; data saved by older app versions on a device, which the migration tests cover only with seeded records.

## Results

Agent-run, 2026-12-01, `scripts/test.sh` on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 276, passed 276, failed 0, skipped 0, expected failures 0
PASSED
```

That is the 265 earlier tests, unchanged, and 11 new ones in `SavedRecordsTests`. No existing test file changed. The first run had one failure in a new test, which compared encoded JSON bytes; the encoder does not fix key order, so the test now compares decoded values.

Implementation notes: launch decodes each record once; `TimerStore` keeps `currentSchemaVersion` as a forwarding constant, because tests and the launch code use it. The order of writes is unchanged, including the first save after an unsupported version (config, state, schemaVersion, then the record being saved). The mission is unchanged, because behavior is.

User-reported, 2026-12-01, on the user's simulator with `scripts/debug-minute.sh 10`: all six checks passed, including Cmd+U (all unit tests). For check 5 the user confirmed the app was idle ("Ready") after relaunch, the expected launch reset. The device, OS version, and test count were not stated.

Remaining limitations: a physical device; data saved by older app versions on a device, covered only by seeded-record tests.

### Review

Codex review of the PR, posted 2026-12-01: no actionable correctness findings, approved for merge. It confirmed the extraction keeps the keys, encoded format, schema version, migrations, and write order, and that `TimerStore` keeps the timer decisions. Codex ran `scripts/test.sh` itself (276 passed) and `git diff --check`. No code changed, so no checks were rerun.
