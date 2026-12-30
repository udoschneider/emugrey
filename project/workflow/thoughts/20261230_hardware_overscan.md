---
type: code
gates: [when-evidence]
refinement_state: raw
summary: |
  Support for AutoSwitch OverScan / LaceScan boards: four greys in up to 688x480 on an SM124. EmuTOS has no support.
  Waits until the board in one of Udo's STs is identified and we know how software switches it on.
---

# Hardware overscan (AutoSwitch OverScan, LaceScan)

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-30 |

## 2026-12-30: Initial thought

Udo believes one of his STs has such a board, and asked how hard support would be, or whether EmuTOS has it already.
**Nothing was built or measured, and the idea is not sparred yet.** Udo's decision: keep it as a thought for now.

**Stock EmuTOS:** no support found in the source, neither in 1.4 nor in the development version of 2026-12-29 (`e970bd4`).
The original `OVERSCAN.PRG` patches Atari's TOS, so it probably does not work with EmuTOS (not tried).

**From the sources**

- The original modification feeds another signal to Shifter and MMU instead of the Glue's Display Enable. In mono the ST then puts
  out 800x500 pixels; a well adjusted SM124 shows up to 688x480. The start address must be lowered (about 5 KB, given for 50 Hz).
- The invisible end of every line must be filled with `$FF` (black), or the beam's flyback becomes visible.
- For STs only, not STE. So it cannot be the 1040STE; the 1040ST with TOS 1.04 would fit.
- The original software has a cookie `OVER` and XBIOS calls 4200 to 4206 (tos.hyp). `Oscantab` returns width, height, bytes per
  line and the offsets; `Oscanswitch` switches the hardware.

**Our reasoning, not tested**

- **It suits the hidden screen.** Programs would see a normal 688x480 screen with 172 bytes per line. Only the merge needs the
  odd layout of the visible screens, and it never touches the black edge.
- **Plain mono is harder than grey:** `update_rez_dependent()` (`vdi/vdi_control.c`) sets the line length to the visible width / 8.
- The screen size comes from one place, `shifter_get_current_mode_info()` (`bios/screen.c`).

| Part | Change |
| --- | --- |
| `greyscr.c`, `greymrg.S` | 640x400, 80 and 160 bytes per line, 32,000 bytes per screen are constants today |
| Memory | about 250 KB instead of 176 KB: 3 x 50,000, table 16.5 KB, hidden screen 82.5 KB |
| Speed | 29 % more area, so full-screen rebuilds take about that much longer |
| Start-up | detect the board, switch it on, choose size and position for the monitor |

**Open questions**

- Which board is it, and in which machine? Look for a small extra board near Glue, MMU or Shifter.
- How does software switch it on? No description found. Trace the board, or study its driver.
- 100 bytes per line (800 pixels), or 96? A search summary quotes the forum with 96 for AutoSwitch; the forum page itself was not read.
- How to test: no sign that Hatari emulates these boards, so it needs the real ST.

**First step when taken up:** a small test program for the existing TOS that measures bytes per line and per picture with the video
address counter (`$FFFF8205` to `$FFFF8209`), with the board off and on. The same measurement could detect the board at start-up.

## References

- https://mikrosk.github.io/doitarchive/doit_st/1212.htm (how the original modification works, mono in the last part)
- https://freemint.github.io/tos.hyp/en/xbios_overscan.html (XBIOS calls), `xbios_structures.html` there (`SCREEN`, `OVERPATCH`)
- https://www.atariuptodate.de/en/4953/autoswitch-overscan-st
- https://www.atari-forum.com/viewtopic.php?t=31954 (seen only through a search summary)
- `project/reference/grey_screen_driver.md` § "Memory"
