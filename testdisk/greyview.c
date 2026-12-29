/*
 * GREYVIEW.PRG - show GREY4.IMG (four greys) and GREY2.IMG (black and white) side by side
 *
 * Copyright (C) 2026 Udo Schneider. GNU GPL, version 2 or later, see LICENSE.
 *
 * For the test disk. Reads only pictures as poc/hdimage/mkximg.py writes them: 320x240, each line stored
 * unpacked. The pictures must be in the folder of the program. The window leaves room below for EMUGREY.ACC.
 */
#include <gem.h>
#include <minimal.h>             /* leaves out unused parts of the C library */
#include <mint/osbind.h>
#include <mint/cookie.h>

#define W       320
#define H       240
#define WORDS   (W / 16)
#define KIND    (NAME | CLOSER | MOVER)

static unsigned short picture[H][2 * WORDS][2];         /* both pictures, two planes, as on the screen */
static unsigned char file[46 + H * 2 * (2 + W / 8) + 1];        /* GREY4.IMG is the longer one; 1 more shows a wrong size */
static short vh, win;

static int german(void)
{
    long akp;
    int country;

    if (Getcookie(C__AKP, &akp) != C_FOUND)
        return 0;
    country = (int)(akp >> 8) & 0xff;
    return country == 1 || country == 8;        /* Germany, Switzerland */
}

/* The menu bar is needed to reach the accessory. Sizes for the 8x16 font of the 640x400 screen. */
enum { TREE, BAR, ACTIVE, T_DESK, T_FILE, SCREEN, B_DESK, ABOUT, LINE, ACC1, ACC6 = ACC1 + 5, B_FILE, QUIT, OBJECTS };
static OBJECT menu[OBJECTS];

static void object(short n, short next, short head, short tail, short type, long spec, short x, short y, short w, short h)
{
    OBJECT *o = &menu[n];

    o->ob_next = next; o->ob_head = head; o->ob_tail = tail;
    o->ob_type = type; o->ob_spec.index = spec;
    o->ob_x = x; o->ob_y = y; o->ob_width = w; o->ob_height = h;
}

static void make_menu(int de)
{
    short i;

    object(TREE, -1, BAR, SCREEN, G_IBOX, 0, 0, 0, 640, 400);
    object(BAR, SCREEN, ACTIVE, ACTIVE, G_BOX, 0x1100, 0, 0, 640, 18);
    object(ACTIVE, BAR, T_DESK, T_FILE, G_IBOX, 0, 16, 0, 104, 19);
    object(T_DESK, T_FILE, -1, -1, G_TITLE, (long)" Desk ", 0, 0, 48, 18);
    object(T_FILE, ACTIVE, -1, -1, G_TITLE, (long)(de ? " Datei " : " File "), 48, 0, 56, 18);
    object(SCREEN, TREE, B_DESK, B_FILE, G_IBOX, 0, 0, 19, 640, 381);
    object(B_DESK, B_FILE, ABOUT, ACC6, G_BOX, 0xff1100L, 16, 0, 176, 8 * 16);
    object(ABOUT, LINE, -1, -1, G_STRING, (long)(de ? "  \232ber GREYVIEW..." : "  About GREYVIEW..."), 0, 0, 176, 16);
    object(LINE, ACC1, -1, -1, G_STRING, (long)"----------------------", 0, 16, 176, 16);
    menu[LINE].ob_state = OS_DISABLED;
    for (i = ACC1; i <= ACC6; i++)
        object(i, i == ACC6 ? B_DESK : i + 1, -1, -1, G_STRING, (long)"  ", 0, (i - ABOUT) * 16, 176, 16);
    object(B_FILE, SCREEN, QUIT, QUIT, G_BOX, 0xff1100L, 64, 0, 96, 16);
    object(QUIT, B_FILE, -1, -1, G_STRING, (long)(de ? "  Beenden" : "  Quit"), 0, 0, 96, 16);
    menu[QUIT].ob_flags = OF_LASTOB;
}

static int load(const char *name, int planes, int left)
{
    long size, head = planes == 2 ? 46 : 16;
    unsigned char *s;
    short fd, x, y, p;

    fd = Fopen(name, 0);
    if (fd < 0)
        return 0;
    size = Fread(fd, sizeof(file), file);
    Fclose(fd);
    if (size != head + (long)H * planes * (2 + W / 8))
        return 0;
    s = file + head;
    for (y = 0; y < H; y++)
        for (p = 0; p < planes; p++) {
            if (*s++ != 0x80 || *s++ != W / 8)
                return 0;
            for (x = 0; x < WORDS; x++, s += 2) {
                picture[y][left + x][p] = s[0] << 8 | s[1];
                if (planes == 1)        /* black is 3: both planes */
                    picture[y][left + x][1] = picture[y][left + x][0];
            }
        }
    return 1;
}

