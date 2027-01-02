# Fluid, previous locked, including wall paths
# Worker SHA-256 bae7806f6a549ee0493f3a1d12c0b497070d254be2276b7ba613ea47da978d8f
10003103c       mov     w3, w4
100031040       add     x2, x7, x4
100031044       add     x2, x2, x2, lsl #3
100031048       add     x1, x12, x2, lsl #2
10003104c       ldp     s27, s28, [x1]
100031050       fadd    s7, s27, s28
100031054       ldp     s6, s5, [x1, #0x8]
100031058       fadd    s7, s7, s6
10003105c       fadd    s7, s7, s5
100031060       ldp     s4, s3, [x1, #0x10]
100031064       fadd    s7, s7, s4
100031068       fadd    s7, s7, s3
10003106c       ldp     s2, s1, [x1, #0x18]
100031070       fadd    s7, s7, s2
100031074       fadd    s7, s7, s1
100031078       ldr     s0, [x1, #0x20]
10003107c       fadd    s7, s7, s0
100031080       fsub    s28, s28, s3
100031084       fadd    s28, s28, s5
100031088       fsub    s28, s28, s1
10003108c       fsub    s28, s28, s4
100031090       fadd    s28, s28, s0
100031094       fdiv    s28, s28, s7
100031098       fsub    s6, s6, s2
10003109c       fadd    s6, s6, s5
1000310a0       fsub    s6, s6, s1
1000310a4       fadd    s6, s6, s4
1000310a8       fsub    s6, s6, s0
1000310ac       fdiv    s6, s6, s7
1000310b0       fmul    s5, s28, s28
1000310b4       fmul    s4, s6, s6
1000310b8       fadd    s5, s5, s4
1000310bc       fmul    s5, s5, s22
1000310c0       fsub    s5, s23, s5
1000310c4       fmul    s4, s7, s24
1000310c8       fmul    s4, s4, s5
1000310cc       fsub    s4, s27, s4
1000310d0       fmul    s4, s4, s25
1000310d4       fsub    s27, s27, s4
1000310d8       ldur    q4, [x1, #0x4]
1000310dc       ldur    q3, [x1, #0x14]
1000310e0       fadd.4s v2, v4, v3
1000310e4       fmul.4s v2, v2, v21[0]
1000310e8       fmul.4s v7, v26, v7[0]
1000310ec       dup.4s  v5, v5[0]
1000310f0       dup.4s  v1, v28[0]
1000310f4       fmul    s0, s28, s20
1000310f8       mov.s   v1[1], v0[0]
1000310fc       fneg    s28, s28
100031100       mov.s   v1[3], v28[0]
100031104       dup.4s  v28, v6[0]
100031108       fmul    s6, s6, s20
10003110c       mov.s   v28[0], v6[0]
100031110       fadd.4s v28, v1, v28
100031114       fmul.4s v6, v28, v19[0]
100031118       fmul.4s v6, v6, v28
10003111c       fadd.4s v6, v5, v6
100031120       fmul.4s v6, v7, v6
100031124       fsub.4s v6, v2, v6
100031128       fmul.4s v6, v6, v18[0]
10003112c       fsub.4s v5, v4, v6
100031130       fsub.4s v4, v4, v3
100031134       fmul.4s v4, v4, v21[0]
100031138       fmul.4s v7, v7, v17[0]
10003113c       fmul.4s v28, v7, v28
100031140       fsub.4s v28, v4, v28
100031144       fmul.4s v28, v28, v16[0]
100031148       fsub.4s v7, v5, v28
10003114c       fsub.4s v6, v3, v6
100031150       fadd.4s v28, v6, v28
100031154       str     s27, [x13, x2, lsl #2]
100031158       add     w1, w3, #0x10
10003115c       add     x0, x2, #0x4
100031160       cmp     w8, #0x10
100031164       b.ge    0x100031180
100031168       add     w30, w3, #0x11
10003116c       and     w30, w30, #0xf
100031170       add     x30, x7, x30
100031174       add     x30, x30, x30, lsl #3
100031178       add     x30, x30, #0x1
10003117c       b       0x100031184
100031180       add     x30, x2, #0x5
100031184       tbnz    w8, #0x1f, 0x1000311a0
100031188       add     w22, w3, #0xf
10003118c       and     w22, w22, #0xf
100031190       add     x22, x7, x22
100031194       add     x22, x22, x22, lsl #3
100031198       add     x22, x22, #0x5
10003119c       b       0x1000311a4
1000311a0       add     x22, x2, #0x1
1000311a4       fmov    s27, s7
1000311a8       str     s27, [x13, x30, lsl #2]
1000311ac       fmov    s27, s28
1000311b0       str     s27, [x13, x22, lsl #2]
1000311b4       add     w30, w8, #0x1
1000311b8       cmp     w30, #0x10
1000311bc       b.ge    0x1000311d4
1000311c0       and     w22, w1, #0xf
1000311c4       add     x22, x5, x22
1000311c8       add     x22, x22, x22, lsl #3
1000311cc       add     x22, x22, #0x2
1000311d0       b       0x1000311d8
1000311d4       add     x22, x2, #0x6
1000311d8       sub     w23, w8, #0x1
1000311dc       tbnz    w23, #0x1f, 0x1000311f4
1000311e0       and     w1, w1, #0xf
1000311e4       add     x1, x6, x1
1000311e8       add     x1, x1, x1, lsl #3
1000311ec       add     x1, x1, #0x6
1000311f0       b       0x1000311f8
1000311f4       add     x1, x2, #0x2
1000311f8       dup.4s  v27, v7[1]
1000311fc       str     s27, [x13, x22, lsl #2]
100031200       dup.4s  v27, v28[1]
100031204       str     s27, [x13, x1, lsl #2]
100031208       cmp     w30, #0x10
10003120c       b.ge    0x100031228
100031210       add     w1, w3, #0x11
100031214       and     w1, w1, #0xf
100031218       add     x1, x5, x1
10003121c       add     x1, x1, x1, lsl #3
100031220       add     x1, x1, #0x3
100031224       b       0x10003122c
100031228       add     x1, x2, #0x7
10003122c       tbnz    w23, #0x1f, 0x100031248
100031230       add     w22, w3, #0xf
100031234       and     w22, w22, #0xf
100031238       add     x22, x6, x22
10003123c       add     x22, x22, x22, lsl #3
100031240       add     x22, x22, #0x7
100031244       b       0x10003124c
100031248       add     x22, x2, #0x3
10003124c       dup.4s  v27, v7[2]
100031250       str     s27, [x13, x1, lsl #2]
100031254       dup.4s  v27, v28[2]
100031258       str     s27, [x13, x22, lsl #2]
10003125c       cmp     w30, #0x10
100031260       b.ge    0x10003127c
100031264       add     w2, w3, #0xf
100031268       and     w2, w2, #0xf
10003126c       add     x2, x5, x2
100031270       add     x2, x2, x2, lsl #3
100031274       add     x2, x2, #0x4
100031278       b       0x100031280
10003127c       add     x2, x2, #0x8
100031280       tbnz    w23, #0x1f, 0x100031298
100031284       add     w3, w3, #0x11
100031288       and     w3, w3, #0xf
10003128c       add     x3, x6, x3
100031290       add     x3, x3, x3, lsl #3
100031294       add     x0, x3, #0x8
100031298       dup.4s  v27, v7[3]
10003129c       str     s27, [x13, x2, lsl #2]
1000312a0       dup.4s  v27, v28[3]
1000312a4       str     s27, [x13, x0, lsl #2]
1000312a8       add     x4, x4, #0x1
1000312ac       cmp     x4, #0x10
1000312b0       b.lt    0x10003103c

# Fluid, locked, interior loop
# Worker SHA-256 ad13ddeac6c10387270b13c4dd0a2810f0fdb5a5dc7683f71ac83be901da7e15
100031128       ldp     s7, s6, [x19, #-0x14]
10003112c       fadd    s5, s7, s6
100031130       ldp     s4, s3, [x19, #-0xc]
100031134       fadd    s5, s5, s4
100031138       fadd    s5, s5, s3
10003113c       ldp     s2, s1, [x19, #-0x4]
100031140       fadd    s5, s5, s2
100031144       fadd    s5, s5, s1
100031148       ldp     s0, s8, [x19, #0x4]
10003114c       fadd    s5, s5, s0
100031150       fadd    s5, s5, s8
100031154       ldr     s9, [x19, #0xc]
100031158       fadd    s5, s5, s9
10003115c       fsub    s6, s6, s1
100031160       fadd    s6, s6, s3
100031164       fsub    s6, s6, s8
100031168       fsub    s6, s6, s2
10003116c       fadd    s6, s6, s9
100031170       fdiv    s6, s6, s5
100031174       fsub    s4, s4, s0
100031178       fadd    s4, s4, s3
10003117c       fsub    s4, s4, s8
100031180       fadd    s4, s4, s2
100031184       fsub    s4, s4, s9
100031188       fdiv    s4, s4, s5
10003118c       fmul    s3, s6, s6
100031190       fmul    s2, s4, s4
100031194       fadd    s3, s3, s2
100031198       fmul    s3, s3, s26
10003119c       fsub    s3, s27, s3
1000311a0       fmul    s2, s5, s28
1000311a4       fmul    s2, s2, s3
1000311a8       fsub    s2, s7, s2
1000311ac       fmul    s2, s2, s22
1000311b0       fsub    s7, s7, s2
1000311b4       ldur    q2, [x19, #-0x10]
1000311b8       ldr     q1, [x19], #0x24
1000311bc       fadd.4s v0, v2, v1
1000311c0       fmul.4s v0, v0, v20
1000311c4       fmul.4s v5, v16, v5[0]
1000311c8       dup.4s  v3, v3[0]
1000311cc       fmul.4s v6, v17, v6[0]
1000311d0       eor.16b v6, v6, v18
1000311d4       fmul.4s v4, v19, v4[0]
1000311d8       fadd.4s v6, v6, v4
1000311dc       fmul.4s v4, v6, v21
1000311e0       fmul.4s v4, v4, v6
1000311e4       fadd.4s v4, v3, v4
1000311e8       fmul.4s v4, v5, v4
1000311ec       fsub.4s v4, v0, v4
1000311f0       fmul.4s v4, v4, v23
1000311f4       fsub.4s v3, v2, v4
1000311f8       fsub.4s v2, v2, v1
1000311fc       fmul.4s v2, v2, v20
100031200       fmul.4s v5, v5, v24
100031204       fmul.4s v6, v5, v6
100031208       fsub.4s v6, v2, v6
10003120c       fmul.4s v6, v6, v25
100031210       fsub.4s v5, v3, v6
100031214       fsub.4s v4, v1, v4
100031218       fadd.4s v6, v4, v6
10003121c       str     s7, [x9], #0x24
100031220       add     w21, w30, #0x10
100031224       add     w12, w30, #0x11
100031228       and     w12, w12, #0xf
10003122c       add     x12, x12, x12, lsl #3
100031230       add     w11, w30, #0xf
100031234       and     w11, w11, #0xf
100031238       add     x11, x11, x11, lsl #3
10003123c       fmov    s7, s5
100031240       str     s7, [x24, x12, lsl #2]
100031244       fmov    s7, s6
100031248       str     s7, [x25, x11, lsl #2]
10003124c       and     w21, w21, #0xf
100031250       add     x21, x21, x21, lsl #3
100031254       dup.4s  v7, v5[1]
100031258       str     s7, [x26, x21, lsl #2]
10003125c       dup.4s  v7, v6[1]
100031260       str     s7, [x27, x21, lsl #2]
100031264       dup.4s  v7, v5[2]
100031268       str     s7, [x28, x12, lsl #2]
10003126c       dup.4s  v7, v6[2]
100031270       str     s7, [x20, x11, lsl #2]
100031274       dup.4s  v7, v5[3]
100031278       str     s7, [x23, x11, lsl #2]
10003127c       dup.4s  v7, v6[3]
100031280       str     s7, [x22, x12, lsl #2]
100031284       add     x30, x30, #0x1
100031288       cmp     x30, #0x10
10003128c       b.lt    0x100031128

# LZMA, locked, paired child descent
# Worker SHA-256 b52af20fed6aa5ed575f76b325f07a86265d97b645f488d5fffd48c1a80970ef
10000b438       sub     w30, w10, w1
10000b43c       cmp     x13, x30
10000b440       csel    w21, w14, wzr, lo
10000b444       sub     x22, x13, x30
10000b448       add     x21, x22, x21
10000b44c       add     x21, x12, x21, lsl #3
10000b450       prfm    pldl1keep, [x21]
10000b454       sub     x22, x3, x30
10000b458       cmp     w4, w2
10000b45c       csel    w23, w4, w2, lo
10000b460       ldrb    w24, [x22, x23]
10000b464       ldrb    w25, [x3, x23]
10000b468       cmp     w24, w25
10000b46c       b.ne    0x10000b510
10000b470       ldr     w24, [x21]
10000b474       add     w25, w23, #0x1
10000b478       cmp     w25, w0
10000b47c       b.eq    0x10000b4cc
10000b480       ldrb    w26, [x22, x25]
10000b484       ldrb    w27, [x3, x25]
10000b488       cmp     w26, w27
10000b48c       b.ne    0x10000b4cc
10000b490       add     w23, w23, #0x2
10000b494       cmp     w23, w0
10000b498       b.ne    0x10000b4a4
10000b49c       mov     x25, x23
10000b4a0       b       0x10000b4cc
10000b4a4       ldrb    w25, [x22, x23]
10000b4a8       ldrb    w26, [x3, x23]
10000b4ac       cmp     w25, w26
10000b4b0       b.eq    0x10000b4bc
10000b4b4       mov     x25, x23
10000b4b8       b       0x10000b4cc
10000b4bc       add     w23, w23, #0x1
10000b4c0       cmp     w23, w0
10000b4c4       b.ne    0x10000b4a4
10000b4c8       mov     x25, x23
10000b4cc       cmp     w9, w25
10000b4d0       b.lo    0x10000b4e0
10000b4d4       mov     x23, x25
10000b4d8       mov     x25, x9
10000b4dc       b       0x10000b4fc
10000b4e0       str     w25, [x20]
10000b4e4       sub     w9, w30, #0x1
10000b4e8       str     w9, [x20, #0x4]
10000b4ec       add     x20, x20, #0x8
10000b4f0       cmp     w25, w0
10000b4f4       b.eq    0x10000b554
10000b4f8       mov     x23, x25
10000b4fc       ldrb    w24, [x22, x23]
10000b500       ldrb    w9, [x3, x23]
10000b504       mov     x15, x9
10000b508       mov     x9, x25
10000b50c       mov     x25, x15
10000b510       add     x30, x21, #0x4
10000b514       cmp     w24, w25
10000b518       csel    x22, x8, x7, lt
10000b51c       csel    x26, x30, x21, lt
10000b520       str     w1, [x22]
10000b524       ldr     w1, [x26]
10000b528       csel    x7, x7, x21, lt
10000b52c       csel    x8, x30, x8, lt
10000b530       csel    w4, w4, w23, lt
10000b534       csel    w2, w23, w2, lt
10000b538       sub     w5, w5, #0x1
10000b53c       cbz     w5, 0x10000b548
10000b540       cmp     w6, w1
10000b544       b.lo    0x10000b438

# LZMA, previous locked, bit decision
# Worker SHA-256 af4910c0d69b6b8f06b11fa0eb2e1498561a28150841227ff5046eb6b4780566
10000f278       ldrh    w2, [x8, w7, uxtw #1]
10000f27c       cmp     w1, w28
10000f280       b.hs    0x10000f294
10000f284       lsl     w1, w1, #8
10000f288       ldrb    w21, [x23]
10000f28c       add     x23, x23, #0x1
10000f290       orr     w20, w21, w20, lsl #8
10000f294       lsr     w21, w1, #11
10000f298       mul     w21, w21, w2
10000f29c       cmp     w20, w21
10000f2a0       b.lo    0x10000f2c0
10000f2a4       sub     w1, w1, w21
10000f2a8       sub     w20, w20, w21
10000f2ac       sub     w2, w2, w2, lsr #5
10000f2b0       strh    w2, [x8, w7, uxtw #1]
10000f2b4       add     w7, w7, w7
10000f2b8       add     w7, w7, #0x1
10000f2bc       b       0x10000f2d4
10000f2c0       sub     w1, w27, w2
10000f2c4       add     w2, w2, w1, lsr #5
10000f2c8       strh    w2, [x8, w7, uxtw #1]
10000f2cc       add     w7, w7, w7
10000f2d0       mov     x1, x21
10000f2d4       ldrh    w2, [x8, w7, uxtw #1]

# LZMA, locked, bit decision
# Worker SHA-256 b52af20fed6aa5ed575f76b325f07a86265d97b645f488d5fffd48c1a80970ef
10000f604       ldrh    w7, [x8, w21, uxtw #1]
10000f608       cmp     w20, w6
10000f60c       b.hs    0x10000f620
10000f610       lsl     w20, w20, #8
10000f614       ldrb    w2, [x23]
10000f618       add     x23, x23, #0x1
10000f61c       orr     w22, w2, w22, lsl #8
10000f620       lsr     w2, w20, #11
10000f624       mul     w2, w2, w7
10000f628       sub     w1, w27, w7
10000f62c       add     w1, w7, w1, lsr #5
10000f630       add     w19, w21, w21
10000f634       sub     w20, w20, w2
10000f638       sub     w24, w22, w2
10000f63c       sub     w7, w7, w7, lsr #5
10000f640       cmp     w22, w2
10000f644       csel    w20, w2, w20, lo
10000f648       csel    w24, w22, w24, lo
10000f64c       cinc    w19, w19, hs
10000f650       csel    w7, w1, w7, lo
10000f654       strh    w7, [x8, w21, uxtw #1]
10000f658       ldrh    w7, [x8, w19, uxtw #1]
