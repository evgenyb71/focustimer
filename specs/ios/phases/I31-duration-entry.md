# I31 — Quicker duration entry and the largest-text timer layout

Status: verified

## Goal

Setting the Focus and Break lengths takes a few actions instead of one tap per minute, and at the largest text size a running timer shows its countdown without scrolling.

The [roadmap](../roadmap.md) exit check:

- Setting 25 and 5 minutes takes far fewer than today's 28 one-minute steps, also at the largest text size. With the new defaults a first launch already shows 25 and 5, so this is measured from 1 and 1.
- The accessibility labels are checked in the simulator.
- Ranges and whole minutes hold: Focus 1–240, Break 1–120.
- An upgrade keeps saved durations.
- Afterwards, decide with the user whether presets (I32) are still needed.

## Decisions

- **Entry: a wheel plus − and + (user, 2026-12-25).** Tapping a length opens a minutes wheel in place, like the time fields in the [step editor](I56-routine-editor.md). The − and + buttons stay for one-minute changes. The agent recommended the wheel alone, because three controls per row are tight at the largest text size; the design review must solve that.
- **Defaults: 25 and 5 minutes (user, 2026-12-25).** They apply where the app has no readable saved durations: a first launch, or a damaged or unsupported record. Saved durations are never changed, including a saved 1 and 1. Someone who upgrades without ever having saved durations sees 25 and 5.
- **Largest-text layout: countdown first (user, 2026-12-25).** At accessibility text sizes, while the plain timer is running or paused, the status card comes right after the header buttons. The subtitle, the extra status sentence and the disabled Start button are hidden. The locked durations and the routine line move below the card. Other text sizes keep today's layout. The user first chose to hide the durations as well, then went back and chose this layout.
- **User checks: entry, layout and upgrade (user, 2026-12-25).** Listed under Checks.

- **Wheel closing: one at a time, closes itself (user, 2026-12-25).** Tapping the duration again closes its wheel, and opening one closes the other. Start, Restart, Done, Settings and the routine picker close it too. The value counts when the wheel stops; nothing needs confirming.
- **A wheel opens only when the user taps a duration (user, 2026-12-25).** It never opens by itself: not after Focus, Break or a full cycle, and not at launch or on return to the app. No duration is highlighted when a stage ends; the next action is the button (Start Break, or Restart). Durations are locked while a timer runs or is paused. The screen shifts only when the user opens or closes a wheel.
- **Title: hidden while running (user, 2026-12-25).** At accessibility text sizes, while the plain timer is running or paused. It returns when no timer is running.
- **Corrections to the duration rows (user, 2026-12-25).** Listed in the design review below. They change one earlier decision: locked rows are plain text at every text size.
- **Wheel rows: keep the system wheel (user, 2026-12-25).** The system wheel does not enlarge its rows at the largest text size, unlike drawing 38. The large duration above the wheel shows the value as it changes.
- **Cycle complete at the largest text size: unchanged (user, 2026-12-25).** The title and durations stay above the result, and Restart is reached by scrolling, as before I31.
- **Presets (I32): left out of version 1 (user, 2026-12-25).** Decided after trying the new entry. I32 stays in the roadmap under After version 1.

## Non-goals

No presets (I32), no seconds in the Focus and Break lengths, no change to the ranges or the saved format, and no change to when durations can be edited or are saved. No change to the Guided Break screens. No VoiceOver walkthrough (I29).

## Plan

