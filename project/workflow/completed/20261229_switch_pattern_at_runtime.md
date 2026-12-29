---
type: code
priority: Should Have
---

# Switch the pattern at runtime, through a cookie

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-29 |
| Backlog | 2026-12-29 |
| Active  | 2026-12-29 |
| Completed | 2026-12-29 |

## 2026-12-29: Initial thought

The user raised two questions: how to change the pattern at runtime (own XBIOS call, extended XBIOS call, cookie value), and
whether EmuGrey should have a cookie. They are one idea: the cookie is the interface.

**Need.** Today the pattern can only be chosen at the start screen. To compare patterns in Kandinsky the user has to reboot
and find the same part of the picture again, which makes a comparison very hard. An accessory should switch at runtime.

**Interface**

| Option | Verdict | Why |
| --- | --- | --- |
| Extend `Setscreen` | no | means "change resolution", resets Line-A and console; another TOS would get a value it does not know |
| `EsetGray` ($56) | no | TT call with another meaning |
| New XBIOS number | no | not assigned to us, and a cookie would still be wanted for detection |
| Write the pattern into the cookie value | no | nothing notices the write; the VBL would have to poll, and a rebuild is too long for it |
| Cookie pointing to a structure | **yes** | detection and switching in one; EmuTOS does the same for `XHDI` and `SCSIDRIV` |

Structure, proposed: version, current pattern, bit mask of the available patterns, `set(pattern)`. To be called in supervisor
mode, e.g. with `Supexec`. The version leaves room for more later.

**In EmuTOS** (from reading the code, not built)

- 2, 6 and 7 share planes, memory and hidden screen. Only the mask table and the visible screens must be rebuilt.
- Plain mono changes the number of planes, so `set(1)` returns an error; so does every call while plain mono is active.
- `grey_select()` cannot be used: it resets Line-A and the console. A new function holds `grey_busy` while it builds the table,
  so that the VBL does not draw the pointer from a half-built one.
- It must rebuild the screens whatever `v_bas_ad` says; `grey_update()` does nothing while a program points it elsewhere.
- Room: 1,904 bytes free in the German 256 KB ROM. The size of the addition is not measured.

**Accessory**

- Small movable window with three buttons, so that the picture stays visible and the program is not blocked.
- Without the cookie it says that EmuGrey is not running; in plain mono, that a restart is needed.

**Main objection, and the answer.** The user finds 2 best and it is the fastest, so who would switch? Answer: comparing is the
purpose, and a reboot between two patterns spoils it. Accepted.

**Left out**

- Patterns supplied by the accessory (about 1 KB for 64x64 pixels). User: "switching between 2, 6 and 7 is enough for now".
- A hotkey: works outside GEM too, but needs a free key and code in the keyboard interrupt.
- A saved default, set by the accessory at start-up.
- "Redraw this area" for programs that write to the screen themselves. It would fit into the same structure.

