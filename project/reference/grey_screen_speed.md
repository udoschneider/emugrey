# Speed of the grey screen

All figures: Hatari 2.6.1, EmuTOS 1.4, times per second, measured 2026-12-28 with `poc/speed/GREYSPD.PRG` (about 25 s).
Compare only runs with the same blitter setting.

## The blitter setting decides

**XControl on the disk image switches the blitter on at boot**, through the setting stored in `GENERAL.CPX`. It also sets
a Mega STE to 16 MHz with cache. Without XControl, EmuTOS leaves the blitter off, and box and scroll are much slower.
This once looked like a mysterious speed gain.

| Test | Mono, blitter on | Scheme 2, off | Scheme 2, on | 6 and 7, off | 6 and 7, on |
| --- | ---: | ---: | ---: | ---: | ---: |
| Text line, 60 characters | 93.3 | 42.2 | 42.2 | 40.7 | 40.7 |
| Outline of a big window | 232.3 | 33.3 | 44.3 | 28.3 | 36.0 |
| Filled box 64x48 | 559.7 | 98.0 | 189.7 | 92.3 | 169.1 |
| Scroll one text line | 35.3 | 3.1 | 4.8 | 2.9 | 4.3 |
| Change mouse pointer | 216.3 | 162.7 | 162.7 | 159.0 | 159.0 |
| Dialog | 11.9 | 3.3 | 4.1 | 3.0 | 3.7 |
| Console, 60 characters | 21.1 | 9.7 | 9.7 | 9.1 | 9.1 |
| Console, scroll | 32.1 | 4.2 | 4.2 | 3.8 | 3.8 |

STE at 8 MHz, program version.

## ROM and Mega STE

Scheme 2, blitter on; the Mega STE at 16 MHz with cache:

| Test | STE, program | STE, ROM | Mega STE, program | Mega STE, ROM |
| --- | ---: | ---: | ---: | ---: |
| Text line | 42.2 | 43.1 | 70.3 | 72.4 |
| Outline | 44.3 | 46.0 | 70.8 | 77.7 |
| Box | 189.7 | 192.7 | 262.0 | 292.3 |
| Scroll | 4.8 | 4.9 | 7.2 | 7.4 |
| Dialog | 4.1 | 4.2 | 6.3 | 7.0 |

The ROM's real advantages are a single start and more free memory, not speed.

## What counts as fast enough

- User on `poc/scroll4`, on the real 1040STE: 5 steps per second is fast enough, 3 is acceptable.
- User on the stock 1040STE, with a version slower than today's: "perfectly fine speed wise". Flicker "quite tolerable".
- So the limit is 3 scroll steps per second with the blitter on. More work on scrolling needs a new reason.
- Cycling the screens costs no measurable processor time: GB6 shows CPU 99 % in mono and in grey, but display 70 % and 34 %.
