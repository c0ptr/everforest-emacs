#!/usr/bin/env python3
"""Render a palette/UI preview for the Everforest Emacs port.

This is a *design mockup*, not a screenshot: it draws a small Emacs-like
frame from the exact palette and the same semantic color assignments the
theme uses.  It is useful for reviewing the six variants side by side.

Usage:
    python3 tools/render-preview.py PALETTE.json preview.png

PALETTE.json is produced by the `preview-palette.json` target in the
Makefile (or by the Emacs one-liner there) and maps "FAMILY-CONTRAST" to a palette
object.  Requires Pillow.
"""

from __future__ import annotations

import json
import sys

from PIL import Image, ImageDraw, ImageFont

S = 2  # supersampling factor
W, H = 1804, 880

PALETTE_PATH = sys.argv[1] if len(sys.argv) > 1 else "palette.json"
OUTPUT_PATH = sys.argv[2] if len(sys.argv) > 2 else "preview.png"

FONT_MENLO = "/System/Library/Fonts/Menlo.ttc"

VARIANTS = [
    ("dark", "hard"), ("dark", "medium"), ("dark", "soft"),
    ("light", "hard"), ("light", "medium"), ("light", "soft"),
]

CELL_W, CELL_H = 540, 300
GAP = 36
MARGIN = 56
LABEL_H = 22


def load_palettes():
    with open(PALETTE_PATH, "r", encoding="utf-8") as handle:
        return json.load(handle)


def font(size: int, index: int = 0) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT_MENLO, size * S, index=index)


class Painter:
    def __init__(self, image: Image.Image):
        self.image = image
        self.draw = ImageDraw.Draw(image)

    def rect(self, x, y, w, h, color):
        self.draw.rectangle(
            [x * S, y * S, (x + w) * S, (y + h) * S], fill=color
        )

    def outline(self, x, y, w, h, color, width=1):
        self.draw.rectangle(
            [x * S, y * S, (x + w) * S, (y + h) * S],
            outline=color,
            width=width * S,
        )

    def text(self, x, y, text, fnt, color):
        self.draw.text((x * S, y * S), text, font=fnt, fill=color)

    def width(self, text, fnt):
        return fnt.getlength(text) / S

    def right_text(self, x_right, y, text, fnt, color):
        self.text(x_right - self.width(text, fnt), y, text, fnt, color)


# --- the sample buffer -------------------------------------------------------
#
# Each line is a list of (TEXT, PALETTE-KEY, STYLE) segments.  The styles
# mirror the theme's face attributes: comments are italic, everything else
# is upright, and color keys map to the same palette slots used in
# everforest-themes.el.
#
# A segment with style "selected" is painted on bg-visual.

CODE = [
    [(";; Everforest for Emacs", "grey1", "italic")],
    [("(", "grey1", None), ("defun", "red", None), (" ", "fg", None),
     ("everforest-load", "green", None), (" ", "fg", None), ("(", "grey1", None),
     ("family", "blue", "selected"), (" ", "fg", None),
     ("contrast", "blue", "selected"), (")", "grey1", None)],
    [("  ", "fg", None), ('"Load a soft, green color scheme."', "green", None)],
    [("  ", "fg", None), ("(", "grey1", None), ("let", "red", None),
     (" ", "fg", None), ("(", "grey1", None), ("(", "grey1", None),
     ("palette", "blue", None), (" ", "fg", None), ("(", "grey1", None),
     ("everforest-palette", "green", None), (" ", "fg", None),
     ("family", "blue", None), (" ", "fg", None), ("contrast", "blue", None),
     (")", "grey1", None), (")", "grey1", None), (")", "grey1", None)],
    [("    ", "fg", None), ("(", "grey1", None), ("when", "red", None),
     (" ", "fg", None), ("(", "grey1", None), ("eq", "green", None),
     (" ", "fg", None), ("family", "blue", None), (" ", "fg", None),
     ("'", "grey1", None), ("light", "aqua", None), (")", "grey1", None)],
    [("      ", "fg", None), ("(", "grey1", None), ("setq", "red", None),
     (" ", "fg", None), ("contrast", "blue", None), (" ", "fg", None),
     ("'", "grey1", None), ("medium", "aqua", None), (")", "grey1", None)],
    [("    ", "fg", None), ("(", "grey1", None), ("message", "green", None),
     (" ", "fg", None), ('"bg0: %s, green: %s"', "green", None)],
    [("             ", "fg", None), ("(", "grey1", None),
     ("alist-get", "green", None), (" ", "fg", None), ("'", "grey1", None),
     ("bg0", "aqua", None), (" ", "fg", None), ("palette", "blue", None),
     (")", "grey1", None)],
    [("             ", "fg", None), ("(", "grey1", None),
     ("alist-get", "green", None), (" ", "fg", None), ("'", "grey1", None),
     ("green", "aqua", None), (" ", "fg", None), ("palette", "blue", None),
     (")", "grey1", None), (")", "grey1", None)],
    [(";; 6 variants - italic comments - warm green", "grey1", "italic")],
]

CODE_LINE_H = 21
CODE_TOP = 38
GUTTER = 40
CODE_X = 50
CURRENT_LINE = 3  # zero-based; line 4 is (let ...)


