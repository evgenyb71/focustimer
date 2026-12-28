#!/usr/bin/env python3
"""Draws the design mockups in specs/ios/design/mockups/ as SVG files.

Mockups show design intent only; they are not screenshots of the app and are not part of the build.
Colours follow ios/FocusTimer/FocusTimer/Palette.swift (light by default). Standard library only.

    python3 scripts/make-design-mockups.py            # writes specs/ios/design/mockups/guided-break/
    python3 scripts/make-design-mockups.py OUT_DIR    # writes somewhere else, for a look before replacing

Each screen is written on its own (NN-name.svg) and in overview boards of three (overview-*.svg).
To add a screen: write a function that draws on a Phone, add it to SCREENS, and list it in a board.
"""
import sys
from pathlib import Path
from xml.sax.saxutils import escape

ROOT = Path(__file__).resolve().parent.parent
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else ROOT / "specs/ios/design/mockups/guided-break"

# Light values from Palette.swift.
BG_TOP, BG_BOTTOM = "#FCF5E8", "#EDDECC"
CARD, BORDER = "#FCF9F2", "#D9CCBD"
TEXT, SECONDARY, MESSAGE = "#000000", "#4C4742", "#1F544F"
FOCUS, BREAK, AMBER = "#1F635E", "#3B6336", "#94520A"
# Mockup-only colours: sheets, steppers, switches, destructive text.
SHEET, CONTROL, CONTROL_OFF, DESTRUCTIVE = "#F6EFE5", "#EFE6DA", "#DDD3C6", "#A3231F"
PLACEHOLDER = "#9A918A"   # placeholder text in empty fields
FONT = "-apple-system, 'SF Pro Text', 'Helvetica Neue', Helvetica, Arial, sans-serif"
ROUNDED = "'SF Pro Rounded', -apple-system, 'Helvetica Neue', Helvetica, Arial, sans-serif"

PW, PH = 360, 760   # phone screen, in points
GAP = 48
TOP = 90


class Phone:
    def __init__(self):
        self.parts = []
        self.background = "bg"

    def add(self, s):
        self.parts.append(s)

    def text(self, x, y, s, size=15, weight=400, fill=TEXT, anchor="start", family=FONT, spacing=0):
        ls = f' letter-spacing="{spacing}"' if spacing else ""
        self.add(f'<text x="{x}" y="{y}" font-family="{family}" font-size="{size}" font-weight="{weight}" '
                 f'fill="{fill}" text-anchor="{anchor}"{ls}>{escape(s)}</text>')

    def caps(self, x, y, s, fill=SECONDARY, anchor="start"):
        self.text(x, y, s.upper(), size=11, weight=600, fill=fill, anchor=anchor, spacing=0.6)

    def card(self, y, h, fill=CARD, stroke=BORDER, width=1, tint=None, x=16, w=PW - 32):
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="16" fill="{fill}" stroke="{stroke}" stroke-width="{width}"/>')
        if tint:
            color, opacity = tint
            self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="16" fill="{color}" fill-opacity="{opacity}"/>')

    def group(self, y, h, dashed=False, opacity=1):
        dash = ' stroke-dasharray="5 4"' if dashed else ""
        op = f' opacity="{opacity}"' if opacity != 1 else ""
        self.add(f'<rect x="16" y="{y}" width="{PW - 32}" height="{h}" rx="14" fill="{CARD}" stroke="{BORDER}"{dash}{op}/>')

    def button(self, y, label, fill, x=None, w=None, h=50):
        """A filled capsule. Like the app's buttons, it fits its label and is centred unless a width is given."""
        if w is None:
            w = len(label) * 9 + 56
        if x is None:
            x = (PW - w) / 2
        self.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{h / 2}" fill="{fill}"/>')
        self.text(x + w / 2, y + h / 2 + 6, label, size=17, fill="#FFFFFF", anchor="middle")

    def round_icon(self, cx, cy, kind, fill=FOCUS):
        self.add(f'<rect x="{cx - 22}" y="{cy - 17}" width="44" height="34" rx="17" fill="{fill}"/>')
        if kind == "gear":
            self.add(f'<circle cx="{cx}" cy="{cy}" r="7" fill="none" stroke="#fff" stroke-width="2.5" stroke-dasharray="3 2.5"/>'
                     f'<circle cx="{cx}" cy="{cy}" r="3" fill="#fff"/>')
        elif kind == "pause":
            self.add(f'<rect x="{cx - 5}" y="{cy - 6}" width="3.5" height="12" fill="#fff"/>'
                     f'<rect x="{cx + 1.5}" y="{cy - 6}" width="3.5" height="12" fill="#fff"/>')
        elif kind == "resume":
            self.add(f'<path d="M{cx - 4} {cy - 7} l11 7 -11 7 Z" fill="#fff"/>')
        elif kind == "x":
            self.add(f'<path d="M{cx - 5} {cy - 5} L{cx + 5} {cy + 5} M{cx + 5} {cy - 5} L{cx - 5} {cy + 5}" '
                     f'stroke="#fff" stroke-width="2.4" stroke-linecap="round"/>')

    def chevron(self, x, y, color=SECONDARY):
        self.add(f'<path d="M{x} {y - 6} L{x + 5} {y} L{x} {y + 6}" fill="none" stroke="{color}" stroke-width="2" '
                 f'stroke-linecap="round" stroke-linejoin="round"/>')

    def divider(self, y, x=32, w=PW - 64):
        self.add(f'<line x1="{x}" y1="{y}" x2="{x + w}" y2="{y}" stroke="{BORDER}"/>')

    def stepper(self, x, y):
        self.add(f'<rect x="{x}" y="{y}" width="94" height="32" rx="16" fill="{CONTROL}"/>'
                 f'<line x1="{x + 47}" y1="{y + 8}" x2="{x + 47}" y2="{y + 24}" stroke="{BORDER}"/>')
        self.text(x + 23, y + 22, "−", size=20, anchor="middle")
        self.text(x + 71, y + 22, "+", size=20, anchor="middle")

    def check(self, x, y, color=FOCUS):
        """A checkmark, the iOS list mark for the selected row."""
        self.add(f'<path d="M{x - 6} {y} L{x - 2} {y + 5} L{x + 7} {y - 6}" fill="none" stroke="{color}" '
                 f'stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>')

    def info(self, x, y, color=FOCUS):
        """An info button (ⓘ), the iOS control for a row's details, here to edit it."""
        self.add(f'<circle cx="{x}" cy="{y}" r="10" fill="none" stroke="{color}" stroke-width="1.8"/>'
                 f'<circle cx="{x}" cy="{y - 4.5}" r="1.4" fill="{color}"/>'
                 f'<line x1="{x}" y1="{y - 1}" x2="{x}" y2="{y + 5}" stroke="{color}" stroke-width="2" stroke-linecap="round"/>')

    def cup(self, x, y):
        self.add(f'<g transform="translate({x},{y})"><rect x="4" y="14" width="34" height="26" rx="6" fill="{AMBER}"/>'
                 f'<path d="M38 20 q10 0 10 7 q0 7 -10 7" fill="none" stroke="{AMBER}" stroke-width="4"/>'
                 f'<rect x="-2" y="42" width="46" height="5" rx="2.5" fill="{AMBER}"/></g>')

    def svg(self, x, uid):
        return (f'<g transform="translate({x},{TOP})">'
                f'<rect x="-8" y="-8" width="{PW + 16}" height="{PH + 16}" rx="52" fill="#1C1A19"/>'
                f'<clipPath id="clip{uid}"><rect width="{PW}" height="{PH}" rx="44"/></clipPath>'
                f'<g clip-path="url(#clip{uid})">'
                f'<rect width="{PW}" height="{PH}" fill="url(#{self.background})"/>'
                f'<rect x="{PW / 2 - 60}" y="11" width="120" height="34" rx="17" fill="#1C1A19"/>'
                + "".join(self.parts) + "</g></g>")


# Shared pieces


def sheet(p, title, action="Done", y=54, center=False):
    """A sheet over a dimmed screen."""
    p.add(f'<rect width="{PW}" height="{PH}" fill="#000" fill-opacity="0.25"/>')
    p.add(f'<rect x="0" y="{y}" width="{PW}" height="{PH}" rx="28" fill="{SHEET}"/>')
    p.add(f'<rect x="{PW / 2 - 18}" y="{y + 7}" width="36" height="5" rx="2.5" fill="#CFC4B7"/>')
    if center:
        p.text(PW / 2, y + 46, title, size=17, weight=700, anchor="middle")
    else:
        p.text(24, y + 46, title, size=20, weight=700)
    if action:
        p.text(PW - 24, y + 46, action, size=17, weight=600, fill=FOCUS, anchor="end")


def header(p, title="Focus / Break Timer", sub="Run Focus, confirm, then run Break.", buttons=("gear", "x"), dim=False):
    if dim:
        p.add('<g opacity="0.6">')
    p.text(20, 92, title, size=22, weight=700)
    if sub:
        p.text(20, 114, sub, size=14, fill=SECONDARY)
    x = PW - 42
    for b in reversed(buttons):
        p.round_icon(x, 88, b)
        x -= 54
    if dim:
        p.add("</g>")


