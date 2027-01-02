// Heap descent | FTFTLC 0.5.0 | arm64-macos -O3
// Worker SHA-256 e1e0326162c11f3b776a5e83ed80ef10b34b6aa144c134644cf3a58c5500227f
100005774:      lsl     w13, w11, #1
100005778:      add     w13, w13, #0x1
10000577c:      cmp     w13, w9
100005780:      b.hs    0x1000057d4 <__text+0x47d4>
100005784:      add     x14, x2, #0x4
100005788:      add     w8, w13, #0x1
10000578c:      ldr     w7, [x2, w13, uxtw #2]
100005790:      cmp     w8, w9
100005794:      b.hs    0x1000057ac <__text+0x47ac>
100005798:      ldr     w6, [x14, w13, uxtw #2]
10000579c:      cmp     w7, w6
1000057a0:      csel    w8, w8, w13, lo
1000057a4:      csel    w7, w6, w7, lo
1000057a8:      b       0x1000057b0 <__text+0x47b0>
1000057ac:      mov     x8, x13
1000057b0:      cmp     w7, w12
1000057b4:      b.ls    0x1000057d4 <__text+0x47d4>
1000057b8:      str     w7, [x2, w11, uxtw #2]
1000057bc:      lsl     w11, w8, #1
1000057c0:      add     w13, w11, #0x1
1000057c4:      cmp     w13, w9
1000057c8:      mov     x11, x8
1000057cc:      b.lo    0x100005788 <__text+0x4788>
1000057d0:      mov     x11, x8
1000057d4:      str     w12, [x2, w11, uxtw #2]
1000057d8:      cmp     w9, #0x1
1000057dc:      b.hi    0x100005748 <__text+0x4748>

// Heap descent | FTFTLC current | arm64-macos -O3
// Worker SHA-256 d7ead628cf952d5335de05b5f8017f95080572f2ad5227ed70aeb9cb4cf46643
100005774:      lsl     w13, w11, #1
100005778:      add     w13, w13, #0x1
10000577c:      cmp     w13, w9
100005780:      b.hs    0x100005824 <__text+0x4824>
100005784:      add     x14, x2, #0x4
100005788:      sub     w8, w9, #0x1
10000578c:      cmp     w13, w8
100005790:      b.hs    0x1000057e0 <__text+0x47e0>
100005794:      ldr     w7, [x2, w13, uxtw #2]
100005798:      ldr     w6, [x14, w13, uxtw #2]
10000579c:      lsl     w5, w13, #1
1000057a0:      add     w4, w5, #0x3
1000057a4:      cmp     w7, w6
1000057a8:      cinc    w3, w13, lo
1000057ac:      csinc   w13, w4, w5, lo
1000057b0:      csel    w7, w6, w7, lo
1000057b4:      cmp     w7, w12
1000057b8:      b.ls    0x100005824 <__text+0x4824>
1000057bc:      str     w7, [x2, w11, uxtw #2]
1000057c0:      cmp     w13, w8
1000057c4:      mov     x11, x3
1000057c8:      b.lo    0x100005794 <__text+0x4794>
1000057cc:      b.ne    0x1000057d8 <__text+0x47d8>
1000057d0:      mov     x11, x3
1000057d4:      b       0x1000057e0 <__text+0x47e0>
1000057d8:      mov     x11, x3
1000057dc:      b       0x100005824 <__text+0x4824>
1000057e0:      add     w8, w13, #0x1
1000057e4:      ldr     w7, [x2, w13, uxtw #2]
1000057e8:      cmp     w8, w9
1000057ec:      b.hs    0x100005838 <__text+0x4838>
1000057f0:      ldr     w6, [x14, w13, uxtw #2]
1000057f4:      cmp     w7, w6
1000057f8:      csel    w8, w8, w13, lo
1000057fc:      csel    w7, w6, w7, lo
100005800:      cmp     w7, w12
100005804:      b.ls    0x100005824 <__text+0x4824>
100005808:      str     w7, [x2, w11, uxtw #2]
10000580c:      lsl     w11, w8, #1
100005810:      add     w13, w11, #0x1
100005814:      cmp     w13, w9
100005818:      mov     x11, x8
10000581c:      b.lo    0x1000057e0 <__text+0x47e0>
100005820:      mov     x11, x8
100005824:      str     w12, [x2, w11, uxtw #2]
100005828:      cmp     w9, #0x1
10000582c:      b.hi    0x100005748 <__text+0x4748>
100005830:      mov     x0, x1
100005834:      ret
100005838:      mov     x8, x13
10000583c:      b       0x100005800 <__text+0x4800>

// Heap descent | FTLC 0.6.2 | arm64-macos -O3
// Worker SHA-256 b2e7c03fede19b9bed92968ef4dfe6b8d585a79add2324c5b3abd3c3bd77ad18
1000051e4:      lsl     w13, w11, #1
1000051e8:      add     w13, w13, #0x1
1000051ec:      cmp     w13, w9
1000051f0:      b.hs    0x100005240 <__text+0x4240>
1000051f4:      lsl     w13, w11, #1
1000051f8:      add     w14, w13, #0x1
1000051fc:      add     w13, w13, #0x2
100005200:      cmp     w13, w9
100005204:      b.hs    0x100005218 <__text+0x4218>
100005208:      ldr     w8, [x2, w14, uxtw #2]
10000520c:      ldr     w7, [x2, w13, uxtw #2]
100005210:      cmp     w8, w7
100005214:      csel    w14, w13, w14, lo
100005218:      ldr     w13, [x2, w14, uxtw #2]
10000521c:      cmp     w13, w12
100005220:      b.ls    0x100005240 <__text+0x4240>
100005224:      str     w13, [x2, w11, uxtw #2]
100005228:      lsl     w11, w14, #1
10000522c:      add     w11, w11, #0x1
100005230:      cmp     w11, w9
100005234:      mov     x11, x14
100005238:      b.lo    0x1000051f4 <__text+0x41f4>
10000523c:      mov     x11, x14
100005240:      str     w12, [x2, w11, uxtw #2]
100005244:      cmp     w9, #0x1
100005248:      b.hi    0x1000051b8 <__text+0x41b8>

// Heap descent | Apple Clang 21 | arm64-macos -O3
// Worker SHA-256 4666daeb3c4245f39db7bfeed878c26d8937cef524ba21c6bad8ce999bb84073
100001be4:      lsl     w14, w8, #1
100001be8:      mov     x13, x8
100001bec:      add     w12, w14, #0x2
100001bf0:      cmp     w12, w9
100001bf4:      b.hs    0x100001c18 <_heapsort+0x180>
100001bf8:      ldr     w14, [x2, w11, uxtw #2]
100001bfc:      ldr     w15, [x2, w12, uxtw #2]
100001c00:      cmp     w14, w15
100001c04:      csel    w12, w12, w11, lo
100001c08:      ldr     w11, [x2, w12, uxtw #2]
100001c0c:      cmp     w11, w10
100001c10:      b.hi    0x100001c28 <_heapsort+0x190>
100001c14:      b       0x100001b8c <_heapsort+0xf4>
100001c18:      mov     x12, x11
100001c1c:      ldr     w11, [x2, w12, uxtw #2]
100001c20:      cmp     w11, w10
100001c24:      b.ls    0x100001b8c <_heapsort+0xf4>
100001c28:      str     w11, [x2, w13, uxtw #2]
100001c2c:      lsl     w14, w12, #1
100001c30:      mov     w11, #0x1               ; =1
100001c34:      bfi     w11, w12, #1, #31
100001c38:      mov     x13, x12
100001c3c:      cmp     w11, w9
100001c40:      b.lo    0x100001bec <_heapsort+0x154>

// Heap descent | GCC 16.2 | arm64-macos -O3
// Worker SHA-256 c9ed6f40881842891ed10c703067e7476faa27eb6c073108cb686260c039f471
1000009e0:      ldr     w9, [x2, w0, uxtw #2]
1000009e4:      cmp     w9, w4
1000009e8:      b.ls    0x100000a38 <_heapsort+0x12c>
1000009ec:      lsl     w3, w0, #1
1000009f0:      mov     x8, x6
1000009f4:      mov     w4, w9
1000009f8:      ubfiz   x6, x5, #2, #32
1000009fc:      add     w3, w3, #0x1
100000a00:      mov     w5, w0
100000a04:      add     x0, x2, x6
100000a08:      cmp     w10, w4
100000a0c:      b.hs    0x100000a58 <_heapsort+0x14c>
100000a10:      str     w4, [x2, x6]
100000a14:      cmp     w3, w7
100000a18:      b.hs    0x100000a84 <_heapsort+0x178>
100000a1c:      add     w0, w5, #0x1
100000a20:      ldr     w4, [x2, w3, uxtw #2]
100000a24:      add     x8, x2, w3, uxtw #2
100000a28:      lsl     w0, w0, #1
100000a2c:      add     x6, x2, w0, uxtw #2
100000a30:      cmp     w0, w7
100000a34:      b.lo    0x1000009e0 <_heapsort+0xd4>
100000a38:      mov     w0, w3
100000a3c:      ubfiz   x6, x5, #2, #32
100000a40:      lsl     w3, w0, #1
100000a44:      mov     w5, w0
100000a48:      add     w3, w3, #0x1
100000a4c:      add     x0, x2, x6
100000a50:      cmp     w10, w4
100000a54:      b.lo    0x100000a10 <_heapsort+0x104>

// Block SAD | FTFTLC 0.5.0 | arm64-macos -O3
// Worker SHA-256 fb740732b41be3f08f849927f77b28691b689b7f32b1d56ef3908bf59a43dad6
100001200:      movi.2d v17, #0000000000000000
100001204:      movi.2d v18, #0000000000000000
100001208:      movi.2d v19, #0000000000000000
10000120c:      movi.2d v20, #0000000000000000
100001210:      movi.2d v21, #0000000000000000
100001214:      ldp     q22, q23, [x10]
100001218:      ldp     q24, q25, [x10, #0x20]
10000121c:      ldp     q26, q27, [x12, #0x20]
100001220:      ldp     q28, q7, [x12]
100001224:      uabd.16b        v22, v22, v28
100001228:      udot.4s v17, v22, v16
10000122c:      uabd.16b        v22, v23, v7
100001230:      udot.4s v21, v22, v16
100001234:      uabd.16b        v22, v24, v26
100001238:      udot.4s v17, v22, v16
10000123c:      uabd.16b        v22, v25, v27
100001240:      udot.4s v21, v22, v16
100001244:      ldp     q22, q23, [x10, #0x40]
100001248:      ldp     q24, q25, [x10, #0x60]
10000124c:      ldp     q26, q27, [x12, #0x60]
100001250:      ldp     q28, q7, [x12, #0x40]
100001254:      uabd.16b        v22, v22, v28
100001258:      udot.4s v17, v22, v16
10000125c:      uabd.16b        v22, v23, v7
100001260:      udot.4s v21, v22, v16
100001264:      uabd.16b        v22, v24, v26
100001268:      udot.4s v17, v22, v16
10000126c:      uabd.16b        v22, v25, v27
100001270:      udot.4s v21, v22, v16
100001274:      ldp     q22, q23, [x10, #0x80]
100001278:      ldp     q24, q25, [x10, #0xa0]
10000127c:      ldp     q26, q27, [x12, #0xa0]
100001280:      ldp     q28, q7, [x12, #0x80]
100001284:      uabd.16b        v22, v22, v28
100001288:      udot.4s v17, v22, v16
10000128c:      uabd.16b        v22, v23, v7
100001290:      udot.4s v21, v22, v16
100001294:      uabd.16b        v22, v24, v26
100001298:      udot.4s v17, v22, v16
10000129c:      uabd.16b        v22, v25, v27
1000012a0:      udot.4s v21, v22, v16
1000012a4:      ldp     q22, q23, [x10, #0xc0]
1000012a8:      ldp     q24, q25, [x10, #0xe0]
1000012ac:      ldp     q26, q27, [x12, #0xe0]
1000012b0:      ldp     q28, q7, [x12, #0xc0]
1000012b4:      uabd.16b        v22, v22, v28
1000012b8:      udot.4s v17, v22, v16
1000012bc:      uabd.16b        v22, v23, v7
1000012c0:      udot.4s v21, v22, v16
1000012c4:      uabd.16b        v22, v24, v26
1000012c8:      udot.4s v17, v22, v16
1000012cc:      uabd.16b        v22, v25, v27
1000012d0:      udot.4s v21, v22, v16
1000012d4:      add.4s  v17, v17, v21
1000012d8:      movi.2d v21, #0000000000000000
1000012dc:      ldp     q22, q23, [x10, #0x100]
1000012e0:      ldp     q24, q25, [x10, #0x120]
1000012e4:      ldp     q26, q27, [x12, #0x120]
1000012e8:      ldp     q28, q7, [x12, #0x100]
1000012ec:      uabd.16b        v22, v22, v28
1000012f0:      udot.4s v18, v22, v16
1000012f4:      uabd.16b        v22, v23, v7
1000012f8:      udot.4s v21, v22, v16
1000012fc:      uabd.16b        v22, v24, v26
100001300:      udot.4s v18, v22, v16
100001304:      uabd.16b        v22, v25, v27
100001308:      udot.4s v21, v22, v16
10000130c:      ldp     q22, q23, [x10, #0x140]
100001310:      ldp     q24, q25, [x10, #0x160]
100001314:      ldp     q26, q27, [x12, #0x160]
100001318:      ldp     q28, q7, [x12, #0x140]
10000131c:      uabd.16b        v22, v22, v28
100001320:      udot.4s v18, v22, v16
100001324:      uabd.16b        v22, v23, v7
100001328:      udot.4s v21, v22, v16
10000132c:      uabd.16b        v22, v24, v26
100001330:      udot.4s v18, v22, v16
100001334:      uabd.16b        v22, v25, v27
100001338:      udot.4s v21, v22, v16
10000133c:      ldp     q22, q23, [x10, #0x180]
100001340:      ldp     q24, q25, [x10, #0x1a0]
100001344:      ldp     q26, q27, [x12, #0x1a0]
100001348:      ldp     q28, q7, [x12, #0x180]
10000134c:      uabd.16b        v22, v22, v28
100001350:      udot.4s v18, v22, v16
100001354:      uabd.16b        v22, v23, v7
100001358:      udot.4s v21, v22, v16
10000135c:      uabd.16b        v22, v24, v26
100001360:      udot.4s v18, v22, v16
100001364:      uabd.16b        v22, v25, v27
100001368:      udot.4s v21, v22, v16
10000136c:      ldp     q22, q23, [x10, #0x1c0]
100001370:      ldp     q24, q25, [x10, #0x1e0]
100001374:      ldp     q26, q27, [x12, #0x1e0]
100001378:      ldp     q28, q7, [x12, #0x1c0]
10000137c:      uabd.16b        v22, v22, v28
100001380:      udot.4s v18, v22, v16
100001384:      uabd.16b        v22, v23, v7
100001388:      udot.4s v21, v22, v16
10000138c:      uabd.16b        v22, v24, v26
100001390:      udot.4s v18, v22, v16
100001394:      uabd.16b        v22, v25, v27
100001398:      udot.4s v21, v22, v16
10000139c:      add.4s  v18, v18, v21
1000013a0:      movi.2d v21, #0000000000000000
1000013a4:      ldp     q22, q23, [x10, #0x200]
1000013a8:      ldp     q24, q25, [x10, #0x220]
1000013ac:      ldp     q26, q27, [x12, #0x220]
1000013b0:      ldp     q28, q7, [x12, #0x200]
1000013b4:      uabd.16b        v22, v22, v28
1000013b8:      udot.4s v19, v22, v16
1000013bc:      uabd.16b        v22, v23, v7
1000013c0:      udot.4s v21, v22, v16
1000013c4:      uabd.16b        v22, v24, v26
1000013c8:      udot.4s v19, v22, v16
1000013cc:      uabd.16b        v22, v25, v27
1000013d0:      udot.4s v21, v22, v16
1000013d4:      ldp     q22, q23, [x10, #0x240]
1000013d8:      ldp     q24, q25, [x10, #0x260]
1000013dc:      ldp     q26, q27, [x12, #0x260]
1000013e0:      ldp     q28, q7, [x12, #0x240]
1000013e4:      uabd.16b        v22, v22, v28
1000013e8:      udot.4s v19, v22, v16
1000013ec:      uabd.16b        v22, v23, v7
1000013f0:      udot.4s v21, v22, v16
1000013f4:      uabd.16b        v22, v24, v26
1000013f8:      udot.4s v19, v22, v16
1000013fc:      uabd.16b        v22, v25, v27
100001400:      udot.4s v21, v22, v16
100001404:      ldp     q22, q23, [x10, #0x280]
100001408:      ldp     q24, q25, [x10, #0x2a0]
10000140c:      ldp     q26, q27, [x12, #0x2a0]
100001410:      ldp     q28, q7, [x12, #0x280]
100001414:      uabd.16b        v22, v22, v28
100001418:      udot.4s v19, v22, v16
10000141c:      uabd.16b        v22, v23, v7
100001420:      udot.4s v21, v22, v16
100001424:      uabd.16b        v22, v24, v26
100001428:      udot.4s v19, v22, v16
10000142c:      uabd.16b        v22, v25, v27
100001430:      udot.4s v21, v22, v16
100001434:      ldp     q22, q23, [x10, #0x2c0]
100001438:      ldp     q24, q25, [x10, #0x2e0]
10000143c:      ldp     q26, q27, [x12, #0x2e0]
100001440:      ldp     q28, q7, [x12, #0x2c0]
100001444:      uabd.16b        v22, v22, v28
100001448:      udot.4s v19, v22, v16
10000144c:      uabd.16b        v22, v23, v7
100001450:      udot.4s v21, v22, v16
100001454:      uabd.16b        v22, v24, v26
100001458:      udot.4s v19, v22, v16
10000145c:      uabd.16b        v22, v25, v27
100001460:      udot.4s v21, v22, v16
100001464:      add.4s  v19, v19, v21
100001468:      movi.2d v21, #0000000000000000
10000146c:      ldp     q22, q23, [x10, #0x300]
100001470:      ldp     q24, q25, [x10, #0x320]
100001474:      ldp     q26, q27, [x12, #0x320]
100001478:      ldp     q28, q7, [x12, #0x300]
10000147c:      uabd.16b        v22, v22, v28
100001480:      udot.4s v20, v22, v16
100001484:      uabd.16b        v22, v23, v7
100001488:      udot.4s v21, v22, v16
10000148c:      uabd.16b        v22, v24, v26
100001490:      udot.4s v20, v22, v16
100001494:      uabd.16b        v22, v25, v27
100001498:      udot.4s v21, v22, v16
10000149c:      ldp     q22, q23, [x10, #0x340]
1000014a0:      ldp     q24, q25, [x10, #0x360]
1000014a4:      ldp     q26, q27, [x12, #0x360]
1000014a8:      ldp     q28, q7, [x12, #0x340]
1000014ac:      uabd.16b        v22, v22, v28
1000014b0:      udot.4s v20, v22, v16
1000014b4:      uabd.16b        v22, v23, v7
1000014b8:      udot.4s v21, v22, v16
1000014bc:      uabd.16b        v22, v24, v26
1000014c0:      udot.4s v20, v22, v16
1000014c4:      uabd.16b        v22, v25, v27
1000014c8:      udot.4s v21, v22, v16
1000014cc:      ldp     q22, q23, [x10, #0x380]
1000014d0:      ldp     q24, q25, [x10, #0x3a0]
1000014d4:      ldp     q26, q27, [x12, #0x3a0]
1000014d8:      ldp     q28, q7, [x12, #0x380]
1000014dc:      uabd.16b        v22, v22, v28
1000014e0:      udot.4s v20, v22, v16
1000014e4:      uabd.16b        v22, v23, v7
1000014e8:      udot.4s v21, v22, v16
1000014ec:      uabd.16b        v22, v24, v26
1000014f0:      udot.4s v20, v22, v16
1000014f4:      uabd.16b        v22, v25, v27
1000014f8:      udot.4s v21, v22, v16
1000014fc:      ldp     q22, q23, [x10, #0x3c0]
100001500:      ldp     q24, q25, [x10, #0x3e0]
100001504:      ldp     q26, q27, [x12, #0x3e0]
100001508:      ldp     q28, q7, [x12, #0x3c0]
10000150c:      uabd.16b        v22, v22, v28
100001510:      udot.4s v20, v22, v16
100001514:      uabd.16b        v22, v23, v7
100001518:      udot.4s v21, v22, v16
10000151c:      uabd.16b        v22, v24, v26
100001520:      udot.4s v20, v22, v16
100001524:      uabd.16b        v22, v25, v27
100001528:      udot.4s v21, v22, v16
10000152c:      add.4s  v20, v20, v21
100001530:      addp.4s v17, v17, v18
100001534:      addp.4s v18, v19, v20
100001538:      addp.4s v0, v17, v18
10000153c:      str     q0, [x13], #0x10
100001540:      add     x10, x10, #0x400
100001544:      add     x12, x12, #0x400
100001548:      cmp     x13, x11
10000154c:      b.ne    0x100001200 <__text+0x200>

// Block SAD | FTFTLC current | arm64-macos -O3
// Worker SHA-256 a6f11b93897f0e340c2a11b023629ba2cf8b7fff4b7bb36b7d23b3324c68df6b
100001200:      movi.2d v17, #0000000000000000
100001204:      movi.2d v18, #0000000000000000
100001208:      ld1.16b { v19, v20, v21, v22 }, [x10], #64
10000120c:      ldp     q23, q24, [x12, #0x20]
100001210:      ldp     q25, q26, [x12]
100001214:      uabd.16b        v19, v19, v25
100001218:      udot.4s v17, v19, v16
10000121c:      uabd.16b        v19, v20, v26
100001220:      udot.4s v18, v19, v16
100001224:      uabd.16b        v19, v21, v23
100001228:      udot.4s v17, v19, v16
10000122c:      uabd.16b        v19, v22, v24
100001230:      udot.4s v18, v19, v16
100001234:      ld1.16b { v19, v20, v21, v22 }, [x10], #64
100001238:      ldp     q23, q24, [x12, #0x60]
10000123c:      ldp     q25, q26, [x12, #0x40]
100001240:      uabd.16b        v19, v19, v25
100001244:      udot.4s v17, v19, v16
100001248:      uabd.16b        v19, v20, v26
10000124c:      udot.4s v18, v19, v16
100001250:      uabd.16b        v19, v21, v23
100001254:      udot.4s v17, v19, v16
100001258:      uabd.16b        v19, v22, v24
10000125c:      udot.4s v18, v19, v16
100001260:      ld1.16b { v19, v20, v21, v22 }, [x10], #64
100001264:      ldp     q23, q24, [x12, #0xa0]
100001268:      ldp     q25, q26, [x12, #0x80]
10000126c:      uabd.16b        v19, v19, v25
100001270:      udot.4s v17, v19, v16
100001274:      uabd.16b        v19, v20, v26
100001278:      udot.4s v18, v19, v16
10000127c:      uabd.16b        v19, v21, v23
100001280:      udot.4s v17, v19, v16
100001284:      uabd.16b        v19, v22, v24
100001288:      udot.4s v18, v19, v16
10000128c:      ld1.16b { v19, v20, v21, v22 }, [x10], #64
100001290:      ldp     q23, q24, [x12, #0xe0]
100001294:      ldp     q25, q26, [x12, #0xc0]
100001298:      uabd.16b        v19, v19, v25
10000129c:      udot.4s v17, v19, v16
1000012a0:      uabd.16b        v19, v20, v26
1000012a4:      udot.4s v18, v19, v16
1000012a8:      uabd.16b        v19, v21, v23
1000012ac:      udot.4s v17, v19, v16
1000012b0:      uabd.16b        v19, v22, v24
1000012b4:      udot.4s v18, v19, v16
1000012b8:      add.4s  v17, v17, v18
1000012bc:      movi.2d v18, #0000000000000000
1000012c0:      movi.2d v19, #0000000000000000
1000012c4:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
1000012c8:      ldp     q24, q25, [x12, #0x120]
1000012cc:      ldp     q26, q27, [x12, #0x100]
1000012d0:      uabd.16b        v20, v20, v26
1000012d4:      udot.4s v18, v20, v16
1000012d8:      uabd.16b        v20, v21, v27
1000012dc:      udot.4s v19, v20, v16
1000012e0:      uabd.16b        v20, v22, v24
1000012e4:      udot.4s v18, v20, v16
1000012e8:      uabd.16b        v20, v23, v25
1000012ec:      udot.4s v19, v20, v16
1000012f0:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
1000012f4:      ldp     q24, q25, [x12, #0x160]
1000012f8:      ldp     q26, q27, [x12, #0x140]
1000012fc:      uabd.16b        v20, v20, v26
100001300:      udot.4s v18, v20, v16
100001304:      uabd.16b        v20, v21, v27
100001308:      udot.4s v19, v20, v16
10000130c:      uabd.16b        v20, v22, v24
100001310:      udot.4s v18, v20, v16
100001314:      uabd.16b        v20, v23, v25
100001318:      udot.4s v19, v20, v16
10000131c:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
100001320:      ldp     q24, q25, [x12, #0x1a0]
100001324:      ldp     q26, q27, [x12, #0x180]
100001328:      uabd.16b        v20, v20, v26
10000132c:      udot.4s v18, v20, v16
100001330:      uabd.16b        v20, v21, v27
100001334:      udot.4s v19, v20, v16
100001338:      uabd.16b        v20, v22, v24
10000133c:      udot.4s v18, v20, v16
100001340:      uabd.16b        v20, v23, v25
100001344:      udot.4s v19, v20, v16
100001348:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
10000134c:      ldp     q24, q25, [x12, #0x1e0]
100001350:      ldp     q26, q27, [x12, #0x1c0]
100001354:      uabd.16b        v20, v20, v26
100001358:      udot.4s v18, v20, v16
10000135c:      uabd.16b        v20, v21, v27
100001360:      udot.4s v19, v20, v16
100001364:      uabd.16b        v20, v22, v24
100001368:      udot.4s v18, v20, v16
10000136c:      uabd.16b        v20, v23, v25
100001370:      udot.4s v19, v20, v16
100001374:      add.4s  v18, v18, v19
100001378:      addp.4s v17, v17, v18
10000137c:      movi.2d v18, #0000000000000000
100001380:      movi.2d v19, #0000000000000000
100001384:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
100001388:      ldp     q24, q25, [x12, #0x220]
10000138c:      ldp     q26, q27, [x12, #0x200]
100001390:      uabd.16b        v20, v20, v26
100001394:      udot.4s v18, v20, v16
100001398:      uabd.16b        v20, v21, v27
10000139c:      udot.4s v19, v20, v16
1000013a0:      uabd.16b        v20, v22, v24
1000013a4:      udot.4s v18, v20, v16
1000013a8:      uabd.16b        v20, v23, v25
1000013ac:      udot.4s v19, v20, v16
1000013b0:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
1000013b4:      ldp     q24, q25, [x12, #0x260]
1000013b8:      ldp     q26, q27, [x12, #0x240]
1000013bc:      uabd.16b        v20, v20, v26
1000013c0:      udot.4s v18, v20, v16
1000013c4:      uabd.16b        v20, v21, v27
1000013c8:      udot.4s v19, v20, v16
1000013cc:      uabd.16b        v20, v22, v24
1000013d0:      udot.4s v18, v20, v16
1000013d4:      uabd.16b        v20, v23, v25
1000013d8:      udot.4s v19, v20, v16
1000013dc:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
1000013e0:      ldp     q24, q25, [x12, #0x2a0]
1000013e4:      ldp     q26, q27, [x12, #0x280]
1000013e8:      uabd.16b        v20, v20, v26
1000013ec:      udot.4s v18, v20, v16
1000013f0:      uabd.16b        v20, v21, v27
1000013f4:      udot.4s v19, v20, v16
1000013f8:      uabd.16b        v20, v22, v24
1000013fc:      udot.4s v18, v20, v16
100001400:      uabd.16b        v20, v23, v25
100001404:      udot.4s v19, v20, v16
100001408:      ld1.16b { v20, v21, v22, v23 }, [x10], #64
10000140c:      ldp     q24, q25, [x12, #0x2e0]
100001410:      ldp     q26, q27, [x12, #0x2c0]
100001414:      uabd.16b        v20, v20, v26
100001418:      udot.4s v18, v20, v16
10000141c:      uabd.16b        v20, v21, v27
100001420:      udot.4s v19, v20, v16
100001424:      uabd.16b        v20, v22, v24
100001428:      udot.4s v18, v20, v16
10000142c:      uabd.16b        v20, v23, v25
100001430:      udot.4s v19, v20, v16
100001434:      add.4s  v18, v18, v19
100001438:      movi.2d v19, #0000000000000000
10000143c:      movi.2d v20, #0000000000000000
100001440:      ld1.16b { v21, v22, v23, v24 }, [x10], #64
100001444:      ldp     q25, q26, [x12, #0x320]
100001448:      ldp     q27, q28, [x12, #0x300]
10000144c:      uabd.16b        v21, v21, v27
100001450:      udot.4s v19, v21, v16
100001454:      uabd.16b        v21, v22, v28
100001458:      udot.4s v20, v21, v16
10000145c:      uabd.16b        v21, v23, v25
100001460:      udot.4s v19, v21, v16
100001464:      uabd.16b        v21, v24, v26
100001468:      udot.4s v20, v21, v16
10000146c:      ld1.16b { v21, v22, v23, v24 }, [x10], #64
100001470:      ldp     q25, q26, [x12, #0x360]
100001474:      ldp     q27, q28, [x12, #0x340]
100001478:      uabd.16b        v21, v21, v27
10000147c:      udot.4s v19, v21, v16
100001480:      uabd.16b        v21, v22, v28
100001484:      udot.4s v20, v21, v16
100001488:      uabd.16b        v21, v23, v25
10000148c:      udot.4s v19, v21, v16
100001490:      uabd.16b        v21, v24, v26
100001494:      udot.4s v20, v21, v16
100001498:      ld1.16b { v21, v22, v23, v24 }, [x10], #64
10000149c:      ldp     q25, q26, [x12, #0x3a0]
1000014a0:      ldp     q27, q28, [x12, #0x380]
1000014a4:      uabd.16b        v21, v21, v27
1000014a8:      udot.4s v19, v21, v16
1000014ac:      uabd.16b        v21, v22, v28
1000014b0:      udot.4s v20, v21, v16
1000014b4:      uabd.16b        v21, v23, v25
1000014b8:      udot.4s v19, v21, v16
1000014bc:      uabd.16b        v21, v24, v26
1000014c0:      udot.4s v20, v21, v16
1000014c4:      ld1.16b { v21, v22, v23, v24 }, [x10], #64
1000014c8:      ldp     q25, q26, [x12, #0x3e0]
1000014cc:      ldp     q27, q28, [x12, #0x3c0]
1000014d0:      uabd.16b        v21, v21, v27
1000014d4:      udot.4s v19, v21, v16
1000014d8:      uabd.16b        v21, v22, v28
1000014dc:      udot.4s v20, v21, v16
1000014e0:      uabd.16b        v21, v23, v25
1000014e4:      udot.4s v19, v21, v16
1000014e8:      uabd.16b        v21, v24, v26
1000014ec:      udot.4s v20, v21, v16
1000014f0:      add.4s  v19, v19, v20
1000014f4:      addp.4s v18, v18, v19
1000014f8:      addp.4s v0, v17, v18
1000014fc:      str     q0, [x13], #0x10
100001500:      add     x12, x12, #0x400
100001504:      cmp     x13, x11
100001508:      b.ne    0x100001200 <__text+0x200>

// Block SAD | FTLC 0.6.2 | arm64-macos -O3
// Worker SHA-256 b611bffb4b7bb35456fa0f347bb7ea6af274438024698974ab7d3be24ec2edd9
1000011d8:      lsl     w10, w9, #8
1000011dc:      add     x10, x21, x10
1000011e0:      movi.2d v16, #0000000000000000
1000011e4:      ldr     q17, [x10]
1000011e8:      ldr     q18, [x10, #0x2000]
1000011ec:      uabd.16b        v31, v17, v18
1000011f0:      uaddlp.8h       v31, v31
1000011f4:      uaddlp.4s       v31, v31
1000011f8:      uadalp.2d       v16, v31
1000011fc:      ldr     q17, [x10, #0x10]
100001200:      ldr     q18, [x10, #0x2010]
100001204:      uabd.16b        v31, v17, v18
100001208:      uaddlp.8h       v31, v31
10000120c:      uaddlp.4s       v31, v31
100001210:      uadalp.2d       v16, v31
100001214:      ldr     q17, [x10, #0x20]
100001218:      ldr     q18, [x10, #0x2020]
10000121c:      uabd.16b        v31, v17, v18
100001220:      uaddlp.8h       v31, v31
100001224:      uaddlp.4s       v31, v31
100001228:      uadalp.2d       v16, v31
10000122c:      ldr     q17, [x10, #0x30]
100001230:      ldr     q18, [x10, #0x2030]
100001234:      uabd.16b        v31, v17, v18
100001238:      uaddlp.8h       v31, v31
10000123c:      uaddlp.4s       v31, v31
100001240:      uadalp.2d       v16, v31
100001244:      ldr     q17, [x10, #0x40]
100001248:      ldr     q18, [x10, #0x2040]
10000124c:      uabd.16b        v31, v17, v18
100001250:      uaddlp.8h       v31, v31
100001254:      uaddlp.4s       v31, v31
100001258:      uadalp.2d       v16, v31
10000125c:      ldr     q17, [x10, #0x50]
100001260:      ldr     q18, [x10, #0x2050]
100001264:      uabd.16b        v31, v17, v18
100001268:      uaddlp.8h       v31, v31
10000126c:      uaddlp.4s       v31, v31
100001270:      uadalp.2d       v16, v31
100001274:      ldr     q17, [x10, #0x60]
100001278:      ldr     q18, [x10, #0x2060]
10000127c:      uabd.16b        v31, v17, v18
100001280:      uaddlp.8h       v31, v31
100001284:      uaddlp.4s       v31, v31
100001288:      uadalp.2d       v16, v31
10000128c:      ldr     q17, [x10, #0x70]
100001290:      ldr     q18, [x10, #0x2070]
100001294:      uabd.16b        v31, v17, v18
100001298:      uaddlp.8h       v31, v31
10000129c:      uaddlp.4s       v31, v31
1000012a0:      uadalp.2d       v16, v31
1000012a4:      ldr     q17, [x10, #0x80]
1000012a8:      ldr     q18, [x10, #0x2080]
1000012ac:      uabd.16b        v31, v17, v18
1000012b0:      uaddlp.8h       v31, v31
1000012b4:      uaddlp.4s       v31, v31
1000012b8:      uadalp.2d       v16, v31
1000012bc:      ldr     q17, [x10, #0x90]
1000012c0:      ldr     q18, [x10, #0x2090]
1000012c4:      uabd.16b        v31, v17, v18
1000012c8:      uaddlp.8h       v31, v31
1000012cc:      uaddlp.4s       v31, v31
1000012d0:      uadalp.2d       v16, v31
1000012d4:      ldr     q17, [x10, #0xa0]
1000012d8:      ldr     q18, [x10, #0x20a0]
1000012dc:      uabd.16b        v31, v17, v18
1000012e0:      uaddlp.8h       v31, v31
1000012e4:      uaddlp.4s       v31, v31
1000012e8:      uadalp.2d       v16, v31
1000012ec:      ldr     q17, [x10, #0xb0]
1000012f0:      ldr     q18, [x10, #0x20b0]
1000012f4:      uabd.16b        v31, v17, v18
1000012f8:      uaddlp.8h       v31, v31
1000012fc:      uaddlp.4s       v31, v31
100001300:      uadalp.2d       v16, v31
100001304:      ldr     q17, [x10, #0xc0]
100001308:      ldr     q18, [x10, #0x20c0]
10000130c:      uabd.16b        v31, v17, v18
100001310:      uaddlp.8h       v31, v31
100001314:      uaddlp.4s       v31, v31
100001318:      uadalp.2d       v16, v31
10000131c:      ldr     q17, [x10, #0xd0]
100001320:      ldr     q18, [x10, #0x20d0]
100001324:      uabd.16b        v31, v17, v18
100001328:      uaddlp.8h       v31, v31
10000132c:      uaddlp.4s       v31, v31
100001330:      uadalp.2d       v16, v31
100001334:      ldr     q17, [x10, #0xe0]
100001338:      ldr     q18, [x10, #0x20e0]
10000133c:      uabd.16b        v31, v17, v18
100001340:      uaddlp.8h       v31, v31
100001344:      uaddlp.4s       v31, v31
100001348:      uadalp.2d       v16, v31
10000134c:      ldr     q17, [x10, #0xf0]
100001350:      ldr     q18, [x10, #0x20f0]
100001354:      uabd.16b        v31, v17, v18
100001358:      uaddlp.8h       v31, v31
10000135c:      uaddlp.4s       v31, v31
100001360:      uadalp.2d       v16, v31
100001364:      ext.16b v17, v16, v16, #0x8
100001368:      add.2d  v16, v16, v17
10000136c:      fmov    x10, d16
100001370:      str     w10, [x28, w9, uxtw #2]
100001374:      add     w9, w9, #0x1
100001378:      cmp     w9, w1
10000137c:      b.lo    0x1000011d8 <__text+0x1d8>

// Block SAD | Apple Clang 21 | arm64-macos -O3
// Worker SHA-256 cb5aefe92b37aa1f5c1aa2065eb0a8e2c225d30dbee447c139d2e59a3900554d
1000007b8:      ldp     q0, q1, [x0]
1000007bc:      ldr     q2, [x0, #0x2000]
1000007c0:      ldr     q3, [x0, #0x2010]
1000007c4:      uabd.16b        v0, v0, v2
1000007c8:      uabd.16b        v1, v1, v3
1000007cc:      ldp     q2, q3, [x0, #0x20]
1000007d0:      ldr     q4, [x0, #0x2020]
1000007d4:      ldr     q5, [x0, #0x2030]
1000007d8:      uabd.16b        v2, v2, v4
1000007dc:      uabd.16b        v3, v3, v5
1000007e0:      uaddl.8h        v4, v2, v0
1000007e4:      uaddl2.8h       v0, v2, v0
1000007e8:      uaddl.8h        v2, v3, v1
1000007ec:      uaddl2.8h       v1, v3, v1
1000007f0:      ldp     q5, q3, [x0, #0x40]
1000007f4:      ldr     q6, [x0, #0x2040]
1000007f8:      ldr     q7, [x0, #0x2050]
1000007fc:      uabd.16b        v5, v5, v6
100000800:      ushll.8h        v6, v5, #0x0
100000804:      ushll2.8h       v5, v5, #0x0
100000808:      uabd.16b        v3, v3, v7
10000080c:      ushll.8h        v7, v3, #0x0
100000810:      ushll2.8h       v3, v3, #0x0
100000814:      uaddl.4s        v16, v5, v0
100000818:      uaddl.4s        v17, v6, v4
10000081c:      uaddl2.4s       v0, v5, v0
100000820:      uaddl2.4s       v4, v6, v4
100000824:      uaddl.4s        v5, v3, v1
100000828:      uaddl.4s        v6, v7, v2
10000082c:      ldp     q18, q19, [x0, #0x60]
100000830:      uaddl2.4s       v1, v3, v1
100000834:      ldr     q3, [x0, #0x2060]
100000838:      ldr     q20, [x0, #0x2070]
10000083c:      uabd.16b        v3, v18, v3
100000840:      ushll2.8h       v18, v3, #0x0
100000844:      ushll.8h        v3, v3, #0x0
100000848:      uaddl2.4s       v2, v7, v2
10000084c:      uabd.16b        v7, v19, v20
100000850:      ushll2.8h       v19, v7, #0x0
100000854:      ushll.8h        v7, v7, #0x0
100000858:      uaddw2.4s       v4, v4, v3
10000085c:      uaddw2.4s       v0, v0, v18
100000860:      uaddw.4s        v3, v17, v3
100000864:      uaddw.4s        v16, v16, v18
100000868:      uaddw2.4s       v2, v2, v7
10000086c:      uaddw2.4s       v1, v1, v19
100000870:      ldp     q17, q18, [x0, #0x80]
100000874:      uaddw.4s        v6, v6, v7
100000878:      ldr     q7, [x0, #0x2080]
10000087c:      ldr     q20, [x0, #0x2090]
100000880:      uabd.16b        v7, v17, v7
100000884:      ushll.8h        v17, v7, #0x0
100000888:      ushll2.8h       v7, v7, #0x0
10000088c:      uaddw.4s        v5, v5, v19
100000890:      uabd.16b        v18, v18, v20
100000894:      ushll.8h        v19, v18, #0x0
100000898:      ushll2.8h       v18, v18, #0x0
10000089c:      uaddw.4s        v16, v16, v7
1000008a0:      uaddw.4s        v3, v3, v17
1000008a4:      uaddw2.4s       v0, v0, v7
1000008a8:      uaddw2.4s       v4, v4, v17
1000008ac:      uaddw.4s        v5, v5, v18
1000008b0:      uaddw.4s        v6, v6, v19
1000008b4:      ldp     q7, q17, [x0, #0xa0]
1000008b8:      uaddw2.4s       v1, v1, v18
1000008bc:      ldr     q18, [x0, #0x20a0]
1000008c0:      ldr     q20, [x0, #0x20b0]
1000008c4:      uabd.16b        v7, v7, v18
1000008c8:      ushll2.8h       v18, v7, #0x0
1000008cc:      ushll.8h        v7, v7, #0x0
1000008d0:      uaddw2.4s       v2, v2, v19
1000008d4:      uabd.16b        v17, v17, v20
1000008d8:      ushll2.8h       v19, v17, #0x0
1000008dc:      ushll.8h        v17, v17, #0x0
1000008e0:      uaddw2.4s       v4, v4, v7
1000008e4:      uaddw2.4s       v0, v0, v18
1000008e8:      uaddw.4s        v3, v3, v7
1000008ec:      uaddw.4s        v7, v16, v18
1000008f0:      uaddw2.4s       v2, v2, v17
1000008f4:      uaddw2.4s       v1, v1, v19
1000008f8:      ldp     q16, q18, [x0, #0xc0]
1000008fc:      uaddw.4s        v6, v6, v17
100000900:      ldr     q17, [x0, #0x20c0]
100000904:      ldr     q20, [x0, #0x20d0]
100000908:      uabd.16b        v16, v16, v17
10000090c:      ushll.8h        v17, v16, #0x0
100000910:      ushll2.8h       v16, v16, #0x0
100000914:      uaddw.4s        v5, v5, v19
100000918:      uabd.16b        v18, v18, v20
10000091c:      ushll.8h        v19, v18, #0x0
100000920:      ushll2.8h       v18, v18, #0x0
100000924:      uaddw.4s        v7, v7, v16
100000928:      uaddw.4s        v3, v3, v17
10000092c:      uaddw2.4s       v0, v0, v16
100000930:      uaddw2.4s       v4, v4, v17
100000934:      uaddw.4s        v5, v5, v18
100000938:      uaddw.4s        v6, v6, v19
10000093c:      ldp     q16, q17, [x0, #0xe0]
100000940:      uaddw2.4s       v1, v1, v18
100000944:      ldr     q18, [x0, #0x20e0]
100000948:      ldr     q20, [x0, #0x20f0]
10000094c:      uabd.16b        v16, v16, v18
100000950:      ushll2.8h       v18, v16, #0x0
100000954:      ushll.8h        v16, v16, #0x0
100000958:      uaddw2.4s       v2, v2, v19
10000095c:      uabd.16b        v17, v17, v20
100000960:      ushll2.8h       v19, v17, #0x0
100000964:      ushll.8h        v17, v17, #0x0
100000968:      uaddw2.4s       v4, v4, v16
10000096c:      uaddw2.4s       v0, v0, v18
100000970:      uaddw.4s        v3, v3, v16
100000974:      uaddw.4s        v7, v7, v18
100000978:      uaddw2.4s       v2, v2, v17
10000097c:      uaddw2.4s       v1, v1, v19
100000980:      uaddw.4s        v6, v6, v17
100000984:      uaddw.4s        v5, v5, v19
100000988:      add.4s  v5, v5, v7
10000098c:      add.4s  v3, v6, v3
100000990:      add.4s  v0, v1, v0
100000994:      add.4s  v1, v2, v4
100000998:      add.4s  v0, v1, v0
10000099c:      add.4s  v1, v3, v5
1000009a0:      add.4s  v0, v1, v0
1000009a4:      add     x0, x0, #0x100
1000009a8:      addv.4s s0, v0
1000009ac:      st1.s   { v0 }[0], [x2], #4
1000009b0:      subs    x8, x8, #0x1
1000009b4:      b.ne    0x1000007b8 <_sad+0x18>

// Block SAD | GCC 16.2 | arm64-macos -O3
// Worker SHA-256 7555a0f1e624ba2581d91f310e64e6496e48c04d65998a550a5eb30409d84d55
100000720:      ldp     q16, q6, [x1]
100000724:      movi.4s v27, #0x0
100000728:      ldr     q7, [x1, #0x2000]
10000072c:      ldr     q5, [x1, #0x2010]
100000730:      ldp     q4, q2, [x1, #0x20]
100000734:      ldr     q3, [x1, #0x2020]
100000738:      uabd.16b        v7, v16, v7
10000073c:      uabd.16b        v5, v6, v5
100000740:      ldr     q1, [x1, #0x2030]
100000744:      ldp     q0, q29, [x1, #0x40]
100000748:      udot.4s v27, v7, v30
10000074c:      ldr     q28, [x1, #0x2040]
100000750:      uabd.16b        v3, v4, v3
100000754:      uabd.16b        v1, v2, v1
100000758:      ldr     q26, [x1, #0x2050]
10000075c:      udot.4s v27, v5, v30
100000760:      ldp     q25, q23, [x1, #0x60]
100000764:      ldr     q24, [x1, #0x2060]
100000768:      uabd.16b        v28, v0, v28
10000076c:      udot.4s v27, v3, v30
100000770:      ldr     q22, [x1, #0x2070]
100000774:      uabd.16b        v26, v29, v26
100000778:      ldp     q21, q19, [x1, #0x80]
10000077c:      udot.4s v27, v1, v30
100000780:      ldr     q20, [x1, #0x2080]
100000784:      uabd.16b        v24, v25, v24
100000788:      uabd.16b        v22, v23, v22
10000078c:      ldr     q18, [x1, #0x2090]
100000790:      udot.4s v27, v28, v30
100000794:      ldp     q17, q7, [x1, #0xa0]
100000798:      ldr     q16, [x1, #0x20a0]
10000079c:      uabd.16b        v20, v21, v20
1000007a0:      udot.4s v27, v26, v30
1000007a4:      ldr     q6, [x1, #0x20b0]
1000007a8:      uabd.16b        v18, v19, v18
1000007ac:      ldp     q5, q3, [x1, #0xc0]
1000007b0:      udot.4s v27, v24, v30
1000007b4:      ldr     q4, [x1, #0x20c0]
1000007b8:      uabd.16b        v16, v17, v16
1000007bc:      uabd.16b        v6, v7, v6
1000007c0:      ldr     q2, [x1, #0x20d0]
1000007c4:      udot.4s v27, v22, v30
1000007c8:      ldp     q1, q29, [x1, #0xe0]
1000007cc:      add     x1, x1, #0x100
1000007d0:      ldr     q0, [x1, #0x1fe0]
1000007d4:      uabd.16b        v4, v5, v4
1000007d8:      udot.4s v27, v20, v30
1000007dc:      ldr     q28, [x1, #0x1ff0]
1000007e0:      uabd.16b        v2, v3, v2
1000007e4:      udot.4s v27, v18, v30
1000007e8:      uabd.16b        v0, v1, v0
1000007ec:      uabd.16b        v28, v29, v28
1000007f0:      udot.4s v27, v16, v30
1000007f4:      udot.4s v27, v6, v30
1000007f8:      udot.4s v27, v4, v30
1000007fc:      udot.4s v27, v2, v30
100000800:      udot.4s v27, v0, v30
100000804:      udot.4s v27, v28, v30
100000808:      addv.4s s27, v27
10000080c:      str     s27, [x2], #0x4
100000810:      cmp     x2, x3
100000814:      b.ne    0x100000720 <_sad+0x20>
