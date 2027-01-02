# Previous locked FTFTLC FIR | Windows x64 | -O3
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

# Previous locked FTFTLC varints | Windows x64 | -O3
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

# Locked FTFTLC FIR | Windows x64 | -O3
# Worker SHA-256 4b6e937a18d7b603ebe27b6dbf2d59db6435a82f1104ef47b7845127031b9bdb
40a2e0:         leal    -0x20(%rsi), %r8d
40a2e4:         movl    (%rcx), %r9d
40a2e7:         xorl    0x3c(%rcx), %r9d
40a2eb:         orl     $0x0, %r9d
40a2ef:         movl    0x4(%rcx), %r10d
40a2f3:         xorl    0x38(%rcx), %r10d
40a2f7:         orl     %r10d, %r9d
40a2fa:         movl    0x8(%rcx), %r10d
40a2fe:         xorl    0x34(%rcx), %r10d
40a302:         orl     %r10d, %r9d
40a305:         movl    0xc(%rcx), %r10d
40a309:         xorl    0x30(%rcx), %r10d
40a30d:         orl     %r10d, %r9d
40a310:         movl    0x10(%rcx), %r10d
40a314:         xorl    0x2c(%rcx), %r10d
40a318:         orl     %r10d, %r9d
40a31b:         movl    0x14(%rcx), %r10d
40a31f:         xorl    0x28(%rcx), %r10d
40a323:         orl     %r10d, %r9d
40a326:         movl    0x18(%rcx), %r10d
40a32a:         xorl    0x24(%rcx), %r10d
40a32e:         orl     %r10d, %r9d
40a331:         movl    0x1c(%rcx), %r10d
40a335:         xorl    0x20(%rcx), %r10d
40a339:         orl     %r10d, %r9d
40a33c:         jne     0x40a346 <.text+0x9346>
40a33e:         xorl    %r9d, %r9d
40a341:         jmp     0x40a607 <.text+0x9607>
40a346:         xorl    %r9d, %r9d
40a349:         jmp     0x40a34e <.text+0x934e>
40a34b:         movq    %r10, %r9
40a34e:         movl    %r9d, %r10d
40a351:         leaq    (%rdi,%r10,4), %rax
40a355:         leaq    (%rdx,%r10,4), %r10
40a359:         movl    $0x80, %r11d
40a35f:         vpbroadcastd    %r11d, %zmm27
40a365:         vpbroadcastd    (%rcx), %zmm26
40a36b:         vpmulld (%rax), %zmm26, %zmm16
40a371:         vpmulld 0x40(%rax), %zmm26, %zmm17
40a378:         vpbroadcastd    0x4(%rcx), %zmm26
40a37f:         vpmulld 0x4(%rax), %zmm26, %zmm18
40a389:         vpmulld 0x44(%rax), %zmm26, %zmm19
40a393:         vpbroadcastd    0x8(%rcx), %zmm26
40a39a:         vpmulld 0x8(%rax), %zmm26, %zmm20
40a3a4:         vpmulld 0x48(%rax), %zmm26, %zmm21
40a3ae:         vpbroadcastd    0xc(%rcx), %zmm26
40a3b5:         vpmulld 0xc(%rax), %zmm26, %zmm22
40a3bf:         vpmulld 0x4c(%rax), %zmm26, %zmm23
40a3c9:         vpbroadcastd    0x10(%rcx), %zmm26
40a3d0:         vpmulld 0x10(%rax), %zmm26, %zmm24
40a3da:         vpaddd  %zmm24, %zmm16, %zmm16
40a3e0:         vpmulld 0x50(%rax), %zmm26, %zmm25
40a3ea:         vpaddd  %zmm25, %zmm17, %zmm17
40a3f0:         vpbroadcastd    0x14(%rcx), %zmm26
40a3f7:         vpmulld 0x14(%rax), %zmm26, %zmm24
40a401:         vpaddd  %zmm24, %zmm18, %zmm18
40a407:         vpmulld 0x54(%rax), %zmm26, %zmm25
40a411:         vpaddd  %zmm25, %zmm19, %zmm19
40a417:         vpbroadcastd    0x18(%rcx), %zmm26
40a41e:         vpmulld 0x18(%rax), %zmm26, %zmm24
40a428:         vpaddd  %zmm24, %zmm20, %zmm20
40a42e:         vpmulld 0x58(%rax), %zmm26, %zmm25
40a438:         vpaddd  %zmm25, %zmm21, %zmm21
40a43e:         vpbroadcastd    0x1c(%rcx), %zmm26
40a445:         vpmulld 0x1c(%rax), %zmm26, %zmm24
40a44f:         vpaddd  %zmm24, %zmm22, %zmm22
40a455:         vpmulld 0x5c(%rax), %zmm26, %zmm25
40a45f:         vpaddd  %zmm25, %zmm23, %zmm23
40a465:         vpbroadcastd    0x20(%rcx), %zmm26
40a46c:         vpmulld 0x20(%rax), %zmm26, %zmm24
40a476:         vpaddd  %zmm24, %zmm16, %zmm16
40a47c:         vpmulld 0x60(%rax), %zmm26, %zmm25
40a486:         vpaddd  %zmm25, %zmm17, %zmm17
40a48c:         vpbroadcastd    0x24(%rcx), %zmm26
40a493:         vpmulld 0x24(%rax), %zmm26, %zmm24
40a49d:         vpaddd  %zmm24, %zmm18, %zmm18
40a4a3:         vpmulld 0x64(%rax), %zmm26, %zmm25
40a4ad:         vpaddd  %zmm25, %zmm19, %zmm19
40a4b3:         vpbroadcastd    0x28(%rcx), %zmm26
40a4ba:         vpmulld 0x28(%rax), %zmm26, %zmm24
40a4c4:         vpaddd  %zmm24, %zmm20, %zmm20
40a4ca:         vpmulld 0x68(%rax), %zmm26, %zmm25
40a4d4:         vpaddd  %zmm25, %zmm21, %zmm21
40a4da:         vpbroadcastd    0x2c(%rcx), %zmm26
40a4e1:         vpmulld 0x2c(%rax), %zmm26, %zmm24
40a4eb:         vpaddd  %zmm24, %zmm22, %zmm22
40a4f1:         vpmulld 0x6c(%rax), %zmm26, %zmm25
40a4fb:         vpaddd  %zmm25, %zmm23, %zmm23
40a501:         vpbroadcastd    0x30(%rcx), %zmm26
40a508:         vpmulld 0x30(%rax), %zmm26, %zmm24
40a512:         vpaddd  %zmm24, %zmm16, %zmm16
40a518:         vpmulld 0x70(%rax), %zmm26, %zmm25
40a522:         vpaddd  %zmm25, %zmm17, %zmm17
40a528:         vpbroadcastd    0x34(%rcx), %zmm26
40a52f:         vpmulld 0x34(%rax), %zmm26, %zmm24
40a539:         vpaddd  %zmm24, %zmm18, %zmm18
40a53f:         vpmulld 0x74(%rax), %zmm26, %zmm25
40a549:         vpaddd  %zmm25, %zmm19, %zmm19
40a54f:         vpbroadcastd    0x38(%rcx), %zmm26
40a556:         vpmulld 0x38(%rax), %zmm26, %zmm24
40a560:         vpaddd  %zmm24, %zmm20, %zmm20
40a566:         vpmulld 0x78(%rax), %zmm26, %zmm25
40a570:         vpaddd  %zmm25, %zmm21, %zmm21
40a576:         vpbroadcastd    0x3c(%rcx), %zmm26
40a57d:         vpmulld 0x3c(%rax), %zmm26, %zmm24
40a587:         vpaddd  %zmm24, %zmm22, %zmm22
40a58d:         vpmulld 0x7c(%rax), %zmm26, %zmm25
40a597:         vpaddd  %zmm25, %zmm23, %zmm23
40a59d:         vpaddd  %zmm18, %zmm16, %zmm16
40a5a3:         vpaddd  %zmm19, %zmm17, %zmm17
40a5a9:         vpaddd  %zmm22, %zmm20, %zmm20
40a5af:         vpaddd  %zmm23, %zmm21, %zmm21
40a5b5:         vpaddd  %zmm20, %zmm16, %zmm16
40a5bb:         vpaddd  %zmm21, %zmm17, %zmm17
40a5c1:         vpaddd  %zmm27, %zmm16, %zmm16
40a5c7:         vpsrld  $0x8, %zmm16, %zmm16
40a5ce:         vmovdqu64       %zmm16, (%r10)
40a5d4:         vpaddd  %zmm27, %zmm17, %zmm17
40a5da:         vpsrld  $0x8, %zmm17, %zmm17
40a5e1:         vmovdqu64       %zmm17, 0x40(%r10)
40a5e8:         leal    0x20(%r9), %r10d
40a5ec:         cmpl    %r8d, %r10d
40a5ef:         cmovael %r8d, %r10d
40a5f3:         cmpl    %r8d, %r9d
40a5f6:         jb      0x40a34b <.text+0x934b>
40a5fc:         movq    %rsi, %r8
40a5ff:         jmp     0x40a880 <.text+0x9880>
40a604:         movq    %r10, %r9
40a607:         movl    %r9d, %r10d
40a60a:         leaq    (%rdi,%r10,4), %rax
40a60e:         leaq    (%rdx,%r10,4), %r10
40a612:         movl    $0x80, %r11d
40a618:         vpbroadcastd    %r11d, %zmm27
40a61e:         vpbroadcastd    (%rcx), %zmm26
40a624:         vmovdqu64       (%rax), %zmm16
40a62a:         vpaddd  0x3c(%rax), %zmm16, %zmm16
40a634:         vpmulld %zmm26, %zmm16, %zmm16
40a63a:         vmovdqu64       0x40(%rax), %zmm17
40a641:         vpaddd  0x7c(%rax), %zmm17, %zmm17
40a64b:         vpmulld %zmm26, %zmm17, %zmm17
40a651:         vpbroadcastd    0x4(%rcx), %zmm26
40a658:         vmovdqu64       0x4(%rax), %zmm18
40a662:         vpaddd  0x38(%rax), %zmm18, %zmm18
40a66c:         vpmulld %zmm26, %zmm18, %zmm18
40a672:         vmovdqu64       0x44(%rax), %zmm19
40a67c:         vpaddd  0x78(%rax), %zmm19, %zmm19
40a686:         vpmulld %zmm26, %zmm19, %zmm19
40a68c:         vpbroadcastd    0x8(%rcx), %zmm26
40a693:         vmovdqu64       0x8(%rax), %zmm20
40a69d:         vpaddd  0x34(%rax), %zmm20, %zmm20
40a6a7:         vpmulld %zmm26, %zmm20, %zmm20
40a6ad:         vmovdqu64       0x48(%rax), %zmm21
40a6b7:         vpaddd  0x74(%rax), %zmm21, %zmm21
40a6c1:         vpmulld %zmm26, %zmm21, %zmm21
40a6c7:         vpbroadcastd    0xc(%rcx), %zmm26
40a6ce:         vmovdqu64       0xc(%rax), %zmm22
40a6d8:         vpaddd  0x30(%rax), %zmm22, %zmm22
40a6e2:         vpmulld %zmm26, %zmm22, %zmm22
40a6e8:         vmovdqu64       0x4c(%rax), %zmm23
40a6f2:         vpaddd  0x70(%rax), %zmm23, %zmm23
40a6fc:         vpmulld %zmm26, %zmm23, %zmm23
40a702:         vpbroadcastd    0x10(%rcx), %zmm26
40a709:         vmovdqu64       0x10(%rax), %zmm24
40a713:         vpaddd  0x2c(%rax), %zmm24, %zmm24
40a71d:         vpmulld %zmm26, %zmm24, %zmm24
40a723:         vpaddd  %zmm24, %zmm16, %zmm16
40a729:         vmovdqu64       0x50(%rax), %zmm25
40a733:         vpaddd  0x6c(%rax), %zmm25, %zmm25
40a73d:         vpmulld %zmm26, %zmm25, %zmm25
40a743:         vpaddd  %zmm25, %zmm17, %zmm17
40a749:         vpbroadcastd    0x14(%rcx), %zmm26
40a750:         vmovdqu64       0x14(%rax), %zmm24
40a75a:         vpaddd  0x28(%rax), %zmm24, %zmm24
40a764:         vpmulld %zmm26, %zmm24, %zmm24
40a76a:         vpaddd  %zmm24, %zmm18, %zmm18
40a770:         vmovdqu64       0x54(%rax), %zmm25
40a77a:         vpaddd  0x68(%rax), %zmm25, %zmm25
40a784:         vpmulld %zmm26, %zmm25, %zmm25
40a78a:         vpaddd  %zmm25, %zmm19, %zmm19
40a790:         vpbroadcastd    0x18(%rcx), %zmm26
40a797:         vmovdqu64       0x18(%rax), %zmm24
40a7a1:         vpaddd  0x24(%rax), %zmm24, %zmm24
40a7ab:         vpmulld %zmm26, %zmm24, %zmm24
40a7b1:         vpaddd  %zmm24, %zmm20, %zmm20
40a7b7:         vmovdqu64       0x58(%rax), %zmm25
40a7c1:         vpaddd  0x64(%rax), %zmm25, %zmm25
40a7cb:         vpmulld %zmm26, %zmm25, %zmm25
40a7d1:         vpaddd  %zmm25, %zmm21, %zmm21
40a7d7:         vpbroadcastd    0x1c(%rcx), %zmm26
40a7de:         vmovdqu64       0x1c(%rax), %zmm24
40a7e8:         vpaddd  0x20(%rax), %zmm24, %zmm24
40a7f2:         vpmulld %zmm26, %zmm24, %zmm24
40a7f8:         vpaddd  %zmm24, %zmm22, %zmm22
40a7fe:         vmovdqu64       0x5c(%rax), %zmm25
40a808:         vpaddd  0x60(%rax), %zmm25, %zmm25
40a812:         vpmulld %zmm26, %zmm25, %zmm25
40a818:         vpaddd  %zmm25, %zmm23, %zmm23
40a81e:         vpaddd  %zmm18, %zmm16, %zmm16
40a824:         vpaddd  %zmm19, %zmm17, %zmm17
40a82a:         vpaddd  %zmm22, %zmm20, %zmm20
40a830:         vpaddd  %zmm23, %zmm21, %zmm21
40a836:         vpaddd  %zmm20, %zmm16, %zmm16
40a83c:         vpaddd  %zmm21, %zmm17, %zmm17
40a842:         vpaddd  %zmm27, %zmm16, %zmm16
40a848:         vpsrld  $0x8, %zmm16, %zmm16
40a84f:         vmovdqu64       %zmm16, (%r10)
40a855:         vpaddd  %zmm27, %zmm17, %zmm17
40a85b:         vpsrld  $0x8, %zmm17, %zmm17
40a862:         vmovdqu64       %zmm17, 0x40(%r10)
40a869:         leal    0x20(%r9), %r10d
40a86d:         cmpl    %r8d, %r10d
40a870:         cmovael %r8d, %r10d
40a874:         cmpl    %r8d, %r9d
40a877:         jb      0x40a604 <.text+0x9604>

