/*
 * GREYOVL - drawing that changes many separate places: overlapping windows, and VDI calls with
 * many parts. For comparing versions of the grey mode; GREYSPD has the simple cases.
 * Window tests run for about 3 seconds, at least once round all windows; the others have a fixed
 * number of steps and the same random numbers in every run, so that all versions draw the same. The figures
 * (milliseconds for one step) go to the screen and to GREYOVL.TXT next to the program.
 * Ends with a key press, or at once if a file GREYOVL.AUT exists.
 */
#include <gem.h>
#include <mint/osbind.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define SECONDS 3
#define WINDOWS 5
#define KIND    (NAME | CLOSER | FULLER | MOVER | SIZER | UPARROW | DNARROW | VSLIDE)

static short vh, wx, wy;
static short win[WINDOWS], order[WINDOWS];      /* order[0] is the window at the back */
static short pts[1024];
static long redraws;

static long read_ticks(void)
{
    return *(volatile long *)0x4ba;
}
#define ticks() Supexec(read_ticks)

static unsigned long seed;                      /* set for every step */

static short rnd(short n)
{
    seed = seed * 1103515245UL + 12345;
    return (short)((seed >> 16) % n);
}

static void box(short x1, short y1, short x2, short y2, short color)
{
    short p[4];
    p[0] = x1; p[1] = y1; p[2] = x2; p[3] = y2;
    vsf_color(vh, color);
    vr_recfl(vh, p);
}

/* ---- windows: even ones show text, odd ones a drawing ---- */

static void contents(short nr, const GRECT *w, const GRECT *clip)
{
    static const char text[] = "The quick brown fox jumps over the lazy dog, again and again and again.";
    short p[4], i;

    p[0] = clip->g_x; p[1] = clip->g_y;
    p[2] = clip->g_x + clip->g_w - 1; p[3] = clip->g_y + clip->g_h - 1;
    vs_clip(vh, 1, p);
    box(p[0], p[1], p[2], p[3], nr & 1 ? 3 : 0);
    if (nr & 1) {
        vsf_color(vh, 2);
        for (i = 0; i < 4; i++)
            v_circle(vh, w->g_x + 50 + i * 70, w->g_y + w->g_h / 2, 30);
        vsl_color(vh, 1);
        for (i = 0; i < 8; i++) {
            p[0] = w->g_x + i * 40; p[1] = w->g_y;
            p[2] = w->g_x + w->g_w - i * 40; p[3] = w->g_y + w->g_h;
            v_pline(vh, 2, p);
        }
    } else
        for (i = 0; i * 16 < w->g_h; i++)       /* leaves out hidden lines, as programs do */
            if (w->g_y + i * 16 + 16 > clip->g_y && w->g_y + i * 16 < clip->g_y + clip->g_h)
                v_gtext(vh, w->g_x + 8, w->g_y + i * 16 + 13, text);
    vs_clip(vh, 0, p);
}

static void redraw(short handle, const GRECT *area)
{
    GRECT w, r;
    short nr;

    for (nr = 0; nr < WINDOWS && win[nr] != handle; nr++)
        ;
    if (nr == WINDOWS)
        return;
    redraws++;
    wind_update(BEG_UPDATE);
    v_hide_c(vh);
    wind_get_grect(handle, WF_WORKXYWH, &w);
    wind_get_grect(handle, WF_FIRSTXYWH, &r);
    while (r.g_w && r.g_h) {
        if (rc_intersect(area, &r))
            contents(nr, &w, &r);
        wind_get_grect(handle, WF_NEXTXYWH, &r);
    }
    v_show_c(vh, 1);
    wind_update(END_UPDATE);
}

static void handle_messages(void)               /* until there are none left */
{
    short msg[8], d, ev;

    do {
        ev = evnt_multi(MU_MESAG | MU_TIMER, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, msg, 0L,
                        &d, &d, &d, &d, &d, &d);
        if ((ev & MU_MESAG) && msg[0] == WM_REDRAW)
            redraw(msg[3], (GRECT *)&msg[4]);
    } while (ev & MU_MESAG);
}

