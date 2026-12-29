---
type: code
priority: Should Have
depends_on: [switch_pattern_at_runtime, pattern_accessory]
---

# Test disk: let others judge the patterns

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-29 |
| Backlog | 2026-12-29 |

## 2026-12-29: Initial thought and sparring

**Idea (user).** A bootable disk image with EmuTOS in AUTO, the accessory and our grey picture. Others start it and say which
pattern works best. The present set 2, 6, 7 rests on one person's eyes and one SM124; others might see it differently.

**Does this reopen the pattern question?** Partly. The default and the choice are open again until the feedback is in. 3 and 5 come back
for the test, because they were dropped after a look in Hatari, not on the SM124.

**Decided**

- **Judge in the real work environment.** User: the patterns should be compared in the accessory, not in the artificial
  environment of `GREY4.PRG`. So testers are asked to use their own programs too.
- **Five patterns:** 2, 3, 5, 6 and 7, shown as A to E.
- **A normal item, not a cluster document:** in this workflow a cluster document only tracks others, and this has work of its own.

**Proposed**

- **720 KB floppy image.** Our hard disk image has no driver, so Atari's TOS cannot start from it. The 0.1.1 floppy started on the
  user's 1040STE.
- **Own small viewer** that shows `GREY4.IMG` and `GREY2.IMG` side by side. 1stGuide is ruled out: its text file allows no bundling
  with other programs without written permission. ST-Guide: licence not checked, and it shows hypertexts, not picture files.
- **Fixed questions:** machine, monitor, room light; best and worst pattern for looks; flicker; speed asked separately, because 2 draws
  faster than the others and could win for that reason alone.

**Pictures.** `GREY2.IMG` has the same elements as `GREY4.IMG`, all greys dithered from black and white (31 and 69 % black against 33
and 67 %). Made by `poc/hdimage/mkximg.py <file> 2`. In 1stGuide in Hatari: both pictures 0 wrong pixels.

**Open**

- With a hard disk connected, does EmuTOS started from the floppy still take the accessory from A:, or from C:? To be checked first:
  testers who use their own programs will have one.
- Where the answers go (e.g. GitHub issue form, forum thread), and how many are enough to change something.
- Order of A to E: the same for everyone, or different on some disks, as the first one shown may be favoured.

## 2026-12-29: Priority and criteria accepted

The user accepted Should Have and the five criteria below.

## 2026-12-29: Found while building the accessory

- The accessory marks the active pattern, so right after the start testers see which one is the default. Ideas: the accessory chooses
  a random one at the start of the test disk, or marks nothing until the first click.
- The assignment of the letters is public, in `accessory/README.md` and in the source. Testers are asked not to read it.

## Acceptance criteria

- [ ] **Boots:** the floppy image starts in Hatari on an ST and an STE and on the user's 1040STE, to a grey desktop with the accessory.
- [ ] **Pictures:** the viewer shows `GREY4.IMG` and `GREY2.IMG` side by side; the frame check shows 0 wrong pixels with each of the
  five patterns.
- [ ] **Free to pass on:** everything on the disk is our own or may be distributed, with the licence and the link to the source.
- [ ] **Instructions:** a short text on the disk and on the web says how to start, switch and answer, with the fixed questions, in
  English and German.
- [ ] **Published:** the image can be downloaded, and there is one place for the answers.

## Out of scope

- Changing the default or the patterns in EmuGrey: that follows from the answers and is an item of its own
- Other people's programs on the disk
- A hard disk image

## References

- `project/workflow/completed/20261228_grey_vdi_driver.md` § "Phase scheme shortlist", "First look on the real SM124"
- `project/reference/emutos_facts.md` § "Starting from AUTO", "Release"
- `project/reference/test_programs.md`
- `emutos/release.sh`, `poc/hdimage/build.sh`
