#!/bin/bash
# Run every method in headless Hatari, pause after some steps, compare the frames with check.py and
# keep a screenshot of the running program. Usage: TOS=rom.img ./test.sh [machine, default ste] [methods, default "1 2 3 4 5"]
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); m=${1:-ste}; r=$here/out/test-$m; mkdir -p "$r"
one() {
  w=$(mktemp -d); cd "$w"; printf '[Screen]\nszScreenShotDir = %s\n' "$w" > c.ini
  ( for i in $(seq 50); do [ -p ctl ] && break; sleep .1; done; exec 3>ctl
    k() { echo "hatari-event keydown $1" >&3; sleep .1; echo "hatari-event keyup $1" >&3; sleep .2; }
    sleep 8; k "$1"; sleep 7.3; echo "hatari-shortcut screenshot" >&3; k p; sleep .5
    echo "hatari-shortcut recanim" >&3; sleep 1.5; echo "hatari-shortcut recanim" >&3; sleep .3; k q; sleep 1
    echo "hatari-shortcut quit" >&3 ) &
  SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy timeout 45 hatari --configfile c.ini --machine "$m" --memsize 4 \
    --monitor mono --tos "${TOS:?path of a TOS image}" --harddrive "$here/out/disk" --auto 'C:\SCROLL4.PRG' --sound off \
    --statusbar off --drive-led off --confirm-quit off --fast-forward off --frameskips 0 --cmd-fifo ctl \
    --avi-vcodec bmp --avi-fps 71 --avi-file "$w/cap.avi" > log 2>&1 < /dev/null
  wait; cp grab0001.png "$r/$1.png" 2>/dev/null
  ffmpeg -v error -y -i cap.avi -f rawvideo -pix_fmt gray -fps_mode passthrough raw
  python3 -I "$here/check.py" raw "$here/out/rows.bin" "$1"; e=$?; rm -rf "$w"; return $e
}
pids=(); for k in ${2:-1 2 3 4 5}; do one $k & pids+=($!); done
e=0; for p in "${pids[@]}"; do wait "$p" || e=1; done; exit $e