static void raise_window(short pos)             /* position in order[] */
{
    short h = order[pos];

    for (; pos < WINDOWS - 1; pos++)
        order[pos] = order[pos + 1];
    order[WINDOWS - 1] = h;
    wind_set(h, WF_TOP, h, 0, 0, 0);
    handle_messages();
}

static void t_front(int n)                      /* the window at the back comes to the front */
{
    (void)n;
    raise_window(0);
}

static void t_back(int n)                       /* the top one goes behind all others */
{
    short i;
    (void)n;
    for (i = 0; i < WINDOWS - 1; i++)           /* no WF_BOTTOM in EmuTOS: raise the others */
        raise_window(0);
}

static void t_move(int n)                       /* the top window moves to and fro */
{
    GRECT g;
    short h = order[WINDOWS - 1];

    wind_get_grect(h, WF_CURRXYWH, &g);
    g.g_x += n & 1 ? -48 : 48;
    g.g_y += n & 1 ? -32 : 32;
    wind_set_grect(h, WF_CURRXYWH, &g);
    handle_messages();
}

static void t_all(int n)                        /* everything is drawn again, as after a dialog */
{
    GRECT full;
    (void)n;
    wind_get_grect(0, WF_WORKXYWH, &full);
    form_dial(FMD_FINISH, 0, 0, 0, 0, full.g_x, full.g_y, full.g_w, full.g_h);
    handle_messages();
}

/* ---- single VDI calls with many parts ---- */

static void markers(short count, short x, short y, short w, short h)
{
    short i;
    for (i = 0; i < count; i++) {
        pts[2 * i] = x + rnd(w);
        pts[2 * i + 1] = y + rnd(h);
    }
    v_pmarker(vh, count, pts);
}

static void t_arc(int n)
{
    vsl_color(vh, n & 1);
    v_arc(vh, 320, 200, 150, 0, 3600);
}

static void t_mark20(int n)  { vsm_color(vh, n & 3); markers(20, 20, 40, 600, 340); }
static void t_mark200(int n) { vsm_color(vh, n & 3); markers(200, 20, 40, 600, 340); }
static void t_markbox(int n) { vsm_color(vh, n & 3); markers(200, 270, 150, 100, 100); }

static void t_chart(int n)
{
    short i;
    vsl_color(vh, n & 3);
    for (i = 0; i < 40; i++) {
        pts[2 * i] = 8 + i * 16;
        pts[2 * i + 1] = 100 + rnd(200);
    }
    v_pline(vh, 40, pts);
}

static void t_scribble(int n)
{
    short i;
    vsl_color(vh, n & 3);
    for (i = 0; i < 100; i++) {
        pts[2 * i] = rnd(640);
        pts[2 * i + 1] = 20 + rnd(380);
    }
    v_pline(vh, 100, pts);
}

static void t_comb(int n)                       /* 12 slanted teeth, so 12 pieces in every line */
{
    short i, *p = pts;
    vsf_color(vh, n & 3);
    for (i = 0; i < 12; i++) {
        *p++ = 10 + i * 40;  *p++ = 60;
        *p++ = 110 + i * 40; *p++ = 260;
        *p++ = 130 + i * 40; *p++ = 260;
        *p++ = 30 + i * 40;  *p++ = 60;
    }
    v_fillarea(vh, 48, pts);
}

/* steps: 0 for a window test */
static const struct { const char *name; void (*run)(int); short steps; } test[] = {
    { "Back window to front     ", t_front, 0 },
    { "Top window behind all    ", t_back, 0 },
    { "Move top window          ", t_move, 0 },
    { "Redraw all windows       ", t_all, 0 },
    { "Circle outline           ", t_arc, 24 },
    { "20 markers               ", t_mark20, 24 },
    { "200 markers              ", t_mark200, 4 },
    { "200 markers, 100x100     ", t_markbox, 4 },
    { "Chart, 40 points         ", t_chart, 16 },
    { "Scribble, 100 long lines ", t_scribble, 4 },
    { "Comb, 12 pieces per line ", t_comb, 2 },
};
#define TESTS ((int)(sizeof(test) / sizeof(test[0])))

