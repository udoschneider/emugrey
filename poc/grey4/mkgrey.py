#!/usr/bin/env python3
"""Generate GREY4.DAT (20 mono 640x400 screens) and preview PNGs.

Usage: mkgrey.py OUTDIR

Screens, in file order; a set bit is black, as in ST high resolution:
  set 1  3 frames  all greys in phase (what two buffers shown A,A,B would do)
  set 2  3 frames  phase (y*640+x) mod 3, which is (x+y) mod 3
  set 3  3 frames  phase from an irregular, balanced 16x16 tile
  set 4  2 frames  three levels only, checkerboard phase
  set 5  3 frames  phase from a plain random, balanced 16x16 table
  set 6  3 frames  phase from a 64x64 table, random but evenly spread
  set 7  3 frames  the diagonal of set 2, stepping left or right at random per row

A pixel of darkness d is black in d of the set's n frames; its phase decides
which. Gradients are linear in light, because averaging over time or area adds
light. The previews apply the sRGB curve to that average.
"""
import math, os, random, struct, sys, zlib

W, H = 640, 400
FONT = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "font8x16.bin"), "rb").read()


def make_tile(n=16):
    """n*n cells in 3 balanced phases, no two direct neighbours equal (wraps)."""
    rnd = random.Random(4)
    cells = [i % 3 for i in range(n * n)]
    rnd.shuffle(cells)
    near = [(1, 0, 6), (-1, 0, 6), (0, 1, 6), (0, -1, 6), (1, 1, 1), (-1, 1, 1), (1, -1, 1), (-1, -1, 1)]
    nb = [[((y + dy) % n * n + (x + dx) % n, w) for dx, dy, w in near] for y in range(n) for x in range(n)]
    cost = lambda i: sum(w for j, w in nb[i] if cells[j] == cells[i])
    t = 4.0
    while t > 0.05:
        for _ in range(4000):
            i, j = rnd.randrange(n * n), rnd.randrange(n * n)
            if cells[i] == cells[j]:
                continue
            old = cost(i) + cost(j)
            cells[i], cells[j] = cells[j], cells[i]
            d = cost(i) + cost(j) - old
            if d > 0 and rnd.random() > math.exp(-d / t):
                cells[i], cells[j] = cells[j], cells[i]
        t *= 0.9
    direct = sum(cells[i] == cells[j] for i in range(n * n) for j, w in nb[i] if w == 6) // 2
    return cells, direct


def make_spread(n=64):
    """n*n cells in 3 balanced phases; equal phases repel over two pixels (wraps)."""
    rnd = random.Random(6)
    cells = [i % 3 for i in range(n * n)]
    rnd.shuffle(cells)
    near = [(dx, dy, math.exp(-(dx * dx + dy * dy) / 2)) for dx in range(-2, 3) for dy in range(-2, 3)
            if 0 < dx * dx + dy * dy < 8]
    nb = [[((y + dy) % n * n + (x + dx) % n, w) for dx, dy, w in near] for y in range(n) for x in range(n)]
    for t in (0.6, 0.4, 0.3, 0.2, 0.15, 0.1, 0.05):
        for _ in range(n * n * 12):
            i, j = int(rnd.random() * n * n), int(rnd.random() * n * n)
            a, b = cells[i], cells[j]
            if a == b:
                continue
            d = 0.0                             # cost change of swapping the two
            for k, w in nb[i]:
                c = cells[k]
                d += w * ((c == b) - (c == a))
            for k, w in nb[j]:
                c = cells[k]
                d += w * ((c == a) - (c == b))
            if d <= 0 or rnd.random() < math.exp(-d / t):
                cells[i], cells[j] = b, a
    return cells


def unevenness(phase, size):
    """RMS deviation from 1/3 black in size*size windows of flat level 1, in % of full scale."""
    dev = [sum(phase(x, y) == 0 for y in range(y0, y0 + size) for x in range(x0, x0 + size)) / size ** 2 - 1 / 3
           for y0 in range(0, 192, 5) for x0 in range(0, 192, 5)]
    return 100 * math.sqrt(sum(v * v for v in dev) / len(dev))


def bayer8(x, y):
    v = 0
    for b in range(3):
        xb, yb = x >> b & 1, y >> b & 1
        v = v << 2 | (xb ^ yb) << 1 | yb
    return (v + 0.5) / 64


def gradient(kind, steps, h):
    """h rows of lightness 0..steps, black to white from left to right."""
    ideal = [x / (W - 1) * steps for x in range(W)]
    if kind == "nearest":
        return [[int(v + 0.5) for v in ideal] for _ in range(h)]
    if kind == "ordered":
        return [[min(steps, int(v + bayer8(x & 7, y & 7))) for x, v in enumerate(ideal)] for y in range(h)]
    out, err = [], [0.0] * (W + 2)
    for y in range(h):                          # Floyd-Steinberg, serpentine
        nxt, row, carry = [0.0] * (W + 2), [0] * W, 0.0
        s = 1 if y % 2 == 0 else -1
        for x in (range(W) if s == 1 else range(W - 1, -1, -1)):
            v = ideal[x] + err[x + 1] + carry
            q = max(0, min(steps, int(math.floor(v + 0.5))))
            e, row[x] = v - q, q
            carry = e * 7 / 16
            nxt[x + 1 - s] += e * 3 / 16
            nxt[x + 1] += e * 5 / 16
            nxt[x + 1 + s] += e / 16
        err = nxt
        out.append(row)
    return out