# Locked FTFTLC varints | Windows x64 | -O3
# Worker SHA-256 4b6e937a18d7b603ebe27b6dbf2d59db6435a82f1104ef47b7845127031b9bdb
40b527:         movl    (%rdi,%r9), %ecx
40b52b:         testb   $-0x80, %cl
40b52e:         je      0x40b5e4 <.text+0xa5e4>
40b534:         testl   $0x8000, %ecx           # imm = 0x8000
40b53a:         je      0x40b5c3 <.text+0xa5c3>
40b540:         testl   $0x800000, %ecx         # imm = 0x800000
40b546:         je      0x40b5a2 <.text+0xa5a2>
40b548:         testl   $0x80000000, %ecx       # imm = 0x80000000
40b54e:         je      0x40b585 <.text+0xa585>
40b550:         movzbl  0x4(%rdi,%r9), %eax
40b556:         testb   $-0x80, %al
40b558:         je      0x40b562 <.text+0xa562>
40b55a:         movq    %r9, %rcx
40b55d:         jmp     0x40b604 <.text+0xa604>
40b562:         movl    $0x7f7f7f7f, %r11d      # imm = 0x7F7F7F7F
40b568:         pextl   %r11d, %ecx, %ecx
40b56d:         shll    $0x1c, %eax
40b570:         orl     %eax, %ecx
40b572:         movl    %ecx, (%rdx,%r10,4)
40b576:         addl    $0x1, %r10d
40b57a:         addl    $0x5, %r9d
40b57e:         cmpl    %r8d, %r9d
40b581:         jb      0x40b527 <.text+0xa527>
40b583:         jmp     0x40b5fc <.text+0xa5fc>
40b585:         movl    $0x7f7f7f7f, %eax       # imm = 0x7F7F7F7F
40b58a:         pextl   %eax, %ecx, %ecx
40b58f:         movl    %ecx, (%rdx,%r10,4)
40b593:         addl    $0x1, %r10d
40b597:         addl    $0x4, %r9d
40b59b:         cmpl    %r8d, %r9d
40b59e:         jb      0x40b527 <.text+0xa527>
40b5a0:         jmp     0x40b5fc <.text+0xa5fc>
40b5a2:         movl    $0x7f7f7f, %eax         # imm = 0x7F7F7F
40b5a7:         pextl   %eax, %ecx, %ecx
40b5ac:         movl    %ecx, (%rdx,%r10,4)
40b5b0:         addl    $0x1, %r10d
40b5b4:         addl    $0x3, %r9d
40b5b8:         cmpl    %r8d, %r9d
40b5bb:         jb      0x40b527 <.text+0xa527>
40b5c1:         jmp     0x40b5fc <.text+0xa5fc>
40b5c3:         movl    $0x7f7f, %eax           # imm = 0x7F7F
40b5c8:         pextl   %eax, %ecx, %ecx
40b5cd:         movl    %ecx, (%rdx,%r10,4)
40b5d1:         addl    $0x1, %r10d
40b5d5:         addl    $0x2, %r9d
40b5d9:         cmpl    %r8d, %r9d
40b5dc:         jb      0x40b527 <.text+0xa527>
40b5e2:         jmp     0x40b5fc <.text+0xa5fc>
40b5e4:         andl    $0x7f, %ecx
40b5e7:         movl    %ecx, (%rdx,%r10,4)
40b5eb:         addl    $0x1, %r10d
40b5ef:         addl    $0x1, %r9d
40b5f3:         cmpl    %r8d, %r9d
40b5f6:         jb      0x40b527 <.text+0xa527>

