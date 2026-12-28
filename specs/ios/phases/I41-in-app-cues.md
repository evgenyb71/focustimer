# I41 — Sound and vibration while the app is open

Status: verified

## Goal

During a Guided Break in the open app, the user can feel every change and hear each new step without watching the screen.

The [roadmap](../roadmap.md) exit check:

- Cues follow step, repetition and wait changes, and the start of rest.
- They stop on pause, Cancel and completion, and never play late in a burst after a return to the app.
- Timing stays correct without cues.
- Sound checks are recorded. Physical vibration waits for I29.

## Decisions

Agreed with the user on 2026-12-28.

- **Every change gets a cue:** each new step, repetition and wait, and the start of rest. A new run of a repeating routine starts with a new step.
- **Vibration at every change, plus the default alert sound at each new step.** Repetitions, waits and rest make no sound. The sound needs notifications allowed and follows silent mode. With notifications denied, vibration remains.
- **One vibration pattern for every change.** The user preferred this to different patterns by type. Worth revisiting in I29, when it can be felt.
- **Check the time four times a second instead of once.** The user chose this over an exact wake-up for each change, to keep the code small. A cue normally comes within about a quarter of a second. That is a polling target, not a guarantee: a busy app can check later. The check also has to run while the user scrolls a long instruction, or one-second steps could be missed.
- **Only the Break alert at the end.** No cue is added when the Break ends, whether the routine fits exactly or a repeated run is cut short.
- **No switches in this phase.** A Settings group that turns off each type of in-app cue is the new phase I69, right after this one. Until then the cues are always on.
- **A rare stray step sound is accepted.** If the user leaves the app in the instant between sending a step sound and its delivery, that one sound can still play. The app silences every other late sound.

Chosen while planning, for the user to correct:

- Starting the Break, Resume, relaunch and returning to the app give no cue. They set the current position, and the next change gives the next cue.
- Cues play only while the app is active. One check gives at most one cue, for the current position.
- A position is the run, the step and the segment, including its repetition number. The seconds left do not count. A change of position vibrates once. It also sounds only if the new position is the first segment of a step, so a late check that lands in a step's first wait, or a later repetition, vibrates without a sound. Entering rest vibrates once, and then nothing more.
- A step sound that arrives late is silenced if its position is no longer the current one: after Pause, Cancel, completion or a further change. The Break alert always keeps its sound.

## Non-goals

No switches or saved settings (I69), cues on a locked iPhone or in another app (I43, I44), sound files, speech (I42), cue preview or rehearsal. No cues in Focus, a plain Break or during rest. No Help changes (I58). No visible change to a screen and no change to the saved format.

## Plan

