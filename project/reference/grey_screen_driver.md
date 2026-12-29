# The grey screen driver

How the four greys work inside EmuTOS, why it is built this way, and what was tried and dropped.
Code: `emutos/patches/0001-grey-screen.patch`; after `git apply`, `bios/greyscr.c` starts with a summary.

## Principle

Programs draw into a hidden 640x400 screen with 2 planes ("master"). Three visible mono screens are built from it, and the
VBL shows them in turn: 71 Hz, so a grey pixel repeats at about 24 Hz.

| Pixel value (plane 1, plane 0) | Black in | Looks | VDI pen |
| --- | --- | --- | --- |
| 0 | 0 of 3 screens | white | 0 |
| 2 (1, 0) | 1 | light grey | 3 |
| 1 (0, 1) | 2 | dark grey | 2 |
| 3 | 3 | black | 1 |

For a word with planes A (first in memory, plane 0) and B, and the mask Mk of the pixels that belong to screen k:
`out_k = A ^ ((A ^ B) & Mk)`. The three masks never overlap and together cover everything.

| Scheme | Mask: the pixel belongs to screen | Note |
| --- | --- | --- |
| 1 | - | grey mode off, plain mono |
| 2 | `(x + y) mod 3` | default, fastest; the user's choice in the first test on the SM124. In real programs later: 7, then 2, then 6 |
| 6 | 64x64 table, random but even | table from `emutos/mktables.py` |
| 7 | `(x + z[y mod 64]) mod 3`, z steps by 1 or 2 at random | same script |

3, 4 and 5 existed only in the pattern test `poc/grey4` and were dropped: 3 looked strange, 5 is uneven, 4 has three levels.
All greys in phase (scheme 1 of that test) flicker badly. That is why three screens are used, not two shown A, A, B.

## Memory

At the top of ST RAM, from low to high; addresses for 4 MB:

| Part | Size | Start |
| --- | --- | --- |
| three visible screens | 3 x 32,000 | $3d4c00 |
| mask table for 6 and 7 | 16,384 | $3ec300 |
| master, 160 bytes per line | 64,000 | $3f0300 = `phystop` - 64,768 |
| plain mono screen (scheme 1), inside the master | 32,000 | $3f8000 = `phystop` - 32,768 |

The visible screens must start at multiples of 256, because an ST has no register for the low byte of the screen address.
Plain mono does not give the extra memory back.

## Who updates the visible screens

| Source of change | How |
| --- | --- |
| VDI and Line-A | `grey_mark()` in the drawing code collects up to 8 areas; `grey_flush()` at the end of the call rebuilds them |
| console (vt52) | `grey_update()` / `grey_update_addr()` at once |
| mouse pointer, sprites | `grey_show()`, `grey_hide()`, `grey_spot()` |

- **Several areas, not one box:** the outline of a window changes little, but a box around it is the whole window. This
  made outlines more than four times faster.
- **A hidden pointer stays visible for up to 2 frames** (`grey_hide_tick()` in the VBL). GEM-View hides and shows it several
  times a second; without the delay it was missing in about one frame of 180.
- **`grey_busy`** keeps the pointer and the blinking cursor in the VBL from drawing in the middle of a rebuild.
- **Nothing is marked while `v_bas_ad` points elsewhere.** GEM-View lets the VDI draw into its own bitmap that way.
- **The screen switch is the first thing in `_int_vbl`**, before the `_vblsem` test. Otherwise the cycle would stop while
  the semaphore is held.

New VDI drawing code must call `grey_mark()`, or its output stays invisible.

## What programs see

- `Getrez` 2, 640x400, 4 colours. The plane count comes from `v_opnwk` and `vq_extnd`.
- `Logbase` and `Physbase` return the master. `Setscreen` with another physical address is ignored.
- Palette writes go to `grey_palette`, not to the hardware: in high resolution, register 0 would invert the screen. The
  greys do not follow them yet (`thoughts/20261228_grey_program_colours.md`).
- Default pens 2 and 3 are set to 333 and 667 per mille; in EmuTOS they would be red and green.

## The cookie

`EGry` points to a small structure (`emutos/emugrey.h`, for programs): version, current pattern, built-in patterns, and
`set(pattern, table)`. It exists if the machine can show greys, also when plain mono was chosen; then the pattern is 1 and `set()` fails.

- **Built in:** 2, 6, 7. **Supplied by the caller:** any number from 256 on, with a table of 64 lines, 1 KB, as `spread_table`. It is
  expanded into the driver's mask table, so the caller's memory is not needed afterwards. 3 and 5 of the first test are in
  `emutos/greyextra.h`.
- A pixel given to two screens belongs to screen 0, so a bad table cannot make wrong greys.
- `set()` holds `grey_busy` while it builds the table and all three screens: 0.17 s to pattern 2, 0.26 s to a table (STE, 8 MHz, Hatari).
  The pointer stands still that long. It fails if `grey_busy` is already set, i.e. when called from an interrupt at a bad moment.
- It works on the hidden screen directly, so it does not matter where `v_bas_ad` points.
- Why no XBIOS call: `Setscreen` changes resolutions and resets Line-A, `EsetGray` is a TT call, and a new number is not ours to take.
- `EGry` is not among the 632 names in the list of tos.hyp (December 2026).

## Known limits

- A program that writes to screen memory in mono format shows garbage. Answer: plain mono at start-up, agreed with the user.
- A program that writes into the master in the right format stays invisible until something redraws the place
  (`thoughts/20261228_redraw_key.md`).
- A program that blocks interrupts for longer than a frame stops the cycle. GB6 seems to do so in its RAM test.
- To the eye, one third of the light looks like about 60 % grey, so the levels are not evenly spaced.
- `grey_select()` changes the number of planes, so it only works before the VDI is in use: at the start screen. Between the grey
  patterns, programs can switch at any time, see "The cookie".

## Rules for the source

- Everything is behind `CONF_WITH_GREY_SCREEN`. Switched off, the build must stay byte-identical to EmuTOS 1.4.
- Not possible with VIDEL or TT video; `grey_init_mode()` also requires a mono monitor.
- EmuTOS compiles with 16-bit `int`. Use its `muls()` and `divu()` helpers for screen offsets.
- After a change, refresh the patch (see `emutos/README.md`). `emutos/src/` is a separate clone and not in our repository.

## Tried or considered, and dropped

| Idea | Why not |
| --- | --- |
| NVDI and ImgView | ImgView demands NVDI 5.03, which is closed source |
| A resident program that only patches Line-A variables, as Hatari's `--vdi` does | Hatari also makes the hardware read as medium resolution, impossible on an SM124; EmuTOS keeps its pixel shift in an internal variable |
| Merge with the blitter | 5.6 instead of 5.2 scroll steps per second: the masks need too many passes |
| Scrolling by moving the finished screens | 10.1 instead of 5.2 steps, but only for scheme 2 (a move swaps the roles of the screens), and only vertical moves were tried. The user finds the speed fine without it |
| Constant refresh of the whole screen in the background | a full merge takes about 0.15 s of processor time |
