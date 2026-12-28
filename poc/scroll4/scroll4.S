| SCROLL4.PRG: how fast can a full 4-grey screen scroll on an ST/STE in high resolution?
| Keys: 1-5 method, P pause, Esc or Q quit. Steps per second are shown in the top line.
| Position independent, everything in one section (see ../grey4/mkprg.py).
| Greys use phase scheme 2: pixel (x,y) shows plane B in frame (x+y) mod 3, plane A in the others.

	.equ	SCREEN, 32000
	.equ	MASTER, 3*SCREEN		| 2 planes, words A, B, A, B...
	.equ	TOTAL, 5*SCREEN
	.equ	P0, 0x9249			| pixels 0, 3, 6... of a word
	.equ	P1, 0x4924
	.equ	P2, 0x2492

	.section .text.entry,"ax"
	.globl	_start
_start:	movel	%sp@(4),%a5			| basepage
	lea	stack_end(%pc),%sp
	movel	%a5@(12),%d0
	addl	%a5@(20),%d0
	addl	%a5@(28),%d0
	addl	#256,%d0
	movel	%d0,%sp@-			| Mshrink
	movel	%a5,%sp@-
	clrw	%sp@-
	movew	#0x4a,%sp@-
	trap	#1
	lea	%sp@(12),%sp
	lea	vars(%pc),%a6

	movew	#4,%sp@-			| Getrez
	trap	#14
	addql	#2,%sp
	lea	msg_rez(%pc),%a3
	cmpw	#2,%d0
	bne	fail
	movew	#-1,%sp@-			| Blitmode: bit 1 = there is a blitter
	movew	#64,%sp@-
	trap	#14
	addql	#4,%sp
	andw	#2,%d0
	movew	%d0,%a6@(blitter-vars)

	movel	#TOTAL+256,%sp@-		| Malloc
	movew	#0x48,%sp@-
	trap	#1
	addql	#6,%sp
	lea	msg_mem(%pc),%a3
	tstl	%d0
	beq	fail
	addl	#255,%d0
	clrb	%d0
	movel	%d0,%a6@(base-vars)
	movel	%d0,%a4				| a4 = the three screens, then the master

	clrl	%sp@-				| Super(0)
	movew	#0x20,%sp@-
	trap	#1
	addql	#6,%sp
	movel	%d0,%a6@(oldssp-vars)

	moveq	#2,%d0				| start with method 3
	bsr	select
	moveb	0xffff8201:w,%a6@(oldhi-vars)
	moveb	0xffff8203:w,%a6@(oldmid-vars)
	movew	%sr,%d3
	oriw	#0x0700,%sr
	movel	0x70:w,%a6@(oldvbl-vars)
	lea	vbl(%pc),%a0
	movel	%a0,0x70:w
	movew	%d3,%sr

main:	movew	#0x0b,%sp@-			| Cconis
	trap	#1
	addql	#2,%sp
	lea	vars(%pc),%a6
	tstw	%d0
	bne	key
	tstw	%a6@(paused-vars)
	bne	main
	bsr	step
	addqw	#1,%a6@(steps-vars)
	movel	0x4ba:w,%d0			| 200 Hz counter
	subl	%a6@(since-vars),%d0
	cmpl	#400,%d0
	bcs	main
	moveq	#0,%d1
	movew	%a6@(steps-vars),%d1
	mulu	#2000,%d1
	divu	%d0,%d1				| tenths of a step per second
	bsr	number
	clrw	%a6@(steps-vars)
	movel	0x4ba:w,%a6@(since-vars)
	bra	main

key:	movew	#7,%sp@-			| Crawcin
	trap	#1
	addql	#2,%sp
	cmpb	#27,%d0
	beq	quit
	moveb	%d0,%d1
	orib	#0x20,%d1
	cmpb	#'q',%d1
	beq	quit
	cmpb	#'p',%d1
	bne	1f
	notw	%a6@(paused-vars)
	bra	2f