# Native Clang 23.1.8 FIR | Windows x64 | -O3
# Worker SHA-256 477b2ed963669129655c9e7ebaa874bd3370d36c44a19da047c7ba6a3647cdc2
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
# Worker SHA-256 477b2ed963669129655c9e7ebaa874bd3370d36c44a19da047c7ba6a3647cdc2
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

# Previous locked FTFTLC FIR | Linux x64 | -O3
# Worker SHA-256 282ca4da3ffd2f68975d2e4b40e1622b14e9075ab8bd2769cf74e409e73cbd32
402fc6: vpbroadcastd (%rcx),%ymm1
402fcb: vpmulld (%rdi,%r9,4),%ymm1,%ymm2
402fd1: vpmulld 0x20(%rdi,%r9,4),%ymm1,%ymm3
402fd8: vpmulld 0x40(%rdi,%r9,4),%ymm1,%ymm4
402fdf: vpmulld 0x60(%rdi,%r9,4),%ymm1,%ymm1
402fe6: vpbroadcastd 0x4(%rcx),%ymm5
402fec: vpmulld 0x4(%rdi,%r9,4),%ymm5,%ymm6
402ff3: vpaddd %ymm6,%ymm2,%ymm2
402ff7: vpmulld 0x24(%rdi,%r9,4),%ymm5,%ymm6
402ffe: vpaddd %ymm6,%ymm3,%ymm3
403002: vpmulld 0x44(%rdi,%r9,4),%ymm5,%ymm6
403009: vpaddd %ymm6,%ymm4,%ymm4
40300d: vpmulld 0x64(%rdi,%r9,4),%ymm5,%ymm5
403014: vpaddd %ymm5,%ymm1,%ymm1
403018: vpbroadcastd 0x8(%rcx),%ymm5
40301e: vpmulld 0x8(%rdi,%r9,4),%ymm5,%ymm6
403025: vpaddd %ymm6,%ymm2,%ymm2
403029: vpmulld 0x28(%rdi,%r9,4),%ymm5,%ymm6
403030: vpaddd %ymm6,%ymm3,%ymm3
403034: vpmulld 0x48(%rdi,%r9,4),%ymm5,%ymm6
40303b: vpaddd %ymm6,%ymm4,%ymm4
40303f: vpmulld 0x68(%rdi,%r9,4),%ymm5,%ymm5
403046: vpaddd %ymm5,%ymm1,%ymm1
40304a: vpbroadcastd 0xc(%rcx),%ymm5
403050: vpmulld 0xc(%rdi,%r9,4),%ymm5,%ymm6
403057: vpaddd %ymm6,%ymm2,%ymm2
40305b: vpmulld 0x2c(%rdi,%r9,4),%ymm5,%ymm6
403062: vpaddd %ymm6,%ymm3,%ymm3
403066: vpmulld 0x4c(%rdi,%r9,4),%ymm5,%ymm6
40306d: vpaddd %ymm6,%ymm4,%ymm4
403071: vpmulld 0x6c(%rdi,%r9,4),%ymm5,%ymm5
403078: vpaddd %ymm5,%ymm1,%ymm1
40307c: vpbroadcastd 0x10(%rcx),%ymm5
403082: vpmulld 0x10(%rdi,%r9,4),%ymm5,%ymm6
403089: vpaddd %ymm6,%ymm2,%ymm2
40308d: vpmulld 0x30(%rdi,%r9,4),%ymm5,%ymm6
403094: vpaddd %ymm6,%ymm3,%ymm3
403098: vpmulld 0x50(%rdi,%r9,4),%ymm5,%ymm6
40309f: vpaddd %ymm6,%ymm4,%ymm4
4030a3: vpmulld 0x70(%rdi,%r9,4),%ymm5,%ymm5
4030aa: vpaddd %ymm5,%ymm1,%ymm1
4030ae: vpbroadcastd 0x14(%rcx),%ymm5
4030b4: vpmulld 0x14(%rdi,%r9,4),%ymm5,%ymm6
4030bb: vpaddd %ymm6,%ymm2,%ymm2
4030bf: vpmulld 0x34(%rdi,%r9,4),%ymm5,%ymm6
4030c6: vpaddd %ymm6,%ymm3,%ymm3
4030ca: vpmulld 0x54(%rdi,%r9,4),%ymm5,%ymm6
4030d1: vpaddd %ymm6,%ymm4,%ymm4
4030d5: vpmulld 0x74(%rdi,%r9,4),%ymm5,%ymm5
4030dc: vpaddd %ymm5,%ymm1,%ymm1
4030e0: vpbroadcastd 0x18(%rcx),%ymm5
4030e6: vpmulld 0x18(%rdi,%r9,4),%ymm5,%ymm6
4030ed: vpaddd %ymm6,%ymm2,%ymm2
4030f1: vpmulld 0x38(%rdi,%r9,4),%ymm5,%ymm6
4030f8: vpaddd %ymm6,%ymm3,%ymm3
4030fc: vpmulld 0x58(%rdi,%r9,4),%ymm5,%ymm6
403103: vpaddd %ymm6,%ymm4,%ymm4
403107: vpmulld 0x78(%rdi,%r9,4),%ymm5,%ymm5
40310e: vpaddd %ymm5,%ymm1,%ymm1
403112: vpbroadcastd 0x1c(%rcx),%ymm5
403118: vpmulld 0x1c(%rdi,%r9,4),%ymm5,%ymm6
40311f: vpaddd %ymm6,%ymm2,%ymm2
403123: vpmulld 0x3c(%rdi,%r9,4),%ymm5,%ymm6
40312a: vpaddd %ymm6,%ymm3,%ymm3
40312e: vpmulld 0x5c(%rdi,%r9,4),%ymm5,%ymm6
403135: vpaddd %ymm6,%ymm4,%ymm4
403139: vpmulld 0x7c(%rdi,%r9,4),%ymm5,%ymm5
403140: vpaddd %ymm5,%ymm1,%ymm1
403144: vpbroadcastd 0x20(%rcx),%ymm5
40314a: vpmulld 0x20(%rdi,%r9,4),%ymm5,%ymm6
403151: vpaddd %ymm6,%ymm2,%ymm2
403155: vpmulld 0x40(%rdi,%r9,4),%ymm5,%ymm6
40315c: vpaddd %ymm6,%ymm3,%ymm3
403160: vpmulld 0x60(%rdi,%r9,4),%ymm5,%ymm6
403167: vpaddd %ymm6,%ymm4,%ymm4
40316b: vpmulld 0x80(%rdi,%r9,4),%ymm5,%ymm5
403175: vpaddd %ymm5,%ymm1,%ymm1
403179: vpbroadcastd 0x24(%rcx),%ymm5
40317f: vpmulld 0x24(%rdi,%r9,4),%ymm5,%ymm6
403186: vpaddd %ymm6,%ymm2,%ymm2
40318a: vpmulld 0x44(%rdi,%r9,4),%ymm5,%ymm6
403191: vpaddd %ymm6,%ymm3,%ymm3
403195: vpmulld 0x64(%rdi,%r9,4),%ymm5,%ymm6
40319c: vpaddd %ymm6,%ymm4,%ymm4
4031a0: vpmulld 0x84(%rdi,%r9,4),%ymm5,%ymm5
4031aa: vpaddd %ymm5,%ymm1,%ymm1
4031ae: vpbroadcastd 0x28(%rcx),%ymm5
4031b4: vpmulld 0x28(%rdi,%r9,4),%ymm5,%ymm6
4031bb: vpaddd %ymm6,%ymm2,%ymm2
4031bf: vpmulld 0x48(%rdi,%r9,4),%ymm5,%ymm6
4031c6: vpaddd %ymm6,%ymm3,%ymm3
4031ca: vpmulld 0x68(%rdi,%r9,4),%ymm5,%ymm6
4031d1: vpaddd %ymm6,%ymm4,%ymm4
4031d5: vpmulld 0x88(%rdi,%r9,4),%ymm5,%ymm5
4031df: vpaddd %ymm5,%ymm1,%ymm1
4031e3: vpbroadcastd 0x2c(%rcx),%ymm5
4031e9: vpmulld 0x2c(%rdi,%r9,4),%ymm5,%ymm6
4031f0: vpaddd %ymm6,%ymm2,%ymm2
4031f4: vpmulld 0x4c(%rdi,%r9,4),%ymm5,%ymm6
4031fb: vpaddd %ymm6,%ymm3,%ymm3
4031ff: vpmulld 0x6c(%rdi,%r9,4),%ymm5,%ymm6
403206: vpaddd %ymm6,%ymm4,%ymm4
40320a: vpmulld 0x8c(%rdi,%r9,4),%ymm5,%ymm5
403214: vpaddd %ymm5,%ymm1,%ymm1
403218: vpbroadcastd 0x30(%rcx),%ymm5
40321e: vpmulld 0x30(%rdi,%r9,4),%ymm5,%ymm6
403225: vpaddd %ymm6,%ymm2,%ymm2
403229: vpmulld 0x50(%rdi,%r9,4),%ymm5,%ymm6
403230: vpaddd %ymm6,%ymm3,%ymm3
403234: vpmulld 0x70(%rdi,%r9,4),%ymm5,%ymm6
40323b: vpaddd %ymm6,%ymm4,%ymm4
40323f: vpmulld 0x90(%rdi,%r9,4),%ymm5,%ymm5
403249: vpaddd %ymm5,%ymm1,%ymm1
40324d: vpbroadcastd 0x34(%rcx),%ymm5
403253: vpmulld 0x34(%rdi,%r9,4),%ymm5,%ymm6
40325a: vpaddd %ymm6,%ymm2,%ymm2
40325e: vpmulld 0x54(%rdi,%r9,4),%ymm5,%ymm6
403265: vpaddd %ymm6,%ymm3,%ymm3
403269: vpmulld 0x74(%rdi,%r9,4),%ymm5,%ymm6
403270: vpaddd %ymm6,%ymm4,%ymm4
403274: vpmulld 0x94(%rdi,%r9,4),%ymm5,%ymm5
40327e: vpaddd %ymm5,%ymm1,%ymm1
403282: vpbroadcastd 0x38(%rcx),%ymm5
403288: vpmulld 0x38(%rdi,%r9,4),%ymm5,%ymm6
40328f: vpaddd %ymm6,%ymm2,%ymm2
403293: vpmulld 0x58(%rdi,%r9,4),%ymm5,%ymm6
40329a: vpaddd %ymm6,%ymm3,%ymm3
40329e: vpmulld 0x78(%rdi,%r9,4),%ymm5,%ymm6
4032a5: vpaddd %ymm6,%ymm4,%ymm4
4032a9: vpmulld 0x98(%rdi,%r9,4),%ymm5,%ymm5
4032b3: vpaddd %ymm5,%ymm1,%ymm1
4032b7: vpbroadcastd 0x3c(%rcx),%ymm5
4032bd: vpmulld 0x3c(%rdi,%r9,4),%ymm5,%ymm6
4032c4: vpaddd %ymm6,%ymm2,%ymm2
4032c8: vpmulld 0x5c(%rdi,%r9,4),%ymm5,%ymm6
4032cf: vpaddd %ymm6,%ymm3,%ymm3
4032d3: vpmulld 0x7c(%rdi,%r9,4),%ymm5,%ymm6
4032da: vpaddd %ymm6,%ymm4,%ymm4
4032de: vpmulld 0x9c(%rdi,%r9,4),%ymm5,%ymm5
4032e8: vpaddd %ymm5,%ymm1,%ymm1
4032ec: vpaddd %ymm0,%ymm2,%ymm2
4032f0: vpsrld $0x8,%ymm2,%ymm2
4032f5: vmovdqu %ymm2,(%rdx,%r9,4)
4032fb: vpaddd %ymm0,%ymm3,%ymm3
4032ff: vpsrld $0x8,%ymm3,%ymm3
403304: vmovdqu %ymm3,0x20(%rdx,%r9,4)
40330b: vpaddd %ymm0,%ymm4,%ymm4
40330f: vpsrld $0x8,%ymm4,%ymm4
403314: vmovdqu %ymm4,0x40(%rdx,%r9,4)
40331b: vpaddd %ymm0,%ymm1,%ymm1
40331f: vpsrld $0x8,%ymm1,%ymm1
403324: vmovdqu %ymm1,0x60(%rdx,%r9,4)
40332b: add    $0x20,%r9d
40332f: cmp    %r8d,%r9d
403332: jb     0x402fc6

