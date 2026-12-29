/*
 * EMUGREY.ACC - choose the pattern of EmuGrey's four greys while other programs run
 *
 * Copyright (C) 2026 Udo Schneider. GNU GPL, version 2 or later, see LICENSE.
 *
 * A small window with the buttons A to E; the active pattern is inverted. The letters say nothing about which
 * pattern is which, because others shall judge them without a hint. Also runs as a program, if named .PRG.
 */
#include <gem.h>
#include <minimal.h>             /* leaves out unused parts of the C library: 16 instead of 124 KB */
#include <mint/osbind.h>
#include <mint/cookie.h>
#include "../emutos/emugrey.h"
#include "../emutos/greyextra.h"

#define BUTTONS 5
#define BW      40              /* a button */
#define BH      24
#define GAP     8
#define WORK_W  (GAP + BUTTONS * (BW + GAP))
#define WORK_H  (BH + 2 * GAP)
#define KIND    (NAME | CLOSER | MOVER)

/* supplied patterns have numbers from 256 on */
static const struct {
    short number;
    const unsigned short *table;
} choice[BUTTONS] = {
    { 7, 0 },                   /* A: zigzag */
    { 256 + 3, grey_tile[0] },  /* B: irregular 16x16 tile */
    { 2, 0 },                   /* C: diagonal */
    { 256 + 5, grey_random[0] },/* D: random 16x16 */
    { 6, 0 },                   /* E: spread 64x64 */
};

extern short _app;              /* from the C library: 0 for an accessory */

static EMUGREY *grey;
static short win = -1, vh, placed;
static GRECT outer;             /* kept while the window is closed */
static short wanted;            /* for set_wanted() */

static long set_wanted(void)
{
    return grey->set(choice[wanted].number, choice[wanted].table);
}

static int german(void)
{
    long akp;
    int country;

    if (Getcookie(C__AKP, &akp) != C_FOUND)
        return 0;
    country = (int)(akp >> 8) & 0xff;
    return country == 1 || country == 8;        /* Germany, Switzerland */
}

/* find EmuGrey, or say what is wrong */
static int find_grey(void)
{
    long value;

    if (Getcookie(EMUGREY_COOKIE, &value) != C_FOUND || ((EMUGREY *)value)->version < 1) {
        form_alert(1, german()
            ? "[1][EmuGrey l\204uft nicht.|Es braucht EmuTOS mit EmuGrey|und einen monochromen Monitor.][OK]"
            : "[1][EmuGrey is not running.|It needs EmuTOS with EmuGrey|and a monochrome monitor.][OK]");
        return 0;
    }
    grey = (EMUGREY *)value;
    if (grey->pattern == 1) {
        form_alert(1, german()
            ? "[1][EmuGrey zeigt nur Schwarzwei\236.|F\201r Graustufen neu starten und|im Startbild 2, 6 oder 7|dr\201cken.][OK]"
            : "[1][EmuGrey is in black and white.|For greys, restart and press|2, 6 or 7 at the start screen.][OK]");
        return 0;
    }
    return 1;
}

static void draw(const GRECT *work, const GRECT *part)
{
    short clip[4], p[4], i, on;
    char name[2] = "A";

    clip[0] = part->g_x; clip[1] = part->g_y;
    clip[2] = part->g_x + part->g_w - 1; clip[3] = part->g_y + part->g_h - 1;
    vs_clip(vh, 1, clip);
    vswr_mode(vh, MD_REPLACE);
    vsf_color(vh, 0);
    vr_recfl(vh, clip);
    for (i = 0; i < BUTTONS; i++) {
        on = grey->pattern == choice[i].number;
        p[0] = work->g_x + GAP + i * (BW + GAP); p[1] = work->g_y + GAP;
        p[2] = p[0] + BW - 1; p[3] = p[1] + BH - 1;
        vsf_color(vh, 1);
        vr_recfl(vh, p);
        if (!on) {
            p[0]++; p[1]++; p[2]--; p[3]--;
            vsf_color(vh, 0);
            vr_recfl(vh, p);
        }
        name[0] = 'A' + i;
        vswr_mode(vh, on ? MD_XOR : MD_TRANS);
        v_gtext(vh, work->g_x + GAP + i * (BW + GAP) + BW / 2, work->g_y + GAP + (BH - 16) / 2, name);
        vswr_mode(vh, MD_REPLACE);
    }
    vs_clip(vh, 0, clip);
}