1:	subib	#'1',%d0
	cmpib	#4,%d0
	bhi	main
	andw	#7,%d0
	bsr	select
2:	clrw	%a6@(steps-vars)
	movel	0x4ba:w,%a6@(since-vars)
	bra	main

quit:	oriw	#0x0700,%sr
	movel	%a6@(oldvbl-vars),0x70:w
	moveb	%a6@(oldhi-vars),0xffff8201:w
	moveb	%a6@(oldmid-vars),0xffff8203:w
	andiw	#0xf8ff,%sr
	oriw	#0x0300,%sr
	movel	%a6@(oldssp-vars),%sp@-
	movew	#0x20,%sp@-
	trap	#1
	addql	#6,%sp
	clrw	%sp@-
	bra	term
fail:	movel	%a3,%sp@-
	movew	#9,%sp@-
	trap	#1
	addql	#6,%sp
	movew	#7,%sp@-
	trap	#1
	addql	#2,%sp
	movew	#1,%sp@-
term:	movew	#0x4c,%sp@-
	trap	#1

| d0 = method 0..4: rebuild everything from the text rows
select:	movew	%d0,%d1
	cmpw	#1,%d1				| 1, 3 and 4 need the blitter
	beq	1f
	cmpw	#3,%d1
	bcs	2f
1:	tstw	%a6@(blitter-vars)
	bne	2f
	rts
2:	movew	%d0,%a6@(method-vars)
	clrw	%a6@(paused-vars)
	clrw	%a6@(row-vars)
	movel	%a4,%a0				| top lines white
	movew	#TOTAL/16-1,%d1
	moveq	#0,%d2
3:	movel	%d2,%a0@+
	movel	%d2,%a0@+
	movel	%d2,%a0@+
	movel	%d2,%a0@+
	dbra	%d1,3b
	cmpw	#2,%a6@(method-vars)
	bcs	6f
	bsr	grey_rows			| grey: 24 rows into the master, merge
	movel	%a4,%a1
	addl	#MASTER+16*160,%a1
	movew	#24*2560/4-1,%d1
4:	movel	%a0@+,%a1@+
	dbra	%d1,4b
	movew	#16,%d0
	movew	#384,%d1
	bsr	merge
	bra	7f
6:	bsr	mono_rows
	lea	%a4@(16*80),%a1
	movew	#24*1280/4-1,%d1
5:	movel	%a0@+,%a1@+
	dbra	%d1,5b
7:	movew	#23,%a6@(row-vars)
	movew	%a6@(method-vars),%d0		| name of the method
	mulu	#48,%d0
	lea	names(%pc),%a0
	addw	%d0,%a0
	moveq	#0,%d0
	moveq	#47,%d2
8:	moveq	#0,%d1
	moveb	%a0@+,%d1
	bsr	putc
	addqw	#1,%d0
	dbra	%d2,8b
	rts

grey_rows:					| a0 = 2-plane text rows
	lea	_start(%pc),%a0
	addl	#rows-_start,%a0
	rts
mono_rows:
	lea	_start(%pc),%a0
	addl	#rows+81920-_start,%a0
	rts

| d1 = tenths per second
number:	moveq	#0,%d3
	movew	%d1,%d3
	moveq	#54,%d0
	moveq	#5,%d2				| "NNN.N" from the right
1:	cmpw	#4,%d2
	bne	2f
	moveq	#'.',%d1
	bra	3f
2:	divu	#10,%d3
	swap	%d3
	moveq	#'0',%d1
	addw	%d3,%d1
	clrw	%d3
	swap	%d3
3:	bsr	putc
	subqw	#1,%d0
	subqw	#1,%d2
	bne	1b
	rts

