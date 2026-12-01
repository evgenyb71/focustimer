# iOS design

One place for how FocusTimer looks and is meant to look: screenshots of the built app, mockups of planned screens with their text wireframes, and the visual language. Phase specs keep the decisions and evidence; this folder keeps the pictures, so a later phase can find every screen without reading old specs.

- [Built app screens](built-app.md): screenshots of today's app in light and dark and at the largest text size, captured by [capture-design-screens.sh](../../../scripts/capture-design-screens.sh).
- [Visual language](visual-language.md): colours, type, components, and accessibility rules of the built app.
- [Guided Break screens](guided-break.md): the flow and nine screens from [I36](../phases/I36-guided-break-design.md), each with a mockup and a text wireframe.
- [mockups/](mockups/): the SVG files, one per screen plus overview boards, drawn by [make-design-mockups.py](../../../scripts/make-design-mockups.py).

## Status

Every screen has one status. The status here and in each screen document must match.

| Status | Meaning |
| --- | --- |
| Proposed | Drafted for review; not agreed |
| Agreed | The user approved it in a phase spec; not built |
| Built | In the app, in a verified phase; the app is now the reference and the mockup is history |
| Superseded | Replaced by a later design; kept for the record |

A mockup is never evidence of behavior. Built screens are checked in the app, and the phase spec records that check.

## Screen catalogue

| # | Screen | Mockup | Status | Builds it |
| --- | --- | --- | --- | --- |
| 1 | Main screen, routine chosen | [01](mockups/guided-break/01-main-routine-chosen.svg) | Agreed (I36) | I40 |
| 2 | Break routine picker | [02](mockups/guided-break/02-routine-picker.svg) | Agreed (I36) | I40 |
| 3 | Settings: routines, and the empty state | [03](mockups/guided-break/03-settings-routines.svg) | Agreed (I36) | I38 |
| 4 | Routine editor | [04](mockups/guided-break/04-routine-editor.svg) | Agreed (I36) | I38 |
| 5 | Step editor (fields illustrative) | [05](mockups/guided-break/05-step-editor.svg) | Agreed (I36); fields decided in I37 | I38 |
| 6 | Focus complete, guided Break next | [06](mockups/guided-break/06-focus-complete-guided.svg) | Agreed (I36) | I40 |
| 7 | Guided Break, a step running | [07](mockups/guided-break/07-step-running.svg) | Agreed (I36); rules decided in I39 | I40 |
| 8 | Rest after the routine | [08](mockups/guided-break/08-rest.svg) | Agreed (I36) | I40 |
| 9 | Routine longer than the Break | [09](mockups/guided-break/09-routine-too-long.svg) | Agreed (I36) | I40 |

The current screens (idle, Focus and Break running, paused, Focus complete, Cycle complete) are Built and have no mockups: see the [built app screens](built-app.md).

## Working with this folder

- **Changing a screen:** edit its drawing function in the script and its text wireframe together, regenerate, and record the decision in the current phase spec. Change the status if the change is agreed or built.
- **Adding a screen:** add a drawing function and a `SCREENS` entry in the script, a section in the screen document, and a catalogue row here. Number screens in order within their document; do not reuse a number.
- **A new area** (for example Stage 3's Live Activity) gets its own screen document and its own folder under `mockups/`.
- **When a screen is built,** mark it Built here and in its document, link the phase that built it, and recapture the [built app screens](built-app.md#refreshing) with it added. Keep the mockup.

From the repository root, regenerate every mockup (needs only Python 3), or recapture the screenshots (builds the app; use a simulator you are not using):

```sh
python3 scripts/make-design-mockups.py
```

```sh
scripts/capture-design-screens.sh
```

Check the result by opening the files, for example in Xcode, Safari, or on GitHub, and with `git diff`.