# Previous locked FTFTLC varints | Linux x64 | -O3
# Worker SHA-256 282ca4da3ffd2f68975d2e4b40e1622b14e9075ab8bd2769cf74e409e73cbd32
4037e6: mov    %r9,%r8
4037e9: xor    %r9d,%r9d
4037ec: xor    %r10d,%r10d
4037ef: mov    %rcx,%rax
4037f2: shr    $0x2,%eax
4037f5: mov    (%rdi,%rax,4),%eax
4037f8: mov    %rcx,%r11
4037fb: and    $0x3,%r11d
4037ff: shl    $0x3,%r11d
403803: shrx   %r11d,%eax,%eax
403808: mov    %rax,%r11
40380b: and    $0x7f,%r11d
40380f: shlx   %r9d,%r11d,%r11d
403814: or     %r11d,%r10d
403817: test   $0x80,%al
403819: jne    0x40382c
40381b: lea    0x1(%r8),%r9d
40381f: mov    %r10d,(%rdx,%r8,4)
403823: add    $0x1,%ecx
403826: cmp    %esi,%ecx
403828: jb     0x4037e6
40382a: jmp    0x40383a
40382c: add    $0x7,%r9d
403830: add    $0x1,%ecx
403833: cmp    %esi,%ecx
403835: jb     0x4037ef
403837: mov    %r8,%r9
40383a: mov    %r9,%rax
40383d: ret

