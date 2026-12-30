---
type: code
gates: [when-evidence]
refinement_state: raw
summary: |
  When more than 8 areas change in one VDI call, they are joined into large boxes. A bounded list makes circles, a few
  markers and scribbles 21-30 % faster, but windows 1-2 % slower. Waits until a real program is too slow because of it.
---

# Bounded list of changed areas

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-30 |

## 2026-12-30: Initial thought, sparred and measured

`grey_mark()` keeps 8 areas. The ninth separate one is joined with the box that grows least, so many small changes become
a few large boxes.

**Idea, when the list is full:**

1. Join, if that wastes at most 48 words.
2. Otherwise rebuild the oldest area at once and reuse its place, up to 4,000 words per call; after that, join as today.
3. When the areas add up to 16,000 words, use one full-screen area instead. The prototype checked this at every mark.

Rebuilding early is safe at the call sites checked: each marks, draws, and only then marks the next piece.

**Measured** with `poc/speed/GREYOVL.PRG`, ms per step (Hatari, STE 8 MHz, pattern 2, blitter setting of the disk image).
The last column draws nothing visible; it is the limit for any faster rebuild.

| Test | Mono | Today | Bounded list | Across calls, 14 frames | No rebuild |
| --- | ---: | ---: | ---: | ---: | ---: |
| Back window to front | 659 | 1169 | 1192 | 1084 | 916 |
| Top window behind all | 2637 | 4681 | 4772 | 4277 | 3664 |
| Move top window | 252 | 380 | 383 | 363 | 296 |
| Redraw all windows | 1846 | 2977 | 3028 | 2858 | 2448 |
| Circle outline | 27 | 131 | 103 | 109 | 61 |
| 20 markers | 46 | 112 | 88 | 97 | 77 |
| 200 markers | 454 | 938 | 921 | 893 | 783 |
| 200 markers in 100x100 | 454 | 776 | 820 | 820 | 761 |
| Chart, 40 points | 53 | 182 | 185 | 186 | 104 |
| Scribble, 100 long lines | 406 | 1284 | 905 | 905 | 739 |
| Comb fill, 12 pieces per line | 1995 | 3008 | 2890 | 2823 | 2930 |

- **Overlapping windows (Udo's guess) gain nothing:** the list lives for one VDI call, a window redraw is many calls.
- Rebuilding is only 18-22 % of the window time; most of the rest is drawing.
- EmuTOS 1.4 has no `WF_BOTTOM`. The test sends a window back by raising the other four.

**Rejected:**

| Idea | Why not |
| --- | --- |
| Always rebuild the oldest area, without a limit | overlapping marks rebuild the same words again and again; up to 8 times slower in a host model |
| Collect changes across VDI calls | 4-9 % for windows, but changes appear up to 0.2 s late and may be rebuilt inside the VBL |

**Decision (Udo):** keep as a thought. Related: `20261230_split_slanted_lines.md`. The prototype was not kept.
