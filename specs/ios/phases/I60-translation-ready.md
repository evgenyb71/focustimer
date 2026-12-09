# I60 Translation-ready text

Status: verified

## Goal

Route every text a user can see or hear through Apple's localization system, so that translating the app later means only adding languages to the String Catalogs, with no code changes. English stays the only language.

Roadmap exit check:

- A scan finds no user-visible literal outside the catalogs.
- The catalogs have no stale or missing entries after a build.
- A pseudolanguage run shows every text comes from a catalog and that layouts survive longer text.
- Existing tests pass, updated where they matched text.
- `AGENTS.md` gains the rule that new text is added the localized way.

## Decisions

User, 2026-12-09:

- **Durations use Apple's formatters.** Spoken times such as "12 minutes 30 seconds" and short times such as "1:30" or "45 s" come from Foundation's duration formatting, which translates itself, instead of English built by hand. This may change today's English slightly, for example a comma between units or a different abbreviation. That revises the roadmap's "what users see does not change" for durations only; every other text stays word for word. The new wordings were approved in the [text review](#text-review): step times in short words ("45 sec", "1 min 10 sec"), and VoiceOver times with a comma ("12 minutes, 30 seconds"). The countdown and the duration rows don't change.
- **Tests keep checking English.** They run in English and keep their readable English expectations, updated only where a formatter changed the wording. UI tests keep using accessibility identifiers where they exist.
- **No text in code:** no user-visible English stays in the Swift sources. Code refers to a catalog entry by a stable key, and the wording, with its comment for translators, lives only in the catalog. That covers SwiftUI views, `TimerStore`'s titles and messages, notification content and action names, VoiceOver labels and values, Help, and About. This replaces the roadmap's "`String(localized:)` with a comment" for text written in code.
- **Checks:** the agent runs the app in Apple's pseudolanguages (double-length text, and right-to-left), using launch arguments with no scheme change, and screenshots every screen. The user runs Cmd+U and a quick look at the app in English.

Agent decisions, open to revision:

- **One `Localizable.xcstrings`** for the app's text, and an **`InfoPlist.xcstrings`** for the display name and the notification permission text, if any.
- **How code names an entry:** manually managed catalog entries with keys grouped by screen or area, such as `status.ready` or `notification.focus.title`. Where Xcode 26's String Catalog symbol generation is available, the code uses the generated Swift names, so a mistyped key fails to build. Otherwise it uses the key through `LocalizedStringResource` or `String(localized:)`, with no English default in code. Settled in the build: Xcode 27.2 generates the symbols by default (`STRING_CATALOG_GENERATE_SYMBOLS = YES`), so no project setting changed. Entries become properties (`.timerStatusReady`) or, with placeholders, functions (`.settingsStepCount(4)`); code uses them through `Text(.key)` and `String(localized: .key)`.
- **Counts** use plural variations in the catalog, for example "1 step" and "4 steps". **No sentence is assembled from pieces**: each is one catalog entry with placeholders.
- **User-written text stays as typed:** routine and step names are never looked up. Fixed data such as saved keys, identifiers, and log text stays out of the catalog.
- **One phase:** the change touches every view but is mechanical. It is reviewed as one PR unless it turns out too large.

## Text review

Round 1, 2026-12-09. User, the same day: both recommendations accepted. Each duration below is shown as the app writes it today, and as Apple's duration formatting writes it in English (US). The outputs were run on this Mac, with the same Foundation formatters the app would call.

| Where | Today | With Apple's formatters | Change |
| --- | --- | --- | --- |
| Main screen countdown | 12:30, 00:05, 240:00 | 12:30, 00:05, 240:00 (minutes and seconds, minutes padded to two digits) | None |
| Duration rows | 25 min, 1 min | 25 min, 1 min (minutes, abbreviated) | None |
| VoiceOver: status card and duration rows | 12 minutes 30 seconds, 1 minute, 5 seconds | 12 minutes, 30 seconds; 1 minute; 5 seconds | A comma between units |
| Step times: step rows, lengths, totals, the time fields, Settings' summary | 45 s, 2 min, 1:10, 3:20 | 45 sec, 2 min, 1 min 10 sec, 3 min 20 sec (topic 1: short words) | Yes |
| Time wheel rows | 0 min … 60 min, 0 s … 59 s | 0 min … 60 min, 0 sec … 59 sec | "s" becomes "sec" |

Unchanged wording, now built from one catalog entry each instead of pieces:

- Step counts: "1 step", "4 steps", from one entry with plural forms.
- Settings' summary: "4 steps · 3:20", from one entry, with the time in topic 1's style.
- Step timing: "10 × 5 s, wait 2 s", from one entry with placeholders, with times in topic 1's style.
- VoiceOver: "Focus, running, 12 minutes, 30 seconds remaining" and "25 minutes, active", from one entry each.
- The idle countdown's "--:--" placeholder.

### Topic 1: the style for step times

Apple's formatters give three English styles. The same style applies everywhere a step time appears.

| Option | 5 s · 45 s · 2 min · 70 s · 200 s | For | Against |
| --- | --- | --- | --- |
| **A. Short words** (recommended) | 5 sec · 45 sec · 2 min · 1 min 10 sec · 3 min 20 sec | Clear in every language; closest to today's "45 s" and "2 min" | Longer than today's "1:10" in the step rows' right-hand column |
| B. Narrow | 5s · 45s · 2m · 1m 10s · 3m 20s | Compact | "2m" can read as "2 metres"; less clear |
| C. Clock style | 0:05 · 0:45 · 2:00 · 1:10 · 3:20 | Compact; matches the countdown | "0:05" is less readable than "5 sec" for short steps |

Decision: A, short words (Apple's condensed abbreviated width). For example, a step row reads "10 × 5 sec, wait 2 sec" with "1 min 10 sec" on the right.

### Topic 2: the VoiceOver comma

"12 minutes, 30 seconds" is Apple's standard spoken form and reads naturally. Recommendation: accept it.

Decision: accepted.

## Non-goals

- Any translation, or a second language in the project.
- Changing what any screen says, apart from the formatter-driven duration wording above.
- Right-to-left layout fixes beyond recording what the pseudolanguage run finds; real RTL support comes with the first RTL language.

## Plan

Tick an item only when it is done.

- [x] Text review: list every duration wording before and after Apple's formatters, and record the user's approval.
- [x] Add `Localizable.xcstrings` and `InfoPlist.xcstrings`, with English as the development language, and choose how code names entries (generated symbols or keys); record the choice.
- [x] Move every user-visible text into the catalog with a key and a translator's comment, and make the code refer only to keys: every view, `TimerStore`, notifications, accessibility labels and values, Help, and About.
- [x] Replace hand-built durations (`spokenDuration`, `shortDuration`, and the step timing summaries) with Foundation's formatters, and counts with plural variations.
- [x] Build, then confirm the catalog has no stale or missing entries, and scan the Swift sources for any user-visible English left in code.
- [x] Update unit tests where a formatter changed the English; add tests for the plural and duration texts; existing tests keep passing.
- [x] Run the pseudolanguage checks (double-length and right-to-left) on every screen and record the findings, with screenshots.
- [x] Add the rule to `AGENTS.md` (no user-visible text in code; new text goes into the catalog with a key and a comment), update the architecture guide and tech stack, and align the roadmap's I60 wording with these decisions.
- [x] Run `scripts/test.sh` and `scripts/test.sh --ui`; record the output in Results.
- [x] User: run Cmd+U and a look at the app in English; record in Results as user-reported.
- [x] Recapture the built app screens if any visible wording changed, and update the mission.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Checks

Agent-run:

- `scripts/test.sh` and `scripts/test.sh --ui`.
- A build that updates the catalog, then a check that it has no stale or missing entries.
- A scan of the Swift sources for any user-visible English left in code.
- Pseudolanguage runs with `-NSDoubleLocalizedStrings YES` and the right-to-left arguments, with screenshots of every screen.

User-reported, in Xcode:

1. Cmd+U passes.
2. The app in English reads as before, except the approved duration wordings, on the main screen, Settings, the editors, Help, and About.
3. A notification's text and actions read as before.

Stays unverified: an actual translation; full right-to-left support; VoiceOver by hand (the audit is in `--allui`); a physical device.

## Results

Agent-run, 2026-12-09, on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 374, passed 374, failed 0, skipped 0, expected failures 0
PASSED
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 5, passed 4, failed 0, skipped 0, expected failures 1
PASSED
```

That is `scripts/test.sh` and `scripts/test.sh --ui`. The expected failure is I56's tolerated wheel adjust. The first `--ui` attempt hit the simulator's runner-launch error, and the rerun from a shut-down simulator passed.

What changed:

- **Catalogs:** `Localizable.xcstrings` has 120 entries, all managed by hand, each with a key grouped by area, its English value, and a comment for translators. It includes one plural entry (`settings.stepCount`: "1 step", "4 steps") and single entries with placeholders for every sentence that holds a value, such as `step.timingRepeatWait` ("10 × 5 sec, wait 2 sec") and the four VoiceOver timer labels. `InfoPlist.xcstrings` holds the Home Screen name.
- **Code:** every view, `TimerStore`, the notifications, VoiceOver labels, hints and values, Help, and About now refer only to generated symbols. Sentences that used to be joined from pieces, such as "Focus, running, … remaining", ", active", and the step timing, are now single entries. `SectionHeader` and the duration rows take catalog resources instead of strings.
- **Durations:** `TimerStore.countdownText` and `minutesText` (unchanged English), `spokenDuration` (now "12 minutes, 30 seconds"), `RoutineStep.shortDuration` (now "45 sec", "1 min 10 sec"), and the wheel rows ("30 sec") use Foundation's `Duration` formatting.

Checks:

- **The compiler's extraction files** (`.stringsdata`) list no literal text from any view or model file, only the generated symbol files. So no user-visible literal reaches SwiftUI's localization.
- **Catalog:** all 120 entries are manual and all are used by the code; none is missing, because a missing key would fail to build.
- **Source scan:** the only quoted words left in the app's Swift files are SF Symbol names, accessibility identifiers, storage keys, notification identifiers, and the Debug setting's key.
- **Tests:** expectations changed only where the approved wording changed (step times, spoken times, Settings' summary, the wheel values, and the audit's time-value pattern). New tests cover the countdown, the duration rows, and the repeat counts.
- **Pseudolanguages**, through launch arguments with no scheme change, on idle, Focus running, Focus complete, Cycle complete, Settings, the routine editor, the step editor, a new step, Help, and About:
  - **Double-length** (`-NSDoubleLocalizedStrings YES` with `-NSShowNonLocalizedStrings YES`): every text appears twice, and none appears in capitals as non-localized ("FOCUS TIMER" is uppercase by design). The layouts wrap without clipping. Entries with placeholders or plural forms show raw format codes in their doubled copy, for example "1$lld × 2$@ 10 × 5 sec". That comes from how this mode doubles format strings: the normal English rendering is correct, as the unit and UI tests show.
  - **Right-to-left** (`-AppleTextDirection YES -NSForceRightToLeftWritingDirection YES`): the screens mirror as expected, with nothing overlapping.
  - Samples are in [`design/screens/pseudo/`](../design/screens/pseudo/).
- **Built app screens:** Settings and the editors, light and dark, were recaptured for the new step-time wording.

User-reported, 2026-12-09: checks 1 to 3 pass ("Checks passed"): Cmd+U, the app in English, and a notification's text and actions. The user did not list the device or OS.

Remaining limitations:

- No translation exists yet, so no real second language was tried.
- Full right-to-left support is unverified beyond the mirrored pseudolanguage screens.
- VoiceOver was not checked by hand (the audit is in `--allui`, which wasn't run).
- No physical device was used.

### Review

Codex review of the PR, posted 2026-12-09: no correctness findings, and Codex approved the PR for merge. Its own run on iPhone 17, iOS 26.5, matched: 374 of 374 unit tests passed, and the UI run had 4 passed and the 1 expected failure. Its audit of the source and catalog found 120 manual English entries, all used and all with translator comments, and no user-facing text left in Swift. It inspected the pseudolanguage screenshots but did not repeat the run.