# Locked FTFTLC FIR | Linux x64 | -O3
# Worker SHA-256 391984a7f57617579c258191ad67f8c2035c18bbdf54fccf37140eb6b2266481
4030a0: lea    -0x20(%rsi),%r8d
4030a4: mov    (%rcx),%r9d
4030a7: xor    0x3c(%rcx),%r9d
4030ab: or     $0x0,%r9d
4030af: mov    0x4(%rcx),%r10d
4030b3: xor    0x38(%rcx),%r10d
4030b7: or     %r10d,%r9d
4030ba: mov    0x8(%rcx),%r10d
4030be: xor    0x34(%rcx),%r10d
4030c2: or     %r10d,%r9d
4030c5: mov    0xc(%rcx),%r10d
4030c9: xor    0x30(%rcx),%r10d
4030cd: or     %r10d,%r9d
4030d0: mov    0x10(%rcx),%r10d
4030d4: xor    0x2c(%rcx),%r10d
4030d8: or     %r10d,%r9d
4030db: mov    0x14(%rcx),%r10d
4030df: xor    0x28(%rcx),%r10d
4030e3: or     %r10d,%r9d
4030e6: mov    0x18(%rcx),%r10d
4030ea: xor    0x24(%rcx),%r10d
4030ee: or     %r10d,%r9d
4030f1: mov    0x1c(%rcx),%r10d
4030f5: xor    0x20(%rcx),%r10d
4030f9: or     %r10d,%r9d
4030fc: jne    0x403106
4030fe: xor    %r9d,%r9d
403101: jmp    0x4033c7
403106: xor    %r9d,%r9d
403109: jmp    0x40310e
40310b: mov    %r10,%r9
40310e: mov    %r9d,%r10d
403111: lea    (%rdi,%r10,4),%rax
403115: lea    (%rdx,%r10,4),%r10
403119: mov    $0x80,%r11d
40311f: vpbroadcastd %r11d,%zmm27
403125: vpbroadcastd (%rcx),%zmm26
40312b: vpmulld (%rax),%zmm26,%zmm16
403131: vpmulld 0x40(%rax),%zmm26,%zmm17
403138: vpbroadcastd 0x4(%rcx),%zmm26
40313f: vpmulld 0x4(%rax),%zmm26,%zmm18
403149: vpmulld 0x44(%rax),%zmm26,%zmm19
403153: vpbroadcastd 0x8(%rcx),%zmm26
40315a: vpmulld 0x8(%rax),%zmm26,%zmm20
403164: vpmulld 0x48(%rax),%zmm26,%zmm21
40316e: vpbroadcastd 0xc(%rcx),%zmm26
403175: vpmulld 0xc(%rax),%zmm26,%zmm22
40317f: vpmulld 0x4c(%rax),%zmm26,%zmm23
403189: vpbroadcastd 0x10(%rcx),%zmm26
403190: vpmulld 0x10(%rax),%zmm26,%zmm24
40319a: vpaddd %zmm24,%zmm16,%zmm16
4031a0: vpmulld 0x50(%rax),%zmm26,%zmm25
4031aa: vpaddd %zmm25,%zmm17,%zmm17
4031b0: vpbroadcastd 0x14(%rcx),%zmm26
4031b7: vpmulld 0x14(%rax),%zmm26,%zmm24
4031c1: vpaddd %zmm24,%zmm18,%zmm18
4031c7: vpmulld 0x54(%rax),%zmm26,%zmm25
4031d1: vpaddd %zmm25,%zmm19,%zmm19
4031d7: vpbroadcastd 0x18(%rcx),%zmm26
4031de: vpmulld 0x18(%rax),%zmm26,%zmm24
4031e8: vpaddd %zmm24,%zmm20,%zmm20
4031ee: vpmulld 0x58(%rax),%zmm26,%zmm25
4031f8: vpaddd %zmm25,%zmm21,%zmm21
4031fe: vpbroadcastd 0x1c(%rcx),%zmm26
403205: vpmulld 0x1c(%rax),%zmm26,%zmm24
40320f: vpaddd %zmm24,%zmm22,%zmm22
403215: vpmulld 0x5c(%rax),%zmm26,%zmm25
40321f: vpaddd %zmm25,%zmm23,%zmm23
403225: vpbroadcastd 0x20(%rcx),%zmm26
40322c: vpmulld 0x20(%rax),%zmm26,%zmm24
403236: vpaddd %zmm24,%zmm16,%zmm16
40323c: vpmulld 0x60(%rax),%zmm26,%zmm25
403246: vpaddd %zmm25,%zmm17,%zmm17
40324c: vpbroadcastd 0x24(%rcx),%zmm26
403253: vpmulld 0x24(%rax),%zmm26,%zmm24
40325d: vpaddd %zmm24,%zmm18,%zmm18
403263: vpmulld 0x64(%rax),%zmm26,%zmm25
40326d: vpaddd %zmm25,%zmm19,%zmm19
403273: vpbroadcastd 0x28(%rcx),%zmm26
40327a: vpmulld 0x28(%rax),%zmm26,%zmm24
403284: vpaddd %zmm24,%zmm20,%zmm20
40328a: vpmulld 0x68(%rax),%zmm26,%zmm25
403294: vpaddd %zmm25,%zmm21,%zmm21
40329a: vpbroadcastd 0x2c(%rcx),%zmm26
4032a1: vpmulld 0x2c(%rax),%zmm26,%zmm24
4032ab: vpaddd %zmm24,%zmm22,%zmm22
4032b1: vpmulld 0x6c(%rax),%zmm26,%zmm25
4032bb: vpaddd %zmm25,%zmm23,%zmm23
4032c1: vpbroadcastd 0x30(%rcx),%zmm26
4032c8: vpmulld 0x30(%rax),%zmm26,%zmm24
4032d2: vpaddd %zmm24,%zmm16,%zmm16
4032d8: vpmulld 0x70(%rax),%zmm26,%zmm25
4032e2: vpaddd %zmm25,%zmm17,%zmm17
4032e8: vpbroadcastd 0x34(%rcx),%zmm26
4032ef: vpmulld 0x34(%rax),%zmm26,%zmm24
4032f9: vpaddd %zmm24,%zmm18,%zmm18
4032ff: vpmulld 0x74(%rax),%zmm26,%zmm25
403309: vpaddd %zmm25,%zmm19,%zmm19
40330f: vpbroadcastd 0x38(%rcx),%zmm26
403316: vpmulld 0x38(%rax),%zmm26,%zmm24
403320: vpaddd %zmm24,%zmm20,%zmm20
403326: vpmulld 0x78(%rax),%zmm26,%zmm25
403330: vpaddd %zmm25,%zmm21,%zmm21
403336: vpbroadcastd 0x3c(%rcx),%zmm26
40333d: vpmulld 0x3c(%rax),%zmm26,%zmm24
403347: vpaddd %zmm24,%zmm22,%zmm22
40334d: vpmulld 0x7c(%rax),%zmm26,%zmm25
403357: vpaddd %zmm25,%zmm23,%zmm23
40335d: vpaddd %zmm18,%zmm16,%zmm16
403363: vpaddd %zmm19,%zmm17,%zmm17
403369: vpaddd %zmm22,%zmm20,%zmm20
40336f: vpaddd %zmm23,%zmm21,%zmm21
403375: vpaddd %zmm20,%zmm16,%zmm16
40337b: vpaddd %zmm21,%zmm17,%zmm17
403381: vpaddd %zmm27,%zmm16,%zmm16
403387: vpsrld $0x8,%zmm16,%zmm16
40338e: vmovdqu64 %zmm16,(%r10)
403394: vpaddd %zmm27,%zmm17,%zmm17
40339a: vpsrld $0x8,%zmm17,%zmm17
4033a1: vmovdqu64 %zmm17,0x40(%r10)
4033a8: lea    0x20(%r9),%r10d
4033ac: cmp    %r8d,%r10d
4033af: cmovae %r8d,%r10d
4033b3: cmp    %r8d,%r9d
4033b6: jb     0x40310b
4033bc: mov    %rsi,%r8
4033bf: jmp    0x403640
4033c4: mov    %r10,%r9
4033c7: mov    %r9d,%r10d
4033ca: lea    (%rdi,%r10,4),%rax
4033ce: lea    (%rdx,%r10,4),%r10
4033d2: mov    $0x80,%r11d
4033d8: vpbroadcastd %r11d,%zmm27
4033de: vpbroadcastd (%rcx),%zmm26
4033e4: vmovdqu64 (%rax),%zmm16
4033ea: vpaddd 0x3c(%rax),%zmm16,%zmm16
4033f4: vpmulld %zmm26,%zmm16,%zmm16
4033fa: vmovdqu64 0x40(%rax),%zmm17
403401: vpaddd 0x7c(%rax),%zmm17,%zmm17
40340b: vpmulld %zmm26,%zmm17,%zmm17
403411: vpbroadcastd 0x4(%rcx),%zmm26
403418: vmovdqu64 0x4(%rax),%zmm18
403422: vpaddd 0x38(%rax),%zmm18,%zmm18
40342c: vpmulld %zmm26,%zmm18,%zmm18
403432: vmovdqu64 0x44(%rax),%zmm19
40343c: vpaddd 0x78(%rax),%zmm19,%zmm19
403446: vpmulld %zmm26,%zmm19,%zmm19
40344c: vpbroadcastd 0x8(%rcx),%zmm26
403453: vmovdqu64 0x8(%rax),%zmm20
40345d: vpaddd 0x34(%rax),%zmm20,%zmm20
403467: vpmulld %zmm26,%zmm20,%zmm20
40346d: vmovdqu64 0x48(%rax),%zmm21
403477: vpaddd 0x74(%rax),%zmm21,%zmm21
403481: vpmulld %zmm26,%zmm21,%zmm21
403487: vpbroadcastd 0xc(%rcx),%zmm26
40348e: vmovdqu64 0xc(%rax),%zmm22
403498: vpaddd 0x30(%rax),%zmm22,%zmm22
4034a2: vpmulld %zmm26,%zmm22,%zmm22
4034a8: vmovdqu64 0x4c(%rax),%zmm23
4034b2: vpaddd 0x70(%rax),%zmm23,%zmm23
4034bc: vpmulld %zmm26,%zmm23,%zmm23
4034c2: vpbroadcastd 0x10(%rcx),%zmm26
4034c9: vmovdqu64 0x10(%rax),%zmm24
4034d3: vpaddd 0x2c(%rax),%zmm24,%zmm24
4034dd: vpmulld %zmm26,%zmm24,%zmm24
4034e3: vpaddd %zmm24,%zmm16,%zmm16
4034e9: vmovdqu64 0x50(%rax),%zmm25
4034f3: vpaddd 0x6c(%rax),%zmm25,%zmm25
4034fd: vpmulld %zmm26,%zmm25,%zmm25
403503: vpaddd %zmm25,%zmm17,%zmm17
403509: vpbroadcastd 0x14(%rcx),%zmm26
403510: vmovdqu64 0x14(%rax),%zmm24
40351a: vpaddd 0x28(%rax),%zmm24,%zmm24
403524: vpmulld %zmm26,%zmm24,%zmm24
40352a: vpaddd %zmm24,%zmm18,%zmm18
403530: vmovdqu64 0x54(%rax),%zmm25
40353a: vpaddd 0x68(%rax),%zmm25,%zmm25
403544: vpmulld %zmm26,%zmm25,%zmm25
40354a: vpaddd %zmm25,%zmm19,%zmm19
403550: vpbroadcastd 0x18(%rcx),%zmm26
403557: vmovdqu64 0x18(%rax),%zmm24
403561: vpaddd 0x24(%rax),%zmm24,%zmm24
40356b: vpmulld %zmm26,%zmm24,%zmm24
403571: vpaddd %zmm24,%zmm20,%zmm20
403577: vmovdqu64 0x58(%rax),%zmm25
403581: vpaddd 0x64(%rax),%zmm25,%zmm25
40358b: vpmulld %zmm26,%zmm25,%zmm25
403591: vpaddd %zmm25,%zmm21,%zmm21
403597: vpbroadcastd 0x1c(%rcx),%zmm26
40359e: vmovdqu64 0x1c(%rax),%zmm24
4035a8: vpaddd 0x20(%rax),%zmm24,%zmm24
4035b2: vpmulld %zmm26,%zmm24,%zmm24
4035b8: vpaddd %zmm24,%zmm22,%zmm22
4035be: vmovdqu64 0x5c(%rax),%zmm25
4035c8: vpaddd 0x60(%rax),%zmm25,%zmm25
4035d2: vpmulld %zmm26,%zmm25,%zmm25
4035d8: vpaddd %zmm25,%zmm23,%zmm23
4035de: vpaddd %zmm18,%zmm16,%zmm16
4035e4: vpaddd %zmm19,%zmm17,%zmm17
4035ea: vpaddd %zmm22,%zmm20,%zmm20
4035f0: vpaddd %zmm23,%zmm21,%zmm21
4035f6: vpaddd %zmm20,%zmm16,%zmm16
4035fc: vpaddd %zmm21,%zmm17,%zmm17
403602: vpaddd %zmm27,%zmm16,%zmm16
403608: vpsrld $0x8,%zmm16,%zmm16
40360f: vmovdqu64 %zmm16,(%r10)
403615: vpaddd %zmm27,%zmm17,%zmm17
40361b: vpsrld $0x8,%zmm17,%zmm17
403622: vmovdqu64 %zmm17,0x40(%r10)
403629: lea    0x20(%r9),%r10d
40362d: cmp    %r8d,%r10d
403630: cmovae %r8d,%r10d
403634: cmp    %r8d,%r9d
403637: jb     0x4033c4

