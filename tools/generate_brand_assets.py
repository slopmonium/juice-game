#!/usr/bin/env python3
"""Draws the Squeezeworks logo, mark and tool icons as SVG (flat fills, ink outlines).

    pip install fonttools uharfbuzz
    python3 tools/generate_brand_assets.py

Writes content/brand/squeezeworks-logo.svg and -mark.svg, and the tool icons
in content/icons/. The wordmark is Nunito Black (content/fonts), converted to
outlines so it looks the same everywhere. Colours are the style guide's
(src/style/palette.gd).
"""
import os
import tempfile
import uharfbuzz as hb
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.transformPen import TransformPen

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
FONT = os.path.join(ROOT, "content", "fonts", "Nunito-Latin.ttf")
BRAND = os.path.join(ROOT, "content", "brand")
ICONS = os.path.join(ROOT, "content", "icons")
C = dict(ink="#2B2D42", paper="#FFFFFF", cream="#FFFAF0", sky_light="#BFE4FF", juice="#EE3350",
         juice_deep="#A81D36", yellow="#FFC928", yellow_deep="#E39A0C", blue="#3D8BE8",
         blue_deep="#1F5CB5", danger_soft="#FFB4A8", concentrate="#8E3FB8", water="#9FE3FF",
         clay="#C98B52", clay_deep="#9A6236", port_out="#FF8A1F")


def svg(w, h, body, title):
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w:g} {h:g}" width="{w:g}" height="{h:g}" '
            f'role="img" aria-label="{title}"><title>{title}</title>{body}</svg>\n')


def drop(x, y, scale, angle, s, fill=C["juice"]):
    d = "M0,-9 C3,-4 7,0 7,4 A7,7 0 0 1 -7,4 C-7,0 -3,-4 0,-9 Z"
    return (f'<path d="{d}" transform="translate({x},{y}) rotate({angle}) scale({scale})" fill="{fill}" '
            f'stroke="{C["ink"]}" stroke-width="{s / scale:g}" stroke-linejoin="round"/>')


def bottle(x, y, scale, s, fill=C["juice"]):
    """A bottle 12 wide and 26 tall at scale 1, its foot's middle at (x, y)."""
    o = f'stroke="{C["ink"]}" stroke-width="{s / scale:g}" stroke-linejoin="round"'
    return (f'<g transform="translate({x},{y}) scale({scale})">'
            f'<rect x="-2.6" y="-26" width="5.2" height="5" rx="1.5" fill="{C["yellow"]}" {o}/>'
            f'<path d="M-2.4,-21 L2.4,-21 L2.4,-17 C6,-15.5 6,-13 6,-11 L6,-2 A2,2 0 0 1 4,0 L-4,0 A2,2 0 0 1 -6,-2 '
            f'L-6,-11 C-6,-13 -6,-15.5 -2.4,-17 Z" fill="{fill}" {o}/>'
            f'<rect x="-6" y="-9" width="12" height="4" fill="{C["paper"]}"/>'
            f'<path d="M-2.4,-21 L2.4,-21 L2.4,-17 C6,-15.5 6,-13 6,-11 L6,-2 A2,2 0 0 1 4,0 L-4,0 A2,2 0 0 1 -6,-2 '
            f'L-6,-11 C-6,-13 -6,-15.5 -2.4,-17 Z" fill="none" {o}/></g>')


