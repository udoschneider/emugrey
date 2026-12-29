# EmuGrey test disk: which pattern looks best?

EmuGrey shows four greys on the black-and-white SM124 by making pixels flicker. There are several patterns for which pixel flickers
when, and only a real monitor shows how they look. This floppy lets you switch between five of them, A to E, while your
programs run.

> **Flicker warning:** the pixels flicker about 24 times a second. If you are sensitive to flickering light, do not use this.

![The viewer with both test pictures and the accessory below](../docs/images/testdisk.png)

*What the eye should see. Left: four greys. Right: the same picture in black and white only, with greys imitated by dots. Below:
the accessory with the five patterns.*

The monitor really shows these three pictures in turn, 71 pictures a second:

| Screen 1 | Screen 2 | Screen 3 |
| --- | --- | --- |
| ![Screen 1](../docs/images/testdisk-screen1.png) | ![Screen 2](../docs/images/testdisk-screen2.png) | ![Screen 3](../docs/images/testdisk-screen3.png) |

*Click a picture for its full size; scaled down, the fine patterns look wrong. Recorded in the Hatari emulator, with C chosen. The first
picture is the average light of these three; the glow and flicker of a real monitor are missing.*

## Download

| Keyboard | Floppy image, 720 KB |
| --- | --- |
| German | [emugrey-0.2-testdisk-de.st](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-de.st) |
| UK | [emugrey-0.2-testdisk-uk.st](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-uk.st) |
| US | [emugrey-0.2-testdisk-us.st](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-us.st) |

The source is on the [release page](https://github.com/udoschneider/emugrey/releases/tag/v0.2). What to look for and what to tell us is
in `README.TXT` on the disk; please answer
[with this form](https://github.com/udoschneider/emugrey/issues/new?template=pattern-test.yml).

## What you need

- An ST, STE or Mega STE with at least 1 MB, a double-sided drive, and a **real monochrome monitor**. An emulator shows whether the disk works, but not how the
  patterns look.
- The disk image for your keyboard, written to a 720 KB floppy or used in a floppy emulator.

| On the disk | |
| --- | --- |
| `AUTO\EMUTOS.PRG` | EmuTOS 1.4 with EmuGrey; starts by itself |
| `EMUGREY.ACC` | the accessory with the buttons A to E |
| `GREYVIEW.PRG`, `GREY4.IMG`, `GREY2.IMG` | the viewer and its two pictures |
| `README.TXT`, `LIESMICH.TXT` | short instructions in English and German |

Starting from the disk changes nothing in your machine. To get your normal system back, take the disk out and reset.

## Starting

### Without a hard disk

Leave the disk in drive A and reset. Do not press a key at the EmuGrey start screen.

### With a hard disk

**Press A at the EmuGrey start screen.** Shift, held down, pauses that screen.

EmuTOS prefers the hard disk, even when it was itself started from a floppy. Without the A it goes on from C:. You still get the grey
desktop, but **EmuGrey is missing in the first menu**, because the accessory is on the floppy. With A, drive C: is there as well,
so you can start your own programs.

**If the EmuGrey start screen does not appear at all**, your hard disk has started first with its own driver. Then:

1. Open drive A on the desktop, then the folder `AUTO`.
2. Start `EMUTOS.PRG`.
3. Press A at the start screen.

### Copied to the hard disk

- **Only the accessory:** copy `EMUGREY.ACC` to the top folder of C:. You still start from the floppy, but need not press A.
- **Everything:** also copy `EMUTOS.PRG` to `C:\AUTO`. It must be the **first file** in that folder, and its name must begin with `EMUTOS`.
  TOS uses the order in which files were copied: move the others out, copy `EMUTOS.PRG`, copy the others back.
- The viewer runs from any folder, if its two pictures are in the same one.

To remove it, delete the files again.

### Good to know with a hard disk

- EmuTOS uses its own hard disk driver; yours is not active while EmuGrey runs.
- With A, the AUTO programs and accessories of C: are not started, only those of the floppy.

## Comparing

1. Start `GREYVIEW.PRG`.
2. Choose **EmuGrey** in the first menu and click A to E. The active pattern is inverted.
3. Then the part that matters most: do the same in your own programs, with your own pictures.

- C is marked at the start because one of them has to be. It is not a recommendation.
- If a window covers the accessory, choose EmuGrey in the menu again.
- While the accessory is on top it gets the keyboard. Click your program's window to type there.
- Greys in your own programs need programs that draw through GEM and ask it for the number of colours.

## Does something look broken in a program?

Look at the same picture in three systems. That shows where the fault comes from:

| Grey | Black and white: press 1 at the start screen (with a hard disk: 1, then A) | Your normal system, without the disk | Fault of |
| --- | --- | --- | --- |
| broken | fine | fine | EmuGrey |
| broken | broken | fine | EmuTOS |
| broken | broken | broken | the program |

## If something goes wrong

| What you see | Reason and help |
| --- | --- |
| Grey desktop, no EmuGrey in the first menu | Started from C:. Reset and press A |
| Your normal desktop, no start screen | The hard disk started first. See above |
| "EmuGrey is in black and white" | 1 was pressed at the start screen. Restart |
| "GREY4.IMG and GREY2.IMG must be in the same folder" | Copy them next to `GREYVIEW.PRG` |
| Garbage in a program | It writes to the screen itself. It does not work with EmuGrey |

## What has been tested

- **Real machines:** started from floppy on a 1040STE (TOS 1.62) and a 1040ST (TOS 1.04), with an earlier build of
  the German disk. The disks of release 0.2 have only run in Hatari so far.
- **Hatari:** ST with 1 MB and STE; all five patterns compared with the expected picture, pixel by pixel; with a hard disk, with and
  without A; `EMUTOS.PRG` started by hand. An unmodified EmuTOS stood in for Atari's TOS.
- **Not tested:** a real hard disk that starts first with its own driver.

## Building it

In the project folder:

```sh
podman run --rm --userns=keep-id -v "$PWD":/w -w /w/testdisk emugrey-emutos m68k-atari-mint-gcc -O2 -Wall -s greyview.c -o GREYVIEW.PRG -lgem
testdisk/build.sh testdisk/out/emugrey-test-de.st <emutosde.prg>
```

[emutos/README.md](../emutos/README.md) tells how to build `emutosde.prg`. `build.sh` converts the two text files to Atari characters
and line ends. Only our own files and EmuTOS are on the disk, all under the [GNU GPL](../LICENSE), version 2 or later.

The pictures on this page: `docs/mkimages.py <folder with viewer.raw> docs/images testdisk`, recorded with `KEEP_RAW=1`.