def duration_card(p, y=136, routine=("Desk stretches · 2 min 40 s", BREAK), break_text="15 min", locked=False):
    """The idle duration card. With routine None (Plain Break) it has no routine line, as today."""
    p.card(y, 214 if routine else 160)
    p.caps(36, y + 32, "Focus Timer")
    p.text(36, y + 56, "45 min", size=17, weight=600)
    p.stepper(PW - 126, y + 24)
    p.divider(y + 78)
    p.caps(36, y + 108, "Break Timer")
    p.text(36, y + 132, break_text, size=17, weight=600)
    p.stepper(PW - 126, y + 100)
    if not routine:
        return
    label, color = routine
    p.add(f'<rect x="28" y="{y + 152}" width="{PW - 56}" height="46" rx="12" fill="{color}" fill-opacity="0.10"/>')
    if color == AMBER:
        p.add(f'<g transform="translate(48 {y + 175})" fill="none" stroke="{color}" stroke-width="2" '
              f'stroke-linejoin="round" stroke-linecap="round"><path d="M0 -10 L10 8 H-10 Z M0 -3 V1"/>'
              f'<circle cy="4.5" r="1" fill="{color}" stroke="none"/></g>')
    else:
        p.add(f'<circle cx="48" cy="{y + 175}" r="9" fill="none" stroke="{color}" stroke-width="2"/>'
              f'<path d="M48 {y + 169} L48 {y + 175} L52 {y + 178}" stroke="{color}" stroke-width="2" fill="none" stroke-linecap="round"/>')
    p.text(66, y + 180, label, size=15, weight=600, fill=color)
    if not locked:
        p.chevron(PW - 46, y + 175, color)


# Screens


def idle_main(p, routine, break_text="15 min", messages=("Set durations and press Start.",)):
    """The idle main screen as I52 proposes it: Settings in the header and no ×, since there is nothing to cancel."""
    header(p, buttons=("gear",))
    duration_card(p, routine=routine, break_text=break_text)
    y = 136 + (214 if routine else 160) + 16
    height = 150 + 20 * (len(messages) - 1)
    p.card(y, height)
    p.caps(PW / 2, y + 40, "Ready", anchor="middle")
    p.text(PW / 2, y + 94, "--:--", size=48, weight=600, family=ROUNDED, anchor="middle")
    for i, line in enumerate(messages):
        p.text(PW / 2, y + 128 + i * 20, line, size=14, fill=MESSAGE, anchor="middle")
    p.button(y + height + 20, "Start", FOCUS)


def clock_change(p):
    idle_main(p, None, messages=("The device time changed.", "The timer has been cancelled."))


def routine_recovery(p):
    idle_main(p, None, messages=("The Break routine could not be restored.", "The timer has been cancelled."))


MISSING_CHOICE = ("The selected routine is no longer available.", "Plain Break has been selected.")


def missing_choice(p):
    idle_main(p, None, messages=MISSING_CHOICE)


def main_routine_chosen(p):
    idle_main(p, ("Desk stretches · 3 min 20 s ↻", BREAK))


def completed_choice(p):
    header(p, buttons=("gear",))
    duration_card(p, routine=("Desk stretches · 3 min 20 s ↻", BREAK))
    green = "#286D40"
    p.card(370, 190, tint=(green, 0.10), stroke="#91AC91", width=2)
    p.add('<circle cx="180" cy="422" r="25" fill="#286D40"/>'
          '<path d="M170 423 L178 432 L191 411" stroke="white" fill="none" stroke-width="4" '
          'stroke-linecap="round" stroke-linejoin="round"/>')
    p.text(180, 482, "Cycle complete", 25, 700, anchor="middle")
    for i, line in enumerate(("Restart for another Focus, or press Done", "to finish.")):
        p.text(180, 509 + 19 * i, line, 14, fill=MESSAGE, anchor="middle")
    p.button(578, "Restart", green)
    p.button(644, "Done", SECONDARY)


def locked_choice(p):
    header(p, buttons=("pause", "x"), sub="Run Focus, confirm, then")
    p.text(20, 132, "run Break.", size=14, fill=SECONDARY)
    duration_card(p, y=152, routine=("Desk stretches · 3 min 20 s ↻", BREAK), locked=True)
    p.add('<rect x="28" y="163" width="304" height="55" rx="10" fill="#1F635E" opacity=".10"/>'
          '<path d="M30 171 V211" stroke="#1F635E" stroke-width="4" stroke-linecap="round"/>')
    p.card(386, 190, tint=(FOCUS, 0.12), stroke="#789891", width=2)
    p.text(180, 434, "Focus", 26, 700, FOCUS, "middle")
    p.caps(180, 457, "Running", anchor="middle")
    p.text(180, 511, "12:27", 46, 600, FOCUS, "middle")
    p.text(180, 550, "Break Timer will wait for confirmation.", 14, fill=MESSAGE, anchor="middle")
    p.add('<g opacity="0.25">')
    p.button(596, "Start", SECONDARY)
    p.add("</g>")


def main_plain_break(p):
    idle_main(p, None)


def main_routine_unavailable(p):
    idle_main(p, ("Desk stretches needs 3 min 20 s", AMBER), break_text="3 min")


def routine_list(p, y, rows, editable):
    """The routine choice as an iOS list (I52): a checkmark marks the chosen row; in Settings an info button
    on each routine edits it. None (Plain Break) can be chosen but not edited. An unavailable routine dims
    its name, never its reason."""
    n = len(rows)
    p.group(y, n * 62 + (54 if editable else 0))
    for i, (checked, name, detail, dim) in enumerate(rows):
        ry = y + i * 62
        if i:
            p.divider(ry, x=56, w=PW - 72)
        if checked:
            p.check(38, ry + 30)
        p.add('<g opacity="0.45">' if dim else "<g>")
        p.text(60, ry + 27, name, size=16, weight=600)
        p.add("</g>")
        if dim:
            detail = "⚠︎ " + detail
        p.text(60, ry + 47, detail, size=13, fill=AMBER if dim else SECONDARY)
        if editable and i:
            p.info(PW - 46, ry + 31)
    if editable:
        ny = y + n * 62
        p.divider(ny, x=32, w=PW - 48)
        p.text(32, ny + 33, "+  New Break routine", size=16, weight=600, fill=FOCUS)


REPEATING_DETAIL = "3 min 20 sec · ↻ Repeats until Break ends"


def break_routine_picker(p):
    """I52: the choice only, the same list as Settings without the edit buttons."""
    idle_main(p, ("Desk stretches · 3 min 20 sec", BREAK))
    sheet(p, "Break routine", y=250)
    routine_list(p, 322, [
        (False, "None", "Plain Break, countdown only", False),
        (True, "Desk stretches", REPEATING_DETAIL, False),
        (False, "Eye rest", "1 min · 14 min rest", False),
        (False, "Neck reset", "No steps yet", True),
    ], editable=False)


def settings_row(p, y, label, value=None, color=TEXT, chevron=True):
    p.text(32, y + 33, label, size=16, weight=600, fill=color)
    if value:
        p.text(PW - 50, y + 33, value, size=14, fill=SECONDARY, anchor="end")
    if chevron:
        p.chevron(PW - 40, y + 28)


def settings_more(p, y):
    """Help and About (I55), each opening its own page inside Settings."""
    p.group(y, 108)
    settings_row(p, y, "Help")
    p.divider(y + 54)
    settings_row(p, y + 54, "About")


def settings_with_cues(p, y):
    """The sounds and vibration row (I69) above Help and About."""
    p.group(y, 162)
    for i, label in enumerate(("Sounds and vibration", "Help", "About")):
        if i:
            p.divider(y + i * 54)
        settings_row(p, y + i * 54, label)


def switch(p, x, y, on, scale=1):
    w, h = 50 * scale, 30 * scale
    p.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{h / 2}" fill="{FOCUS if on else CONTROL_OFF}"/>'
          f'<circle cx="{x + (w - h / 2 if on else h / 2)}" cy="{y + h / 2}" r="{h / 2 - 2.5}" fill="#FFFFFF"/>')


CUE_SWITCHES = [("Sound at each new step", True), ("Vibrate at each new step", True),
                ("Vibrate at each repetition", False), ("Vibrate at each wait", False),
                ("Vibrate when rest begins", False)]


def cues_page(p, denied=False):
    """Screen 42 (I69): one switch for each cue. The sound says why it is unavailable while alerts are denied."""
    back_bar(p, "Sounds and vibration", back="")
    p.caps(32, 150, "During a Guided Break")
    extra = 60 if denied else 0
    p.group(162, len(CUE_SWITCHES) * 54 + extra)
    y = 162
    for i, (label, on) in enumerate(CUE_SWITCHES):
        if i:
            p.divider(y)
        p.text(32, y + 33, label, size=16)
        switch(p, PW - 82, y + 12, on)
        if denied and i == 0:
            for k, line in enumerate(("Notifications are off, so there is no", "sound. Turn them on in Settings >",
                                      "Notifications > FocusTimer.")):
                p.text(32, y + 54 + k * 18, line, size=13, fill=AMBER)
            y += extra
        y += 54
    for k, line in enumerate(("These play only while FocusTimer is open.", "Your iPhone may add its own vibration to",
                              "the sound.")):
        p.text(32, y + 26 + k * 18, line, size=13, fill=SECONDARY)


