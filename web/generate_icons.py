"""Generates the app icons (a flame in a progress ring) for the PWA.

Run with: python3 web/generate_icons.py
"""
from PIL import Image, ImageDraw
import math
import os

OUT = os.path.join(os.path.dirname(__file__), "icons")
ORANGE = (255, 122, 0)
ORANGE_LIGHT = (255, 170, 60)
BG_TOP = (28, 22, 18)
BG_BOTTOM = (12, 10, 9)


def vertical_gradient(size, top, bottom):
    img = Image.new("RGB", (size, size), top)
    px = img.load()
    for y in range(size):
        t = y / max(1, size - 1)
        px_row = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        for x in range(size):
            px[x, y] = px_row
    return img


def draw_flame(draw, cx, cy, s, color, light):
    """A simple stylised flame centred on (cx, cy) scaled by s."""
    pts = []
    # Outer flame outline built from a parametric teardrop shape.
    steps = 60
    for i in range(steps + 1):
        a = math.pi * 2 * i / steps
        r = s * (0.55 + 0.18 * math.cos(a * 3))
        x = cx + math.sin(a) * r * 0.7
        y = cy - math.cos(a) * r
        pts.append((x, y))
    draw.polygon(pts, fill=color)
    # Inner highlight
    inner = []
    for i in range(steps + 1):
        a = math.pi * 2 * i / steps
        r = s * (0.30 + 0.10 * math.cos(a * 3))
        x = cx + math.sin(a) * r * 0.7
        y = cy + s * 0.18 - math.cos(a) * r
        inner.append((x, y))
    draw.polygon(inner, fill=light)


def make_icon(size, maskable=False):
    scale = 4
    big = size * scale
    img = vertical_gradient(big, BG_TOP, BG_BOTTOM).convert("RGBA")
    draw = ImageDraw.Draw(img)

    cx = cy = big / 2
    # Safe area smaller for maskable icons so nothing important is clipped.
    ring_r = big * (0.30 if maskable else 0.38)
    width = int(big * 0.045)

    # Progress ring (about 70% filled).
    bbox = [cx - ring_r, cy - ring_r, cx + ring_r, cy + ring_r]
    draw.arc(bbox, start=-90, end=270, fill=(255, 122, 0, 60), width=width)
    draw.arc(bbox, start=-90, end=170, fill=ORANGE, width=width)

    draw_flame(draw, cx, cy + big * 0.02, ring_r * 0.62, ORANGE, ORANGE_LIGHT)

    img = img.resize((size, size), Image.LANCZOS)
    return img


def main():
    os.makedirs(OUT, exist_ok=True)
    make_icon(192).save(os.path.join(OUT, "icon-192.png"))
    make_icon(512).save(os.path.join(OUT, "icon-512.png"))
    make_icon(512, maskable=True).save(os.path.join(OUT, "icon-maskable-512.png"))
    make_icon(180).save(os.path.join(OUT, "apple-touch-icon.png"))
    print("Icons written to", OUT)


if __name__ == "__main__":
    main()
