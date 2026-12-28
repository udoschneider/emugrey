#!/usr/bin/env python3
"""Make rows.bin for scroll4.S: 32 text rows of 640x16 as 2-plane words (A, B), the same rows
dithered for mono, and the font. Level = 2A+B = black frames out of three."""
import os, sys
here = os.path.dirname(os.path.abspath(__file__))
FONT = open(os.path.join(here, "../grey4/font8x16.bin"), "rb").read()
NAMES = "Paper Pencils Lamp Chair Monitor Floppies Cable Printer Desk Mouse Folder Stamps".split()


def glyph(c, y):
    return GLYPHS[c * 16 + y]


def row(n):
    head = n % 8 == 0
    bg = [1 if n % 2 else 0] * 80
    fg = [3] * 80
    if head:
        bg, fg = [2] * 80, [0] * 80
        s = " Quarter %d      | Amount |  Price  |   Total   | Remark" % (n // 8 + 1)
    else:
        q, p = (n * 37) % 90 + 1, (n * 911) % 5000 + 95
        s = " %-14s | %6d | %4d.%02d | %6d.%02d | %s" % (NAMES[n % 12], q, p // 100, p % 100,
            q * p // 100, q * p % 100, ["in stock", "ordered", "grey text here", "check again"][n % 4])
        for i in range(50, 80):
            fg[i] = 2
    s = s.ljust(80)[:80]
    px = []
    for y in range(16):
        r = []
        for i, c in enumerate(s):
            g = glyph(ord(c), y)
            for b in range(8):
                v = fg[i] if g >> (7 - b) & 1 else bg[i]
                if c == "|":
                    v = 1 if head else 2
                    v = v if b == 4 else bg[i]
                r.append(v)
        px.append([2] * 640 if y == 15 else r)
    return px


def bits(vals):
    return int("".join("1" if v else "0" for v in vals), 2).to_bytes(len(vals) // 8, "big")


GLYPHS = FONT
if len(sys.argv) != 2:
    sys.exit(__doc__)
grey, mono = bytearray(), bytearray()
for n in range(32):
    for y, r in enumerate(row(n)):
        for x in range(0, 640, 16):
            grey += bits([v >> 1 for v in r[x:x + 16]]) + bits([v & 1 for v in r[x:x + 16]])
        mono += bits([v == 3 or v == 2 and (x + y) % 2 == 0 or v == 1 and x % 4 == 0 and y % 2 == 0
                      for x, v in enumerate(r)])
assert len(grey) == 81920 and len(mono) == 40960 and len(GLYPHS) == 4096
open(sys.argv[1], "wb").write(grey + mono + GLYPHS)
