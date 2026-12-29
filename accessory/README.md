# EMUGREY.ACC: switch the pattern while other programs run

A desk accessory for EmuGrey: a small window with five buttons, A to E. A click changes the pattern of the greys at once; the
active one is inverted. Needs an EmuTOS with the `EGry` cookie (newer than release 0.1.1). Messages are in English or German, after
the language of EmuTOS.

Copy `EMUGREY.ACC` to the top folder of the boot drive and restart; it is then in the first menu.

**Started from floppy with a hard disk connected**, EmuTOS goes on from C: and does not see the accessory on the floppy. Press **A** on
the start screen, or copy `EMUGREY.ACC` to C: as well.

Renamed to `EMUGREY.PRG` it runs as a program. If a large window covers it, choose it in the menu again.

The letters give no hint, because others shall judge the patterns. **If you want to take part, stop reading here.**

| Button | Pattern |
| --- | --- |
| A | 7, zigzag |
| B | 3 of the first test, irregular 16x16 tile |
| C | 2, diagonal, the default |
| D | 5 of the first test, random 16x16 |
| E | 6, irregular 64x64 |

Build, in the project folder:

    podman run --rm --userns=keep-id -v "$PWD":/w -w /w/accessory emugrey-emutos m68k-atari-mint-gcc -O2 -Wall -s emugrey.c -o EMUGREY.ACC -lgem
