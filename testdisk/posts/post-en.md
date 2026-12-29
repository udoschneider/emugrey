**Four greys on the SM124: does it work for your eyes too?**

The SM124 can only do black and white. Every pixel is on or off, and greys have to be imitated with dots. But it also redraws its picture 71 times a second, and that can be used: if a pixel is black in only one of three pictures, your eye sees light grey. If it is black in two of three, you see dark grey. Together with black and white, that makes four shades.

It started with a small test program that showed a grey picture this way, to see whether it was bearable on a real SM124 at all. It was, so I built it into EmuTOS. The result is **EmuGrey**, an unofficial version of EmuTOS 1.4 for the ST, STE and Mega STE.

The nice part is that programs don't need to know about it. EmuGrey gives them an ordinary GEM screen with 640x400 pixels and four colours, and does the rest in the background. Clean GEM programs, which draw through GEM and ask how many colours there are, simply use it, without any changes. Programs that write directly to screen memory don't work with it.

The catch is flicker. If all grey pixels were black at the same moment, whole areas would flash. So neighbouring pixels take turns, and there are many ways to arrange that. I have tried quite a few patterns, and **I found that it works for me, on my SM124s**, with my own programs. But that's my eyes, my monitors and my room. **Now I'd like to know whether it works for others too.**

So I made a test disk that lets you switch between five patterns, A to E, while your programs run.

**Warning: the pixels flicker about 24 times a second. Please don't take part if you are sensitive to flickering light.**

**You need:** an ST, STE or Mega STE with at least 1 MB, a double-sided drive or floppy emulator, and a real monochrome monitor. An emulator can't show how the patterns really look.

**How to test (about 10 minutes):**

1. Download the 720 KB image for your keyboard: [German](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-de.st), [UK](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-uk.st) or [US](https://github.com/udoschneider/emugrey/releases/download/v0.2/emugrey-0.2-testdisk-us.st).
2. Reset with the disk in drive A. **If you have a hard disk, press A at the EmuGrey start screen.**
3. Start GREYVIEW.PRG, choose EmuGrey in the first menu and click A to E.
4. Then do the same in your own programs. This matters most.

Starting from the disk changes nothing on your machine. Take it out and reset, and everything is as before.

**What I'd like to know:**

1. Your machine, TOS version and exact monitor
2. Which pattern would you use every day?
3. Is one of them unusable for you? Why?
4. Which of your own programs did you try, and did anything look broken? If so, please look again in black and white (press 1 at the start screen, with a hard disk 1, then A) and in your normal system.
5. Anything else

"None of them, it flickers too much" is a useful answer too. Please answer [with this form](https://github.com/udoschneider/emugrey/issues/new?template=pattern-test.yml) or simply reply here. Your answers may change the default pattern, and which patterns stay in.

Pictures, details and help with hard disks: https://github.com/udoschneider/emugrey/tree/main/testdisk