def cues_page_large(p):
    """Labels wrap at the largest text size and the switches stay at the trailing edge."""
    back_bar(p, "Sounds and vibration", back="")
    y = 162
    p.text(32, 150, "During a Guided Break", size=22, weight=600, fill=SECONDARY)
    p.group(y, 700)
    for i, (lines, on) in enumerate(((("Sound at", "each new", "step"), True), (("Vibrate at", "each new", "step"), True),
                                     (("Vibrate at", "each"), False))):
        if i:
            p.divider(y)
        for k, line in enumerate(lines):
            p.text(32, y + 56 + k * 58, line, size=47)
        switch(p, PW - 82, y + 86, on)
        y += 204


def in_dark(draw):
    """The same drawing with the dark palette values."""
    def dark(p):
        draw(p)
        body = "".join(p.parts)
        for light, value in {SHEET: "#26211F", CARD: "#302B28", BORDER: "#4C4540", TEXT: "#FFF", SECONDARY: "#CCC4BA",
                             CONTROL_OFF: "#5A524C", AMBER: "#F2AD54", f'fill="{FOCUS}" text': 'fill="#73C7BF" text',
                             f'stroke="{FOCUS}"': 'stroke="#73C7BF"'}.items():
            body = body.replace(light, value)
        p.parts = [body]
    return dark


def settings_general(p):
    sheet(p, "Settings")
    p.caps(32, 150, "Routines")
    routine_list(p, 162, [
        (False, "None", "Plain Break, countdown only", False),
        (True, "Desk stretches", "4 steps · 3 min 20 s", False),
        (False, "Eye rest", "2 steps · 1 min", False),
        (False, "Neck reset", "No steps", False),
    ], editable=True)
    settings_with_cues(p, 488)


def settings_no_routines(p):
    sheet(p, "Settings")
    p.caps(32, 150, "Routines")
    p.group(162, 76)
    p.button(178, "New Break routine", FOCUS, x=32, w=PW - 64, h=44)
    settings_with_cues(p, 270)


def settings_authoring_list(p):
    """Interim Settings: the routine list for authoring only, then Help and About (I55). No None row or checkmarks
    until I40 makes choosing work. A row opens its routine editor; a damaged routine offers only removal."""
    p.caps(32, 150, "Routines")
    rows = [("Desk stretches", "4 steps · 3:20", False), ("Eye rest", "No steps yet", False),
            ("Morning set", "Can't be read", True)]
    p.group(162, len(rows) * 62 + 54)
    for i, (name, detail, damaged) in enumerate(rows):
        y = 162 + i * 62
        if i:
            p.divider(y, x=32, w=PW - 48)
        p.text(32, y + 27, name, size=16, weight=600, fill=SECONDARY if damaged else TEXT)
        p.text(32, y + 47, detail, size=13, fill=AMBER if damaged else SECONDARY)
        p.chevron(PW - 40, y + 31)
    y = 162 + len(rows) * 62
    p.divider(y, x=32, w=PW - 48)
    p.text(32, y + 33, "+  New Break routine", size=16, weight=600, fill=FOCUS)
    settings_more(p, y + 74)


def settings_authoring(p):
    sheet(p, "Settings")
    settings_authoring_list(p)


def settings_authoring_empty(p):
    sheet(p, "Settings")
    p.caps(32, 150, "Routines")
    p.group(162, 76)
    p.button(178, "New Break routine", FOCUS, x=32, w=PW - 64, h=44)
    settings_more(p, 270)


def name_field(p, y, value, placeholder=False):
    p.caps(32, y, "Name")
    p.group(y + 12, 50)
    p.text(32, y + 43, value, size=16, fill=PLACEHOLDER if placeholder else TEXT)


def routine_new(p):
    """Creating a routine: a modal page with Cancel and Save; Save is unavailable until the name has text."""
    sheet(p, "New Break routine", action=None, center=True)
    p.text(24, 100, "Cancel", size=17, fill=FOCUS)
    p.text(PW - 24, 100, "Save", size=17, weight=700, fill=PLACEHOLDER, anchor="end")
    name_field(p, 150, "Desk stretches", placeholder=True)
    p.text(32, 251, "STEPS", size=11, weight=600, fill=SECONDARY)
    p.group(264, 50)
    p.text(32, 296, "+  Add step", size=16, weight=600, fill=FOCUS)


def routine_page(p):
    """An existing routine in I38: its name and Delete. I56 adds the steps and grows it into screen 4."""
    sheet(p, "Desk stretches", action=None, center=True)
    p.add(f'<path d="M32 88 L26 94 L32 100" fill="none" stroke="{FOCUS}" stroke-width="2.4" '
          f'stroke-linecap="round" stroke-linejoin="round"/>')
    p.text(38, 100, "Settings", size=17, fill=FOCUS)
    name_field(p, 150, "Desk stretches")
    p.group(244, 54)
    p.text(32, 277, "Delete Break routine", size=16, weight=600, fill=DESTRUCTIVE)


def action_sheet(p, message_lines, action, cancel="Cancel"):
    """The standard iOS confirmation: a message, a destructive action, and Cancel, at the bottom."""
    p.add(f'<rect width="{PW}" height="{PH}" fill="#000" fill-opacity="0.25"/>')
    top = PH - 40 - 56 - 10 - (len(message_lines) * 20 + 30) - 56
    h = len(message_lines) * 20 + 30 + 56
    p.add(f'<rect x="10" y="{top}" width="{PW - 20}" height="{h}" rx="14" fill="#FFFFFF" fill-opacity="0.96"/>')
    for k, line in enumerate(message_lines):
        p.text(PW / 2, top + 28 + k * 20, line, size=13, fill=SECONDARY, anchor="middle")
    ay = top + len(message_lines) * 20 + 30
    p.add(f'<line x1="10" y1="{ay}" x2="{PW - 10}" y2="{ay}" stroke="{BORDER}"/>')
    p.text(PW / 2, ay + 35, action, size=18, fill=DESTRUCTIVE, anchor="middle")
    cy = top + h + 10
    p.add(f'<rect x="10" y="{cy}" width="{PW - 20}" height="56" rx="14" fill="#FFFFFF"/>')
    p.text(PW / 2, cy + 35, cancel, size=18, weight=600, fill=FOCUS, anchor="middle")


def routine_delete_confirm(p):
    routine_page(p)
    action_sheet(p, ["Delete “Desk stretches”?", "This can't be undone."], "Delete Break routine")


def damaged_remove_confirm(p):
    settings_authoring(p)
    action_sheet(p, ["“Morning set” can't be read, so it", "can't be opened. Remove it?"], "Remove routine")


def routine_editor_i36(p):
    """Screen 4 as agreed in I36; kept for screen 14, which shows it behind the Add step menu."""
    sheet(p, "Desk stretches", action="Edit")
    p.caps(32, 140, "Name")
    p.group(150, 46)
    p.text(32, 179, "Desk stretches", size=16)
    p.caps(32, 230, "Steps")
    steps = [("Stretch your neck", "10 × 5 s", "50 s"), ("Shoulders up", "10 × 3 s", "30 s"),
             ("Left hand down", "10 × 5 s", "50 s"), ("Relax", "30 s", "30 s")]
    p.group(240, len(steps) * 56 + 50)
    for i, (name, timing, length) in enumerate(steps):
        y = 240 + i * 56
        if i:
            p.divider(y)
        for k in range(3):
            p.add(f'<rect x="30" y="{y + 22 + k * 5}" width="12" height="2" rx="1" fill="{SECONDARY}" opacity="0.5"/>')
        p.text(52, y + 26, name, size=15, weight=600)
        p.text(52, y + 45, timing, size=13, fill=SECONDARY)
        p.text(PW - 32, y + 33, length, size=14, fill=SECONDARY, anchor="end")
    y = 240 + len(steps) * 56
    p.divider(y)
    p.text(32, y + 32, "+  Add step", size=16, weight=600, fill=FOCUS)
    p.card(y + 66, 70, tint=(BREAK, 0.10), stroke=BREAK)
    p.text(36, y + 94, "Total 2 min 40 s", size=16, weight=700, fill=BREAK)
    p.text(36, y + 116, "Fits your 15 min Break: 12:20 rest", size=13, fill=SECONDARY)
    p.text(32, y + 172, "Share routine", size=16, weight=600, fill=FOCUS)
    p.text(32, y + 206, "Delete routine", size=16, weight=600, fill=DESTRUCTIVE)


def step_editor(p):
    sheet(p, "Step", action=None, center=True)
    p.text(24, 100, "Cancel", size=17, fill=FOCUS)
    p.text(PW - 24, 100, "Save", size=17, weight=700, fill=FOCUS, anchor="end")
    p.caps(32, 140, "Name")
    p.group(150, 66)
    p.text(32, 177, "Stretch your neck, move it back", size=16)
    p.text(32, 199, "to the max", size=16)
    p.caps(32, 252, "Timing")
    p.add(f'<rect x="16" y="262" width="{PW - 32}" height="36" rx="18" fill="{CONTROL}"/>'
          f'<rect x="{PW / 2}" y="265" width="{PW / 2 - 19}" height="30" rx="15" fill="#FFFFFF"/>')
    p.text(PW / 4 + 8, 286, "Total time", size=14, fill=SECONDARY, anchor="middle")
    p.text(PW * 3 / 4 - 8, 286, "Repetitions", size=14, weight=600, anchor="middle")
    rows = [("Repetitions", "10"), ("Hold each", "5 s"), ("Pause between", "0 s")]
    p.group(312, len(rows) * 54 + 54)
    for i, (label, value) in enumerate(rows):
        y = 312 + i * 54
        if i:
            p.divider(y)
        p.text(32, y + 33, label, size=15)
        p.text(PW - 136, y + 33, value, size=15, weight=600, anchor="end")
        p.stepper(PW - 126, y + 11)
    y = 312 + len(rows) * 54
    p.divider(y)
    p.text(32, y + 33, "Both sides, left then right", size=15)
    p.add(f'<rect x="{PW - 84}" y="{y + 14}" width="52" height="30" rx="15" fill="{CONTROL_OFF}"/>'
          f'<circle cx="{PW - 68}" cy="{y + 29}" r="13" fill="#FFFFFF"/>')
    p.card(y + 76, 62, tint=(BREAK, 0.10), stroke=BREAK)
    p.text(36, y + 113, "Step length 50 s", size=16, weight=700, fill=BREAK)


