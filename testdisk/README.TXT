EmuGrey pattern test
====================

EmuGrey shows four greys on the SM124 monochrome monitor by making pixels
flicker. There are five patterns for this, A to E. Which one looks best to
you?

WARNING: the pixels flicker about 24 times a second. Do not take part if
you are sensitive to flickering light.

You need an ST, STE or Mega STE with a monochrome monitor and at least 1 MB.
An emulator is no use here: only a real monitor shows the flicker as it is.
Starting from this disk changes nothing in your machine.

START WITHOUT A HARD DISK
  Leave the disk in drive A and reset. EmuGrey starts by itself. Do not
  press a key at its start screen.

START WITH A HARD DISK
  At the EmuGrey start screen, PRESS A. Otherwise EmuTOS goes on from C:,
  and EmuGrey is missing in the Desk menu. C: can be used all the same.
  If your hard disk starts first and the EmuGrey screen does not appear at
  all, open drive A and start EMUTOS.PRG in the folder AUTO. Then press A.

OR COPY IT TO C:
  Copy EMUGREY.ACC to the top folder of C:. Then you need not press A.
  To start without the disk as well, copy EMUTOS.PRG to the folder AUTO of
  C:. It must be the FIRST file there: move the others out, copy EMUTOS.PRG,
  copy the others back. EmuTOS then uses its own hard disk driver, not
  yours. To remove it, delete both files.

COMPARE
  1. Start GREYVIEW.PRG. Left: four greys. Right: the same picture in black
     and white only.
  2. Choose EmuGrey in the first menu, and click A to E.
  3. Then do the same in your own programs, with your own pictures. This
     matters most. If a window covers EmuGrey, choose it in the menu again.
  The button that is marked at the start is not a recommendation.

DOES SOMETHING LOOK BROKEN?
  Please find out where it comes from. Look at the same picture again:
  1. In black and white: restart and press 1 at the EmuGrey start screen
     (with a hard disk: 1, then A).
  2. In your normal system, without this disk.
  Broken only in grey: a fault of EmuGrey. Broken in 1 too, but not in 2:
  a fault of EmuTOS. Broken everywhere: the program itself.

PLEASE TELL US
  1. Machine, TOS version and monitor. SM124, another tube, or a flat screen
     with a converter (which one)?
  2. Which pattern, A to E, would you use every day?
  3. Is one of them unusable for you? Why?
  4. Which of your own programs did you try? If something looked broken:
     what, and in which of the three cases above?
  5. Anything else: light in the room, speed, your opinion.

  Answers to: https://github.com/udoschneider/emugrey/issues

Free software: GNU GPL, version 2 or later, see LICENSE.TXT. No warranty.
Contains EmuTOS 1.4, changed; unofficial, so please do not send problems to
the EmuTOS team. Source: https://github.com/udoschneider/emugrey
