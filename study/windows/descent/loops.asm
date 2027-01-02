# 0.5.0 bounded descent | Windows x64 | -O3
# Worker SHA-256 dae0c484796519c50bd527e11fcb99ba43ee85cb07875d3fee855d08e86a9b00
40a9c0:         movq    %rax, %r9
40a9c3:         leal    0x1(%rcx), %eax
40a9c6:         movl    (%rdx,%rcx,4), %r11d
40a9ca:         cmpl    %edi, %eax
40a9cc:         jae     0x40a9d7 <.text+0x99d7>
40a9ce:         movl    0x4(%rdx,%rcx,4), %ebx
40a9d2:         cmpl    %ebx, %r11d
40a9d5:         jb      0x40a9dc <.text+0x99dc>
40a9d7:         movq    %rcx, %rax
40a9da:         jmp     0x40a9df <.text+0x99df>
40a9dc:         movq    %rbx, %r11
40a9df:         cmpl    %r10d, %r11d
40a9e2:         jbe     0x40a9f3 <.text+0x99f3>
40a9e4:         movl    %r11d, (%rdx,%r9,4)
40a9e8:         leal    0x1(%rax,%rax), %ecx
40a9ec:         cmpl    %edi, %ecx
40a9ee:         jb      0x40a9c0 <.text+0x99c0>
40a9f0:         movq    %rax, %r9

# Paired descent and single-child fallback | Windows x64 | -O3
# Worker SHA-256 95e0cb7c12422c8c0070afb9f35d16a74223d425e8799f9d78a3c6ba9b2c2609
40a9b9:         leal    -0x1(%rdi), %eax
40a9bc:         cmpl    %eax, %ecx
40a9be:         jb      0x40a9c5 <.text+0x99c5>
40a9c0:         jmp     0x40aa03 <.text+0x9a03>
40a9c2:         movq    %r11, %r9
40a9c5:         leal    0x1(%rcx), %r11d
40a9c9:         movl    (%rdx,%rcx,4), %ebx
40a9cc:         movl    0x4(%rdx,%rcx,4), %r12d
40a9d1:         cmpl    %r12d, %ebx
40a9d4:         jb      0x40a9dc <.text+0x99dc>
40a9d6:         movq    %rcx, %r11
40a9d9:         movq    %rbx, %r12
40a9dc:         cmpl    %r10d, %r12d
40a9df:         jbe     0x40aa33 <.text+0x9a33>
40a9e1:         movl    %r12d, (%rdx,%r9,4)
40a9e5:         leal    0x1(%r11,%r11), %ecx
40a9ea:         cmpl    %eax, %ecx
40a9ec:         jb      0x40a9c2 <.text+0x99c2>
40a9ee:         jne     0x40a9f5 <.text+0x99f5>
40a9f0:         movq    %r11, %r9
40a9f3:         jmp     0x40aa03 <.text+0x9a03>
40a9f5:         movq    %r11, %r9
40a9f8:         jmp     0x40aa33 <.text+0x9a33>
40a9fa:         nopw    (%rax,%rax)
40aa00:         movq    %rax, %r9
40aa03:         leal    0x1(%rcx), %eax
40aa06:         movl    (%rdx,%rcx,4), %r11d
40aa0a:         cmpl    %edi, %eax
40aa0c:         jae     0x40aa17 <.text+0x9a17>
40aa0e:         movl    0x4(%rdx,%rcx,4), %ebx
40aa12:         cmpl    %ebx, %r11d
40aa15:         jb      0x40aa1c <.text+0x9a1c>
40aa17:         movq    %rcx, %rax
40aa1a:         jmp     0x40aa1f <.text+0x9a1f>
40aa1c:         movq    %rbx, %r11
40aa1f:         cmpl    %r10d, %r11d
40aa22:         jbe     0x40aa33 <.text+0x9a33>
40aa24:         movl    %r11d, (%rdx,%r9,4)
40aa28:         leal    0x1(%rax,%rax), %ecx
40aa2c:         cmpl    %edi, %ecx
40aa2e:         jb      0x40aa00 <.text+0x9a00>
40aa30:         movq    %rax, %r9
40aa33:         movl    %r9d, %r9d

