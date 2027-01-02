# PR #41, fluid interior loop, one cell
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

# 0.6.0, fluid interior path, first four cells
# Worker SHA-256 6b968e20eb94ec3f90fe07cd979d3de9470048e70fda15d1073c8e85bb9f1e1f
100031120       ldp     q28, q7, [x25]
100031124       ldur    q6, [x25, #0x24]
100031128       ldur    q5, [x25, #0x48]
10003112c       ldur    q4, [x25, #0x6c]
100031130       zip1.4s v3, v28, v6
100031134       zip1.4s v2, v5, v4
100031138       zip1.2d v1, v3, v2
10003113c       zip2.2d v3, v3, v2
100031140       zip2.4s v28, v28, v6
100031144       zip2.4s v6, v5, v4
100031148       zip1.2d v5, v28, v6
10003114c       zip2.2d v28, v28, v6
100031150       ldur    q6, [x25, #0x34]
100031154       ldur    q4, [x25, #0x58]
100031158       ldur    q2, [x25, #0x7c]
10003115c       zip1.4s v0, v7, v6
100031160       zip1.4s v16, v4, v2
100031164       zip1.2d v17, v0, v16
100031168       zip2.2d v16, v0, v16
10003116c       zip2.4s v7, v7, v6
100031170       zip2.4s v6, v4, v2
100031174       zip1.2d v4, v7, v6
100031178       zip2.2d v7, v7, v6
10003117c       ldr     s6, [x25, #0x20]
100031180       ldr     s2, [x25, #0x44]
100031184       ldr     s0, [x25, #0x68]
100031188       ldr     s8, [x25, #0x8c]
10003118c       mov.16b v18, v8
100031190       zip1.4s v6, v6, v2
100031194       zip1.4s v18, v0, v18
100031198       zip1.2d v18, v6, v18
10003119c       fadd.4s v6, v1, v3
1000311a0       fadd.4s v6, v6, v5
1000311a4       fadd.4s v6, v6, v28
1000311a8       fadd.4s v6, v6, v17
1000311ac       fadd.4s v6, v6, v16
1000311b0       fadd.4s v6, v6, v4
1000311b4       fadd.4s v6, v6, v7
1000311b8       fadd.4s v6, v6, v18
1000311bc       ldr     q30, [sp, #0xa0]
1000311c0       fmul.4s v2, v6, v30
1000311c4       fsub.4s v0, v3, v16
1000311c8       fadd.4s v21, v0, v28
1000311cc       fsub.4s v21, v21, v7
1000311d0       fsub.4s v21, v21, v17
1000311d4       fadd.4s v21, v21, v18
1000311d8       fdiv.4s v21, v21, v6
1000311dc       fmul.4s v26, v21, v21
1000311e0       fsub.4s v22, v5, v4
1000311e4       str     q22, [sp, #0x1a0]
1000311e8       fadd.4s v22, v22, v28
1000311ec       fsub.4s v22, v22, v7
1000311f0       fadd.4s v22, v22, v17
1000311f4       fsub.4s v22, v22, v18
1000311f8       fdiv.4s v22, v22, v6
1000311fc       fmul.4s v24, v22, v22
100031200       fadd.4s v24, v26, v24
100031204       ldr     q30, [sp, #0xc0]
100031208       fmul.4s v24, v24, v30
10003120c       ldr     q29, [sp, #0xb0]
100031210       fsub.4s v24, v29, v24
100031214       fmul.4s v26, v2, v24
100031218       fsub.4s v26, v1, v26
10003121c       fmul.4s v26, v26, v19
100031220       fsub.4s v29, v1, v26
100031224       str     q29, [sp, #0x1b0]
100031228       fadd.4s v2, v3, v16
10003122c       fmul.4s v2, v2, v20
100031230       ldr     q29, [sp, #0xd0]
100031234       fmul.4s v1, v29, v6
100031238       ldr     q30, [sp, #0xe0]
10003123c       fmul.4s v26, v22, v30
100031240       fadd.4s v26, v21, v26
100031244       ldr     q23, [sp, #0xf0]
100031248       fmul.4s v27, v26, v23
10003124c       fmul.4s v27, v27, v26
100031250       fadd.4s v27, v24, v27
100031254       fmul.4s v27, v1, v27
100031258       fsub.4s v27, v2, v27
10003125c       fmul.4s v27, v27, v19
100031260       fsub.4s v3, v3, v27
100031264       fmul.4s v2, v0, v20
100031268       ldr     q30, [sp, #0x100]
10003126c       fmul.4s v0, v1, v30
100031270       fmul.4s v26, v0, v26
100031274       fsub.4s v26, v2, v26
100031278       ldr     q25, [sp, #0x110]
10003127c       fmul.4s v26, v26, v25
100031280       fsub.4s v3, v3, v26
100031284       fsub.4s v16, v16, v27
100031288       fadd.4s v16, v16, v26
10003128c       fadd.4s v26, v5, v4
100031290       fmul.4s v26, v26, v20
100031294       ldr     q30, [sp, #0xe0]
100031298       fmul.4s v27, v21, v30
10003129c       fadd.4s v27, v27, v22
1000312a0       fmul.4s v2, v27, v23
1000312a4       fmul.4s v2, v2, v27
1000312a8       fadd.4s v2, v24, v2
1000312ac       fmul.4s v2, v1, v2
1000312b0       fsub.4s v26, v26, v2
1000312b4       fmul.4s v26, v26, v19
1000312b8       fsub.4s v5, v5, v26
1000312bc       ldr     q29, [sp, #0x1a0]
1000312c0       fmul.4s v2, v29, v20
1000312c4       fmul.4s v27, v0, v27
1000312c8       fsub.4s v27, v2, v27
1000312cc       fmul.4s v27, v27, v25
1000312d0       fsub.4s v5, v5, v27
1000312d4       fsub.4s v26, v4, v26
1000312d8       fadd.4s v26, v26, v27
1000312dc       fadd.4s v27, v28, v7
1000312e0       fmul.4s v27, v27, v20
1000312e4       ldr     q29, [sp, #0x120]
1000312e8       fmul.4s v6, v29, v6
1000312ec       fadd.4s v4, v21, v22
1000312f0       fmul.4s v2, v4, v23
1000312f4       fmul.4s v2, v2, v4
1000312f8       fadd.4s v2, v24, v2
1000312fc       fmul.4s v2, v6, v2
100031300       fsub.4s v27, v27, v2
100031304       fmul.4s v27, v27, v19
100031308       fsub.4s v2, v28, v27
10003130c       fsub.4s v28, v28, v7
100031310       fmul.4s v28, v28, v20
100031314       ldr     q30, [sp, #0x100]
100031318       fmul.4s v1, v6, v30
10003131c       fmul.4s v4, v1, v4
100031320       fsub.4s v28, v28, v4
100031324       fmul.4s v28, v28, v25
100031328       fsub.4s v4, v2, v28
10003132c       fsub.4s v27, v7, v27
100031330       fadd.4s v27, v27, v28
100031334       fadd.4s v28, v17, v18
100031338       fmul.4s v28, v28, v20
10003133c       ldr     q30, [sp, #0x130]
100031340       eor.16b v21, v21, v30
100031344       fadd.4s v21, v21, v22
100031348       fmul.4s v22, v21, v23
10003134c       fmul.4s v22, v22, v21
100031350       fadd.4s v22, v24, v22
100031354       fmul.4s v22, v6, v22
100031358       fsub.4s v22, v28, v22
10003135c       fmul.4s v22, v22, v19
100031360       fsub.4s v24, v17, v22
100031364       fsub.4s v17, v17, v18
100031368       fmul.4s v17, v17, v20
10003136c       fmul.4s v21, v1, v21
100031370       fsub.4s v17, v17, v21
100031374       fmul.4s v17, v17, v25
100031378       fsub.4s v21, v24, v17
10003137c       fsub.4s v18, v18, v22
100031380       fadd.4s v17, v18, v17
100031384       ldr     q29, [sp, #0x1b0]
100031388       str     s29, [x26]
10003138c       str     s3, [x27, #0x24]
100031390       str     s16, [x20, #0x21c]
100031394       str     s5, [x28]
100031398       str     s26, [x10]
10003139c       str     s4, [x19, #0x24]
1000313a0       str     s27, [x9, #0x21c]
1000313a4       str     s21, [x24, #0x21c]
1000313a8       str     s17, [x23, #0x24]
1000313ac       add     x21, x22, #0x1
1000313b0       mul     x21, x21, x11
1000313b4       ldr     q29, [sp, #0x1b0]
1000313b8       dup.4s  v18, v29[1]
1000313bc       str     s18, [x8, x21]
1000313c0       dup.4s  v18, v3[1]
1000313c4       str     s18, [x27, #0x48]
1000313c8       dup.4s  v18, v16[1]
1000313cc       str     s18, [x20]
1000313d0       dup.4s  v18, v5[1]
1000313d4       str     s18, [x28, #0x24]
1000313d8       dup.4s  v18, v26[1]
1000313dc       str     s18, [x10, #0x24]
1000313e0       dup.4s  v18, v4[1]
1000313e4       str     s18, [x19, #0x48]
1000313e8       dup.4s  v18, v27[1]
1000313ec       str     s18, [x9]
1000313f0       dup.4s  v18, v21[1]
1000313f4       str     s18, [x24]
1000313f8       dup.4s  v18, v17[1]
1000313fc       str     s18, [x23, #0x48]
100031400       add     x21, x22, #0x2
100031404       mul     x21, x21, x11
100031408       ldr     q29, [sp, #0x1b0]
10003140c       dup.4s  v18, v29[2]
100031410       str     s18, [x8, x21]
100031414       dup.4s  v18, v3[2]
100031418       str     s18, [x27, #0x6c]
10003141c       dup.4s  v18, v16[2]
100031420       str     s18, [x20, #0x24]
100031424       dup.4s  v18, v5[2]
100031428       str     s18, [x28, #0x48]
10003142c       dup.4s  v18, v26[2]
100031430       str     s18, [x10, #0x48]
100031434       dup.4s  v18, v4[2]
100031438       str     s18, [x19, #0x6c]
10003143c       dup.4s  v18, v27[2]
100031440       str     s18, [x9, #0x24]
100031444       dup.4s  v18, v21[2]
100031448       str     s18, [x24, #0x24]
10003144c       dup.4s  v18, v17[2]
100031450       str     s18, [x23, #0x6c]
100031454       add     x21, x22, #0x3
100031458       mul     x21, x21, x11
10003145c       ldr     q29, [sp, #0x1b0]
100031460       dup.4s  v18, v29[3]
100031464       str     s18, [x8, x21]
100031468       dup.4s  v18, v3[3]
10003146c       str     s18, [x27, #0x90]
100031470       dup.4s  v16, v16[3]
100031474       str     s16, [x20, #0x48]
100031478       dup.4s  v16, v5[3]
10003147c       str     s16, [x28, #0x6c]
100031480       dup.4s  v16, v26[3]
100031484       str     s16, [x10, #0x6c]
100031488       dup.4s  v16, v4[3]
10003148c       str     s16, [x19, #0x90]
100031490       dup.4s  v16, v27[3]
100031494       str     s16, [x9, #0x48]
100031498       dup.4s  v16, v21[3]
10003149c       str     s16, [x24, #0x48]
1000314a0       dup.4s  v16, v17[3]
1000314a4       str     s16, [x23, #0x90]

# PR #41, encoder, cyclic index and prefetch
# Worker SHA-256 2253827e4b31c46a53c7da640cd2c5cf33f50bd2b3c73cf50421d35ccc48af8f
10000b438       sub     w30, w10, w1
10000b43c       cmp     x13, x30
10000b440       csel    w21, w14, wzr, lo
10000b444       sub     x22, x13, x30
10000b448       add     x21, x22, x21
10000b44c       add     x21, x12, x21, lsl #3
10000b450       prfm    pldl1keep, [x21]
10000b454       sub     x22, x3, x30

# 0.6.0, encoder, cyclic index and prefetch
# Worker SHA-256 afe4da99b6d8ce3230be3a1a9e4bcf5d952de2c1426b8163ad88a2f4537ac6e3
10000b438       sub     w30, w10, w1
10000b43c       subs    x21, x13, x30
10000b440       csel    w22, w14, wzr, lo
10000b444       add     x21, x21, x22
10000b448       add     x21, x12, x21, lsl #3
10000b44c       prfm    pldl1keep, [x21]
10000b450       sub     x22, x3, x30

# PR #41, decoder, unrolled range decision
# Worker SHA-256 2253827e4b31c46a53c7da640cd2c5cf33f50bd2b3c73cf50421d35ccc48af8f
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

# 0.6.0, decoder, unrolled range decision
# Worker SHA-256 afe4da99b6d8ce3230be3a1a9e4bcf5d952de2c1426b8163ad88a2f4537ac6e3
10000f580       ldrh    w7, [x8, w24, uxtw #1]
10000f584       cmp     w19, w6
10000f588       b.hs    0x10000f59c
10000f58c       lsl     w19, w19, #8
10000f590       ldrb    w2, [x23]
10000f594       add     x23, x23, #0x1
10000f598       orr     w20, w2, w20, lsl #8
10000f59c       lsr     w2, w19, #11
10000f5a0       mul     w2, w2, w7
10000f5a4       sub     w1, w27, w7
10000f5a8       add     w1, w7, w1, lsr #5
10000f5ac       sub     w19, w19, w2
10000f5b0       subs    w21, w20, w2
10000f5b4       sub     w7, w7, w7, lsr #5
10000f5b8       csel    w19, w2, w19, lo
10000f5bc       csel    w21, w20, w21, lo
10000f5c0       adc     w22, w24, w24
10000f5c4       csel    w7, w1, w7, lo
10000f5c8       strh    w7, [x8, w24, uxtw #1]
10000f5cc       ldrh    w7, [x8, w22, uxtw #1]