**Open:** name of the cookie (must not start with `_`, which is Atari's).

## 2026-12-29: Promoted to backlog

- Priority Should Have: EmuGrey works without it, but the patterns cannot be compared on the same picture today.
- The user accepted the criteria below. A second review under another stance (cost owner) was offered and declined.
- Not discussed: whether the accessory goes into the release packages, or stays a test tool.
- Cookie name `EGry` suggested, not decided; not checked whether another program uses it.

## 2026-12-29: Criteria revision

The accessory is now an item of its own, at the user's request: `project/workflow/backlog/20261229_pattern_accessory.md`. This item keeps the
EmuTOS part: cookie, structure and `set(pattern)`.

- Moved there: "Live switch" in Kandinsky, "Real machine", and the messages from "Safe refusal".
- Added here: "Interface", which was only in the design before. A small test program calls it, so this item can be checked without
  the accessory.
- Unchanged: "Correct picture", "It fits".

## 2026-12-29: Criteria revision: patterns supplied by the caller

The user wants others to judge the patterns (`project/workflow/backlog/20261229_pattern_test_disk.md`), including 3 and 5 from the
first test, and in their usual programs instead of `GREY4.PRG`. So "patterns supplied by a program" is no longer out of scope.

- The caller can pass a table: 64 lines with 4 words for screen 0, then 4 for screen 1, as `spread_table` in `greytab.h`; 1 KB. Screen 2
  gets the rest. 16x16 patterns are repeated to fill it.
- The driver expands it into its own mask table, so nothing refers to the caller's memory afterwards.
- A pixel set for both screen 0 and 1 would give a wrong grey. The driver has to refuse or clean such a table.
- 3 and 5 stay out of the ROM and off the start screen until the feedback is in.
- To be decided when building: one function or two, and what "current pattern" says while a supplied one is active.
- "Interface" and "Correct picture" extended, "Bad table" added; the others are unchanged.

## 2026-12-29: Moved to active

The user confirmed the criteria below as still accurate, and asked to start building.

## 2026-12-29: Implementation notes

Built and tested in Hatari; not yet on a real machine. Design: `project/reference/grey_screen_driver.md` § "The cookie".

- **Decided:** cookie `EGry`; one function `set(pattern, table)`; supplied patterns have numbers from 256 on, chosen by the caller, and are
  reported as the current one. An overlapping table is cleaned, not refused.
- **Size:** 244 bytes. Free in the 256 KB ROMs: German 1,660, US and UK 2,744. Switched off: byte-identical to an EmuTOS 1.4 built
  the same day (German program).
- **Time per switch** (STE, 8 MHz): 0.17 s to 2, 0.26 s to 6.

| Test with `emutos/test/greyset.c` (0 wrong pixels in all) | Machine |
| --- | --- |
| 6; 6 7; 3; 7 5: built-in and supplied in turn | STE, program |
| table with overlaps: right greys; without the cleaning 18,074 wrong pixels | STE, program |
| 12 wrong calls: all refused, pattern unchanged | STE, program |
| switch while the VDI draws into other memory | STE, program; ST, US ROM |
| hundreds of switches while the pointer moves, ending with 2, 3, 6, 7 | STE, Mega STE, ST, program |
| the same, ending with 5; 6 3 | STE, German ROM; Mega STE, UK ROM |
| plain mono: -1, nothing changed | STE, program |
| Texel, Kandinsky and 1stGuide with 7, 2 and 6 from the start screen, as before | STE, program |

## 2026-12-29: Completed

- All five criteria verified in Hatari, see the implementation notes. The user agreed to close the item.
- Out of scope: nothing of it was built.
- Not on a real machine yet; the accessory's criterion "Real machine" covers that.
- Intervention level: none.

## Acceptance criteria

- [x] **Interface:** a test program finds the cookie, reads the current pattern, and switches between 2, 6, 7 and a pattern it
  supplies itself, in any order.
- [x] **Correct picture:** after each switch, the Hatari frame check shows 0 wrong pixels for the new pattern, supplied ones
  included, also when the mouse is moved during the switch.
- [x] **Bad table:** a table that gives a pixel to two screens cannot produce wrong greys.
- [x] **Safe refusal:** in plain mono, `set()` returns an error and changes nothing.
- [x] **It fits:** the US, UK and German 256 KB ROMs build without removing more features. With `CONF_WITH_GREY_SCREEN` off, the
  build is still byte-identical to EmuTOS 1.4.

## Out of scope

- The accessory
- Switching to or from plain mono
- New patterns in the ROM or on the start screen
- A hotkey
- A saved default
- "Redraw this area" for programs that write to the screen themselves

## References

- `project/reference/grey_screen_driver.md` § "Principle", "Known limits"
- `project/reference/emutos_facts.md` § "Room in the 256 KB ROM"
- `project/workflow/thoughts/20261228_redraw_key.md`: the same limit that "redraw this area" would address
- `emutos/patches/0001-grey-screen.patch`: `grey_set_scheme()`, `grey_select()`, `rebuild()`
