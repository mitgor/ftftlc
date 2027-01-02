# Previous locked FTFTLC FIR | Windows x64 | -O3
# Worker SHA-256 2d4062c24b9366281b59d41e45c8f0cd6c7e551284f50f6aa1653f5c18c2b614
40a306:         vpbroadcastd    (%rcx), %ymm1
40a30b:         vpmulld (%rdi,%r9,4), %ymm1, %ymm2
40a311:         vpmulld 0x20(%rdi,%r9,4), %ymm1, %ymm3
40a318:         vpmulld 0x40(%rdi,%r9,4), %ymm1, %ymm4
40a31f:         vpmulld 0x60(%rdi,%r9,4), %ymm1, %ymm1
40a326:         vpbroadcastd    0x4(%rcx), %ymm5
40a32c:         vpmulld 0x4(%rdi,%r9,4), %ymm5, %ymm6
40a333:         vpaddd  %ymm6, %ymm2, %ymm2
40a337:         vpmulld 0x24(%rdi,%r9,4), %ymm5, %ymm6
40a33e:         vpaddd  %ymm6, %ymm3, %ymm3
40a342:         vpmulld 0x44(%rdi,%r9,4), %ymm5, %ymm6
40a349:         vpaddd  %ymm6, %ymm4, %ymm4
40a34d:         vpmulld 0x64(%rdi,%r9,4), %ymm5, %ymm5
40a354:         vpaddd  %ymm5, %ymm1, %ymm1
40a358:         vpbroadcastd    0x8(%rcx), %ymm5
40a35e:         vpmulld 0x8(%rdi,%r9,4), %ymm5, %ymm6
40a365:         vpaddd  %ymm6, %ymm2, %ymm2
40a369:         vpmulld 0x28(%rdi,%r9,4), %ymm5, %ymm6
40a370:         vpaddd  %ymm6, %ymm3, %ymm3
40a374:         vpmulld 0x48(%rdi,%r9,4), %ymm5, %ymm6
40a37b:         vpaddd  %ymm6, %ymm4, %ymm4
40a37f:         vpmulld 0x68(%rdi,%r9,4), %ymm5, %ymm5
40a386:         vpaddd  %ymm5, %ymm1, %ymm1
40a38a:         vpbroadcastd    0xc(%rcx), %ymm5
40a390:         vpmulld 0xc(%rdi,%r9,4), %ymm5, %ymm6
40a397:         vpaddd  %ymm6, %ymm2, %ymm2
40a39b:         vpmulld 0x2c(%rdi,%r9,4), %ymm5, %ymm6
40a3a2:         vpaddd  %ymm6, %ymm3, %ymm3
40a3a6:         vpmulld 0x4c(%rdi,%r9,4), %ymm5, %ymm6
40a3ad:         vpaddd  %ymm6, %ymm4, %ymm4
40a3b1:         vpmulld 0x6c(%rdi,%r9,4), %ymm5, %ymm5
40a3b8:         vpaddd  %ymm5, %ymm1, %ymm1
40a3bc:         vpbroadcastd    0x10(%rcx), %ymm5
40a3c2:         vpmulld 0x10(%rdi,%r9,4), %ymm5, %ymm6
40a3c9:         vpaddd  %ymm6, %ymm2, %ymm2
40a3cd:         vpmulld 0x30(%rdi,%r9,4), %ymm5, %ymm6
40a3d4:         vpaddd  %ymm6, %ymm3, %ymm3
40a3d8:         vpmulld 0x50(%rdi,%r9,4), %ymm5, %ymm6
40a3df:         vpaddd  %ymm6, %ymm4, %ymm4
40a3e3:         vpmulld 0x70(%rdi,%r9,4), %ymm5, %ymm5
40a3ea:         vpaddd  %ymm5, %ymm1, %ymm1
40a3ee:         vpbroadcastd    0x14(%rcx), %ymm5
40a3f4:         vpmulld 0x14(%rdi,%r9,4), %ymm5, %ymm6
40a3fb:         vpaddd  %ymm6, %ymm2, %ymm2
40a3ff:         vpmulld 0x34(%rdi,%r9,4), %ymm5, %ymm6
40a406:         vpaddd  %ymm6, %ymm3, %ymm3
40a40a:         vpmulld 0x54(%rdi,%r9,4), %ymm5, %ymm6
40a411:         vpaddd  %ymm6, %ymm4, %ymm4
40a415:         vpmulld 0x74(%rdi,%r9,4), %ymm5, %ymm5
40a41c:         vpaddd  %ymm5, %ymm1, %ymm1
40a420:         vpbroadcastd    0x18(%rcx), %ymm5
40a426:         vpmulld 0x18(%rdi,%r9,4), %ymm5, %ymm6
40a42d:         vpaddd  %ymm6, %ymm2, %ymm2
40a431:         vpmulld 0x38(%rdi,%r9,4), %ymm5, %ymm6
40a438:         vpaddd  %ymm6, %ymm3, %ymm3
40a43c:         vpmulld 0x58(%rdi,%r9,4), %ymm5, %ymm6
40a443:         vpaddd  %ymm6, %ymm4, %ymm4
40a447:         vpmulld 0x78(%rdi,%r9,4), %ymm5, %ymm5
40a44e:         vpaddd  %ymm5, %ymm1, %ymm1
40a452:         vpbroadcastd    0x1c(%rcx), %ymm5
40a458:         vpmulld 0x1c(%rdi,%r9,4), %ymm5, %ymm6
40a45f:         vpaddd  %ymm6, %ymm2, %ymm2
40a463:         vpmulld 0x3c(%rdi,%r9,4), %ymm5, %ymm6
40a46a:         vpaddd  %ymm6, %ymm3, %ymm3
40a46e:         vpmulld 0x5c(%rdi,%r9,4), %ymm5, %ymm6
40a475:         vpaddd  %ymm6, %ymm4, %ymm4
40a479:         vpmulld 0x7c(%rdi,%r9,4), %ymm5, %ymm5
40a480:         vpaddd  %ymm5, %ymm1, %ymm1
40a484:         vpbroadcastd    0x20(%rcx), %ymm5
40a48a:         vpmulld 0x20(%rdi,%r9,4), %ymm5, %ymm6
40a491:         vpaddd  %ymm6, %ymm2, %ymm2
40a495:         vpmulld 0x40(%rdi,%r9,4), %ymm5, %ymm6
40a49c:         vpaddd  %ymm6, %ymm3, %ymm3
40a4a0:         vpmulld 0x60(%rdi,%r9,4), %ymm5, %ymm6
40a4a7:         vpaddd  %ymm6, %ymm4, %ymm4
40a4ab:         vpmulld 0x80(%rdi,%r9,4), %ymm5, %ymm5
40a4b5:         vpaddd  %ymm5, %ymm1, %ymm1
40a4b9:         vpbroadcastd    0x24(%rcx), %ymm5
40a4bf:         vpmulld 0x24(%rdi,%r9,4), %ymm5, %ymm6
40a4c6:         vpaddd  %ymm6, %ymm2, %ymm2
40a4ca:         vpmulld 0x44(%rdi,%r9,4), %ymm5, %ymm6
40a4d1:         vpaddd  %ymm6, %ymm3, %ymm3
40a4d5:         vpmulld 0x64(%rdi,%r9,4), %ymm5, %ymm6
40a4dc:         vpaddd  %ymm6, %ymm4, %ymm4
40a4e0:         vpmulld 0x84(%rdi,%r9,4), %ymm5, %ymm5
40a4ea:         vpaddd  %ymm5, %ymm1, %ymm1
40a4ee:         vpbroadcastd    0x28(%rcx), %ymm5
40a4f4:         vpmulld 0x28(%rdi,%r9,4), %ymm5, %ymm6
40a4fb:         vpaddd  %ymm6, %ymm2, %ymm2
40a4ff:         vpmulld 0x48(%rdi,%r9,4), %ymm5, %ymm6
40a506:         vpaddd  %ymm6, %ymm3, %ymm3
40a50a:         vpmulld 0x68(%rdi,%r9,4), %ymm5, %ymm6
40a511:         vpaddd  %ymm6, %ymm4, %ymm4
40a515:         vpmulld 0x88(%rdi,%r9,4), %ymm5, %ymm5
40a51f:         vpaddd  %ymm5, %ymm1, %ymm1
40a523:         vpbroadcastd    0x2c(%rcx), %ymm5
40a529:         vpmulld 0x2c(%rdi,%r9,4), %ymm5, %ymm6
40a530:         vpaddd  %ymm6, %ymm2, %ymm2
40a534:         vpmulld 0x4c(%rdi,%r9,4), %ymm5, %ymm6
40a53b:         vpaddd  %ymm6, %ymm3, %ymm3
40a53f:         vpmulld 0x6c(%rdi,%r9,4), %ymm5, %ymm6
40a546:         vpaddd  %ymm6, %ymm4, %ymm4
40a54a:         vpmulld 0x8c(%rdi,%r9,4), %ymm5, %ymm5
40a554:         vpaddd  %ymm5, %ymm1, %ymm1
40a558:         vpbroadcastd    0x30(%rcx), %ymm5
40a55e:         vpmulld 0x30(%rdi,%r9,4), %ymm5, %ymm6
40a565:         vpaddd  %ymm6, %ymm2, %ymm2
40a569:         vpmulld 0x50(%rdi,%r9,4), %ymm5, %ymm6
40a570:         vpaddd  %ymm6, %ymm3, %ymm3
40a574:         vpmulld 0x70(%rdi,%r9,4), %ymm5, %ymm6
40a57b:         vpaddd  %ymm6, %ymm4, %ymm4
40a57f:         vpmulld 0x90(%rdi,%r9,4), %ymm5, %ymm5
40a589:         vpaddd  %ymm5, %ymm1, %ymm1
40a58d:         vpbroadcastd    0x34(%rcx), %ymm5
40a593:         vpmulld 0x34(%rdi,%r9,4), %ymm5, %ymm6
40a59a:         vpaddd  %ymm6, %ymm2, %ymm2
40a59e:         vpmulld 0x54(%rdi,%r9,4), %ymm5, %ymm6
40a5a5:         vpaddd  %ymm6, %ymm3, %ymm3
40a5a9:         vpmulld 0x74(%rdi,%r9,4), %ymm5, %ymm6
40a5b0:         vpaddd  %ymm6, %ymm4, %ymm4
40a5b4:         vpmulld 0x94(%rdi,%r9,4), %ymm5, %ymm5
40a5be:         vpaddd  %ymm5, %ymm1, %ymm1
40a5c2:         vpbroadcastd    0x38(%rcx), %ymm5
40a5c8:         vpmulld 0x38(%rdi,%r9,4), %ymm5, %ymm6
40a5cf:         vpaddd  %ymm6, %ymm2, %ymm2
40a5d3:         vpmulld 0x58(%rdi,%r9,4), %ymm5, %ymm6
40a5da:         vpaddd  %ymm6, %ymm3, %ymm3
40a5de:         vpmulld 0x78(%rdi,%r9,4), %ymm5, %ymm6
40a5e5:         vpaddd  %ymm6, %ymm4, %ymm4
40a5e9:         vpmulld 0x98(%rdi,%r9,4), %ymm5, %ymm5
40a5f3:         vpaddd  %ymm5, %ymm1, %ymm1
40a5f7:         vpbroadcastd    0x3c(%rcx), %ymm5
40a5fd:         vpmulld 0x3c(%rdi,%r9,4), %ymm5, %ymm6
40a604:         vpaddd  %ymm6, %ymm2, %ymm2
40a608:         vpmulld 0x5c(%rdi,%r9,4), %ymm5, %ymm6
40a60f:         vpaddd  %ymm6, %ymm3, %ymm3
40a613:         vpmulld 0x7c(%rdi,%r9,4), %ymm5, %ymm6
40a61a:         vpaddd  %ymm6, %ymm4, %ymm4
40a61e:         vpmulld 0x9c(%rdi,%r9,4), %ymm5, %ymm5
40a628:         vpaddd  %ymm5, %ymm1, %ymm1
40a62c:         vpaddd  %ymm0, %ymm2, %ymm2
40a630:         vpsrld  $0x8, %ymm2, %ymm2
40a635:         vmovdqu %ymm2, (%rdx,%r9,4)
40a63b:         vpaddd  %ymm0, %ymm3, %ymm3
40a63f:         vpsrld  $0x8, %ymm3, %ymm3
40a644:         vmovdqu %ymm3, 0x20(%rdx,%r9,4)
40a64b:         vpaddd  %ymm0, %ymm4, %ymm4
40a64f:         vpsrld  $0x8, %ymm4, %ymm4
40a654:         vmovdqu %ymm4, 0x40(%rdx,%r9,4)
40a65b:         vpaddd  %ymm0, %ymm1, %ymm1
40a65f:         vpsrld  $0x8, %ymm1, %ymm1
40a664:         vmovdqu %ymm1, 0x60(%rdx,%r9,4)
40a66b:         addl    $0x20, %r9d
40a66f:         cmpl    %r8d, %r9d
40a672:         jb      0x40a306 <.text+0x9306>

