---
type: code
refinement_state: raw
summary: |
  MagiC loads its VDI screen driver from disk, so the four greys could be a replacement `MFA2.SYS`, probably with little or
  no kernel change. Read in the sources only, nothing built. First step would be a small prototype in Hatari.
---

# Four greys in MagiC, as a loadable screen driver

| Stage   | Date       |
| ------- | ---------- |
| Thought | 2026-12-30 |

## 2026-12-30: Initial thought

Udo asked whether the EmuTOS work can go into the MagiC sources. From reading them (commit `e2f6571`): yes, it looks possible.
**Nothing was built or run, and the idea is not sparred yet.** Udo's decision: keep it as a thought for now.

Paths below are relative to `MagiC/KERNEL/` in that repository.

**Why it fits**

- `load_ATARI_driver()` (`VDI/SRC/MAGICVDI.2/INIT_RES.C`) loads `GEMSYS\MFA2.SYS` in ST high resolution. A driver of ours could
  take its place; restoring the original file switches back.
- VDI, console and AES take the number of planes from the Line-A variable or from the VDI. The driver's init function could set
  2 planes and 160 bytes per line. `v_opnwk` compares the driver's planes with that variable, so both must say 2.
- `OFF004IP.OSD` already draws in the format of our hidden screen: 2 interleaved planes, address from `v_bas_ad`.
- Every workstation has a table of drawing functions (`p_fbox`, `p_line`, `p_textblt`, `p_bitblt`, ...). `wk_defaults`
  (`CONTROL.S`) calls the screen driver's `wk_init` last, so it can wrap them: draw, then rebuild the area.
- The mouse pointer is drawn and removed through replaceable vectors (`mouse_tab`).

**What carries over:** merge routine, patterns, mask tables, area list, `EGry` cookie, and with it probably the accessory.
**New:** the glue. MagiC passes parameters in registers and has its own driver header. `MFA4.S` is the model to start from.

**The harder parts**

| Part | Problem |
| --- | --- |
| Console (`DOS.S`) | writes straight to the screen, and `con_state` is set back to the built-in routine after escape sequences; the likeliest place for a kernel change |
| Screen switch | `int_vbl` skips its work while `vblsem` is locked, so the driver must hook in before it |
| XBIOS | `Setpalette` and `Setcolor` reach the hardware and could invert the picture; `Physbase` returns a visible screen; `Setscreen` with a resolution loads the driver again |
| Memory | about 172 KB, allocated at start; the visible screens must start at multiples of 256 on an ST |
| Speed | unknown. Rebuilding after every single drawing function may cost more than our collecting per VDI call |

**Licence:** ours is GPL 2 or later, MagiC is GPL 3. Ours can go in; MagiC code cannot go into the EmuTOS patch.

**Building:** the kernel uses old Atari tools. A separate driver can probably be built with our cross-compiler; not tried.

**First step when taken up:** a prototype `MFA2.SYS` in Hatari with pattern 2, wrapped drawing functions, pointer and screen
switch, but no console. It succeeds if the MagiC desktop shows four stable greys; then measure the speed.

**Open questions**

- Who would use it: does Udo run MagiC on the SM124, or is it for others?
- Would Andreas Kromke accept it, or is it a separate download?

## References

- https://gitlab.com/AndreasK/Atari-Mac-MagiC-Sources (`MagiC/KERNEL/VDI/README.TXT` explains the driver names)
- `project/reference/grey_screen_driver.md`
