#!/bin/bash
# Build the 720 KB test floppy. Only our own files and EmuTOS go on it.
# Usage: ./build.sh <out.st> <emutosXX.prg, built with the grey mode>
set -euo pipefail
o=$(realpath -m "$1"); prg=$(realpath "$2"); cd "$(dirname "$0")"
w=$(mktemp -d); trap 'rm -rf "${w:?}"' EXIT; export MTOOLS_NO_VFAT=1
python3 -I ../poc/hdimage/mkximg.py "$w/GREY4.IMG"; python3 -I ../poc/hdimage/mkximg.py "$w/GREY2.IMG" 2
python3 -I - "$w" README.TXT LIESMICH.TXT ../LICENSE=LICENSE.TXT <<'P'
import sys                      # Atari line ends and umlauts
st = {ord(a): bytes([b]).decode("latin1") for a, b in zip("äöüÄÖÜß", b"\x84\x94\x81\x8e\x99\x9a\x9e")}
for f in sys.argv[2:]:
    src, _, dst = f.partition("=")
    t = open(src, encoding="utf-8").read(); assert max(map(len, t.split("\n"))) < 80, src
    open(f"{sys.argv[1]}/{dst or src}", "wb").write(t.translate(st).replace("\n", "\r\n").encode("latin1"))
P
mkdir -p "$(dirname "$o")"; rm -f "$w/d.st"; mformat -C -i "$w/d.st" -f 720 -v EMUGREY ::
mmd -i "$w/d.st" ::AUTO; mcopy -i "$w/d.st" "$prg" ::AUTO/EMUTOS.PRG
mcopy -i "$w/d.st" ../accessory/EMUGREY.ACC GREYVIEW.PRG "$w"/*.IMG "$w"/*.TXT ::
mv "$w/d.st" "$o"; mdir -/ -i "$o" ::
