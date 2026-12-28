#!/bin/bash
# Run GREY4.PRG in headless Hatari, switch through the schemes and check every
# displayed frame. Usage: TOS=rom.img ./test.sh [hatari machine, default st]
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
m=${1:-st}
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
mkfifo "$w/ctl"
python3 -I "$here/check.py" drive "$w/ctl" & drv=$!
rm -f "$w/ctl"
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy timeout 60 hatari --machine "$m" --memsize 1 --monitor mono \
  --tos "${TOS:?path of a TOS image}" --harddrive "$here/out/disk" --auto 'C:\GREY4.PRG' \
  --sound off --statusbar off --drive-led off --confirm-quit off --fast-forward off --cmd-fifo "$w/ctl" \
  --avirecord --avi-vcodec bmp --avi-fps 71 --avi-file "$w/cap.avi" --run-vbls 1150 > "$w/log" 2>&1 </dev/null || { tail "$w/log"; exit 1; }
wait "$drv" || true
ffmpeg -v error -i "$w/cap.avi" -f rawvideo -pix_fmt gray -fps_mode passthrough "$w/raw"
python3 -I "$here/check.py" frames "$w/raw" "$here/out/disk/GREY4.DAT"
