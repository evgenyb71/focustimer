# I37 Step timing design

Status: verified

## Goal

Agree with the user how a Guided Break step is described and timed, before any model or storage is built. The open problem from the I36 walkthrough: counted repetitions have no known duration (the user counts, and the timer only clicks), holds are timed separately, and every routine must still fit a fixed Break. Nothing in the app changes.

Exit check: the user approves the timing rules in the PR, and walks the four example steps through a 5-minute and a 15-minute Break and confirms they come out as expected. The rules are specific enough for I54 to build the model without reopening them.

## Decisions

User, 2026-12-01:

- **Split:** I37 is the step-timing design only, docs only, in its own PR. The routine and step model, timing calculations, and local storage move to a new phase, **I54**, planned after this design is agreed. The user chose this over one phase with a design gate.
- **Process:** as in I36, the agent drafts options with a recommendation for each topic, with the example steps laid out as timelines inside a Break; the user decides in review rounds.
- **Step editor:** the design gives the timing rules, examples, and a rough wireframe of what a step must capture, marked Proposed. I38 still owns the editor's real design and its design review; screen `guided-break/05-step-editor` stays Revisit until then.
- **Exit check:** approval in the PR plus a walkthrough of the examples in a 5- and a 15-minute Break.

User, 2026-12-01, initial direction for the step editor (screen 5):

- **Generic:** keep items as generic as possible; the user names an item when it makes sense.
- **Item types:** a routine holds items of several types; the user asked for a simple name for them.
- **First type:** name and duration, for example "Relax", 30 seconds.
- **Second type:** name or description, duration, repeat count, and time between repetitions (later "wait after each", round 2), for example "Stretch your neck, move it back to the max and hold", 5 s, repeated 10 times, 2 s between.
- **No left or right:** no both-sides option; instead any item is easy to copy and delete.
- **Length:** no Total time tab. The editor shows the length of the current item; the routine's total belongs on the Settings routine page, designed later.
- **Extensible:** new item types with their own settings must be easy to add later.
- **Start simple (later the same day):** one step structure for now, where repeat off means a plain timed step, so Add step opens the editor directly and there is one editor; asked for an objective opinion, recorded in topic 2.
- **Placeholders:** examples appear as placeholder text in empty fields (for example "Relax" or "5 s"), not as prefilled values.

Agent decisions, open to revision:

- **Design review:** no screen is built here; the sketch is recorded in the design folder as Proposed.
- **Examples:** the user's four steps (neck stretch with holds, shoulders counted, left hand with holds, relax) are the reference cases, kept short in line with the short-routine scope.

## Non-goals

- Swift, project, or test changes; the model, storage, and schema version (I54).
- The editor's final design (I38), execution rules such as pause and recovery (I39), and the guidance screen (I40).
- Sounds and speech beyond what a timing rule needs to name (I41, I42).

## Plan

Tick an item only when it is done.

- [x] Update the roadmap for the split: I37 as this design, a new I54 row for the model and storage, and the order and design topics to match.
- [x] Lay out the four example steps as timelines in a 15-minute Break, showing which parts are timed and which are counted.
- [x] Draft options with a recommendation for each topic: counted repetitions with no known duration, holds, a cadence or click, both sides, gaps between repetitions and sides, get-ready time, whether a step has instructions besides its name, and how a routine with counted parts fits the fixed Break and is shown as fitting or not.
- [x] Draft defaults, bounds, and rounding for the recommended rules, and what makes a step or routine invalid.
- [x] Add a rough wireframe of what a step must capture to the design folder, marked Proposed, and link it.
- [x] List what I54 and I39 inherit, including the decisions they still need, such as whether a run keeps its own copy of the routine.
- [x] User review, round 1; record decisions. Round 2 if needed.
- [x] Update the mission's Guided Break section and the design folder to match, still marked as not built.
- [x] Check links and `git diff --check`; record in Results.
- [x] User: walk the four example steps through a 5- and a 15-minute Break; record in Results as user-reported.
- [x] Set `Status: verified` and move the roadmap row to Completed.
- [x] Open the PR; fix correctness findings from the Codex review and rerun the affected checks.

## Checks

Agent-run: relative links resolve and `git diff --check` is clean. No build or `scripts/test.sh`, because no Swift or project files change.

User-reported:

1. Approve the timing rules in the PR.
2. For each example step, and for the whole routine, check its length or how its counted part is handled, in a 15-minute Break and in a 5-minute Break, including whether the routine fits and what rest is left.

Stays unverified: everything about real behavior, since nothing is built.

## Design proposal

Built on the user's direction above and revised after two rounds of discussion about step types (topic 2). Review round 1 on 2026-12-01 accepted every recommendation.

### Topic 1: what to call the parts

| Option | For | Against |
| --- | --- | --- |
| **A. Steps** (recommended) | Already the word in the mission and I36; reads naturally ("Step 2 of 4") | None significant |
| B. Items | Neutral, very generic | Sounds like a list in an app, not an activity |
| C. Moves | Short and friendly | Odd for "Relax"; ties the app to exercise |

