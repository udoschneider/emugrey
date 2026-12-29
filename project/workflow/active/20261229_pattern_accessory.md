---
type: code
priority: Should Have
depends_on: [switch_pattern_at_runtime]
---

# Accessory to switch the pattern

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-29 |
| Backlog | 2026-12-29 |
| Active  | 2026-12-29 |

## 2026-12-29: Split off from the cookie item

At the user's request, the accessory is an item of its own. The questioning and critical rounds were held for both parts together;
see `project/workflow/completed/20261229_switch_pattern_at_runtime.md`, which adds the cookie and `set(pattern)` to EmuTOS.

**Need.** The user wants to compare patterns 2, 6 and 7 on the same part of a picture, e.g. in Kandinsky. A reboot for each pattern
makes that very hard.

**Design**

- A small movable window with three buttons, one per pattern, the current one marked. A dialog would cover the picture and block
  the program.
- Finds EmuGrey through the cookie and calls `set(pattern)` in supervisor mode, e.g. with `Supexec`.
- Without the cookie it says that EmuGrey is not running; in plain mono, that a restart is needed.
- It works only in GEM programs that let accessories run.

**Open:** does it go into the release packages, or stay a test tool? In a release it needs a place in the packages and in the README.

## 2026-12-29: Criteria revision: five patterns with neutral names

Agreed with the user, for the test by others (`project/workflow/backlog/20261229_pattern_test_disk.md`):

- The accessory offers 2, 3, 5, 6 and 7. It supplies 3 and 5 as tables; they were dropped after a look in Hatari only, by one person.
- Left out: 1 of the first test (all greys in phase, flickers badly) and 4 (three levels on two screens, needs another cycle).
- The buttons are called A to E and give no hint about the default. This replaces the three buttons above.
- This partly settles the open point above: the accessory goes on the test disk. Whether it also goes into the releases is open.

## 2026-12-29: Moved to active

The cookie item is completed. The user asked to go on; the criteria are unchanged.

## 2026-12-29: Implementation notes

Built: `accessory/`, 16 KB. Tested in Hatari only. The assignment of the letters is in `accessory/README.md`.

- Checked with the frame check, 0 wrong: A, D, E and the series E A D B in Kandinsky (STE); the window covered by Kandinsky and called
  again (Mega STE); moved; closed and opened again (ST); Kandinsky quit while the window is open; US ROM; 1 MB; as a program.
- Kandinsky's picture is the same after switching, apart from the accessory's own window.
- Messages seen: plain mono in German, no EmuGrey in English.
- **A full-size window covers the accessory** when it is clicked. Choosing EmuGrey in the menu brings it back. Normal for GEM.
- **While the accessory is on top, the keyboard belongs to it**, so shortcuts of the program do nothing until its window is clicked.
- **The marked button gives a hint after all:** right after the start, C is marked, which is the default. To be solved for the test
  disk: `project/workflow/backlog/20261229_pattern_test_disk.md`.

## Acceptance criteria

- [ ] **Live switch:** with a picture open in Kandinsky, the accessory switches between all five patterns in any order. The program
  keeps running, and the same part of the picture stays on screen.
- [ ] **Neutral names:** the window shows A to E and marks the active one; nothing tells which is the default. The assignment is
  written down in the project.
- [ ] **Clear messages:** it says so when EmuGrey is not running, and when plain mono is active; it changes nothing then.
- [ ] **Real machine:** the user has compared all five patterns on the same picture on the SM124, and the verdict is recorded.

## Out of scope

- Switching to or from plain mono
- Loading patterns from a file
- A hotkey
- A saved default

## References

- `project/reference/test_programs.md`: Kandinsky and the disk image
- `project/reference/hatari_testing.md`: before testing in Hatari
