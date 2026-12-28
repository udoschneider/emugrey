#!/bin/bash
# Build EmuTOS from src/ in the emugrey-emutos container (see Containerfile).
# Usage: ./build.sh <out dir> [country, default de] [target: prg (default), flop or 256 (ROM)] [extra make arguments]
# Grey mode: ./build.sh out/grey de prg DEF=-DCONF_WITH_GREY_SCREEN=1
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd); out=$(realpath -m "$1"); c=${2:-de}; t=${3:-prg}; shift $(($# < 3 ? $# : 3))
w=$(mktemp -d); trap 'rm -rf "${w:?}"' EXIT; mkdir -p "$out"
cp -r "$here/src/." "$w"
podman run --rm --userns=keep-id -v "$w":/w -w /w -e HOME=/tmp emugrey-emutos \
  make -j"$(nproc)" "$t" UNIQUE="$c" "$@" > "$out/build.log" 2>&1 || { grep -E ': error|: Error|\*\*\*|undefined' "$out/build.log" | head -20; exit 1; }
grep -E ': warning:' "$out/build.log" || true
case $t in flop) f=emutos$c.st;; 256) f=etos256$c.img;; *) f=emutos$c.prg;; esac
cp "$w/$f" "$w/emutos.map" "$out/" 2>/dev/null || cp "$w/$f" "$out/"; ls -l "$out/$f"
