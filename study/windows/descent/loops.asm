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