| character d1 at column d0 of the top line, on all three screens
putc:	moveml	%d0-%d1/%a0-%a1,%sp@-
	lea	_start(%pc),%a0
	addl	#rows+122880-_start,%a0
	lslw	#4,%d1
	addw	%d1,%a0
	lea	%a4@(0,%d0:w),%a1
	moveq	#15,%d1
1:	moveb	%a0@,%a1@
	moveb	%a0@,%a1@(SCREEN)
	addl	#2*SCREEN,%a1
	moveb	%a0@+,%a1@
	subl	#2*SCREEN-80,%a1
	dbra	%d1,1b
	moveml	%sp@+,%d0-%d1/%a0-%a1
	rts

| one scroll step: 16 lines up, a new row at the bottom
step:	movew	%a6@(row-vars),%d0
	addqw	#1,%d0
	andw	#31,%d0
	movew	%d0,%a6@(row-vars)
	movew	%a6@(method-vars),%d0
	beq	mono_cpu
	subqw	#1,%d0
	beq	mono_blit
	subqw	#1,%d0
	beq	grey_cpu
	subqw	#1,%d0
	beq	grey_blit

| 5: move the finished screens. A shift by 16 lines moves the phase by one, so
| screen k gets its lines from screen k+1. Bands of 16 lines need no buffer.
	bsr	master_blit
	movew	#40,%d4
	movel	%a4,%a2
	lea	%a2@(16*80),%a2			| destination line
	moveq	#22,%d7
1:	lea	%a2@(16*80),%a0
	lea	%a0@(SCREEN),%a0
	movel	%a2,%a1
	bsr	band
	lea	%a2@(SCREEN),%a1
	lea	%a1@(16*80),%a0
	lea	%a0@(SCREEN),%a0
	bsr	band
	lea	%a2@(16*80),%a0
	movel	%a2,%a1
	addl	#2*SCREEN,%a1
	bsr	band
	lea	%a2@(16*80),%a2
	dbra	%d7,1b
	movew	#384,%d0
	moveq	#16,%d1
	bra	merge
band:	moveq	#2,%d0
	moveq	#2,%d1
	moveq	#2,%d2
	moveq	#2,%d3
	moveq	#16,%d5
	moveq	#-1,%d6
	bra	blit

mono_cpu:
	lea	%a4@(32*80),%a0
	lea	%a4@(16*80),%a1
	movew	#92,%a5
	bsr	copy
	bra	mono_new
mono_blit:
	lea	%a4@(32*80),%a0
	lea	%a4@(16*80),%a1
	moveq	#2,%d0
	moveq	#2,%d1
	moveq	#2,%d2
	moveq	#2,%d3
	moveq	#40,%d4
	movew	#368,%d5
	moveq	#-1,%d6
	bsr	blit
mono_new:
	bsr	mono_rows
	movew	%a6@(row-vars),%d0
	mulu	#1280,%d0
	addl	%d0,%a0
	lea	%a4@(384*80),%a1
	movew	#4,%a5
	bra	copy

grey_cpu:
	movel	%a4,%a1
	addl	#MASTER+16*160,%a1
	lea	%a1@(16*160),%a0
	movew	#184,%a5
	bsr	copy
	bsr	grey_new
	moveq	#16,%d0
	movew	#384,%d1
	bra	merge

grey_blit:
	bsr	master_blit
	bra	merge_blit

master_blit:
	movel	%a4,%a1
	addl	#MASTER+16*160,%a1
	lea	%a1@(16*160),%a0
	moveq	#2,%d0
	moveq	#2,%d1
	moveq	#2,%d2
	moveq	#2,%d3
	moveq	#80,%d4
	movew	#368,%d5
	moveq	#-1,%d6
	bsr	blit
grey_new:
	bsr	grey_rows
	movew	%a6@(row-vars),%d0
	mulu	#2560,%d0
	addl	%d0,%a0
	movel	%a4,%a1
	addl	#MASTER+384*160,%a1
	movew	#8,%a5
	bra	copy

