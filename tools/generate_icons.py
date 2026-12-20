#!/usr/bin/env python3
"""Draws the toolbar icons in content/icons/ (128x128, transparent).

    python3 tools/generate_icons.py
"""
import os
from PIL import Image, ImageDraw

S = 128
SS = 4
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "content", "icons")
INK = (74, 54, 38, 255)
JUICE = (214, 51, 79, 255)
LEAF = (88, 168, 74, 255)
LEAF_DARK = (52, 120, 62, 255)
WOOD = (192, 138, 85, 255)
WOOD_DARK = (141, 91, 52, 255)
METAL = (170, 182, 194, 255)
METAL_DARK = (111, 126, 142, 255)
GLASS = (210, 236, 250, 255)


def canvas():
    img = Image.new("RGBA", (S * SS, S * SS), (0, 0, 0, 0))
    return img, ImageDraw.Draw(img)


def k(*v):
    return [x * SS for x in v]


def save(img, name):
    img.resize((S, S), Image.LANCZOS).save(os.path.join(OUT, name))


def look():
    img, d = canvas()
    d.line(k(78, 78, 112, 112), fill=WOOD_DARK, width=16 * SS)
    d.ellipse(k(14, 14, 86, 86), fill=GLASS, outline=INK, width=9 * SS)
    d.ellipse(k(30, 28, 48, 42), fill=(255, 255, 255, 255))
    save(img, "look.png")


def juicer():
    img, d = canvas()
    d.rounded_rectangle(k(10, 100, 118, 116), radius=5 * SS, fill=WOOD_DARK)
    for cx, cy, r in [(64, 68, 30), (40, 80, 20), (88, 80, 20), (64, 46, 20)]:
        d.ellipse(k(cx - r, cy - r, cx + r, cy + r), fill=LEAF, outline=LEAF_DARK, width=3 * SS)
    for cx, cy in [(52, 58), (78, 70), (60, 86), (84, 50)]:
        d.ellipse(k(cx - 7, cy - 7, cx + 7, cy + 7), fill=JUICE)
    for x in (12, 104):
        d.rounded_rectangle(k(x, 18, x + 12, 104), radius=4 * SS, fill=WOOD)
    d.rounded_rectangle(k(6, 12, 122, 26), radius=5 * SS, fill=WOOD)
    d.rounded_rectangle(k(58, 2, 70, 14), radius=3 * SS, fill=METAL_DARK)
    save(img, "juicer.png")


def pipe():
    img, d = canvas()
    d.rounded_rectangle(k(12, 50, 116, 78), radius=8 * SS, fill=METAL, outline=METAL_DARK, width=3 * SS)
    for x in (10, 104):
        d.rounded_rectangle(k(x, 40, x + 14, 88), radius=5 * SS, fill=METAL_DARK)
    d.rounded_rectangle(k(30, 55, 98, 61), radius=3 * SS, fill=(225, 232, 238, 255))
    save(img, "pipe.png")


def tank():
    img, d = canvas()
    d.rounded_rectangle(k(26, 20, 102, 112), radius=14 * SS, fill=GLASS, outline=METAL_DARK, width=4 * SS)
    d.rounded_rectangle(k(30, 58, 98, 108), radius=11 * SS, fill=JUICE)
    d.rounded_rectangle(k(20, 104, 108, 118), radius=6 * SS, fill=METAL)
    d.rounded_rectangle(k(20, 10, 108, 24), radius=6 * SS, fill=METAL)
    d.rounded_rectangle(k(40, 30, 48, 52), radius=4 * SS, fill=(255, 255, 255, 230))
    save(img, "tank.png")


def remove():
    img, d = canvas()
    d.ellipse(k(12, 12, 116, 116), fill=(255, 226, 214, 255), outline=(200, 70, 50, 255), width=8 * SS)
    d.line(k(42, 42, 86, 86), fill=(200, 70, 50, 255), width=12 * SS)
    d.line(k(86, 42, 42, 86), fill=(200, 70, 50, 255), width=12 * SS)
    save(img, "remove.png")


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for draw in (look, juicer, pipe, tank, remove):
        draw()
    print("wrote icons to", os.path.normpath(OUT))