static void redraw(const GRECT *dirty)
{
    GRECT work, r;

    wind_update(BEG_UPDATE);
    graf_mouse(M_OFF, 0);
    wind_get(win, WF_WORKXYWH, &work.g_x, &work.g_y, &work.g_w, &work.g_h);
    wind_get(win, WF_FIRSTXYWH, &r.g_x, &r.g_y, &r.g_w, &r.g_h);
    while (r.g_w && r.g_h) {
        if (rc_intersect(dirty, &r))
            draw(&work, &r);
        wind_get(win, WF_NEXTXYWH, &r.g_x, &r.g_y, &r.g_w, &r.g_h);
    }
    graf_mouse(M_ON, 0);
    wind_update(END_UPDATE);
}

static void open_window(void)
{
    short in[11], out[57], i;
    GRECT desk;

    if (win >= 0) {
        wind_set(win, WF_TOP, 0, 0, 0, 0);
        return;
    }
    if (!find_grey())
        return;

    if (!placed) {              /* bottom right, out of the way */
        wind_get(0, WF_WORKXYWH, &desk.g_x, &desk.g_y, &desk.g_w, &desk.g_h);
        wind_calc(WC_BORDER, KIND, 0, 0, WORK_W, WORK_H, &outer.g_x, &outer.g_y, &outer.g_w, &outer.g_h);
        outer.g_x = desk.g_x + desk.g_w - outer.g_w - 24;
        outer.g_y = desk.g_y + desk.g_h - outer.g_h - 24;
        placed = 1;
    }

    for (i = 0; i < 10; i++)
        in[i] = 1;
    in[10] = 2;
    vh = graf_handle(&i, &i, &i, &i);
    v_opnvwk(in, &vh, out);
    if (!vh)
        return;
    win = wind_create(KIND, outer.g_x, outer.g_y, outer.g_w, outer.g_h);
    if (win < 0) {
        v_clsvwk(vh);
        form_alert(1, german() ? "[1][Kein Fenster mehr frei.][OK]" : "[1][No window left.][OK]");
        return;
    }
    vsf_interior(vh, FIS_SOLID);
    vsf_perimeter(vh, 0);
    vst_alignment(vh, 1, 5, &i, &i);    /* centre, top */
    wind_set_str(win, WF_NAME, "EmuGrey");
    wind_open(win, outer.g_x, outer.g_y, outer.g_w, outer.g_h);
}

/* the AES has already removed the window if it sent AC_CLOSE */
static void close_window(int gone)
{
    if (win < 0)
        return;
    if (!gone) {
        wind_close(win);
        wind_delete(win);
    }
    v_clsvwk(vh);
    win = -1;
}

static void click(short x, short y)
{
    GRECT work;
    short i, d;

    wind_get(win, WF_WORKXYWH, &work.g_x, &work.g_y, &work.g_w, &work.g_h);
    x -= work.g_x + GAP;
    y -= work.g_y + GAP;
    if (x < 0 || y < 0 || y >= BH || x % (BW + GAP) >= BW || x / (BW + GAP) >= BUTTONS)
        return;
    i = x / (BW + GAP);
    if (grey->pattern != choice[i].number) {
        wanted = i;
        Supexec(set_wanted);
        redraw(&work);
    }
    evnt_button(1, 1, 0, &d, &d, &d, &d);       /* released */
}

int main(void)
{
    short msg[8], x, y, d, what, top;

    if (appl_init() < 0)
        return 1;
    if (_app) {
        graf_mouse(ARROW, 0);
        open_window();
        if (win < 0)
            goto end;
    } else
        menu_register(gl_apid, "  EmuGrey");

    for (;;) {
        what = evnt_multi(MU_MESAG | (win >= 0 ? MU_BUTTON : 0), 1, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0,
                          msg, 0, &x, &y, &d, &d, &d, &d);
        if (what & MU_MESAG)
            switch (msg[0]) {
            case AC_OPEN:
                open_window();
                break;
            case AC_CLOSE:
                close_window(1);
                break;
            case WM_REDRAW:
                if (msg[3] == win)
                    redraw((GRECT *)&msg[4]);
                break;
            case WM_TOPPED:
                if (msg[3] == win)
                    wind_set(win, WF_TOP, 0, 0, 0, 0);
                break;
            case WM_MOVED:
                if (msg[3] == win) {
                    outer = *(GRECT *)&msg[4];
                    wind_set(win, WF_CURRXYWH, outer.g_x, outer.g_y, outer.g_w, outer.g_h);
                }
                break;
            case WM_CLOSED:
                if (msg[3] == win)
                    close_window(0);
                break;
            case AP_TERM:
                if (_app)
                    close_window(0);
                break;
            }
        if ((what & MU_BUTTON) && win >= 0) {
            wind_get(0, WF_TOP, &top, &d, &d, &d);
            if (top == win && wind_find(x, y) == win)
                click(x, y);
        }
        if (_app && win < 0)
            break;
    }
end:
    appl_exit();
    return 0;
}