def scene(n, title):
    """Darkness 0..n for every pixel; also the solid patches as (x, y, w, h, d)."""
    d = [[0] * W for _ in range(H)]

    def text(x0, y0, s, level):
        for i, c in enumerate(s.encode("ascii")):
            for r in range(16):
                for b in range(8):
                    if FONT[c * 16 + r] >> (7 - b) & 1:
                        d[y0 + r][x0 + i * 8 + b] = level

    y = 0
    for name, kind in (("Nearest colour", "nearest"), ("Ordered dither", "ordered"),
                       ("Floyd-Steinberg", "fs")):
        for grey in (False, True):
            steps = n if grey else 1
            text(4, y, "%s / %s" % (name, "%d levels" % (n + 1) if grey else "BW"), n)
            for r, row in enumerate(gradient(kind, steps, 34)):
                d[y + 16 + r] = [(steps - v) * (n // steps) for v in row]
            y += 52
    patches = []
    for lev in range(n + 1):
        x0 = 4 + lev * 72
        patches.append((x0, 320, 64, 64, lev))
        for yy in range(320, 384):
            d[yy][x0:x0 + 64] = [lev] * 64
    for i in range(n):                          # text and one-pixel lines
        lev = n - i
        text(300, 316 + 18 * i, "Text in level %d" % lev, lev)
        yy = 324 + 18 * i
        for x in range(436, 500):
            d[yy][x] = lev                      # horizontal
        for k in range(14):
            for x in range(508, 632, 8):
                d[yy - 7 + k][x] = lev          # vertical
    text(300, 372, title, n)
    return d, patches


def png(path, rows):
    raw = b"".join(b"\0" + bytes(r) for r in rows)
    chunk = lambda t, c: struct.pack(">I", len(c)) + t + c + struct.pack(">I", zlib.crc32(t + c))
    with open(path, "wb") as f:
        f.write(b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", W, H, 8, 0, 0, 0, 0))
                + chunk(b"IDAT", zlib.compress(raw, 9)) + chunk(b"IEND", b""))


def srgb(v):
    return round(255 * (12.92 * v if v <= 0.0031308 else 1.055 * v ** (1 / 2.4) - 0.055))


def main(out):
    tile, direct = make_tile()
    print("tile: phases %s, equal direct neighbours %d" % ([tile.count(p) for p in range(3)], direct))
    rnd = random.Random(5)
    rand16 = [i % 3 for i in range(256)]
    rnd.shuffle(rand16)
    spread = make_spread()
    shift = [0]
    for _ in range(H - 1):
        shift.append(shift[-1] + rnd.choice((1, 2)))
    sets = [("1: in phase, 24 Hz", 3, lambda x, y: 0),
            ("2: diagonal, 24 Hz", 3, lambda x, y: (y * W + x) % 3),
            ("3: 16x16 tile, 24 Hz", 3, lambda x, y: tile[(y & 15) * 16 + (x & 15)]),
            ("4: checkerboard, 36 Hz", 2, lambda x, y: (x + y) & 1),
            ("5: random 16x16, 24 Hz", 3, lambda x, y: rand16[(y & 15) * 16 + (x & 15)]),
            ("6: spread 64x64, 24 Hz", 3, lambda x, y: spread[(y & 63) * 64 + (x & 63)]),
            ("7: zigzag rows, 24 Hz", 3, lambda x, y: (x + shift[y]) % 3)]
    for title, n, phase in sets:
        if n == 3:
            print("%-24s unevenness in 4x4: %4.1f %%, in 8x8: %4.1f %%"
                  % (title, unevenness(phase, 4), unevenness(phase, 8)))
    data = b""
    for i, (title, n, phase) in enumerate(sets, 1):
        d, patches = scene(n, title)
        frames = [[[int((phase(x, y) - k) % n < d[y][x]) for x in range(W)] for y in range(H)]
                  for k in range(n)]
        for y in range(H):
            for x in range(W):
                assert sum(f[y][x] for f in frames) == d[y][x]
        for f in frames:
            data += b"".join(int("".join(map(str, r)), 2).to_bytes(W // 8, "big") for r in f)
        # how much a 16x16 area of flat grey changes in brightness between frames
        for x0, y0, _, _, lev in patches[1:-1]:
            c = [sum(f[y][x] for y in range(y0, y0 + 16) for x in range(x0, x0 + 16)) for f in frames]
            print("set %d level %d: black pixels per 16x16 area, by frame: %s" % (i, lev, c))
        png(os.path.join(out, "preview%d.png" % i), [[srgb(1 - v / n) for v in r] for r in d])
    with open(os.path.join(out, "GREY4.DAT"), "wb") as f:
        f.write(data)
    print("GREY4.DAT: %d bytes" % len(data))


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    main(sys.argv[1])
