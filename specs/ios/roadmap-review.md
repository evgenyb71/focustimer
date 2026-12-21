# FocusTimer iOS roadmap review

**Closed 2026-12-21 · After I53**

**The decisions are now in the [roadmap](roadmap.md), which sets the order. Follow the roadmap, not the proposals below.** This document keeps the reasoning, the proposals and the comments as a record. Existing phase IDs refer to the roadmap. New ideas have no assigned IDs.

**Version 1 is for personal use.** Revisit the App Store after daily use. See the [version 1 decisions](#version-1-decisions) for scope. The [revised Codex recommendation](#codex-review) follows the [Claude Code review](#claude-code-review). Sections 1–8 preserve the original proposal for comparison.

## Version 1 decisions

These decisions take precedence over the proposals below.

- **2026-12-17 · Locked and background guidance is required.** Version 1 must provide step cues both on a locked iPhone and while another app is open. Keep Focus and Break completion alerts. Version 1 waits for real-iPhone evidence, including I43 feasibility and verification of the agreed I44 implementation. If the required behavior proves infeasible, revisit scope with the user before declaring version 1 complete.
- **2026-12-17 · Minimum guidance away from the app.** Distinct sounds or vibrations at transitions are enough to follow a familiar routine. Defer speech beyond version 1. Test both situations on an iPhone.
- **2026-12-17 · Foreground guidance.** Keep on-screen instructions, sounds and vibration (I41). Defer speech (I42) beyond version 1. The exact cues and controls remain open for design.
- **2026-12-17 · Everyday timer.** Include quicker duration entry (I31) in version 1. Review countdown visibility at the largest text size in the same design review. Decide defaults and presets separately.
- **2026-12-17 · Routine reuse.** Include whole-routine duplication so the user can create variations without retyping steps. Schedule it with manual reordering after foreground cues. Editor details remain open.
- **2026-12-17 · Images.** Defer I50 until the user has tried text instructions and transition cues in daily use.
- **2026-12-17 · Backup and restore.** Version 1 needs backup and recovery of the entire routine collection. Defer individual routine sharing (I51). The backup contents and handling of existing data are still open.
- **2026-12-17 · Backup method.** Save one file manually to a user-chosen location in Files. Restore it from inside FocusTimer. Review backup contents, validation and how to protect existing routines before implementation.
- **2026-12-17 · Lock Screen countdown.** Include I33 in version 1 if real-device testing confirms that the countdown stays accurate. This is conditional, while transition cues remain required.
- **2026-12-17 · Lock Screen controls.** If the countdown is reliable, include Pause, Resume, Start Break, Restart and Done (I34), subject to device testing. Keep Break confirmation explicit and check stale or repeated actions.
- **2026-12-17 · Presets.** Decide on I32 after trying quicker duration entry in I31. No change to defaults has been agreed.
- **2026-12-17 · Routine ordering.** Include manual reordering of saved routines. Use the same order in Settings and both routine pickers. Check that reordering preserves the selected routine and discuss restoring the order from backup.
- **2026-12-17 · Preview.** No cue preview or full-routine rehearsal in version 1. Try the cues during regular Breaks.
- **2026-12-17 · Notification permission.** Keep the first-launch request and existing hint for personal use. Revisit before public release.

### Working order agreed on 2026-12-17

For work that can begin without an iPhone, use the recommended sequence.

1. Restore reliable accessibility audits, then fix confirmed defects in a second phase.
2. Improve duration entry and review the largest-text timer layout (I31). Reassess presets afterward.
3. Research locked and background cue constraints, then build foreground sound and vibration (I41).
4. Add whole-routine duplication and manual reordering.
5. Add manual backup and restore of the routine collection.

Keep the iOS 27 investigation in I57. Add automated complete-cycle journeys after the version 1 features are built. Run accessibility audits during dedicated accessibility and release phases only.

### Final device stage

**Decided 2026-12-17.** Finish all work that can be done without an iPhone first, even if a device becomes available earlier. Complete the simulator-verifiable journeys once their features are built. Update Help for everyday use and prepare a short verification checklist before the device stage. Earlier phases record pending hardware checks explicitly.

Group I29, actual vibration and alert checks, I43 device experiments, I44 implementation and verification, and conditional I33 and I34 work in the final stage. Every phase in that stage must require an iPhone. Verify device-dependent journeys and finalize the relevant Help and release evidence with those phases. Version 1 remains incomplete until the required locked and background cues are verified.

### Decisions reserved for later

Decide duration defaults in the I31 design discussion and reassess presets after trying I31. Set cue patterns during guidance design. During backup design, decide how to validate files, preserve routine order and handle conflicts with existing routines. Confirm countdown accuracy and control reliability on an iPhone. Freeze scope only after the device work finishes.

## Discussion log

The last column records the discussion on 2026-12-17 and 2026-12-21. The proposals are retained for context. The decisions were moved into the roadmap on 2026-12-21, with new IDs: I63 fixes confirmed accessibility defects, I64 is the documentation research for cues away from the app, I65 duplicates and reorders routines, I66 backs up and restores them, and I67 adds complete-cycle UI tests.

| Topic | Proposal | Decision and reason |
| --- | --- | --- |
| 1. [Accessibility](#1-accessibility) | Move I30 ahead of I50. Restore audit coverage first. | **Decided 2026-12-17.** I30 goes next in two phases. First restore reliable audits, then fix confirmed defects. |
| 2. [Routine reuse](#2-routine-reuse) | Add whole-routine duplication after I30. | Include duplication and reordering after foreground cues. |
| 3. [Guidance](#3-guidance-before-images-and-sharing) | Move I41 and I42 ahead of I50 and I51. Include cue previews in design. | I41 in scope. I42, I50 and individual sharing deferred. No preview. |
| 4. [Verification](#4-verification-and-compatibility) | Add full-cycle UI coverage and separate iOS 27 test launch issues from console cleanup. | **Decided 2026-12-17.** Add complete plain and guided cycle tests after the version 1 features are built. Leave the iOS 27 launch investigation in I57. |
| 5. [Other version 1 candidates](#5-other-version-1-candidates) | Decide which needs justify extra work before release. | Include reordering and manual collection backup. Keep current permissions. Defer rehearsals. iOS 27 stays with I57. |
| 6. [Device availability](#6-device-dependent-work-and-stage-2-exit) | Use a separate device-dependent sequence and agree how to handle gaps. | **Decided 2026-12-17.** Group every real-iPhone requirement in the last possible stage. Each phase there must need hardware. I33 and I34 remain conditional. |
| 7. [Stage 3 and release](#7-stage-3-and-release) | Reassess presets after I31 and separate App Store work if publishing. | **Decided 2026-12-17.** Update everyday Help and prepare a short verification checklist. Complete device-specific details during the final stage. |
| 8. [Roadmap structure](#8-roadmap-structure) | Keep the active order easy to find and move history out of its way. | **Decided 2026-12-17.** Use one ordered version 1 list, then the final iPhone stage, later work and completed phases. Keep historical details in phase specs. |
| 9a. Release target | Choose the first audience. | **Decided 2026-12-17.** Personal use first. Revisit the App Store after using FocusTimer day to day. Public release preparation is outside version 1. |
| 9b. [Version 1 features](#version-1-scope) | Agree on the first version’s capabilities before settling the order. | [Scope recorded](#version-1-decisions). Revisit presets after I31. |
| 10. [Everyday timer](#b-fix-the-everyday-timer-before-adding-to-it) | Claude Code: do I31 right after I30, together with the plain timer's largest-text layout. | Include both in I31 immediately after I30. |
| 11. [Cue groundwork](#c-prepare-for-cues-before-designing-them) | Claude Code: settle cue timing and do the desk research for I43 before I41. | Research locked and background cues before I41. Agree on transition timing during design. |
| 12. [Audit every screen phase](#d-stop-the-audit-backlog-from-growing-back) | Claude Code: run the audits for changed screens in each phase, not once before release. | **Decided 2026-12-17.** Run accessibility audits only in dedicated accessibility and release phases. Continue adding audit coverage for changed screens and running normal UI flows. |
| 13. [Feature freeze](#version-1-feature-freeze) | Freeze features after the version 1 review and move new ideas to the backlog. | **Decided 2026-12-17.** Freeze scope only after the real-iPhone work is finished. |
| 14. [Early cue test](#1-allow-one-early-cue-test) | Claude Code: keep the final iPhone stage, but run one short locked-phone cue test as soon as a device is available. | **Decided 2026-12-21.** Keep all iPhone work, including the cue test, in the final stage. |

## Original proposals for comparison

The following proposals predate the discussion. Where they differ, the decisions above take precedence.

### Proposed Stage 2 order

| Order | Work | Evidence to move on |
| --- | --- | --- |
| 1 | I30 · Accessibility | Both audit sizes reach all intended screens. Reports have a disposition and any remaining exceptions have explicit approval. |
| 2 | New · Duplicate a routine | Editing or deleting a copy leaves the original intact. Selection survives duplication and relaunch. |
| 3 | I41 · Foreground sound and vibration | Cues follow step transitions and stop on pause, cancellation or completion. Record physical vibration separately. |
| 4 | I42 · Foreground speech | Instructions remain timely across interruptions, short steps, pause and resume. Record audio and VoiceOver limits. |
| 5 | I50 · Images on steps | Users can attach, replace and remove images. Missing images never interrupt the timer. |
| 6 | I51 · Routine sharing | A routine can be exported, previewed and imported. Invalid files leave saved routines intact. |
| 7 | New · End-to-end verification | A plain cycle and a guided cycle pass from setup through completion. |
| 8 | I29 · Real-iPhone checks | Start as soon as hardware is available, even if earlier work is still in progress. Recheck later additions. |
| 9 | I43 · Locked and background guidance experiment | Real-device observations support a user decision on which cues, if any, can be offered. |
| 10 | I44 · Conditional implementation | Only the agreed, demonstrated behavior ships. Verify interruptions, recovery and cleanup on device. |
| 11 | Stage 2 review | Compare delivery with the mission and decide which remaining gaps can wait. |

I57 console research stays independent and low priority. If duplication is deferred, I41 follows I30 directly. If a smaller first release is preferable, images and sharing can move together without blocking foreground guidance.

## 1. Accessibility

**First decision. Should I30 move ahead of I50?** I recommend yes. The earlier decision to leave I30 late made sense when it mainly covered temporary audit allowances. The [I53 findings](phases/I53-help-example.md#app-wide-audit-findings-for-i30) add a test failure that prevents us from checking much of the app.

| Evidence from I53 | What to establish |
| --- | --- |
| The second downward swipe closed the Ready picker at the largest text size. | Fix the test navigation. Verify that confirmations, the waiting picker, Cycle complete, Settings, editors, Help and About all receive coverage. Help passed separately. |
| Guided step, wait and pause reported clipping at both sizes without identifying an element. | Compare audit evidence with the built screens and long instructions before deciding whether to change the layout. |
| Both pickers reported clipping on “Plain Break, countdown only” at default size. | Check visible text and the accessibility label separately. |
| Settings reported partial Dynamic Type support on a damaged routine’s name and “Can’t be read”. | Reproduce with seeded damaged data and check whether both labels scale. |

If the scope grows, split I30 into two reviews. **I30a and I30b are working labels only.**

- **I30a — Restore reliable audits.** Repair navigation, record which screens were reached at each size and collect a reproducible baseline. Distinguish test failures from confirmed app defects.
- **I30b — Resolve findings.** Fix confirmed defects and revisit the [I28 allowances](phases/I28-accessibility-audit.md), including contrast, conditional editor rows, Help and About, Repeat labels and “Once”. Document the evidence for any exception that still needs approval.

Also review the [plain running timer at largest text](design/screens/built/light-largest-text-focus-running.jpg). The countdown starts below the fold. Consider placing it above locked controls and simplifying the subtitle, status and disabled Start button. A layout change needs its own design review. Decide whether it belongs in I30 or a small follow-up.

## 2. Routine reuse

**Proposed addition.** Users can already duplicate a step. Duplicating a whole routine would let someone turn a five-minute desk routine into a shorter version without reentering every step. The exercise library stays outside version 1.

- Start with an independent copy of the name, ordered steps, timings and Repeat setting. Give it a new identity and preserve the current selection.
- Decide where Duplicate appears, how the name stays distinct within the length limit and whether the copy opens for editing before it is saved.
- Check empty routines, long names, edits, deletion and relaunch. Only readable routines can supply the steps for a copy.
- When I50 adds images, verify that replacing or deleting an image in one routine leaves the other usable.

**Trade-off.** This is a small authoring improvement with a clear use case. If the priority is hands-free guidance, it can wait until after I42.

## 3. Guidance before images and sharing

A user following “Look into the distance” is looking away from the display. Sound and speech let them know when the wait begins and when to repeat. Neither depends on images or sharing.

**I41 and I42.** Agree which events deserve a cue, how users turn cues off and what happens when sound, vibration and speech are enabled together. Include a short preview in the Settings design so users can check the result without completing Focus. Decide how to handle unnamed steps, very short steps, long instructions, interruptions and VoiceOver. Test that missed cues do not play in a burst after returning to the app.

**I50 before I51.** This gives sharing a known image model. Agree on storage limits, missing files and removal in I50. In I51 decide whether exports include pictures by default, show what will be shared and cover duplicate names, unsupported versions, oversized content and cancelled imports. A failed import should leave existing routines and selection unchanged.

**Scope choice.** If sharing matters more than images, consider a text-and-timing-only exchange format first. That would need an explicit decision about future compatibility and what users see when images are omitted.

## 4. Verification and compatibility

The [current UI flows](../../ios/FocusTimer/FocusTimerUITests/SettingsFlowTests.swift) exercise important pieces separately. Add complete journeys before the Stage 2 review. Start with existing behavior and extend coverage as features land.

| Journey | Check |
| --- | --- |
| Plain | Set durations, start Focus, explicitly start Break, finish, then exercise Done and Restart. |
| Guided | Create the [I53 example](phases/I53-help-example.md), select it, start Focus, confirm Guided Break and reach completion after the third wait. |
| Recovery | Pause and resume, relaunch with saved progress and verify the current step. Include spare rest and a routine that no longer fits. |

Keep routine flows in `--ui` and accessibility checks in `--allui`. Test elapsed-time logic with controlled time where possible. Reserve OS alert delivery, suspension and hardware observations for manual checks.

**Separate test availability from console noise.** I57 currently includes both iOS 27 UI-test launch failures and simulator log messages. Reproduce the launch issue independently and record the affected Xcode/runtime combination. Prioritize it if it prevents verification on a supported runtime. Keep cosmetic console research late.

## 5. Other version 1 candidates

| Candidate | Recommendation and decision to make |
| --- | --- |
| Routine reordering | Consider after duplication if finding a frequently used routine becomes difficult. Decide whether Settings and both pickers share the saved order. |
| Try a routine | Start with cue previews. A full routine rehearsal raises a separate question about starting outside Focus, timer ownership and alerts. Keep it out of scope until that behavior is agreed. |
| Backup and restore | Discuss alongside I51. Sharing one routine does not recover a whole collection. Decide whether users need a complete backup, what it includes and how conflicts are handled. |
| Notification permission experience | Revisit [I18](roadmap.md#later-candidates) before release. Consider asking when the purpose is clear and making it easier to open Settings after denial. Keep the timer usable without alerts. |
| iOS 27 compatibility | Give the test launch investigation its own decision as described above. Avoid bundling it with a navigation redesign. |

**Keep outside version 1.** Exercise library, video, history, analytics and cloud sync. The existing exclusions for custom sounds, fractional minutes and broader device support remain unchanged. Leave other [later candidates](roadmap.md#later-candidates) unscheduled unless a specific need emerges.

## 6. Device-dependent work and Stage 2 exit

The roadmap currently records no test iPhone. When one becomes available, run I29 against the current app, including suspension, alerts, background actions, clock changes, Release behavior, VoiceOver and auto-lock during guidance, pause and rest. Add physical vibration and audio checks as I41 and I42 land.

I43 should establish acceptable delays, fallback behavior and which cues work under lock or in another app. Compare observations with foreground guidance. Keep I44 conditional on the user’s decision. If the experiment identifies a dependency on Stage 3, revise the order explicitly.

At the Stage 2 review, record what works for plain and guided Breaks, editing, recovery, fixed duration, accessibility and each requested guidance mode. Separate confirmed behavior, device-blocked checks and unsupported behavior. If hardware is still unavailable, decide whether to defer the outstanding work or revise the release scope.

## 7. Stage 3 and release

| Phase | Recommendation |
| --- | --- |
| I31 · Quicker duration entry | Keep first in Stage 3. Measure the effort to set 25 and 5 minutes. Decide defaults separately and preserve saved durations on upgrade. |
| I32 · Presets | Reassess after I31. Presets earn their place if users still need to switch between several recurring pairs. |
| I33 · Live Activity | Add a feasibility check for suspended expiry, stale displays, long pauses and disabled activities before committing to a production design. |
| I34 · Live Activity controls | Proceed after I33 works on device. Include explicit Break confirmation and stale or repeated actions. |
| I35 · AlarmKit | Keep experimental. Coordinate overlapping research with I43 and retain the [existing research questions](roadmap.md#notes-for-i33-to-i35). |
| I58 · Final Help and About | Keep near release. Explain selecting the saved example and starting Focus, as noted in the [I53 review](phases/I53-help-example.md#pr-review). Cover the guidance modes that actually ship. |
| I21 · Release preparation | Keep last for the chosen release scope. Include changelog, build steps, known limits, full audits and a manual VoiceOver and largest-text walkthrough. |

**Distribution decision.** At the Stage 2 review decide between personal use and App Store distribution. A personal release could bring I21 forward. If publishing, add a dedicated preparation phase before I21 for privacy documentation, support information, store screenshots and forms, signing, distribution and submission planning. Verify the current Apple requirements then. Keep the final release decision separate from preparation.

## 8. Roadmap structure

Use six sections when revising the roadmap.

1. **Next phases** — one ordered list that the start-phase workflow can follow.
2. **Device-dependent work** — hardware needed, checks outstanding and when to resume.
3. **Stage 3** — tentative improvements and dependencies.
4. **Release preparation** — personal-use and App Store paths.
5. **Later candidates** — ideas without a scheduled phase.
6. **Completed** — short outcomes with links to phase specs.

Preserve existing IDs and links. Keep the reasons for completed decisions in the phase specs. Before moving headings, check incoming links from the mission, design guide and earlier specs. Update the active order in one place so it cannot drift from a second narrative sequence.

## Claude Code review

**2026-12-17.** I reviewed the roadmap on its own, then compared it with the proposals above. I checked the mission, phase specs, code and the I53 audit log, but ran no new tests. Everything here is a proposal. Sections 1 to 8 are unchanged, and I added topics 9 to 12 to the [discussion log](#discussion-log).

**In short.** I agree with moving I30 first and with putting sound and speech ahead of images and sharing. I would change three things: decide what version 1 is before settling the order, improve the plain timer before adding more features, and move images and sharing out of version 1 unless the app will be published.

### Suggested order

| Order | Work | Why here |
| --- | --- | --- |
| 0 | Decide the release target and the version 1 line | No code. The answer changes whether I50, I51, I58 and I32 are needed at all. |
| 1 | I30a · Reliable audits, one full-cycle UI test | Shows which reports are real before any screen changes again. |
| 2 | I30b · Confirmed accessibility defects | The guided screens are new, and later phases build on them. |
| 3 | I31 · Quicker durations, with the plain timer's largest-text layout | Both change the same card, so it needs one design review instead of two. Helps in every cycle. |
| 4 | I43, desk research only | Needs no iPhone and may affect how I41 and I42 play audio. |
| 5 | I41, then I42 | The two remaining requested guidance modes that work in the foreground. |
| 6 | Version 1 review, then I58 and I21 | Ends in something finished, even if no iPhone has appeared. |
| Later | Duplicate a routine, I32, I50, I51 | Useful, but none is needed to run a Focus and a Guided Break. |
| When an iPhone is available | I29 first, then choose between I33 and the I43 experiment | See [section F](#f-treat-the-iphone-as-its-own-track). |

### A. Decide what version 1 is first

The roadmap says “after version 1 only” for the exercise library, but nothing says what version 1 contains. The release target is asked only at the Stage 2 review, which currently sits behind I43 and I44, and those need an iPhone. As written, version 1 cannot be reached without one.

The answer changes the work:

| Phase | Personal use | App Store |
| --- | --- | --- |
| I51 · Sharing | Little value with one user | Useful, and needs careful handling of untrusted files |
| I58 · Final Help and About | A short update is enough | Needed, with support and privacy information |
| Permission prompt at first launch | Fine as it is | Worth revisiting |
| Privacy manifest, screenshots, signing | Not needed | A phase of its own, as section 7 says |

**Suggested version 1:** the plain timer with quick duration entry, Guided Break with sound and speech, clean audits, and Help that matches. Locked-screen guidance stays requested, but is recorded as outside version 1 until a device proves what is possible. That narrows the [mission's request](mission.md#user-direction) for the first version, so it is the user's decision.

### B. Fix the everyday timer before adding to it

Two problems affect the plain timer, and both are scheduled late:

- **Setting 25 and 5 minutes takes 28 taps** from the one-minute defaults. This is I31, now at the start of Stage 3, behind all of Stage 2.
- **At the largest text size the running countdown starts below the fold.** This is an unscheduled later candidate. For someone who needs that size, the main number in the app is hidden.

Both change the duration card and the main screen, so I would combine them in I31. Section 1 suggests placing the layout in I30 or a follow-up. I prefer I31, because I30 would otherwise redesign a card that I31 redesigns again.

After I31, check whether I32 is still needed. Durations are already saved between cycles, so presets only help someone who switches between several pairs.

### C. Prepare for cues before designing them

I41 looks small, but the code is not ready for it. Three points belong in its design:

1. **Cues can be up to a second late.** The store checks the time once a second, and a step can last one second. That is fine for a countdown, but noticeable for a “change now” sound. Plan a way to signal the start of each step or wait, tested with the fake clock, before choosing sounds. It should also skip old cues after a return to the app.
2. **Sounds can collide.** Break completion already plays the alert sound. An exact-fit routine ends at the same moment, so decide which sound wins.
3. **Audio choices may carry over to the locked screen.** If background audio turns out to be a candidate in I43, the player built in I41 and I42 may need to support it. Reading Apple's current documentation first is cheap and avoids building it twice. The experiment itself still waits for an iPhone, and no mechanism is chosen.

For I42, also decide the **language**. Step names can be in any language, while the app's own words are English. “Repetition 2 of 10” and a step name may need different voices.

### D. Stop the audit backlog from growing back

I30 grew because I40, I48 and I62 each deferred their audits. The same will happen with I31, I41 and I42 unless the rule changes.

- **Split the audit tests.** Today each text size is one long test over every screen. One bad swipe on the routine picker ended the largest-size run, so nothing after it was checked. One test per screen and size would contain a failure and let a phase run only its own screens.
- **Change the rule in `AGENTS.md`.** Each phase runs the audits for the screens it changes. The full `--allui` run stays before a release.
- **Add the missing layout test.** The [I62 review fixes](phases/I62-guided-break.md#pr-review-fixes-2026-12-16) were checked with a temporary test only. Keep one for a short step followed by a 200-character step at a larger text size.

**The full-cycle test does not need its own phase.** The Debug-only `debugSecondsPerMinute` setting can already be passed as a launch argument, so a whole Focus and Break can finish in seconds. I would add the plain and guided journeys from section 4 in I30a instead of seventh. Live alerts would still be checked by hand.

**iOS 27 matters more than console noise.** The user's own simulator runs iOS 27, while the UI tests run only on iOS 26.5 because they fail to launch on 27. I agree with separating this from I57, and would give it a short, time-limited look in I30a.

### E. Images, sharing and duplication

- **I50 · Images.** This is the largest remaining change: files outside the saved records, cleanup, and a new layout for the guided screen. At the largest text size on a small iPhone, that screen has little room even for the instruction. Sound and speech also suit exercises where the user looks away. I would wait until cues are in use and see whether pictures are still missed.
- **I51 · Sharing.** Its value depends on the release target. Section 5 raises backup. An iPhone's own device backup should already include this app's saved data, so confirm that before planning a separate backup feature.
- **Duplicate a routine.** A good, small idea, but I would place it after I41 and I42, or leave it as a later candidate. With a handful of short routines, quicker durations and cues help more often.

### F. Treat the iPhone as its own track

The app has never run on a real iPhone, and alerts on a locked phone are its core promise. That is the largest open risk, and no simulator phase reduces it. Even a borrowed iPhone with iOS 26 for an afternoon would settle much of I29. I agree with section 6 that I29 should interrupt other work when a device appears.

After I29, I would compare **I33 (Live Activity) with the I43 experiment** instead of assuming the current order. A countdown on the Lock Screen could help every Focus and every Break, while locked guidance helps only guided Breaks. The mission puts Guided Break first, so this also needs the user's decision.

### G. Clean up the roadmap itself

I agree with section 8. These examples show why it is worth doing:

- The **I54** entry still says “Still open” about where the choice is saved and whether a run keeps a copy. Both were settled long ago. The **I38** and **I56** entries also list questions from finished phases.
- “Cleanup before Guided Break” describes finished work at the top of “Next phases”.
- The order appears twice, in the table and in a long sentence. Keep only the table.

Keep design topics only for phases that have not started. The phase specs already hold the rest. Once the decisions above are made and moved into the roadmap, mark this review as closed so it does not become a second roadmap.

### Where I agree and differ

| Topic | View |
| --- | --- |
| 1. Accessibility | Agree, including the I30a and I30b split. Move the plain timer layout to I31. |
| 2. Routine reuse | Good idea, later. |
| 3. Guidance first | Agree. Add the cue groundwork in section C. |
| 4. Verification | Agree on the journeys. Do them in I30a. |
| 5. Other candidates | Agree. Check device backup before planning a backup feature. |
| 6. Device work | Agree. Version 1 should not wait for I43 and I44. |
| 7. Stage 3 and release | Move I31 forward and ask the distribution question now. |
| 8. Structure | Agree. |

**Question to settle first:** is version 1 for personal use, or for the App Store?

## Codex review

**2026-12-17 · Revised proposal.** I would move quicker duration entry ahead of duplication and leave images and sharing for a later release. Setting up a timer affects every new user. Sound and speech let someone follow a Break while looking away from the screen. These are stronger reasons to prioritize a feature than the ease of adding it.

### Version 1 scope

My proposed core is a plain timer with quicker duration entry, editable Guided Break routines, on-screen guidance, foreground sound, vibration and speech, and Help that explains how to use them. Include reliable accessibility checks and complete-cycle tests. Keep one-minute defaults until the separate I31 decision.

- **Personal use first.** Finish the core and update Help for the features in use. Record device checks as pending while hardware is unavailable. Revisit publishing after using the app in daily life.
- **App Store from the outset.** Keep the same core. Plan time for real-device verification, permissions, privacy and support information, store materials and distribution. A public release can still be useful without images or sharing.
- **Optional within version 1.** Revisit whole-routine duplication after trying sound and speech. Include it if creating variations of existing routines is a frequent task.
- **Proposed for later.** Presets (I32), images (I50), sharing (I51), Live Activities (I33–I34) and AlarmKit experiments (I35). Locked guidance remains a requested capability. Deferring it beyond version 1 needs an explicit decision.

### Revised sequence

| Order | Proposal | Reason |
| --- | --- | --- |
| 0 | Agree on distribution and version 1 scope | Set a finish line before ordering optional features. |
| 1 | I30a · Restore audit coverage | Isolate failures by screen and text size so one dismissed sheet cannot stop later checks. |
| 2 | I30b · Fix confirmed accessibility defects | Use the new baseline to distinguish app defects from test faults. Keep a regression test for a short step followed by a 200-character instruction. |
| 3 | Full-cycle UI tests | Give plain and guided journeys a small, separate change before redesigning the timer. Keep iOS 27 test launch diagnosis separate too. |
| 4 | I31 · Duration entry and plain timer layout | Review the shared card once, including countdown visibility at the largest text size. Reassess presets afterward. |
| 5 | I43 · Preliminary research only | Identify constraints that could affect foreground audio. Leave the feasibility decision to the device experiment. |
| 6–7 | I41, then I42 · Foreground cues and speech | Agree on transition timing, previews, missed cues, completion sound conflicts and language for user-written steps. |
| 8 | Optional routine duplication | Reassess its value against everyday use before adding scope. |
| 9–11 | Version 1 review, I58, then I21 | Confirm scope, finish Help and About, and prepare the chosen release. Include store preparation if publishing. |

**Ongoing checks.** Run focused audits for changed screens in each UI phase and retain the full pre-release run. Agree on the workflow change before editing the project instructions.

**When an iPhone becomes available.** Prioritize I29. Then compare the benefit of seeing a countdown on the Lock Screen with hearing instructions while the phone is locked. Keep the I43 experiment ahead of I44. Simulator work can establish a feature-complete build, but I recommend real-device verification before public distribution.

### Version 1 feature freeze

After the version 1 review, focus on defects, accessibility, usability fixes, documentation and release preparation. Record new feature ideas in the backlog. Reopen scope only by an explicit decision. Once the roadmap reflects the agreed order, close this review and keep the roadmap as the single source of upcoming work.

## Claude Code comments on the decisions

**2026-12-17.** I checked the [version 1 decisions](#version-1-decisions) and the working order against the roadmap, the phase specs and the code. They fit together well. I suggest reconsidering one decision and filling the gaps below before the roadmap is updated. The decisions above are unchanged.

### 1. Allow one early cue test

The [final device stage](#final-device-stage) leaves all iPhone work until last, even if a device arrives earlier. Two other decisions pull against that:

- **Locked and background cues are required, and they are the least certain part of version 1.** If iOS cannot provide them, that would surface only after everything else is built. The I41 sounds might also need redoing.
- **Some choices wait for daily use**, such as whether images are needed. Daily use needs an iPhone.

**Proposal.** Keep the final stage, with one exception: a short experiment as soon as an iPhone is available, only to see which cues work on a locked phone and while another app is open. No production code.

**Decided 2026-12-21: keep it last.** The user chose to keep every iPhone check in the final stage. The desk research in [section 2](#2-cue-limits-to-research-before-i41) is the only early warning.

### 2. Cue limits to research before I41

- iOS keeps at most 64 pending notifications per app, as [I36](phases/I36-guided-break-design.md#questions-for-later-phases) notes. The Desk stretches example has about 51 step, repetition and wait changes in one 3:20 run. With Repeat on, a 15-minute Break has more than 200.
- A cue for every repetition may therefore not be possible with notifications alone. A cue only when a new step starts may fit. Compare this with any other mechanism Apple documents.
- Agree which changes need a cue while away from the app: every repetition, or only each new step.
- If the documentation already rules out the required behavior, bring that back to the user before I41 starts.

### 3. Gaps in the working order

| Gap | Suggestion |
| --- | --- |
| Audits run only in accessibility and release phases, but I31, I41, duplication, reordering and backup all change screens after I30. | Add a final accessibility check after step 5 and before the iPhone stage. Check any I33 and I34 screens again later. |
| I21 has no place. | Put the short release checklist before the iPhone stage and finish it after that stage. |
| The iOS 27 test launch problem stays in I57, which has no place. | Investigate it before the iPhone stage. A new iPhone would probably run iOS 27. The console messages can still wait. |
| I35 (AlarmKit) has no decision. | Record it as later, unless the I43 research finds it relevant to the required cues. |
| The regression test for the [I62 layout fixes](phases/I62-guided-break.md#pr-review-fixes-2026-12-16) is only in the Codex sequence. | Add it to the second I30 phase: a short step followed by a 200-character step at a larger text size. |
| Daily use depends on how the app is signed. | Check the Apple developer account. An app installed from Xcode with a free account stops opening after about seven days. |

### 4. Notes for backup and reordering

- Give the backup file its own format version, separate from the app's `schemaVersion`, so older backups still open after the saved format changes.
- Treat a chosen file as untrusted, even a personal one: check its size, bounds and version, and leave existing routines unchanged if it fails.
- Decide whether a backup also holds the durations and the selected routine, and what happens to a damaged routine.
- Reordering and duplication should need no saved-format change, because routines are already saved as an ordered list.

### 5. When the roadmap is updated

- The [revised Codex sequence](#revised-sequence) and its note on ongoing checks no longer match the decisions on speech, test timing and audits. Close this review after the transfer so nobody follows the old order.
- Update the [mission](mission.md). It lists speech as planned without saying that it comes after version 1, and it does not mention backup, reordering or duplication.
- Reword the `--allui` note in `AGENTS.md`. It ties the full run to an App Store submission, while version 1 is for personal use.