- [x] Review [screens 07 and 08](../design/guided-break.md#7-guided-break-a-step-running) with the user, and record that they stay as drawn with cues added, or what changes.
- [x] Agree with the user how to play the step sound, given that a sound sent just before the app closes can still play ([review comment 1](#codex-review--2026-12-28)). The vibration is `kSystemSoundID_Vibrate`, which Apple documents for this use.
- [x] Change the store's check to four times a second, in the common run loop modes so that it continues during scrolling. Confirm that the countdowns, saves and alert scheduling behave as before.
- [x] Decide the cue from the previous and current guidance position in one small testable type. It reads the timer state and never changes it.
- [x] Play the cues in the app layer, behind an interface that tests can replace. Keep step sounds separate from the completion alerts: their own identifier, no actions, nothing left in Notification Center, and a failure shows no notice. The foreground delegate allows a step sound only while its position is current.
- [x] Add the Swift Testing tests listed under Checks.
- [x] Run the agent checks and record the results. The design review changed no screen, so the UI tests were not extended.
- [x] Record the user's sound check.
- [x] Update the design entries for screens 07 and 08, and the mission, tech stack and architecture guide (cues, and the check interval). Recapture built screens only if they changed.
- [x] Add the vibration checks to the I29 row.
- [x] Mark this phase verified and move I41 to Completed.
- [ ] When the user asks, commit, push and open a PR. Record review findings, fix correctness issues and rerun the affected checks.

## Design review

On 2026-12-28 the user approved screens [07](../design/guided-break.md#7-guided-break-a-step-running) (step, wait and paused) and [08](../design/guided-break.md#8-rest-after-the-routine) as drawn. The layout and text stay the same, and nothing on screen mentions the cues.

## Checks

**Agent-run.** `scripts/test.sh` and `scripts/test.sh --ui`. Unit tests cover:

- A cue at each kind of change, with sound only at a new step, including a new run and a routine with one step.
- No cue at start, Resume, relaunch or return, and one cue at most after a gap that spans several changes.
- No cue while paused or inactive, after Cancel, at completion, at an exact fit, or in Focus and a plain Break.
- A late check that jumps from step 1 into the first wait of step 2: one vibration, no sound, and no cue from a second check in the same wait.
- A step sound that arrives after Pause, Cancel, completion or the next change is silenced, while the Break alert still sounds.
- The check keeps running while the run loop tracks a scroll, across several one-second steps.
- The same timer state and completion alerts with cues working, failing, or denied.

**User-reported in Xcode (short sound check).** Real minutes, with `scripts/debug-minute.sh off` and notifications allowed. Run one Guided Break from start to end, with a routine that has repetitions, waits and at least three steps, and spare time for rest:

- The sound plays at each new step after the first, and not at repetitions, waits or rest.
- No sound while paused. After Resume, the next one comes at the next new step.
- After leaving the app during one step and returning during a later one, no burst of sounds.
- After leaving the app right as a step changes, note whether a sound still plays.
- One alert at the end of the Break.

**Unverified in this phase.** On a real iPhone (I29): whether the vibration is felt, including with the phone on a desk; how it combines with any vibration from the step sound; silent mode, Focus modes and other audio. By unit tests only: Cancel, an exact fit and denied notifications. The accessibility audits wait for I21.

## Codex review — 2026-12-28

Comments on the plan, before any code. All three were accepted on 2026-12-28, and the decisions, plan and checks above include them. For comment 1, the user accepted the rare sound after leaving the app.

1. **P2 — Check for step sounds delivered after leaving the app.** [The app delegate](../../../ios/FocusTimer/FocusTimer/FocusTimerApp.swift) currently requests sound for every foreground notification. A step request submitted just before Pause or Cancel could arrive afterwards. If the app backgrounds first, [the foreground delegate](https://developer.apple.com/documentation/usernotifications/unusernotificationcenterdelegate/usernotificationcenter(_:willpresent:withcompletionhandler:)) cannot suppress delivery. Give step requests a separate identifier and test delayed delivery after Pause, Cancel and completion without silencing the Break alert. Include leaving the app right at a step boundary in the sound check. If a sound can escape into the background, bring that limitation back to the user before adopting this approach.

   **Confirmed.** The SDK header `UNUserNotificationCenter.h` says the foreground delegate is called only while the app is in the foreground, and that removing pending requests has no use for a request without a trigger. A step sound therefore cannot be withdrawn once sent. If the app leaves the foreground in the moment between sending and delivery, it can still play.

2. **P2 — Test one-second steps while scrolling.** [The ticker](../../../ios/FocusTimer/FocusTimer/TimerStore.swift) uses `Timer.scheduledTimer` in the default run loop mode. While the user drags a long instruction, the timer can stop firing during tracking. [Apple's Timer documentation](https://developer.apple.com/documentation/foundation/timer) explains why 250 ms is a polling target, not a maximum delay. Check that guidance advances while dragging across several one-second steps. Consider scheduling the same ticker in common modes. After a genuine stall, keep the existing rule of at most one cue.

3. **P3 — Specify which cue wins after a missed boundary.** Suppose a delayed check jumps from step 1 into the first wait of step 2. Comparing only step indices could play a late step sound during a wait. I recommend one vibration for the current wait and no sound. Add this case and a second check within the same wait that produces no cue. Compare run, step index and segment kind (including repetition number) from [Routine.Progress](../../../ios/FocusTimer/FocusTimer/RoutineProgress.swift), ignoring changes to `secondsLeft`. Entering rest vibrates once, then remains quiet.

## Results

### Agent-run, 2026-12-28

Xcode 27.3, iPhone 17 Pro, iOS 26.5.

- `scripts/test.sh`: total 422, passed 422, failed 0, skipped 0, expected failures 0.
- `scripts/test.sh --ui`: total 15, passed 14, failed 0, skipped 0, expected failures 1 (the existing 60-minute wheel check).
- **The step sound is delivered.** In a live one-minute guided Break with three steps, repetitions, waits and rest, the system log shows the default alert sound played at the start of steps 2 and 3 and at no other change. There was no banner, and iOS did not save the notifications. The log shows playback. The sound was not listened to.
- **Leaving and returning.** After leaving during step 1 and returning during step 2, the log shows no sound while away or on return, then one at step 3.

The first test run could not start, because the installed simulator service was older than Xcode. Listing the simulators made Xcode install its matching service, an unplanned change to the Mac's Xcode support files. No device, runtime or project setting was changed.

### User-reported in Xcode, 2026-12-28

Cmd+U passed, and so did the short sound check. The device, iOS version and test count were not stated.

- The straight run went correctly.
- After leaving during one step and returning during a later one, there was no sound on return, and the next came at step 3.
- Leaving right as a step ended gave no sound.

### PR review (Codex, 2026-12-28)

[PR #41](https://github.com/evgenyb71/focustimer/pull/41). All points were addressed. No security or privacy concern was found.

- **[P2] A delayed step sound was checked against the last display sample.** Up to a quarter of a second after a segment or the Break ended, an outdated sound could still be allowed. Delivery now reads the position from the deadline and the store's clock at that moment, without changing the timer. A new test advances the clock into a wait, into rest and past the Break deadline without a check, and the sound is rejected each time.
- **[P3] No test covered a refused step sound.** The system output now takes its two system calls as replaceable parts. A test refuses the request with the denied error and with another error: vibration continues, no notice appears, and the state, saves and completion alerts are unchanged. How iOS itself answers when notifications are denied stays outside the tests.
- **Optional simplification, taken.** The screen-awake and cue observers share one progress value for each render.
- **Architecture guide.** It now names AudioToolbox, says that cues for missed changes are skipped, and corrects when the countdown is published.

Agent-run after the fixes, on iPhone 17 Pro, iOS 26.5:

- `scripts/test.sh`: total 424, passed 424, failed 0, skipped 0, expected failures 0.
- `scripts/test.sh --ui`: total 15, passed 14, failed 0, skipped 0, expected failures 1. The first attempt could not launch the test runner because the simulator was busy, and the rerun passed.
- The live guided Break again played the sound at steps 2 and 3 only, according to the system log.

The user's sound check was done before these fixes.

### Remaining limitations

- The default alert sound lasts about three seconds, so steps shorter than that can overlap or cut each other's sound.
- One step sound can play after the user leaves the app right at a step change (accepted, see Decisions). It did not happen when the user tried it.
- Vibration has not been felt on any device (I29).
