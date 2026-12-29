#!/bin/bash
# Keys: scan code; ^code with Control; :text typed; @n wait n s; al5 au5 ar5 ad5 ai1 = Alt + 5 times an arrow or Insert (EmuTOS moves and clicks the mouse); dbl double click; hold keeps Shift down (pauses the start screen); reg prints the Mega STE speed register to the log; rdown, rup right button; D,l20,u10 drags: Alt+Insert held, 20 times left, 10 times up.
# Environment: LIMIT (seconds, default 90), SCHEME (what to expect), BOOTKEYS (pressed again and again for the first 4 s), CURSOR, REC, MACHINE, MEM (MB).
# Boot a disk image in headless Hatari, send keys, then compare the shown frames with the hidden screen.
# Usage: TOS=rom.img ./run.sh <out dir> <name> <disk image> "<keys>" [seconds before keys] [hatari options]
set -uo pipefail
here=$(cd "$(dirname "$0")" && pwd); r=$(realpath -m "$1"); n=$2; img=$(realpath "$3"); keys=$4; wait=${5:-14}; shift $(($# < 5 ? $# : 5))
mkdir -p "$r"; w=$(mktemp -d); trap 'rm -rf "${w:?}"' EXIT; cd "$w"; cp "$img" hd.img
printf '[Screen]\nszScreenShotDir = %s\n' "$w" > c.ini
( for i in $(seq 50); do [ -p ctl ] && break; sleep .1; done; exec 3>ctl
  [ -n "${BOOTKEYS:-}" ] && for i in $(seq ${BOOTREP:-45}); do for k in $BOOTKEYS; do echo "hatari-event keypress $k" >&3; done; sleep .1; done
  sleep "$wait"
  for k in $keys; do case $k in
      @*) sleep "${k#@}";;
      ^*) for e in "keydown 29" "keypress ${k#^}" "keyup 29"; do echo "hatari-event $e" >&3; sleep .12; done; sleep 1.5;;
      :*) k=${k#:}; for ((i = 0; i < ${#k}; i++)); do c=${k:i:1}; [ "$c" = . ] && c=52; [ "$c" = _ ] && c=57
            echo "hatari-event keypress $c" >&3; sleep .12; done; sleep .3;;
a*) d=${k:1:1}; n=${k:2}; case $d in u) d=72;; d) d=80;; l) d=75;; r) d=77;; i) d=82;; esac
            echo "hatari-event keydown 56" >&3; sleep .1
            for ((i = 0; i < n; i++)); do echo "hatari-event keypress $d" >&3; sleep .06; done
            echo "hatari-event keyup 56" >&3; sleep .2;;
      D,*) echo "hatari-event keydown 56" >&3; sleep .1; echo "hatari-event keydown 82" >&3; sleep .6
            for e in $(tr , ' ' <<< "${k#D,}"); do case $e in u*) d=72;; d*) d=80;; l*) d=75;; r*) d=77;; esac
              for ((i = 0; i < ${e:1}; i++)); do echo "hatari-event keypress $d" >&3; sleep .06; done; done
            sleep .3; echo "hatari-event keyup 82" >&3; sleep .1; echo "hatari-event keyup 56" >&3; sleep .3;;
      hold) echo "hatari-event keydown 42" >&3; sleep .3;;
      reg) echo "hatari-debug m b \$ff8e20-\$ff8e23" >&3; sleep .5;;
      dbl!) echo "hatari-event doubleclick" >&3; sleep .15;;
      dbl) echo "hatari-event doubleclick" >&3; sleep 2;;
      rdown|rup) echo "hatari-event right${k#r}" >&3; sleep .3;;
      *) echo "hatari-event keypress $k" >&3; sleep .7;;
    esac; done
  echo "hatari-option --fast-forward off" >&3; sleep 1
  echo "hatari-shortcut recanim" >&3; sleep ${REC:-1}; echo "hatari-shortcut recanim" >&3; sleep .5
  echo "hatari-debug savebin $w/m.bin $([ "${SCHEME:-2}" = 1 ] && printf '$%x 32000' $((${MEM:-4} * 1048576 - 32768)) || printf '$%x 64000' $((${MEM:-4} * 1048576 - 64768)))" >&3; sleep .5
  echo "hatari-shortcut screenshot" >&3; sleep .5; echo "hatari-shortcut quit" >&3 ) &
SDL_VIDEODRIVER=dummy SDL_AUDIODRIVER=dummy timeout "${LIMIT:-90}" hatari --configfile c.ini --machine "${MACHINE:-ste}" --memsize "${MEM:-4}" \
  --monitor mono --tos "${TOS:?path of a TOS image}" --acsi 0="$w/hd.img" --sound off --statusbar off --drive-led off \
  --confirm-quit off --fast-forward on --frameskips 0 --cmd-fifo ctl --avi-vcodec bmp --avi-fps 71 \
  --avi-file "$w/cap.avi" "$@" > "$r/$n.log" 2>&1 < /dev/null
wait
ffmpeg -v error -y -i cap.avi -f rawvideo -pix_fmt gray -fps_mode passthrough raw 2>> "$r/$n.log"
[ -n "${KEEP_IMG:-}" ] && cp hd.img "$r/$n.img"
[ -n "${KEEP_RAW:-}" ] && cp raw "$r/$n.raw"
echo "== $n: $(python3 -I "$here/check.py" raw m.bin "$w/p.pgm" "${CURSOR:-}" "${SCHEME:-2}" 2>&1)"; e=$?
ffmpeg -v error -y -i p.pgm "$r/$n.png" 2>> "$r/$n.log"; cp grab0001.png "$r/$n-frame.png" 2>/dev/null
for b in p.pgm.bad*; do [ -f "$b" ] && cp "$b" "$r/$n-${b#p.pgm.}.pgm"; done; exit $e