static void open_windows(void)
{
    static const char *name[WINDOWS] = { " One ", " Two ", " Three ", " Four ", " Five " };
    short i;

    for (i = 0; i < WINDOWS; i++) {
        win[i] = order[i] = wind_create(KIND, 0, 20, wx + 1, wy - 19);
        if (win[i] < 0) {
            form_alert(1, "[1][GREYOVL needs 5 windows.|Close some first.][ Quit ]");
            while (i-- > 0) {
                wind_close(win[i]);
                wind_delete(win[i]);
            }
            appl_exit();
            exit(1);
        }
        wind_set_str(win[i], WF_NAME, name[i]);
        wind_open(win[i], 20 + i * 52, 30 + i * 36, 340, 180);
        handle_messages();
    }
}

int main(void)
{
    static char line[TESTS + 1][80];
    short in[11] = { 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2 }, out[57], d, i;
    long t0, t, x;
    int n, automatic, open = 0;
    FILE *f;

    if (appl_init() < 0)
        return 1;
    vh = graf_handle(&d, &d, &d, &d);
    v_opnvwk(in, &vh, out);
    wx = out[0]; wy = out[1];
    automatic = Fsfirst("GREYOVL.AUT", 0) == 0;
    if (wx != 639 || wy != 399) {
        form_alert(1, "[1][GREYOVL needs 640x400.][ Quit ]");
        return 1;
    }
    sprintf(line[0], "Colours: %d, milliseconds per step", out[13]);
    vsf_interior(vh, FIS_SOLID);
    vsf_perimeter(vh, 0);
    vsm_type(vh, 3);
    vsm_height(vh, 11);
    graf_mouse(ARROW, 0);

    for (i = 0; i < TESTS; i++) {
        if (!test[i].steps && !open) {
            open_windows();
            open = 1;
        }
        if (test[i].steps) {
            if (open) {
                for (n = 0; n < WINDOWS; n++) {
                    wind_close(win[n]);
                    wind_delete(win[n]);
                }
                handle_messages();
                open = 0;
            }
            v_hide_c(vh);
            box(0, 0, wx, wy, 0);
        }
        redraws = 0;
        for (t0 = ticks(); (t = ticks()) == t0; )
            ;
        t0 = t;
        for (n = 0; test[i].steps ? n < test[i].steps : ticks() - t0 < SECONDS * 200L || n < WINDOWS; n++) {
            seed = n + 1;
            test[i].run(n);
        }
        t = ticks() - t0;
        if (test[i].steps)
            v_show_c(vh, 1);
        x = (t * 50 + n / 2) / n;               /* tenths of a millisecond */
        sprintf(line[i + 1], "%s %5ld.%ld ms  %3d steps  %3ld redraws", test[i].name, x / 10, x % 10, n, redraws);
    }
    v_hide_c(vh);
    box(0, 0, wx, wy, 0);
    vswr_mode(vh, MD_REPLACE);
    f = fopen("GREYOVL.TXT", "w");
    for (i = 0; i <= TESTS; i++) {
        v_gtext(vh, 40, 50 + i * 22, line[i]);
        if (f)
            fprintf(f, "%s\r\n", line[i]);
    }
    if (f)
        fclose(f);
    v_gtext(vh, 40, 60 + (TESTS + 1) * 22, "Press a key.");
    v_show_c(vh, 1);
    if (!automatic)
        evnt_keybd();
    v_clsvwk(vh);
    form_dial(FMD_FINISH, 0, 0, 0, 0, 0, 0, wx + 1, wy + 1);
    appl_exit();
    return 0;
}
