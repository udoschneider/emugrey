#!/usr/bin/env python3
"""check.py <raw gray frames> <memory dump of the hidden screen> <picture.pgm> [cursor column,row] [scheme]
Scheme: 2 (default), 6, 7, 3 and 5 (supplied by a program), or 1 for plain mono, where the dump is the 32000 bytes of that screen.
With a cursor position (text cells), that cell may also be inverted: the blinking text cursor.
Every recorded frame must be one of the three screens computed here pixel by pixel from the hidden
screen, shown in the order 0, 1, 2. Also writes what the eye should see: the average of three frames."""
import os, sys
W, H = 640, 400
raw, m = sys.argv[1], open(sys.argv[2], "rb").read()
scheme = int(sys.argv[5]) if len(sys.argv) > 5 and sys.argv[5] else 2
if scheme == 1:     # as if both planes were the same
    m = b"".join(m[i:i + 2] * 2 for i in range(0, 32000, 2))
assert len(m) == 64000
if scheme not in (1, 2):
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
    from mktables import phases
    phase = phases()[scheme]
else:
    phase = lambda x, y: (x + y) % 3
px = bytearray()
for i in range(0, 64000, 4):
    a, b = m[i] << 8 | m[i + 1], m[i + 2] << 8 | m[i + 3]
    px += bytes((a >> s & 1) * 2 + (b >> s & 1) for s in range(15, -1, -1))    # frames in which it is black
A = [v >> 1 for v in px]; B = [v & 1 for v in px]
P = [phase(x, y) for y in range(H) for x in range(W)]
want = [bytes(0 if (B[y * W + x] if P[y * W + x] == k else A[y * W + x]) else 1 for y in range(H) for x in range(W)) for k in range(3)]
cell = ()
if len(sys.argv) > 4 and sys.argv[4]:
    cx, cy = map(int, sys.argv[4].split(","))
    cell = [(cy * 16 + j) * W + cx * 8 + i for j in range(16) for i in range(8)]
def blink(w):
    w = bytearray(w)
    for i in cell:
        w[i] ^= 1
    return bytes(w)
other = [blink(w) for w in want] if cell else want
blinks = 0
table, got = bytes(int(v > 127) for v in range(256)), []
with open(raw, "rb") as f:
    while len(b := f.read(W * H)) == W * H:
        b = b.translate(table)
        if cell and b not in want and b in other:
            blinks += 1; b = blink(b)
        d = [sum(p != q for p, q in zip(b, w)) if b != w else 0 for w in want]
        k = d.index(min(d)); got.append((k, d[k]))
        if d[k] and len([1 for g in got if g[1]]) < 4:
            bad = [i for i in range(W * H) if b[i] != want[k][i]]
            xs, ys = [i % W for i in bad], [i // W for i in bad]
            print("  frame", len(got), "screen", k, d[k], "wrong pixels in", (min(xs), min(ys), max(xs), max(ys)))
            open(sys.argv[3] + ".bad%d" % len(got), "wb").write(b"P5 640 400 255\n" + bytes(255 * v for v in b))
wrong = sum(1 for g in got if g[1])
order = len(set(want)) == 1 or all(q[0] == (p[0] + 1) % 3 for p, q in zip(got, got[1:]))
open(sys.argv[3], "wb").write(b"P5 640 400 255\n" + bytes(255 - 85 * v for v in px))
n = [px.count(v) for v in range(4)]
ok = len(got) > 5 and not wrong and order
print(len(got), "frames,", wrong, "wrong, order", order if len(set(want)) > 1 else "not visible", "| cursor inverted in", blinks, "| pixels white/light/dark/black", n, "PASS" if ok else "FAIL")
sys.exit(not ok)
