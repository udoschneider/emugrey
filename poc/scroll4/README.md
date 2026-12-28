# SCROLL4: how fast can a full 4-grey screen scroll?

Needs an ST/STE in high resolution and 157 KB free. Write `out/scroll4.st` or `out/scroll4.msa` to a 720 KB floppy
and start `SCROLL4.PRG`. It scrolls 24 text rows by one row (16 lines) per step, without pause.

| Key | Method |
| --- | --- |
| 1 | mono, processor (for comparison) |
| 2 | mono, blitter (for comparison) |
| 3 | 4 greys, processor scrolls the hidden screen and rebuilds all three visible ones |
| 4 | 4 greys, the same with the blitter |
| 5 | 4 greys, blitter moves the three finished screens; only the new row is rebuilt |
| P | pause / go on |
| Q, Esc | quit |

Greys use the diagonal scheme (2 in GREY4). 2, 4 and 5 are ignored without a blitter.
Method 5 works because moving the picture by 16 lines only swaps the roles of the three screens.
In method 4 half-finished screens are visible for a moment.

`build.sh` builds it, `TOS=rom.img ./test.sh ste` checks every method frame by frame in Hatari.

Hatari, 8 MHz STE, EmuTOS 1.4, steps per second: 1: 52.6, 2: 53.2, 3: 5.2, 4: 5.6, 5: 10.1.
