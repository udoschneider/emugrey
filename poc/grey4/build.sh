#!/bin/bash
# Build GREY4.PRG, GREY4.DAT, previews and a 720 KB floppy (.st and .msa) in out/.
# Uses the stlx container image and toolchain volume.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
out=$here/out
mkdir -p "$out/disk"
python3 -I "$here/mkgrey.py" "$out" & gen=$!
podman run --rm --userns=keep-id -v "$here:/src:ro" -v "$out:/out" \
  -v stlx-xtools:/home/build/x-tools:ro "${STLX_IMAGE:-stlx-build}" bash -ec '
    c=m68k-atarist-uclinux-uclibc-
    ${c}gcc -m68000 -c /src/grey4.S -o /out/grey4.o
    ${c}ld.real -T /src/prg.ld -q --no-warn-rwx-segments -o /out/grey4.elf /out/grey4.o
    ! ${c}readelf -r /out/grey4.elf | grep "R_68K_32\b"'
python3 -I "$here/mkprg.py" "$out/grey4.elf" "$out/disk/GREY4.PRG"
wait "$gen"
mv "$out/GREY4.DAT" "$out/disk/"
rm -f "$out/grey4.st"
mformat -C -f 720 -i "$out/grey4.st" ::
mcopy -i "$out/grey4.st" "$out/disk/GREY4.PRG" "$out/disk/GREY4.DAT" ::
rm -f "$out/grey4.msa"
hmsa "$out/grey4.st" "$out/grey4.msa"
ls -l "$out" "$out/disk"
