#!/usr/bin/env python3
"""Generates the flat-colour block textures in content/textures/.

    python3 tools/generate_block_textures.py

The textures are drawn at 4x and downsampled so the grass border is smooth.
Re-run after changing a colour; artists can also just replace the PNGs
(any size works as long as every block texture has the same size).
"""
import math
import os
from PIL import Image, ImageDraw

SIZE = 64
SS = 4  # supersampling factor
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "content", "textures")

# Colours from the style guide (src/style/palette.gd).
GRASS = (0xA8, 0xE6, 0xA1)       # mint
GRASS_EDGE = (0xE3, 0xB0, 0x7F)  # peach-deep rim under the scalloped border
DIRT = (0xF6, 0xD2, 0xAB)        # peach

SCALLOPS = 4                  # lobes per block side; integer so sides tile
BORDER_BASE = 0.26            # depth of the green band between lobes (fraction of height)
BORDER_LOBE = 0.10            # extra depth at the middle of each lobe
EDGE_WIDTH = 0.035


def flat(colour):
    return Image.new("RGB", (SIZE, SIZE), colour)


def grass_depth(u):
    """Depth (0 = top) of the grass at horizontal position u in [0, 1)."""
    t = (u * SCALLOPS) % 1.0
    lobe = math.sqrt(max(0.0, 1.0 - (2.0 * t - 1.0) ** 2))
    return BORDER_BASE + BORDER_LOBE * lobe


def grass_side():
    big = SIZE * SS
    img = Image.new("RGB", (big, big), DIRT)
    px = img.load()
    for x in range(big):
        depth = grass_depth((x + 0.5) / big)
        for y in range(big):
            v = (y + 0.5) / big
            if v < depth - EDGE_WIDTH:
                px[x, y] = GRASS
            elif v < depth:
                px[x, y] = GRASS_EDGE
    return img.resize((SIZE, SIZE), Image.LANCZOS)


def main():
    os.makedirs(OUT, exist_ok=True)
    flat(GRASS).save(os.path.join(OUT, "grass_top.png"))
    flat(DIRT).save(os.path.join(OUT, "dirt.png"))
    grass_side().save(os.path.join(OUT, "grass_side.png"))
    print("wrote textures to", os.path.normpath(OUT))


if __name__ == "__main__":
    main()
