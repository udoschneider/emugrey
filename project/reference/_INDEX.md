# Reference Index

Topic-based reference docs for this project. Each entry summarizes what the doc covers and when to consult it — in enough detail that the agent can rule a doc *out* without opening it, which is the whole reason this index exists.

Maintained by `/prune-lessons`, which promotes clusters of related lessons out of `project/lessons.md` into a synthesized reference doc here and adds its entry in the same pass. **No orphan references:** a doc without an entry is invisible, and an entry without a doc is a dangling pointer.

A reference doc extracted before there is anything to synthesize is just a lesson with more ceremony.

## Entry format

```markdown
## filename.md

**Topic:** <one-line topic>
**Covers:** <2-3 lines on scope — what's inside, what decisions or patterns are captured>
**Consult when:** <the situation where the agent should reach for it>
```

<!-- Entries go below, alphabetically by filename. -->

## emutos_facts.md

**Topic:** EmuTOS 1.4 behaviour, ROM space, and how to release
**Covers:** Compiler and reproducible builds, how much room the 256 KB ROM has and what to cut, rules for the AUTO folder, the clock starting at the build date, what EmuTOS lacks, release steps and GPL duties.
**Consult when:** a build or ROM does not fit or behaves differently from the official one, EMUTOS.PRG does not start as expected, or a release is due.

## grey_screen_driver.md

**Topic:** Design of the four-grey screen inside EmuTOS
**Covers:** Merge formula and patterns, memory layout with addresses, which code updates the visible screens, what programs see, the `EGry` cookie for switching patterns, known limits, and the ideas that were tried and dropped with the reason.
**Consult when:** changing the patch, a program shows wrong or missing pixels, or before proposing a different approach (blitter, NVDI, resident program).

## grey_screen_speed.md

**Topic:** Measured speed and what counts as fast enough
**Covers:** GREYSPD figures for mono, all patterns, blitter on and off, program and ROM, STE and Mega STE; the user's verdicts on the real machine.
**Consult when:** judging or improving speed, or when two measurements do not match.

## hatari_testing.md

**Topic:** Automatic picture test in Hatari
**Covers:** How to read the frame check, tested key sequences for each program, autostart, ROM and floppy tests, reading memory, and the traps that produced false alarms.
**Consult when:** before running any test in Hatari, and first of all when a check fails.

## test_programs.md

**Topic:** Programs on the disk image, control panels, real machines
**Covers:** Source of every program (they are not in git), how each behaves with four greys, GEM-View's date problem, XControl and CPX settings, Mega STE speed register, SD card.
**Consult when:** rebuilding or extending the disk image, a program misbehaves, or a question about the user's machines or 16 MHz.
