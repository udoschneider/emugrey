# GREY4: do four greys work on an SM124?

Shows six black-to-white gradients (nearest colour, ordered dither, Floyd-Steinberg; each in
black/white and with greys), solid patches, text and one-pixel lines. Greys are made by cycling
screens at VBL. This decides whether a grey VDI driver is worth writing.

Needs an ST/STE in high resolution with 1 MB. Write `out/grey4.st` or `out/grey4.msa` to a 720 KB floppy, or copy
both files from `out/disk/`, and start `GREY4.PRG`.

| Key | Scheme |
| --- | --- |
| 1 | 4 levels, all greys in phase (what two buffers shown A, A, B would do) |
| 2 | 4 levels, phase `(y*640+x) mod 3` |
| 3 | 4 levels, phase from an irregular 16x16 tile |
| 4 | 3 levels, checkerboard phase, two screens |
| 5 | 4 levels, phase from a plain random 16x16 table |
| 6 | 4 levels, phase from a 64x64 table, random but evenly spread |
| 7 | 4 levels, the diagonal of 2 stepping left or right at random per row |
| P | freeze one screen / resume |
| Esc, Q | quit |

`./build.sh` builds everything (needs the `stlx-build` image and `stlx-xtools` volume of stlx).
`TOS=rom.img ./test.sh [st|ste|megaste]` checks every displayed frame in Hatari.
`out/preview*.png` show the averaged picture, without flicker.

`prg.ld` and `mkprg.py` come from stlx. `font8x16.bin` is extracted from EmuTOS (GPL v2 or later).