# 0.5.0 four-block AVX2 loop | Windows x64 | -O3
# Worker SHA-256 29ccc2139f2e6233f7d9d133827a686ee6868eb892a75cdcf033a60210e2e054
4012a8:         vmovdqu (%r9), %ymm0
4012ad:         vpsadbw 0x2000(%r9), %ymm0, %ymm0
4012b6:         vmovdqu 0x20(%r9), %ymm1
4012bc:         vpsadbw 0x2020(%r9), %ymm1, %ymm1
4012c5:         vpaddq  %ymm1, %ymm0, %ymm0
4012c9:         vmovdqu 0x40(%r9), %ymm1
4012cf:         vpsadbw 0x2040(%r9), %ymm1, %ymm1
4012d8:         vpaddq  %ymm1, %ymm0, %ymm0
4012dc:         vmovdqu 0x60(%r9), %ymm1
4012e2:         vpsadbw 0x2060(%r9), %ymm1, %ymm1
4012eb:         vpaddq  %ymm1, %ymm0, %ymm0
4012ef:         vmovdqu 0x80(%r9), %ymm1
4012f8:         vpsadbw 0x2080(%r9), %ymm1, %ymm1
401301:         vpaddq  %ymm1, %ymm0, %ymm0
401305:         vmovdqu 0xa0(%r9), %ymm1
40130e:         vpsadbw 0x20a0(%r9), %ymm1, %ymm1
401317:         vpaddq  %ymm1, %ymm0, %ymm0
40131b:         vmovdqu 0xc0(%r9), %ymm1
401324:         vpsadbw 0x20c0(%r9), %ymm1, %ymm1
40132d:         vpaddq  %ymm1, %ymm0, %ymm0
401331:         vmovdqu 0xe0(%r9), %ymm1
40133a:         vpsadbw 0x20e0(%r9), %ymm1, %ymm1
401343:         vpaddq  %ymm1, %ymm0, %ymm0
401347:         vmovdqu 0x100(%r9), %ymm1
401350:         vpsadbw 0x2100(%r9), %ymm1, %ymm1
401359:         vmovdqu 0x120(%r9), %ymm2
401362:         vpsadbw 0x2120(%r9), %ymm2, %ymm2
40136b:         vpaddq  %ymm2, %ymm1, %ymm1
40136f:         vmovdqu 0x140(%r9), %ymm2
401378:         vpsadbw 0x2140(%r9), %ymm2, %ymm2
401381:         vpaddq  %ymm2, %ymm1, %ymm1
401385:         vmovdqu 0x160(%r9), %ymm2
40138e:         vpsadbw 0x2160(%r9), %ymm2, %ymm2
401397:         vpaddq  %ymm2, %ymm1, %ymm1
40139b:         vmovdqu 0x180(%r9), %ymm2
4013a4:         vpsadbw 0x2180(%r9), %ymm2, %ymm2
4013ad:         vpaddq  %ymm2, %ymm1, %ymm1
4013b1:         vmovdqu 0x1a0(%r9), %ymm2
4013ba:         vpsadbw 0x21a0(%r9), %ymm2, %ymm2
4013c3:         vpaddq  %ymm2, %ymm1, %ymm1
4013c7:         vmovdqu 0x1c0(%r9), %ymm2
4013d0:         vpsadbw 0x21c0(%r9), %ymm2, %ymm2
4013d9:         vpaddq  %ymm2, %ymm1, %ymm1
4013dd:         vmovdqu 0x1e0(%r9), %ymm2
4013e6:         vpsadbw 0x21e0(%r9), %ymm2, %ymm2
4013ef:         vpaddq  %ymm2, %ymm1, %ymm1
4013f3:         vphaddd %ymm1, %ymm0, %ymm0
4013f8:         vmovdqu 0x200(%r9), %ymm1
401401:         vpsadbw 0x2200(%r9), %ymm1, %ymm1
40140a:         vmovdqu 0x220(%r9), %ymm2
401413:         vpsadbw 0x2220(%r9), %ymm2, %ymm2
40141c:         vpaddq  %ymm2, %ymm1, %ymm1
401420:         vmovdqu 0x240(%r9), %ymm2
401429:         vpsadbw 0x2240(%r9), %ymm2, %ymm2
401432:         vpaddq  %ymm2, %ymm1, %ymm1
401436:         vmovdqu 0x260(%r9), %ymm2
40143f:         vpsadbw 0x2260(%r9), %ymm2, %ymm2
401448:         vpaddq  %ymm2, %ymm1, %ymm1
40144c:         vmovdqu 0x280(%r9), %ymm2
401455:         vpsadbw 0x2280(%r9), %ymm2, %ymm2
40145e:         vpaddq  %ymm2, %ymm1, %ymm1
401462:         vmovdqu 0x2a0(%r9), %ymm2
40146b:         vpsadbw 0x22a0(%r9), %ymm2, %ymm2
401474:         vpaddq  %ymm2, %ymm1, %ymm1
401478:         vmovdqu 0x2c0(%r9), %ymm2
401481:         vpsadbw 0x22c0(%r9), %ymm2, %ymm2
40148a:         vpaddq  %ymm2, %ymm1, %ymm1
40148e:         vmovdqu 0x2e0(%r9), %ymm2
401497:         vpsadbw 0x22e0(%r9), %ymm2, %ymm2
4014a0:         vpaddq  %ymm2, %ymm1, %ymm1
4014a4:         vmovdqu 0x300(%r9), %ymm2
4014ad:         vpsadbw 0x2300(%r9), %ymm2, %ymm2
4014b6:         vmovdqu 0x320(%r9), %ymm3
4014bf:         vpsadbw 0x2320(%r9), %ymm3, %ymm3
4014c8:         vpaddq  %ymm3, %ymm2, %ymm2
4014cc:         vmovdqu 0x340(%r9), %ymm3
4014d5:         vpsadbw 0x2340(%r9), %ymm3, %ymm3
4014de:         vpaddq  %ymm3, %ymm2, %ymm2
4014e2:         vmovdqu 0x360(%r9), %ymm3
4014eb:         vpsadbw 0x2360(%r9), %ymm3, %ymm3
4014f4:         vpaddq  %ymm3, %ymm2, %ymm2
4014f8:         vmovdqu 0x380(%r9), %ymm3
401501:         vpsadbw 0x2380(%r9), %ymm3, %ymm3
40150a:         vpaddq  %ymm3, %ymm2, %ymm2
40150e:         vmovdqu 0x3a0(%r9), %ymm3
401517:         vpsadbw 0x23a0(%r9), %ymm3, %ymm3
401520:         vpaddq  %ymm3, %ymm2, %ymm2
401524:         vmovdqu 0x3c0(%r9), %ymm3
40152d:         vpsadbw 0x23c0(%r9), %ymm3, %ymm3
401536:         vpaddq  %ymm3, %ymm2, %ymm2
40153a:         vmovdqu 0x3e0(%r9), %ymm3
401543:         vpsadbw 0x23e0(%r9), %ymm3, %ymm3
40154c:         vpaddq  %ymm3, %ymm2, %ymm2
401550:         vphaddd %ymm2, %ymm1, %ymm1
401555:         vphaddd %ymm1, %ymm0, %ymm0
40155a:         vextracti128    $0x1, %ymm0, %xmm1
401560:         vpaddd  %xmm1, %xmm0, %xmm0
401564:         vmovdqu %xmm0, (%r10)
401569:         addq    $0x400, %r9
401570:         addq    $0x10, %r10
401574:         cmpq    %r8, %r10
401577:         jne     0x4012a8 <.text+0x2a8>

