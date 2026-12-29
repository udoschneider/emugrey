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
| Active  | 2026-12-29 |
| Completed | 2026-12-29 |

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

## 2026-12-29: Moved to active

The accessory is completed. The user confirmed the criteria below as still accurate. First step: which drive the accessory is loaded
from when a hard disk is connected.

## 2026-12-29: Hard disk connected: the accessory is taken from C:

Checked with a trial floppy (German EMUTOS.PRG in AUTO, `EMUGREY.ACC`) in Hatari, STE. An unmodified EmuTOS ROM stood in for Atari's TOS.

| Hard disk | A pressed on the start screen of our EmuTOS | EmuGrey in the Desk menu |
| --- | --- | --- |
| no | no | yes |
| yes | no | **no**: grey desktop, but started from C: |
| yes | yes | yes, and C: is there for the tester's own programs |

- Cause: `bios/bios.c` prefers the hard disk when there is one (`DEFAULT_BOOTDEV` in `bios/blkdev.h`).
- The 720 KB floppy has 400 KB left with these two files on it.
- Not tested: Atari's TOS with a hard disk that starts by itself. It then probably starts from C: and never reads the floppy's AUTO
  folder; to be checked on the user's 1040STE.
- To decide: build the EmuTOS of the test disk with A: as the default, or tell testers to press A.

## 2026-12-29: Decided: standard start, A or a copy on C:

The user keeps the standard behaviour; no special EmuTOS for the test disk. The instructions must say, in both languages:

- **With a hard disk:** press A on the EmuGrey start screen, or the accessory is missing.
- **Or copy it to C::** `EMUGREY.ACC` to the top folder; then A is not needed. With `EMUTOS.PRG` as the first program in `C:\AUTO` as well, the
  floppy is not needed at all. This setup is the one of `greyhd-acc.img`, checked in Hatari.
- So the viewer must find its pictures next to itself, not on A:.

## 2026-12-29: Implementation notes

Built: `testdisk/` with viewer (14 KB), instructions in both languages and `build.sh`; floppies for German and US, about 340 KB free.
Hatari only, unmodified EmuTOS ROM in place of Atari's TOS, not yet on the 1040STE.

- Viewer, 0 wrong pixels with A, B, C, D and E (STE; D on an ST with 1 MB), also with a hard disk after pressing A.
- The accessory fits below the pictures. The viewer needs a menu bar of its own, or the accessory cannot be reached.
- Messages seen: plain mono (German), picture missing (English).
- `README.TXT` and `LIESMICH.TXT` explain the A key and the copy to C:, and say that the button marked at the start is no recommendation.
- Proposed in the texts, not decided: answers as GitHub issues.
- Still open: how many answers are enough; order of A to E; the marked default; UK version.

## 2026-12-29: Works on real machines

User: "ok, the disk works. Even on a 1040ST with TOS 1.04." So the floppy starts from Atari's TOS on the 1040STE and on a 1040ST.
Not stated: whether a hard disk was connected, so the start with a hard disk that starts by itself is still unchecked.

## 2026-12-29: Documentation

- `testdisk/README.md`, in English, linked from the main README: starting with and without a hard disk, copying to C:, caveats, troubleshooting,
  pictures (merged and the three single screens, `docs/mkimages.py`). The German page and the questions follow after the sparring.
- Checked for it in Hatari, STE, started from C:: `EMUTOS.PRG` started by hand from the floppy works. With A the accessory is there,
  without A it is not.

## 2026-12-29: Sparring: what the answers are for

- **Decided by the user:** the answers may change the default and the selection. 3 or 5 may come back, an unusable pattern may go.
- **Five questions instead of eight:** machine, TOS and exact monitor; the one for every day; unusable ones; own programs and faults; anything else.
  A full ranking of five with few answers would be noise. Flat screens with a converter are counted separately.
- **Faults (user):** testers look again in plain mono, to tell EmuTOS faults from grey ones. Added: their normal system as a third step,
  because the program itself may be at fault.
- **First case, the user's 747 in Kandinsky:** wrong fills in unmodified EmuTOS too, so not a grey fault. Details:
  `project/reference/test_programs.md`. Open: the same picture in TOS 1.04.

## 2026-12-29: The 747 compared with TOS 1.04

TOS 1.04 UK in Hatari, image from the page the user named; not in the repository, it is Atari's. Two separate faults:

- Fills: the same in TOS 1.04, so it is the program without NVDI, as the user suspected.
- Missing outlines in mono: a bug in EmuTOS 1.4, found and a fix tried. Details: `project/reference/test_programs.md`.
- It matters here: testers use mode 1 to find out where a fault comes from, and mode 1 has this bug itself.
- Open: put the fix into our EmuTOS; report it to the EmuTOS team, after checking whether their current source still has it.

## 2026-12-29: EmuTOS fix and report

- Fixed in our patch, only with `CONF_WITH_GREY_SCREEN` on; switched off, the German program is still identical to EmuTOS 1.4. Costs 24 bytes
  (free: German ROM 1,636, US and UK 2,720).
- Checked in Hatari: `vq_color` in mono as in TOS 1.04, the 747 in mono with outlines, grey unchanged (0 wrong), button A on the floppy.
- All six versions and the floppies rebuilt; the floppy now exists for UK too.
- `emutos/upstream/`: folder for issues to send to EmuTOS, with this first one. Their source still had the fault on 2026-12-24, and nobody has
  reported it on GitHub or SourceForge.

## 2026-12-29: EmuTOS issue sent

Reported by the user: https://github.com/emutos/emutos/issues/86

## 2026-12-29: Release 0.2 and place for the answers

- Decided by the user: publish the three floppies in release 0.2, with ROMs, AUTO programs and source; answers go to the GitHub
  issues, with a form to follow, and replies in the forum thread count too.
- The source package now also holds the accessory, the viewer and the script for the floppy.
- Still open: this build on a real machine, the form, the post, the German web page.

## 2026-12-29: Form and post

- Form for the five questions: `.github/ISSUE_TEMPLATE/pattern-test.yml`, linked from `testdisk/README.md`.
- The post is in English only (user), with the history, how it works, and that it works for the user on their own SM124s. It does not
  name the user's favourites, so as not to influence anyone. The user posts it.
- Still open: this build on a real machine; the German web page; how many answers are enough.

## 2026-12-29: No German web page

Decided by the user: `LIESMICH.TXT` on the disk is enough for German. So the criterion "Instructions" is met by both languages on the disk
and English on the web.

## 2026-12-29: Release 0.2 on a real machine

User: "the 0.2 disk works on the ST/TOS 1.04." Not stated: which language, and whether a hard disk was connected. 0.2 has not been
reported from the 1040STE; the earlier build ran there.

## 2026-12-29: Posts in English and German

The user now also wants a German post. All texts are in `testdisk/posts/`, each as Markdown and BBCode. Not posted yet.

## 2026-12-29: Completed

- **Boots:** Hatari, ST with 1 MB and STE, and with the user on a 1040STE (earlier build) and a 1040ST with TOS 1.04 (release 0.2).
- **Pictures:** all five patterns in the viewer on the German disk of release 0.2: 0 wrong pixels each. UK and US checked with A.
- **Free to pass on:** only EmuTOS and our own files, with the licence on the disk; the source package rebuilds all of it byte for byte.
- **Instructions:** both languages on the disk, English on the web; the user decided that this is enough.
- **Published:** release 0.2; answers through the issue form, replies in the forum threads are collected too.
- Not checked: a real hard disk that starts first with its own driver; the instructions describe it and the page says so. The post is not
  out yet.
- Moved to `project/workflow/thoughts/20261229_evaluate_pattern_answers.md`: how many answers are enough, what they change, the marked C and the
  order of A to E.
- Intervention level: none.

## Acceptance criteria

- [x] **Boots:** the floppy image starts in Hatari on an ST and an STE and on the user's 1040STE, to a grey desktop with the accessory.
- [x] **Pictures:** the viewer shows `GREY4.IMG` and `GREY2.IMG` side by side; the frame check shows 0 wrong pixels with each of the
  five patterns.
- [x] **Free to pass on:** everything on the disk is our own or may be distributed, with the licence and the link to the source.
- [x] **Instructions:** a short text on the disk and on the web says how to start, switch and answer, with the fixed questions, in
  English and German.
- [x] **Published:** the image can be downloaded, and there is one place for the answers.

## Out of scope

- Changing the default or the patterns in EmuGrey: that follows from the answers and is an item of its own
- Other people's programs on the disk
- A hard disk image

## References

- `project/workflow/completed/20261228_grey_vdi_driver.md` § "Phase scheme shortlist", "First look on the real SM124"
- `project/reference/emutos_facts.md` § "Starting from AUTO", "Release"
- `project/reference/test_programs.md`
- `emutos/release.sh`, `poc/hdimage/build.sh`
