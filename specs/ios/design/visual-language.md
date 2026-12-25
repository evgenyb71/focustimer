# Visual language

How FocusTimer looks today, taken from the built app ([Palette.swift](../../../ios/FocusTimer/FocusTimer/Palette.swift), [ContentView.swift](../../../ios/FocusTimer/FocusTimer/ContentView.swift), and the [screenshots](built-app.md)). Mockups follow it, and new screens should too unless a phase agrees a change. If the code and this page disagree, the code is right; update this page.

## Colour

Every colour has a light and a dark value. Unit tests (`PaletteContrastTests`) check text against its backgrounds for WCAG AA in both themes, so a new text and background pair is added to `Palette` and its test, not chosen in a view.

| Token | Light | Dark | Used for |
| --- | --- | --- | --- |
| `backgroundTop` | `#FCF5E8` | `#26211F` | Screen gradient, top |
| `backgroundBottom` | `#EDDECC` | `#1A1714` | Screen gradient, bottom |
| `card` | `#FCF9F2` | `#302B28` | Cards |
| `cardBorder` | `#D9CCBD` | `#4C4540` | Card outlines, dividers |
| `primaryText` | `#000000` | `#FFFFFF` | Body text (the system primary style) |
| `secondaryText` | `#4C4742` | `#CCC4BA` | Labels, captions, the Done button fill |
| `message` | `#1F544F` | `#9ED6CC` | The status line under the time |
| `focus` | `#1F635E` | `#73C7BF` | Focus: teal |
| `breakTime` | `#3B6336` | `#99CC8A` | Break: sage |
| `focusComplete` | `#94520A` | `#F2AD54` | Focus end: amber |
| `breakComplete` | `#29703D` | `#7AD18C` | Break end (cycle complete): green |

Rules the code applies:

- **Filled buttons** use the light accent in both themes, so their white label stays readable (`Palette.buttonFill`).
- **Card tints** lay the accent over the card: 14% while running, 7% while paused, 12% at an end. The border is the accent at 60% (running), 35% (paused), or 50% (end), 2 points wide, and 1 point while paused or idle.
- **Waiting for Break**, hide the duration card. Show the chosen Break, summary and length inside the amber confirmation card.
- **Meaning by colour** is always repeated in text or a symbol ("Running", "Paused", the phase name), never colour alone.

Guided Break mockups reuse sage for the routine and the guidance screen, since a routine belongs to Break, and amber for "Focus complete" and its warnings. Screen 07 also uses bold amber for “Paused”.

## Type

System fonts with Dynamic Type, scaling to the largest accessibility size.

| Role | Style |
| --- | --- |
| Screen title | `title2`, bold |
| Subtitle | `subheadline`, secondary |
| Section and row labels | `caption`, semibold, uppercase |
| Values (durations) | `headline` |
| End headline ("Focus complete") | `title`, bold |
| Countdown | 48 pt rounded semibold, monospaced digits, scaled with Large Title up to 96 pt, one line |
| Status line | `subheadline`, `message` colour, centred |
| Hints | `footnote`, secondary |

### Long text and Dynamic Type

Apply these rules to every new or revised iOS design and its implementation. Apple’s [Typography guidance](https://developer.apple.com/design/human-interface-guidelines/typography#Supporting-Dynamic-Type) recommends adapting the layout to the chosen text size, minimizing truncation and keeping primary information prominent. FocusTimer applies that guidance as follows.

- **Text and controls.** Use scalable text styles. Wrap names, instructions, messages and action labels at the chosen size. Let rows grow and stack controls or secondary details when space is tight. Avoid shrinking prose or cutting it off with an ellipsis. Keep the complete text accessible visually and with VoiceOver.
- **Overflow.** Allow vertical scrolling when wrapping and stacking are insufficient. Give primary information and actions priority over previews and setup details. Check that every line and control remains reachable.
- **Countdown digits.** Keep each time on one line. Make room by rearranging surrounding content first. If digits still overflow, allow only the slight reduction needed to fit legibly. Keep this adjustment independent of instruction sizing.
- **Guided Break.** Keep both countdowns and controls fixed across steps. Wrap the current instruction first. If it overflows by itself at a standard Dynamic Type size, allow up to 10% reduction for that instruction alone. A long next step never shrinks it. At accessibility sizes, retain the full chosen size. Scroll the instruction and next-step preview together as needed. The preview always wraps at its chosen size.

**Review and verification.** Show how the screen handles long content in the design review. Check the built layout at default and largest accessibility sizes on a narrow supported iPhone, including longer translations and maximum-length user text where applicable. Check for clipping, overlap, inaccessible controls and lost content. Record what was tested in the phase spec. Include VoiceOver and accessibility audit coverage in `--allui`. A mockup alone cannot verify the built layout.

## Layout and components

- **Screen:** a gradient background and one scrolling column of cards with 20-point padding and spacing. Portrait iPhone only.
- **Card:** 16-point corner radius, `card` fill, 1-point `cardBorder` outline.
- **Header:** title and subtitle at the leading edge; filled capsule icon buttons at the trailing edge, in the Focus teal: Settings in idle and Cycle complete, × (Cancel) while running, paused or waiting for Break. Running and paused timers also show Pause or Resume. At accessibility sizes the buttons move above the title.
- **Duration rows:** a label, the duration as a tinted button with a chevron, and − / +. Tapping the duration fills it and opens a minutes wheel under the row. At accessibility sizes the label, duration, − / + and wheel stack; the system wheel keeps its small rows, and the large duration above shows the value. While a timer runs or is paused, the rows are plain text (I31). The active row gets a tinted background and a 4-point accent bar at its leading edge.
- **Status card:** the phase name with its symbol, "Running" or "Paused", and the countdown, in the phase colour; at an end, a large symbol, the headline, and the status line.
- **Buttons:** large filled capsules (`borderedProminent`) that fit their label, centred under the cards, with a regular-weight label. The primary action is labelled Start, Start Break, Start Plain Break, Start Guided Break or Restart and takes the current accent; it stays visible but disabled while a timer runs. Done, under Restart, takes the neutral secondary colour.
- **Symbols:** SF Symbols. Focus `brain.head.profile`, Break `leaf.fill`, Focus end `cup.and.saucer.fill`, Cycle complete `checkmark.circle.fill`, paused `pause.circle.fill`, alerts denied `bell.slash`.

## Accessibility

- VoiceOver reads the status card as one element: the phase, running or paused, and the time left. On Focus complete, Change has its own target. Icon buttons have labels ("Pause timer", "Cancel and reset").
- The main and Settings screens have coverage in Apple's accessibility audit at the default and largest text size ([I28](../phases/I28-accessibility-audit.md)). Its limits: it allows the header subtitle's contrast finding and also any contrast finding that names no element, and it skips the contrast check on scrolled screenfuls, where `PaletteContrastTests` covers the colour pairs instead. A passing audit is therefore not a complete rendered contrast check; [I30](../roadmap.md#version-1) restores reliable coverage, and [I63](../roadmap.md#version-1) aims to remove the allowances. New screens join the audit when they are built and inherit the same targets, not the allowances.
- Text is never clipped at the largest size: layouts move from side by side to stacked instead.

## Mockup conventions

Mockup SVGs are drawn by [make-design-mockups.py](../../../scripts/make-design-mockups.py) with the light values above, on a 360 × 760 point screen. The mockup-only colours (sheet background, control fills, destructive red) are approximations of system styles, not palette tokens. The [I61 guidance board](mockups/guided-break/overview-access.svg) also illustrates dark mode and the largest text layout. I62 checked both guidance layouts in the app.
