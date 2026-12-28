#!/usr/bin/env python3
"""Check recorded frames of a paused SCROLL4: check.py <raw gray frames> <rows.bin> <method 1-5>
Every frame must be one of the three phases (or the mono picture) computed here pixel by pixel."""
import sys
raw, rows, method = sys.argv[1], open(sys.argv[2], "rb").read(), int(sys.argv[3])
W = 640
P = [int("".join("1" if x % 3 == q else "0" for x in range(W)), 2) for q in range(3)]


def planes(n, y):
    r = rows[(n * 16 + y) * 160:(n * 16 + y + 1) * 160]
    return (int.from_bytes(b"".join(r[i:i + 2] for i in range(p, 160, 4)), "big") for p in (0, 2))


want = {}
for first in range(32):
    for k in range(3 if method > 2 else 1):
        out = b""
        for y in range(16, 400):
            n, l = (first + (y - 16) // 16) % 32, y % 16
            if method > 2:
                a, b = planes(n, l)
                m = P[(k - y) % 3]
                v = a & ~m | b & m
            else:
                o = 81920 + (n * 16 + l) * 80
                v = int.from_bytes(rows[o:o + 80], "big")
            out += v.to_bytes(80, "big")
        want[out] = (first, k)
table, got = bytes(49 if v < 128 else 48 for v in range(256)), []
with open(raw, "rb") as f:
    while len(b := f.read(W * 400)) == W * 400:
        got.append(want.get(int(b[W * 16:].translate(table), 2).to_bytes(30720, "big")))
bad = got.count(None)
order = method < 3 or all(q[1] == (p[1] + 1) % 3 for p, q in zip(got, got[1:]) if p and q)
ok = got and not bad and order and len({g[0] for g in got}) == 1
print("method", method, len(got), "frames,", bad, "wrong, order", order, got[:1], "PASS" if ok else "FAIL")
sys.exit(not ok)