# Four-block AVX-512 loop | Windows x64 | -O3
# Worker SHA-256 95a1301c06fb62bdd8c2a6781d9693258d9608b3e393049ffd6e5054e0756c3b
40159a:         vmovdqu64       (%r9), %zmm16
4015a0:         vpsadbw 0x2000(%r9), %zmm16, %zmm16
4015aa:         vmovdqu64       0x40(%r9), %zmm17
4015b1:         vpsadbw 0x2040(%r9), %zmm17, %zmm17
4015bb:         vmovdqu64       0x80(%r9), %zmm18
4015c2:         vpsadbw 0x2080(%r9), %zmm18, %zmm18
4015cc:         vmovdqu64       0xc0(%r9), %zmm19
4015d3:         vpsadbw 0x20c0(%r9), %zmm19, %zmm19
4015dd:         vpaddd  %zmm17, %zmm16, %zmm16
4015e3:         vpaddd  %zmm19, %zmm18, %zmm18
4015e9:         vpaddd  %zmm18, %zmm16, %zmm16
4015ef:         vmovdqu64       0x100(%r9), %zmm20
4015f6:         vpsadbw 0x2100(%r9), %zmm20, %zmm20
401600:         vmovdqu64       0x140(%r9), %zmm21
401607:         vpsadbw 0x2140(%r9), %zmm21, %zmm21
401611:         vmovdqu64       0x180(%r9), %zmm22
401618:         vpsadbw 0x2180(%r9), %zmm22, %zmm22
401622:         vmovdqu64       0x1c0(%r9), %zmm23
401629:         vpsadbw 0x21c0(%r9), %zmm23, %zmm23
401633:         vpaddd  %zmm21, %zmm20, %zmm20
401639:         vpaddd  %zmm23, %zmm22, %zmm22
40163f:         vpaddd  %zmm22, %zmm20, %zmm20
401645:         vmovdqu64       0x200(%r9), %zmm24
40164c:         vpsadbw 0x2200(%r9), %zmm24, %zmm24
401656:         vmovdqu64       0x240(%r9), %zmm25
40165d:         vpsadbw 0x2240(%r9), %zmm25, %zmm25
401667:         vmovdqu64       0x280(%r9), %zmm26
40166e:         vpsadbw 0x2280(%r9), %zmm26, %zmm26
401678:         vmovdqu64       0x2c0(%r9), %zmm27
40167f:         vpsadbw 0x22c0(%r9), %zmm27, %zmm27
401689:         vpaddd  %zmm25, %zmm24, %zmm24
40168f:         vpaddd  %zmm27, %zmm26, %zmm26
401695:         vpaddd  %zmm26, %zmm24, %zmm24
40169b:         vmovdqu64       0x300(%r9), %zmm28
4016a2:         vpsadbw 0x2300(%r9), %zmm28, %zmm28
4016ac:         vmovdqu64       0x340(%r9), %zmm29
4016b3:         vpsadbw 0x2340(%r9), %zmm29, %zmm29
4016bd:         vmovdqu64       0x380(%r9), %zmm30
4016c4:         vpsadbw 0x2380(%r9), %zmm30, %zmm30
4016ce:         vmovdqu64       0x3c0(%r9), %zmm31
4016d5:         vpsadbw 0x23c0(%r9), %zmm31, %zmm31
4016df:         vpaddd  %zmm29, %zmm28, %zmm28
4016e5:         vpaddd  %zmm31, %zmm30, %zmm30
4016eb:         vpaddd  %zmm30, %zmm28, %zmm28
4016f1:         vshufps $0x88, %zmm20, %zmm16, %zmm16
4016f8:         vshufps $0x88, %zmm28, %zmm24, %zmm24
4016ff:         vshufps $0xdd, %zmm24, %zmm16, %zmm17
401706:         vshufps $0x88, %zmm24, %zmm16, %zmm16
40170d:         vpaddd  %zmm17, %zmm16, %zmm16
401713:         vextracti64x4   $0x1, %zmm16, %ymm17
40171a:         vpaddd  %ymm17, %ymm16, %ymm16
401720:         vextracti32x4   $0x1, %ymm16, %xmm17
401727:         vpaddd  %xmm17, %xmm16, %xmm16
40172d:         vmovdqu64       %xmm16, (%r10)
401733:         addq    $0x400, %r9
40173a:         addq    $0x10, %r10
40173e:         cmpq    %r8, %r10
401741:         jne     0x40159a <.text+0x59a>

