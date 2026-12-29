# EmuGrey

**Four greys on Atari's black-and-white SM124 monitor, for ordinary GEM programs, without changing them.**

EmuGrey is an unofficial version of [EmuTOS](https://emutos.sourceforge.io/) 1.4 for the Atari ST, STE and Mega STE.
In high resolution (640x400) it gives programs a screen with four colours: white, light grey, dark grey and black.
It is a hobby project and not connected to the EmuTOS team, so please report problems here, not to them.

![The EmuTOS desktop with a grey test picture in 1stGuide, as the eye sees it](docs/images/merged.png)

*The desktop with a test picture in 1stGuide, as the eye merges it. Recorded in the Hatari emulator.*

> **Flicker warning:** the greys are made by flickering pixels, about 24 times a second. If you are sensitive to
> flickering light, do not use this.

## How it works

The SM124 can only show black and white pixels, but it does so 71 times a second. EmuGrey keeps three screens and shows
them in turn, one per picture. A pixel that is black in one of the three looks light grey; black in two of them looks
dark grey.

| Screen 1 | Screen 2 | Screen 3 |
| --- | --- | --- |
| ![Screen 1](docs/images/screen1.png) | ![Screen 2](docs/images/screen2.png) | ![Screen 3](docs/images/screen3.png) |

If all grey pixels were black at the same moment, whole areas would flicker badly. So neighbouring pixels take turns.
Here is the border between light and dark grey, enlarged: the three screens, and on the right what they add up to.

![The three screens and their sum, enlarged](docs/images/zoom.png)

Programs do not notice any of this. They draw into a hidden screen with two bit planes, the same format as the ST's
medium resolution but 400 lines high. After each drawing call, EmuGrey updates the changed part of the three visible
screens.

For comparison, the same program in normal black and white has to imitate greys with dots:

![The same desktop in plain mono](docs/images/mono.png)

*The merged pictures are the average light of three recorded screens. A real monitor's glow and flicker are missing, of
course.*

## Choosing the mode

The EmuTOS start screen has an extra line. Press a number while it is showing; hold Shift to pause it.

![Start screen with the choice Mono 1, 4 Grey 2, 6, 7](docs/images/start.png)

| Key | Mode |
| --- | --- |
| 1 | Plain black and white, like normal EmuTOS |
| 2 | Four greys, diagonal pattern (default, and the fastest) |
| 6 | Four greys, irregular 64x64 pattern |
| 7 | Four greys, zigzag pattern |

The three patterns decide which pixels take turns. This is light grey on one of the three screens with 2, 6 and 7:

![Patterns 2, 6 and 7, enlarged](docs/images/patterns.png)

The choice is not saved. On a real SM124, 2 looked best to the author. The numbers come from the first [pattern test](poc/grey4/), which compared seven of them on a
real SM124.

## What you need

- An Atari ST, STE or Mega STE with a monochrome monitor, or [Hatari](https://www.hatari-emu.org/).
- At least 1 MB of memory. The screens take 176 KB instead of 32 KB, and the AUTO version also needs about 300 KB for
  EmuTOS itself. Most tests ran with 4 MB; the desktop and 1stGuide also with 1 MB.
- To build it: Linux, Podman, Git and Python 3.

## Download

From the [releases page](https://github.com/udoschneider/emugrey/releases), in English (US or UK keyboard) and German:

| Package | For | What it is |
| --- | --- | --- |
| `auto` | ST, STE, Mega STE | `EMUTOS.PRG` for the AUTO folder. The easiest way: nothing is changed in the machine |
| `rom` | STE, Mega STE, Hatari | 256 KB ROM image. Starts once instead of twice and leaves more memory free |
| `testdisk` | ST, STE, Mega STE | 720 KB floppy image, ready to start, with an [accessory](accessory/) that switches between five patterns |

An ordinary ST has only 192 KB of ROM, so it would need a ROM board. Take `auto` there.

**Which pattern looks best on your monitor?** The [test disk](testdisk/) is for finding that out, and answers are welcome.
Download it for your keyboard: [German](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-de.st), [UK](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-uk.st), [US](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-us.st).

## Building

```sh
cd emutos
podman build -t emugrey-emutos -f Containerfile .
git clone -b VERSION_1_4 https://github.com/emutos/emutos src
git -C src apply ../patches/0001-grey-screen.patch
```

Then build the version you want:

```sh
# program for the AUTO folder: out/grey/emutosde.prg
./build.sh out/grey de prg DEF=-DCONF_WITH_GREY_SCREEN=1

# boot floppy: out/greyflop/emutosde.st
./build.sh out/greyflop de flop DEF=-DCONF_WITH_GREY_SCREEN=1

# 256 KB ROM: out/greyrom/etos256de.img
./build.sh out/greyrom de 256 "DEF=-DCONF_WITH_GREY_SCREEN=1 -DALWAYS_SHOW_INITINFO=1 -DCONF_WITH_NOVA=0"
```

`de` is the country (language and keyboard); `us` and `uk` are tested too. `fr` and the others from EmuTOS
should also work, but are untested. The ROM leaves out support for Nova graphics cards, because it would not fit otherwise.

## Starting it

### From floppy

This is the safest first try. Make a folder `AUTO` on an empty, formatted double-sided disk, copy `EMUTOS.PRG` into it,
and reset the machine with the disk in drive A.

### From the hard disk

Copy `EMUTOS.PRG` into the `AUTO` folder of drive C and reset the machine. Two things matter:

- **It must be the first file in the folder.** TOS starts the files in the order in which they were copied, not by name.
  So move the others out, copy `EMUTOS.PRG`, then copy the others back. Programs before it would start twice.
- **The name must begin with `EMUTOS`.** That is how EmuTOS knows that it must not start itself again.

Your machine starts as usual, then EmuTOS takes over and runs the other AUTO programs and the desk accessories itself.
It uses its own hard disk driver; yours is not active then.

**To remove it**, delete the file or rename it to `EMUTOS.PRX`. If the machine does not start properly, start it from a
floppy without the hard disk, or hold the key that makes your hard disk driver skip the AUTO folder.

### As ROM

Use the `.img` file in an emulator or a switchable ROM. The STE has two ROM chips: `-even.bin` is for the one that holds
the upper data bits (HI), `-odd.bin` for the other (LO). Try the image in an emulator before you burn chips.

### In Hatari

```sh
hatari --machine ste --memsize 4 --monitor mono --vsync on --tos emugrey-us.img
```

Without `--vsync on` the greys flicker irregularly.

## Programs

These ran in Hatari, and every recorded picture matched the hidden screen:

- **EmuTOS desktop**, with windows, menus, dialogs and the text console
- **1stGuide** and **GEM-View** (pictures)
  - GEM-View 3.18 (unregistered) did not recognise a GIF file when the machine's date was December 2026, but did with
    June 2025. Unchanged EmuTOS behaves the same.
- **Texel** (spreadsheet) and **Kandinsky** (drawing)
- **SysInfo** and **GEM Bench 6**
- **XControl** and **COPS** (control panels)

Programs that ask GEM how many colours there are and draw through GEM should work. A program that writes straight into
screen memory and expects a black-and-white screen will show garbage: restart and press 1.

## Speed

Drawing takes longer than in black and white, because every change is made four times. Steps per second,
measured in Hatari with [GREYSPD](poc/speed/) and the blitter on:

| Test | STE, plain mono | STE, four greys | Mega STE 16 MHz, four greys |
| --- | ---: | ---: | ---: |
| Line of text | 93.3 | 42.2 | 70.3 |
| Outline of a big window | 232.3 | 44.3 | 70.8 |
| Filled box, 64x48 | 559.7 | 189.7 | 262.0 |
| Scroll the screen by one text line | 35.3 | 4.8 | 7.2 |
| Dialog | 11.9 | 4.1 | 6.3 |

Patterns 6 and 7 are about 10 to 20 % slower than 2. Without the blitter, scrolling on the STE drops to 3.1. The ROM is a
little faster than the program.

Scrolling is the weak point. On a stock 1040STE it still felt fine when trying it out.

## Status

It works, and it starts on a real 1040STE with TOS 1.62, from floppy. Still missing:

- **Program colours:** the four greys are fixed. A program that changes its colours sees no effect yet.
- **Redraw key:** nothing yet repairs the picture after a program has written past GEM.

## What is where

| Folder | Content |
| --- | --- |
| [emutos/](emutos/) | The patch for EmuTOS 1.4, the build scripts and the picture test |
| [emutos/upstream/](emutos/upstream/) | Faults found in EmuTOS itself, with reports for its authors |
| [accessory/](accessory/) | `EMUGREY.ACC`: switch the pattern while programs run |
| [testdisk/](testdisk/) | A floppy for comparing five patterns on a real SM124, with instructions |
| [poc/grey4/](poc/grey4/) | First test: which patterns look good on a real SM124? |
| [poc/scroll4/](poc/scroll4/) | Second test: how fast can four greys scroll? |
| [poc/speed/](poc/speed/) | GREYSPD, the speed test |
| [poc/megaste/](poc/megaste/) | Small programs that switch the Mega STE to 16 or 8 MHz |
| [poc/hdimage/](poc/hdimage/) | Script for a hard disk image. The programs on it are not included, they belong to their authors |
| [docs/](docs/) | The pictures on this page and the script that makes them |
| [project/](project/workflow/completed/20261228_grey_vdi_driver.md) | Design notes, decisions and all measurements |

With the build switch `CONF_WITH_GREY_SCREEN` off, the patched source gives exactly the same program as EmuTOS 1.4.
The [picture test](emutos/test/run.sh) starts an image in Hatari, records the shown screens and compares each with the
hidden one, pixel by pixel.

## Licence and thanks

EmuGrey is free software under the [GNU General Public License](LICENSE), version 2 or, at your option, any later
version. There is no warranty. EmuTOS, which it is based on, has the same licence.

If you pass on a program or ROM built from this, you must also offer the matching source: this repository and the
EmuTOS 1.4 source.

Exception: the workflow files (`bin/`, `.claude/`, `project/workflow/README.md`) come from
[workflow-pipeline](https://github.com/udoschneider/workflow-pipeline), Copyright (c) 2026 Udo Schneider, under its MIT licence.

Thanks to the EmuTOS team, to Vincent Rivière for the cross compiler, and to the authors of Hatari.
