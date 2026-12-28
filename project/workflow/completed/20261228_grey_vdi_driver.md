---
type: code
priority: Should Have
---

# Grey VDI driver for ST high resolution

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-28 |
| Backlog | 2026-12-28 |
| Active  | 2026-12-28 |
| Completed | 2026-12-28 |

## 2026-12-28: Initial thought

**Idea.** Cycle three 640x400 screens at VBL (71 Hz). A pixel black in 0, 1, 2 or 3 of them gives
four levels at about 24 Hz. Neighbouring pixels get different phases, so flat greys keep a constant
brightness from frame to frame.

**Decided**

- Target: existing GEM programs, unmodified. So a full VDI, not a library.
- Development in Hatari, then a real SM124.
- Three screens, not two. A, A, B also gives four levels, but forces all greys into one phase.

**Leaning towards**

- EmuTOS as the base, possibly our own EmuTOS version. fVDI second (licence questions, see the vault);
  NVDI and stock TOS are closed source.
- Programs draw into a normal 2-plane screen; the driver merges changed areas into the three visible
  ones: `(A & ~Mk) | (B & Mk)`, Mk = pixels with phase k. Costs 64 KB on top of 96 KB.
- Phase from an irregular 16x16 tile. `(y*width+x) mod 3` is `(x+y) mod 3`, which moves one pixel per
  frame, and period 3 does not fit 16-pixel patterns or the blitter's halftone.

**Checked**

- EmuTOS 1.4 boots to its desktop at 640x400 with 2 planes in Hatari (`--vdi on --vdi-planes 2`,
  width 640, height 400). Usable as the reference picture.
- `poc/grey4` shows the right screen in every frame on emulated ST, STE and Mega STE.

**Open**

- How it looks on an SM124: flicker, crawl, thin lines and text. Hatari cannot answer this. If it
  fails, two screens with a checkerboard (three levels, 36 Hz) are the fallback.
- Merge cost at 8 MHz. Copying one screen takes more than one frame.
- Programs that write to the screen directly, and what Getrez should return.
- Greys are not evenly spaced to the eye: 1/3 of the light looks like about 60 % grey.

## 2026-12-28: Phase scheme shortlist

Viewed in Hatari with vsync on; the monitor's refresh rate and Hatari's frame skipping are not known,
so this is a shortlist, not a result. Going to the real SM124: **7, 6 and 2**.

| Key | Scheme | Unevenness of flat 1/3 grey, 4x4 pixels | Status |
| --- | --- | --- | --- |
| 7 | diagonal, each row steps left or right at random | 3.8 % | shortlist |
| 6 | 64x64 table, random but evenly spread | 5.6 % | shortlist |
| 2 | diagonal, `(y*width+x) mod 3` | 2.9 % | shortlist |
| 3 | arranged 16x16 tile | 7.4 % | out, looked strange |
| 5 | random 16x16 table | 11.6 % | not shortlisted |
| 1 | in phase | 66.7 % | only as the comparison |
| 4 | three levels, checkerboard, 36 Hz | not calculated | fallback if 24 Hz flickers too much |

This replaces two points above: the 16x16 tile is no longer preferred, and period 3 is not an obstacle.
With a 2-plane master the CPU does the merge, and for 2 and 7 the mask is three words repeating along
a row. Scheme 6 needs a 64x64 mask table (four words per row) for each phase.

The driver should treat the scheme as mask data, so the choice can stay open. Only the three-level
fallback changes more than the masks.

Still open: which three to five GEM programs must work in grey (the acceptance test).

## 2026-12-28: Acceptance programs, and a layer below the VDI

**Programs that must work in grey:** ImgView, Vision, Texel, Atari Works, Kandinsky.