# Locked FTFTLC varints | Linux x64 | -O3
# Worker SHA-256 391984a7f57617579c258191ad67f8c2035c18bbdf54fccf37140eb6b2266481
4042e7: mov    (%rdi,%r9,1),%ecx
4042eb: test   $0x80,%cl
4042ee: je     0x4043a4
4042f4: test   $0x8000,%ecx
4042fa: je     0x404383
404300: test   $0x800000,%ecx
404306: je     0x404362
404308: test   $0x80000000,%ecx
40430e: je     0x404345
404310: movzbl 0x4(%rdi,%r9,1),%eax
404316: test   $0x80,%al
404318: je     0x404322
40431a: mov    %r9,%rcx
40431d: jmp    0x4043c4
404322: mov    $0x7f7f7f7f,%r11d
404328: pext   %r11d,%ecx,%ecx
40432d: shl    $0x1c,%eax
404330: or     %eax,%ecx
404332: mov    %ecx,(%rdx,%r10,4)
404336: add    $0x1,%r10d
40433a: add    $0x5,%r9d
40433e: cmp    %r8d,%r9d
404341: jb     0x4042e7
404343: jmp    0x4043bc
404345: mov    $0x7f7f7f7f,%eax
40434a: pext   %eax,%ecx,%ecx
40434f: mov    %ecx,(%rdx,%r10,4)
404353: add    $0x1,%r10d
404357: add    $0x4,%r9d
40435b: cmp    %r8d,%r9d
40435e: jb     0x4042e7
404360: jmp    0x4043bc
404362: mov    $0x7f7f7f,%eax
404367: pext   %eax,%ecx,%ecx
40436c: mov    %ecx,(%rdx,%r10,4)
404370: add    $0x1,%r10d
404374: add    $0x3,%r9d
404378: cmp    %r8d,%r9d
40437b: jb     0x4042e7
404381: jmp    0x4043bc
404383: mov    $0x7f7f,%eax
404388: pext   %eax,%ecx,%ecx
40438d: mov    %ecx,(%rdx,%r10,4)
404391: add    $0x1,%r10d
404395: add    $0x2,%r9d
404399: cmp    %r8d,%r9d
40439c: jb     0x4042e7
4043a2: jmp    0x4043bc
4043a4: and    $0x7f,%ecx
4043a7: mov    %ecx,(%rdx,%r10,4)
4043ab: add    $0x1,%r10d
4043af: add    $0x1,%r9d
4043b3: cmp    %r8d,%r9d
4043b6: jb     0x4042e7

