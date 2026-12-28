---
type: code
gates: [when-evidence]
refinement_state: raw
summary: |
  On an ST rebuilt with a doubled video clock (DoubleST) and a VGA monitor, 640x400 with 4 colours at 72 Hz may be possible.
  EmuGrey's hidden screen could then be shown directly: no flicker, no merging. Parked: needs hardware nobody here has.
---

# Show the hidden screen directly on hardware with 640x400 in 4 colours

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-28 |

## 2026-12-28: Initial thought

The user asked whether three pages about Atari ST video hacks are useful for EmuGrey. Result: nothing improves the greys on an
unmodified machine with an SM124. One combination would fit EmuGrey very well, but needs a rebuilt ST.

**Found in the sources**

- **Split of Glue and Shifter** (czietz, Atari-Forum, 2018): `MOVE.B #2,$FF8260`, then `MOVE.B #0,$FF8261`. The second write reaches
  only the Shifter. The timing stays at 400 lines and 72 Hz, the pixels are in colour. Software only. Tested on two STFs; "doesn't
  work properly" on the author's STE. TOS resets when it finds no mono monitor, so that check in the VBL must be kept out.
- **DoubleST** (Troed): 64 MHz clock on the Shifter, 16 MHz bus, faster CPU, RAM and ROM, built on a 1040STFM. Twice the pixels per
  line with the same sync timing.
- **TAZ** (about 1994): 16 colours in 640x200 by swapping two palettes every frame.

**Our reasoning, not tested and not in the sources**

- High resolution fetches 80 bytes per line. The split alone therefore gives 320x400 in 4 colours or 160x400 in 16.
- With the doubled clock it would be 160 bytes per line: 640x400 in 4 colours. That is the format of our hidden screen (2 planes,
  160 bytes per line).
- EmuTOS could show that screen directly: four real greys without flicker, no three screens, no merging, and palette writes could go
  to the hardware.
- The colour picture leaves the Shifter on the RGB pins, the SM124 is connected to the mono pin. So a monitor that accepts RGB at
  72 Hz is needed, e.g. VGA.

**Considered and not followed**

- 320x400 in 4 colours without hardware changes: too narrow for GEM, and not working on the STE.
- 640x200 in 16 colours by swapping palettes, as in TAZ: possible, but a separate project for colour monitors. Whole areas would
  flicker together at 25 or 30 Hz, and the 16 colours cannot be chosen freely.

**Status:** the sparring is not finished. Open question to the user: is such a machine available or planned, or does EmuGrey stay
with unmodified machines and the SM124?

**Take it up when** someone with a DoubleST wants to try it, or the combination is shown to work.

**First steps then:** ask Troed whether the split works with the doubled clock (the later note "mono, but in color" in his article may be
about this); check whether Hatari emulates a byte write to `$FF8261`.

## References

- https://blog.troed.se/projects/atari-st-new-video-modes/
- https://codeberg.org/troed/DoubleST
- https://www.atari-forum.com/viewtopic.php?t=34108 (blocks automated access; read from a saved copy)
- https://bytecellar.com/2017/06/18/four-colors-into-sixteen-terminal-innovation-on-the-atari-st/
- `project/reference/grey_screen_driver.md` § "Memory"
