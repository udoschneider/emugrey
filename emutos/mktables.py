#!/usr/bin/env python3
"""Write src/bios/greytab.h: which of the three screens differs, for the schemes 6 and 7 of the grey mode.
Also greyextra.h: 3 and 5 of the first pattern test, for programs that supply them through the cookie.
Same generators as poc/grey4/mkgrey.py; the zigzag is shortened to 64 lines that repeat without a break."""
import os, random, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(here, "../poc/grey4"))


def zigzag():
    rnd = random.Random(5)
    while True:
        s = [0]
        for _ in range(63):
            s.append((s[-1] + rnd.choice((1, 2))) % 3)
        if s[-1] != s[0]:
            return s


def phases():
    """{scheme: function(x, y) -> screen}"""
    from mkgrey import make_spread, make_tile
    t, z, tile = make_spread(), zigzag(), make_tile()[0]
    r = [i % 3 for i in range(256)]
    random.Random(5).shuffle(r)
    return {2: lambda x, y: (x + y) % 3, 3: lambda x, y: tile[(y & 15) * 16 + (x & 15)],
            5: lambda x, y: r[(y & 15) * 16 + (x & 15)], 6: lambda x, y: t[(y & 63) * 64 + (x & 63)], 7: lambda x, y: (x + z[y & 63]) % 3}


if __name__ == "__main__":
    p, z = phases(), zigzag()
    word = lambda n, y, c, k: "0x%04x" % int("".join(str(int(p[n](c * 16 + i, y) == k)) for i in range(16)), 2)
    row = lambda n, y: "    { " + ", ".join(word(n, y, c, k) for k in range(2) for c in range(4)) + " },\n"
    with open(os.path.join(here, "src/bios/greytab.h"), "w") as f:
        f.write("/*\n * greytab.h - patterns for the grey mode, written by mktables.py: do not edit\n *\n"
                " * Copyright (C) 2026 The EmuTOS development team\n *\n"
                " * This file is distributed under the GPL, version 2 or at your\n"
                " * option any later version.  See doc/license.txt for details.\n */\n\n"
                "/* 64x64 pixels: for each line 4 words for screen 0, then 4 for screen 1 */\n"
                "static const UWORD spread_table[TABLE_LINES][8] = {\n")
        for y in range(64):
            f.write(row(6, y))
        f.write("};\n\n/* the diagonal pattern, with an irregular shift for each line */\n"
                "static const UBYTE zigzag_shift[TABLE_LINES] = {\n")
        for i in range(0, 64, 16):
            f.write("    " + ", ".join(map(str, z[i:i + 16])) + ",\n")
        f.write("};\n")
    with open(os.path.join(here, "greyextra.h"), "w") as f:
        f.write("/* greyextra.h - more patterns, to be supplied through the EGry cookie. Written by mktables.py: do not edit.\n"
                "   64x64 pixels: for each line 4 words for screen 0, then 4 for screen 1 */\n")
        for n, name in ((3, "tile"), (5, "random")):
            f.write("\nstatic const unsigned short grey_%s[64][8] = {      /* %d of the first test */\n" % (name, n))
            f.write("".join(row(n, y) for y in range(64)) + "};\n")
