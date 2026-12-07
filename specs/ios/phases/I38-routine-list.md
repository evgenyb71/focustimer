# I38 Settings and the routine list

Status: verified

## Goal

Build the first part of Guided Break's Settings. The header offers Settings (a gear) instead of × in idle and completed. Settings lists the user's Break routines, and a small routine page creates, renames, and deletes them. Routines are saved and survive relaunch. Nothing chooses or runs a routine yet: Break stays plain until I39 and I40.

Roadmap exit check: the design review records screens `guided-break/15`, `03`, and `10` and the new states as approved, updated, or redesigned before any code. Users can create a named routine, which starts with no steps, rename it, and delete it after confirming. A damaged routine shows its reason and is removed only by an explicit action, and its raw data is kept until then. Settings closes as soon as the phase leaves idle and completed, even while it is open. Routines survive relaunch. Unit tests cover these rules, the UI tests and accessibility audit cover Settings and the changed header, and the built app screens are recaptured.

## Decisions

User, 2026-12-04:

- **Rollout: authoring only.** Settings lists routines to create, rename, and delete. There is no None row and no checkmark until I40 makes choosing work, so nothing looks selected while Break stays plain. Codex recommended this in the split review.
- **Routine page:** New Break routine opens a small page with the name field. A routine's edit control opens the same page, with its name and Delete. I56 grows this page into the full routine editor (screen 4).
- **Help and About:** hidden until I55, so no row leads nowhere. Settings with no routines then shows only New Break routine.
- **UI test split (later the same day):** `scripts/test.sh --ui` runs only the minimal UI tests: the screen flows and the accessibility audit at the default text size. The largest-text audit, which took most of the time, moved to a new `scripts/test.sh --allui`, run once before an App Store submission (roadmap I21). Tests that only check larger text sizes go in the `--allui` set. This is recorded in `AGENTS.md`.
- **Checks:** Cmd+U and a Settings walkthrough, listed below. VoiceOver and largest-text checks are left to the automated accessibility audit, so they stay unverified by hand.

Agent decisions, open to revision at the design review:

- **Interim screens:** screens 3 and 10 get interim versions for I38 without None, checkmarks, Help, or About. The routine page is a new screen. The I52 designs stay Agreed as the target that I40, I55, and I56 complete.
- **Lock:** when the phase leaves idle and completed, for example when a Break alert's Restart starts Focus while Settings is open, Settings closes and an unsaved name is discarded. `TimerStore` also refuses routine changes outside idle and completed, so the lock does not depend on the view.
- **Name:** required, trimmed, at most 50 characters (design review, topic 4). I56 decides whether an unnamed routine is allowed later.
- **Delete:** a confirmation using the standard iOS pattern. Deleting a routine the configuration still names returns the choice to Plain Break, although nothing can choose one yet.
- **Damaged routine:** listed with a short reason ("Can't be read") and a Remove action behind a confirmation. Its raw JSON is kept until then; it is never opened as a blank routine.
- **Saved data:** I54's `routines` record and schema version 4 are used as they are; no format change. `TimerStore` stays the single owner of routines and saves them.
- **Controls:** the list's edit control follows the current Apple Human Interface Guidelines, checked at the design review rather than copied from the mockup.

## Non-goals

- Choosing a routine, the None row, and the main-screen routine line and picker (I40).
- Steps, the routine editor, and the step editors (I56).
- Help and About (I55), and running a guided Break (I39).

## Plan

Tick an item only when it is done.