static void redraw(const GRECT *dirty)
{
    GRECT work, r;
    MFDB from, screen;
    short p[8];

    from.fd_addr = picture;
    from.fd_w = 2 * W; from.fd_h = H; from.fd_wdwidth = 2 * WORDS;
    from.fd_stand = 0; from.fd_nplanes = 2;
    from.fd_r1 = from.fd_r2 = from.fd_r3 = 0;
    screen.fd_addr = 0;

    wind_update(BEG_UPDATE);
    graf_mouse(M_OFF, 0);
    wind_get(win, WF_WORKXYWH, &work.g_x, &work.g_y, &work.g_w, &work.g_h);
    wind_get(win, WF_FIRSTXYWH, &r.g_x, &r.g_y, &r.g_w, &r.g_h);
    while (r.g_w && r.g_h) {
        if (rc_intersect(dirty, &r)) {
            p[4] = r.g_x; p[5] = r.g_y; p[6] = r.g_x + r.g_w - 1; p[7] = r.g_y + r.g_h - 1;
            p[0] = p[4] - work.g_x + (2 * W - work.g_w) / 2;    /* the frame hides a few columns, the same on both sides */
            p[1] = p[5] - work.g_y;
            p[2] = p[0] + r.g_w - 1; p[3] = p[1] + r.g_h - 1;
            vro_cpyfm(vh, S_ONLY, p, &from, &screen);
        }
        wind_get(win, WF_NEXTXYWH, &r.g_x, &r.g_y, &r.g_w, &r.g_h);
    }
    graf_mouse(M_ON, 0);
    wind_update(END_UPDATE);
}

int main(void)
{
    short in[11], out[57], msg[8], i;
    GRECT desk, o, w;

    if (appl_init() < 0)
        return 1;
    graf_mouse(ARROW, 0);
    for (i = 0; i < 10; i++)
        in[i] = 1;
    in[10] = 2;
    vh = graf_handle(&i, &i, &i, &i);
    v_opnvwk(in, &vh, out);
    if (!vh)
        goto end;
    vq_extnd(vh, 1, out);
    if (out[4] != 2) {
        form_alert(1, german()
            ? "[1][Hier gibt es keine vier|Graustufen. Bitte EmuGrey|starten, nicht mit Taste 1.][OK]"
            : "[1][There are no four greys here.|Please start EmuGrey, and do|not press 1.][OK]");
        goto close;
    }
    if (!load("GREY4.IMG", 2, 0) || !load("GREY2.IMG", 1, WORDS)) {
        form_alert(1, german()
            ? "[1][GREY4.IMG und GREY2.IMG|m\201ssen im selben Ordner wie|das Programm liegen.][OK]"
            : "[1][GREY4.IMG and GREY2.IMG|must be in the same folder|as the program.][OK]");
        goto close;
    }

    make_menu(german());
    menu_bar(menu, 1);
    wind_get(0, WF_WORKXYWH, &desk.g_x, &desk.g_y, &desk.g_w, &desk.g_h);
    wind_calc(WC_BORDER, KIND, 0, 0, 2 * W, H, &o.g_x, &o.g_y, &o.g_w, &o.g_h);
    o.g_x = desk.g_x; o.g_y = desk.g_y;
    if (o.g_w > desk.g_w)
        o.g_w = desk.g_w;
    win = wind_create(KIND, o.g_x, o.g_y, o.g_w, o.g_h);
    if (win < 0)
        goto bar;
    wind_set_str(win, WF_NAME, german()
        ? "Links: vier Graustufen - Rechts: nur Schwarz und Wei\236"
        : "Left: four greys - Right: black and white only");
    wind_open(win, o.g_x, o.g_y, o.g_w, o.g_h);

    for (;;) {
        evnt_mesag(msg);
        if (msg[0] == MN_SELECTED) {
            if (msg[4] == QUIT)
                break;
            if (msg[4] == ABOUT)
                form_alert(1, german()
                    ? "[0][GREYVIEW: Testbild f\201r EmuGrey|Muster wechseln: EmuGrey|in diesem Men\201 w\204hlen.|Freie Software, GNU GPL][OK]"
                    : "[0][GREYVIEW: picture for EmuGrey|To change the pattern, choose|EmuGrey in this menu.|Free software, GNU GPL][OK]");
            menu_tnormal(menu, msg[3], 1);
        }
        if (msg[0] == AP_TERM || (msg[0] == WM_CLOSED && msg[3] == win))
            break;
        if (msg[0] == WM_REDRAW && msg[3] == win)
            redraw((GRECT *)&msg[4]);
        else if (msg[0] == WM_TOPPED && msg[3] == win)
            wind_set(win, WF_TOP, 0, 0, 0, 0);
        else if (msg[0] == WM_MOVED && msg[3] == win) {
            w = *(GRECT *)&msg[4];
            wind_set(win, WF_CURRXYWH, w.g_x, w.g_y, w.g_w, w.g_h);
        }
    }
    wind_close(win);
    wind_delete(win);
bar:
    menu_bar(menu, 0);
close:
    v_clsvwk(vh);
end:
    appl_exit();
    return 0;
}