# GCC 16.2.0 heapsort child selection | Windows x64 | -O3
# Worker SHA-256 c3ecd700b93621a621f50b5ae6144df2f2d4540ff79faaebd1ac54e939dfa1b0
1400018b0:      movl    %eax, %ebx
1400018b2:      leaq    (%r8,%rbx,4), %rbx
1400018b6:      movl    (%rbx), %esi
1400018b8:      cmpl    %esi, %r9d
1400018bb:      jae     0x1400018ed <heapsort+0x12d>
1400018bd:      movl    %esi, %r9d
1400018c0:      movq    %rbx, %r10
1400018c3:      leaq    (%r8,%rdx,4), %rdx
1400018c7:      cmpl    %r9d, %edi
1400018ca:      jae     0x1400018f8 <heapsort+0x138>
1400018cc:      leal    0x1(%rax,%rax), %ecx
1400018d0:      movl    %r9d, (%rdx)
1400018d3:      cmpl    %r11d, %ecx
1400018d6:      jae     0x140001920 <heapsort+0x160>
1400018d8:      movl    %eax, %edx
1400018da:      movl    %ecx, %r9d
1400018dd:      leal    0x2(%rdx,%rdx), %eax
1400018e1:      leaq    (%r8,%r9,4), %r10
1400018e5:      movl    (%r10), %r9d
1400018e8:      cmpl    %r11d, %eax
1400018eb:      jb      0x1400018b0 <heapsort+0xf0>
1400018ed:      movl    %ecx, %eax
1400018ef:      leaq    (%r8,%rdx,4), %rdx

