GREYSPD: speed of typical GEM drawing, about 25 s. Build:

    podman run --rm --userns=keep-id -v "$PWD":/w -w /w emugrey-emutos m68k-atari-mint-gcc -O2 -s greyspd.c -o GREYSPD.PRG -lgem

GREYOVL: overlapping windows (raise, send back, move, redraw) and VDI calls with many separate parts, about 70 s at 8 MHz. Build:

    podman run --rm --userns=keep-id -v "$PWD":/w -w /w emugrey-emutos m68k-atari-mint-gcc -O2 -Wall -s greyovl.c -o GREYOVL.PRG -lgem
