---
type: code
gates: [when-evidence]
refinement_state: raw
summary: |
  Greys follow the colours a program sets (vs_color, Setpalette). Ranking pens by brightness would change nothing
  visible in the four programs tried. Waits until a program shows wrong greys.
---

# Greys follow a program's colours

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-28 |

## 2026-12-28: Initial thought

User asked for a backlog item. Kept here first, because the questioning and critical rounds are still to be done.

**Idea.** The four pens have fixed greys. If a program changes the colours, give the pens white, light, dark and black
again in the order of their new brightness, and rebuild all three screens.

**How it could work**

- `grey_palette` already receives every change (Setcolor, Setpalette, vs_color); nothing reads it for drawing yet.
- Rank by brightness, not nearest level: GEM-View's "white" is 12 of 15 and would turn grey with nearest level.
- Ranking always gives a rearrangement of the four levels. Each of the 24 can be made from the two planes with
  exclusive-or alone (from theory, not built), so the merge should stay almost as fast. Equal colours need a rule.
- Every change needs a full rebuild of 640x400, about as long as one full-screen scroll step without moving.

**Measured in Hatari, STE, scheme 2: colours after the program has shown its document**

| Program | Sets colours? | Effect of ranking |
| --- | --- | --- |
| Texel, sheet BALMER.TXL | no | none |
| Kandinsky, FARBTEST.GEM | no | none |
| 1stGuide, GREY4.IMG | no | none |
| GEM-View, TEST.GIF | yes: brightness 12, 3, 7, 0 of 15 for registers 0 to 3 | none: same order as our defaults 15, 5, 10, 0 |

**Main objection.** None of these programs would look different. Vision did change its colours, but was dropped.
Candidates that would profit: programs that invert the screen, fade, or put their colours in another order.

## 2026-12-28: First question, waits for evidence

- Asked whether any program on the SM124 showed wrong greys, inverted or in the wrong order. User: "not yet".
- So not promoted. Take it up again when a program does; note its name and the colours it sets. The rest of the
  questioning and the critical round are still to be done then.

## References

- `completed/20261228_grey_vdi_driver.md`: "GEM-View as a picture viewer" has the ranking idea; the Vision test there showed
  a program changing all four colours.
