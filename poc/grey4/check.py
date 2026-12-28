#!/usr/bin/env python3
"""Drive and check a Hatari recording of GREY4.PRG.

Usage: check.py drive FIFO        press 2 to 7, p, p, q with pauses
       check.py frames RAW DAT    RAW: 640x400 8-bit grey frames, one per VBL

"frames" names each recorded frame by the GREY4.DAT screen it equals, then
requires for every scheme an unbroken run in the right order, a pause that
holds one screen, and something else (the desktop) at the end.
"""
import itertools, sys, time

SETS = [(0, 1, 2), (3, 4, 5), (6, 7, 8), (9, 10), (11, 12, 13), (14, 15, 16), (17, 18, 19)]


def drive(fifo):
    time.sleep(7)
    with open(fifo, "w") as f:
        for key in "234567ppq":      # Hatari takes single characters as such
            f.write("hatari-event keydown %s\n" % key); f.flush(); time.sleep(0.08)
            f.write("hatari-event keyup %s\n" % key); f.flush(); time.sleep(0.6)


def frames(raw, dat):
    d = open(dat, "rb").read()
    names = {d[i * 32000:(i + 1) * 32000]: i for i in range(20)}
    if len(names) != 20:
        sys.exit("screens are not distinct")
    seq, table = [], bytes(1 if v < 128 else 0 for v in range(256))
    pack = {}
    with open(raw, "rb") as f:
        while len(b := f.read(256000)) == 256000:
            if b not in pack:
                pack[b] = int(b.translate(bytes(49 if t else 48 for t in table)), 2).to_bytes(32000, "big")
            seq.append(names.get(pack[b], -1))
    runs = [(k, len(list(g))) for k, g in itertools.groupby(seq, lambda i: next((n for n, s in enumerate(SETS) if i in s), -1))]
    print("%d frames; (scheme or -1 for other, frames):" % len(seq), [(k + 1 if k >= 0 else -1, n) for k, n in runs])
    ok = [k for k, _ in runs if k >= 0] == list(range(7)) and runs[-1][0] == -1
    pos = 0
    for k, n in runs:
        part = seq[pos:pos + n]; pos += n
        if k < 0:
            continue
        bad = [i for i in range(1, n) if part[i] != SETS[k][(SETS[k].index(part[i - 1]) + 1) % len(SETS[k])]]
        held = sum(part[i] == part[i - 1] for i in bad)
        print("scheme %d: %d frames, %d out of order, %d held" % (k + 1, n, len(bad) - held, held))
        ok &= n > 20 and len(bad) == held and (held > 20 if k == 6 else held == 0)
        if k == 6:
            ok &= all(b - a == 1 for a, b in zip(bad, bad[1:]))
    print("PASS" if ok else "FAIL")
    return not ok


if len(sys.argv) == 3 and sys.argv[1] == "drive":
    drive(sys.argv[2])
elif len(sys.argv) == 4 and sys.argv[1] == "frames":
    sys.exit(frames(*sys.argv[2:]))
else:
    sys.exit(__doc__)