| a5 * 320 bytes from a0 to a1, upwards
copy:	.irp	o,0,40,80,120,160,200,240,280
	moveml	%a0@+,%d0-%d7/%a2-%a3
	moveml	%d0-%d7/%a2-%a3,%a1@(\o)
	.endr
	lea	%a1@(320),%a1
	subqw	#1,%a5
	movew	%a5,%d0
	bne	copy
	rts

| CPU merge of d1 lines from line d0 of the master into the three screens.
| Mask of screen k, word column c, line y: pixels with x mod 3 = (k-c-y) mod 3.
merge:	movel	%a4,%a1
	movew	%d0,%d2
	mulu	#80,%d2
	addl	%d2,%a1
	lea	%a1@(SCREEN),%a2
	lea	%a2@(SCREEN),%a3
	movel	%a4,%a0
	addl	#MASTER,%a0
	addl	%d2,%a0
	addl	%d2,%a0
	movew	#P0,%d5				| line 0: columns 0, 1, 2 of screen 0
	movew	#P2,%d6
	movew	#P1,%d7
	andl	#0xffff,%d0
	divu	#3,%d0
	swap	%d0
	bra	2f
1:	exg	%d5,%d6
	exg	%d6,%d7
2:	dbra	%d0,1b
	movew	%d1,%a5
	.macro	word m0,m1,m2
	movew	%a0@+,%d0			| A
	movew	%a0@+,%d1			| B
	eorw	%d0,%d1
	movew	%d1,%d2
	andw	\m0,%d2
	eorw	%d0,%d2
	movew	%d2,%a1@+
	movew	%d1,%d2
	andw	\m1,%d2
	eorw	%d0,%d2
	movew	%d2,%a2@+
	andw	\m2,%d1
	eorw	%d0,%d1
	movew	%d1,%a3@+
	.endm
3:	.rept	13
	word	%d5,%d7,%d6
	word	%d6,%d5,%d7
	word	%d7,%d6,%d5
	.endr
	word	%d5,%d7,%d6
	exg	%d5,%d6
	exg	%d6,%d7
	subqw	#1,%a5
	movew	%a5,%d0
	bne	3b
	rts

| The same for lines 16..399 with the blitter: plane A everywhere, then plane B
| through the end masks, one pass per word column and line of the 3x3 pattern.
merge_blit:
	movel	%a4,%a1
	lea	%a1@(16*80),%a1
	moveq	#0,%d7				| screen k
1:	movel	%a4,%a0
	addl	#MASTER+16*160,%a0
	movel	%a1,%sp@-
	moveq	#4,%d0
	moveq	#4,%d1
	moveq	#2,%d2
	moveq	#2,%d3
	moveq	#40,%d4
	movew	#384,%d5
	moveq	#-1,%d6
	bsr	blit
	movel	%sp@,%a1
	moveq	#0,%d6				| r * 4 + c
	movew	%d6,%a6@(cell-vars)
2:	movew	%a6@(cell-vars),%d6
	movew	%d6,%d0
	andw	#3,%d0				| c
	movew	%d6,%d1
	lsrw	#2,%d1				| r
	movel	%sp@,%a1
	movel	%a4,%a0
	addl	#MASTER+16*160+2,%a0
	movew	%d0,%d2
	addw	%d2,%d2
	addw	%d2,%a1
	addw	%d2,%d2
	addw	%d2,%a0
	movew	%d1,%d2
	mulu	#80,%d2
	addl	%d2,%a1
	addl	%d2,%a0
	addl	%d2,%a0
	movew	%d7,%d2				| (k - c - (16 + r)) mod 3
	subw	%d0,%d2
	subw	%d1,%d2
	addw	#8,%d2				| -16 = 8 mod 3
	andl	#0xffff,%d2
	divu	#3,%d2
	swap	%d2
	addw	%d2,%d2
	lea	masks(%pc),%a3
	movew	%a3@(0,%d2:w),%d6
	moveq	#13,%d4				| words per line in this column
	movew	#480-12*12,%d1
	movew	#240-6*12,%d3
	tstw	%d0
	bne	3f
	moveq	#14,%d4
	movew	#480-12*13,%d1
	movew	#240-6*13,%d3