def mark(s=6, uid="m"):
    """A squashed toy juicer: yellow body with a juice window, blue press, two flying drops (120 x 116)."""
    o = f'stroke="{C["ink"]}" stroke-width="{s}" stroke-linejoin="round"'
    return "".join([
        f'<defs><clipPath id="{uid}b"><rect x="14" y="54" width="92" height="52" rx="18"/></clipPath>',
        f'<clipPath id="{uid}w"><rect x="32" y="66" width="56" height="22" rx="11"/></clipPath></defs>',
        f'<rect x="54" y="18" width="12" height="30" rx="4" fill="{C["blue_deep"]}" {o}/>',
        f'<rect x="30" y="10" width="60" height="14" rx="7" fill="{C["blue"]}" {o}/>',
        f'<g clip-path="url(#{uid}b)"><rect x="14" y="54" width="92" height="52" fill="{C["yellow_deep"]}"/>',
        f'<rect x="14" y="40" width="92" height="56" rx="18" fill="{C["yellow"]}"/></g>',
        f'<rect x="14" y="54" width="92" height="52" rx="18" fill="none" {o}/>',
        f'<rect x="32" y="66" width="56" height="22" rx="11" fill="{C["cream"]}"/>',
        f'<rect x="32" y="76" width="56" height="12" fill="{C["juice"]}" clip-path="url(#{uid}w)"/>',
        f'<rect x="32" y="66" width="56" height="22" rx="11" fill="none" stroke="{C["ink"]}" stroke-width="{s * 0.7:g}"/>',
        f'<rect x="24" y="40" width="72" height="16" rx="8" fill="{C["blue"]}" {o}/>',
        drop(11, 38, 1.0, 130, s * 0.7), drop(109, 38, 1.0, -130, s * 0.7), drop(104, 16, 0.72, -115, s * 0.7),
    ])


def wordmark(size, parts):
    """Outlines of the wordmark in Nunito Black; parts = [(text, colour)]. Returns (svg, width, cap height)."""
    font = instancer.instantiateVariableFont(TTFont(FONT), {"wght": 900})
    upm = font["head"].unitsPerEm
    path = os.path.join(tempfile.mkdtemp(), "nunito-black.ttf")
    font.save(path)
    hbfont = hb.Font(hb.Face(hb.Blob.from_file_path(path)))
    text = "".join(t for t, _ in parts)
    buf = hb.Buffer(); buf.add_str(text); buf.guess_segment_properties()
    hb.shape(hbfont, buf, {"kern": True, "liga": True})
    glyphs = font.getGlyphSet(); order = font.getGlyphOrder()
    k = size / upm
    x = 0.0
    out = []
    bounds = []
    acc = 0
    for t, colour in parts:
        bounds.append((acc, acc + len(t), colour)); acc += len(t)
    paths = {c: [] for _, c in parts}
    for info, pos in zip(buf.glyph_infos, buf.glyph_positions):
        colour = next(c for a, b, c in bounds if a <= info.cluster < b)
        pen = SVGPathPen(glyphs)
        glyphs[order[info.codepoint]].draw(TransformPen(pen, (k, 0, 0, -k, x + pos.x_offset * k, 0)))
        paths[colour].append(pen.getCommands())
        x += pos.x_advance * k
    for colour, ds in paths.items():
        out.append(f'<path fill="{colour}" d="{" ".join(ds)}"/>')
    cap = font["OS/2"].sCapHeight * k
    return "".join(out), x, cap


os.makedirs(BRAND, exist_ok=True)
os.makedirs(ICONS, exist_ok=True)


def write(path, text):
    with open(path, "w") as f:
        f.write(text)


write(os.path.join(BRAND, "squeezeworks-mark.svg"), svg(120, 116, mark(), "Squeezeworks"))
words, width, cap = wordmark(64, [("Squeeze", C["ink"]), ("works", C["juice_deep"])])
base = 58 + cap / 2 + 4
lockup = mark(uid="l") + f'<g transform="translate(136,{base:.2f})">{words}</g>'
write(os.path.join(BRAND, "squeezeworks-logo.svg"), svg(round(136 + width + 6), 116, lockup, "Squeezeworks"))

