EmuGrey ROM images
==================

EmuTOS 1.4 with four greys on the SM124 monochrome monitor.
Unofficial version: please do not send problems to the EmuTOS team.
https://github.com/udoschneider/emugrey

WARNING: the greys are made by flickering pixels, about 24 times a second.
Do not use this if you are sensitive to flickering light.

Test version. Try the .img in an emulator before you burn chips.

  emugrey-us  English, US keyboard
  emugrey-uk  English, UK keyboard
  emugrey-de  German

  .img        the whole ROM, 256 KB: for emulators and switchable ROMs
  -even.bin   even bytes, 128 KB: for the EPROM that holds D8-D15 (HI, E)
  -odd.bin    odd bytes, 128 KB: for the EPROM that holds D0-D7 (LO, O)

For STE and Mega STE. An ordinary ST has only 192 KB of ROM at another
address, so this needs a ROM board there. In an emulator it runs on an ST.

At the start screen press 1 for plain black and white, or 2, 6 or 7 for
four greys in three different patterns. 2 is the default. Hold Shift to
pause the screen.

Hatari:
  hatari --machine ste --memsize 4 --monitor mono --vsync on --tos emugrey-us.img

Support for Nova graphics cards is left out.

Licence: GNU GPL, version 2 or later, see LICENSE.txt. No warranty.
The complete source is next to this file on the release page:
https://github.com/udoschneider/emugrey/releases