# Previous locked FTFTLC varints | Windows x64 | -O3
# Worker SHA-256 2d4062c24b9366281b59d41e45c8f0cd6c7e551284f50f6aa1653f5c18c2b614
40b2e7:         movzbl  (%rdi,%r9), %ecx
40b2ec:         movq    %rcx, %rax
40b2ef:         andl    $0x7f, %eax
40b2f2:         leal    0x1(%r9), %r11d
40b2f6:         testb   $-0x80, %cl
40b2f9:         jne     0x40b303 <.text+0xa303>
40b2fb:         movq    %r11, %r9
40b2fe:         jmp     0x40b38e <.text+0xa38e>
40b303:         movzbl  0x1(%rdi,%r9), %ecx
40b309:         movq    %rcx, %r11
40b30c:         andl    $0x7f, %r11d
40b310:         shll    $0x7, %r11d
40b314:         orl     %r11d, %eax
40b317:         leal    0x2(%r9), %r11d
40b31b:         testb   $-0x80, %cl
40b31e:         jne     0x40b325 <.text+0xa325>
40b320:         movq    %r11, %r9
40b323:         jmp     0x40b38e <.text+0xa38e>
40b325:         movzbl  0x2(%rdi,%r9), %ecx
40b32b:         movq    %rcx, %r11
40b32e:         andl    $0x7f, %r11d
40b332:         shll    $0xe, %r11d
40b336:         orl     %r11d, %eax
40b339:         leal    0x3(%r9), %r11d
40b33d:         testb   $-0x80, %cl
40b340:         jne     0x40b347 <.text+0xa347>
40b342:         movq    %r11, %r9
40b345:         jmp     0x40b38e <.text+0xa38e>
40b347:         movzbl  0x3(%rdi,%r9), %ecx
40b34d:         movq    %rcx, %r11
40b350:         andl    $0x7f, %r11d
40b354:         shll    $0x15, %r11d
40b358:         orl     %r11d, %eax
40b35b:         leal    0x4(%r9), %r11d
40b35f:         testb   $-0x80, %cl
40b362:         jne     0x40b369 <.text+0xa369>
40b364:         movq    %r11, %r9
40b367:         jmp     0x40b38e <.text+0xa38e>
40b369:         movzbl  0x4(%rdi,%r9), %ecx
40b36f:         movq    %rcx, %r11
40b372:         andl    $0x7f, %r11d
40b376:         shll    $0x1c, %r11d
40b37a:         orl     %r11d, %eax
40b37d:         leal    0x5(%r9), %r11d
40b381:         testb   $-0x80, %cl
40b384:         je      0x40b38b <.text+0xa38b>
40b386:         movq    %r9, %rcx
40b389:         jmp     0x40b3a7 <.text+0xa3a7>
40b38b:         movq    %r11, %r9
40b38e:         movl    %eax, (%rdx,%r10,4)
40b392:         addl    $0x1, %r10d
40b396:         cmpl    %r8d, %r9d
40b399:         jb      0x40b2e7 <.text+0xa2e7>