# Native Clang 18.1.3 FIR | Linux x64 | -O3
# Worker SHA-256 20ea075c28fd60b1231492c5f2c694cbed084c5b36fd2cbaf3bcf84fc5f8227a
2ae0:   vpmulld (%rdi,%r10,1),%zmm0,%zmm17
2ae7:   vpmulld 0x4(%rdi,%r10,1),%zmm1,%zmm18
2af2:   vpmulld 0x8(%rdi,%r10,1),%zmm2,%zmm19
2afd:   vpmulld 0xc(%rdi,%r10,1),%zmm3,%zmm20
2b08:   vpaddd %zmm18,%zmm17,%zmm17
2b0e:   vpaddd %zmm20,%zmm19,%zmm18
2b14:   vpmulld 0x10(%rdi,%r10,1),%zmm4,%zmm19
2b1f:   vpaddd %zmm18,%zmm17,%zmm17
2b25:   vpmulld 0x14(%rdi,%r10,1),%zmm5,%zmm18
2b30:   vpaddd %zmm18,%zmm19,%zmm18
2b36:   vpmulld 0x18(%rdi,%r10,1),%zmm6,%zmm19
2b41:   vpaddd %zmm19,%zmm18,%zmm18
2b47:   vpaddd %zmm18,%zmm17,%zmm17
2b4d:   vpmulld 0x1c(%rdi,%r10,1),%zmm7,%zmm18
2b58:   vpmulld 0x20(%rdi,%r10,1),%zmm8,%zmm19
2b63:   vpaddd %zmm19,%zmm18,%zmm18
2b69:   vpmulld 0x24(%rdi,%r10,1),%zmm9,%zmm19
2b74:   vpaddd %zmm19,%zmm18,%zmm18
2b7a:   vpmulld 0x28(%rdi,%r10,1),%zmm10,%zmm19
2b85:   vpaddd %zmm19,%zmm18,%zmm18
2b8b:   vpaddd %zmm18,%zmm17,%zmm17
2b91:   vpmulld 0x2c(%rdi,%r10,1),%zmm11,%zmm18
2b9c:   vpmulld 0x30(%rdi,%r10,1),%zmm12,%zmm19
2ba7:   vpaddd %zmm19,%zmm18,%zmm18
2bad:   vpmulld 0x34(%rdi,%r10,1),%zmm13,%zmm19
2bb8:   vpaddd %zmm19,%zmm18,%zmm18
2bbe:   vpmulld 0x38(%rdi,%r10,1),%zmm14,%zmm19
2bc9:   vpmulld 0x3c(%rdi,%r10,1),%zmm15,%zmm20
2bd4:   vpaddd %zmm19,%zmm18,%zmm18
2bda:   vpaddd %zmm20,%zmm18,%zmm18
2be0:   vpaddd %zmm18,%zmm17,%zmm17
2be6:   vpaddd %zmm16,%zmm17,%zmm17
2bec:   vpsrld $0x8,%zmm17,%zmm17
2bf3:   vmovdqu64 %zmm17,(%rdx,%r10,1)
2bfa:   add    $0x40,%r10
2bfe:   cmp    %r10,%r9
2c01:   jne    2ae0 <fir+0x4a0>

