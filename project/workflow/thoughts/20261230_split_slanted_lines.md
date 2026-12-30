---
type: code
gates: [when-evidence]
refinement_state: raw
summary: |
  A slanted line marks its bounding box, so a corner-to-corner line rebuilds the whole grey screen. Splitting it into
  strips would be about nine times faster. Waits until a real program with long slanted lines is too slow.
---

# Split slanted lines into strips

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-30 |

## 2026-12-30: Initial thought

`abline()` marks the box around a line. From corner to corner that is all 16,000 words.

- **Idea:** rebuild a slanted line in up to 32 strips along its length.
- **Order matters:** the strips must be rebuilt after the line is drawn. `abline()` marks before drawing and returns from
  several places, so it needs a wrapper.
- **Estimated rebuild time** (pattern 2, 8 MHz, host model, not measured on the machine; drawing not included):

| Shape | Today | 32 strips |
| --- | ---: | ---: |
| Full diagonal | 162 ms | 18 ms |
| X across the screen | 162 ms | 35 ms |
| Diagonal 200x120 | 17 ms | 5 ms |

- **Rejected: a map of changed 16x16 tiles.** A window outline would rebuild about 2,000 words instead of 666, and GEM draws
  outlines far more often than long slanted lines.
- **Evidence so far:** none. The question came from thinking about the code, not from a slow program. `GREYSPD` has no such test.
- **Decision (Udo):** makes no sense now; keep as a thought.
