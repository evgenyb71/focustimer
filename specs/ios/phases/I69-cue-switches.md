# I69 — Switches for cues in the app

Status: verified

## Goal

The user chooses which [I41 cues](I41-in-app-cues.md) play during a Guided Break in the open app.

The [roadmap](../roadmap.md) exit check:

- Each type of cue can be turned off.
- The choices survive relaunch.
- Changing one never affects the timer, the guidance on screen or the completion alerts.

## Decisions

Agreed with the user on 2026-12-28.

- **Five switches:** sound at each new step, and vibration at each new step, each repetition, each wait, and when rest begins. Each works by itself, so a new step can sound without vibrating, or the reverse.
- **Their own page.** A row above Help in Settings opens it. I68 later adds its switches for alerts away from the app to the same page, as a second group.
- **Only the two new-step switches start on.** Repetitions, waits and rest start off, also for existing users after the update. This changes what I41 does today and matches the cues planned for a locked iPhone. Worth revisiting in I29, when the vibration can be felt.

Chosen while planning, for the user to correct:

- Working names: "Sounds and vibration" for the row and page, and "During a Guided Break" for the group. The design review settles all wording.
- A switch saves at once. Settings opens only in idle and completed, so no switch can change during a Break.
- The choices get their own saved record, with the next `schemaVersion`. Saving them in the configuration could also save durations the user has edited but not started. A missing or unreadable record gives the defaults and never affects the other records. A partial record keeps each choice it holds and uses the default only for a missing one.
- **An exception to the first-save rule.** The mission says that the first save after an unsupported version replaces the saved records. The cue record stands apart: launch reads it whatever the saved version is, a switch writes only this record, and a first save by the timer leaves it alone. A switch therefore never writes durations or the timer state, and the choice survives relaunch in either order.
- **One owner for each change, decided by where guidance arrives.** The first segment of a step, also in a new run, uses only the two new-step switches. A later repetition uses only the repetition switch. Every wait, also the last, uses the wait switch. Entering rest uses the rest switch. Start, Resume and return stay silent, and the Break deadline has only its alert.
- **The vibration switches control the vibration the app asks for.** The iPhone may add its own vibration to the alert sound. The page must not promise a silent phone until I29 checks it.
- **Notifications denied:** the sound switch keeps its choice and can still be changed, and the page says why there is no sound. Allowing notifications again brings back the earlier choice.

Design review with the user, 2026-12-28, one question at a time, before any code. All approved as drawn:

- **The page, [screen 42](../design/guided-break.md#42-sounds-and-vibration):** the title "Sounds and vibration", the group "During a Guided Break", five switches, and the note "These play only while FocusTimer is open. Your iPhone may add its own vibration to the sound."
- **Notifications off:** under the sound switch, in amber, "Notifications are off, so there is no sound. Turn them on in Settings > Notifications > FocusTimer." The switch still works.
- **The row above Help** in Settings, with and without routines (screens 03 and 10), and the page in dark and at the largest text size.

Agreed during the checks (user, 2026-12-28): **one new audit exception.** Apple's audit says that four texts can't change size: the new row, "Vibrate at each wait", "Vibrate when rest begins" and the note. At the largest size it also reports text on Settings with routines and on the new page without naming it. The audit allows only this report, for these texts, and unnamed ones on these two screens at the largest size. The new test `testSoundsAndVibrationTextGrows` measures that each new text grows. An unnamed report about older Settings text would also be let through.

## Non-goals

No switches for alerts away from the app or for the Focus and Break end alerts (I68). No new cues, patterns or sounds, no preview when a switch changes, and no choices per routine. No Help changes (I58).

## Plan

- [x] Review the design with the user, one question at a time, and record each result before any code. Settings with routines ([screen 03](../design/guided-break.md#3-settings-with-routines)) and without ([screen 10](../design/guided-break.md#10-settings-no-routines-yet)) get the new row. The page is a new screen and needs a mockup and wireframe, in light, dark and at the largest text size. Settle the wording, including whether a note says that the sound needs notifications allowed, and what the page shows while they are denied.
- [x] Add the five choices with their defaults, the saved record, the next `schemaVersion` and its migration.
- [x] Make `CuePlayer` follow the choices. A cue that is off does nothing, and the position still moves on, so the next cue is right.
- [x] Build the row and the page, with every text in the String Catalog and a VoiceOver label for each switch.
- [x] Add the Swift Testing tests listed under Checks.
- [x] Extend the UI tests: open the page, see the defaults, change switches, relaunch and find them kept. Add the page to the accessibility audits.
- [x] Run the agent checks, including the simulator checks, and record the results.
- [x] Record the user's Cmd+U and quick run.
- [x] Update the design folder (screens 03 and 10, the new page, recaptured built screens), and the mission, tech stack and architecture guide.
- [x] Update the I68 row and design topic for the shared page, and the I29 row for the defaults and the four sound and vibration combinations.
- [x] After the user's checks, mark this phase verified and move I69 to Completed.
- [x] When the user asks, commit, push and open a PR with screenshots. Record review findings, fix correctness issues and rerun the affected checks.

## Checks

The user asked the agent to verify as much as possible.

**Agent-run.** `scripts/test.sh` and `scripts/test.sh --ui`, plus the accessibility audits of the changed and new screens only, at both text sizes. Unit tests cover:

- The defaults, and each switch on and off by itself, for each kind of change.
- A one-step routine with Repeat on, a late check landing in a wait, the last wait, and a muted change followed by an enabled one.
- Everything off: no vibration and no sound, with the same timer state, saves and completion alerts.
- Migration from version 5: durations, routines, the routine choice and a running timer are kept, and the defaults apply.
- A missing and an unreadable record, and partial ones: a record with only the step sound off keeps it off, with only new-step vibration on.
- After an unsupported version, both orders (switch first, timer first), with edited durations: the keys written, and the values the next launch reads.
- Denied notifications change no choice.
- Changing a switch saves neither unstarted duration edits nor the timer state.

**UI test.** Seed a first launch with known choices, change switches, then relaunch without the seeded cue record, so the test reads what the app saved. Check the defaults separately with no record. Run the flow twice, to catch dependence on an earlier run.

**Agent-run in the simulator.**

- An update over the current `main` build with saved data keeps the data and shows the defaults.
- With the system log, a guided Break with the step sound off plays no step sound, and with it on plays one at each new step. The Break alert plays both times.
- The page and both Settings screens in light, dark and at the largest text size.

**User-reported in Xcode.** Cmd+U, and a quick run: open the page, change a switch and run a short guided Break.

**Unverified in this phase.** Whether each vibration switch can be felt to work, and all four combinations of step sound and step vibration, on a real iPhone (I29). The unit tests show only that the app asks for the vibration. The full `--allui` run and the VoiceOver walkthrough wait for I21 and I29.

## Codex review — 2026-12-28

Planning feedback for the design and implementation review. These recommendations leave the agreed five switches and defaults unchanged. All four were accepted on 2026-12-28, before any code, and the decisions and checks above include them. For comment 1, the spec documents an exception to the first-save rule.

1. **P2 — Resolve the first save after an unsupported version.** The [mission](../mission.md) says the first save replaces unsupported data. [SavedRecords](../../../ios/FocusTimer/FocusTimer/SavedRecords.swift) writes both `config` and `state` when it claims that version. If a switch is the first save, that conflicts with the check above and could persist unstarted duration edits. I recommend keeping a switch-only save isolated from timer data. Agree how the preference survives relaunch while the unsupported version is still present, or explicitly document an exception to the first-save rule. Test both orders (switch first and timer first), including edited durations, the keys written and the values read on the next launch.

2. **P2 — Define which switch owns each transition.** [GuidanceCue](../../../ios/FocusTimer/FocusTimer/GuidanceCue.swift) currently groups repetitions, waits and rest into one change. Classify the destination once, then apply its switches. The first repetition of a new step uses only the two new-step switches. Later repetitions use only repetition vibration. Every wait, including the final wait, uses wait vibration. Test a one-step routine with Repeat on, a late check landing in a wait, and a muted change followed by an enabled one. Preserve silent Start and Resume, and only the completion alert at the Break deadline.

3. **P2 — Separate app vibration from notification feedback.** The [I41 device checks](../roadmap.md#final-iphone-stage) still leave open whether the default sound adds a vibration. With sound on and step vibration off, I69 can verify that the app makes no explicit vibration request. Avoid promising a silent phone motor until I29 checks all four combinations on hardware. Keep the saved sound choice when notification permission is denied and show why sound is unavailable. Verify that restoring permission respects the previous choice.

4. **P3 — Make persistence checks repeatable.** Specify that a valid partial record keeps each supplied choice and defaults only missing fields. For example, a record containing only step sound off should keep it off, with only new-step vibration on. Use the [Settings UI test pattern](../../../ios/FocusTimer/FocusTimerUITests/SettingsFlowTests.swift) to seed a known first launch, then omit the cue override on relaunch so the test reads the actual save. Check true defaults separately with a missing record. Run the flow twice to catch dependence on previous simulator settings.

## Results

**Agent-run, 2026-12-28, iPhone 17 Pro, iOS 26.5.**

- `scripts/test.sh`: `total 436, passed 436, failed 0, skipped 0, expected failures 0`. The 12 new tests are in `CueChoicesTests`.
- `scripts/test.sh --ui`: `total 16, passed 15, failed 0, skipped 0, expected failures 1`. The first run started no test, because the simulator refused to launch the test runner. The rerun passed.
- Accessibility audits of Settings with and without routines and of the new page, at both text sizes: passed, all three screens reached in full, with the exception above. On an unchanged copy of `main`, the same audit of Settings reports Help and About, which I63 already allows. `testSoundsAndVibrationTextGrows` passed: each text is 3 to 9 times taller at the largest size. The full `--allui` was not run.
- **Update over `main`:** the `main` build with saved durations, a routine and a running Guided Break, then this build installed over it. The three records were the same afterwards, the version went from 5 to 6, no cue record was written, and the Break went on.
- **Sounds, from the system log:** in a one-minute guided Break with three steps, the default choices played the step sound at steps 2 and 3. With the step sound off, a full cycle (Focus, then the guided Break) played only the Focus and Break end alerts.
- **Notifications turned off in the iPhone's Settings:** the page explained why there is no sound, the switch kept its choice, and VoiceOver's label included the reason. After allowing them again the text went away and the choice was the same.
- The page in light, dark and at the largest text size, and both Settings screens, match the approved drawings.

**User-reported, 2026-12-28:** Cmd+U passed, and the quick run passed.

**PR review by Codex, 2026-12-28:** no blocking issue, and three P3 follow-ups, all addressed.

- **Newer cue fields:** saving replaces the whole cue record, so an older build would drop a field it doesn't know. Decision: this record keeps its five fields, and later settings (I68) get their own record. Written down in the code, the architecture guide and the I68 topic. No behavior change.
- **Switch to saved key:** the relaunch test would not notice two swapped switches. The new UI test `testEachCueSwitchShowsItsOwnSavedChoice` checks each labeled switch against its own saved key. With the repetition and rest switches swapped on purpose, it failed.
- **Mission overview:** it still listed the switches as planned. Corrected.

Agent-run after the review: `scripts/test.sh`: `total 436, passed 436, failed 0, skipped 0, expected failures 0`. `scripts/test.sh --ui`: `total 17, passed 16, failed 0, skipped 0, expected failures 1`. The audits were not rerun, because no screen changed. The user's checks were before the review.

**Limitations.**

- The simulator cannot show whether a vibration is felt (I29).
- If notifications are allowed but their Sounds setting is off, the step sound is silent and the page does not say why. The app checks only whether notifications are allowed, as the alerts-off hint does.
