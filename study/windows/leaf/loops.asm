# Previous bounded descent | Windows x64 | -O3
# Worker SHA-256 95e0cb7c12422c8c0070afb9f35d16a74223d425e8799f9d78a3c6ba9b2c2609
40a960:         cmpl    $0x900, %edi            # imm = 0x900
40a966:         jbe     0x40a9b9 <.text+0x99b9>
# ...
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

# Bounded descent with single leaf | Windows x64 | -O3
# Worker SHA-256 c369a7e76f2093525414cdc405155e8174daa02225ef1fafbf0d21a83b38ffd4
40a960:         cmpl    $0x900, %edi            # imm = 0x900
40a966:         ja      0x40a9ca <.text+0x99ca>
40a968:         leal    -0x1(%rdi), %eax
40a96b:         cmpl    %eax, %ecx
40a96d:         jb      0x40a983 <.text+0x9983>
40a96f:         jmp     0x40a9b6 <.text+0x99b6>
# ...
40a980:         movq    %r11, %r9
40a983:         leal    0x1(%rcx), %r11d
40a987:         movl    (%rdx,%rcx,4), %ebx
40a98a:         movl    0x4(%rdx,%rcx,4), %r12d
40a98f:         cmpl    %r12d, %ebx
40a992:         jb      0x40a99a <.text+0x999a>
40a994:         movq    %rcx, %r11
40a997:         movq    %rbx, %r12
40a99a:         cmpl    %r10d, %r12d
40a99d:         jbe     0x40aa10 <.text+0x9a10>
40a99f:         movl    %r12d, (%rdx,%r9,4)
40a9a3:         leal    0x1(%r11,%r11), %ecx
40a9a8:         cmpl    %eax, %ecx
40a9aa:         jb      0x40a980 <.text+0x9980>
40a9ac:         je      0x40a9b3 <.text+0x99b3>
40a9ae:         movq    %r11, %r9
40a9b1:         jmp     0x40aa10 <.text+0x9a10>
40a9b3:         movq    %r11, %r9
40a9b6:         movl    (%rdx,%rcx,4), %eax
40a9b9:         cmpl    %r10d, %eax
40a9bc:         jbe     0x40aa10 <.text+0x9a10>
40a9be:         movl    %eax, (%rdx,%r9,4)
40a9c2:         movq    %rcx, %r9
40a9c5:         jmp     0x40aa10 <.text+0x9a10>

# Previous SAD guard and quartet | Windows x64 | -O3
# Worker SHA-256 95a1301c06fb62bdd8c2a6781d9693258d9608b3e393049ffd6e5054e0756c3b
40126a:         cmpl    $0x20, %esi
40126d:         ja      0x401843 <.text+0x843>
401273:         testl   %esi, %esi
401275:         jbe     0x401845 <.text+0x845>
40127b:         movq    %rsi, %rdi
40127e:         andl    $-0x4, %edi
401281:         movl    %edi, %r8d
401284:         leaq    0x47c200(,%r8,4), %r8
40128c:         je      0x401293 <.text+0x293>
40128e:         cmpl    $0x20, %edi
401291:         jbe     0x40129a <.text+0x29a>
401293:         xorl    %edi, %edi
401295:         jmp     0x40174f <.text+0x74f>
40129a:         testb   $0x1, 0x82fab(%rip)     # 0x48424c
4012a1:         je      0x4012b4 <.text+0x2b4>
4012a3:         movl    $0x478200, %r9d         # imm = 0x478200
4012a9:         movl    $0x47c200, %r10d        # imm = 0x47C200
4012af:         jmp     0x40159a <.text+0x59a>
# ...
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
4016f1:         vshufps $0x88, %zmm20, %zmm16, %zmm16 # zmm16 = zmm16[0,2],zmm20[0,2],zmm16[4,6],zmm20[4,6],zmm16[8,10],zmm20[8,10],zmm16[12,14],zmm20[12,14]
4016f8:         vshufps $0x88, %zmm28, %zmm24, %zmm24 # zmm24 = zmm24[0,2],zmm28[0,2],zmm24[4,6],zmm28[4,6],zmm24[8,10],zmm28[8,10],zmm24[12,14],zmm28[12,14]
4016ff:         vshufps $0xdd, %zmm24, %zmm16, %zmm17 # zmm17 = zmm16[1,3],zmm24[1,3],zmm16[5,7],zmm24[5,7],zmm16[9,11],zmm24[9,11],zmm16[13,15],zmm24[13,15]
401706:         vshufps $0x88, %zmm24, %zmm16, %zmm16 # zmm16 = zmm16[0,2],zmm24[0,2],zmm16[4,6],zmm24[4,6],zmm16[8,10],zmm24[8,10],zmm16[12,14],zmm24[12,14]
40170d:         vpaddd  %zmm17, %zmm16, %zmm16
401713:         vextracti64x4   $0x1, %zmm16, %ymm17
40171a:         vpaddd  %ymm17, %ymm16, %ymm16
401720:         vextracti32x4   $0x1, %ymm16, %xmm17
401727:         vpaddd  %xmm17, %xmm16, %xmm16
40172d:         vmovdqu64       %xmm16, (%r10)
401733:         addq    $0x400, %r9             # imm = 0x400
40173a:         addq    $0x10, %r10
40173e:         cmpq    %r8, %r10
401741:         jne     0x40159a <.text+0x59a>

