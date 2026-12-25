# I64 — Research for cues on a locked iPhone and in another app

Status: verified

## Goal

Find out from Apple's current documentation which step cues a guided Break could give while the iPhone is locked or another app is open, before I41 designs the cues in the app. Documentation only: no production code, and no mechanism is chosen.

The [roadmap](../roadmap.md) exit check:

- The limits of each candidate mechanism are recorded with their sources, and which cues could fit.
- Whether iOS limits pending notification requests is verified, or recorded as an open question for I43.
- The user has agreed which changes need a cue away from the app.
- Open questions are carried into I43.
- If the documentation rules out the required behavior, it comes back to the user before I41 starts.

## Decisions

- **Which changes need a cue: decided after the research (user, 2026-12-25).** The research covers two levels: every change (each repetition, wait and new step), and only each new step. The user chooses at the end of this phase.
- **System sounds only (user, 2026-12-25).** The research does not count on sound files included in the app, so the roadmap's exclusion of custom sounds stands. Worth revisiting if the findings show that system sounds and vibrations cannot make the changes distinct, which version 1 asks for.
- **Silent mode: vibration is enough (user, 2026-12-25).** Cues respect silent mode. A mechanism is not required to play sound there.

## Non-goals

No code, prototype or simulator experiment, and no device test (I43). No choice of mechanism (I43 and I44) and no cue patterns or controls (I41). No sound files, speech (I42) or AlarmKit experiment (I35); AlarmKit and Live Activities are read about only as candidates for step cues. No change to the mission's invariants.

## Research questions

For each candidate (scheduled local notifications, background audio, Live Activities, AlarmKit, and any other that Apple documents for this):

1. Can it signal a change at a set time while the iPhone is locked, and while another app is open, without the app running continuously?
2. What are its limits: number of pending items, shortest interval, timing accuracy, and how long it may run?
3. Can it make changes distinct with system sounds or vibrations only? What happens in silent mode, in a Focus mode, with alerts denied, and with other audio playing?
4. How are cues cancelled and replaced on pause, Resume, Cancel and completion, also when the phone stays locked? Can an outdated cue still arrive?
5. What does it need: permission, entitlement, background mode, signing, or App Review conditions?
6. How does it fit the current completion alerts and the single Break deadline?

Sizing uses the Desk stretches example (51 timed segments in one run), a routine with Repeat on in a 120-minute Break, and steps as short as one second.

## Plan

- [x] Read Apple's current documentation for each candidate, and record each answer with its link and the date read. Mark it as documented by Apple, reported by developers, or unknown. A missing statement counts as unknown, not as permission.
- [x] Settle the pending-notification limit: what Apple documents for `UNNotificationRequest`, apart from the deprecated `UILocalNotification`.
- [x] Count the cues that the example routines need at both levels, and compare them with the limits found.
- [x] Write a comparison of the candidates, with what each could and could not deliver.
- [x] Review the findings with the user, one question at a time: which changes need a cue, whether system sounds are enough, and, if the documentation rules out the required behavior, what to do about the version 1 scope.
- [x] Write the I43 test list: what to try on a real iPhone, and what result would count as working.
- [x] Note what I41 should take into account, so its cues are not built twice.
- [x] Record results and mark the phase verified, move I64 to Completed, and update the I41, I43 and I44 rows, the design topics and the mission where the findings or decisions change them.
- [x] Open a PR with this spec.
- [x] Record review findings and correct the document after any fix.

## Checks

**Agent-run.** Every finding has a source or is marked unknown, links open, and `git diff --check` is clean. No build or tests, because no Swift or project file changes.

**User.** Makes the decisions above from the findings, and can read them in full in the PR. No Xcode check.

Unverified in this phase: all behavior on a real iPhone, including timing, vibration, Focus modes and silent mode (I43, I29).

## Results

### Findings (agent-run, read 2026-12-25)