# Locked FTFTLC FIR | Windows x64 | -O3
# Worker SHA-256 df795287c4d5d773ae7a80b51019cb6b2cb76cf50b844407694ecf6a3974ab6d
40a2ef:         movl    %r9d, %r10d
40a2f2:         leaq    (%rdi,%r10,4), %rax
40a2f6:         leaq    (%rdx,%r10,4), %r10
40a2fa:         movl    $0x80, %r11d
40a300:         vpbroadcastd    %r11d, %zmm27
40a306:         vpbroadcastd    (%rcx), %zmm26
40a30c:         vpmulld (%rax), %zmm26, %zmm16
40a312:         vpmulld 0x40(%rax), %zmm26, %zmm17
40a319:         vpbroadcastd    0x4(%rcx), %zmm26
40a320:         vpmulld 0x4(%rax), %zmm26, %zmm18
40a32a:         vpmulld 0x44(%rax), %zmm26, %zmm19
40a334:         vpbroadcastd    0x8(%rcx), %zmm26
40a33b:         vpmulld 0x8(%rax), %zmm26, %zmm20
40a345:         vpmulld 0x48(%rax), %zmm26, %zmm21
40a34f:         vpbroadcastd    0xc(%rcx), %zmm26
40a356:         vpmulld 0xc(%rax), %zmm26, %zmm22
40a360:         vpmulld 0x4c(%rax), %zmm26, %zmm23
40a36a:         vpbroadcastd    0x10(%rcx), %zmm26
40a371:         vpmulld 0x10(%rax), %zmm26, %zmm24
40a37b:         vpaddd  %zmm24, %zmm16, %zmm16
40a381:         vpmulld 0x50(%rax), %zmm26, %zmm25
40a38b:         vpaddd  %zmm25, %zmm17, %zmm17
40a391:         vpbroadcastd    0x14(%rcx), %zmm26
40a398:         vpmulld 0x14(%rax), %zmm26, %zmm24
40a3a2:         vpaddd  %zmm24, %zmm18, %zmm18
40a3a8:         vpmulld 0x54(%rax), %zmm26, %zmm25
40a3b2:         vpaddd  %zmm25, %zmm19, %zmm19
40a3b8:         vpbroadcastd    0x18(%rcx), %zmm26
40a3bf:         vpmulld 0x18(%rax), %zmm26, %zmm24
40a3c9:         vpaddd  %zmm24, %zmm20, %zmm20
40a3cf:         vpmulld 0x58(%rax), %zmm26, %zmm25
40a3d9:         vpaddd  %zmm25, %zmm21, %zmm21
40a3df:         vpbroadcastd    0x1c(%rcx), %zmm26
40a3e6:         vpmulld 0x1c(%rax), %zmm26, %zmm24
40a3f0:         vpaddd  %zmm24, %zmm22, %zmm22
40a3f6:         vpmulld 0x5c(%rax), %zmm26, %zmm25
40a400:         vpaddd  %zmm25, %zmm23, %zmm23
40a406:         vpbroadcastd    0x20(%rcx), %zmm26
40a40d:         vpmulld 0x20(%rax), %zmm26, %zmm24
40a417:         vpaddd  %zmm24, %zmm16, %zmm16
40a41d:         vpmulld 0x60(%rax), %zmm26, %zmm25
40a427:         vpaddd  %zmm25, %zmm17, %zmm17
40a42d:         vpbroadcastd    0x24(%rcx), %zmm26
40a434:         vpmulld 0x24(%rax), %zmm26, %zmm24
40a43e:         vpaddd  %zmm24, %zmm18, %zmm18
40a444:         vpmulld 0x64(%rax), %zmm26, %zmm25
40a44e:         vpaddd  %zmm25, %zmm19, %zmm19
40a454:         vpbroadcastd    0x28(%rcx), %zmm26
40a45b:         vpmulld 0x28(%rax), %zmm26, %zmm24
40a465:         vpaddd  %zmm24, %zmm20, %zmm20
40a46b:         vpmulld 0x68(%rax), %zmm26, %zmm25
40a475:         vpaddd  %zmm25, %zmm21, %zmm21
40a47b:         vpbroadcastd    0x2c(%rcx), %zmm26
40a482:         vpmulld 0x2c(%rax), %zmm26, %zmm24
40a48c:         vpaddd  %zmm24, %zmm22, %zmm22
40a492:         vpmulld 0x6c(%rax), %zmm26, %zmm25
40a49c:         vpaddd  %zmm25, %zmm23, %zmm23
40a4a2:         vpbroadcastd    0x30(%rcx), %zmm26
40a4a9:         vpmulld 0x30(%rax), %zmm26, %zmm24
40a4b3:         vpaddd  %zmm24, %zmm16, %zmm16
40a4b9:         vpmulld 0x70(%rax), %zmm26, %zmm25
40a4c3:         vpaddd  %zmm25, %zmm17, %zmm17
40a4c9:         vpbroadcastd    0x34(%rcx), %zmm26
40a4d0:         vpmulld 0x34(%rax), %zmm26, %zmm24
40a4da:         vpaddd  %zmm24, %zmm18, %zmm18
40a4e0:         vpmulld 0x74(%rax), %zmm26, %zmm25
40a4ea:         vpaddd  %zmm25, %zmm19, %zmm19
40a4f0:         vpbroadcastd    0x38(%rcx), %zmm26
40a4f7:         vpmulld 0x38(%rax), %zmm26, %zmm24
40a501:         vpaddd  %zmm24, %zmm20, %zmm20
40a507:         vpmulld 0x78(%rax), %zmm26, %zmm25
40a511:         vpaddd  %zmm25, %zmm21, %zmm21
40a517:         vpbroadcastd    0x3c(%rcx), %zmm26
40a51e:         vpmulld 0x3c(%rax), %zmm26, %zmm24
40a528:         vpaddd  %zmm24, %zmm22, %zmm22
40a52e:         vpmulld 0x7c(%rax), %zmm26, %zmm25
40a538:         vpaddd  %zmm25, %zmm23, %zmm23
40a53e:         vpaddd  %zmm18, %zmm16, %zmm16
40a544:         vpaddd  %zmm19, %zmm17, %zmm17
40a54a:         vpaddd  %zmm22, %zmm20, %zmm20
40a550:         vpaddd  %zmm23, %zmm21, %zmm21
40a556:         vpaddd  %zmm20, %zmm16, %zmm16
40a55c:         vpaddd  %zmm21, %zmm17, %zmm17
40a562:         vpaddd  %zmm27, %zmm16, %zmm16
40a568:         vpsrld  $0x8, %zmm16, %zmm16
40a56f:         vmovdqu64       %zmm16, (%r10)
40a575:         vpaddd  %zmm27, %zmm17, %zmm17
40a57b:         vpsrld  $0x8, %zmm17, %zmm17
40a582:         vmovdqu64       %zmm17, 0x40(%r10)
40a589:         addl    $0x20, %r9d
40a58d:         cmpl    %r8d, %r9d
40a590:         jb      0x40a2ef <.text+0x92ef>

