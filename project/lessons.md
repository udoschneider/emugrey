# Lessons Learned

> Orphan entries that didn't cluster into a dedicated reference doc. Each of these either stands alone, or is waiting for companion lessons to justify extraction. Once a group of lessons shares a topic, promote them into a reference doc and leave a pointer here.

Run `/prune-lessons` periodically to triage entries into references, code comments, or the bin.

Entries are grouped under a topic heading (`## Development Environment`, `## Testing`, …) and each lesson is an `###` heading phrased as the takeaway, not the symptom:

### A one-line title stating the rule, not the incident

The body explains what happened, why the obvious reading was wrong, and what to do instead. Keep the concrete detail — the specific error text, the exact command — because that is what makes the lesson findable later.

## Testing in Hatari

### Check which build is on the test disk before blaming the code

Patterns 6 and 7 seemed wrong after scrolling Texel: about 1300 wrong pixels, on every run. The disk had an older
`EMUTOS.PRG` without a start choice, because a scratch copy of the image builder ignored `EMUTOS=`. Few wrong pixels looked
like a local fault, but the sheet simply has few grey pixels. Compare the file on the disk with the build
(`mcopy` it out, then `cmp`), and read the pattern from the frames before looking for a bug.

### A ROM built today starts the STE's clock today

EmuTOS sets a clock without a valid time to its build date. GEM-View 3.18 opened a GIF with the official ROM (June 2025)
and refused it with ours (December 2026), which looked like a fault in our ROM. An unchanged EmuTOS built the same day
settled it. When two ROMs behave differently, build the unchanged source first and compare.