TOO_LONG_REASON = "Needs 3 min 20 sec. Break is 3 min."


def confirmation(p, choice="guided", minutes=15):
    header(p, buttons=("x",))
    corrected = choice == "corrected"
    p.card(152, 330 if corrected else 304, tint=(AMBER, 0.12), stroke=AMBER, width=2)
    p.cup(156, 178)
    p.text(180, 267, "Focus complete", 28, 700, AMBER, "middle")
    p.divider(303)
    if minutes == 3:
        choice = "long"
    title, detail, action = {
        "guided": ("Desk stretches", REPEATING_DETAIL, "Start Guided Break"),
        "corrected": ("Plain Break", MISSING_CHOICE, "Start Break"),
        "plain": ("Plain Break", "Countdown only", "Start Break"),
        "long": ("Desk stretches", "⚠︎ " + TOO_LONG_REASON, "Start Plain Break"),
    }[choice]
    p.text(36, 347, title, 18, 600)
    p.text(324, 347, "Change", 16, 600, FOCUS, "end")
    if corrected:
        for i, line in enumerate(detail):
            p.text(180, 381 + i * 21, line, 14, fill=MESSAGE, anchor="middle")
    else:
        p.text(36, 381, detail, 14, fill=AMBER if choice == "long" else SECONDARY)
    p.text(36, 444 if corrected else 422, f"Break · {minutes} min", 15, 600, AMBER)
    p.button(510 if corrected else 486, action, AMBER)


def large_choice(p):
    """The scrolled confirmation at the largest text size, with a 50-character routine name."""
    p.add('<g transform="translate(0,-80)">')
    p.card(68, 634, tint=(AMBER, 0.12), stroke=AMBER, width=2)
    p.text(36, 138, "Focus complete", 31, 700, AMBER)
    p.divider(148)
    for i, line in enumerate(("Morning", "stretches for", "shoulders,", "neck and", "forearms")):
        p.text(36, 198 + i * 45, line, 39, 600)
    p.text(36, 439, "Change", 32, 600, FOCUS)
    for i, line in enumerate(("3 min 20 sec", "↻ Repeats until", "Break ends")):
        p.text(36, 498 + i * 41, line, 32, 400, SECONDARY)
    p.text(36, 655, "Break · 15 min", 33, 600, AMBER)
    p.add(f'<rect x="24" y="722" width="312" height="100" rx="42" fill="{AMBER}"/>')
    for i, line in enumerate(("Start Guided", "Break")):
        p.text(180, 761 + i * 37, line, 32, 600, "#ffffff", "middle")
    p.add("</g>")


def picker_while_waiting(p, minutes=15):
    confirmation(p, minutes=minutes)
    sheet(p, "Break routine", y=302)
    detail = TOO_LONG_REASON if minutes == 3 else REPEATING_DETAIL
    routine_list(p, 374, [
        (False, "None", "Plain Break, countdown only", False),
        (True, "Desk stretches", detail, minutes == 3),
        (False, "Eye rest", f"1 min · {minutes - 1} min rest", False),
        (False, "Neck reset", "No steps yet", True),
    ], editable=False)


def guidance(p, *, step=1, lines=("Stretch your neck",), label="Repetition 3 of 10",
             clock="0:05", remaining="14:46", upcoming="Shoulders up", paused=False, run=None):
    subtitle = f"Desk stretches · Run {run}" if run else "Desk stretches"
    header(p, "Guided Break", subtitle, ("resume" if paused else "pause", "x"))
    p.card(146, 392, tint=(BREAK, 0.07 if paused else 0.14), stroke=BREAK, width=1 if paused else 2)
    p.caps(36, 183, f"Step {step} of 4", BREAK)
    if paused:
        p.text(324, 188, "Paused", 24, 700, AMBER, "end")
    for i, line in enumerate(lines):
        p.text(180, 244 + (i - (len(lines) - 1) / 2) * 28, line, 23, 700, TEXT, "middle")
    if label:
        p.text(180, 320, label, 17, 600, BREAK, "middle")
    p.text(180, 410, clock, 76, 600, BREAK, "middle", ROUNDED)
    p.divider(459)
    p.text(36, 503, "Break remaining", 16, fill=SECONDARY)
    p.text(324, 504, remaining, 21, 600, BREAK, "end", ROUNDED)
    if upcoming:
        p.caps(36, 589, f"Next · Run {run + 1}" if run and step == 4 else "Next step")
        p.text(36, 617, upcoming, 18, 600, SECONDARY)


def rest(p):
    header(p, "Break", "", ("pause", "x"))
    p.card(146, 340, tint=(BREAK, 0.14), stroke=BREAK, width=2)
    p.add(f'<path d="M162 235 Q145 194 205 184 Q210 240 166 238 L192 204 Z" fill="{BREAK}"/>')
    p.text(180, 286, "Rest", 28, 700, BREAK, "middle")
    p.text(180, 372, "11:40", 64, 600, BREAK, "middle", ROUNDED)
    p.text(180, 432, "Routine complete", 17, 500, MESSAGE, "middle")


def notifications_off(p, draw):
    draw(p)
    p.text(180, 712, "Notifications are off", 14, 400, SECONDARY, "middle")


def large_guidance(p):
    p.round_icon(264, 86, "pause")
    p.round_icon(318, 86, "x")
    p.card(132, 585, tint=(BREAK, 0.14), stroke=BREAK, width=2)
    p.text(36, 184, "Step 1 of 4", 29, 600, BREAK)
    p.text(36, 251, "Stretch", 46, 700)
    p.text(36, 305, "your neck", 46, 700)
    p.text(36, 369, "Repetition", 32, 600, BREAK)
    p.text(36, 409, "3 of 10", 32, 600, BREAK)
    p.text(180, 520, "0:05", 96, 600, BREAK, "middle", ROUNDED)
    p.divider(560)
    p.text(36, 616, "Break remaining", 30, 500, SECONDARY)
    p.text(36, 681, "14:46", 52, 600, BREAK, family=ROUNDED)


def dark_guidance(p):
    guidance(p, paused=True)
    colors = {CARD: "#302B28", BORDER: "#4C4540", TEXT: "#FFFFFF", SECONDARY: "#CCC4BA",
              BREAK: "#99CC8A", AMBER: "#F2AD54"}
    body = "".join(p.parts)
    for light, dark in colors.items():
        body = body.replace(light, dark)
    p.background = "night"
    p.parts = ['<linearGradient id="night" x2="0" y2="1"><stop stop-color="#26211F"/>'
               '<stop offset="1" stop-color="#1A1714"/></linearGradient>', body]


def add_step_menu(p):
    """Choosing a type when adding: a menu from Add step, over the routine editor."""
    routine_editor_i36(p)
    p.add(f'<rect width="{PW}" height="{PH}" fill="#000" fill-opacity="0.12"/>')
    x, y, w = 28, 506, 286
    items = [("Timed", "One duration, like Relax 30 s"), ("Repeat", "Timed repetitions, with a wait")]
    p.add(f'<rect x="{x}" y="{y}" width="{w}" height="{len(items) * 60}" rx="14" fill="#FFFFFF" '
          f'stroke="{BORDER}"/>')
    for i, (name, detail) in enumerate(items):
        iy = y + i * 60
        if i:
            p.divider(iy, x=x + 12, w=w - 24)
        p.text(x + 18, iy + 26, name, size=16, weight=600)
        p.text(x + 18, iy + 46, detail, size=13, fill=SECONDARY)
        if name == "Timed":
            p.add(f'<circle cx="{x + w - 30}" cy="{iy + 30}" r="10" fill="none" stroke="{BREAK}" stroke-width="2"/>'
                  f'<path d="M{x + w - 30} {iy + 24} L{x + w - 30} {iy + 30} L{x + w - 26} {iy + 33}" stroke="{BREAK}" '
                  f'stroke-width="2" fill="none" stroke-linecap="round"/>')
        else:
            p.add(f'<path d="M{x + w - 40} {iy + 27} a10 10 0 0 1 18 -3 m0 -5 v5 h-5 M{x + w - 20} {iy + 33} '
                  f'a10 10 0 0 1 -18 3 m0 5 v-5 h5" fill="none" stroke="{BREAK}" stroke-width="2" '
                  f'stroke-linecap="round" stroke-linejoin="round"/>')


EXAMPLE_STEPS = [
    ("Stretch your neck", "10 × 5 sec, wait 2 sec", "1 min 10 sec"),
    ("Shoulders up", "10 × 3 sec", "30 sec"),
    ("Left hand down", "10 × 5 sec, wait 2 sec", "1 min 10 sec"),
    ("Relax", "30 sec", "30 sec"),
]


