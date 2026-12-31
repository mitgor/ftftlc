.section .boot,"ax"
.global _start
.literal_position
_start:
    /* Leave reset exception mode so hardware LOOP instructions iterate. */
    movi a2, 15
    wsr a2, ps
    rsync
    movi a1, 0x3ffef000
    call0 run
    waiti 0
1:  j 1b
.section .data,"aw"
.global corpus
.balign 16
corpus:
    .incbin "build/cases.bin"
