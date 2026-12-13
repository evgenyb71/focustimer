# I48 Separate timer presentation from state ownership

Status: verified

## Goal

Move the main screen's text out of `TimerStore`, so the store owns state, transitions and persistence, and a separate presentation value decides what the screen says and VoiceOver reads. That text covers status titles and messages, end headlines, button labels, VoiceOver labels, notices and duration formatting. Nothing the user sees or hears changes. This prepares for I40, which adds guidance text.

[Roadmap exit check](../roadmap.md#stage-2-guided-break): presentation tests, the accessibility audit with its recorded I28 limitations, and a user-reported screen and VoiceOver check confirm that labels, controls, notices and states are preserved. The scheduling-failure notice is still cleared when its phase ends. The checks the user chose cover only part of this exit check; see [Checks](#checks).

## Decisions

User, 2026-12-13:

- **Shape.** Add a presentation value type built from the timer state, the time left and the current notice, and test it on its own. `TimerStore` keeps thin forwarding properties with today's names, so `ContentView` and existing tests read the same values.
- **Typed notices.** Replace the stored notice text with a typed notice: repair, scheduling failure, clock change or routine recovery. The presentation chooses each notice's text. The scheduling-failure notice is cleared by comparing the notice, not a translated string. Notice priority and lifetimes stay as they are today.
- **Formatters.** `spokenDuration`, `countdownText`, `minutesText` and `durationAccessibilityValue` move next to the presentation type. `RoutineStep` keeps its own step-length text.
- **Checks.** The agent runs `scripts/test.sh` and `scripts/test.sh --ui`, and the user runs Cmd+U. The full accessibility audit (`--allui`) and a VoiceOver pass are not run in this phase.

Agent decisions, open to revision:

- **No design review.** No screen, text or flow changes, so no design needs review, and the design folder and built screenshots stay as they are.
- **Text stays in the catalog.** Every string still comes from `Localizable.xcstrings` through generated symbols. No keys, values or translator comments change.
- **Scope.** The presentation covers what the main screen reads from the store today. Settings, the editors and Help already own their text and are unchanged.

## Non-goals

- Any visible or spoken change, including the largest-text countdown candidate in the [roadmap](../roadmap.md#later-candidates).
- Guided Break text: step, run and rest wording arrive with I40.
- Changes to timer behavior, saved data, notifications or the `can…` control rules.
- A general formatting library or moving Settings and editor text.

## Plan

Tick an item only when it is done.

- [x] Add the typed notice and use it everywhere the store sets, compares or clears a notice. Keep the current priority and lifetimes.
- [x] Add the presentation type with the status title and message, end headline, primary button title, alerts hint, active-timer name and VoiceOver labels, and move the duration formatters next to it.
- [x] Make the `TimerStore` text properties thin forwarders to the presentation, and point `ContentView` at the moved formatters.
- [x] Add Swift Testing presentation tests for every phase and paused state, each notice and its priority, the alerts hint, and the formatters at zero, seconds only, minutes only and long durations. Existing tests keep passing unchanged, apart from the notice type.
- [x] Run `scripts/test.sh` and `scripts/test.sh --ui`, and record the output in Results.
- [x] User: run Cmd+U and record it in Results as user-reported.
- [x] Update the [architecture guide](../architecture.md) (what the main screen reads, the change map and invariants) and the [tech stack](../tech-stack.md) source map. The mission is unchanged unless behavior changes.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] When requested, open the PR, address correctness findings and repeat the affected checks.

## Checks

**Agent-run.** `scripts/test.sh` is the evidence for the wording: the presentation tests check the text of every phase, paused state and notice, and the store tests check notice lifetimes, including the scheduling-failure notice being cleared when its phase ends. `scripts/test.sh --ui` mainly drives the Settings flows. On the main screen it checks the routine recovery notice, so it confirms the app still builds and runs those flows, not each main-screen label.

**User-reported in Xcode.** Cmd+U passes.

**Stays unverified, at the user's choice.** The full accessibility audit (`--allui`) and a VoiceOver pass over the main screen states. The roadmap's exit check asks for both, so they remain open for a later run, at the latest the `--allui` run before App Store submission.

## Results

### Agent-run, 2026-12-13

- `scripts/test.sh 'iPhone 17' 26.5`: total 395, passed 395, failed 0, skipped 0, expected failures 0.
- `scripts/test.sh --ui 'iPhone 17' 26.5`: total 8, passed 7, failed 0, skipped 0, expected failures 1 (the existing 60-minute wheel check).

### User-reported in Xcode, 2026-12-13

- Cmd+U: 395 tests in 32 suites passed. The device and OS were not stated.

### Implementation notes

- `TimerPresentation.swift` holds the main screen's wording: status title and message, button title, end headline, end and active states (`EndState` and `ActiveTimer` moved here from `TimerStore`), the alerts hint, the VoiceOver labels, `Notice.text`, and the four duration formatters. `TimerStore` no longer contains any `String(localized:)` call.
- `TimerStore.notice` replaces `noticeMessage`. The store sets `.repair`, `.schedulingFailure`, `.clockChange` and `.routineRecovery` exactly where it set the text before. A completed phase clears `.schedulingFailure` by comparing the case.
- `TimerStore.presentation` builds the value from the phase, paused flag, time left, notice and alert permission. The store's text properties keep their names and forward to it, so `ContentView` changed only the type names for `EndState` and `ActiveTimer` and the formatter calls.
- Tests changed only by name: comparisons with `noticeMessage` now check `notice`, notice text comes from `TimerStore.Notice.….text`, and the formatter and alerts-hint helpers are on `TimerPresentation`. The formatter tests moved from `TimerStoreActiveTimerTests` to the new `TimerPresentationTests`. That suite also checks every phase and paused state, each notice over every state, the alerts hint, the spoken labels and `minutesText` at 0. No catalog key, value or comment changed.

### Remaining limitations

- At the user's choice, neither `--allui` nor a VoiceOver pass was run. The text the views read is covered by unit tests with the same English values, but an audit run and a spoken check remain open.

### Review

Codex review of [PR #31](https://github.com/evgenyb71/focustimer/pull/31), 2026-12-13: no blocking findings. Codex independently ran `scripts/test.sh` (395 passed) and `scripts/test.sh --ui` (7 passed and the existing expected 60-minute wheel failure). It also checked 152 relative links and `git diff --check`. Both non-blocking documentation notes were addressed:

- The architecture overview diagram now shows `TimerStore` building `TimerPresentation` and the views using its duration formatters. The stale line and file count was removed.
- The Checks above now credit the unit suite with the wording evidence and describe the narrower scope of `--ui`.

Documentation only, so no tests were rerun. Relative links and `git diff --check` were rechecked.