- [x] Design review: go through screens 15, 3, and 10 with the user, draw the interim 3 and 10 and the new routine page, damaged row, and delete confirmation, and record each as approved, updated, or redesigned.
- [x] Add routine creation, renaming, deletion, and damaged-entry removal to `TimerStore`, saved through `SavedRecords`, refused outside idle and completed.
- [x] Replace × with Settings in the idle and completed header; × stays while a timer runs or waits for Break.
- [x] Build the Settings sheet with the routine list, the empty state, and the routine page, as approved.
- [x] Close Settings when the phase leaves idle and completed, discarding an unsaved name.
- [x] Add Swift Testing tests for creating, renaming, deleting, damaged entries, the lock, and relaunch; existing tests keep passing.
- [x] Extend the UI tests and accessibility audit to Settings, the routine page, and the changed header; seed routines through launch arguments.
- [x] Run `scripts/test.sh` and `scripts/test.sh --ui`; record the output in Results.
- [x] User: run Cmd+U and the walkthrough; record in Results as user-reported.
- [x] Update the design folder (statuses, entries, recaptured built app screens), the tech stack, and the mission.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR with screenshots; fix correctness findings from the Codex review and rerun the affected checks.

## Design review

Round 1, drafted 2026-12-04. User, the same day: every screen approved and every recommendation accepted. New screens are drawn as Proposed in the [design folder](../design/guided-break.md): boards [authoring routines](../design/mockups/guided-break/overview-authoring.svg) and [I38 states](../design/mockups/guided-break/overview-authoring-states.svg).

### Topic 1: the list's row control while choosing is off

| Option | For | Against |
| --- | --- | --- |
| **A. A chevron on each row; tapping the row opens its routine page** (recommended) | The standard control for a row that opens details; nothing suggests choosing | I40 changes the rows to a checkmark and ⓘ when choosing arrives |
| B. The final ⓘ now, with the row itself doing nothing | The I52 layout from the start | A row that does nothing when tapped, and an info button whose meaning only makes sense next to a checkmark |

Recommendation: A. Screen 17. Accepted.

### Topic 2: creating a routine

| Option | For | Against |
| --- | --- | --- |
| **A. A modal page with Cancel and Save, Save unavailable until the name has text** (recommended) | The standard creation pattern; a clear way to back out; I56 can reuse the page for adding steps | One more screen than an alert |
| B. An alert with a text field | Quickest | Cramped for longer names; I56 needs a page anyway |

Recommendation: A. Screen 19. Accepted.

### Topic 3: renaming

| Option | For | Against |
| --- | --- | --- |
| **A. Edit the name on the routine page; it saves when the user goes back, and an empty name reverts** (recommended) | Like renaming in iOS Settings; nothing extra to tap | A typo is saved without a second look |
| B. An explicit Save on the routine page | Deliberate | Two save patterns once I56 adds steps, which save as they change |

Recommendation: A. Screen 20. If a cycle starts while the page is open, Settings closes, and the name typed since opening is discarded. Accepted.

### Topic 4: the name's length limit

| Option | For | Against |
| --- | --- | --- |
| **A. 50 characters** (recommended) | Fits one line on the main screen's routine line (I40) and the picker | Rarely, a long name is cut |
| B. 200 characters, like a step's name (I37) | One limit for every text field | Routine names are labels, not descriptions; long ones would wrap or truncate everywhere |

Recommendation: A, counted in characters as users see them. Accepted.

### Topic 5: deleting, and damaged routines

| Point | Recommendation | Alternative |
| --- | --- | --- |
| Deleting | Delete Break routine on the routine page, with the standard confirmation (screens 20, 21) | Also swipe to delete in the list, with the same confirmation |
| A damaged routine | Shown with its name if readable and "Can't be read"; tapping it asks to remove it (screen 22); its data is kept until then | Swipe to remove only |

Recommendations accepted: delete only from the routine page, and tap a damaged row to remove it.

### Screens to review

User, 2026-12-04: all approved.

