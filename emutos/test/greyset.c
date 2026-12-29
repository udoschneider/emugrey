/*
 * GREYSET - test for switching the pattern through the EGry cookie. Shows the four levels and text, then waits for keys:
 *   2 6 7 built in; 3 5 supplied; b a table that gives pixels to two screens (all of 5, with 6 on top)
 *   x wrong calls, which must all fail and change nothing; l switch to 6 while the VDI draws into other memory
 *   t time for a switch to 2 and to 6, average of 10, in ms
 *   m switch again and again until the next key, which is then used; q quit
 * The line at the bottom shows the pattern before and after, and the last result.
 */
#include <gem.h>
#include <mint/osbind.h>
#include <mint/cookie.h>
#include <stdio.h>
#include "../emugrey.h"
#include "../greyextra.h"

static EMUGREY *grey;
static short vh;
static long arg_pattern;
static const unsigned short *arg_table;
static unsigned short bad[64][8];
static long loops;

static long read_ticks(void) { return *(volatile long *)0x4ba; }      /* 200 per second */
static long call(void) { return grey->set(arg_pattern, arg_table); }

static long set(long pattern, const void *table)
{
    arg_pattern = pattern; arg_table = table;
    return Supexec(call);
}

static void box(short x1, short y1, short x2, short y2, short color)
{
    short p[4] = { x1, y1, x2, y2 };
    vsf_color(vh, color);
    vr_recfl(vh, p);
}

static void show(const char *what, int before, long result)
{
    char s[80];
    sprintf(s, "%-8s before %3d, now %3d, result %2ld, loops %3ld   ", what, before, grey->pattern, result, loops);
    v_gtext(vh, 40, 380, s);
}

static long wrong_calls(void)           /* number of calls that did not fail */
{
    static const long numbers[] = { -1, 0, 1, 3, 5, 8, 255, 32768L, 65538L, 0x10006L };
    long n = 0;
    unsigned i;
    for (i = 0; i < sizeof numbers / sizeof *numbers; i++)
        n += set(numbers[i], grey_tile) != -1;
    n += set(256, 0) != -1;
    n += set(256, (const char *)grey_tile + 1) != -1;
    return n;
}

int main(void)
{
    static const short pens[4] = { 0, 3, 2, 1 };
    short in[11], out[57], i, j, before;
    long value = 0, r = 0;
    int key;

    appl_init();
    for (i = 0; i < 10; i++) in[i] = 1;
    in[10] = 2;
    vh = graf_handle(&i, &i, &i, &i);
    v_opnvwk(in, &vh, out);
    graf_mouse(ARROW, 0);
    v_hide_c(vh);
    vswr_mode(vh, 1); vsf_interior(vh, 1); vsf_perimeter(vh, 0);
    box(0, 0, 639, 399, 0);
    for (i = 0; i < 4; i++) {
        box(i * 160, 0, i * 160 + 159, 99, pens[i]);
        for (j = 0; j < 40; j++)
            box(i * 160 + j * 4, 100 + j, i * 160 + j * 4 + 1, 300 - j, pens[(i + j) & 3]);
    }
    if (Getcookie(EMUGREY_COOKIE, &value) != C_FOUND) {
        v_gtext(vh, 40, 340, "no EGry cookie");
        v_show_c(vh, 0);
        Crawcin();
        goto end;
    }
    grey = (EMUGREY *)value;
    {
        char s[80];
        sprintf(s, "EGry: version %d, pattern %d, builtin $%lx", grey->version, grey->pattern, grey->builtin);
        v_gtext(vh, 40, 340, s);
    }
    v_show_c(vh, 0);
    for (i = 0; i < 64; i++)
        for (j = 0; j < 8; j++)
            bad[i][j] = j < 4 ? grey_random[i][j] : grey_random[i][j] | grey_random[i][j - 4];

    key = Crawcin() & 0xff;
    while (key != 'q') {
        int next = 0;
        char what[2] = { key, 0 };
        before = grey->pattern;
        switch (key) {
        case '2': case '6': case '7': r = set(key - '0', 0); break;
        case '3': r = set(259, grey_tile); break;
        case '5': r = set(261, grey_random); break;
        case 'b': r = set(300, bad); break;
        case 'x': r = wrong_calls(); break;
        case 'l': {
            void *old = Logbase(), *mem = (void *)Malloc(64000L);
            Setscreen(mem, -1L, -1);
            r = set(6, 0);
            Setscreen(old, -1L, -1);
            Mfree(mem);
            break; }
        case 't': {
            long t0 = Supexec(read_ticks), t1;
            char s[80];
            for (i = 0; i < 10; i++) r = set(2, 0);
            t1 = Supexec(read_ticks);
            for (i = 0; i < 10; i++) r = set(6, 0);
            sprintf(s, "ms per switch: %ld to 2, %ld to 6", (t1 - t0) / 2, (Supexec(read_ticks) - t1) / 2);
            v_gtext(vh, 40, 360, s);
            break; }
        case 'm': {
            static const short order[] = { 6, 3, 7, 2, 5 };
            for (loops = 0; !Cconis(); loops++) {
                short n = order[loops % 5];
                r |= set(n == 3 || n == 5 ? n + 256 : n, n == 3 ? grey_tile : grey_random);
            }
            next = Crawcin() & 0xff;
            break; }
        }
        show(what, before, r);
        key = next ? next : (int)(Crawcin() & 0xff);
    }
end:
    v_clsvwk(vh);
    appl_exit();
    return 0;
}