# Locked FTFTLC varints | Windows x64 | -O3
# Worker SHA-256 df795287c4d5d773ae7a80b51019cb6b2cb76cf50b844407694ecf6a3974ab6d
40b227:         movzbl  (%rdi,%r9), %ecx
40b22c:         testb   $-0x80, %cl
40b22f:         je      0x40b2f0 <.text+0xa2f0>
40b235:         andl    $0x7f, %ecx
40b238:         movzbl  0x1(%rdi,%r9), %eax
40b23e:         testb   $-0x80, %al
40b240:         je      0x40b2d4 <.text+0xa2d4>
40b246:         andl    $0x7f, %eax
40b249:         shll    $0x7, %eax
40b24c:         orl     %eax, %ecx
40b24e:         movzbl  0x2(%rdi,%r9), %eax
40b254:         testb   $-0x80, %al
40b256:         je      0x40b2b8 <.text+0xa2b8>
40b258:         andl    $0x7f, %eax
40b25b:         shll    $0xe, %eax
40b25e:         orl     %eax, %ecx
40b260:         movzbl  0x3(%rdi,%r9), %eax
40b266:         testb   $-0x80, %al
40b268:         je      0x40b29c <.text+0xa29c>
40b26a:         andl    $0x7f, %eax
40b26d:         shll    $0x15, %eax
40b270:         orl     %eax, %ecx
40b272:         movzbl  0x4(%rdi,%r9), %eax
40b278:         testb   $-0x80, %al
40b27a:         je      0x40b284 <.text+0xa284>
40b27c:         movq    %r9, %rcx
40b27f:         jmp     0x40b30d <.text+0xa30d>
40b284:         shll    $0x1c, %eax
40b287:         orl     %eax, %ecx
40b289:         movl    %ecx, (%rdx,%r10,4)
40b28d:         addl    $0x1, %r10d
40b291:         addl    $0x5, %r9d
40b295:         cmpl    %r8d, %r9d
40b298:         jb      0x40b227 <.text+0xa227>
40b29a:         jmp     0x40b305 <.text+0xa305>
40b29c:         shll    $0x15, %eax
40b29f:         orl     %eax, %ecx
40b2a1:         movl    %ecx, (%rdx,%r10,4)
40b2a5:         addl    $0x1, %r10d
40b2a9:         addl    $0x4, %r9d
40b2ad:         cmpl    %r8d, %r9d
40b2b0:         jb      0x40b227 <.text+0xa227>
40b2b6:         jmp     0x40b305 <.text+0xa305>
40b2b8:         shll    $0xe, %eax
40b2bb:         orl     %eax, %ecx
40b2bd:         movl    %ecx, (%rdx,%r10,4)
40b2c1:         addl    $0x1, %r10d
40b2c5:         addl    $0x3, %r9d
40b2c9:         cmpl    %r8d, %r9d
40b2cc:         jb      0x40b227 <.text+0xa227>
40b2d2:         jmp     0x40b305 <.text+0xa305>
40b2d4:         shll    $0x7, %eax
40b2d7:         orl     %eax, %ecx
40b2d9:         movl    %ecx, (%rdx,%r10,4)
40b2dd:         addl    $0x1, %r10d
40b2e1:         addl    $0x2, %r9d
40b2e5:         cmpl    %r8d, %r9d
40b2e8:         jb      0x40b227 <.text+0xa227>
40b2ee:         jmp     0x40b305 <.text+0xa305>
40b2f0:         movl    %ecx, (%rdx,%r10,4)
40b2f4:         addl    $0x1, %r10d
40b2f8:         addl    $0x1, %r9d
40b2fc:         cmpl    %r8d, %r9d
40b2ff:         jb      0x40b227 <.text+0xa227>

