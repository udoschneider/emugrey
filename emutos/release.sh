#!/bin/bash
# Pack the release files into out/release/<version>/. First build out/{rom,prg}-{us,uk,de} (see README.md).
# Usage: ./release.sh 0.1.1
set -euo pipefail
cd "$(dirname "$0")"; v=$1; o=$PWD/out/release/$v; w=$(mktemp -d); trap 'rm -rf "${w:?}"' EXIT
rm -rf "${o:?}"; mkdir -p "$o"
git -C src diff | cmp - patches/0001-grey-screen.patch   # the ROMs must match the published patch
# complete source: EmuTOS 1.4 with the patch applied
s=emugrey-$v-source; git -C src archive --prefix="$s/" VERSION_1_4 | tar x -C "$w"
patch -s -d "$w/$s" -p1 < patches/0001-grey-screen.patch
{ echo "EmuGrey $v: EmuTOS 1.4 with a four-grey mode for the SM124. Unofficial, not from the EmuTOS team."
  echo "https://github.com/udoschneider/emugrey - GNU GPL, version 2 or later, see doc/license.txt"; echo
  echo "Changed or added on 2026-12-28 by Udo Schneider:"
  sed -n 's,^+++ b/,  ,p' patches/0001-grey-screen.patch; echo
  echo "Build with the m68k-atari-mint GCC 4.6.4 (container: emutos/Containerfile in the repository):"
  echo '  make 256 UNIQUE=us "DEF=-DCONF_WITH_GREY_SCREEN=1 -DALWAYS_SHOW_INITINFO=1 -DCONF_WITH_NOVA=0"'
  echo '  make prg UNIQUE=us DEF=-DCONF_WITH_GREY_SCREEN=1'
} > "$w/$s/EMUGREY.txt"
tar czf "$o/$s.tar.gz" --owner=0 --group=0 -C "$w" "$s"
rom() { # name, countries
  d=emugrey-$v-rom-$1; mkdir "$w/$d"; cp ../LICENSE "$w/$d/LICENSE.txt"; cp release-rom.txt "$w/$d/README.txt"
  for c in $2; do python3 -I - "out/rom-$c/etos256$c.img" "$w/$d/emugrey-$c" <<'P'
import sys
d = open(sys.argv[1], "rb").read(); assert len(d) == 262144
for name, part in ((".img", d), ("-even.bin", d[::2]), ("-odd.bin", d[1::2])):
    open(sys.argv[2] + name, "wb").write(part)
P
  done; (cd "$w" && python3 -I -m zipfile -c "$o/$d.zip" "$d/"); }
auto() { # name, countries
  d=emugrey-$v-auto-$1; mkdir "$w/$d"; cp ../LICENSE "$w/$d/LICENSE.txt"; cp release-auto.txt "$w/$d/README.txt"
  for c in $2; do t=$w/$d; [ "$2" = "$c" ] || t=$t/${c^^}; mkdir -p "$t"; cp "out/prg-$c/emutos$c.prg" "$t/EMUTOS.PRG"; done
  (cd "$w" && python3 -I -m zipfile -c "$o/$d.zip" "$d/"); }
rom en "us uk"; rom de de; auto en "us uk"; auto de de
(cd "$o" && sha256sum -- * > SHA256SUMS.txt && cat SHA256SUMS.txt)
