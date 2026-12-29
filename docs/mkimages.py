#!/usr/bin/env python3
"""Make the pictures for README.md from frames that emutos/test/run.sh recorded with KEEP_RAW=1.

Usage: mkimages.py <folder with p1.raw p2.raw p6.raw p7.raw menu.raw> <out dir>
       mkimages.py <folder with viewer.raw> <out dir> testdisk     (for testdisk/README.md)
Merged pictures: mean light of three consecutive frames, sRGB encoded. Nothing is drawn or retouched.
"""
import os, struct, sys, zlib
W, H = 640, 400
src, out = sys.argv[1:3]
TESTDISK = sys.argv[3:] == ["testdisk"]


def srgb(v):
    return round(255 * (12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055))


def frames(name):
    with open(os.path.join(src, name + ".raw"), "rb") as f:
        d = f.read(3 * W * H)
    return [bytes(255 if v > 127 else 0 for v in d[i * W * H:(i + 1) * W * H]) for i in range(3)]


LEVEL = [srgb(i / 3) for i in range(4)]


def merge(fr):
    return bytes(LEVEL[(a + b + c) // 255] for a, b, c in zip(*fr))


def png(name, w, h, px):
    chunk = lambda t, c: struct.pack(">I", len(c)) + t + c + struct.pack(">I", zlib.crc32(t + c))
    raw = b"".join(b"\0" + px[y * w:(y + 1) * w] for y in range(h))
    with open(os.path.join(out, name + ".png"), "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 0, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def zoom(parts, x0, y0, w, h, s, gap=8):
    """The same part of several pictures side by side, enlarged s times."""
    rows = []
    for y in range(h):
        row = (b"\x80" * gap).join(b"".join(bytes([p[(y0 + y) * W + x0 + x]]) * s for x in range(w)) for p in parts)
        rows += [row] * s
    return len(rows[0]), len(rows), b"".join(rows)


if TESTDISK:
    v = frames("viewer")
    for i, f in enumerate(v):
        png("testdisk-screen%d" % (i + 1), W, H, f)
    png("testdisk", W, H, merge(v))
    sys.exit()
f2 = frames("p2")
for i, f in enumerate(f2):
    png("screen%d" % (i + 1), W, H, f)
png("merged", W, H, merge(f2))
png("mono", W, H, frames("p1")[0])
png("start", W, H, merge(frames("menu")))
png("zoom", *zoom(f2 + [merge(f2)], 180, 92, 24, 24, 8))    # light grey meets dark grey
png("patterns", *zoom([frames(n)[0] for n in ("p2", "p6", "p7")], 124, 90, 32, 32, 8))    # one frame, light grey
