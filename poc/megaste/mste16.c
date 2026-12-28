/*
 * MSTE16 - switch a Mega STE to 16 MHz with cache; for the AUTO folder or the desktop.
 * The same source with -DSLOW gives MSTE8.PRG: 8 MHz without cache.
 * Does nothing on other machines.
 */
#include <mint/osbind.h>
#include <mint/cookie.h>

#define SPEED (*(volatile unsigned char *)0xffff8e21L)      /* bit 0: cache, bit 1: 16 MHz */

static long set_speed(void)
{
#ifdef SLOW
    SPEED = SPEED & ~1;         /* cache first */
    SPEED = SPEED & ~3;
#else
    SPEED = (SPEED & ~1) | 2;   /* starts with an empty cache */
    SPEED = SPEED | 3;
#endif
    return SPEED & 3;
}

int main(void)
{
    long machine = 0, speed;

    if (Getcookie(C__MCH, &machine) != C_FOUND || machine != 0x00010010L) {
        (void)Cconws("MSTE16: this is not a Mega STE.\r\n");
        return 1;
    }
    speed = Supexec(set_speed);
    (void)Cconws(speed & 2 ? "Mega STE: 16 MHz, " : "Mega STE: 8 MHz, ");
    (void)Cconws(speed & 1 ? "cache on\r\n" : "cache off\r\n");
    return 0;
}