# Clang 23.1.8 SAD inner loop | Windows x64 | -O3
# Worker SHA-256 09500de9faad4d495b0a575f4f24ac6742594518dd45e2d7b0eb800797dbbd87
140001550:      movd    -0x2004(%rcx,%r10), %xmm2
14000155a:      movd    -0x4(%rcx,%r10), %xmm3
140001561:      psadbw  %xmm2, %xmm3
140001565:      paddd   %xmm3, %xmm1
140001569:      movd    -0x2000(%rcx,%r10), %xmm2
140001573:      movd    (%rcx,%r10), %xmm3
140001579:      psadbw  %xmm2, %xmm3
14000157d:      paddd   %xmm3, %xmm0
140001581:      addq    $0x8, %r10
140001585:      cmpq    $0x100, %r10            # imm = 0x100
14000158c:      jne     0x140001550 <sad+0x30>

# GCC 16.2.0 SAD block | Windows x64 | -O3
# Worker SHA-256 4bc9576363485169c90d69bb96f5977091ad8a1bacdb0aaed655959575bd1620
1400014e0:      movdqu  0x2000(%rax), %xmm5
1400014e8:      movdqu  (%rax), %xmm3
1400014ec:      addq    $0x100, %rax            # imm = 0x100
1400014f2:      addq    $0x4, %rdx
1400014f6:      movdqu  -0xf0(%rax), %xmm1
1400014fe:      movdqu  -0xe0(%rax), %xmm2
140001506:      psadbw  %xmm5, %xmm3
14000150a:      movdqu  0x1f10(%rax), %xmm5
140001512:      movdqu  -0xd0(%rax), %xmm4
14000151a:      movdqu  -0xc0(%rax), %xmm0
140001522:      psadbw  %xmm5, %xmm1
140001526:      movdqu  0x1f20(%rax), %xmm5
14000152e:      psadbw  %xmm5, %xmm2
140001532:      movdqu  0x1f30(%rax), %xmm5
14000153a:      psadbw  %xmm5, %xmm4
14000153e:      movdqu  0x1f40(%rax), %xmm5
140001546:      psadbw  %xmm5, %xmm0
14000154a:      movdqu  0x1f50(%rax), %xmm5
140001552:      paddd   %xmm3, %xmm0
140001556:      movdqu  -0xb0(%rax), %xmm3
14000155e:      psadbw  %xmm5, %xmm3
140001562:      movdqu  0x1f60(%rax), %xmm5
14000156a:      paddd   %xmm1, %xmm3
14000156e:      movdqu  -0xa0(%rax), %xmm1
140001576:      psadbw  %xmm5, %xmm1
14000157a:      movdqu  0x1f70(%rax), %xmm5
140001582:      paddd   %xmm2, %xmm1
140001586:      movdqu  -0x90(%rax), %xmm2
14000158e:      psadbw  %xmm5, %xmm2
140001592:      movdqu  0x1f80(%rax), %xmm5
14000159a:      paddd   %xmm4, %xmm2
14000159e:      movdqu  -0x80(%rax), %xmm4
1400015a3:      psadbw  %xmm5, %xmm4
1400015a7:      movdqu  0x1f90(%rax), %xmm5
1400015af:      paddd   %xmm4, %xmm0
1400015b3:      movdqu  -0x70(%rax), %xmm4
1400015b8:      psadbw  %xmm5, %xmm4
1400015bc:      movdqu  0x1fa0(%rax), %xmm5
1400015c4:      paddd   %xmm4, %xmm3
1400015c8:      movdqu  -0x60(%rax), %xmm4
1400015cd:      psadbw  %xmm5, %xmm4
1400015d1:      movdqu  0x1fb0(%rax), %xmm5
1400015d9:      paddd   %xmm4, %xmm1
1400015dd:      movdqu  -0x50(%rax), %xmm4
1400015e2:      psadbw  %xmm5, %xmm4
1400015e6:      movdqu  0x1fc0(%rax), %xmm5
1400015ee:      paddd   %xmm4, %xmm2
1400015f2:      movdqu  -0x40(%rax), %xmm4
1400015f7:      psadbw  %xmm5, %xmm4
1400015fb:      movdqu  0x1fd0(%rax), %xmm5
140001603:      paddd   %xmm4, %xmm0
140001607:      movdqu  -0x30(%rax), %xmm4
14000160c:      psadbw  %xmm5, %xmm4
140001610:      movdqu  0x1fe0(%rax), %xmm5
140001618:      paddd   %xmm4, %xmm3
14000161c:      paddd   %xmm3, %xmm0
140001620:      movdqu  -0x20(%rax), %xmm3
140001625:      psadbw  %xmm5, %xmm3
140001629:      movdqu  0x1ff0(%rax), %xmm5
140001631:      paddd   %xmm3, %xmm1
140001635:      movdqu  -0x10(%rax), %xmm3
14000163a:      psadbw  %xmm5, %xmm3
14000163e:      paddd   %xmm3, %xmm2
140001642:      paddd   %xmm2, %xmm1
140001646:      paddd   %xmm1, %xmm0
14000164a:      movdqa  %xmm0, %xmm1
14000164e:      psrldq  $0x8, %xmm1             # xmm1 = xmm1[8,9,10,11,12,13,14,15],zero,zero,zero,zero,zero,zero,zero,zero
140001653:      paddd   %xmm1, %xmm0
140001657:      movdqa  %xmm0, %xmm1
14000165b:      psrldq  $0x4, %xmm1             # xmm1 = xmm1[4,5,6,7,8,9,10,11,12,13,14,15],zero,zero,zero,zero
140001660:      paddd   %xmm1, %xmm0
140001664:      movd    %xmm0, -0x4(%rdx)
140001669:      cmpq    %rcx, %rax
14000166c:      jne     0x1400014e0 <sad+0x20>

