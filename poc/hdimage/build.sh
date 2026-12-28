#!/bin/bash
# Make out/greyhd.img: a 15 MB ACSI disk with one GEM partition holding files/.
# Root sector and FAT recipe as in stlx (tools/mkacsi-image.sh). Usage: ./build.sh [image] [extra EMUDESK.INF]
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); img=${1:-$here/out/greyhd.img}; PATH=$PATH:/sbin:/usr/sbin
mkdir -p "$(dirname "$img")"; w=$(mktemp -d); trap 'rm -rf "${w:?}"' EXIT
emutos=${EMUTOS:-$here/files/AUTO/EMUTOS.PRG}   # EMUTOS=file puts another EmuTOS into AUTO
cp "$emutos" "$w/EMUTOS.PRG"; emutos=$w/EMUTOS.PRG
total=30720
python3 -I - "$img" $total <<'P'
import struct, sys
n = int(sys.argv[2]); s = bytearray(512)
struct.pack_into(">I", s, 0x1c2, n)
struct.pack_into(">B3sII", s, 0x1c6, 1, b"GEM", 1, n - 1)
with open(sys.argv[1], "wb") as f:
    f.write(s); f.truncate(n * 512)
P
mkdosfs -A -F 16 -C "$w/fat" $(((total - 1) / 32 * 32 / 2)) > /dev/null
export MTOOLS_NO_VFAT=1
mmd -i "$w/fat" ::AUTO
# EMUTOS must be the first file in AUTO: it takes over the machine, then runs the rest itself
mcopy -m -i "$w/fat" "$emutos" ::AUTO
for f in "$here"/files/AUTO/*; do [ "$(basename "$f")" = EMUTOS.PRG ] || mcopy -m -i "$w/fat" "$f" ::AUTO; done
for d in "$here"/files/*; do [ "$(basename "$d")" = AUTO ] || mcopy -s -m -i "$w/fat" "$d" ::; done
[ -z "${2:-}" ] || mcopy -i "$w/fat" "$2" ::EMUDESK.INF
dd if="$w/fat" of="$img" bs=512 seek=1 conv=notrunc status=none
# read everything back from the finished image and compare (fsck.fat rejects the Atari-style boot sector)
mkdir "$w/back"
python3 -I - "$img" "$w/part" <<'P'
import sys
with open(sys.argv[1], "rb") as f:
    f.seek(512); open(sys.argv[2], "wb").write(f.read())
P
mcopy -s -i "$w/part" '::*' "$w/back/"
python3 -I - "$here/files" "$w/back" "${2:-}" "$emutos" <<'P'
import os, sys
def tree(r):
    return {os.path.relpath(os.path.join(d, f), r).upper(): open(os.path.join(d, f), "rb").read()
            for d, _, fs in os.walk(r) for f in fs}
a, b = tree(sys.argv[1]), tree(sys.argv[2])
if sys.argv[3]:
    a["EMUDESK.INF"] = open(sys.argv[3], "rb").read()
a["AUTO/EMUTOS.PRG"] = open(sys.argv[4], "rb").read()
bad = sorted(k for k in a.keys() | b.keys() if a.get(k) != b.get(k))
sys.exit("FAILED, these files differ: %s" % bad[:10]) if bad else print(len(a), "files, all read back identical")
P
if [ -n "${PARK_EMUTOS:-}" ]; then     # for installing a hard disk driver: or for a grey ROM: AUTO\EMUTOS.PRX does not start
python3 -I - "$img" <<'P'
import sys
with open(sys.argv[1], "r+b") as f:
    d = f.read()
    if d.count(b"EMUTOS  PRG") != 1:
        sys.exit("FAILED: directory entry not found exactly once")
    f.seek(d.index(b"EMUTOS  PRG")); f.write(b"EMUTOS  PRX")
P
fi
echo "$img"