- [x] Design review with the user, before any code: the main screen in idle and Cycle complete with a wheel closed and open, and Focus and Break running and paused at the largest text size. Draw each one, include long content (240 and 120 minutes, a long routine name), and record it as approved, updated or redesigned.
- [x] Change the defaults to 25 and 5. Test a first launch, a damaged record, an unsupported version, and that saved durations, including 1 and 1, survive an upgrade.
- [x] Build the wheel in the duration rows, with − and + kept. It offers only whole minutes in range, follows changes made with the buttons, and cannot be used while durations are locked.
- [x] Give the length, wheel and buttons clear accessibility labels, values and hints, with all text in the String Catalog.
- [x] Build the countdown-first layout for accessibility text sizes.
- [x] Extend the UI tests: set 25 and 5 from 1 and 1 at the default and the largest text size, counting the actions; check that the rows are locked while running.
- [x] Add a test to the accessibility suite that the countdown is fully on screen without scrolling at the largest text size, and add the open wheel to the audited screens.
- [x] Update tests, scripts and Help text that assume one-minute defaults, if any.
- [x] Run `scripts/test.sh` and `scripts/test.sh --ui`, and take screenshots at both text sizes.
- [x] The user runs the Xcode checks below.
- [x] Update the design folder: screen statuses and entries, the duration row in the visual language, and [recaptured built screens](../design/built-app.md#refreshing).
- [x] Decide with the user whether presets (I32) are still needed, and record it in the roadmap.
- [x] Record results, mark the phase verified, move I31 to Completed, and update the mission, tech stack and [architecture guide](../architecture.md) where they change.
- [x] Open a PR with this spec, the validation, and screenshots of the changed screens.
- [x] Record review findings and rerun the affected checks after any fix.

## Checks

**Agent-run.** `scripts/test.sh` and `scripts/test.sh --ui` on iPhone 17 Pro, iOS 26.5. The new accessibility tests and the audits of the changed screens run on their own; the full `--allui` run waits for I21, as the roadmap sets out. Screenshots of each changed screen at the default and largest text size.

**User-reported in the Xcode simulator:**

1. **Entry:** set 25 and 5 from other values with the wheel, then change each by one minute with − and +, at the default and the largest text size.
2. **Layout:** at the largest text size, start Focus and pause it, then do the same in a plain Break. The countdown is visible without scrolling, and the locked durations are below it.
3. **Upgrade:** with the current version from `main` installed, set durations other than 25 and 5 and start Focus so they are saved. Then install this branch over it. The durations are unchanged.

Unverified in this phase: VoiceOver use, including the wheel (I29), and behavior on a real iPhone.

## Results

### Design review 1 — Duration controls (2026-12-25)

**Agent proposal, replaced by review 2.** The [duration row mockup](../design/mockups/I31-duration-rows.svg) shows editable and locked rows, including the maximum values of 240 and 120 minutes.

- At the default text size, keep the label, duration and −/+ buttons on one line. A tinted background and down chevron show that tapping the duration opens the wheel.
- At the largest text size, move the label above the controls so the duration and both buttons have more room. If a longer translation still needs space, stack the buttons below the duration.
- With the wheel open, highlight the duration, point the chevron up and show the wheel directly below the row.
- While locked, show the label and duration as plain text. Omit the chevron, wheel and −/+ buttons.

**Claude Code review, corrections accepted (user, 2026-12-25).** The mockup draws the largest text smaller than the app does: by the built screenshots, "240 min" is about 190 points wide there, so the row would need about 350 points in a card with about 310. The corrected direction, which replaces the points above where they differ:

- At accessibility text sizes the − / + buttons always sit below the duration, and locked rows stack the label above the duration.
- The row of the running or paused timer keeps today's coloured label, tint and side bar. The other label stays grey.
- The wheel shows its unit ("25 min"), like the step editor's.
- The labels become "Focus" and "Break" instead of "Focus timer" and "Break timer".
- Locked rows are plain text, without chevron, wheel or − / + buttons, at every text size. This changes the earlier decision that other text sizes keep today's layout, for the locked rows only.
- The mockups are drawn by the design folder's script, with screen IDs and catalogue entries.

### Design review 2 — Full screens (2026-12-25)

**Approved by the user (2026-12-25)**, with one rule added: a wheel never opens by itself (see Decisions). Screen 35 was redrawn with both wheels closed. Nine screens, `guided-break/33` to `41`, are in the [design folder](../design/guided-break.md#duration-entry-and-largest-text-timer-i31): [normal text](../design/mockups/guided-break/overview-durations.svg) and [largest text](../design/mockups/guided-break/overview-durations-large.svg). They replace the duration row mockup of review 1. They cover the longest values (240 and 120 minutes, a 240:00 countdown) and a 50-character routine name.

Two details the drawings add: both durations are tinted teal, so Break's green still marks only a running Break; and at the largest text size the wheel opens below − / +, so opening it never moves them.

To check in the app, because a drawing cannot show it: whether the system wheel makes its rows tall enough for the largest text, and whether the countdown fits without scrolling on the narrowest supported iPhone.

### Verification

**Agent-run (2026-12-25), iPhone 17 Pro, iOS 26.5:**

- `scripts/test.sh`: total 410, passed 410, failed 0, skipped 0. New tests cover the 25 and 5 defaults on a first launch and a saved 1 and 1 kept; existing ones cover a damaged record and unsupported versions with the new defaults. Suites that step through one-minute phases now set one minute themselves.
- `scripts/test.sh --ui`: total 15, passed 14, failed 0, expected failures 1. From 1 and 1, setting 25 and 5 takes four actions (a tap and one wheel turn each) instead of 28 taps. The new cycle test starts with a wheel open and finds none while Focus runs, at Focus complete or at Cycle complete.
- Largest text size, run on their own: the countdown, including 240:00, is wholly on screen without scrolling, running and paused, in Focus and Break; and the wheel sets 25 and 5. Both also pass on iPhone 17e, iOS 26.5.
- Accessibility audits of Ready, Ready with the wheel open, Focus running and paused, a chosen routine, and Cycle complete, at both text sizes: all six reached, no failing report. The first run found that the visible "Focus" and "Break" labels were hidden from VoiceOver; the label and duration are now one button. The full `--allui` was not run.

**User-reported (2026-12-25), Xcode simulator:** all three checks passed: entry, layout and upgrade.

**Limitations:** iPhone SE, the narrowest supported iPhone, is not checked, because no iPhone SE simulator with iOS 26 is installed. At the largest text size the wheel's rows stay small, and Cycle complete still needs scrolling to reach Restart (both decided above).

### PR review (Codex, 2026-12-25)

One finding, reproduced and fixed. At the largest text size Start is reached by scrolling, and the screen kept that scroll offset when Focus started, so the whole countdown and Pause were above the top of the screen. The earlier tests launched directly into a running or paused timer and missed it. The main screen now scrolls to the top when it enters the countdown-first layout.

The new `testStartShowsTheCountdownAtTheLargestTextSize` starts in Ready with a 50-character routine name, scrolls to Start, taps it, and checks that the whole countdown and Pause are on screen; it does the same for Start Break. It failed for Start before the fix; Start Break was not affected.

Rerun after the fix (agent-run, iPhone 17 Pro, iOS 26.5): `scripts/test.sh` 410 passed, 0 failed; `scripts/test.sh --ui` 14 passed, 0 failed, 1 expected failure; the three largest-text tests pass, the new one also on iPhone 17e; audits of Ready, Focus running and paused, and Cycle complete at the largest text size have no failing report. The user's layout check was made before this fix.
