/*
 * GREYSPD - how fast does GEM draw? For comparing versions of the grey mode.
 * Every test repeats one kind of drawing for about 3 seconds. The figures go to the screen and
 * to GREYSPD.TXT next to the program. Started as GREYSPD.PRG; ends with a key press,
 * or at once if a file GREYSPD.AUT exists.
 */
#include <gem.h>
#include <mint/osbind.h>
#include <stdio.h>
#include <string.h>

#define SECONDS 3
#define TESTS   8

static short vh, wx, wy;
static short cw, ch, bw, bh;

static long read_ticks(void)
{
    return *(volatile long *)0x4ba;
}
#define ticks() Supexec(read_ticks)

static void color_box(short x1, short y1, short x2, short y2, short color)
{
    short p[4];
    p[0] = x1; p[1] = y1; p[2] = x2; p[3] = y2;
    vsf_color(vh, color);
    vr_recfl(vh, p);
}

static void t_text(int n)               /* a line of 60 characters */
{
    char s[64];
    memset(s, 'A' + n % 26, 60);
    s[60] = 0;
    v_gtext(vh, 40, 40 + n % 20 * 16, s);
}

static void t_outline(int n)            /* outline of a large window */
{
    short p[10], d = n % 8;
    p[0] = p[6] = p[8] = 40 + d;
    p[1] = p[3] = p[9] = 40 + d;
    p[2] = p[4] = 590 - d;
    p[5] = p[7] = 380 - d;
    vsl_color(vh, n & 1);
    v_pline(vh, 5, p);
}

static void t_box(int n)                /* filled box of 64x48 */
{
    short x = 20 + n % 8 * 70, y = 40 + n / 8 % 6 * 55;
    color_box(x, y, x + 63, y + 47, n % 4);
}

static void t_scroll(int n)             /* whole width, up by one text line */
{
    MFDB screen;
    short p[8];
    char s[64];
    memset(&screen, 0, sizeof(screen));
    p[0] = 0;   p[1] = 32;  p[2] = wx;  p[3] = 383;
    p[4] = 0;   p[5] = 16;  p[6] = wx;  p[7] = 367;
    vro_cpyfm(vh, S_ONLY, p, &screen, &screen);
    memset(s, 'A' + n % 26, 60);
    s[60] = 0;
    v_gtext(vh, 8, 368 + 13, s);
}

static void t_mouse(int n)              /* change of the pointer's shape */
{
    graf_mouse(n & 1 ? ARROW : POINT_HAND, 0);
}

static void t_dialog(int n)             /* dialog with 8 texts and 2 buttons */
{
    static OBJECT o[11];
    static char *t[10] = { "First line of text", "Second line of text", "Third line of text",
        "Fourth line of text", "Fifth line of text", "Sixth line of text", "Seventh line of text",
        "Eighth line of text", "OK", "Cancel" };
    int i;
    for (i = 0; i < 11; i++) {
        o[i].ob_next = i == 10 ? 0 : i + 1;
        o[i].ob_head = o[i].ob_tail = -1;
        o[i].ob_type = i == 0 ? G_BOX : i < 9 ? G_STRING : G_BUTTON;
        o[i].ob_flags = i == 10 ? OF_LASTOB : OF_NONE;
        o[i].ob_state = i == 0 ? OS_OUTLINED : OS_NORMAL;
        o[i].ob_x = i < 10 ? 16 : 120;
        o[i].ob_y = i < 9 ? i * 18 : 180;
        o[i].ob_width = i < 9 ? 240 : 80;
        o[i].ob_height = 16;
        if (i)
            o[i].ob_spec.free_string = t[i - 1];
    }
    o[0].ob_next = -1; o[0].ob_head = 1; o[0].ob_tail = 10;
    o[0].ob_spec.index = 0x00021100L;
    o[0].ob_x = 160 + n % 2 * 16; o[0].ob_y = 80;
    o[0].ob_width = 272; o[0].ob_height = 208;
    objc_draw(o, 0, 8, 0, 0, wx + 1, wy + 1);
}

static void t_console(int n)            /* 60 characters, cursor on, no scrolling */
{
    char s[80];
    s[0] = 27; s[1] = 'Y'; s[2] = 32 + 3 + n % 18; s[3] = 32;
    memset(s + 4, 'a' + n % 26, 60);
    s[64] = 0;
    Cconws(s);
}

static void t_conscroll(int n)          /* a new line at the bottom */
{
    (void)n;
    Cconws("\033Y8 \r\nscrolling");
}

static const struct { const char *name; void (*run)(int); int hide; } test[TESTS] = {
    { "Text line, 60 characters", t_text, 1 },
    { "Outline of a big window ", t_outline, 1 },
    { "Filled box 64x48        ", t_box, 1 },
    { "Scroll one text line    ", t_scroll, 1 },
    { "Change mouse pointer    ", t_mouse, 0 },
    { "Dialog                  ", t_dialog, 1 },
    { "Console, 60 characters  ", t_console, 1 },
    { "Console, scroll         ", t_conscroll, 1 },
};

int main(void)
{
    static char line[TESTS + 1][80];
    short in[11] = { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2 }, out[57], p[4];
    long t0, t, x;
    int i, n, automatic;
    FILE *f;

    if (appl_init() < 0)
        return 1;
    vh = graf_handle(&cw, &ch, &bw, &bh);
    v_opnvwk(in, &vh, out);
    wx = out[0]; wy = out[1];
    automatic = Fsfirst("GREYSPD.AUT", 0) == 0;
    if (wx != 639 || wy != 399) {
        form_alert(1, "[1][GREYSPD needs 640x400.][ Quit ]");
        return 1;
    }
    sprintf(line[0], "Colours: %d", out[13]);
    p[0] = p[1] = 0; p[2] = wx; p[3] = wy;
    vs_clip(vh, 1, p);
    vsf_interior(vh, FIS_SOLID);
    graf_mouse(ARROW, 0);
    for (i = 0; i < TESTS; i++) {
        if (test[i].hide)
            v_hide_c(vh);
        color_box(0, 0, wx, wy, 0);
        if (i >= 6)
            Cconws("\033E\033e");
        for (t0 = ticks(); (t = ticks()) == t0; )
            ;
        t0 = t;
        for (n = 0; (t = ticks() - t0) < SECONDS * 200L; n++)
            test[i].run(n);
        if (i >= 6)
            Cconws("\033f");
        if (test[i].hide)
            v_show_c(vh, 1);
        x = (n * 2000L + t / 2) / t;
        sprintf(line[i + 1], "%s %4ld.%ld per second", test[i].name, x / 10, x % 10);
    }
    graf_mouse(ARROW, 0);
    v_hide_c(vh);
    color_box(0, 0, wx, wy, 0);
    f = fopen("GREYSPD.TXT", "w");
    for (i = 0; i <= TESTS; i++) {
        v_gtext(vh, 40, 60 + i * 24, line[i]);
        if (f)
            fprintf(f, "%s\r\n", line[i]);
    }
    if (f)
        fclose(f);
    v_gtext(vh, 40, 60 + (TESTS + 1) * 24, "Press a key.");
    v_show_c(vh, 1);
    if (!automatic)
        evnt_keybd();
    v_clsvwk(vh);
    appl_exit();
    return 0;
}
