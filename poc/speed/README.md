GREYSPD: speed of typical GEM drawing, about 25 s. Build:

    podman run --rm --userns=keep-id -v "$PWD":/w -w /w emugrey-emutos m68k-atari-mint-gcc -O2 -s greyspd.c -o GREYSPD.PRG -lgem