# Native Clang 23.1.8 FIR | Windows x64 | -O3
# Worker SHA-256 722ac087bbbc27b3fa5dca0b34fc4d595eeef875704db0958d341093f091b1f6
1400030a0:      vpmulld (%rcx,%rsi), %zmm0, %zmm27
1400030a7:      vpmulld 0x4(%rcx,%rsi), %zmm1, %zmm28
1400030b2:      vpmulld 0x8(%rcx,%rsi), %zmm2, %zmm31
1400030bd:      vpmulld 0xc(%rcx,%rsi), %zmm3, %zmm29
1400030c8:      vpmulld 0x10(%rcx,%rsi), %zmm4, %zmm30
1400030d3:      vpaddd  %zmm28, %zmm27, %zmm27
1400030d9:      vpaddd  %zmm29, %zmm31, %zmm28
1400030df:      vpmulld 0x14(%rcx,%rsi), %zmm5, %zmm29
1400030ea:      vpmulld 0x18(%rcx,%rsi), %zmm16, %zmm31
1400030f5:      vpaddd  %zmm28, %zmm27, %zmm27
1400030fb:      vpaddd  %zmm29, %zmm30, %zmm28
140003101:      vpmulld 0x20(%rcx,%rsi), %zmm18, %zmm29
14000310c:      vpmulld 0x24(%rcx,%rsi), %zmm19, %zmm30
140003117:      vpaddd  %zmm31, %zmm28, %zmm28
14000311d:      vpmulld 0x1c(%rcx,%rsi), %zmm17, %zmm31
140003128:      vpaddd  %zmm28, %zmm27, %zmm27
14000312e:      vpaddd  %zmm29, %zmm31, %zmm28
140003134:      vpmulld 0x28(%rcx,%rsi), %zmm20, %zmm31
14000313f:      vpmulld 0x30(%rcx,%rsi), %zmm22, %zmm29
14000314a:      vpaddd  %zmm30, %zmm28, %zmm28
140003150:      vpmulld 0x2c(%rcx,%rsi), %zmm21, %zmm30
14000315b:      vpaddd  %zmm31, %zmm28, %zmm28
140003161:      vpmulld 0x38(%rcx,%rsi), %zmm24, %zmm31
14000316c:      vpaddd  %zmm28, %zmm27, %zmm27
140003172:      vpaddd  %zmm29, %zmm30, %zmm28
140003178:      vpmulld 0x34(%rcx,%rsi), %zmm23, %zmm30
140003183:      vpaddd  %zmm30, %zmm28, %zmm28
140003189:      vpmulld 0x3c(%rcx,%rsi), %zmm25, %zmm30
140003194:      vpaddd  %zmm31, %zmm28, %zmm28
14000319a:      vpaddd  %zmm30, %zmm28, %zmm28
1400031a0:      vpaddd  %zmm28, %zmm27, %zmm27
1400031a6:      vpaddd  %zmm26, %zmm27, %zmm27
1400031ac:      vpsrld  $0x8, %zmm27, %zmm27
1400031b3:      vmovdqu64       %zmm27, (%r8,%rsi)
1400031ba:      addq    $0x40, %rsi
1400031be:      cmpq    %rsi, %r11
1400031c1:      jne     0x1400030a0 <fir+0x390>