Recommendation: A. With topic 2's single step form there are no step types to name yet.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 2: one step form, with Repeat set to Once by default

The discussion went: two types behind a segmented control (first draft) → types chosen from an Add step menu (second draft, still shown as screen 14) → the user's suggestion of one structure in which repeat off means a timed step. Assessed as objectively as possible:

| | One form (recommended) | Types chosen from a menu |
| --- | --- | --- |
| Screens to build now | One editor; Add step opens it directly | A menu plus an editor that changes with the type |
| Saved model now | One step shape | A type tag and a shape per type, with migrations per type |
| The two current needs | Fully covered: Repeat 1 is "Relax 30 s"; Repeat 10 is the neck stretch | Covered |
| A third, different type later | Needs a type choice then: the menu (screen 14) and a type tag, added by a migration | Already in place |
| Risk | If several new types arrive soon, the later step costs a little rework | Code and screens built for types that may never come |

Verdict: the one form is the better choice now. Nothing on the roadmap needs a third type, a menu in SwiftUI is cheap to add later, and the schema-version migrations already exist to tag old steps with a type when one arrives. Building for types now would be speculation. The user's instinct to start simple is right.

Rather than a switch, the form uses the repeat count itself, which removes a control:

| Field | Shown | Example: Relax | Example: neck stretch |
| --- | --- | --- | --- |
| Name or description | Always, optional | "Relax" | "Stretch your neck, move it back to the max and hold" |
| Duration (of each repetition) | Always | 30 s | 5 s |
| Repeat | Always; 1 reads "Once" | Once | 10 × |
| Wait after each | Only when Repeat is 2 or more | (hidden) | 2 s |

Length = repeat × (duration + wait after each). With Repeat at Once there is no wait, so the length is the duration: Relax is 30 s. The neck stretch is 10 × (5 + 2) = 70 s (1:10). One formula covers both.

Choices inside the form:

- **N repetitions have N waits**, including one after the last (round 2, below), which also gives a moment to move to the next step.
- **One text field** for name or description, which may wrap, since the user's steps are sentences.
- **Name optional:** an unnamed step shows its time, for example "30 s" or "10 × 5 s, wait 2 s".
- **Every repetition is timed,** so nothing in a routine is untimed. This resolves the I36 problem of counted repetitions with no known length: a repetition the user would count gets a time each, such as shoulders up, 3 s.
- **No both sides:** "Left hand down" and "Right hand down" are two steps, and Duplicate makes the second in one tap (I38).

Decision: recommendation accepted, round 1, 2026-12-01.

Round 2, 2026-12-01, during the walkthrough. User: totals that are not round numbers confuse people, so N repetitions should have exactly N waits; 5 s × 10 with 5 s between is then 5 × 10 + 5 × 10 = 100 s. Agent's view: agreed. The total is easy to predict, the wait after the last repetition doubles as a moment to get into the next position, and at the end of a routine it simply joins the rest. The label "Time between" would then mislead, since there is a wait after the last repetition too, so the field becomes **Wait after each**. "Pause" and "Rest" were avoided, because the timer's Pause and the rest after the routine already use those words. Decision: N waits, labelled "Wait after each".

### Topic 3: the example routine as timelines

Shoulders are shown at 3 s each with no wait, as an illustration. Lengths follow round 2: N repetitions, N waits.

```text
Step                        Timeline                     Settings                  Length
Stretch your neck…          [5]·2·[5]·2 … [5]·2          5 s, 10 ×, wait 2 s         1:10
Shoulders up                [3][3][3] … [3]              3 s, 10 ×, no wait          0:30
Left hand down…             [5]·2·[5]·2 … [5]·2          5 s, 10 ×, wait 2 s         1:10
Relax                       [──────── 30 ────────]       30 s, once                  0:30
                                                                            Total   3:20

[n] = a timed repetition, ·n· = a wait after it
```

| Break | Routine | Rest after the routine | Fits |
| --- | --- | --- | --- |
| 15 min | 3:20 | 11:40 | Yes |
| 5 min | 3:20 | 1:40 | Yes |
| 3 min | 3:20 | none | No: 20 s too long; only a plain Break can start (I36 rules) |

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 4: keeping it easy to extend

Simple now, without closing the door:

1. **One place owns a step's rules:** its fields, bounds, length, validity, and row text. Nothing else in the app calculates step time.
2. **Steps turn into timed segments** ("Repetition 3 of 10", "Wait", or the whole duration), each with a length. The routine total, the fits-the-Break check, guidance (I40), and cues (I41, I42) read segments, not step fields. This is what guidance needs anyway, so it is not extra work.
3. **When a second, different kind of step is needed,** add a type choice (the Add step menu, screen 14, kept as Proposed for that day), a type tag in saved data with a migration that marks existing steps as the current kind, and the new kind's fields and segments. Totals, guidance, and cues stay unchanged.
4. **Routine data this version cannot read,** such as a kind of step from a newer version, or damaged data, makes only that routine unusable rather than breaking the timer. This is separate from an unsupported overall `schemaVersion`, which keeps today's policy (defaults in memory, nothing written at launch, claimed on the first save) unless the user agrees a change; I54 keeps the two apart.