def back_bar(p, title, right=None, back="Settings"):
    """A page pushed inside Settings: back to Settings, the title, and an optional button on the right."""
    sheet(p, title, action=None, center=True)
    p.add(f'<path d="M32 88 L26 94 L32 100" fill="none" stroke="{FOCUS}" stroke-width="2.4" '
          f'stroke-linecap="round" stroke-linejoin="round"/>')
    p.text(38, 100, back, size=17, fill=FOCUS)
    if right:
        p.text(PW - 24, 100, right, size=17, weight=600, fill=FOCUS, anchor="end")


def routine_editor_page(p, steps, editing=False, repeats=False):
    """I56: the routine page grown into the editor. Steps show their I37 timing and length; the total has no
    Break check (I52). Edit shows delete controls and reorder handles; Done ends it."""
    back_bar(p, "Desk stretches", right=("Done" if editing else "Edit") if steps else None)
    name_field(p, 140, "Desk stretches")
    p.caps(32, 236, "Steps")
    y = 248
    p.group(y, len(steps) * 56 + (0 if editing else 50))
    for i, (name, timing, length) in enumerate(steps):
        if i:
            p.divider(y, x=32, w=PW - 48)
        tx = 32
        if editing:
            p.add(f'<circle cx="42" cy="{y + 28}" r="10" fill="{DESTRUCTIVE}"/>'
                  f'<line x1="37" y1="{y + 28}" x2="47" y2="{y + 28}" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/>')
            tx = 64
        p.text(tx, y + 26, name, size=15, weight=600)
        p.text(tx, y + 45, timing, size=13, fill=SECONDARY)
        if editing:
            for k in range(3):
                p.add(f'<rect x="{PW - 52}" y="{y + 22 + k * 6}" width="18" height="2" rx="1" fill="{SECONDARY}"/>')
        else:
            p.text(PW - 32, y + 34, length, size=14, fill=SECONDARY, anchor="end")
        y += 56
    if not editing:
        if steps:
            p.divider(y, x=32, w=PW - 48)
        p.text(32, y + 32, "+  Add step", size=16, weight=600, fill=FOCUS)
        y += 50
    if steps:
        p.group(y + 20, 116)
        p.text(32, y + 51, "Total", size=16, weight=600)
        p.text(PW - 32, y + 51, "3 min 20 sec", size=16, weight=600, anchor="end")
        y += 70
        p.divider(y, x=32, w=PW - 48)
        p.text(32, y + 27, "Repeat routine", size=16, weight=600)
        p.text(32, y + 47, "Repeat until the Break ends.", size=13, fill=SECONDARY)
        track = FOCUS if repeats else CONTROL_OFF
        thumb = 312.5 if repeats else 292.5
        p.add(f'<rect x="277" y="{y + 17}" width="51" height="31" rx="15.5" fill="{track}"/>'
              f'<circle cx="{thumb}" cy="{y + 32.5}" r="13.5" fill="#fff"/>')
        y += 66
    p.group(y + 20, 54)
    p.text(32, y + 53, "Delete Break routine", size=16, weight=600, fill=DESTRUCTIVE)


def routine_editor(p):
    routine_editor_page(p, EXAMPLE_STEPS)


def routine_editor_empty(p):
    routine_editor_page(p, [])


def routine_editor_reorder(p):
    routine_editor_page(p, EXAMPLE_STEPS, editing=True, repeats=True)


def wheel(p, y, minutes, seconds):
    """An inline minutes-and-seconds wheel, opened under a time field: 0 to 60 min, 0 to 59 s."""
    p.add(f'<rect x="32" y="{y + 61}" width="{PW - 64}" height="30" rx="8" fill="{CONTROL}"/>')
    for col, (value, low, high, unit) in enumerate([(minutes, 0, 60, "min"), (seconds, 0, 59, "s")]):
        cx = PW / 2 - 60 + col * 110
        for d in range(-2, 3):
            v = value + d
            if low <= v <= high:
                op = 1 if d == 0 else (0.45 if abs(d) == 1 else 0.2)
                p.add(f'<g opacity="{op}">')
                p.text(cx, y + 82 + d * 28, str(v), size=19 if d == 0 else 17, weight=600 if d == 0 else 400,
                       anchor="end")
                p.add("</g>")
        p.text(cx + 8, y + 82, unit, size=16, weight=600)


def step_sheet(p, title, save, name_lines, fields, length, placeholder_name=False, hint=None, actions=None,
               wheel_under=None):
    """The I56 step editor: a sheet over Settings with Cancel and Save. fields: (label, value, kind), where kind is
    value, placeholder, invalid, or stepper. Wait after each shows only from 2 repetitions."""
    sheet(p, title, action=None, center=True, y=64)
    p.text(24, 110, "Cancel", size=17, fill=FOCUS)
    p.text(PW - 24, 110, "Save", size=17, weight=700, fill=FOCUS if save else PLACEHOLDER, anchor="end")
    p.caps(32, 150, "Name or description (optional)")
    p.group(162, 24 + 22 * len(name_lines))
    for k, line in enumerate(name_lines):
        p.text(32, 188 + 22 * k, line, size=16, fill=PLACEHOLDER if placeholder_name else TEXT)
    y = 162 + 24 + 22 * len(name_lines) + 24
    extra = 150 if wheel_under is not None else 0
    p.group(y, 54 * len(fields) + extra)
    fy = y
    for i, (label, value, kind) in enumerate(fields):
        if i:
            p.divider(fy, x=32, w=PW - 48)
        p.text(32, fy + 33, label, size=15)
        if kind == "stepper":
            p.text(PW - 136, fy + 33, value, size=15, weight=600, anchor="end")
            p.stepper(PW - 126, fy + 11)
        else:
            fill = {"placeholder": PLACEHOLDER, "invalid": AMBER}.get(kind, TEXT)
            p.add(f'<rect x="{PW - 126}" y="{fy + 11}" width="94" height="32" rx="10" fill="{CONTROL}"/>')
            p.text(PW - 79, fy + 33, value, size=15, weight=400 if kind == "placeholder" else 600, fill=fill,
                   anchor="middle")
        fy += 54
        if wheel_under == i:
            wheel(p, fy, *wheel_under_values(fields[i][1]))
            fy += 150
    y = fy + 20
    p.group(y, 50)
    p.text(32, y + 31, "Step length", size=16, weight=600)
    p.text(PW - 32, y + 31, length, size=16, weight=600, fill=TEXT if length != "—" else SECONDARY, anchor="end")
    y += 50
    if hint:
        text, color = hint
        p.text(32, y + 24, text, size=13, fill=color)
        y += 30
    if actions:
        p.group(y + 20, 100)
        duplicate_enabled = actions == "both"
        p.text(32, y + 51, "Duplicate step", size=16, weight=600, fill=FOCUS if duplicate_enabled else PLACEHOLDER)
        p.divider(y + 70, x=32, w=PW - 48)
        p.text(32, y + 101, "Delete step", size=16, weight=600, fill=DESTRUCTIVE)


def wheel_under_values(value):
    """Minutes and seconds for a value such as "30 s" or "1:30"."""
    if value.endswith(" s"):
        return 0, int(value[:-2])
    minutes, seconds = value.split(":")
    return int(minutes), int(seconds)


EDIT_FIELDS = [("Duration", "5 s", "value"), ("Repeat", "10 ×", "stepper"), ("Wait after each", "2 s", "value")]
NECK = ["Stretch your neck, move it back to", "the max and hold"]


def step_editor_repeat(p):
    step_sheet(p, "Step", True, NECK, EDIT_FIELDS, "1:10", actions="both")


def step_editor_new(p):
    step_sheet(p, "New step", False, ["Relax"], [("Duration", "0 s", "placeholder"), ("Repeat", "Once", "stepper")],
               "—", placeholder_name=True, hint=("Set a duration to save this step.", SECONDARY))


def step_duration_wheel(p):
    step_sheet(p, "New step", True, ["Relax"], [("Duration", "30 s", "value"), ("Repeat", "Once", "stepper")],
               "30 s", placeholder_name=True, wheel_under=0)


def step_invalid(p):
    step_sheet(p, "Step", False, NECK, [("Duration", "0 s", "invalid")] + EDIT_FIELDS[1:], "—",
               hint=("Duration must be 1 s to 60 min.", AMBER), actions="delete")


def step_discard_confirm(p):
    step_editor_repeat(p)
    action_sheet(p, ["Discard your changes to this step?"], "Discard Changes", cancel="Keep Editing")


HELP_SECTIONS = [
    ("Focus and Break", ["Set how long Focus and Break last, then", "tap Start. When Focus ends, the timer", "waits: Break starts only when you tap", "Start Break, or OK on the Focus alert.", "When Break ends, Restart begins another", "cycle and Done finishes."]),
    ("Alerts", ["FocusTimer alerts you when Focus or", "Break ends, even when the app is closed.", "If alerts are off, turn them on in", "Settings > Notifications > FocusTimer."]),
    ("Break routines", ["Here in Settings you can design Break", "routines: named lists of short timed",
                        "steps, such as stretches. A step can", "repeat, with a wait after each repetition.",
                        "Turn on Repeat routine to run the", "whole routine again until the Break",
                        "ends."]),
]