# Native Clang 23.1.8 varints | Windows x64 | -O3
# Worker SHA-256 722ac087bbbc27b3fa5dca0b34fc4d595eeef875704db0958d341093f091b1f6
140003d60:      movl    %eax, %r11d
140003d63:      incl    %eax
140003d65:      movl    %ebp, (%r8,%r11,4)
140003d69:      xorl    %r11d, %r11d
140003d6c:      xorl    %ebp, %ebp
140003d6e:      addq    $0x4, %r10
140003d72:      cmpl    %r10d, %edx
140003d75:      je      0x140003e3f <varints+0x13f>
140003d7b:      movl    (%rcx,%r10), %r15d
140003d7f:      movl    %r15d, %r14d
140003d82:      andl    $0x7f, %r14d
140003d86:      shlxl   %r11d, %r14d, %r14d
140003d8b:      orl     %ebp, %r14d
140003d8e:      testb   %r15b, %r15b
140003d91:      js      0x140003db0 <varints+0xb0>
140003d93:      movl    %eax, %r11d
140003d96:      incl    %eax
140003d98:      movl    %r14d, (%r8,%r11,4)
140003d9c:      xorl    %r11d, %r11d
140003d9f:      xorl    %r14d, %r14d
140003da2:      jmp     0x140003db4 <varints+0xb4>
140003da4:      nopw    %cs:(%rax,%rax)
140003db0:      addl    $0x7, %r11d
140003db4:      movl    (%rcx,%r10), %r15d
140003db8:      bextrl  %esi, %r15d, %ebp
140003dbd:      shlxl   %r11d, %ebp, %ebp
140003dc2:      orl     %r14d, %ebp
140003dc5:      testw   %r15w, %r15w
140003dc9:      js      0x140003de0 <varints+0xe0>
140003dcb:      movl    %eax, %r11d
140003dce:      incl    %eax
140003dd0:      movl    %ebp, (%r8,%r11,4)
140003dd4:      xorl    %r11d, %r11d
140003dd7:      xorl    %ebp, %ebp
140003dd9:      jmp     0x140003de4 <varints+0xe4>
140003ddb:      nopl    (%rax,%rax)
140003de0:      addl    $0x7, %r11d
140003de4:      movl    (%rcx,%r10), %r15d
140003de8:      bextrl  %edi, %r15d, %r14d
140003ded:      shlxl   %r11d, %r14d, %r14d
140003df2:      orl     %ebp, %r14d
140003df5:      testl   $0x800000, %r15d        # imm = 0x800000
140003dfc:      jne     0x140003e10 <varints+0x110>
140003dfe:      movl    %eax, %r11d
140003e01:      incl    %eax
140003e03:      movl    %r14d, (%r8,%r11,4)
140003e07:      xorl    %r11d, %r11d
140003e0a:      xorl    %r14d, %r14d
140003e0d:      jmp     0x140003e14 <varints+0x114>
140003e0f:      nop
140003e10:      addl    $0x7, %r11d
140003e14:      movl    (%rcx,%r10), %r15d
140003e18:      bextrl  %ebx, %r15d, %ebp
140003e1d:      shlxl   %r11d, %ebp, %ebp
140003e22:      orl     %r14d, %ebp
140003e25:      testl   %r15d, %r15d
140003e28:      jns     0x140003d60 <varints+0x60>
140003e2e:      addl    $0x7, %r11d
140003e32:      addq    $0x4, %r10
140003e36:      cmpl    %r10d, %edx
140003e39:      jne     0x140003d7b <varints+0x7b>
