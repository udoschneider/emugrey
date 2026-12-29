/*
 * vqcol.c - print what vq_color() returns for pens 0 and 1
 * Build: m68k-atari-mint-gcc -O2 -s vqcol.c -o VQCOL.PRG -lgem
 */
#include <gem.h>
#include <stdio.h>
#include <mint/osbind.h>

int main(void)
{
    short in[11], out[57], handle, i, flag, rgb[3];

    appl_init();
    handle = graf_handle(&i, &i, &i, &i);
    for (i = 0; i < 10; i++)
        in[i] = 1;
    in[10] = 2;
    v_opnvwk(in, &handle, out);
    graf_mouse(M_OFF, 0);
    printf("\033E\r\ncolours: %d\r\n\r\n", out[13]);
    for (flag = 0; flag < 2; flag++)
        for (i = 0; i < 2; i++) {
            vq_color(handle, i, flag, rgb);
            printf("pen %d, %s: %d %d %d\r\n", i, flag ? "actual   " : "requested", rgb[0], rgb[1], rgb[2]);
        }
    fflush(stdout);
    Crawcin();
    graf_mouse(M_ON, 0);
    v_clsvwk(handle);
    appl_exit();
    return 0;
}