def help_page(p, *, scrolled=True):
    """Screen 28, at the top or scrolled to the one-minute example."""
    back_bar(p, "Help")
    y = 140
    sections = HELP_SECTIONS[-1:] if scrolled else HELP_SECTIONS
    for title, lines in sections:
        p.text(32, y, title, size=17, weight=700)
        for k, line in enumerate(lines):
            p.text(32, y + 26 + k * 21, line, size=15, fill=TEXT)
        y += 26 + len(lines) * 21 + 30

    p.text(32, y, "Try a one-minute routine", size=17, weight=700)
    y += 26
    for paragraph in [
        ["In Settings, tap New Break routine.", "Name your routine, then tap Add step."],
        ["Name the step “Look into the distance”.", "Set Duration to 10 seconds, Repeat to 3,",
         "and Wait after each to 10 seconds."],
        ["Save the step, then save the routine.", "Each of the three repeats includes a",
         "10-second wait, even the last one.", "That adds up to one minute."],
    ]:
        for line in paragraph:
            p.text(32, y, line, size=15, fill=TEXT)
            y += 21
        y += 12


def about_page(p):
    """I55: About, the minimum until I58: name, version and build, and where data stays."""
    back_bar(p, "About")
    p.text(PW / 2, 178, "FocusTimer", size=22, weight=700, anchor="middle")
    p.text(PW / 2, 204, "Version 1.0 (1)", size=15, fill=SECONDARY, anchor="middle")
    p.group(238, 76)
    p.text(32, 266, "Your timers and routines stay on this", size=15)
    p.text(32, 288, "iPhone. No account, no tracking.", size=15)


# Stable ID (file name) → caption, drawing function, and annotations. Annotations are design notes drawn
# below the phone, never app text. Numbers match the screen catalogue in specs/ios/design/ and are never reused.
# I31: duration entry and the largest-text timer. Sizes at the largest text follow the built screenshots
# (a headline is about 52 points, so "240 min" is about 190 points wide).

LONG_ROUTINE = ("Morning", "stretches for", "shoulders,", "neck and", "forearms")


