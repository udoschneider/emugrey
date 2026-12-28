#!/usr/bin/env python3
"""mkximg.py <out.img>: test picture for the grey mode, a GEM XIMG of 320x240 with 2 planes.
Bars: the four levels in both directions. Below: a smooth shade and rings, both dithered to four levels."""
import struct, sys
W, H = 320, 240
BAYER = [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
PIXEL = [0, 2, 1, 3]            # level (0 white .. 3 black) -> pixel value
def level(x, y):
    if y < 40: return x // 80
    if y < 80: return 3 - x // 80
    if y < 120: v = 3 * x / (W - 1)
    else:
        r = ((x - 160) ** 2 + (y - 180) ** 2) ** .5
        v = 1.5 + 1.5 * (1 if int(r) // 20 % 2 else -1) * abs((r % 20) / 10 - 1)
    return min(3, int(v + (BAYER[y % 4 * 4 + x % 4] + .5) / 16))
out = struct.pack(">8H4sH", 1, 8 + 3 + 12, 2, 2, 372, 372, W, H, b"XIMG", 0)
for g in (1000, 333, 667, 0):   # by pixel value
    out += struct.pack(">3H", g, g, g)
for y in range(H):
    row = [PIXEL[level(x, y)] for x in range(W)]
    for p in range(2):
        out += bytes((0x80, W // 8)) + int("".join(str(v >> p & 1) for v in row), 2).to_bytes(W // 8, "big")
open(sys.argv[1], "wb").write(out)