| Screen | What to check | Outcome |
| --- | --- | --- |
| [15 Main screen, Plain Break](../design/guided-break.md#15-main-screen-plain-break) (Agreed in I52) | The gear replaces × in idle; Cycle complete also gains the gear | Approved as drawn (I52) |
| [17 Settings, authoring only](../design/guided-break.md#17-settings-authoring-only-i38) | Rows with chevrons, "No steps yet", the damaged row, New Break routine; no None, Help, or About | Approved (new screen) |
| [18 Settings, no routines](../design/guided-break.md#18-settings-no-routines-i38) | Only New Break routine | Approved (new screen) |
| [19 New Break routine](../design/guided-break.md#19-new-break-routine) | Cancel and Save; Save unavailable until named | Approved (new screen) |
| [20 Routine page](../design/guided-break.md#20-routine-page-i38) | Name saved on going back; Delete Break routine | Approved (new screen) |
| [21 Delete confirmation](../design/guided-break.md#21-delete-confirmation) | Wording and the standard pattern | Approved (new screen) |
| [22 Remove a damaged routine](../design/guided-break.md#22-remove-a-damaged-routine) | Wording; never opened as a blank routine | Approved (new screen) |

## Checks

Agent-run: `scripts/test.sh` and `scripts/test.sh --ui` (the minimal set; `--allui` is for App Store submission).

User-reported, in Xcode, with `scripts/debug-minute.sh 10`:

1. Cmd+U passes.
2. Idle and Cycle complete show the gear and no ×. Focus, Break, paused, and waiting for Break show ×, as today.
3. With no routines, Settings shows only New Break routine. Create a routine and name it; it is listed with no steps. Rename it, then delete it after confirming.
4. Create two routines and relaunch: both are still listed, in order.
5. Open Settings in Cycle complete, then use the Break alert's Restart: Focus starts and Settings closes without saving a half-typed name.
6. Light and dark appearance look right on the new screens.

Stays unverified: VoiceOver and the largest text size by hand (the automated audit covers them); a physical device; damaged saved data on a device, which seeded tests cover.

## Results

Agent-run, 2026-12-04, on iPhone 17 Pro, iOS 26.5:

```text
FocusTimer on iPhone 17 Pro, iOS 26.5: total 336, passed 336, failed 0, skipped 0, expected failures 0
PASSED
FocusTimer UI Tests on iPhone 17 Pro, iOS 26.5: total 3, passed 3, failed 0, skipped 0, expected failures 0
PASSED
```

That is `scripts/test.sh` (about 30 s) and the minimal `scripts/test.sh --ui` (about 2 min). The UI run covers the two Settings flow tests and the default-size audit of nine screens. Before the split, the full audit, including the largest text size, passed on the same build, and the flow tests passed on their own. `--allui` was not rerun after the split.

User-reported, 2026-12-04: the tests pass and the walkthrough flow works. The user did not list each check, the device, or the OS. The user also saw three iOS log lines in Xcode's console, "Conversion error! {{0, 956}, {440, 0}} was converted to …", on a 440 × 956 pt screen. The rect is the hidden keyboard's strip at the bottom of the screen, converted into a scaled view. A follow-up that made New Break routine a page inside Settings was tried, then rolled back at the user's request. On iOS 27, any navigation bar prints "cannot add handler to 0 from 0 - dropping" five times when shown, and any sheet or full-screen cover prints it once, even with nothing inside (Core Animation; Apple's own processes print it too; see the [forum report](https://developer.apple.com/forums/thread/847181)). For now these messages are hidden with local Xcode console filters, below. Research into removing them at their source is a later phase, I57, in the [roadmap](../roadmap.md#supporting-quality-work-and-device-checks).

**Simulator console investigation, 2026-12-04 (Codex).** The system log's metadata for FocusTimer, on the user's iPhone 18 Pro Max simulator (iOS 27.0), named the senders below. To separate them from FocusTimer's own code, Codex built a scratch SwiftUI app outside this repository: it opens a navigation bar and a sheet, then focuses a plain `TextField` and types. The scratch app ran on both iOS 26.5 and 27.0, and the table says which runtime showed each message.

| Xcode filter text | Trigger and evidence |
| --- | --- |
| `cannot add handler to 0 from 0 - dropping` | QuartzCore (`com.apple.coreanimation`, category `API`). Reproduced on iOS 27.0 when the standalone app opened its navigation bar and sheet before touching the field. See the [SwiftUI reproduction on Apple's forums](https://developer.apple.com/forums/thread/847181). |
| `may only be set for UIKBDynamicRenderFactory, changes not saved` | UIKit's keyboard renderer logged this after focusing the standalone field on iOS 27.0. |
| `/Library/Audio/Tunings/Generic/Haptics/Library/hapticpatternlibrary.plist` | UIKit keyboard feedback and Core Haptics tried to load a missing simulator file. Reproduced in the standalone app on both runtimes. [Apple Developer Technical Support tracks this as FB18465343](https://developer.apple.com/forums/thread/812392). |
| `TUIPredictionViewCell:` | UIKit reported conflicting constraints between keyboard prediction cells and their labels in the original FocusTimer run. The standalone trials did not reproduce this report. |
| `Conversion error!` | The first message the user reported: the hidden keyboard's rect converted into a scaled view, seen while New Break routine's sheet was stacked over Settings. Neither the agents' simulators nor the scratch app reproduced it, so no filter was verified for it. Add it as a fifth exclusion if it appears again. |

FocusTimer's two Settings flow tests passed on iOS 26.5. The iOS 27.0 run failed at app launch in XCTest (missing process ID and failure to get a background assertion), so it did not verify the editing flow. No physical device was tested.

The user chose local console filtering. In Xcode's debug console, paste each string into Filter, press Return, and select **≠ is not** with **Contains** from the token menu. All four exclusions were verified in the console with unrelated messages still visible. Remove the prediction-cell exclusion when debugging keyboard layout. Filter persistence across Xcode restarts is unverified. The filters live in the user's local Xcode data, so they are not shared with Codex or other Macs and are not in the repository. Setting `OS_ACTIVITY_MODE=disable` in the scheme, which a forum post suggests, was not chosen: it applies everywhere but hides all system logging, including messages that help debugging, and changes a shared scheme.

The unit tests are the earlier 317, plus 18 for routine editing (creating, renaming, deleting, damaged entries, the lock, relaunch, and the list's summary) and the Settings contrast check.

The audit found real issues, all fixed in the app rather than allowed:

- The system grey section headers and system red were below AA on cream. Headers now use `Palette.secondaryText`, and Delete uses a new `Palette.destructive`.
- The name pages' first header sat under the inline title's fade, so they gained a top margin.
- The "New Break routine" label was reported as clipped.

Two system behaviours are allowed, each with its reason in the test:

- The navigation-bar buttons keep their size and offer the Large Content Viewer instead of growing with Dynamic Type.
- The disabled Save's contrast while the new routine has no name. The navigation bar reports Save as enabled, so the audit's general disabled-button exemption doesn't catch it.

Also changed in the tests:

- The audit's largest-text parts now scroll to their place from the top each time. The audit moves the scroll view itself, and the new gear row pushed Cycle complete's Done two swipes down.
- The built app screens were recaptured, including four new Settings screenshots.

Design folder: screens 15 and 17 to 22 are marked Built (I38). Screens 3 and 10 stay Agreed, as the targets that I40 and I55 complete. The built app screens were recaptured, with four new Settings screenshots.

Remaining limitations:
- VoiceOver and the largest text size were not checked by hand, and `--allui` was not rerun after the split.
- A physical device is untested.
- Damaged saved data on a device is covered only by seeded tests.

### Review

Codex review of the PR, posted 2026-12-04. It found the production changes sound and raised one finding, fixed:

- **[P2] The empty-Settings audit did not guarantee an empty list.** Its launch passed no `-routines`, so the app read whatever an earlier test, such as a flow test, had saved in its container. The audit's only check, the New Break routine button, also exists in populated Settings. Fixed:
  - Every audit launch now passes `-routines` explicitly: an empty list for the main screens and empty Settings, and two routines plus a damaged entry for the other Settings screens.
  - Before auditing, empty Settings asserts that no routine rows are listed, and populated Settings asserts that its routines are.

The review saw the page follow-up, which has since been rolled back, so its comments on that commit no longer apply.

Agent-run after the fix, 2026-12-04, iPhone 17 Pro, iOS 26.5: `scripts/test.sh --ui` passed twice in a row (3 of 3 each time). The second run audited empty Settings after the first run's flow tests had left routines in the app's container. No app code changed, so the unit tests were not rerun.