S = 3
o = f'stroke="{C["ink"]}" stroke-width="{S}" stroke-linejoin="round"'
icons = {
    "look": (f'<circle cx="20" cy="20" r="12.5" fill="{C["sky_light"]}" {o}/>'
             f'<circle cx="15.5" cy="15.5" r="3" fill="{C["paper"]}"/>'
             f'<line x1="30" y1="30" x2="41" y2="41" stroke="{C["ink"]}" stroke-width="10" stroke-linecap="round"/>'
             f'<line x1="30" y1="30" x2="41" y2="41" stroke="{C["yellow_deep"]}" stroke-width="4" stroke-linecap="round"/>'),
    "juicer": f'<g transform="translate(0,1.5) scale(0.4)">{mark(S / 0.4, "j")}</g>',
    "pipe": (f'<rect x="8" y="18" width="32" height="12" rx="3" fill="{C["blue"]}" {o}/>'
             f'<rect x="14" y="21" width="20" height="3" rx="1.5" fill="{C["paper"]}" opacity="0.8"/>'
             f'<rect x="4" y="12.5" width="8" height="23" rx="3" fill="{C["blue_deep"]}" {o}/>'
             f'<rect x="36" y="12.5" width="8" height="23" rx="3" fill="{C["blue_deep"]}" {o}/>'),
    "tank": (f'<defs><clipPath id="tb"><rect x="10" y="11" width="28" height="30" rx="7"/></clipPath></defs>'
             f'<rect x="10" y="11" width="28" height="30" rx="7" fill="{C["sky_light"]}"/>'
             f'<rect x="10" y="25" width="28" height="16" fill="{C["juice"]}" clip-path="url(#tb)"/>'
             f'<rect x="10" y="11" width="28" height="30" rx="7" fill="none" {o}/>'
             f'<rect x="15" y="15" width="3" height="8" rx="1.5" fill="{C["paper"]}"/>'
             f'<rect x="12" y="5.5" width="24" height="7" rx="3.5" fill="{C["yellow_deep"]}" {o}/>'
             f'<rect x="8.5" y="38" width="31" height="6.5" rx="3.25" fill="{C["yellow_deep"]}" {o}/>'),
    "distillery": (f'<defs><clipPath id="db"><rect x="12" y="25" width="24" height="16" rx="6"/></clipPath></defs>'
                   f'<rect x="12" y="25" width="24" height="16" rx="6" fill="{C["sky_light"]}"/>'
                   f'<rect x="12" y="32" width="24" height="9" fill="{C["juice"]}" clip-path="url(#db)"/>'
                   f'<rect x="12" y="25" width="24" height="16" rx="6" fill="none" {o}/>'
                   f'<rect x="17.5" y="8" width="13" height="16" rx="4" fill="{C["sky_light"]}" {o}/>'
                   f'<rect x="20.5" y="10.5" width="2.5" height="5" rx="1.25" fill="{C["paper"]}"/>'
                   f'<line x1="16" y1="13.5" x2="32" y2="13.5" stroke="{C["ink"]}" stroke-width="5.5" stroke-linecap="round"/>'
                   f'<line x1="16" y1="13.5" x2="32" y2="13.5" stroke="{C["blue"]}" stroke-width="2.5" stroke-linecap="round"/>'
                   f'<line x1="16" y1="19" x2="32" y2="19" stroke="{C["ink"]}" stroke-width="5.5" stroke-linecap="round"/>'
                   f'<line x1="16" y1="19" x2="32" y2="19" stroke="{C["blue"]}" stroke-width="2.5" stroke-linecap="round"/>'
                   f'<rect x="10" y="21.5" width="28" height="5.5" rx="2.75" fill="{C["yellow_deep"]}" {o}/>'
                   f'<path d="M15,9.5 A9,6 0 0 1 33,9.5 Z" fill="{C["yellow"]}" {o}/>'
                   f'<rect x="9.5" y="39.5" width="29" height="6" rx="3" fill="{C["yellow_deep"]}" {o}/>'
                   + drop(5.5, 30, 0.55, 0, S, C["concentrate"]) + drop(42.5, 30, 0.55, 0, S, C["water"])),
    "bottler": (f'<defs><clipPath id="bb"><rect x="11" y="3" width="26" height="14" rx="5"/></clipPath></defs>'
                f'<rect x="11" y="3" width="26" height="14" rx="5" fill="{C["sky_light"]}"/>'
                f'<rect x="11" y="10" width="26" height="7" fill="{C["juice"]}" clip-path="url(#bb)"/>'
                f'<rect x="11" y="3" width="26" height="14" rx="5" fill="none" {o}/>'
                f'<rect x="7" y="15.5" width="34" height="6" rx="3" fill="{C["yellow_deep"]}" {o}/>'
                f'<rect x="8" y="20.5" width="6" height="19" rx="2" fill="{C["yellow"]}" {o}/>'
                f'<rect x="34" y="20.5" width="6" height="19" rx="2" fill="{C["yellow"]}" {o}/>'
                + bottle(24, 40, 0.62, S) +
                f'<rect x="5.5" y="39" width="37" height="6" rx="3" fill="{C["yellow_deep"]}" {o}/>'),
    "belt": (f'<rect x="4" y="28" width="40" height="11" rx="5.5" fill="{C["ink"]}"/>'
             f'<path d="M13,31.5 L17,33.5 L13,35.5 M22,31.5 L26,33.5 L22,35.5 M31,31.5 L35,33.5 L31,35.5" '
             f'fill="none" stroke="{C["cream"]}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>'
             f'<rect x="3" y="36.5" width="42" height="6" rx="3" fill="{C["yellow"]}" {o}/>'
             f'<rect x="8" y="42" width="5" height="4" rx="1" fill="{C["yellow_deep"]}" {o}/>'
             f'<rect x="35" y="42" width="5" height="4" rx="1" fill="{C["yellow_deep"]}" {o}/>'
             + bottle(17, 30, 0.62, S, C["juice"]) + bottle(31, 30, 0.62, S, C["water"])),
    "dock": (f'<line x1="36" y1="21" x2="36" y2="4" stroke="{C["ink"]}" stroke-width="5.5" stroke-linecap="round"/>'
             f'<line x1="36" y1="21" x2="36" y2="4" stroke="{C["cream"]}" stroke-width="2.5" stroke-linecap="round"/>'
             f'<path d="M34.5,5 L22,9.5 L34.5,13.5 Z" fill="{C["juice"]}" {o}/>'
             f'<rect x="8" y="20" width="32" height="20" rx="4" fill="{C["clay"]}" {o}/>'
             f'<line x1="9.5" y1="27" x2="38.5" y2="27" stroke="{C["clay_deep"]}" stroke-width="2"/>'
             f'<line x1="9.5" y1="33" x2="38.5" y2="33" stroke="{C["clay_deep"]}" stroke-width="2"/>'
             f'<rect x="8" y="20" width="32" height="20" rx="4" fill="none" {o}/>'
             f'<rect x="6" y="17.5" width="36" height="5.5" rx="2.75" fill="{C["yellow"]}" {o}/>'
             f'<rect x="10" y="22" width="5" height="18" rx="1.5" fill="{C["yellow"]}" {o}/>'
             f'<rect x="33" y="22" width="5" height="18" rx="1.5" fill="{C["yellow"]}" {o}/>'
             f'<rect x="4" y="39" width="40" height="6" rx="3" fill="{C["clay_deep"]}" {o}/>'),
    "coin": (f'<circle cx="24" cy="24" r="19" fill="{C["yellow"]}" {o}/>'
             f'<circle cx="24" cy="24" r="13.5" fill="none" stroke="{C["yellow_deep"]}" stroke-width="3"/>'
             f'<path d="M24,13 C26.5,17 30,20.5 30,24.5 A6,6 0 0 1 18,24.5 C18,20.5 21.5,17 24,13 Z" '
             f'fill="{C["yellow_deep"]}"/>'
             f'<circle cx="21.5" cy="25" r="1.8" fill="{C["yellow"]}"/>'),
    "remove": (f'<circle cx="24" cy="24" r="17" fill="{C["danger_soft"]}" {o}/>'
               f'<path d="M17,17 L31,31 M31,17 L17,31" stroke="{C["ink"]}" stroke-width="4.5" stroke-linecap="round"/>'),
}
for name, body in icons.items():
    write(os.path.join(ICONS, f"{name}.svg"), svg(48, 48, body, name.capitalize()))
print("wrote", os.path.normpath(BRAND), "and", os.path.normpath(ICONS))