- ImgView requires NVDI 5.03; fVDI, MVDI or another VDI alone is not enough (its author's page). It also
  rejects ST medium because of the aspect ratio, so the mode must report square pixels.
- Texel: from 640x400, about 1.5 MB free, NVDI 3.02 or later recommended (ST-Computer 12/1995).
- Vision, Atari Works, Kandinsky: no stated NVDI or colour requirement found yet.

So an own EmuTOS with its own VDI cannot pass ImgView.

**New candidate: a display layer below the VDI.** Hatari gets 640x400 with 2 planes out of an unmodified
TOS by changing only the Line-A variables and the values v_opnwk returns (`src/vdi.c`, `VDI_LineA` and
`VDI_Complete`). A resident program could do the same on a real ST: give the VDI a hidden 2-plane screen,
and merge it into the three visible ones. The VDI stays TOS's, EmuTOS's or NVDI's.

- Not proven: that NVDI 5.03 follows those values. Test: NVDI in Hatari with
  `--vdi on --vdi-planes 2 --vdi-width 640 --vdi-height 400`.
- Harder than in an own VDI: knowing which areas changed. Options: wrap the VDI trap, or compare in
  the background.
- Own EmuTOS remains the fallback if NVDI does not follow, without ImgView.

Prior art found: MGIF, a free Atari viewer, showed four greys by flickering on monochrome monitors (JPEG FAQ).

## 2026-12-28: NVDI and ImgView dropped; own EmuTOS again

**Decided:** no NVDI and no ImgView for now. Acceptance programs: Vision, Texel, Atari Works, Kandinsky.

**Correction to the section above.** Hatari does more than change Line-A variables and v_opnwk's results: it
also makes the video hardware read as medium resolution (`src/video.c`). On an SM124 that is not possible.
And stock EmuTOS accepts changed Line-A variables only from cartridge programs, before it boots from disk
(`bios/bios.c`, `set_rez_hacked`); its pixel address shift is an internal variable. So a resident program
on stock EmuTOS does not work as described. Atari's own TOS was not examined.

**Now preferred:** the display layer inside an own EmuTOS.

- High resolution reports 640x400 with 2 planes (`vmode_table`, `bios/screen.c`).
- `v_bas_ad` points to the hidden 2-plane screen; the visible screens are separate.
- The VDI's drawing code stays; it marks the areas it changed.
- The VBL cycles the three visible screens; changed areas are merged with the phase masks.

**Toolchain:** stlx's gcc 16.2 crashes (internal compiler error) on EmuTOS's `-mshort` build. EmuTOS needs its
usual m68k-atari-mint gcc, in a container of its own. The test program is not affected.

**Open:** what Getrez returns (2 = high says "1 plane" to many programs, 1 = medium says "640x200"); merge
speed at 8 MHz; programs that draw without the VDI, whose changes nobody marks.

## 2026-12-28: The programs with four colours, tried in Hatari

EmuTOS 1.4, emulated 4 MB ST. "2-plane" is Hatari's 640x400x2 mode; "medium" is the real 640x200 mode.

| Program | Source | Result with 4 colours |
|---|---|---|
| Texel 2.30 en (2021) | https://68k.computer/atari-st/texel/ | medium: works, opens a sheet, uses red and green cells. 2-plane: not testable, see below |
| Kandinsky 2.51 en | atari-home.de, Floppyshop Art 3873 (boot sector needs repair) + fonts from Delta Labs 040 | 2-plane: works, opens a drawing, offers red and green |
| Vision (zip of January 2026) | http://jlusetti.free.fr/vision.htm | warns that 4 colours are "not officially supported"; its own VISION.IMG is garbled in 2-plane **and** medium, correct in mono |
| Atari Works 1.207 | listed in archive.org Atari_ST_TOSEC_2012_04_23 (3 disks); commercial, not downloaded | not tested |

- **Vision fails as an unmodified program** on EmuTOS; it is not a Hatari effect, medium shows it too.
- **Programs set their own palette.** Vision changed all four colours when it opened the picture. So the merge
  needs a table from pen to grey level that follows vs_color, and a palette change means a full merge.
- Default pens 2 and 3 are red and green; the driver should start them as the two greys.
- **Hatari limit:** Texel needs WDIALOG, and that panics EmuTOS at $fa0028 in 2-plane mode. Hatari's
  hook (`src/vdi.c`, `VDI_OldPC`) holds one VDI call at a time; nested calls are the likely cause.
  An own EmuTOS would not use that hook.
- Not tested: original Atari TOS, 1 MB, speed.

## 2026-12-28: GEM-View as a picture viewer

Suggested by Udo in place of Vision. GEM-View 3.18 (1997), https://www.fiebelkorn.net/, unregistered trial
(number 000000; the author gives keys by e-mail). Tried in Hatari, EmuTOS 1.4, 4 MB ST.

- **Works unmodified with 4 colours**, in 640x400x2 and in medium. No warning, no WDIALOG, no NVDI.
- It reduced a 256-grey GIF to 4 greys of its own choice and set them with the palette: 000, 222, 666, ccc
  (as Hatari shows them). In mono it uses Floyd-Steinberg.
- 320x240 GIF, load and process: 1:24 with 4 colours, 16.5 s in mono (its own timer).
- **Consequence for the driver:** the four levels are fixed at 0, 1/3, 2/3, 1. Mapping each pen to the nearest
  level could merge 000 with 222 and turn ccc (its white) grey. Idea, not tested: sort the pens by
  brightness and give them the four levels in order. vq_color could report the real levels.
- Not tested: dithering to a fixed 4-grey palette, which would suit the driver best; 1 MB; original TOS.
- Its GIF loader worked; Vision's VISION.IMG (an RGB XIMG) was not recognised.

## 2026-12-28: Vision replaced by GEM-View; EmuTOS from disk instead of ROM

**Decided:** acceptance programs are GEM-View, Texel, Kandinsky, Atari Works.

**Udo's idea:** start our EmuTOS from disk or the AUTO folder, so any machine can try it without new ROMs.
EmuTOS already has this as build targets: `prg` (also `prg256`) and `flop`. Tried the official 1.4 builds in
Hatari, 1 MB ST, mono:

| Start | OS address (`_sysbase`) | memory between membot and memtop |
|---|---|---|
| ROM | $e00000 | 948,020 bytes |
| boot floppy | $2cb0 | 641,856 bytes |
| AUTO\EMUTOS.PRG | $2cb0 | 638,784 bytes |

All three reach the desktop. The program was started from the EmuTOS ROM; not tested from Atari's own TOS.

- The driver needs about 128 KB more (two more screens, the 64 KB master). So about 500 KB is left on 1 MB,
  before the AES and desktop take theirs. Texel (about 1.5 MB free) needs a bigger machine either way.
- From the AUTO folder the file name must start with EMUTOS: the RAM version skips such names when it runs AUTO
  again, otherwise it would restart itself (`autoexec`, `bios/bios.c`).
- Preferred form for delivery and SM124 tests: `flop` first, `prg` for hard disks. ROM stays possible.

## 2026-12-28: Target machine

**Udo's test machine: 1040STE with 4 MB**, SM124. So memory is no limit for the first version; 1 MB is not a goal for now.

- The STE has a blitter. Idea, not tested: let it do the merge. The masks repeat every three words, so it would need
  several passes; whether that beats the CPU is open.
- Keep a CPU version, so an ST without blitter still works.

## 2026-12-28: First look on the real SM124

Udo ran GREY4 on the real machine. **Ranking: 2 (diagonal), 6 (spread random 64x64), 7 (zigzag).**

**Decided:** the scheme is configurable in the final driver. Default 2.

- One merge routine can serve all three: a mask table with one pointer per screen row. Rows of 2 and 7 repeat every
  3 words, rows of 6 every 4 words, so a common row length is 12 words. Not built or timed.
- A special fast routine for 2 stays possible, as its mask is the simplest.
- Not reported yet: flat greys, text and thin lines, scheme 4, whether it is usable for longer work.

## 2026-12-28: Go, and the critical round

**Udo: it's a go** after seeing it on the SM124. Critical round before promotion, one point at a time.

**Getrez: proposed answer 2 (high).** The mono monitor and 640x400 are real; only the plane count differs, and that
comes from v_opnwk/vq_extnd. Texel only passes Getrez+2 to v_opnvwk. Kandinsky: no Getrez call found by a byte scan;
GEM-View: none found either, but one Logbase and one Setscreen call, purpose unknown. Scan can miss calls.

**Point 1, speed (open).** Counting 68000 instructions for a word-by-word merge: about 80 cycles per 16 pixels for all
three screens, so 16,000 words take about 1.3 million cycles, or 0.16 s at 8 MHz. The VDI also draws two
planes instead of one. Not measured, blitter not considered.

## 2026-12-28: Speed test SCROLL4

Udo could not name a pass mark without seeing it, so `poc/scroll4` scrolls 24 text rows, 16 lines per step.
Every displayed frame was checked in Hatari. Steps per second, 8 MHz STE, EmuTOS 1.4:

| Method | Steps/s |
|---|---|
| mono, processor / blitter | 52.6 / 53.2 |
| 4 greys, processor rebuilds all | 5.2 |
| 4 greys, blitter rebuilds all | 5.6 |
| 4 greys, blitter moves the finished screens | 10.1 |

- The blitter hardly helps rebuilding, because the masks need 9 extra passes per screen.
- **Moving finished screens doubles the speed.** With scheme 2 a move by (dx, dy) only swaps the roles of the
  screens by dx+dy mod 3. Schemes 6 and 7 do not have this property in general, so they stay slower: a reason for 2 as default.
- Tested only for vertical moves of the full width. Sideways moves need bit shifts.
- Waiting for Udo's verdict on the real STE.

## 2026-12-28: Point 1 closed: speed

**Udo:** method 5 is fast enough, method 3 is acceptable. So:

- Pass mark: a full-screen scroll by one text row at about 10 steps/s with scheme 2, about 5 with 6 and 7 (8 MHz).
- Schemes 6 and 7 stay full options, not only for pictures.
- The driver needs both ways: rebuild a changed area, and move finished areas for screen-to-screen copies.

## 2026-12-28: Point 2: programs that go around the VDI (open)

**GEM-View moves the VDI's screen.** Disassembly of 3.18: it calls Logbase, then Setscreen with a new logical
address only (-1 for the rest), and changes Line-A variables for width, height and line length. So the
VDI draws into GEM-View's own bitmap; later it restores the old address. When it does this was not observed. Rules:

- The merge uses the hidden screen's fixed address, never `v_bas_ad`.
- Areas are marked only while `v_bas_ad` points to the hidden screen.
- Logbase returns the hidden screen. The three visible ones stay private.
- To decide: what Physbase returns, and what a Setscreen with a new physical address does.

**Proposed for programs that write to screen memory themselves:** not supported in grey mode; start in plain mono for
them. A key redraws the whole screen. No constant background refresh: a full merge costs about 0.15 s of processor time.

**Point 2 closed. Udo agreed:** no support for direct drawing in grey mode; plain mono is chosen at start-up.

## 2026-12-28: Point 3: mouse pointer and timing (design answer, no open question for Udo)

Read in the EmuTOS source: the VBL handler returns early when `_vblsem` is taken (`_int_vbl`, `bios/vectors.S`), and
the pointer is drawn from the VBL queue (`vb_draw`, `vdi/vdi_mouse.c`).

- **Screen switch at the very top of `_int_vbl`, before the `_vblsem` test.** Otherwise the cycle stops whenever the
  semaphore is held, and greys turn into visible stripes.
- **Merge right after each VDI call**, for the area it changed. Nothing is left to a background task.
- **Pointer:** `vb_draw` draws into the hidden screen, then merges the old and new spot. It must not run in the
  middle of another merge, or that merge writes back old words: a busy flag delays it by a frame.
- **Large merges run in bands** and let the pointer through between bands, otherwise it stands still for 0.15 s.
- **Known weakness:** a program that blocks interrupts for longer than a frame freezes one screen; greys show as stripes
  for that time. Nothing the driver can do.

## 2026-12-28: Point 4: keeping an own EmuTOS (open)

Proposed: a small patch series on the release 1.4, all behind one build switch, new code in files of its own.
EmuTOS is GPL v2; a published build needs its source published too. Offering it upstream stays possible later.

**Point 4 closed. Udo:** for now a play project of his own; if it works, sharing it would be great, later also with
EmuTOS. So: patch series on 1.4 behind one build switch, in EmuTOS's coding style from the start.

## 2026-12-28: Promoted to backlog

Reasons: Udo judged the greys good enough on the real SM124 and the scroll speed acceptable; the critical round left no
blocker. Priority Should Have: wanted, but a play project without a deadline. Udo's machine: 1040STE, 4 MB, SM124.

**Order of work:** 1. EmuTOS 1.4 builds here with the m68k-atari-mint compiler in a container. 2. High resolution with
2 planes, hidden screen, three visible ones, full merge. 3. Merge only changed areas; pointer. 4. Moving finished areas,
blitter. 5. Palette, scheme choice, plain mono. 6. Disk image and floppy.

**Disk image** (`poc/hdimage`, built with the official EmuTOS 1.4): starts in Hatari as an ACSI disk on a 4 MB STE;
GEM-View, Texel and Kandinsky start from it in mono, EmuTOS runs from AUTO. Not tried on a real SD card.

**Second pass under another stance:** recommended by the pipeline, not done yet.

## 2026-12-28: Started

Udo: start with the EmuTOS build and the grey mode. Criteria kept as agreed; second pass skipped. On Udo's STE the switchable
EmuTOS 1.4 ROM started `AUTO\EMUTOS.PRG` from `greyhd.img` on the first try, so HDDRIVER is not needed.

## 2026-12-28: First grey EmuTOS runs in Hatari

- EmuTOS 1.4 builds in our container; compared with the official file only the build date differs. With our switch
  off the changed source gives the same bytes as unchanged 1.4.
- Grey mode: hidden 2-plane screen, three visible screens, scheme 2. Not the planned "every change rebuilds the
  whole screen": only the changed area is rebuilt after each VDI or Line-A call, because it was little more work.
- Every recorded frame equals the hidden screen pixel by pixel: desktop, mouse, menu, window, console with
  scrolling, Texel with a sheet, Kandinsky with FARBTEST.GEM, 1stGuide with a 4-grey XIMG (STE); window (plain ST).
- GEM-View shows four greys with white staying white, but about one frame in 180 lacks the mouse pointer. GEM-View
  hides and shows it several times a second (also under official EmuTOS, where no such frame was recorded); ours
  takes longer in between. To improve with the speed work.
- User suggested 1stGuide/1stView with a colour XIMG instead of GEM-View. 1stGuide (1995, shareware, from Delta
  Labs disk 49) works and is on the disk image with `GREY4.IMG`. Whether it replaces GEM-View in the acceptance
  criteria is the user's decision.
- Physbase returns the hidden screen; Setscreen with a new physical address is ignored. Palette changes are stored
  but do not change the greys yet: pen 2 is dark grey, pen 3 light grey.
- Not done: speed measurement, palette mapping, schemes 6 and 7, plain mono at start-up, redraw key, real STE.

## 2026-12-28: First test on the real STE

- User, after playing with the grey image on the 1040STE with SM124: "perfectly fine speed wise". This is the
  version that rebuilds only the changed area with the processor, scheme 2. No figures were measured.
- No word yet on flicker in daily use.
- 1stGuide is now an accessory on the image (`greyhd-grey2.img`), at the user's request.
- Proposed, not decided: skip the extra speed work (blitter, moving finished areas) and go on with palette
  mapping, start-up choice (schemes 2, 6, 7, plain mono) and the redraw key.

## 2026-12-28: Three easy speed gains, measured

User: flicker on the real screen is "quite tolerable"; asked for the easy gains with a speed test.
`poc/speed/GREYSPD.PRG` (on the image in `GREYTEST`) repeats typical GEM drawing. Per second, Hatari, STE 8 MHz:

| Test | mono | grey before | grey now |
|---|---|---|---|
| Text line, 60 characters | 94.2 | 42.4 | 42.2 |
| Outline of a big window | 138.7 | 7.3 | 33.3 |
| Filled box 64x48 | 216.7 | 99.2 | 98.2 |
| Scroll whole width by one text line, plus text | 11.6 | 3.1 | 3.1 |
| Change mouse pointer | 226.7 | 147.4 | 163.1 |
| Dialog | 9.3 | 2.2 | 3.3 |
| Console, 60 characters | 22.1 | 7.5 | 9.8 |
| Console, scroll | 32.9 | 4.0 | 4.2 |

- Up to 8 changed areas are remembered instead of one box around all of them.
- A hidden pointer stays visible for up to 2 frames, so a short hide and show costs less. GEM-View's missing
  pointer is gone: 0 wrong in 572 frames.
- The console rebuilds a character and its cursor together, and scrolling no longer rebuilds one line twice.
- All picture checks pass again; switch off still gives EmuTOS 1.4 byte for byte. Image: `greyhd-grey3.img`.
- Scrolling misses acceptance criterion 4 (8 steps/s with scheme 2). User's word on the real STE: "perfectly
  fine speed wise". Open: change the criterion, or do the scrolling work.

## 2026-12-28: SysInfo and GEMBench on the image

- At the user's request `greyhd-grey4.img` also has SysInfo 3.20 (1996, shareware), GEMBench 4.03 (shareware)
  and GB6 (6.31, its successor by exxos). All start in grey mode; both benchmarks report 640x400 with 4 colours.
- GB6, all tests, Hatari STE 8 MHz, percent of its reference (STE, TOS 2.06, 640x200x4, blitter on):
  mono display 70, CPU 99; grey display 34, CPU 99. Weakest in grey: Blitting 12 (mono 32), GEM Window 25 (61),
  VDI Scroll 25 (63), GEM Dialog 26 (58). Cycling the screens costs no measurable CPU time.
- During GB6's RAM test the screens did not cycle regularly (probably interrupts off): expect a flicker there.

## 2026-12-28: Mega STE, control panels

- User now tests on a Mega STE. EmuTOS 1.4 has no 16 MHz/cache switch. `greyhd-grey5.img` has XControl, COPS 1.06
  and Atari's eight standard CPX modules (German, from Delta Labs 48 and Atari Inside 89) for doing it by hand.
- XControl's empty list was no EmuTOS fault: without `CONTROL.INF` it searches `C:\\`; the file now names `C:\CPX`.
- `GENERAL.CPX` offers 8 MHz, 16 MHz, 16 MHz with cache, and applies its stored value at start: as delivered
  16 MHz with cache. Register $ff8e21 checked in Hatari: bit 0 cache, bit 1 16 MHz.
- GREYSPD, Hatari Mega STE, 8 MHz -> 16 MHz with cache: text 42.2 -> 70.3, outline 33.3 -> 59.2, scroll 3.1 -> 4.8,
  dialog 3.3 -> 5.5, console scroll 4.2 -> 5.8 per second.
- Unknown: whether the earlier "perfectly fine speed wise" was said on the 1040STE or the Mega STE.

## 2026-12-28: Speed is good enough on the stock 1040STE

- User: "perfectly fine speed wise" was said on a stock 1040STE, with the version before the three speed gains.
  This answers the open point of the Mega STE section.
- Consequence for criterion 4: with the user's earlier "5 is fast enough - 3 is acceptable", the limit is now
  3 steps/s for a full-screen scroll with scheme 2 at 8 MHz (measured: 3.1 in Hatari). It replaces the 8 below.
  The limit for schemes 6 and 7 is to be set once they are built and seen on the STE.
- No further scrolling work (moving finished screen parts) for now.

## 2026-12-28: Start-up choice and ROM

- The EmuTOS start screen now offers 1 (plain mono), 2 (diagonal, default), 6 (64x64 table), 7 (zigzag). The choice
  is not stored. 16 KB more memory is reserved for the masks of 6 and 7 (now 176 KB); plain mono does not free it.
- `emutos/mktables.py` writes the patterns; the zigzag now repeats after 64 lines (GREY4 did not repeat).
- 256 KB ROM: `emutos/build.sh out/greyrom de 256 "DEF=-DCONF_WITH_GREY_SCREEN=1 -DALWAYS_SHOW_INITINFO=1
  -DCONF_WITH_NOVA=0"`. Only fits without Nova graphics card support; 1904 bytes free.
- Frame check in Hatari, 0 wrong: program with 1, 2, 6, 7 on STE; ROM on STE, Mega STE and ST; ROM with EMUTOS.PRG
  in AUTO (start screen appears twice). Not yet tried on real hardware. Switch off = still EmuTOS 1.4.
- GREYSPD per second, STE, blitter on (text / outline / box / scroll / dialog / console scroll):
  program scheme 2: 42.2 / 44.3 / 189.7 / 4.8 / 4.1 / 4.2; ROM scheme 2: 43.1 / 46.0 / 192.7 / 4.9 / 4.2 / 4.2;
  schemes 6 and 7: 40.7 / 36.0 / 169.1 / 4.3 / 3.7 / 3.8; plain mono: 93.3 / 232.3 / 559.7 / 35.3 / 11.9 / 32.1.
  Mega STE, 16 MHz + cache, scheme 2: program 70.3 / 70.8 / 262.0 / 7.2 / 6.3 / 5.8; ROM 72.4 / 77.7 / 292.3 / 7.4 / 7.0 / 5.9.
- Earlier figures in this file were without blitter: XControl on the image switches it on at start (checked by
  removing it: 3.1 scrolls again).

## 2026-12-28: Project name is EmuGrey

- The project started as GEVDI (Grey Emulator VDI). It is now a grey mode for EmuTOS, so the user chose EmuGrey.
  Web search and GitHub showed no other project of that name. Folder and build container are renamed.
- User: the version with start-up choice "boots w/o a problem" on real hardware (machine, and disk or ROM, not stated).

## 2026-12-28: Public, and release 0.1

- Repository public at github.com/udoschneider/emugrey, GPL version 2 or later. Release 0.1 (marked as pre-release):
  256 KB ROMs US, UK, German, plus the patched source. The German ROM is the one described above.
- Frame check in Hatari, 0 wrong: US on STE, Mega STE, ST; UK on STE, Mega STE, ST; German on STE; schemes 1, 2, 6, 7
  spread over them. The source package rebuilds the US ROM byte for byte. English ROMs not yet on real hardware.

## 2026-12-28: Pattern 2 chosen on the real monitor

- User, on the SM124: "2 looks best IMHO". 2 stays the default; 6 and 7 stay selectable.
- The version with start-up choice was booted on the 1040STE. Whether from the ROM image or from disk is not stated,
  so the ROM counts as untested on real hardware.

## 2026-12-28: Release 0.1.1 with the AUTO program

- Adds `EMUTOS.PRG` for US, UK and German to the ROMs; no change in the source. The German one is the program on
  `greyhd-grey6.img`. Instructions for floppy, hard disk and removal in the README and in the packages.
- Frame check in Hatari, 0 wrong: US on ST (4 MB and 1 MB) and Mega STE, UK on STE and ST, and all three from a
  720 KB floppy (US with 1 MB). Started from EmuTOS there, not from Atari's TOS.

## 2026-12-28: GEM-View depends on the date

- With our ROM on an STE, GEM-View 3.18 calls TEST.GIF "unknown"; with the AUTO program (started from the official ROM)
  it opens it. Not caused by the grey mode: an unchanged EmuTOS 1.4 built today does the same, and differs from the
  official UK ROM only in 6 bytes, the build date. EmuTOS sets a clock without a valid time to its build date, so
  the STE starts in June 2025 with the official ROM and in December 2026 with ours.
- Not known: from which date on, and whether this is the limit of the unregistered trial or a fault. Expected, not
  tested: the same on any machine whose clock is set to today.
- Workaround to try: set an earlier date before starting GEM-View.

## 2026-12-28: Criteria revision

Agreed by the user:

- **Speed:** 3 steps/s instead of 8 (scheme 2) and 5 (6 and 7). The user accepts 3 and found the speed fine on the
  1040STE. The blitter is now part of the condition: without it, 6 and 7 reach 2.9.
- **1stGuide instead of GEM-View:** GEM-View depends on the machine's date.

Also overtaken by events: a ROM version and a machine with 1 MB are listed as out of scope, but both exist now and were
tested in Hatari.

## 2026-12-28: All criteria checked

Hatari, released version 0.1.1, unless stated. "0 wrong" is the frame check against the hidden screen.

| Criterion | Result | Evidence |
| --- | --- | --- |
| Starts without a ROM change, four-grey desktop | met, floppy open on the real machine | boot floppy and AUTO: 0 wrong. The user booted it on the 1040STE; a start from floppy there is not confirmed |
| Plain mono at start-up; disk image with the programs | met | 0 wrong in mono; `greyhd-grey6.img` |
| 1stGuide shows four greys, white stays white | met | GREY4.IMG with 2, 6 and 7: 0 wrong |
| Texel opens, edits, scrolls | met | BALMER.TXL edited and recalculated (2, 6), HAUSHALT.TXL scrolled (2, 6, 7): 0 wrong |
| Kandinsky opens and edits | met | FARBTEST.GEM opened (2, 7), all objects selected and deleted (2): 0 wrong |
| Schemes 2, 6, 7 at start-up, 2 is the default | met | user prefers 2 on the SM124 |
| Speed at least 3 steps/s | met | blitter on: 4.8 (2), 4.3 (6 and 7); off: 3.1 (2), 2.9 (6 and 7) |
| Every frame matches after drawing | met for all runs in this table | `emutos/test/run.sh` |
| Switch off gives EmuTOS 1.4 | met | rebuilt today, byte-identical to an unchanged build |

A false alarm on the way: schemes 6 and 7 seemed wrong after scrolling Texel. The test disk held an older EmuGrey that has
no start choice, so scheme 2 was running. Before trusting a run, compare the `EMUTOS.PRG` on the disk with the build.

## 2026-12-28: Last criterion verified, scope revision

- **Floppy start on the real machine: verified.** The user started `emugrey-0.1.1-auto-de.st` (720 KB floppy image with
  the released German `EMUTOS.PRG` in AUTO) on the 1040STE from **Atari's TOS 1.62 German**: "works". That is also the
  first confirmed start from Atari's TOS. All acceptance criteria are now verified.
- **Out of scope, revised:** the ROM version is removed from the list because the user asked for it and it is released;
  machines with 1 MB because the AUTO version was tested with 1 MB in Hatari. The other exclusions were kept.
- Still untested on real hardware: the ROM images, the English versions, an ordinary ST.

## 2026-12-28: Implementation notes and close-out

- Intervention: minor. The user made all design choices, reported a flickering pointer in GEM-View (fixed) and stopped an
  automatic 16 MHz switch in favour of a manual one.
- Tests that stay: `emutos/test/run.sh` and `check.py` (frame check), GREYSPD (speed).
- Spawned out: thoughts `20261228_grey_program_colours.md` and `20261228_redraw_key.md`; two lessons under "Testing in
  Hatari" in `project/lessons.md`.

## Acceptance criteria

- **Starts without a ROM change** on the 1040STE with the SM124, from floppy and from AUTO, and shows a 640x400 desktop
  in four greys. Plain mono can be chosen at start-up. Disk image for Hatari and SD card holds the test programs with our EmuTOS in AUTO.
- **Programs run unmodified:**
  - 1stGuide shows a picture in four different greys, and white stays white.
  - Texel opens, edits and scrolls a sheet.
  - Kandinsky opens and edits a drawing.
- **Schemes 2, 6 and 7** can be chosen at start-up; 2 is the default.
- **Speed:** a full-screen scroll by one text row through the VDI reaches at least 3 steps/s with schemes 2, 6
  and 7 (8 MHz STE with the blitter on, as XControl on the disk image sets it).
- **Correct and contained:** in an automatic Hatari test every displayed frame matches the hidden screen once drawing has
  finished. With the build switch off, the result is identical to EmuTOS 1.4.

## Out of scope

- NVDI, ImgView, Vision; programs that draw without the VDI
- Colour monitors, TT and Falcon
- Atari Works, until a copy is available and has been tried with four colours

## References

- ST-Log 30 and 31 (1989), "Monochrome-Gray": screens flipped at VBL, three planes for four levels.
- The Oxyd recollection that started this is unconfirmed; no source found.
- Vault: `wiki/Atari GEM Graphics and Imaging.md`, `wiki/EmuTOS.md`.
- https://github.com/udoschneider/stlx: Hatari test scripts and toolchain.