# SAD guard and shifted quartet | Windows x64 | -O3
# Worker SHA-256 de79dcf6627d4042d462fe9954a75e141d381c3af98c7ba0448fe4a3fbd62dfa
40126a:         cmpl    $0x20, %esi
40126d:         ja      0x40180e <.text+0x80e>
401273:         testl   %esi, %esi
401275:         jbe     0x401810 <.text+0x810>
40127b:         movq    %rsi, %rdi
40127e:         andl    $-0x4, %edi
401281:         movl    %edi, %r8d
401284:         leaq    0x47c200(,%r8,4), %r8
40128c:         jne     0x401295 <.text+0x295>
40128e:         xorl    %edi, %edi
401290:         jmp     0x40171a <.text+0x71a>
401295:         movl    $0x47a200, %r9d         # imm = 0x47A200
40129b:         testb   $0x1, 0x82faa(%rip)     # 0x48424c
4012a2:         je      0x4012af <.text+0x2af>
4012a4:         movl    $0x47c200, %r10d        # imm = 0x47C200
4012aa:         jmp     0x401595 <.text+0x595>
4012af:         movl    $0x478200, %r9d         # imm = 0x478200
4012b5:         movl    $0x47c200, %r10d        # imm = 0x47C200
# ...
401595:         vmovdqu64       -0x2000(%r9), %zmm16
40159c:         vpsadbw (%r9), %zmm16, %zmm16
4015a2:         vmovdqu64       -0x1fc0(%r9), %zmm17
4015a9:         vpsadbw 0x40(%r9), %zmm17, %zmm17
4015b0:         vmovdqu64       -0x1f80(%r9), %zmm18
4015b7:         vpsadbw 0x80(%r9), %zmm18, %zmm18
4015be:         vmovdqu64       -0x1f40(%r9), %zmm19
4015c5:         vpsadbw 0xc0(%r9), %zmm19, %zmm19
4015cc:         vpaddd  %zmm17, %zmm16, %zmm16
4015d2:         vpaddd  %zmm19, %zmm18, %zmm18
4015d8:         vpaddd  %zmm18, %zmm16, %zmm16
4015de:         vmovdqu64       -0x1f00(%r9), %zmm20
4015e5:         vpsadbw 0x100(%r9), %zmm20, %zmm20
4015ec:         vmovdqu64       -0x1ec0(%r9), %zmm21
4015f3:         vpsadbw 0x140(%r9), %zmm21, %zmm21
4015fa:         vmovdqu64       -0x1e80(%r9), %zmm22
401601:         vpsadbw 0x180(%r9), %zmm22, %zmm22
401608:         vmovdqu64       -0x1e40(%r9), %zmm23
40160f:         vpsadbw 0x1c0(%r9), %zmm23, %zmm23
401616:         vpaddd  %zmm21, %zmm20, %zmm20
40161c:         vpaddd  %zmm23, %zmm22, %zmm22
401622:         vpaddd  %zmm22, %zmm20, %zmm20
401628:         vshufps $0x88, %zmm20, %zmm16, %zmm16 # zmm16 = zmm16[0,2],zmm20[0,2],zmm16[4,6],zmm20[4,6],zmm16[8,10],zmm20[8,10],zmm16[12,14],zmm20[12,14]
40162f:         vmovdqu64       -0x1e00(%r9), %zmm24
401636:         vpsadbw 0x200(%r9), %zmm24, %zmm24
40163d:         vmovdqu64       -0x1dc0(%r9), %zmm25
401644:         vpsadbw 0x240(%r9), %zmm25, %zmm25
40164b:         vmovdqu64       -0x1d80(%r9), %zmm26
401652:         vpsadbw 0x280(%r9), %zmm26, %zmm26
401659:         vmovdqu64       -0x1d40(%r9), %zmm27
401660:         vpsadbw 0x2c0(%r9), %zmm27, %zmm27
401667:         vpaddd  %zmm25, %zmm24, %zmm24
40166d:         vpaddd  %zmm27, %zmm26, %zmm26
401673:         vpaddd  %zmm26, %zmm24, %zmm24
401679:         vmovdqu64       -0x1d00(%r9), %zmm28
401680:         vpsadbw 0x300(%r9), %zmm28, %zmm28
401687:         vmovdqu64       -0x1cc0(%r9), %zmm29
40168e:         vpsadbw 0x340(%r9), %zmm29, %zmm29
401695:         vmovdqu64       -0x1c80(%r9), %zmm30
40169c:         vpsadbw 0x380(%r9), %zmm30, %zmm30
4016a3:         vmovdqu64       -0x1c40(%r9), %zmm31
4016aa:         vpsadbw 0x3c0(%r9), %zmm31, %zmm31
4016b1:         vpaddd  %zmm29, %zmm28, %zmm28
4016b7:         vpaddd  %zmm31, %zmm30, %zmm30
4016bd:         vpaddd  %zmm30, %zmm28, %zmm28
4016c3:         vshufps $0x88, %zmm28, %zmm24, %zmm24 # zmm24 = zmm24[0,2],zmm28[0,2],zmm24[4,6],zmm28[4,6],zmm24[8,10],zmm28[8,10],zmm24[12,14],zmm28[12,14]
4016ca:         vshufps $0xdd, %zmm24, %zmm16, %zmm17 # zmm17 = zmm16[1,3],zmm24[1,3],zmm16[5,7],zmm24[5,7],zmm16[9,11],zmm24[9,11],zmm16[13,15],zmm24[13,15]
4016d1:         vshufps $0x88, %zmm24, %zmm16, %zmm16 # zmm16 = zmm16[0,2],zmm24[0,2],zmm16[4,6],zmm24[4,6],zmm16[8,10],zmm24[8,10],zmm16[12,14],zmm24[12,14]
4016d8:         vpaddd  %zmm17, %zmm16, %zmm16
4016de:         vextracti64x4   $0x1, %zmm16, %ymm17
4016e5:         vpaddd  %ymm17, %ymm16, %ymm16
4016eb:         vextracti32x4   $0x1, %ymm16, %xmm17
4016f2:         vpaddd  %xmm17, %xmm16, %xmm16
4016f8:         vmovdqu64       %xmm16, (%r10)
4016fe:         addq    $0x400, %r9             # imm = 0x400
401705:         addq    $0x10, %r10
401709:         cmpq    %r8, %r10
40170c:         jne     0x401595 <.text+0x595>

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
# Worker SHA-256 0d34afac00980c921493a5128290664d793d815e6e37e89d30f381a299b9a782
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
