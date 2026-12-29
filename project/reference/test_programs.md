# Test programs, control panels and machines

What is on the disk image, where it came from, how it behaves with four greys, and the Atari facts around it.
The programs are in `poc/hdimage/files/`, which is **not in git**: keep a backup.

## Real machines

| Machine | Used for |
| --- | --- |
| 1040STE, 4 MB, SM124; TOS 1.62 German and a switchable EmuTOS 1.4 ROM | pattern choice, speed verdict, start from AUTO and floppy |
| 1040ST, TOS 1.04 | test floppy (`testdisk/`) starts and works |
| Mega STE | a disk image, control panels |

Not tried on real hardware: our ROM images, the English versions.

## Known faults that are not ours

- **Kandinsky, `BILDER\747.GEM`: fills stick out of the curved outlines**, e.g. at the belly of the plane. The same in TOS 1.04 and in
  unmodified EmuTOS 1.4, so not a fault of either. The file has Bezier flags for the fills. Kandinsky draws the outlines itself (110
  points), but calls a plain `v_fillarea` with the 25 raw points, control points included. It looks for the `NVDI` cookie, so with NVDI it
  probably fills curves (the user's idea; not tested, we have no NVDI here).
- **EmuTOS 1.4 in mono: outlines missing in the same picture.** TOS 1.04 draws them. `vq_color(1, requested)` returns white (1000) instead of
  black (0), so Kandinsky takes pen 0 for black lines. Cause: `init_colors()` passes `REQ_COL[i]` to `set_color()`, and
  `adjust_mono_values()` overwrites it. With a local copy of the three values in `set_color()`, the answers and the
  outlines are as in TOS 1.04. Grey mode was not affected. Fixed in our patch, so our mode 1 is right;
  report for the EmuTOS team: `emutos/upstream/mono-vq_color/`, sent as https://github.com/emutos/emutos/issues/86.
  Fixed there on 2026-12-29 (https://github.com/emutos/emutos/commit/e970bd4b847c272124e5b1cab719b0de650b5b5e), after EmuTOS 1.4; our patch is still needed for 1.4.
- The short dashes in the picture are Kandinsky's Bezier tangents (View menu), not a fault.
- To open it: `^23 :747.GEM 28 @3 ^24 :747.GEM 28 @6 ar38 au10 D,d7` after the start of Kandinsky; the first dialog only asks for a template.

## Programs

`DL` = `https://downloads.atari-home.de/Public_Domain/`, disk images; read them with mtools.

| Program | Source | In grey mode |
| --- | --- | --- |
| Texel 2.30 | https://68k.computer/atari-st/software/Texel_230_03_en.zip | works; does not change colours. Needs `WDIALOG.PRG` in AUTO |
| WDIALOG.PRG, sheets BALMER and HAUSHALT | `texel22d.zip`, same folder | - |
| Kandinsky 2.51 English | DL Floppyshop Art 3873; its boot sector needs repair | works; does not change colours |
| BGIFONTS for Kandinsky | DL Delta Labs 040 | - |
| 1stGuide | DL Delta Labs 049 | works as program and accessory; best for four-grey pictures |
| GEM-View 3.18, unregistered | https://www.fiebelkorn.net/ (`GVW_V318.PAX`) | works, but see below |
| COPS 1.06 | DL Atari Inside 089, `COPS106D.TOS` (self-extracting) | works |
| XControl and 8 standard CPX, German | DL Delta Labs 048 | works |
| SysInfo 3.20 | https://www.st-computer.org/publicdomain/stcpd916.zip | works |
| GEMBench 4.03 | DL Delta Labs 165 | starts |
| GB6 6.31 | https://www.exxoshost.co.uk/atari/last/GB6/ | works; the greys flicker irregularly in its RAM test |

Dropped or not found: **Vision** warns about 4 colours and shows its own picture garbled, also in ST medium. **ImgView** needs
NVDI 5.03. **Atari Works** is commercial and was not tried.
The umich archive blocks automated downloads.

### GEM-View

- Reduces a 256-grey GIF to 4 greys and sets the palette itself: brightness 12, 3, 7, 0 of 15 for registers 0 to 3. That is the
  same order as our defaults, so the picture looks right although we ignore the palette.
- Loading TEST.GIF (320x240) takes about 1:27 in grey, 17 s in mono (its own timer, 8 MHz).
- **Depends on the date:** it calls the GIF "unknown" with December 2026 and opens it with June 2025, also in unchanged EmuTOS.
  From which date, and why, is not known.

## Control panels

- **XControl shows an empty list** when it has no `CONTROL.INF`: it then looks for modules in `C:\`. The image has a
  `CONTROL.INF` that names `C:\CPX`. It is a text file of four lines: path, 1, 10, 1. COPS finds `C:\CPX` by itself.
- **GENERAL.CPX ("Allgemein")** has the blitter switch and, only on a Mega STE, "Systemtakt": 8 MHz, 16 MHz, 16 MHz with cache.
  Its stored setting is applied at boot: blitter on, 16 MHz with cache.
- `MODEM.CPX` is reported in a forum to crash on a Mega STE with TOS 2.06. It loaded in Hatari with EmuTOS. To disable it, rename
  it to `.CPZ`.
- The user wants to switch the Mega STE's speed by hand, not automatically. `poc/megaste/` has small programs for it.

## Mega STE speed register

`$ffff8e21`, byte: bit 0 = cache, bit 1 = 16 MHz. So 0 = 8 MHz, 2 = 16 MHz, 3 = 16 MHz with cache. `poc/megaste/mste16.c`
clears the cache bit before changing the speed. Source: Hatari's code; checked in Hatari, not on the real machine.

## SD card and hard disk

- `greyhd.img` has an Atari partition table with one GEM partition and **no hard disk driver**. The user's EmuTOS ROM started
  from it at the first try; Atari's TOS cannot.
- Writing the image erases the card.
