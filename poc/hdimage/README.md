# Hard disk image with the test programs

`out/greyhd.img`: 15 MB, Atari partition table, one GEM partition (C:). `build.sh` makes it from `files/` and reads
every file back to compare. `files/` and `out/` are not in git: the programs belong to their authors.

| Folder | Content |
| --- | --- |
| AUTO | `EMUTOS.PRG` (official EmuTOS 1.4, German), `WDIALOG.PRG` (Texel needs it) |
| GEMVIEW | GEM-View 3.18, unregistered trial |
| TEXEL | Texel 2.30, English, two sheets |
| KANDINSK | Kandinsky 2.51, English, unregistered, with fonts and drawings |
| GREYTEST | GREY4, SCROLL4 |
| PICTURES | `TEST.GIF`, 256 greys |
| 1STGUIDE, `1STGUIDE.ACC` | 1stGuide as desk accessory, and the test pictures `GREY4.IMG` (four greys) and `GREY2.IMG` (the same in black and white), made by `mkximg.py` |
| CPX, `XCONTROL.ACC`, `COPS.ACC`, `CONTROL.INF` | control panels with Atari's standard modules; they switch the blitter and 16 MHz |
| SYSINFO, GEMBENCH, GB6 | system information and speed tests |
| MEGASTE | switch a Mega STE to 16 or 8 MHz |
| OTHER | EmuTOS with English keyboard, EmuTOS licence |

Hatari: `hatari --machine ste --memsize 4 --monitor mono --tos <rom> --acsi 0=out/greyhd.img`

**SD card:** writing the image to a card erases the card. Or copy the content of `files/` to an existing Atari partition;
put `EMUTOS.PRG` first into AUTO. The image has no hard disk driver, so Atari's TOS cannot start from it. Either install
your driver, or start EmuTOS from floppy: it reads the disk without a driver.

To use another EmuTOS, replace `files/AUTO/EMUTOS.PRG` (the name must start with EMUTOS) and run `build.sh`.

## Installing HDDRIVER

`PARK_EMUTOS=1 ./build.sh "$PWD/out/greyhd-install.img"` makes an image where EmuTOS is called `EMUTOS.PRX` and does not
start. With `EMUTOS.PRG` in AUTO, EmuTOS starts as soon as HDDRIVER from floppy has opened C:, and replaces it.
Install the driver from Atari's TOS, then rename the file to `EMUTOS.PRG`.