# Native Clang 18.1.3 varints | Linux x64 | -O3
# Worker SHA-256 20ea075c28fd60b1231492c5f2c694cbed084c5b36fd2cbaf3bcf84fc5f8227a
32c0:   test   %esi,%esi
32c2:   je     332a <varints+0x6a>
32c4:   push   %rbx
32c5:   xor    %ecx,%ecx
32c7:   xor    %eax,%eax
32c9:   xor    %r8d,%r8d
32cc:   xor    %r11d,%r11d
32cf:   xor    %r9d,%r9d
32d2:   jmp    32fd <varints+0x3d>
32d4:   data16 data16 cs nopw 0x0(%rax,%rax,1)
32e0:   mov    %eax,%r9d
32e3:   inc    %eax
32e5:   mov    %r10d,(%rdx,%r9,4)
32e9:   xor    %r9d,%r9d
32ec:   xor    %r10d,%r10d
32ef:   inc    %r8d
32f2:   add    $0x8,%ecx
32f5:   mov    %r10d,%r11d
32f8:   cmp    %r8d,%esi
32fb:   je     3328 <varints+0x68>
32fd:   mov    %r8d,%r10d
3300:   and    $0xfffffffc,%r10d
3304:   mov    %ecx,%ebx
3306:   and    $0x18,%bl
3309:   shrx   %ebx,(%rdi,%r10,1),%ebx
330f:   mov    %ebx,%r10d
3312:   and    $0x7f,%r10d
3316:   shlx   %r9d,%r10d,%r10d
331b:   or     %r11d,%r10d
331e:   test   %bl,%bl
3320:   jns    32e0 <varints+0x20>
3322:   add    $0x7,%r9d
3326:   jmp    32ef <varints+0x2f>
3328:   pop    %rbx
3329:   ret
332a:   xor    %eax,%eax
332c:   ret