# FTLC 0.6.2 SAD block | Windows x64 | -O3
# Worker SHA-256 fb5ffc55024ed81524a2683ca1d2f4230f40f75f862e1eda814ea9f7bf58785c
4011bd:         movq    %rdi, %r8
4011c0:         shll    $0x8, %r8d
4011c4:         vpxor   %ymm0, %ymm0, %ymm0
4011c8:         vmovdqu 0x476200(,%r8), %ymm1
4011d2:         vmovdqu 0x478200(,%r8), %ymm2
4011dc:         vpsadbw %ymm2, %ymm1, %ymm1
4011e0:         vpaddq  %ymm1, %ymm0, %ymm0
4011e4:         vmovdqu 0x476220(,%r8), %ymm1
4011ee:         vmovdqu 0x478220(,%r8), %ymm2
4011f8:         vpsadbw %ymm2, %ymm1, %ymm1
4011fc:         vpaddq  %ymm1, %ymm0, %ymm0
401200:         vmovdqu 0x476240(,%r8), %ymm1
40120a:         vmovdqu 0x478240(,%r8), %ymm2
401214:         vpsadbw %ymm2, %ymm1, %ymm1
401218:         vpaddq  %ymm1, %ymm0, %ymm0
40121c:         vmovdqu 0x476260(,%r8), %ymm1
401226:         vmovdqu 0x478260(,%r8), %ymm2
401230:         vpsadbw %ymm2, %ymm1, %ymm1
401234:         vpaddq  %ymm1, %ymm0, %ymm0
401238:         vmovdqu 0x476280(,%r8), %ymm1
401242:         vmovdqu 0x478280(,%r8), %ymm2
40124c:         vpsadbw %ymm2, %ymm1, %ymm1
401250:         vpaddq  %ymm1, %ymm0, %ymm0
401254:         vmovdqu 0x4762a0(,%r8), %ymm1
40125e:         vmovdqu 0x4782a0(,%r8), %ymm2
401268:         vpsadbw %ymm2, %ymm1, %ymm1
40126c:         vpaddq  %ymm1, %ymm0, %ymm0
401270:         vmovdqu 0x4762c0(,%r8), %ymm1
40127a:         vmovdqu 0x4782c0(,%r8), %ymm2
401284:         vpsadbw %ymm2, %ymm1, %ymm1
401288:         vpaddq  %ymm1, %ymm0, %ymm0
40128c:         vmovdqu 0x4762e0(,%r8), %ymm1
401296:         vmovdqu 0x4782e0(,%r8), %ymm2
4012a0:         vpsadbw %ymm2, %ymm1, %ymm1
4012a4:         vpaddq  %ymm1, %ymm0, %ymm0
4012a8:         vmovdqa %xmm0, %xmm1
4012ac:         vextracti128    $0x1, %ymm0, %xmm0
4012b2:         vpaddq  %xmm0, %xmm1, %xmm0
4012b6:         vpshufd $0x4e, %xmm0, %xmm1     # xmm1 = xmm0[2,3,0,1]
4012bb:         vpaddq  %xmm1, %xmm0, %xmm0
4012bf:         vmovq   %xmm0, %r8
4012c4:         movl    %r8d, 0x47a200(,%rdi,4)
4012cc:         addl    $0x1, %edi
4012cf:         cmpl    %esi, %edi
4012d1:         jb      0x4011bd <.text+0x1bd>
