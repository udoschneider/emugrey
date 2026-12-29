#!/bin/bash
# Pack the release files into out/release/<version>/. First build out/{rom,prg}-{us,uk,de} (see README.md) and the
# test floppies ../testdisk/out/emugrey-test-{us,uk,de}.st from the same programs, and commit: the source is taken from HEAD.
# Usage: ./release.sh 0.2
set -euo pipefail
cd "$(dirname "$0")"; v=$1; o=$PWD/out/release/$v; w=$(mktemp -d); trap 'rm -rf "${w:?}"' EXIT
rm -rf "${o:?}"; mkdir -p "$o"
git -C src diff | cmp - patches/0001-grey-screen.patch   # the ROMs must match the published patch
# complete source: EmuTOS 1.4 with the patch applied
s=emugrey-$v-source; git -C src archive --prefix="$s/" VERSION_1_4 | tar x -C "$w"
patch -s -d "$w/$s" -p1 < patches/0001-grey-screen.patch
# our own programs on the test floppy: accessory and viewer
git -C .. diff --quiet HEAD -- accessory testdisk emutos poc/hdimage/mkximg.py   # commit first
git -C .. archive --prefix="$s/emugrey/" HEAD LICENSE accessory testdisk emutos/emugrey.h emutos/greyextra.h \
  emutos/mktables.py poc/hdimage/mkximg.py | tar x -C "$w"
{ echo "EmuGrey $v: EmuTOS 1.4 with a four-grey mode for the SM124. Unofficial, not from the EmuTOS team."
  echo "https://github.com/udoschneider/emugrey - GNU GPL, version 2 or later, see doc/license.txt"; echo
  echo "Changed or added on 2026-12-28 and 2026-12-29 by Udo Schneider:"
  sed -n 's,^+++ b/,  ,p' patches/0001-grey-screen.patch; echo
  echo "Build with the m68k-atari-mint GCC 4.6.4 (container: emutos/Containerfile in the repository):"
  echo '  make 256 UNIQUE=us "DEF=-DCONF_WITH_GREY_SCREEN=1 -DALWAYS_SHOW_INITINFO=1 -DCONF_WITH_NOVA=0"'
  echo '  make prg UNIQUE=us DEF=-DCONF_WITH_GREY_SCREEN=1'
  echo; echo "The folder emugrey/ has the accessory, the picture viewer and the script for the test floppy; see the README.md files there."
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
for c in de uk us; do   # test floppies; they must hold the same program as the auto package
  f=../testdisk/out/emugrey-test-$c.st; mcopy -i "$f" ::AUTO/EMUTOS.PRG "$w/check-$c"; cmp "$w/check-$c" "out/prg-$c/emutos$c.prg"
  for p in accessory/EMUGREY.ACC testdisk/GREYVIEW.PRG; do mcopy -o -i "$f" "::${p#*/}" "$w/check"; cmp "$w/check" "../$p"; done
  cp "$f" "$o/emugrey-$v-testdisk-$c.st"
done
(cd "$o" && sha256sum -- * > SHA256SUMS.txt && cat SHA256SUMS.txt)
