# EmuTOS 1.4: facts that mattered

Behaviour of EmuTOS that is easy to get wrong, plus building, ROM size and releases.
Commands to build are in `emutos/README.md`.

## Build

- Compiler: Vincent Rivière's m68k-atari-mint GCC 4.6.4, in the container `emugrey-emutos`. stlx's GCC 16.2 crashes on EmuTOS.
- An unchanged build equals the official file except for 6 bytes, the build date. So `cmp` against an own build from the
  same day is the test for "switch off changes nothing".
- The 256 KB ROM is compiled for size (`-Os`), the program is not. In practice the ROM is still slightly faster.

## Room in the 256 KB ROM

- With the grey mode the German ROM is 840 bytes too big. `CONF_WITH_NOVA=0` (Nova graphics cards) saves about 2.7 KB.
- Free after that: 1,636 bytes in German, 2,720 in US and UK (244 went to the `EGry` cookie, 24 to a `vq_color` fix). More features may need another cut.
- Leaving out BIOS extensions saves only 44 bytes.
- `ALWAYS_SHOW_INITINFO=1` shows the start screen after a reset too. The program version does so by default.

## Starting from AUTO

- A file whose name starts with `EMUTOS` is skipped when the RAM version runs the AUTO folder again. Any other name would
  start it in a loop.
- It must be the first file in the folder, or the programs before it run twice. TOS uses directory order, not names.
- It brings its own hard disk driver. An image without a driver therefore works from an EmuTOS ROM, not from Atari's TOS.
- When EmuTOS is in ROM and in AUTO, the start screen appears twice.
- To install HDDRIVER, EmuTOS must be out of the way: `PARK_EMUTOS=1` in `poc/hdimage/build.sh`.
- With a hard disk connected it goes on from C:, also when it was itself started from floppy: accessories and the desktop file
  of the floppy are ignored. Pressing A on the start screen prevents that; C: stays usable.
- Less memory than from ROM: about 640 KB instead of 948 KB free on 1 MB (unchanged 1.4, before the grey screens).

## Clock

Without a valid time EmuTOS sets the clock to its **build date**. An STE has no battery clock, so programs see that date.
See `project/lessons.md` § "A ROM built today starts the STE's clock today".

## Missing in EmuTOS

- No switch for 16 MHz or cache on a Mega STE. The desktop's "Cache" entry is for a 68020 or better; "Blitter" works.
- Atari's TOS was not available for tests. The user started our program from TOS 1.62 German on the 1040STE: works.

## Release

1. Build `out/{rom,prg}-{us,uk,de}`, run the checks, compare the switch-off build.
2. `emutos/release.sh <version>` packs the ROMs, the programs and the patched source. It stops if the patch file is not
   up to date, and its list of changes in the source package carries a fixed date: update it.
   It also takes the test floppies from `testdisk/out/`, built from the same programs, and our own sources from HEAD: commit first.
3. Unpack the source package and build one ROM from it: it must be identical.
4. `gh release create`, then download everything again and check `SHA256SUMS.txt`.

- **GPL:** whoever passes on a ROM or program must offer the matching source. That is why the source package is there.
- **Never publish** `poc/hdimage/files/` or the disk images: they contain other people's programs.
- An ordinary ST has only 192 KB of ROM at $fc0000. The 256 KB image starts at $e00000: STE and Mega STE, or a ROM board.
- `gh` on this computer does not know `--accept-visibility-change-consequences`.