3:	moveq	#12,%d0
	moveq	#6,%d2
	movew	#128,%d5
	bsr	blit
	addqw	#1,%a6@(cell-vars)
	movew	%a6@(cell-vars),%d6
	movew	%d6,%d0
	andw	#3,%d0
	cmpw	#3,%d0
	bne	4f
	addqw	#1,%a6@(cell-vars)
4:	cmpw	#11,%d6
	bcs	2b
	movel	%sp@+,%a1
	lea	%a1@(SCREEN),%a1
	addqw	#1,%d7
	cmpw	#3,%d7
	bne	1b
	rts

| a0 source, a1 destination, d0/d1 source x/y increment, d2/d3 destination x/y
| increment, d4 words, d5 lines, d6 mask. Shared bus, restarted at once, so
| interrupts still get through.
blit:	movew	%d0,0xffff8a20:w
	movew	%d1,0xffff8a22:w
	movel	%a0,0xffff8a24:w
	movew	%d6,0xffff8a28:w
	movew	%d6,0xffff8a2a:w
	movew	%d6,0xffff8a2c:w
	movew	%d2,0xffff8a2e:w
	movew	%d3,0xffff8a30:w
	movel	%a1,0xffff8a32:w
	movew	%d4,0xffff8a36:w
	movew	%d5,0xffff8a38:w
	movew	#0x0203,0xffff8a3a:w		| source, replace
	movew	#0x8000,0xffff8a3c:w
1:	bset	#7,0xffff8a3c:w
	nop
	bne	1b
	rts

vbl:	moveml	%d0/%a0,%sp@-
	lea	vars(%pc),%a0
	movel	%a0@(base-vars),%d0
	cmpw	#2,%a0@(method-vars)
	bcs	2f				| mono: always the first screen
	addql	#1,%a0@(frame-vars)
	cmpl	#3,%a0@(frame-vars)
	bcs	1f
	clrl	%a0@(frame-vars)
1:	tstl	%a0@(frame-vars)
	beq	2f
	addl	#SCREEN,%d0
	btst	#1,%a0@(frame-vars+3)
	beq	2f
	addl	#SCREEN,%d0
2:	lsrl	#8,%d0
	moveb	%d0,0xffff8203:w
	lsrl	#8,%d0
	moveb	%d0,0xffff8201:w
	movel	%a0@(oldvbl-vars),%a0@(chain-vars)
	moveml	%sp@+,%d0/%a0
	movel	chain(%pc),%sp@-		| on to TOS's own handler
	rts

	.balign	2
masks:	.word	P0,P1,P2
names:	.ascii	"1 Mono, processor                      steps/s: "
	.ascii	"2 Mono, blitter                        steps/s: "
	.ascii	"3 Grey, processor rebuilds all         steps/s: "
	.ascii	"4 Grey, blitter rebuilds all           steps/s: "
	.ascii	"5 Grey, blitter moves finished screens steps/s: "
msg_rez:.asciz	"SCROLL4 needs ST high resolution.\r\n"
msg_mem:.asciz	"SCROLL4 needs 157 KB of free memory.\r\n"

	.balign	4
vars:					| in the text, to stay near the code
base:	.long	0
frame:	.long	0
since:	.long	0
oldvbl:	.long	0
chain:	.long	0
oldssp:	.long	0
method:	.word	0
row:	.word	0
steps:	.word	0
cell:	.word	0
blitter:.word	0
paused:	.word	0
oldhi:	.byte	0
oldmid:	.byte	0
	.balign	4
	.skip	2048
stack_end:
rows:	.incbin	"/out/rows.bin"
