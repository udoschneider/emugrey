---
type: code
gates: [when-evidence]
refinement_state: raw
summary: |
  A key that rebuilds all three grey screens after a program has drawn past GEM. Planned from the start, never needed
  so far. Waits until a program leaves a damaged picture.
---

# Redraw key for the grey mode

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-28 |

## 2026-12-28: Initial thought

Split off when the grey VDI driver was completed. The visible screens are only updated by drawing calls that EmuGrey sees.
A program that writes into the hidden screen itself stays invisible until something else redraws that place.

- **Idea:** a key combination in the keyboard interrupt marks the whole screen; the next flush rebuilds it.
- **Limit:** it repairs a picture, it does not make such a program usable. Plain mono (key 1 at start-up) does that.
- **Evidence so far:** none. No tested program needed it, and nobody has reported a case.
- **Open:** which key is free in EmuTOS and in common programs; cheaper might be a rebuild on every window change.
