| GREY4.PRG: cycles prepared mono screens at VBL to show greys on an SM124.
| Needs ST high resolution, 1 MB and GREY4.DAT (mkgrey.py) in its folder.
| Keys: 1-7 phase scheme, P pause/resume, Esc or Q quit.
| Position independent: no relocation table is written (see mkprg.py).

	.equ	SCREEN, 32000
	.equ	DATLEN, 20*SCREEN

	.section .text.entry,"ax"
	.globl	_start
_start:
	movel	%sp@(4),%a5			| basepage
	lea	stack_end(%pc),%sp
	movel	%a5@(12),%d0			| text + data + bss + basepage
	addl	%a5@(20),%d0
	addl	%a5@(28),%d0
	addl	#256,%d0
	movel	%d0,%sp@-			| Mshrink
	movel	%a5,%sp@-
	clrw	%sp@-
	movew	#0x4a,%sp@-
	trap	#1
	lea	%sp@(12),%sp

	movew	#4,%sp@-			| Getrez
	trap	#14
	addql	#2,%sp
	lea	msg_rez(%pc),%a3
	cmpw	#2,%d0
	bne	fail

	movel	#DATLEN+256,%sp@-		| Malloc
	movew	#0x48,%sp@-
	trap	#1
	addql	#6,%sp
	lea	msg_mem(%pc),%a3
	tstl	%d0
	beq	fail
	addl	#255,%d0			| the ST's screen base is 256-byte aligned
	clrb	%d0
	movel	%d0,%a4

	clrw	%sp@-				| Fopen, read only
	pea	datname(%pc)
	movew	#0x3d,%sp@-
	trap	#1
	addql	#8,%sp
	lea	msg_dat(%pc),%a3
	tstl	%d0
	bmi	fail
	movew	%d0,%d7
	movel	%a4,%sp@-			| Fread
	movel	#DATLEN,%sp@-
	movew	%d7,%sp@-
	movew	#0x3f,%sp@-
	trap	#1
	lea	%sp@(12),%sp
	movel	%d0,%d6
	movew	%d7,%sp@-			| Fclose
	movew	#0x3e,%sp@-
	trap	#1
	addql	#4,%sp
	cmpl	#DATLEN,%d6
	bne	fail

	clrl	%sp@-				| Super(0)
	movew	#0x20,%sp@-
	trap	#1
	addql	#6,%sp
	lea	vars(%pc),%a6
	movel	%d0,%a6@(oldssp-vars)

	moveq	#0,%d0				| start with scheme 1
	bsr	select
	moveb	0xffff8201:w,%a6@(oldhi-vars)
	moveb	0xffff8203:w,%a6@(oldmid-vars)
	movew	%sr,%d3
	oriw	#0x0700,%sr
	movel	0x70:w,%a6@(oldvbl-vars)
	lea	vbl(%pc),%a0
	movel	%a0,0x70:w
	movew	%d3,%sr

key:	movew	#7,%sp@-			| Crawcin
	trap	#1
	addql	#2,%sp
	lea	vars(%pc),%a6
	cmpb	#27,%d0
	beq	quit
	moveb	%d0,%d1
	orib	#0x20,%d1
	cmpb	#'q',%d1
	beq	quit
	cmpb	#'p',%d1
	bne	1f
	notw	%a6@(paused-vars)
	bra	key
1:	subib	#'1',%d0
	cmpib	#6,%d0
	bhi	key
	andw	#7,%d0
	bsr	select
	bra	key

quit:	oriw	#0x0700,%sr
	movel	%a6@(oldvbl-vars),0x70:w
	moveb	%a6@(oldhi-vars),0xffff8201:w
	moveb	%a6@(oldmid-vars),0xffff8203:w
	andiw	#0xf8ff,%sr
	oriw	#0x0300,%sr
	movel	%a6@(oldssp-vars),%sp@-		| Super(old)
	movew	#0x20,%sp@-
	trap	#1
	addql	#6,%sp
	clrw	%sp@-				| Pterm(0)
	bra	term

fail:	movel	%a3,%sp@-			| Cconws, wait for a key, Pterm(1)
	movew	#9,%sp@-
	trap	#1
	addql	#6,%sp
	movew	#7,%sp@-
	trap	#1
	addql	#2,%sp
	movew	#1,%sp@-
term:	movew	#0x4c,%sp@-
	trap	#1

| d0 = scheme 0..6, a4 = screens, a6 = vars
select:	mulu	#6,%d0
	lea	sets(%pc),%a0
	addw	%d0,%a0
	movel	%a4,%d1
	addl	%a0@+,%d1			| first screen
	moveq	#0,%d2
	movew	%a0@,%d2
	mulu	#SCREEN,%d2
	addl	%d1,%d2				| behind the last one
	movew	%sr,%d3
	oriw	#0x0700,%sr
	movel	%d1,%a6@(first-vars)
	movel	%d1,%a6@(current-vars)
	movel	%d2,%a6@(end-vars)
	clrw	%a6@(paused-vars)
	movew	%d3,%sr
	rts

vbl:	moveml	%d0/%a0,%sp@-
	lea	vars(%pc),%a0
	movel	%a0@(current-vars),%d0
	tstw	%a0@(paused-vars)
	bne	2f
	addl	#SCREEN,%d0
	cmpl	%a0@(end-vars),%d0
	bcs	1f
	movel	%a0@(first-vars),%d0
1:	movel	%d0,%a0@(current-vars)
2:	lsrl	#8,%d0
	moveb	%d0,0xffff8203:w
	lsrl	#8,%d0
	moveb	%d0,0xffff8201:w
	movel	%a0@(oldvbl-vars),%d0		| on to TOS's own handler
	movel	%d0,%a0@(chain-vars)
	moveml	%sp@+,%d0/%a0
	movel	chain(%pc),%sp@-
	rts

	.balign	2
sets:	.long	0
	.word	3
	.long	3*SCREEN
	.word	3
	.long	6*SCREEN
	.word	3
	.long	9*SCREEN
	.word	2
	.long	11*SCREEN
	.word	3
	.long	14*SCREEN
	.word	3
	.long	17*SCREEN
	.word	3
datname:.asciz	"GREY4.DAT"
msg_rez:.asciz	"GREY4 needs ST high resolution.\r\n"
msg_mem:.asciz	"GREY4 needs 626 KB of free memory.\r\n"
msg_dat:.asciz	"GREY4.DAT is missing or damaged.\r\n"

	.bss
	.balign	4
vars:
first:	.skip	4
current:.skip	4
end:	.skip	4
oldvbl:	.skip	4
chain:	.skip	4
oldssp:	.skip	4
paused:	.skip	2
oldhi:	.skip	1
oldmid:	.skip	1
	.balign	4
stack:	.skip	4096
stack_end:
