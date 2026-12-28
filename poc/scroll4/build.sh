#!/bin/bash
# Build SCROLL4.PRG and a 720 KB floppy (.st and .msa) in out/. Same toolchain as ../grey4.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); g=$here/../grey4; out=$here/out
mkdir -p "$out/disk"
python3 -I "$here/mkrows.py" "$out/rows.bin"
podman run --rm --userns=keep-id -v "$here:/src:ro" -v "$g:/g:ro" -v "$out:/out" \
  -v stlx-xtools:/home/build/x-tools:ro "${STLX_IMAGE:-stlx-build}" bash -ec '
    c=m68k-atarist-uclinux-uclibc-
    ${c}gcc -m68000 -c /src/scroll4.S -o /out/scroll4.o
    ${c}ld.real -T /g/prg.ld -q --no-warn-rwx-segments -o /out/scroll4.elf /out/scroll4.o
    ! ${c}readelf -r /out/scroll4.elf | grep "R_68K_32\b"'
python3 -I "$g/mkprg.py" "$out/scroll4.elf" "$out/disk/SCROLL4.PRG"
rm -f "$out/scroll4.st" "$out/scroll4.msa"
mformat -C -f 720 -i "$out/scroll4.st" ::
mcopy -i "$out/scroll4.st" "$out/disk/SCROLL4.PRG" ::
hmsa "$out/scroll4.st" "$out/scroll4.msa"
ls -l "$out" "$out/disk"