def draw_frame(p: Painter, x, y, family, contrast, pal, label):
    """Draw one Emacs-like frame and its caption."""
    f_label = font(12, 1)
    f_code = font(12, 0)
    f_code_i = font(12, 2)
    f_small = font(10, 0)
    f_small_b = font(10, 1)
    f_mode = font(9, 0)
    f_mode_b = font(9, 1)

    accent = pal["statusline1"]
    p.rect(x, y - LABEL_H, 9, 9, accent)
    p.text(x + 15, y - LABEL_H - 2, label.upper(), f_label, "#D3C6AA")

    # Frame body.
    p.rect(x, y, CELL_W, CELL_H, pal["bg0"])

    # Tab bar.
    p.rect(x, y, CELL_W, 26, pal["bg1"])
    p.rect(x, y, 132, 26, pal["statusline1"])
    p.text(x + 11, y + 7, "everforest", f_small_b, pal["bg0"])
    p.rect(x + 140, y + 5, 86, 21, pal["bg3"])
    p.text(x + 150, y + 8, "init.el", f_small, pal["grey2"])
    p.rect(x + 234, y + 5, 92, 21, pal["bg3"])
    p.text(x + 244, y + 8, "notes.org", f_small, pal["grey2"])

    # Code area.
    code_y = y + 26
    p.rect(x, code_y, CELL_W, 232, pal["bg0"])
    # Current line stripe, including the number gutter.
    cur_y = code_y + 12 + CURRENT_LINE * CODE_LINE_H
    p.rect(x, cur_y, CELL_W, CODE_LINE_H, pal["bg1"])

    # Selection behind the two argument names on line 2.
    sel_y = code_y + 12 + 1 * CODE_LINE_H
    sel_x = x + CODE_X
    for text, key, style in CODE[1]:
        if style == "selected":
            break
        sel_x += p.width(text, f_code)
    sel_w = sum(p.width(text, f_code) for text, key, style in CODE[1]
                if style == "selected")
    p.rect(sel_x - 1, sel_y, sel_w + 2, CODE_LINE_H, pal["bg-visual"])

    # Line numbers.
    for index in range(len(CODE)):
        ny = code_y + 12 + index * CODE_LINE_H + 3
        color = pal["grey2"] if index == CURRENT_LINE else pal["grey0"]
        p.right_text(x + GUTTER - 10, ny, str(index + 1), f_small, color)

    # Syntax-highlighted text.
    for index, line in enumerate(CODE):
        tx = x + CODE_X
        ty = code_y + 12 + index * CODE_LINE_H + 3
        for text, key, style in line:
            fnt = f_code_i if style == "italic" else f_code
            p.text(tx, ty, text, fnt, pal[key])
            tx += p.width(text, fnt)

    # Mode line.
    mode_y = y + 258
    p.rect(x, mode_y, CELL_W, 24, pal["bg2"])
    p.rect(x, mode_y, 92, 24, pal["statusline1"])
    p.text(x + 10, mode_y + 7, "NORMAL", f_mode_b, pal["bg0"])
    p.text(x + 102, mode_y + 7, "everforest-themes.el", f_mode_b, pal["fg"])
    p.right_text(x + CELL_W - 10, mode_y + 7, "utf-8  LF  62%", f_mode, pal["grey1"])

    # Minibuffer.
    mini_y = y + 282
    p.rect(x, mini_y, CELL_W, 18, pal["bg0"])
    p.text(x + 10, mini_y + 4, "Load theme:", f_mode_b, pal["green"])
    prompt_w = p.width("Load theme:", f_mode_b)
    p.text(x + 14 + prompt_w, mini_y + 4,
           f"everforest-{family}-{contrast}", f_mode, pal["fg"])
    cursor_x = x + 16 + prompt_w + p.width(f"everforest-{family}-{contrast}", f_mode)
    p.rect(cursor_x, mini_y + 3, 6, 12, pal["fg"])

    # Frame border last, so it sits on top of the fills.
    p.outline(x, y, CELL_W, CELL_H, pal["bg3"], 1)


def main():
    palettes = load_palettes()
    image = Image.new("RGB", (W * S, H * S), "#1E2326")
    p = Painter(image)

    # Header.
    f_title = font(28, 1)
    f_sub = font(11, 0)
    f_foot = font(9, 0)

    p.text(MARGIN, 24, "Everforest for Emacs", f_title, "#D3C6AA")
    p.text(MARGIN, 64,
           "Emacs 29.1+  ·  six variants  ·  green-based, warm-toned, intentionally soft",
           f_sub, "#859289")

    # Accent bar: the seven syntax accents, in rainbow order.
    accents = ["#E67E80", "#E69875", "#DBBC7F", "#A7C080",
               "#83C092", "#7FBBB3", "#D699B6"]
    bar_w = W - 2 * MARGIN
    seg = bar_w / len(accents)
    for i, color in enumerate(accents):
        p.rect(MARGIN + i * seg, 90, seg + 0.5, 4, color)

    # Two rows of three variants.
    for index, (family, contrast) in enumerate(VARIANTS):
        row, col = divmod(index, 3)
        cx = MARGIN + col * (CELL_W + GAP)
        cy = 140 + row * (CELL_H + LABEL_H + 14)
        key = f"{family}-{contrast}"
        draw_frame(p, cx, cy, family, contrast, palettes[key],
                   f"{family} · {contrast}")

    p.text(MARGIN, 846,
           "Design preview generated from the theme palette - not an Emacs screenshot.  "
           "Palette: Sainnhe Park (MIT).",
           f_foot, "#7A8478")

    image = image.resize((W, H), Image.LANCZOS)
    image.save(OUTPUT_PATH)
    print(f"wrote {OUTPUT_PATH} ({W}x{H})")


if __name__ == "__main__":
    main()
