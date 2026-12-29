# EmuTOS with four greys on the SM124

EmuTOS 1.4 plus `patches/`; everything is behind `CONF_WITH_GREY_SCREEN` (off = byte-identical to 1.4).

    podman build -t emugrey-emutos -f Containerfile .
    git clone -b VERSION_1_4 https://github.com/emutos/emutos src && git -C src apply ../patches/*.patch
    ./build.sh out/grey de prg  DEF=-DCONF_WITH_GREY_SCREEN=1       # for the AUTO folder
    ./build.sh out/greyflop de flop DEF=-DCONF_WITH_GREY_SCREEN=1   # boot floppy
    EMUTOS=out/grey/emutosde.prg ../poc/hdimage/build.sh "$PWD/../poc/hdimage/out/greyhd-grey1.img"
    TOS=rom.img test/run.sh <out dir> <name> <disk image> "<keys>"  # see the script

After changing `src/`: `git -C src add -N . && git -C src diff > patches/0001-grey-screen.patch`.
The code: `src/bios/greyscr.c` (explains the method), `src/bios/greymrg.S`, `src/include/greyscr.h`.
`test/run.sh` boots Hatari, records frames and compares each one with the hidden screen, pixel by pixel.

## Start-up choice and ROM

The start screen offers 1 (plain mono), 2, 6 and 7 (four greys, three patterns). `mktables.py` writes the patterns
to `src/bios/greytab.h`. A 256 KB ROM image:

    ./build.sh out/greyrom de 256 "DEF=-DCONF_WITH_GREY_SCREEN=1 -DALWAYS_SHOW_INITINFO=1 -DCONF_WITH_NOVA=0"

Without `CONF_WITH_NOVA=0` (support for Nova graphics cards) it is 840 bytes too big.

## Switching patterns while programs run

`emugrey.h` describes the `EGry` cookie for programs. `greyextra.h` (also from `mktables.py`) has two more patterns to supply.
`test/greyset.c` tests all of it; build it in `emutos/`:

    podman run --rm --userns=keep-id -v "$PWD":/w -w /w/test emugrey-emutos m68k-atari-mint-gcc -O2 -Wall -s greyset.c -o GREYSET.PRG -lgem

`./release.sh 0.1.1` packs `out/rom-us`, `rom-uk`, `rom-de`, `prg-us`, `prg-uk` and `prg-de` (built as above) and the source
for a release. `release-rom.txt` and `release-auto.txt` are the instructions that go into the packages.