Each point is marked **[Apple]** (current documentation, design guidelines, or the comments in the installed iOS SDK headers), **[Apple staff, forum]** (an Apple engineer's answer, not formal documentation), **[reported]** (developers in the Apple Developer Forums), or **[unknown]**. The forums now show a bot check to automated readers, so the other forum points come from search excerpts; their threads were not opened. Nothing here was tested on a device.

**In short.** Scheduled notifications are the only candidate that fits the current decisions. They can cue each new step, but not every change of a repeating routine. With system sounds only, every cue sounds and feels the same, so the "distinct sounds or vibrations" that version 1 asks for are not possible.

| Candidate | Works while suspended or locked | Main limit | Fits the decisions |
| --- | --- | --- | --- |
| Scheduled local notifications | Yes, the system delivers them | 64 pending (Apple staff, not in the API documentation); one default sound; visible alerts pile up | Yes, except distinct cues |
| Background audio | Only while the app plays audible audio | Needs continuous audible audio and the app's own sounds; plays through silent mode | No |
| Live Activity | The display stays; the app must be running to update or alert | No local way found to change it at a set time while suspended | Not for cues; possibly for controls |
| AlarmKit | Yes | Overrides silent mode and Focus; an alarm to stop at each cue | No |
| Vibration from the app (Core Haptics) | No, it stops when the app is suspended | Works in the foreground only | For I41 only |

#### Scheduled local notifications

- The system delivers them when the app is not running or is in the background. **[Apple]** [Scheduling](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app)
- **The number is limited.** The SDK header `UNUserNotificationCenter.h` says the number of pending requests "is limited by the system", without a figure. **[Apple]** The figure 64 is documented only for the deprecated [`UILocalNotification`](https://developer.apple.com/documentation/uikit/uilocalnotification), where the soonest 64 are kept. **[Apple]** For today's API, an Apple staff engineer confirms 64 per app, with no way around it, in an accepted forum answer from January 2026: a first-hand statement by Apple, but not API documentation. **[Apple staff, forum]** [Thread 811171](https://developer.apple.com/forums/thread/811171), opened by Codex in the PR review. What happens above it is disputed: the soonest or the last added may be kept. **[reported]** No error code exists for it in `UNError.h`. **[Apple]** Plan never to exceed it.
- **One system sound.** `UNNotificationSound` offers the default sound, an incoming-call ringtone meant for call notifications, critical sounds that need Apple's approval, or a sound file supplied by the app. **[Apple]** [Sounds](https://developer.apple.com/documentation/usernotifications/unnotificationsound)
- **No control over vibration.** The design guidelines say an app cannot provide a vibration for a notification programmatically. **[Apple]** [Notifications](https://developer.apple.com/design/human-interface-guidelines/notifications)
- **Silent mode:** alert sounds do not play. The iPhone vibrates only if Settings, Sounds & Haptics, Haptics allows it in silent mode. **[Apple]** [Support](https://support.apple.com/en-us/127222)
- **Focus modes** hold back ordinary alerts. The Time Sensitive level can break through, if the user allows it. **[Apple]** [Levels](https://developer.apple.com/documentation/usernotifications/unnotificationinterruptionlevel/timesensitive) It is a capability for paid developer memberships, not for a free Apple developer account. **[Apple]** [Capabilities](https://developer.apple.com/help/account/reference/supported-capabilities-ios)
- **Accuracy and closely spaced cues:** no documented accuracy, and nothing on whether sounds or vibrations are dropped when alerts are a few seconds apart. **[unknown]** The guidelines advise against several notifications for the same thing, because they fill Notification Center and people may turn them off. **[Apple]**
- **Pause, Resume and Cancel:** pending cues can be removed, asynchronously, but only while the app runs. On a locked phone a notification button can start the app in the background to do that, as Restart and Done already do. **[Apple]** [Actions](https://developer.apple.com/documentation/usernotifications/handling-notifications-and-notification-related-actions) Without such a button, the user must unlock and open the app.
- **Repeating triggers** are not a way around the limit: one started now repeats from now, not from the time of each step, and it continues after the Break ends until the app removes it. **[Apple]** [Trigger](https://developer.apple.com/documentation/usernotifications/untimeintervalnotificationtrigger/init(timeinterval:repeats:))

#### Background audio

- With the audio background mode and the `playback` category, audio continues when the screen locks, and also in silent mode. The `ambient` category respects silent mode, but locking the screen silences it. **[Apple]** [playback](https://developer.apple.com/documentation/avfaudio/avaudiosession/category-swift.struct/playback), [ambient](https://developer.apple.com/documentation/avfaudio/avaudiosession/category-swift.struct/ambient)
- The mode is for an app that "plays audible content in the background". **[Apple]** [Modes](https://developer.apple.com/documentation/xcode/configuring-background-execution-modes) Apple's archived audio guide says not to stream silence to avoid being suspended. **[Apple, archived]** [Audio guidelines](https://developer.apple.com/library/archive/documentation/Audio/Conceptual/AudioSessionProgrammingGuide/AudioGuidelinesByAppType/AudioGuidelinesByAppType.html) So cues with silence between them are not a supported use; a continuous background sound would be needed.
- App Review rule 2.5.4 limits background services to their intended purpose. It would matter only for the App Store. **[Apple]** [Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Apple documents no list of built-in sounds for an app to play, so this needs the app's own sounds. **[Apple]** [`AudioServicesPlaySystemSound`](https://developer.apple.com/documentation/audiotoolbox/audioservicesplaysystemsound(_:))

#### Live Activity

- The app can update it, with an alert and sound, while it runs in the background; an update from outside needs a push server, which the mission excludes. **[Apple]** [Live Activities](https://developer.apple.com/documentation/activitykit/displaying-live-data-with-live-activities) A suspended app cannot update it, and no documented way to schedule later content changes was found. iOS 26 can schedule the start of an activity, with an alert, but scheduled ones count towards an unstated limit. **[Apple]**
- Developers report that updates fail silently while an app runs in the audio background mode. **[reported]**
- Its buttons can run app code without opening the app. That could remove outdated cues from the Lock Screen, which connects I34 to I44. **[Apple]** [`LiveActivityIntent`](https://developer.apple.com/documentation/appintents/liveactivityintent)

#### AlarmKit

- An alarm fires at a set time and "overrides both a device's focus and silent mode, if necessary". **[Apple]** [AlarmKit](https://developer.apple.com/documentation/alarmkit/scheduling-an-alarm-with-alarmkit) It is a prominent alert with a stop button, which does not suit a cue every few seconds, and it breaks the silent-mode decision.
- The number of alarms is limited, without a figure. **[Apple]** [Error](https://developer.apple.com/documentation/alarmkit/alarmmanager/alarmerror/maximumlimitreached)

### How many cues the routines need

Computed from Desk stretches (3:20, 51 timed segments, four steps). The tap that starts the Break needs no cue. The start of rest, after a routine without Repeat, gets none either (see the decisions below). One of the 64 requests is kept for the Break alert, leaving 63.

| Break | Every change | Only each new step |
| --- | --- | --- |
| 15 min, one run | 50, fits | 3, fits |
| 5 min, Repeat on | 80, too many | 5, fits |
| 15 min, Repeat on | 233, too many | 17, fits |
| 120 min, Repeat on | 1,835, too many | 143, too many |

At every change, 63 cues last 4 minutes of this routine. At each new step they last about 53 minutes. Longer runs would need the app to run again to schedule more, which happens only when the user opens it or taps a button. Cues in this routine are as little as 2 seconds apart at every change, and at least 30 seconds apart at each new step. A routine with one-second steps can exceed the limit at either level.

### What I41 should take into account

- In the foreground the app can vibrate in distinct ways (success, warning, error and others), so changes can be told apart without sound files.
- With system sounds only, there is no documented set of sounds to choose from, so in-app cues would be vibration, plus at most the default alert sound.
- When the app is open, scheduled notifications reach the app first, and it can silence them. In-app and locked cues can therefore coexist without sounding twice.
- An in-app audio player would not carry over to the locked screen under the current decisions.

### Decisions after the research

- **System sounds only, kept (user, 2026-12-25).** Decided knowing that every cue on a locked iPhone or in another app then sounds and feels the same as the end-of-Break alert, and only the text differs. Version 1 no longer requires distinct cues there: a cue means that something changed.
- **Only each new step gets a cue away from the app (user, 2026-12-25).** Repetitions, waits and the start of rest get none there. After the last step of a routine without Repeat, the next alert is the end of the Break. A routine that ends exactly with the Break therefore gives one alert, not two. Confirmed for rest in the PR review. Cues inside the app are designed separately in I41.
- **Switches for these alerts: a new phase, I68 (user, 2026-12-25).** A Settings section turns off step cues, the end alerts, or sound while the app is not in use. The user also asked for a vibration switch; Apple gives an app no control over it, so the section explains where the iPhone sets it.

With these, Apple's documentation does not rule out the version 1 requirement. Whether the cues arrive on time and can be noticed remains for I43.

### I43 test list

On a real iPhone, with a throwaway test build, for a guided Break with a cue at each new step and the Break alert at the end:

| Try | Working means |
| --- | --- |
| Desk stretches once, phone locked, then again with another app open | A cue arrives at the start of steps 2, 3 and 4 and none when rest begins; then the Break alert. Each comes with sound or vibration, within the delay agreed at the start of I43 |
| The same with silent mode on, and with a Focus mode on | Vibration in silent mode, with the phone's Haptics setting recorded; what a Focus mode holds back is recorded |
| Cues 30, 10, 5 and 1 seconds apart | The shortest gap at which each cue is still noticed is known |
| Schedule 63, 64, 65 and 80 requests, then list the pending ones | The real limit is known, and which requests are kept |
| The Break alert and a step cue with no sound set | Whether the iPhone still vibrates is known, for the sound switch in I68 |
| Music, a call and headphones during a routine | What happens to the cue in each case is recorded |
| Pause, Resume and Cancel in the app, then lock the phone | No outdated cue arrives, and the new ones match the new deadline |
| Pause from a button on a cue while the phone stays locked | Pending cues are removed without opening the app, or this is recorded as not possible |
| Return to the app halfway, and at the end | No burst of old cues; what stays in Notification Center is recorded |
| The user follows a real Break by the cues alone | The user can follow the routine, and says whether identical cues are good enough |

Also settle in I43 or I44: what happens when a routine needs more cues than the limit allows (for example after about 53 minutes of Desk stretches, or with very short steps), and whether the Time Sensitive level is worth it, since it needs a paid developer membership.

### PR review (Codex, 2026-12-25)

Two findings, both addressed. Codex also recalculated the cue counts and found that they matched the assumptions.

- **[P2] Whether entering rest gets a cue was not agreed.** The counts included one, but the decision named only new steps. The user decided that rest gets no cue. The one-run counts went from 51 to 50 and from 4 to 3, and the decision and the I43 test list now say so. The counts with Repeat on have no rest and are unchanged.
- **[P3] The source for the limit of 64 was understated.** Codex opened the thread and found an Apple staff engineer's direct confirmation. The note now separates that from API documentation. The I43 overflow test stays, to find out which requests are kept above the limit.