Recommendation: adopt this as the rule I54 builds to.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 5: defaults, bounds, and invalid steps

Whole seconds throughout. User, 2026-12-01: every time field has the same range, 1 s to 60 min, rather than limits per field; wait after each may also be 0. The Break, not the field limits, keeps routines short. New steps start with empty fields showing examples as placeholder text, except Repeat, which starts at Once.

| Field | Placeholder or start | Allowed |
| --- | --- | --- |
| Name or description | Placeholder "Relax" | Empty, or up to 200 characters |
| Duration | Placeholder "30 s" | 1 s – 60 min |
| Repeat | Starts at Once | 1 – 100 |
| Wait after each | Placeholder "0 s"; hidden at Once | 0 s – 60 min |

A step is invalid if its duration is missing or a value is out of range. The editor does not save an invalid step; invalid saved data makes the routine unusable with the reason, as in the I36 behavior table. A routine with no steps, or longer than the Break, cannot start (I36). No cap on routine length is proposed; the Break is the limit.

Decision: recommendation accepted, round 1, 2026-12-01.

### Topic 6: get-ready time

| Option | For | Against |
| --- | --- | --- |
| **A. None built in; use a step such as "Get ready", 5 s, once** (recommended) | No new rule; the user decides where it goes | One more step to add |
| B. A routine setting, a few seconds before the first step | Automatic | A second kind of timing outside steps |
| C. Before every step | Smooth transitions | Adds time the user did not plan; hard to see in the total |

Decision: recommendation accepted, round 1, 2026-12-01.

### Step editor sketch

A rough sketch of what the editor must capture, Proposed for I38's design review: [screen 12](../design/guided-break.md#12-step-editor-proposed) (the neck stretch filled in) and [screen 13](../design/guided-break.md#13-new-step-proposed) (a new step showing placeholders, with Repeat at Once and Wait after each hidden). [Screen 14](../design/guided-break.md#14-add-step-menu-for-later), the Add step menu, is kept as Proposed for when a second kind of step is needed.

### What I54 and I39 inherit

- **I54:** the one step form, its fields, bounds, and length rule; segments as the one way steps describe time; one place that owns a step's rules; unreadable newer data making a routine unusable; the routine choice and what the Focus alert named; whether a run keeps its own copy of the routine, which I39 must agree before I54 stores anything.
- **I39:** guidance moves through segments against the one Break deadline; pause, relaunch, and missed segments; whether Back and Skip exist.
- **I38:** copy, delete, and reorder steps; the routine total and the fits-the-Break hint on the Settings routine page.
- **I41:** which segment boundaries get a click or sound (for example each repetition's start and end).

## Results

Agent-run, 2026-12-01: every relative link and heading anchor in the changed Markdown resolves; the text wireframes keep their box widths; `python3 scripts/make-design-mockups.py` writes 18 SVGs and regenerates them identically; `git diff --check` is clean. No Swift or project files changed, so `scripts/test.sh` was not run.

User-reported, 2026-12-01: review round 1 accepted every recommendation after two revisions of topic 2 (step types → one step form).

User-reported, 2026-12-01: walked the four example steps through a 15-, 5-, and 3-minute Break; during it the user changed the wait rule to N waits for N repetitions (round 2), and after the update confirmed every result as expected: neck and left hand 1:10 each, shoulders 0:30, relax 0:30, total 3:20; 11:40 and 1:40 of rest in a 15- and 5-minute Break; 20 s too long for a 3-minute Break.

Remaining limitations: nothing is built, so no behavior is verified; the editor screens are sketches for I38's design review.

### Review

Codex review of the PR, posted 2026-12-01: the design is sound and the arithmetic consistent (70 + 30 + 70 + 30 = 200 s). One finding, fixed:

- **[P2] Planning documents still described two step types.** The roadmap's I37 and I54 design topics still spoke of a first and second type and left settled topics open, the mission's "Design still to do" still called combined timing and both sides undecided, and the I38 row still pointed at screen 05. All three now state the final one-form rules and list only genuinely open decisions; I38 points at screens 12 and 13.

Its three non-blocking handoff notes were recorded for I54: in the roadmap's I54 topic and row, and in topic 4 above. They cover keeping an unsupported overall `schemaVersion` (today's policy) apart from an unusable routine, making the Once rule explicit for saved data along with boundary tests, and agreeing the per-run routine copy before I54 stores anything.

Agent-run after the fix, 2026-12-01: every relative link and heading anchor in the changed Markdown resolves, and `git diff --check` is clean. No mockups changed.
