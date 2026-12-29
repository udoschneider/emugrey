# Issues for the EmuTOS project

Faults we found in unmodified EmuTOS, one folder each: `ISSUE.md` is the text to send, with a test program and a fix if there is one.
Before sending: check again whether the current source still has the fault, and whether somebody has reported it.
Where: https://github.com/emutos/emutos/issues

| Folder | Fault | Found | In EmuTOS master | Already reported? | Sent | Answer | In our patch |
| --- | --- | --- | --- | --- | --- | --- | --- |
| [mono-vq_color](mono-vq_color/ISSUE.md) | In mono, `vq_color()` says pen 1 was requested as white | 2026-12-29, 1.4 | was in 5428e0d30 of 2026-12-24 | no: all 83 GitHub issues and pull requests, and the SourceForge tracker; the mailing list was not searched | 2026-12-29, [#86](https://github.com/emutos/emutos/issues/86) | **fixed 2026-12-29**, [e970bd4b8](https://github.com/emutos/emutos/commit/e970bd4b847c272124e5b1cab719b0de650b5b5e), slightly rewritten, same idea | yes; drop it when we move to an EmuTOS that has the fix |
