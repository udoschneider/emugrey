/*
 * emugrey.h - for programs that want to know about EmuGrey, or change its pattern
 *
 * The cookie 'EGry' exists on machines where EmuGrey can show four greys. Its value points to an EMUGREY.
 * pattern == 1 means plain mono: set() then always fails, only a restart can change that.
 *
 * set() needs supervisor mode (Supexec) and must not be called from an interrupt. It returns 0, or -1 if nothing
 * was changed. Arguments: a built-in pattern (see builtin) and any table; or a number from 256 to 32767, chosen by
 * the caller, and a table with an even address. The table has 64 lines with 4 words for the pixels of screen 0, then
 * 4 for screen 1; screen 2 gets the rest. It is copied. A pixel given to both belongs to screen 0.
 */
#ifndef EMUGREY_H
#define EMUGREY_H

#define EMUGREY_COOKIE 0x45477279L      /* EGry */

typedef struct {
    unsigned short version;             /* 1 */
    unsigned short pattern;             /* in use now */
    unsigned long builtin;              /* bit n: pattern n is built in */
    long (*set)(long pattern, const unsigned short *table);
} EMUGREY;

#endif
