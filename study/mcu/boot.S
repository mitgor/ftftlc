.section .boot,"ax"
.global _start
.literal_position
_start:
    /* Enable register windows and hardware loops, mask interrupts. */
    movi a2, 0x4000f
    wsr a2, ps
    rsync
    movi a1, STACK_TOP
    call8 run
    waiti 0
1:  j 1b
.section .data,"aw"
.global corpus
.balign 16
corpus:
    .incbin "build/cases.bin"
