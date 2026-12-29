# vq_color() returns white for pen 1 in monochrome (requested value)

**EmuTOS 1.4**, 256 KB UK ROM, ST and STE, SM124 mode. `vdi/vdi_col.c` in master (5428e0d30) is the same as in 1.4.

## What happens

In ST high, `vq_color(handle, 1, 0, rgb)` (last requested value) returns 1000/1000/1000. TOS 1.04 returns 0/0/0.

| | TOS 1.04 | EmuTOS 1.4 |
| --- | --- | --- |
| pen 0, requested | 1000 1000 1000 | 1000 1000 1000 |
| pen 1, requested | 0 0 0 | **1000 1000 1000** |
| pen 0, actual | 1000 1000 1000 | 1000 1000 1000 |
| pen 1, actual | 0 0 0 | 0 0 0 |

`vqcol.c` prints this table. Tested in Hatari 2.6.1.

## Effect on programs

Programs that look for the pen nearest to a colour take pen 0 for black. Kandinsky 2.51 then draws black outlines in white:
open `BILDER\747.GEM`.

TOS 1.04:

![TOS 1.04](tos104.png)

EmuTOS 1.4:

![EmuTOS 1.4](emutos14.png)

EmuTOS 1.4 with the fix below:

![with the fix](fixed.png)

(The fills that stick out of the outline are the same in TOS 1.04. The dashes are Kandinsky's Bezier tangents.)

## Cause

`init_colors()` calls `set_color(i, REQ_COL[i])`. On a monochrome screen `set_color()` passes that pointer on to `adjust_mono_values()`,
which changes the values in place: for pen 1 (black) it sets all three to 1000, to make hardware register 0 white. So `REQ_COL[1]` itself
becomes white. `vdi_vs_color()` is not affected, because it passes a copy.

## Suggested fix

Let `set_color()` adjust a copy. See `fix.patch`.