def duration_pill(p, x, y, w, h, value, size, is_open):
    """A duration that can be tapped: tinted with a chevron, filled while its wheel is open."""
    p.add(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="12" fill="{FOCUS}" fill-opacity="{1 if is_open else 0.12}"/>')
    color = "#FFFFFF" if is_open else FOCUS
    pad, arm = (12, 4.5) if size < 30 else (16, 9)
    p.text(x + pad, y + h / 2 + size * 0.36, value, size=size, weight=600, fill=color)
    cx, cy = x + w - pad - arm, y + h / 2
    d = -arm / 2 if is_open else arm / 2
    p.add(f'<path d="M{cx - arm} {cy - d} L{cx} {cy + d} L{cx + arm} {cy - d}" fill="none" stroke="{color}" '
          f'stroke-width="{2 if size < 30 else 4}" stroke-linecap="round" stroke-linejoin="round"/>')


def minutes_wheel(p, y, value, low, high, size=20, pitch=32):
    """The minutes wheel under a duration, three rows, each with its unit."""
    p.add(f'<rect x="28" y="{y + pitch}" width="{PW - 56}" height="{pitch}" rx="8" fill="{CONTROL}"/>')
    for d in (-1, 0, 1):
        if low <= value + d <= high:
            p.add(f'<g opacity="{1 if d == 0 else 0.45}">')
            p.text(PW / 2, y + pitch * (d + 1.5) + size * 0.36, f"{value + d} min", size=size,
                   weight=600 if d == 0 else 400, anchor="middle")
            p.add("</g>")


def active_row(p, y, h, color, paused=False):
    p.add(f'<rect x="26" y="{y}" width="{PW - 52}" height="{h}" rx="10" fill="{color}" fill-opacity="{0.06 if paused else 0.12}"/>'
          f'<rect x="26" y="{y + 6}" width="4" height="{h - 12}" rx="2" fill="{color}" fill-opacity="{0.45 if paused else 1}"/>')


def routine_row(p, y, label, locked=False):
    p.add(f'<rect x="28" y="{y}" width="{PW - 56}" height="46" rx="12" fill="{BREAK}" fill-opacity="0.10"/>'
          f'<circle cx="48" cy="{y + 23}" r="9" fill="none" stroke="{BREAK}" stroke-width="2"/>'
          f'<path d="M48 {y + 17} V{y + 23} L52 {y + 26}" stroke="{BREAK}" stroke-width="2" fill="none" stroke-linecap="round"/>')
    p.text(66, y + 28, label, size=15, weight=600, fill=BREAK)
    if not locked:
        p.chevron(PW - 46, y + 23, BREAK)


def durations(p, y, focus=25, rest=5, opened=None, active=None, routine=None):
    """The duration card at normal text sizes. Returns the y of its lower edge."""
    rows, start = [("Focus", focus, FOCUS, 240), ("Break", rest, BREAK, 120)], y
    parts, p.parts = p.parts, []
    y += 12
    for i, (name, minutes, color, high) in enumerate(rows):
        if active == name:
            active_row(p, y, 52, color)
        p.text(40, y + 32, name, size=17, weight=600, fill=color if active == name else SECONDARY)
        if active:
            p.text(PW - 40, y + 32, f"{minutes} min", size=17, weight=600, anchor="end")
        else:
            duration_pill(p, 104, y + 4, 112, 44, f"{minutes} min", 17, opened == name)
            p.stepper(PW - 126, y + 10)
        y += 52
        if opened == name:
            minutes_wheel(p, y + 4, minutes, 1, high)
            y += 108
        y += 8
        if i == 0:
            p.divider(y)
            y += 8
    if routine:
        routine_row(p, y, routine, locked=active is not None)
        y += 54
    y += 4
    body, p.parts = p.parts, parts
    p.card(start, y - start)
    p.parts += body
    return y


ROUTINE_LINE = "Desk stretches · 3 min 20 s ↻"


def i31_idle(p, opened=None, **values):
    header(p, buttons=("gear",))
    y = durations(p, 136, opened=opened, routine=ROUTINE_LINE, **values) + 16
    p.card(y, 150)
    p.caps(PW / 2, y + 40, "Ready", anchor="middle")
    p.text(PW / 2, y + 94, "--:--", size=48, weight=600, family=ROUNDED, anchor="middle")
    p.text(PW / 2, y + 128, "Set durations and press Start.", size=14, fill=MESSAGE, anchor="middle")
    p.button(y + 170, "Start", FOCUS)


def i31_cycle_complete(p):
    header(p, buttons=("gear",))
    y = durations(p, 136) + 16
    green = "#286D40"
    p.card(y, 178, tint=(green, 0.10), stroke="#91AC91", width=2)
    p.add(f'<circle cx="180" cy="{y + 46}" r="25" fill="{green}"/>'
          f'<path d="M170 {y + 47} L178 {y + 56} L191 {y + 35}" stroke="white" fill="none" stroke-width="4" '
          'stroke-linecap="round" stroke-linejoin="round"/>')
    p.text(180, y + 106, "Cycle complete", 25, 700, anchor="middle")
    for i, line in enumerate(("Restart for another Focus, or press Done", "to finish.")):
        p.text(180, y + 133 + 19 * i, line, 14, fill=MESSAGE, anchor="middle")
    p.button(y + 194, "Restart", green)
    p.button(y + 256, "Done", SECONDARY)


def i31_focus_running(p):
    header(p, buttons=("pause", "x"), sub="Run Focus, confirm, then")
    p.text(20, 132, "run Break.", size=14, fill=SECONDARY)
    y = durations(p, 152, active="Focus", routine=ROUTINE_LINE) + 16
    p.card(y, 190, tint=(FOCUS, 0.12), stroke="#789891", width=2)
    p.text(180, y + 48, "Focus", 26, 700, FOCUS, "middle")
    p.caps(180, y + 71, "Running", anchor="middle")
    p.text(180, y + 125, "12:27", 48, 600, FOCUS, "middle", ROUNDED)
    p.text(180, y + 164, "Break Timer will wait for confirmation.", 14, fill=MESSAGE, anchor="middle")
    p.add('<g opacity="0.25">')
    p.button(y + 210, "Start", SECONDARY)
    p.add("</g>")


def large_durations(p, opened=None):
    """The duration card at the largest text size, scrolled below the header."""
    p.card(64, 1000)
    y = 80
    for i, (name, minutes, high) in enumerate((("Focus", 240, 240), ("Break", 120, 120))):
        p.text(36, y + 44, name, size=52, weight=600, fill=SECONDARY)
        duration_pill(p, 36, y + 64, 254, 72, f"{minutes} min", 52, opened == name)
        p.stepper(36, y + 148)
        y += 198
        # Below the buttons, so opening the wheel never moves them.
        if opened == name:
            minutes_wheel(p, y - 6, minutes, 1, high, size=44, pitch=58)
            y += 180
        if i == 0:
            p.divider(y)
            y += 16
    p.add(f'<rect x="28" y="{y}" width="304" height="230" rx="12" fill="{BREAK}" fill-opacity="0.10"/>')
    p.text(40, y + 60, "Desk stretches", size=42, weight=600, fill=BREAK)


def large_header(p, buttons):
    for x, kind in zip((236, 312), buttons):
        p.add(f'<g transform="translate({x} 96) scale(1.6)">')
        p.round_icon(0, 0, kind)
        p.add("</g>")


def large_running(p, name, clock, color, paused=False, minutes=(25, 5), routine=None):
    """Running or paused at accessibility sizes: the countdown first, the locked durations below."""
    large_header(p, ("resume" if paused else "pause", "x"))
    p.card(140, 292, tint=(color, 0.07 if paused else 0.12), stroke=color, width=1 if paused else 2)
    p.text(180, 212, name, 58, 700, color, "middle")
    p.text(180, 268, "PAUSED" if paused else "RUNNING", 42, 600, SECONDARY, "middle")
    p.text(180, 388, clock, 88 if len(clock) > 5 else 96, 600, SECONDARY if paused else color, "middle", ROUNDED)
    p.card(452, 700)
    y = 464
    for i, (row, value, tone) in enumerate((("Focus", minutes[0], FOCUS), ("Break", minutes[1], BREAK))):
        if row == name:
            active_row(p, y, 132, tone, paused)
        p.text(42, y + 52, row, size=52, weight=600, fill=tone if row == name else SECONDARY)
        p.text(42, y + 112, f"{value} min", size=52, weight=600)
        y += 140
        if i == 0:
            p.divider(y)
            y += 8


def large_running_below(p):
    """The rest of large_running, scrolled to its end, with a 50-character routine name."""
    p.card(-40, 730)
    p.text(42, 106, "Break", size=52, weight=600, fill=SECONDARY)
    p.text(42, 166, "120 min", size=52, weight=600)
    p.add(f'<rect x="28" y="196" width="304" height="478" rx="12" fill="{BREAK}" fill-opacity="0.10"/>')
    for i, line in enumerate(LONG_ROUTINE):
        p.text(42, 258 + i * 52, line, 43, 600, BREAK)
    p.add(f'<circle cx="60" cy="516" r="16" fill="none" stroke="{BREAK}" stroke-width="4"/>'
          f'<path d="M60 506 V516 L68 521" stroke="{BREAK}" stroke-width="4" fill="none" stroke-linecap="round"/>')
    for i, line in enumerate(("3 min", "20 sec ↻")):
        p.text(90, 530 + i * 48, line, 38, 600, BREAK)


SCREENS = {
    "01-main-routine-chosen": ("1 · Main screen, routine chosen", main_routine_chosen,
                               ["↻ appears only when Repeat routine is on.", "Tap the row to choose a routine (2)."]),
    "01-cycle-complete": ("01 · Cycle complete", completed_choice,
                          ["The selection applies to the next cycle."]),
    "01-focus-running": ("01 · Focus running", locked_choice,
                         ["Routine selection is locked until Focus ends."]),
    "02-routine-picker": ("2 · Break routine picker", break_routine_picker,
                          ["Repeat replaces the rest estimate.", "One full run must still fit the Break.", "Unavailable reasons stay readable."]),
    "03-settings-routines": ("3 · Settings with routines", settings_general,
                             ["Tap a row to choose it (checkmark); ⓘ edits.", "None can be chosen, not edited.",
                              "No fit checks here: the main screen checks.", "Controls follow the current Apple HIG (I38)."]),
    "04-routine-editor": ("4 · Routine editor (I39)", routine_editor,
                          ["Total measures one run. Repeat defaults to off.", "Settings never checks the Break length."]),
    "05-step-editor": ("5 · Step editor", step_editor,
                       ["Fields illustrate the four capabilities;", "I37 decides the real ones."]),
    "06-focus-complete-guided": ("6 · Focus complete", confirmation,
                                 ["Start Guided Break opens the first step."]),
    "07-step-running": ("7 · Run 2", lambda p: guidance(p, run=2, remaining="11:26"),
                        ["14 seconds into the second run."]),
    "08-rest": ("8 · Rest", rest, ["3:20 complete. The Break continues."]),
    "09-routine-too-long": ("9 · Unavailable routine", lambda p: confirmation(p, minutes=3),
                            ["The alert cannot start this choice."]),
    "10-settings-empty": ("10 · Settings, no routines yet", settings_no_routines,
                          ["Alternative state of screen 3. No Break routine", "row until a routine exists."]),
    "11-picker-while-waiting": ("11 · Picker while waiting", picker_while_waiting,
                                ["15 min allows four runs and 1:40 of run 5.", "Done closes the picker without starting."]),
    "12-step-editor-proposed": ("12 · Step editor (I56)", step_editor_repeat,
                                ["A sheet over Settings. Tap a time to open", "its wheel (24). 10 × (5 s + 2 s wait) = 1:10.",
                                 "Duplicate saves and adds a copy below."]),
    "13-new-timed-step-proposed": ("13 · New step (I56)", step_editor_new,
                                   ["Grey text is placeholder. Save waits for", "a duration. Repeat starts at Once;",
                                    "Wait after each appears from 2."]),
    "14-add-step-menu-proposed": ("14 · Add step menu (later)", add_step_menu,
                                  ["Set aside: only when a second kind", "of step is needed."]),
    "15-main-plain-break": ("15 · Main screen, Plain Break", main_plain_break,
                            ["Today's idle screen with Settings in place of ×.", "No routine line in Plain mode.",
                             "Completed also gains Settings; it has no × today."]),
    "16-main-routine-unavailable": ("16 · Main screen, routine can't run", main_routine_unavailable,
                                    ["Break shortened to 3 min. Start still runs", "Focus; at Focus complete only Plain Break",
                                     "can start (I36). Tap opens the picker."]),
    "17-settings-authoring": ("17 · Settings, authoring only (I55)", settings_authoring,
                              ["Interim until I40: no None, no checkmarks.", "A row opens its routine editor.",
                               "Help and About each open a page (28, 29)."]),
    "18-settings-authoring-empty": ("18 · Settings, no routines (I55)", settings_authoring_empty,
                                    ["Interim version of 10: the same, without None.", "Help and About open pages 28 and 29."]),
    "19-routine-new": ("19 · New Break routine", routine_new,
                       ["Save is unavailable until the name has text.", "Grey text is placeholder."]),
    "20-routine-page": ("20 · Routine page (I38)", routine_page,
                        ["Name saves when you go back.", "I56 adds steps, growing it into screen 4."]),
    "21-routine-delete-confirm": ("21 · Delete confirmation", routine_delete_confirm,
                                  ["Standard iOS confirmation."]),
    "22-damaged-remove-confirm": ("22 · Remove a damaged routine", damaged_remove_confirm,
                                  ["Tapping a damaged row asks to remove it;", "it is never opened as a blank routine."]),
    "23-routine-editor-empty": ("23 · Routine editor, no steps", routine_editor_empty,
                                ["A new routine: Steps holds only Add step.", "No Edit and no total until it has steps;", "it can be kept empty."]),
    "24-step-duration-wheel": ("24 · Setting a duration", step_duration_wheel,
                               ["Tapping a time opens a minutes and", "seconds wheel in place; tap again to close.",
                                "60 min sets seconds to 0."]),
    "25-step-invalid": ("25 · A step that can't be saved", step_invalid,
                        ["Duration wheeled to 0: Save and Duplicate", "are unavailable; the reason shows in amber",
                         "under the length."]),
    "26-step-discard-confirm": ("26 · Discard changes", step_discard_confirm,
                                ["Cancel after a change. Without changes it", "just closes; swiping down discards."]),
    "27-routine-editor-reorder": ("27 · Reordering steps", routine_editor_reorder,
                                  ["Edit: drag ≡ to reorder, − to delete.", "Repeat is on in this example.",
                                   "Editing keeps the saved switch value."]),
    "28-help": ("28 · Help, scrolled (I53)", help_page,
                ["The example is entered manually.", "The last wait counts toward the minute."]),
    "29-about": ("29 · About (I55)", about_page,
                 ["The minimum until I58. The version comes", "from the app itself."]),
    "30-clock-change": ("30 · Clock change", clock_change,
                        ["The notice replaces the idle hint.", "Starting a new cycle clears it."]),
    "31-routine-recovery": ("31 · Routine recovery", routine_recovery,
                            ["This notice takes priority over the", "generic data repair message."]),
    "32-missing-choice": ("32 · Missing routine at launch", missing_choice,
                          ["A new choice or timer start clears the notice."]),
    "06-large-choice": ("06 · Largest text, scrolled view", large_choice,
                        ["The full name wraps. Scroll to reach the button."]),
    "06-focus-complete-corrected": ("6 · Corrected choice", lambda p: confirmation(p, "corrected"),
                                    ["The user still confirms the Break."]),
    "33-durations": ("33 · Durations", i31_idle,
                     ["Tap a duration to open its wheel.", "− and + change it by one minute."]),
    "34-durations-wheel": ("34 · Wheel open", lambda p: i31_idle(p, "Focus"),
                           ["One wheel at a time. Tap again to close.", "Start, Settings and the picker close it."]),
    "35-durations-complete": ("35 · Cycle complete", i31_cycle_complete,
                              ["Both wheels are closed. Only a tap on a", "duration opens one."]),
    "36-durations-locked": ("36 · Focus running", i31_focus_running,
                            ["Locked rows are plain text at every size.", "The active row keeps its colour and bar."]),
    "37-large-durations": ("37 · Largest text, scrolled", large_durations,
                           ["Buttons always sit below the duration.", "Drawn with the longest values."]),
    "38-large-wheel": ("38 · Largest text, wheel open", lambda p: large_durations(p, "Break"),
                       ["The wheel opens below the buttons, so they", "never move."]),
    "39-large-focus-running": ("39 · Largest text, Focus running",
                               lambda p: large_running(p, "Focus", "240:00", FOCUS, minutes=(240, 120)),
                               ["Title, subtitle, message and Start are hidden.", "The longest countdown stays on one line."]),
    "40-large-break-paused": ("40 · Largest text, Break paused",
                              lambda p: large_running(p, "Break", "04:32", BREAK, paused=True),
                              ["Paused keeps the same layout."]),
    "41-large-running-scrolled": ("41 · Screen 39, scrolled down", large_running_below,
                                  ["A 50-character routine name wraps in full."]),
    "42-sounds-and-vibration": ("42 · Sounds and vibration (I69)", cues_page,
                                ["First launch: only the new-step switches are on.", "Each switch saves at once.",
                                 "I68 adds its own group below."]),
}

# Additional states of existing screens, rendered only on the review boards.
VARIANTS = {
    "cues-denied": ("42 · Notifications off", lambda p: cues_page(p, denied=True),
                    ["The switch keeps its choice and still works.", "The reason goes when notifications are allowed."]),
    "cues-dark": ("42 · Dark appearance", in_dark(cues_page), ["Palette colours."]),
    "cues-large": ("42 · Largest text", cues_page_large, ["Labels wrap; the page scrolls."]),
    "help-top": ("28 · Help (I53)", lambda p: help_page(p, scrolled=False), ["Scroll for the full example."]),
    "single": ("7 · A step running", guidance, ["14 seconds into a 15-minute Break."]),
    "next-run": ("7 · End of run 1", lambda p: guidance(p, run=1, step=4, lines=("Relax",), label="",
                 clock="0:05", remaining="11:45", upcoming="Stretch your neck"),
                 ["Preview the first step of run 2."]),
    "last-run": ("7 · End of Break", lambda p: guidance(p, run=5, step=2, lines=("Shoulders up",),
                 label="Repetition 10 of 10", clock="0:03", remaining="0:03", upcoming=None),
                 ["No further step fits before the deadline."]),
    "step-alerts-off": ("7 · Guided Break", lambda p: notifications_off(p, guidance),
                        ["Fade after three seconds."]),
    "rest-alerts-off": ("8 · Rest", lambda p: notifications_off(p, rest),
                        ["Only if the hint has yet to appear this Break."]),
    "wait": ("7 · Wait", lambda p: guidance(p, label="Wait after repetition 2 of 10",
                                            clock="0:02", remaining="14:48"), ["12 seconds into the Break."]),
    "paused": ("7 · Paused", lambda p: guidance(p, paused=True), ["Both countdowns stay in place."]),
    "last-wait": ("7 · Final wait", lambda p: guidance(p, label="Wait after repetition 10 of 10",
                                                      clock="0:02", remaining="13:52"), ["Step 2 starts at 13:50."]),
    "return": ("7 · Return to the app", lambda p: guidance(p, step=2, lines=("Shoulders up",),
               label="Repetition 2 of 10", clock="0:03", remaining="13:47", upcoming="Left hand down"),
               ["At 1:13, show the current repetition."]),
    "once": ("7 · Once", lambda p: guidance(p, step=4, lines=("Relax",), label="", clock="0:30",
                                           remaining="12:10", upcoming=None), ["The final step leads into rest."]),
    "unnamed": ("7 · Unnamed step", lambda p: guidance(p, step=4, lines=("30 sec",), label="", clock="0:23",
                                            remaining="12:03", upcoming=None), ["Use the duration when no name is set."]),
    "long": ("7 · Longer instruction", lambda p: guidance(p, lines=("Stretch your neck", "and hold until the", "countdown ends")),
             ["Wrap the complete instruction."]),
    "dark": ("7 · Dark appearance", dark_guidance, ["Resume replaces Pause."]),
    "large": ("7 · Largest text layout", large_guidance, ["Stack the labels. Next step follows", "below the visible area."]),
    "plain": ("6 · Plain Break", lambda p: confirmation(p, "plain"), ["Change is available with saved routines."]),
    "short": ("11 · Three-minute Break", lambda p: picker_while_waiting(p, 3), ["One full run exceeds the Break by 20 sec."]),
    "fits": ("11 · Five-minute Break", lambda p: picker_while_waiting(p, 5), ["One full run, then 1:40 of run 2."]),
}

BOARDS = {
    "overview-cues": ("Sounds and vibration (I69)", ["42-sounds-and-vibration", "cues-denied"]),
    "overview-cues-access": ("Sounds and vibration, dark and largest text (I69)", ["cues-dark", "cues-large"]),
    "overview-cues-settings": ("Settings with the new row (I69)", ["03-settings-routines", "10-settings-empty"]),
    "overview-durations": ("Duration entry (I31)", ["33-durations", "34-durations-wheel", "35-durations-complete",
                                                    "36-durations-locked"]),
    "overview-durations-large": ("Largest text (I31)", ["37-large-durations", "38-large-wheel", "39-large-focus-running",
                                                        "40-large-break-paused", "41-large-running-scrolled"]),
    "overview-repeat": ("Repeating a routine", ["next-run", "07-step-running", "last-run"]),
    "overview-notices": ("Ready and cancellation notices", ["15-main-plain-break", "30-clock-change",
                                                           "31-routine-recovery"]),
    "overview-authoring": ("Authoring routines (I38)", ["17-settings-authoring", "19-routine-new", "20-routine-page"]),
    "overview-authoring-states": ("I38 states", ["18-settings-authoring-empty", "21-routine-delete-confirm",
                                                 "22-damaged-remove-confirm"]),
    "overview-main": ("Main screen", ["15-main-plain-break", "01-main-routine-chosen", "16-main-routine-unavailable"]),
    "overview-choose": ("Choosing a routine", ["02-routine-picker", "06-focus-complete-guided", "11-picker-while-waiting"]),
    "overview-manage": ("Managing routines", ["03-settings-routines", "10-settings-empty", "04-routine-editor",
                                              "05-step-editor"]),
    "overview-notifications-off": ("Notifications are off", ["step-alerts-off", "rest-alerts-off"]),
    "overview-follow": ("Following a routine", ["wait", "single", "paused"]),
    "overview-rest": ("From the last wait to rest", ["last-wait", "once", "08-rest"]),
    "overview-return": ("Reading the current step", ["return", "unnamed", "long"]),
    "overview-access": ("Guidance at a glance", ["single", "dark", "large"]),
    "overview-confirm": ("Confirming Break", ["plain", "06-focus-complete-guided", "09-routine-too-long"]),
    "overview-fit": ("Choosing while waiting", ["short", "fits", "11-picker-while-waiting"]),
    "overview-steps": ("Step editor (I56)", ["12-step-editor-proposed", "13-new-timed-step-proposed",
                                                      "14-add-step-menu-proposed"]),
    "overview-editor": ("Routine editor", ["04-routine-editor", "23-routine-editor-empty",
                                                          "27-routine-editor-reorder"]),
    "overview-help": ("Help and About", ["18-settings-authoring-empty", "help-top", "28-help", "29-about"]),
    "overview-step-states": ("Step editor states (I56)", ["24-step-duration-wheel", "25-step-invalid",
                                                                   "26-step-discard-confirm"]),
}

NOTE_LINE = 20


def document(title, names):
    width = len(names) * PW + (len(names) + 1) * GAP
    screens = {**SCREENS, **VARIANTS}
    lines = max(len(screens[name][2]) for name in names)
    height = TOP + PH + 90 + (lines * NOTE_LINE + 12 if lines else 0)
    body, caps = [], []
    for i, name in enumerate(names):
        caption, draw, notes = screens[name]
        phone = Phone()
        draw(phone)
        x = GAP + i * (PW + GAP)
        body.append(phone.svg(x, i))
        caps.append(f'<text x="{x + PW / 2}" y="{TOP + PH + 50}" font-family="{FONT}" font-size="16" '
                    f'font-weight="600" fill="{SECONDARY}" text-anchor="middle">{escape(caption)}</text>')
        for k, note in enumerate(notes):
            prefix = "Note: " if k == 0 else ""
            caps.append(f'<text x="{x + PW / 2}" y="{TOP + PH + 80 + k * NOTE_LINE}" font-family="{FONT}" font-size="14" '
                        f'font-style="italic" fill="{SECONDARY}" text-anchor="middle">{escape(prefix + note)}</text>')
    title_svg = (f'<text x="{GAP}" y="48" font-family="{FONT}" font-size="24" font-weight="700" fill="{TEXT}">{escape(title)}</text>'
                 if title else "")
    return (f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" viewBox="0 0 {width} {height}">'
            f'<defs><linearGradient id="bg" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{BG_TOP}"/>'
            f'<stop offset="1" stop-color="{BG_BOTTOM}"/></linearGradient></defs>'
            f'<rect width="{width}" height="{height}" fill="#FFFFFF"/>{title_svg}'
            f'<text x="{width - GAP}" y="48" font-family="{FONT}" font-size="13" fill="{SECONDARY}" text-anchor="end">'
            f'Mockup, not the app</text>'
            + "".join(body) + "".join(caps) + "</svg>\n")


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    for name in SCREENS:
        (OUT / f"{name}.svg").write_text(document("", [name]))
    for name, (title, names) in BOARDS.items():
        (OUT / f"{name}.svg").write_text(document(title, names))
    print(f"wrote {len(SCREENS) + len(BOARDS)} files to {OUT}")


if __name__ == "__main__":
    main()
