# CPU check at PE entry | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
401000:  pushq         %rbx
401001:  movl          $0x7, %eax
401006:  movl          $0x0, %ecx
40100b:  cpuid
40100d:  cmpl          $0x1, %eax
401010:  jb            0x4010b6 <.text+0xb6>
401016:  movl          $0x7, %eax
40101b:  movl          $0x1, %ecx
401020:  cpuid
401022:  andl          $0x10, %eax
401025:  movl          %eax, %r8d
401028:  je            0x4010ac <.text+0xac>
40102e:  movl          $0x7, %eax
401033:  movl          $0x0, %ecx
401038:  cpuid
40103a:  andl          $0xc0010000, %ebx
401040:  cmpl          $0xc0010000, %ebx
401046:  jne           0x4010ac <.text+0xac>
40104c:  testl         $0x800, %ecx
401052:  je            0x4010ac <.text+0xac>
401058:  movl          %ecx, %r9d
40105b:  movl          $0x1, %eax
401060:  cpuid
401062:  movl          %ecx, %r10d
401065:  testl         $0x8000000, %ecx
40106b:  je            0x4010ac <.text+0xac>
401071:  movl          $0x0, %ecx
401076:  xgetbv
401079:  andl          $0xe6, %eax
40107e:  cmpl          $0xe6, %eax
401083:  jne           0x4010ac <.text+0xac>
401089:  orl           $0x1, %r8d
40108d:  andl          $0x42, %r9d
401091:  cmpl          $0x42, %r9d
401095:  jne           0x4010ac <.text+0xac>
40109b:  testl         $0x800000, %r10d
4010a2:  je            0x4010ac <.text+0xac>
4010a8:  orl           $0x2, %r8d
4010ac:  movl          %r8d, %eax
4010af:  movl          %eax, 0x48224c
4010b6:  popq          %rbx

# Q8 dispatch and AVX2 fallback | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
40126f:  movl          $0x7f7f7f7f, %r11d
401275:  vmovq         %r11, %xmm0
40127a:  vpbroadcastd  %xmm0, %ymm0
40127f:  movq          $-0x7f7f7f80, %r11
401286:  vmovq         %r11, %xmm1
40128b:  vpbroadcastd  %xmm1, %ymm1
401290:  movl          $0x10001, %r11d
401296:  vmovq         %r11, %xmm2
40129b:  vpbroadcastd  %xmm2, %ymm2
4012a0:  vpcmpeqd      %ymm3, %ymm3, %ymm3
4012a4:  testl         %edi, %edi
4012a6:  je            0x4012b0 <.text+0x2b0>
4012a8:  cmpl          $0x100, %edi
4012ae:  jbe           0x4012b7 <.text+0x2b7>
4012b0:  xorl          %edi, %edi
4012b2:  jmp           0x4015a2 <.text+0x5a2>
4012b7:  movl          0x80f8e(%rip), %r9d
4012be:  testl         %r9d, %r9d
4012c1:  jne           0x4013bd <.text+0x3bd>
4012c7:  movl          $0x476200, %r9d
4012cd:  movl          $0x47a200, %r10d
4012d3:  vmovdqu       (%r9), %ymm3
4012d8:  vmovdqu       0x2000(%r9), %ymm4
4012e1:  vpand         %ymm3, %ymm0, %ymm5
4012e5:  vpmaddubsw    %ymm4, %ymm5, %ymm5
4012ea:  vpmaddwd      %ymm2, %ymm5, %ymm5
4012ee:  vpand         %ymm1, %ymm3, %ymm3
4012f2:  vpmaddubsw    %ymm4, %ymm3, %ymm3
4012f7:  vpmaddwd      %ymm2, %ymm3, %ymm3
4012fb:  vpsubd        %ymm3, %ymm5, %ymm5
4012ff:  vmovdqu       0x20(%r9), %ymm3
401305:  vmovdqu       0x2020(%r9), %ymm4
40130e:  vpand         %ymm3, %ymm0, %ymm6
401312:  vpmaddubsw    %ymm4, %ymm6, %ymm6
401317:  vpmaddwd      %ymm2, %ymm6, %ymm6
40131b:  vpand         %ymm1, %ymm3, %ymm3
40131f:  vpmaddubsw    %ymm4, %ymm3, %ymm3
401324:  vpmaddwd      %ymm2, %ymm3, %ymm3
401328:  vpsubd        %ymm3, %ymm6, %ymm6
40132c:  vphaddd       %ymm6, %ymm5, %ymm3
401331:  vmovdqu       0x40(%r9), %ymm4
401337:  vmovdqu       0x2040(%r9), %ymm5
401340:  vpand         %ymm4, %ymm0, %ymm6
401344:  vpmaddubsw    %ymm5, %ymm6, %ymm6
401349:  vpmaddwd      %ymm2, %ymm6, %ymm6
40134d:  vpand         %ymm1, %ymm4, %ymm4
401351:  vpmaddubsw    %ymm5, %ymm4, %ymm4
401356:  vpmaddwd      %ymm2, %ymm4, %ymm4
40135a:  vpsubd        %ymm4, %ymm6, %ymm6
40135e:  vmovdqu       0x60(%r9), %ymm4
401364:  vmovdqu       0x2060(%r9), %ymm5
40136d:  vpand         %ymm4, %ymm0, %ymm7
401371:  vpmaddubsw    %ymm5, %ymm7, %ymm7
401376:  vpmaddwd      %ymm2, %ymm7, %ymm7
40137a:  vpand         %ymm1, %ymm4, %ymm4
40137e:  vpmaddubsw    %ymm5, %ymm4, %ymm4
401383:  vpmaddwd      %ymm2, %ymm4, %ymm4
401387:  vpsubd        %ymm4, %ymm7, %ymm7
40138b:  vphaddd       %ymm7, %ymm6, %ymm4
401390:  vphaddd       %ymm4, %ymm3, %ymm3
401395:  vextracti128  $0x1, %ymm3, %xmm4
40139b:  vpaddd        %xmm4, %xmm3, %xmm3
40139f:  vmovdqu       %xmm3, (%r10)
4013a4:  addq          $0x80, %r9
4013ab:  addq          $0x10, %r10
4013af:  cmpq          %r8, %r10
4013b2:  jne           0x4012d3 <.text+0x2d3>
4013b8:  jmp           0x40159e <.text+0x59e>

# Q8 width selection and AVX-VNNI loop | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
4013bd:  andl          $0x1, %r9d
4013c1:  movq          %rdi, %r10
4013c4:  andl          $0x4, %r10d
4013c8:  cmpl          %r10d, %r9d
4013cb:  ja            0x401487 <.text+0x487>
4013d1:  movl          $0x476200, %r9d
4013d7:  movl          $0x47a200, %r10d
4013dd:  vmovdqu       0x2000(%r9), %ymm0
4013e6:  vpxor         (%r9), %ymm1, %ymm2
4013eb:  vpmaddubsw    %ymm0, %ymm1, %ymm4
4013f0:  vpmaddwd      %ymm3, %ymm4, %ymm4
4013f4:  vpdpbusd      %ymm0, %ymm2, %ymm4
4013f9:  vmovdqu       0x2020(%r9), %ymm0
401402:  vpxor         0x20(%r9), %ymm1, %ymm2
401408:  vpmaddubsw    %ymm0, %ymm1, %ymm5
40140d:  vpmaddwd      %ymm3, %ymm5, %ymm5
401411:  vpdpbusd      %ymm0, %ymm2, %ymm5
401416:  vphaddd       %ymm5, %ymm4, %ymm0
40141b:  vmovdqu       0x2040(%r9), %ymm2
401424:  vpxor         0x40(%r9), %ymm1, %ymm4
40142a:  vpmaddubsw    %ymm2, %ymm1, %ymm5
40142f:  vpmaddwd      %ymm3, %ymm5, %ymm5
401433:  vpdpbusd      %ymm2, %ymm4, %ymm5
401438:  vmovdqu       0x2060(%r9), %ymm2
401441:  vpxor         0x60(%r9), %ymm1, %ymm4
401447:  vpmaddubsw    %ymm2, %ymm1, %ymm6
40144c:  vpmaddwd      %ymm3, %ymm6, %ymm6
401450:  vpdpbusd      %ymm2, %ymm4, %ymm6
401455:  vphaddd       %ymm6, %ymm5, %ymm2
40145a:  vphaddd       %ymm2, %ymm0, %ymm0
40145f:  vextracti128  $0x1, %ymm0, %xmm2
401465:  vpaddd        %xmm2, %xmm0, %xmm0
401469:  vmovdqu       %xmm0, (%r10)
40146e:  addq          $0x80, %r9
401475:  addq          $0x10, %r10
401479:  cmpq          %r8, %r10
40147c:  jne           0x4013dd <.text+0x3dd>
401482:  jmp           0x40159e <.text+0x59e>

# Q8 paired AVX-512 VNNI loop | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
401487:  vpbroadcastd  %xmm1, %zmm16
40148d:  vpternlogd    $0xff, %zmm17, %zmm17, %zmm17
401494:  vmovdqu64     0xcee2(%rip), %zmm31
40149e:  movl          $0x476200, %r9d
4014a4:  movl          $0x47a200, %r10d
4014aa:  vmovdqu64     0x2000(%r9), %zmm26
4014b4:  vpxord        (%r9), %zmm16, %zmm22
4014ba:  vpmaddubsw    %zmm26, %zmm16, %zmm18
4014c0:  vpmaddwd      %zmm17, %zmm18, %zmm18
4014c6:  vpdpbusd      %zmm26, %zmm22, %zmm18
4014cc:  vmovdqu64     0x2040(%r9), %zmm27
4014d6:  vpxord        0x40(%r9), %zmm16, %zmm23
4014dd:  vpmaddubsw    %zmm27, %zmm16, %zmm19
4014e3:  vpmaddwd      %zmm17, %zmm19, %zmm19
4014e9:  vpdpbusd      %zmm27, %zmm23, %zmm19
4014ef:  vmovdqu64     0x2080(%r9), %zmm28
4014f9:  vpxord        0x80(%r9), %zmm16, %zmm24
401500:  vpmaddubsw    %zmm28, %zmm16, %zmm20
401506:  vpmaddwd      %zmm17, %zmm20, %zmm20
40150c:  vpdpbusd      %zmm28, %zmm24, %zmm20
401512:  vmovdqu64     0x20c0(%r9), %zmm29
40151c:  vpxord        0xc0(%r9), %zmm16, %zmm25
401523:  vpmaddubsw    %zmm29, %zmm16, %zmm21
401529:  vpmaddwd      %zmm17, %zmm21, %zmm21
40152f:  vpdpbusd      %zmm29, %zmm25, %zmm21
401535:  vshufps       $0x88, %zmm19, %zmm18, %zmm22
40153c:  vshufps       $0xdd, %zmm19, %zmm18, %zmm23
401543:  vpaddd        %zmm23, %zmm22, %zmm18
401549:  vshufps       $0x88, %zmm21, %zmm20, %zmm22
401550:  vshufps       $0xdd, %zmm21, %zmm20, %zmm23
401557:  vpaddd        %zmm23, %zmm22, %zmm20
40155d:  vshufps       $0x88, %zmm20, %zmm18, %zmm22
401564:  vshufps       $0xdd, %zmm20, %zmm18, %zmm23
40156b:  vpaddd        %zmm23, %zmm22, %zmm18
401571:  vpermd        %zmm18, %zmm31, %zmm18
401577:  vextracti64x4 $0x1, %zmm18, %ymm19
40157e:  vpaddd        %ymm19, %ymm18, %ymm18
401584:  vmovdqu64     %ymm18, (%r10)
40158a:  addq          $0x100, %r9
401591:  addq          $0x20, %r10
401595:  cmpq          %r8, %r10
401598:  jne           0x4014aa <.text+0x4aa>

# Q8 | ftlc | kernels.cpp
# SHA-256 81c187fab9bc5503a4ff4d8e8c7106f9671c2261be7d619ea0d03fdb5f81c575
40118a:  cmpl          $0x100, %esi
401190:  ja            0x40121c <.text+0x21c>
401196:  testl         %esi, %esi
401198:  jbe           0x40121e <.text+0x21e>
40119e:  xorl          %edi, %edi
4011a0:  movq          %rdi, %r8
4011a3:  shll          $0x5, %r8d
4011a7:  vpxor         %ymm0, %ymm0, %ymm0
4011ab:  vmovdqu       0x476200(,%r8), %ymm1
4011b5:  vpcmpgtb      %ymm1, %ymm0, %ymm2
4011b9:  vpunpcklbw    %ymm2, %ymm1, %ymm3
4011bd:  vpunpckhbw    %ymm2, %ymm1, %ymm1
4011c1:  vmovdqu       0x478200(,%r8), %ymm2
4011cb:  vpcmpgtb      %ymm2, %ymm0, %ymm4
4011cf:  vpunpcklbw    %ymm4, %ymm2, %ymm5
4011d3:  vpunpckhbw    %ymm4, %ymm2, %ymm2
4011d7:  vpmaddwd      %ymm5, %ymm3, %ymm3
4011db:  vpmaddwd      %ymm2, %ymm1, %ymm1
4011df:  vpaddd        %ymm1, %ymm3, %ymm3
4011e3:  vpaddd        %ymm3, %ymm0, %ymm0
4011e7:  vextracti128  $0x1, %ymm0, %xmm1
4011ed:  vpaddd        %xmm1, %xmm0, %xmm0
4011f1:  vpshufd       $0x4e, %xmm0, %xmm1
4011f6:  vpaddd        %xmm1, %xmm0, %xmm0
4011fa:  vpshufd       $0xb1, %xmm0, %xmm1
4011ff:  vpaddd        %xmm1, %xmm0, %xmm0
401203:  vmovd         %xmm0, %r8d
401208:  movl          %edi, %r9d
40120b:  movl          %r8d, 0x47a200(,%r9,4)
401213:  addl          $0x1, %edi
401216:  cmpl          %esi, %edi
401218:  jb            0x4011a0 <.text+0x1a0>
40121a:  jmp           0x40121e <.text+0x21e>
40121c:  xorl          %esi, %esi

# Q8 | clang | kernels.cpp
# SHA-256 a6f7b8d7f6e5ad9c3d91e8f2d77e65e01c288994241dd30a07b5dab5a4d5083e
0000000140001520  <_ZL2q8PKhjPj>:
140001520:  subq          $0x18, %rsp
140001524:  movdqa        %xmm6, (%rsp)
140001529:  leal          -0x101(%rdx), %r9d
140001530:  xorl          %eax, %eax
140001532:  cmpl          $0xffffff00, %r9d
140001539:  jb            0x1400015fc <_ZL2q8PKhjPj+0xdc>
14000153f:  movl          %edx, %eax
140001541:  shlq          $0x2, %rax
140001545:  xorl          %r9d, %r9d
140001548:  nopl          (%rax,%rax)
140001550:  movdqu        (%rcx,%r9,8), %xmm0
140001556:  movdqu        0x10(%rcx,%r9,8), %xmm1
14000155d:  movdqu        0x2000(%rcx,%r9,8), %xmm2
140001567:  movdqu        0x2010(%rcx,%r9,8), %xmm3
140001571:  punpcklbw     %xmm1, %xmm4
140001575:  psraw         $0x8, %xmm4
14000157a:  punpcklbw     %xmm3, %xmm5
14000157e:  psraw         $0x8, %xmm5
140001583:  pmaddwd       %xmm4, %xmm5
140001587:  punpcklbw     %xmm0, %xmm4
14000158b:  psraw         $0x8, %xmm4
140001590:  punpcklbw     %xmm2, %xmm6
140001594:  psraw         $0x8, %xmm6
140001599:  pmaddwd       %xmm4, %xmm6
14000159d:  paddd         %xmm5, %xmm6
1400015a1:  punpckhbw     %xmm1, %xmm1
1400015a5:  psraw         $0x8, %xmm1
1400015aa:  punpckhbw     %xmm3, %xmm3
1400015ae:  psraw         $0x8, %xmm3
1400015b3:  pmaddwd       %xmm1, %xmm3
1400015b7:  punpckhbw     %xmm0, %xmm0
1400015bb:  psraw         $0x8, %xmm0
1400015c0:  punpckhbw     %xmm2, %xmm1
1400015c4:  psraw         $0x8, %xmm1
1400015c9:  pmaddwd       %xmm0, %xmm1
1400015cd:  paddd         %xmm3, %xmm1
1400015d1:  paddd         %xmm6, %xmm1
1400015d5:  pshufd        $0xee, %xmm1, %xmm0
1400015da:  paddd         %xmm1, %xmm0
1400015de:  pshufd        $0x55, %xmm0, %xmm1
1400015e3:  paddd         %xmm0, %xmm1
1400015e7:  movd          %xmm1, (%r8,%r9)
1400015ed:  addq          $0x4, %r9
1400015f1:  cmpq          %r9, %rax
1400015f4:  jne           0x140001550 <_ZL2q8PKhjPj+0x30>
1400015fa:  movl          %edx, %eax
1400015fc:  movaps        (%rsp), %xmm6
140001600:  addq          $0x18, %rsp
140001604:  retq

# Q8 | gcc | kernels.cpp
# SHA-256 dd1c60e399670ff31b98a04bc0360cddf0bfe1088d736841498e031ff5884929
0000000140001490  <_ZL2q8PKhjPj>:
140001490:  subq          $0x28, %rsp
140001494:  movaps        %xmm6, (%rsp)
140001498:  movaps        %xmm7, 0x10(%rsp)
14000149d:  leal          -0x1(%rdx), %eax
1400014a0:  cmpl          $0xff, %eax
1400014a5:  ja            0x140001586 <_ZL2q8PKhjPj+0xf6>
1400014ab:  movl          %edx, %eax
1400014ad:  shlq          $0x5, %rax
1400014b1:  addq          %rcx, %rax
1400014b4:  nop
1400014b5:  nopw          %cs:(%rax,%rax)
1400014c0:  movdqu        (%rcx), %xmm1
1400014c4:  pxor          %xmm6, %xmm6
1400014c8:  pxor          %xmm5, %xmm5
1400014cc:  pxor          %xmm7, %xmm7
1400014d0:  movdqu        0x2000(%rcx), %xmm2
1400014d8:  addq          $0x20, %rcx
1400014dc:  addq          $0x4, %r8
1400014e0:  pcmpgtb       %xmm1, %xmm6
1400014e4:  movdqa        %xmm1, %xmm0
1400014e8:  pcmpgtb       %xmm2, %xmm5
1400014ec:  movdqa        %xmm2, %xmm4
1400014f0:  punpcklbw     %xmm6, %xmm0
1400014f4:  punpckhbw     %xmm6, %xmm1
1400014f8:  pxor          %xmm6, %xmm6
1400014fc:  punpcklbw     %xmm5, %xmm4
140001500:  punpckhbw     %xmm5, %xmm2
140001504:  pmaddwd       %xmm2, %xmm1
140001508:  pmaddwd       %xmm4, %xmm0
14000150c:  movdqu        0x1ff0(%rcx), %xmm4
140001514:  paddd         %xmm1, %xmm0
140001518:  movdqu        -0x10(%rcx), %xmm1
14000151d:  pcmpgtb       %xmm4, %xmm6
140001521:  movdqa        %xmm4, %xmm5
140001525:  pcmpgtb       %xmm1, %xmm7
140001529:  movdqa        %xmm1, %xmm2
14000152d:  punpcklbw     %xmm6, %xmm5
140001531:  punpckhbw     %xmm6, %xmm4
140001535:  punpcklbw     %xmm7, %xmm2
140001539:  punpckhbw     %xmm7, %xmm1
14000153d:  pmaddwd       %xmm4, %xmm1
140001541:  pmaddwd       %xmm5, %xmm2
140001545:  paddd         %xmm1, %xmm2
140001549:  paddd         %xmm2, %xmm0
14000154d:  movdqa        %xmm0, %xmm1
140001551:  psrldq        $0x8, %xmm1
140001556:  paddd         %xmm1, %xmm0
14000155a:  movdqa        %xmm0, %xmm1
14000155e:  psrldq        $0x4, %xmm1
140001563:  paddd         %xmm1, %xmm0
140001567:  movd          %xmm0, -0x4(%r8)
14000156d:  cmpq          %rax, %rcx
140001570:  jne           0x1400014c0 <_ZL2q8PKhjPj+0x30>
140001576:  movaps        (%rsp), %xmm6
14000157a:  movaps        0x10(%rsp), %xmm7
14000157f:  movl          %edx, %eax
140001581:  addq          $0x28, %rsp
140001585:  retq
140001586:  xorl          %edx, %edx
140001588:  movaps        (%rsp), %xmm6
14000158c:  movaps        0x10(%rsp), %xmm7
140001591:  movl          %edx, %eax
140001593:  addq          $0x28, %rsp
140001597:  retq

# Sobel row guard and constants | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
409f02:  pushq         %rbp
409f03:  subq          $0x28, %rsp
409f07:  movl          %esi, %r8d
409f0a:  leaq          0x22f(%r8,%r8), %r9
409f12:  movq          $-0xfe00ff, %r11
409f19:  vmovq         %r11, %xmm0
409f1e:  vpbroadcastd  %xmm0, %ymm0
409f23:  movq          $-0x1fd01fe, %r11
409f2a:  vmovq         %r11, %xmm1
409f2f:  vpbroadcastd  %xmm1, %ymm1
409f34:  movl          0x78311(%rip), %r10d
409f3b:  xorl          %ecx, %ecx
409f3d:  movl          $0x1, %eax
409f42:  jmp           0x409f47 <.text+0x8f47>
409f44:  movq          %r15, %rcx
409f47:  movq          %rax, %r11
409f4a:  imull         %esi, %r11d
409f4e:  addq          %rdi, %r11
409f51:  movq          %r11, %rbx
409f54:  subq          %r8, %rbx
409f57:  leaq          (%r11,%r8), %r12
409f5b:  movl          %ecx, %r13d
409f5e:  leaq          (%rdx,%r13,4), %r13
409f62:  movq          %r13, %r14
409f65:  subq          %rbx, %r14
409f68:  addq          $0x1ef, %r14
409f6f:  leal          0x7c(%rcx), %r15d
409f73:  cmpl          $-0x7c, %ecx
409f76:  ja            0x409f81 <.text+0x8f81>
409f78:  cmpq          %r9, %r14
409f7b:  jae           0x40a023 <.text+0x9023>

# Sobel row dispatch and AVX2 fallback | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
40a023:  testb         $0x1, %r10b
40a027:  jne           0x40a28b <.text+0x928b>
40a02d:  vmovdqu       0x2(%rbx), %ymm2
40a032:  vmovdqu       (%r12), %ymm3
40a038:  vpunpcklbw    %ymm3, %ymm2, %ymm4
40a03c:  vpmaddubsw    %ymm0, %ymm4, %ymm4
40a041:  vpunpckhbw    %ymm3, %ymm2, %ymm2
40a045:  vpmaddubsw    %ymm0, %ymm2, %ymm2
40a04a:  vmovdqu       0x2(%r12), %ymm3
40a051:  vmovdqu       (%rbx), %ymm5
40a055:  vpunpcklbw    %ymm5, %ymm3, %ymm6
40a059:  vpmaddubsw    %ymm0, %ymm6, %ymm6
40a05e:  vpunpckhbw    %ymm5, %ymm3, %ymm3
40a062:  vpmaddubsw    %ymm0, %ymm3, %ymm3
40a067:  vmovdqu       0x2(%r11), %ymm5
40a06d:  vmovdqu       (%r11), %ymm7
40a072:  vpunpcklbw    %ymm7, %ymm5, %ymm8
40a076:  vpmaddubsw    %ymm1, %ymm8, %ymm8
40a07b:  vpunpckhbw    %ymm7, %ymm5, %ymm5
40a07f:  vpmaddubsw    %ymm1, %ymm5, %ymm5
40a084:  vmovdqu       0x1(%r12), %ymm7
40a08b:  vmovdqu       0x1(%rbx), %ymm9
40a090:  vpunpcklbw    %ymm9, %ymm7, %ymm10
40a095:  vpmaddubsw    %ymm1, %ymm10, %ymm10
40a09a:  vpunpckhbw    %ymm9, %ymm7, %ymm7
40a09f:  vpmaddubsw    %ymm1, %ymm7, %ymm7
40a0a4:  vpaddw        %ymm4, %ymm6, %ymm9
40a0a8:  vpaddw        %ymm8, %ymm9, %ymm9
40a0ad:  vpsubw        %ymm4, %ymm6, %ymm6
40a0b1:  vpaddw        %ymm10, %ymm6, %ymm6
40a0b6:  vpunpcklwd    %ymm6, %ymm9, %ymm4
40a0ba:  vextracti128  $0x1, %ymm4, %xmm8
40a0c0:  vpmovsxwd     %xmm8, %ymm8
40a0c5:  vmovdqu       %ymm8, 0x80(%r13)
40a0ce:  vpmovsxwd     %xmm4, %ymm4
40a0d3:  vmovdqu       %ymm4, (%r13)
40a0d9:  vpunpckhwd    %ymm6, %ymm9, %ymm4
40a0dd:  vextracti128  $0x1, %ymm4, %xmm6
40a0e3:  vpmovsxwd     %xmm6, %ymm6
40a0e8:  vmovdqu       %ymm6, 0xa0(%r13)
40a0f1:  vpmovsxwd     %xmm4, %ymm4
40a0f6:  vmovdqu       %ymm4, 0x20(%r13)
40a0fc:  vpaddw        %ymm2, %ymm3, %ymm4
40a100:  vpaddw        %ymm5, %ymm4, %ymm4
40a104:  vpsubw        %ymm2, %ymm3, %ymm3
40a108:  vpaddw        %ymm7, %ymm3, %ymm3
40a10c:  vpunpcklwd    %ymm3, %ymm4, %ymm2
40a110:  vextracti128  $0x1, %ymm2, %xmm5
40a116:  vpmovsxwd     %xmm5, %ymm5
40a11b:  vmovdqu       %ymm5, 0xc0(%r13)
40a124:  vpmovsxwd     %xmm2, %ymm2
40a129:  vmovdqu       %ymm2, 0x40(%r13)
40a12f:  vpunpckhwd    %ymm3, %ymm4, %ymm2
40a133:  vextracti128  $0x1, %ymm2, %xmm3
40a139:  vpmovsxwd     %xmm3, %ymm3
40a13e:  vmovdqu       %ymm3, 0xe0(%r13)
40a147:  vpmovsxwd     %xmm2, %ymm2
40a14c:  vmovdqu       %ymm2, 0x60(%r13)
40a152:  vmovdqu       0x20(%rbx), %ymm2
40a157:  vmovdqu       0x1e(%r12), %ymm3
40a15e:  vpunpcklbw    %ymm3, %ymm2, %ymm4
40a162:  vpmaddubsw    %ymm0, %ymm4, %ymm4
40a167:  vpunpckhbw    %ymm3, %ymm2, %ymm2
40a16b:  vpmaddubsw    %ymm0, %ymm2, %ymm2
40a170:  vmovdqu       0x20(%r12), %ymm3
40a177:  vmovdqu       0x1e(%rbx), %ymm5
40a17c:  vpunpcklbw    %ymm5, %ymm3, %ymm6
40a180:  vpmaddubsw    %ymm0, %ymm6, %ymm6
40a185:  vpunpckhbw    %ymm5, %ymm3, %ymm3
40a189:  vpmaddubsw    %ymm0, %ymm3, %ymm3
40a18e:  vmovdqu       0x20(%r11), %ymm5
40a194:  vmovdqu       0x1e(%r11), %ymm7
40a19a:  vpunpcklbw    %ymm7, %ymm5, %ymm8
40a19e:  vpmaddubsw    %ymm1, %ymm8, %ymm8
40a1a3:  vpunpckhbw    %ymm7, %ymm5, %ymm5
40a1a7:  vpmaddubsw    %ymm1, %ymm5, %ymm5
40a1ac:  vmovdqu       0x1f(%r12), %ymm7
40a1b3:  vmovdqu       0x1f(%rbx), %ymm9
40a1b8:  vpunpcklbw    %ymm9, %ymm7, %ymm10
40a1bd:  vpmaddubsw    %ymm1, %ymm10, %ymm10
40a1c2:  vpunpckhbw    %ymm9, %ymm7, %ymm7
40a1c7:  vpmaddubsw    %ymm1, %ymm7, %ymm7
40a1cc:  vpaddw        %ymm4, %ymm6, %ymm9
40a1d0:  vpaddw        %ymm8, %ymm9, %ymm9
40a1d5:  vpsubw        %ymm4, %ymm6, %ymm6
40a1d9:  vpaddw        %ymm10, %ymm6, %ymm6
40a1de:  vpunpcklwd    %ymm6, %ymm9, %ymm4
40a1e2:  vextracti128  $0x1, %ymm4, %xmm8
40a1e8:  vpmovsxwd     %xmm8, %ymm8
40a1ed:  vmovdqu       %ymm8, 0x170(%r13)
40a1f6:  vpmovsxwd     %xmm4, %ymm4
40a1fb:  vmovdqu       %ymm4, 0xf0(%r13)
40a204:  vpunpckhwd    %ymm6, %ymm9, %ymm4
40a208:  vextracti128  $0x1, %ymm4, %xmm6
40a20e:  vpmovsxwd     %xmm6, %ymm6
40a213:  vmovdqu       %ymm6, 0x190(%r13)
40a21c:  vpmovsxwd     %xmm4, %ymm4
40a221:  vmovdqu       %ymm4, 0x110(%r13)
40a22a:  vpaddw        %ymm2, %ymm3, %ymm4
40a22e:  vpaddw        %ymm5, %ymm4, %ymm4
40a232:  vpsubw        %ymm2, %ymm3, %ymm3
40a236:  vpaddw        %ymm7, %ymm3, %ymm3
40a23a:  vpunpcklwd    %ymm3, %ymm4, %ymm2
40a23e:  vextracti128  $0x1, %ymm2, %xmm5
40a244:  vpmovsxwd     %xmm5, %ymm5
40a249:  vmovdqu       %ymm5, 0x1b0(%r13)
40a252:  vpmovsxwd     %xmm2, %ymm2
40a257:  vmovdqu       %ymm2, 0x130(%r13)
40a260:  vpunpckhwd    %ymm3, %ymm4, %ymm2
40a264:  vextracti128  $0x1, %ymm2, %xmm3
40a26a:  vpmovsxwd     %xmm3, %ymm3
40a26f:  vmovdqu       %ymm3, 0x1d0(%r13)
40a278:  vpmovsxwd     %xmm2, %ymm2
40a27d:  vmovdqu       %ymm2, 0x150(%r13)
40a286:  jmp           0x40a45f <.text+0x945f>

# Sobel wide vector path for one row | ftftlc | kernels.cpp
# SHA-256 0ea29c8a882bf267e758efe7f76dff1611ae94d616fba8da20d4057e3d5712af
40a28b:  vpmovzxbw     0x2(%rbx), %zmm16
40a295:  vpmovzxbw     (%r12), %zmm22
40a29c:  vpmovzxbw     0x2(%r12), %zmm17
40a2a7:  vpmovzxbw     (%rbx), %zmm23
40a2ad:  vpmovzxbw     0x2(%r11), %zmm18
40a2b7:  vpmovzxbw     (%r11), %zmm24
40a2bd:  vpmovzxbw     0x1(%r12), %zmm19
40a2c8:  vpmovzxbw     0x1(%rbx), %zmm25
40a2d2:  vpsubw        %zmm22, %zmm16, %zmm16
40a2d8:  vpsubw        %zmm23, %zmm17, %zmm17
40a2de:  vpsubw        %zmm24, %zmm18, %zmm18
40a2e4:  vpsubw        %zmm25, %zmm19, %zmm19
40a2ea:  vpaddw        %zmm17, %zmm16, %zmm24
40a2f0:  vpaddw        %zmm18, %zmm18, %zmm22
40a2f6:  vpaddw        %zmm22, %zmm24, %zmm24
40a2fc:  vpsubw        %zmm16, %zmm17, %zmm25
40a302:  vpaddw        %zmm19, %zmm19, %zmm22
40a308:  vpaddw        %zmm22, %zmm25, %zmm25
40a30e:  vmovdqu64     0x40a8(%rip), %zmm26
40a318:  vpermi2w      %zmm25, %zmm24, %zmm26
40a31e:  vextracti64x4 $0x1, %zmm26, %ymm27
40a325:  vpmovsxwd     %ymm26, %zmm28
40a32b:  vmovdqu64     %zmm28, (%r13)
40a332:  vpmovsxwd     %ymm27, %zmm28
40a338:  vmovdqu64     %zmm28, 0x40(%r13)
40a33f:  vmovdqu64     0x40b7(%rip), %zmm26
40a349:  vpermi2w      %zmm25, %zmm24, %zmm26
40a34f:  vextracti64x4 $0x1, %zmm26, %ymm27
40a356:  vpmovsxwd     %ymm26, %zmm28
40a35c:  vmovdqu64     %zmm28, 0x80(%r13)
40a363:  vpmovsxwd     %ymm27, %zmm28
40a369:  vmovdqu64     %zmm28, 0xc0(%r13)
40a370:  addq          $0xf0, %r13
40a377:  vpmovzxbw     0x20(%rbx), %zmm16
40a37e:  vpmovzxbw     0x1e(%r12), %zmm22
40a389:  vpmovzxbw     0x20(%r12), %zmm17
40a391:  vpmovzxbw     0x1e(%rbx), %zmm23
40a39b:  vpmovzxbw     0x20(%r11), %zmm18
40a3a2:  vpmovzxbw     0x1e(%r11), %zmm24
40a3ac:  vpmovzxbw     0x1f(%r12), %zmm19
40a3b7:  vpmovzxbw     0x1f(%rbx), %zmm25
40a3c1:  vpsubw        %zmm22, %zmm16, %zmm16
40a3c7:  vpsubw        %zmm23, %zmm17, %zmm17
40a3cd:  vpsubw        %zmm24, %zmm18, %zmm18
40a3d3:  vpsubw        %zmm25, %zmm19, %zmm19
40a3d9:  vpaddw        %zmm17, %zmm16, %zmm24
40a3df:  vpaddw        %zmm18, %zmm18, %zmm22
40a3e5:  vpaddw        %zmm22, %zmm24, %zmm24
40a3eb:  vpsubw        %zmm16, %zmm17, %zmm25
40a3f1:  vpaddw        %zmm19, %zmm19, %zmm22
40a3f7:  vpaddw        %zmm22, %zmm25, %zmm25
40a3fd:  vmovdqu64     0x3fb9(%rip), %zmm26
40a407:  vpermi2w      %zmm25, %zmm24, %zmm26
40a40d:  vextracti64x4 $0x1, %zmm26, %ymm27
40a414:  vpmovsxwd     %ymm26, %zmm28
40a41a:  vmovdqu64     %zmm28, (%r13)
40a421:  vpmovsxwd     %ymm27, %zmm28
40a427:  vmovdqu64     %zmm28, 0x40(%r13)
40a42e:  vmovdqu64     0x3fc8(%rip), %zmm26
40a438:  vpermi2w      %zmm25, %zmm24, %zmm26
40a43e:  vextracti64x4 $0x1, %zmm26, %ymm27
40a445:  vpmovsxwd     %ymm26, %zmm28
40a44b:  vmovdqu64     %zmm28, 0x80(%r13)
40a452:  vpmovsxwd     %ymm27, %zmm28
40a458:  vmovdqu64     %zmm28, 0xc0(%r13)
40a45f:  addl          $0x1, %eax
40a462:  cmpl          $0x3f, %eax
40a465:  jb            0x409f44 <.text+0x8f44>

# URI escape capacity check and dispatch | ftftlc | kernels.c
# SHA-256 0ab83d5fe90ee961f726be9f62c0899e5d37079a15447e5660992f24ad2fe450
40a0c0:  cmpl          $0x2000, %esi
40a0c6:  ja            0x40a69d <.text+0x969d>
40a0cc:  leaq          0x4(%rdx), %r8
40a0d0:  testl         %esi, %esi
40a0d2:  ja            0x40a0db <.text+0x90db>
40a0d4:  xorl          %ecx, %ecx
40a0d6:  jmp           0x40a672 <.text+0x9672>
40a0db:  movl          %esi, %r9d
40a0de:  leaq          (%r9,%r9,2), %r10
40a0e2:  movabsq       $0xffffffffffffff, %rcx
40a0ec:  movq          %rdi, %rax
40a0ef:  andq          %rcx, %rax
40a0f2:  andq          %r8, %rcx
40a0f5:  leaq          (%rax,%r9), %r11
40a0f9:  cmpq          %rcx, %r11
40a0fc:  setbe         %r11b
40a100:  addq          %r10, %rcx
40a103:  cmpq          %rax, %rcx
40a106:  setbe         %r10b
40a10a:  orb           %r10b, %r11b
40a10d:  movzbl        %r11b, %r11d
40a111:  cmpl          $0x23, %esi
40a114:  setae         %r10b
40a118:  xorl          %ecx, %ecx
40a11a:  cmpl          $0x55555555, %esi
40a120:  setbe         %cl
40a123:  andb          %r10b, %cl
40a126:  andl          %ecx, %r11d
40a129:  leaq          -0x3(%r9), %r10
40a12d:  andq          $-0x20, %r10
40a131:  leaq          (%rdi,%r10), %rcx
40a135:  testl         %r11d, %r11d
40a138:  jne           0x40a144 <.text+0x9144>
40a13a:  xorl          %eax, %eax
40a13c:  xorl          %r10d, %r10d
40a13f:  jmp           0x40a603 <.text+0x9603>
40a144:  pushq         %rbx
40a145:  pushq         %r12
40a147:  pushq         %r13
40a149:  pushq         %r14
40a14b:  pushq         %r15
40a14d:  pushq         %rbp
40a14e:  subq          $0x18, %rsp
40a152:  movl          0x7a0f4(%rip), %eax
40a158:  movq          %r9, %r11
40a15b:  andq          $-0x40, %r11
40a15f:  leaq          (%rdi,%r11), %rbx
40a163:  testb         $0x2, %al
40a165:  je            0x40a170 <.text+0x9170>
40a167:  testq         %r11, %r11
40a16a:  jne           0x40a493 <.text+0x9493>

# URI escape scalar table fallback | ftftlc | kernels.c
# SHA-256 0ab83d5fe90ee961f726be9f62c0899e5d37079a15447e5660992f24ad2fe450
40a170:  movq          %rsi, 0x8(%rsp)
40a175:  movq          %rdx, (%rsp)
40a179:  movq          %rdi, %r9
40a17c:  movq          %r8, %rax
40a17f:  movzbl        (%r9), %r11d
40a183:  movl          0x410488(,%r11,4), %r11d
40a18b:  movzbl        0x1(%r9), %ebx
40a190:  movl          0x410488(,%rbx,4), %ebx
40a197:  movzbl        0x2(%r9), %r12d
40a19c:  movl          0x410488(,%r12,4), %r12d
40a1a4:  movzbl        0x3(%r9), %r13d
40a1a9:  movl          0x410488(,%r13,4), %r13d
40a1b1:  movzbl        0x4(%r9), %r14d
40a1b6:  movl          0x410488(,%r14,4), %r14d
40a1be:  movzbl        0x5(%r9), %r15d
40a1c3:  movl          0x410488(,%r15,4), %r15d
40a1cb:  movzbl        0x6(%r9), %ebp
40a1d0:  movl          0x410488(,%rbp,4), %ebp
40a1d7:  movzbl        0x7(%r9), %esi
40a1dc:  movl          0x410488(,%rsi,4), %esi
40a1e3:  leal          (%r11,%rbx), %edx
40a1e7:  shrq          $0x18, %rdx
40a1eb:  movl          %r11d, (%rax)
40a1ee:  shrq          $0x18, %r11
40a1f2:  movl          %ebx, (%rax,%r11)
40a1f6:  addq          %rdx, %rax
40a1f9:  leal          (%r12,%r13), %edx
40a1fd:  shrq          $0x18, %rdx
40a201:  movl          %r12d, (%rax)
40a204:  shrq          $0x18, %r12
40a208:  movl          %r13d, (%rax,%r12)
40a20c:  addq          %rdx, %rax
40a20f:  leal          (%r14,%r15), %edx
40a213:  shrq          $0x18, %rdx
40a217:  movl          %r14d, (%rax)
40a21a:  shrq          $0x18, %r14
40a21e:  movl          %r15d, (%rax,%r14)
40a222:  addq          %rdx, %rax
40a225:  leal          (%rbp,%rsi), %edx
40a229:  shrq          $0x18, %rdx
40a22d:  movl          %ebp, (%rax)
40a22f:  shrq          $0x18, %rbp
40a233:  movl          %esi, (%rax,%rbp)
40a236:  addq          %rdx, %rax
40a239:  movzbl        0x8(%r9), %esi
40a23e:  movl          0x410488(,%rsi,4), %esi
40a245:  movzbl        0x9(%r9), %edx
40a24a:  movl          0x410488(,%rdx,4), %edx
40a251:  movzbl        0xa(%r9), %r11d
40a256:  movl          0x410488(,%r11,4), %r11d
40a25e:  movzbl        0xb(%r9), %ebx
40a263:  movl          0x410488(,%rbx,4), %ebx
40a26a:  movzbl        0xc(%r9), %r12d
40a26f:  movl          0x410488(,%r12,4), %r12d
40a277:  movzbl        0xd(%r9), %r13d
40a27c:  movl          0x410488(,%r13,4), %r13d
40a284:  movzbl        0xe(%r9), %r14d
40a289:  movl          0x410488(,%r14,4), %r14d
40a291:  movzbl        0xf(%r9), %r15d
40a296:  movl          0x410488(,%r15,4), %r15d
40a29e:  leal          (%rsi,%rdx), %ebp
40a2a1:  shrq          $0x18, %rbp
40a2a5:  movl          %esi, (%rax)
40a2a7:  shrq          $0x18, %rsi
40a2ab:  movl          %edx, (%rax,%rsi)
40a2ae:  addq          %rbp, %rax
40a2b1:  leal          (%r11,%rbx), %esi
40a2b5:  shrq          $0x18, %rsi
40a2b9:  movl          %r11d, (%rax)
40a2bc:  shrq          $0x18, %r11
40a2c0:  movl          %ebx, (%rax,%r11)
40a2c4:  addq          %rsi, %rax
40a2c7:  leal          (%r12,%r13), %esi
40a2cb:  shrq          $0x18, %rsi
40a2cf:  movl          %r12d, (%rax)
40a2d2:  shrq          $0x18, %r12
40a2d6:  movl          %r13d, (%rax,%r12)
40a2da:  addq          %rsi, %rax
40a2dd:  leal          (%r14,%r15), %esi
40a2e1:  shrq          $0x18, %rsi
40a2e5:  movl          %r14d, (%rax)
40a2e8:  shrq          $0x18, %r14
40a2ec:  movl          %r15d, (%rax,%r14)
40a2f0:  addq          %rsi, %rax
40a2f3:  movzbl        0x10(%r9), %esi
40a2f8:  movl          0x410488(,%rsi,4), %esi
40a2ff:  movzbl        0x11(%r9), %edx
40a304:  movl          0x410488(,%rdx,4), %edx
40a30b:  movzbl        0x12(%r9), %r11d
40a310:  movl          0x410488(,%r11,4), %r11d
40a318:  movzbl        0x13(%r9), %ebx
40a31d:  movl          0x410488(,%rbx,4), %ebx
40a324:  movzbl        0x14(%r9), %r12d
40a329:  movl          0x410488(,%r12,4), %r12d
40a331:  movzbl        0x15(%r9), %r13d
40a336:  movl          0x410488(,%r13,4), %r13d
40a33e:  movzbl        0x16(%r9), %r14d
40a343:  movl          0x410488(,%r14,4), %r14d
40a34b:  movzbl        0x17(%r9), %r15d
40a350:  movl          0x410488(,%r15,4), %r15d
40a358:  leal          (%rsi,%rdx), %ebp
40a35b:  shrq          $0x18, %rbp
40a35f:  movl          %esi, (%rax)
40a361:  shrq          $0x18, %rsi
40a365:  movl          %edx, (%rax,%rsi)
40a368:  addq          %rbp, %rax
40a36b:  leal          (%r11,%rbx), %esi
40a36f:  shrq          $0x18, %rsi
40a373:  movl          %r11d, (%rax)
40a376:  shrq          $0x18, %r11
40a37a:  movl          %ebx, (%rax,%r11)
40a37e:  addq          %rsi, %rax
40a381:  leal          (%r12,%r13), %esi
40a385:  shrq          $0x18, %rsi
40a389:  movl          %r12d, (%rax)
40a38c:  shrq          $0x18, %r12
40a390:  movl          %r13d, (%rax,%r12)
40a394:  addq          %rsi, %rax
40a397:  leal          (%r14,%r15), %esi
40a39b:  shrq          $0x18, %rsi
40a39f:  movl          %r14d, (%rax)
40a3a2:  shrq          $0x18, %r14
40a3a6:  movl          %r15d, (%rax,%r14)
40a3aa:  addq          %rsi, %rax
40a3ad:  movzbl        0x18(%r9), %esi
40a3b2:  movl          0x410488(,%rsi,4), %esi
40a3b9:  movzbl        0x19(%r9), %edx
40a3be:  movl          0x410488(,%rdx,4), %edx
40a3c5:  movzbl        0x1a(%r9), %r11d
40a3ca:  movl          0x410488(,%r11,4), %r11d
40a3d2:  movzbl        0x1b(%r9), %ebx
40a3d7:  movl          0x410488(,%rbx,4), %ebx
40a3de:  movzbl        0x1c(%r9), %r12d
40a3e3:  movl          0x410488(,%r12,4), %r12d
40a3eb:  movzbl        0x1d(%r9), %r13d
40a3f0:  movl          0x410488(,%r13,4), %r13d
40a3f8:  movzbl        0x1e(%r9), %r14d
40a3fd:  movl          0x410488(,%r14,4), %r14d
40a405:  movzbl        0x1f(%r9), %r15d
40a40a:  movl          0x410488(,%r15,4), %r15d
40a412:  leal          (%rsi,%rdx), %ebp
40a415:  shrq          $0x18, %rbp
40a419:  movl          %esi, (%rax)
40a41b:  shrq          $0x18, %rsi
40a41f:  movl          %edx, (%rax,%rsi)
40a422:  addq          %rbp, %rax
40a425:  leal          (%r11,%rbx), %esi
40a429:  shrq          $0x18, %rsi
40a42d:  movl          %r11d, (%rax)
40a430:  shrq          $0x18, %r11
40a434:  movl          %ebx, (%rax,%r11)
40a438:  addq          %rsi, %rax
40a43b:  leal          (%r12,%r13), %esi
40a43f:  shrq          $0x18, %rsi
40a443:  movl          %r12d, (%rax)
40a446:  shrq          $0x18, %r12
40a44a:  movl          %r13d, (%rax,%r12)
40a44e:  addq          %rsi, %rax
40a451:  leal          (%r14,%r15), %esi
40a455:  shrq          $0x18, %rsi
40a459:  movl          %r14d, (%rax)
40a45c:  shrq          $0x18, %r14
40a460:  movl          %r15d, (%rax,%r14)
40a464:  addq          %rsi, %rax
40a467:  addq          $0x20, %r9
40a46b:  cmpq          %rcx, %r9
40a46e:  jne           0x40a17f <.text+0x917f>
40a474:  movq          0x8(%rsp), %rsi
40a479:  movq          (%rsp), %rdx
40a47d:  subq          %r8, %rax
40a480:  addq          $0x18, %rsp
40a484:  popq          %rbp
40a485:  popq          %r15
40a487:  popq          %r14
40a489:  popq          %r13
40a48b:  popq          %r12
40a48d:  popq          %rbx
40a48e:  jmp           0x40a603 <.text+0x9603>

# URI escape AVX-512 byte compression | ftftlc | kernels.c
# SHA-256 0ab83d5fe90ee961f726be9f62c0899e5d37079a15447e5660992f24ad2fe450
40a493:  vmovdqu64     0x63eb(%rip), %zmm28
40a49d:  vmovdqu64     0x6421(%rip), %zmm29
40a4a7:  vmovdqu64     0x6457(%rip), %zmm30
40a4b1:  vmovdqu64     0x648d(%rip), %zmm31
40a4bb:  movl          $0x410988, %r10d
40a4c1:  vmovdqu64     (%r10), %zmm25
40a4c7:  vmovdqu64     0x40(%r10), %zmm26
40a4ce:  vmovdqu64     0x80(%r10), %zmm27
40a4d5:  vpmovb2m      %zmm26, %k2
40a4db:  vpmovb2m      %zmm27, %k3
40a4e1:  vpmovb2m      %zmm25, %k4
40a4e7:  movq          %rdi, %r10
40a4ea:  movq          %r8, %rcx
40a4ed:  vmovdqu64     (%r10), %zmm16
40a4f3:  vpsrlw        $0x6, %zmm16, %zmm17
40a4fa:  vpermb        %zmm29, %zmm17, %zmm18
40a500:  vpermb        %zmm28, %zmm16, %zmm19
40a506:  vptestmb      %zmm19, %zmm18, %k1
40a50c:  vpsrlw        $0x4, %zmm16, %zmm20
40a513:  vpermb        %zmm30, %zmm20, %zmm20
40a519:  vpermb        %zmm30, %zmm16, %zmm21
40a51f:  vmovdqu8      %zmm31, %zmm16 {%k1}
40a525:  vpmovm2b      %k1, %zmm19
40a52b:  vmovdqa64     %zmm25, %zmm22
40a531:  vpermi2b      %zmm20, %zmm16, %zmm22
40a537:  vpermb        %zmm21, %zmm25, %zmm22 {%k2}
40a53d:  vpermb        %zmm19, %zmm25, %zmm17
40a543:  vpord         %zmm25, %zmm17, %zmm17
40a549:  vpmovb2m      %zmm17, %k5
40a54f:  vmovdqa64     %zmm26, %zmm23
40a555:  vpermi2b      %zmm20, %zmm16, %zmm23
40a55b:  vpermb        %zmm21, %zmm26, %zmm23 {%k3}
40a561:  vpermb        %zmm19, %zmm26, %zmm17
40a567:  vpord         %zmm26, %zmm17, %zmm17
40a56d:  vpmovb2m      %zmm17, %k6
40a573:  vmovdqa64     %zmm27, %zmm24
40a579:  vpermi2b      %zmm20, %zmm16, %zmm24
40a57f:  vpermb        %zmm21, %zmm27, %zmm24 {%k4}
40a585:  vpermb        %zmm19, %zmm27, %zmm17
40a58b:  vpord         %zmm27, %zmm17, %zmm17
40a591:  vpmovb2m      %zmm17, %k7
40a597:  vpcompressb   %zmm22, (%rcx) {%k5}
40a59d:  kmovq         %k5, %rax
40a5a2:  popcntq       %rax, %rax
40a5a7:  addq          %rax, %rcx
40a5aa:  vpcompressb   %zmm23, (%rcx) {%k6}
40a5b0:  kmovq         %k6, %rax
40a5b5:  popcntq       %rax, %rax
40a5ba:  addq          %rax, %rcx
40a5bd:  vpcompressb   %zmm24, (%rcx) {%k7}
40a5c3:  kmovq         %k7, %rax
40a5c8:  popcntq       %rax, %rax
40a5cd:  addq          %rax, %rcx
40a5d0:  addq          $0x40, %r10
40a5d4:  cmpq          %rbx, %r10
40a5d7:  jne           0x40a4ed <.text+0x94ed>
40a5dd:  addq          $0x18, %rsp
40a5e1:  popq          %rbp
40a5e2:  popq          %r15
40a5e4:  popq          %r14
40a5e6:  popq          %r13
40a5e8:  popq          %r12
40a5ea:  popq          %rbx
40a5eb:  subq          %r8, %rcx
40a5ee:  movq          %r11, %r10
40a5f1:  cmpq          %r9, %r11
40a5f4:  je            0x40a66d <.text+0x966d>

# Q8 paired loop | PR #15 | kernels.cpp
# SHA-256 57088a5b2e0a6cddab55ddf3c19f5aed8bb3648d17178cda493b0fa1383a4d38
401494:  vpbroadcastd  %xmm1, %zmm16
40149a:  vpternlogd    $0xff, %zmm17, %zmm17, %zmm17
4014a1:  vmovdqu64     0x2000(%r9), %zmm26
4014ab:  vpxord        (%r9), %zmm16, %zmm22
4014b1:  vpmaddubsw    %zmm26, %zmm16, %zmm18
4014b7:  vpmaddwd      %zmm17, %zmm18, %zmm18
4014bd:  vpdpbusd      %zmm26, %zmm22, %zmm18
4014c3:  vmovdqu64     0x2040(%r9), %zmm27
4014cd:  vpxord        0x40(%r9), %zmm16, %zmm23
4014d4:  vpmaddubsw    %zmm27, %zmm16, %zmm19
4014da:  vpmaddwd      %zmm17, %zmm19, %zmm19
4014e0:  vpdpbusd      %zmm27, %zmm23, %zmm19
4014e6:  vmovdqu64     0x2080(%r9), %zmm28
4014f0:  vpxord        0x80(%r9), %zmm16, %zmm24
4014f7:  vpmaddubsw    %zmm28, %zmm16, %zmm20
4014fd:  vpmaddwd      %zmm17, %zmm20, %zmm20
401503:  vpdpbusd      %zmm28, %zmm24, %zmm20
401509:  vmovdqu64     0x20c0(%r9), %zmm29
401513:  vpxord        0xc0(%r9), %zmm16, %zmm25
40151a:  vpmaddubsw    %zmm29, %zmm16, %zmm21
401520:  vpmaddwd      %zmm17, %zmm21, %zmm21
401526:  vpdpbusd      %zmm29, %zmm25, %zmm21
40152c:  vshufps       $0x88, %zmm19, %zmm18, %zmm22
401533:  vshufps       $0xdd, %zmm19, %zmm18, %zmm23
40153a:  vpaddd        %zmm23, %zmm22, %zmm18
401540:  vshufps       $0x88, %zmm21, %zmm20, %zmm22
401547:  vshufps       $0xdd, %zmm21, %zmm20, %zmm23
40154e:  vpaddd        %zmm23, %zmm22, %zmm20
401554:  vshufps       $0x88, %zmm20, %zmm18, %zmm22
40155b:  vshufps       $0xdd, %zmm20, %zmm18, %zmm23
401562:  vpaddd        %zmm23, %zmm22, %zmm18
401568:  vmovdqu64     0xce0e(%rip), %zmm19
401572:  vpermd        %zmm18, %zmm19, %zmm18
401578:  vextracti64x4 $0x1, %zmm18, %ymm19
40157f:  vpaddd        %ymm19, %ymm18, %ymm0
401585:  vmovdqu       %ymm0, (%r10)
40158a:  addq          $0x100, %r9
401591:  addq          $0x20, %r10
401595:  cmpq          %r8, %r10
401598:  jne           0x401494 <.text+0x494>

# Sobel wide row | PR #15 | kernels.cpp
# SHA-256 57088a5b2e0a6cddab55ddf3c19f5aed8bb3648d17178cda493b0fa1383a4d38
40a28b:  vpmovzxbw     0x2(%rbx), %zmm16
40a295:  vpmovzxbw     (%r12), %zmm22
40a29c:  vpsubw        %zmm22, %zmm16, %zmm16
40a2a2:  vpmovzxbw     0x2(%r12), %zmm17
40a2ad:  vpmovzxbw     (%rbx), %zmm22
40a2b3:  vpsubw        %zmm22, %zmm17, %zmm17
40a2b9:  vpmovzxbw     0x2(%r11), %zmm18
40a2c3:  vpmovzxbw     (%r11), %zmm22
40a2c9:  vpsubw        %zmm22, %zmm18, %zmm18
40a2cf:  vpmovzxbw     0x1(%r12), %zmm19
40a2da:  vpmovzxbw     0x1(%rbx), %zmm22
40a2e4:  vpsubw        %zmm22, %zmm19, %zmm19
40a2ea:  vpaddw        %zmm17, %zmm16, %zmm24
40a2f0:  vpaddw        %zmm18, %zmm18, %zmm22
40a2f6:  vpaddw        %zmm22, %zmm24, %zmm24
40a2fc:  vpaddw        %zmm19, %zmm19, %zmm22
40a302:  vpaddw        %zmm22, %zmm17, %zmm25
40a308:  vpsubw        %zmm16, %zmm25, %zmm25
40a30e:  movl          $0x40e3c0, %r14d
40a314:  vmovdqu64     (%r14), %zmm26
40a31a:  vpermi2w      %zmm25, %zmm24, %zmm26
40a320:  vextracti64x4 $0x1, %zmm26, %ymm27
40a327:  vpmovsxwd     %ymm26, %zmm28
40a32d:  vmovdqu64     %zmm28, (%r13)
40a334:  vpmovsxwd     %ymm27, %zmm28
40a33a:  vmovdqu64     %zmm28, 0x40(%r13)
40a341:  movl          $0x40e3c0, %r14d
40a347:  vmovdqu64     0x40(%r14), %zmm26
40a34e:  vpermi2w      %zmm25, %zmm24, %zmm26
40a354:  vextracti64x4 $0x1, %zmm26, %ymm27
40a35b:  vpmovsxwd     %ymm26, %zmm28
40a361:  vmovdqu64     %zmm28, 0x80(%r13)
40a368:  vpmovsxwd     %ymm27, %zmm28
40a36e:  vmovdqu64     %zmm28, 0xc0(%r13)
40a375:  addq          $0xf0, %r13
40a37c:  vpmovzxbw     0x20(%rbx), %zmm16
40a383:  vpmovzxbw     0x1e(%r12), %zmm22
40a38e:  vpsubw        %zmm22, %zmm16, %zmm16
40a394:  vpmovzxbw     0x20(%r12), %zmm17
40a39c:  vpmovzxbw     0x1e(%rbx), %zmm22
40a3a6:  vpsubw        %zmm22, %zmm17, %zmm17
40a3ac:  vpmovzxbw     0x20(%r11), %zmm18
40a3b3:  vpmovzxbw     0x1e(%r11), %zmm22
40a3bd:  vpsubw        %zmm22, %zmm18, %zmm18
40a3c3:  vpmovzxbw     0x1f(%r12), %zmm19
40a3ce:  vpmovzxbw     0x1f(%rbx), %zmm22
40a3d8:  vpsubw        %zmm22, %zmm19, %zmm19
40a3de:  vpaddw        %zmm17, %zmm16, %zmm24
40a3e4:  vpaddw        %zmm18, %zmm18, %zmm22
40a3ea:  vpaddw        %zmm22, %zmm24, %zmm24
40a3f0:  vpaddw        %zmm19, %zmm19, %zmm22
40a3f6:  vpaddw        %zmm22, %zmm17, %zmm25
40a3fc:  vpsubw        %zmm16, %zmm25, %zmm25
40a402:  movl          $0x40e3c0, %r14d
40a408:  vmovdqu64     (%r14), %zmm26
40a40e:  vpermi2w      %zmm25, %zmm24, %zmm26
40a414:  vextracti64x4 $0x1, %zmm26, %ymm27
40a41b:  vpmovsxwd     %ymm26, %zmm28
40a421:  vmovdqu64     %zmm28, (%r13)
40a428:  vpmovsxwd     %ymm27, %zmm28
40a42e:  vmovdqu64     %zmm28, 0x40(%r13)
40a435:  movl          $0x40e3c0, %r14d
40a43b:  vmovdqu64     0x40(%r14), %zmm26
40a442:  vpermi2w      %zmm25, %zmm24, %zmm26
40a448:  vextracti64x4 $0x1, %zmm26, %ymm27
40a44f:  vpmovsxwd     %ymm26, %zmm28
40a455:  vmovdqu64     %zmm28, 0x80(%r13)
40a45c:  vpmovsxwd     %ymm27, %zmm28
40a462:  vmovdqu64     %zmm28, 0xc0(%r13)
40a469:  addl          $0x1, %eax
40a46c:  cmpl          $0x3f, %eax
40a46f:  jb            0x409f44 <.text+0x8f44>

# URI escape compression | PR #15 | kernels.c
# SHA-256 14272edfd221bb31e49ecb81ae0c18c46c7529fca6defc8797b4ec6dc9d41c32
40a49b:  vmovdqu64     (%r10), %zmm16
40a4a1:  movl          $0x410888, %eax
40a4a6:  vpsrlw        $0x6, %zmm16, %zmm17
40a4ad:  vpermb        0x40(%rax), %zmm17, %zmm18
40a4b4:  vpermb        (%rax), %zmm16, %zmm19
40a4ba:  vptestmb      %zmm19, %zmm18, %k1
40a4c0:  vpsrlw        $0x4, %zmm16, %zmm20
40a4c7:  vpermb        0x80(%rax), %zmm20, %zmm20
40a4ce:  vpermb        0x80(%rax), %zmm16, %zmm21
40a4d5:  vmovdqu8      0xc0(%rax), %zmm16 {%k1}
40a4dc:  vpmovm2b      %k1, %zmm19
40a4e2:  vmovdqu64     0x100(%rax), %zmm17
40a4e9:  vmovdqu64     0x140(%rax), %zmm22
40a4f0:  vmovdqu64     0x180(%rax), %zmm18
40a4f7:  vpmovb2m      %zmm18, %k1
40a4fd:  vpermi2b      %zmm20, %zmm16, %zmm22
40a503:  vpermb        %zmm21, %zmm17, %zmm22 {%k1}
40a509:  vpermb        %zmm19, %zmm17, %zmm25
40a50f:  vpord         0x1c0(%rax), %zmm25, %zmm25
40a516:  vmovdqu64     0x200(%rax), %zmm17
40a51d:  vmovdqu64     0x240(%rax), %zmm23
40a524:  vmovdqu64     0x280(%rax), %zmm18
40a52b:  vpmovb2m      %zmm18, %k1
40a531:  vpermi2b      %zmm20, %zmm16, %zmm23
40a537:  vpermb        %zmm21, %zmm17, %zmm23 {%k1}
40a53d:  vpermb        %zmm19, %zmm17, %zmm26
40a543:  vpord         0x2c0(%rax), %zmm26, %zmm26
40a54a:  vmovdqu64     0x300(%rax), %zmm17
40a551:  vmovdqu64     0x340(%rax), %zmm24
40a558:  vmovdqu64     0x380(%rax), %zmm18
40a55f:  vpmovb2m      %zmm18, %k1
40a565:  vpermi2b      %zmm20, %zmm16, %zmm24
40a56b:  vpermb        %zmm21, %zmm17, %zmm24 {%k1}
40a571:  vpermb        %zmm19, %zmm17, %zmm27
40a577:  vpord         0x3c0(%rax), %zmm27, %zmm27
40a57e:  vpmovb2m      %zmm25, %k1
40a584:  vpcompressb   %zmm22, (%rcx) {%k1}
40a58a:  kmovq         %k1, %rax
40a58f:  popcntq       %rax, %rax
40a594:  addq          %rax, %rcx
40a597:  vpmovb2m      %zmm26, %k1
40a59d:  vpcompressb   %zmm23, (%rcx) {%k1}
40a5a3:  kmovq         %k1, %rax
40a5a8:  popcntq       %rax, %rax
40a5ad:  addq          %rax, %rcx
40a5b0:  vpmovb2m      %zmm27, %k1
40a5b6:  vpcompressb   %zmm24, (%rcx) {%k1}
40a5bc:  kmovq         %k1, %rax
40a5c1:  popcntq       %rax, %rax
40a5c6:  addq          %rax, %rcx
40a5c9:  addq          $0x40, %r10
40a5cd:  cmpq          %r11, %r10
40a5d0:  jne           0x40a49b <.text+0x949b>
40a5d6:  subq          %r8, %rcx
40a5d9:  movq          %rcx, %rax
40a5dc:  movq          %r9, %r10
40a5df:  jmp           0x40a603 <.text+0x9603>

# Additional Q8 run | vex | -O3 -mno-avx512f
# SHA-256 4caeb2c2d9175201082fbf5bfd911465cd96391a0bb176f0b1d2ba726deadfa1
401347:  vmovdqu       0x2000(%r9), %ymm0
401350:  vpxor         (%r9), %ymm1, %ymm2
401355:  vpmaddubsw    %ymm0, %ymm1, %ymm4
40135a:  vpmaddwd      %ymm3, %ymm4, %ymm4
40135e:  vpdpbusd      %ymm0, %ymm2, %ymm4
401363:  vmovdqu       0x2020(%r9), %ymm0
40136c:  vpxor         0x20(%r9), %ymm1, %ymm2
401372:  vpmaddubsw    %ymm0, %ymm1, %ymm5
401377:  vpmaddwd      %ymm3, %ymm5, %ymm5
40137b:  vpdpbusd      %ymm0, %ymm2, %ymm5
401380:  vphaddd       %ymm5, %ymm4, %ymm0
401385:  vmovdqu       0x2040(%r9), %ymm2
40138e:  vpxor         0x40(%r9), %ymm1, %ymm4
401394:  vpmaddubsw    %ymm2, %ymm1, %ymm5
401399:  vpmaddwd      %ymm3, %ymm5, %ymm5
40139d:  vpdpbusd      %ymm2, %ymm4, %ymm5
4013a2:  vmovdqu       0x2060(%r9), %ymm2
4013ab:  vpxor         0x60(%r9), %ymm1, %ymm4
4013b1:  vpmaddubsw    %ymm2, %ymm1, %ymm6
4013b6:  vpmaddwd      %ymm3, %ymm6, %ymm6
4013ba:  vpdpbusd      %ymm2, %ymm4, %ymm6
4013bf:  vphaddd       %ymm6, %ymm5, %ymm2
4013c4:  vphaddd       %ymm2, %ymm0, %ymm0
4013c9:  vextracti128  $0x1, %ymm0, %xmm2
4013cf:  vpaddd        %xmm2, %xmm0, %xmm0
4013d3:  vmovdqu       %xmm0, (%r10)
4013d8:  addq          $0x80, %r9
4013df:  addq          $0x10, %r10
4013e3:  cmpq          %r8, %r10
4013e6:  jne           0x401347 <.text+0x347>

# Additional Q8 run | fallback | -O3 -mno-avxvnni
# SHA-256 99cbff4c2486a7aa306d6aa89ce1ed9228794e92cd18c521347985bf2064cd27
401201:  vmovdqu       (%r9), %ymm3
401206:  vmovdqu       0x2000(%r9), %ymm4
40120f:  vpand         %ymm3, %ymm0, %ymm5
401213:  vpmaddubsw    %ymm4, %ymm5, %ymm5
401218:  vpmaddwd      %ymm2, %ymm5, %ymm5
40121c:  vpand         %ymm1, %ymm3, %ymm3
401220:  vpmaddubsw    %ymm4, %ymm3, %ymm3
401225:  vpmaddwd      %ymm2, %ymm3, %ymm3
401229:  vpsubd        %ymm3, %ymm5, %ymm5
40122d:  vmovdqu       0x20(%r9), %ymm3
401233:  vmovdqu       0x2020(%r9), %ymm4
40123c:  vpand         %ymm3, %ymm0, %ymm6
401240:  vpmaddubsw    %ymm4, %ymm6, %ymm6
401245:  vpmaddwd      %ymm2, %ymm6, %ymm6
401249:  vpand         %ymm1, %ymm3, %ymm3
40124d:  vpmaddubsw    %ymm4, %ymm3, %ymm3
401252:  vpmaddwd      %ymm2, %ymm3, %ymm3
401256:  vpsubd        %ymm3, %ymm6, %ymm6
40125a:  vphaddd       %ymm6, %ymm5, %ymm3
40125f:  vmovdqu       0x40(%r9), %ymm4
401265:  vmovdqu       0x2040(%r9), %ymm5
40126e:  vpand         %ymm4, %ymm0, %ymm6
401272:  vpmaddubsw    %ymm5, %ymm6, %ymm6
401277:  vpmaddwd      %ymm2, %ymm6, %ymm6
40127b:  vpand         %ymm1, %ymm4, %ymm4
40127f:  vpmaddubsw    %ymm5, %ymm4, %ymm4
401284:  vpmaddwd      %ymm2, %ymm4, %ymm4
401288:  vpsubd        %ymm4, %ymm6, %ymm6
40128c:  vmovdqu       0x60(%r9), %ymm4
401292:  vmovdqu       0x2060(%r9), %ymm5
40129b:  vpand         %ymm4, %ymm0, %ymm7
40129f:  vpmaddubsw    %ymm5, %ymm7, %ymm7
4012a4:  vpmaddwd      %ymm2, %ymm7, %ymm7
4012a8:  vpand         %ymm1, %ymm4, %ymm4
4012ac:  vpmaddubsw    %ymm5, %ymm4, %ymm4
4012b1:  vpmaddwd      %ymm2, %ymm4, %ymm4
4012b5:  vpsubd        %ymm4, %ymm7, %ymm7
4012b9:  vphaddd       %ymm7, %ymm6, %ymm4
4012be:  vphaddd       %ymm4, %ymm3, %ymm3
4012c3:  vextracti128  $0x1, %ymm3, %xmm4
4012c9:  vpaddd        %xmm4, %xmm3, %xmm3
4012cd:  vmovdqu       %xmm3, (%r10)
4012d2:  addq          $0x80, %r9
4012d9:  addq          $0x10, %r10
4012dd:  cmpq          %r8, %r10
4012e0:  jne           0x401201 <.text+0x201>

# Additional Q8 run | clang | -O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni
# SHA-256 b8aeac9d06b850a322d4ee57d716d47895d65ad1cebdcd5c4e0a3eb55b956c38
0000000140001520  <_ZL2q8PKhjPj>:
140001520:  leal          -0x101(%rdx), %r9d
140001527:  xorl          %eax, %eax
140001529:  cmpl          $0xffffff00, %r9d
140001530:  jb            0x140001592 <_ZL2q8PKhjPj+0x72>
140001532:  movl          %edx, %eax
140001534:  shlq          $0x2, %rax
140001538:  xorl          %r9d, %r9d
14000153b:  nopl          (%rax,%rax)
140001540:  vpmovsxbw     (%rcx,%r9,8), %zmm0
140001547:  vpmovsxbw     0x2000(%rcx,%r9,8), %zmm1
140001552:  vpmaddwd      %zmm0, %zmm1, %zmm0
140001558:  vextracti64x4 $0x1, %zmm0, %ymm1
14000155f:  vpaddd        %zmm1, %zmm0, %zmm0
140001565:  vextracti128  $0x1, %ymm0, %xmm1
14000156b:  vpaddd        %xmm1, %xmm0, %xmm0
14000156f:  vpshufd       $0xee, %xmm0, %xmm1
140001574:  vpaddd        %xmm1, %xmm0, %xmm0
140001578:  vpshufd       $0x55, %xmm0, %xmm1
14000157d:  vpaddd        %xmm1, %xmm0, %xmm0
140001581:  vmovd         %xmm0, (%r8,%r9)
140001587:  addq          $0x4, %r9
14000158b:  cmpq          %r9, %rax
14000158e:  jne           0x140001540 <_ZL2q8PKhjPj+0x20>
140001590:  movl          %edx, %eax
140001592:  vzeroupper
140001595:  retq

# Additional Q8 run | gcc | -O3 -mavx2 -mbmi2 -mavxvnni -mavx512f -mavx512bw -mavx512vl -mavx512vnni
# SHA-256 b760bd28773bd56ffb298dca9737f65d6d72f8b824722832fde5cb4ae3fdeaf6
0000000140001490  <_ZL2q8PKhjPj>:
140001490:  leal          -0x1(%rdx), %eax
140001493:  cmpl          $0xff, %eax
140001498:  ja            0x14000152a <_ZL2q8PKhjPj+0x9a>
14000149e:  movl          %edx, %eax
1400014a0:  shlq          $0x5, %rax
1400014a4:  addq          %rcx, %rax
1400014a7:  nopw          (%rax,%rax)
1400014b0:  vmovdqu       (%rcx), %ymm0
1400014b4:  addq          $0x20, %rcx
1400014b8:  addq          $0x4, %r8
1400014bc:  vmovdqu       0x1fe0(%rcx), %ymm1
1400014c4:  vpmovsxbw     %xmm1, %ymm4
1400014c9:  vextracti32x4 $0x1, %ymm1, %xmm1
1400014d0:  vpmovsxbw     %xmm0, %ymm3
1400014d5:  vpmovsxbw     %xmm1, %ymm2
1400014da:  vextracti32x4 $0x1, %ymm0, %xmm0
1400014e1:  vpxor         %xmm1, %xmm1, %xmm1
1400014e5:  vpdpwssd      %ymm4, %ymm3, %ymm1
1400014ea:  vpmovsxbw     %xmm0, %ymm0
1400014ef:  vpxor         %xmm3, %xmm3, %xmm3
1400014f3:  vpdpwssd      %ymm2, %ymm0, %ymm3
1400014f8:  vpaddd        %ymm3, %ymm1, %ymm1
1400014fc:  vextracti32x4 $0x1, %ymm1, %xmm0
140001503:  vpaddd        %xmm1, %xmm0, %xmm0
140001507:  vpsrldq       $0x8, %xmm0, %xmm1
14000150c:  vpaddd        %xmm1, %xmm0, %xmm0
140001510:  vpsrldq       $0x4, %xmm0, %xmm1
140001515:  vpaddd        %xmm1, %xmm0, %xmm0
140001519:  vmovd         %xmm0, -0x4(%r8)
14000151f:  cmpq          %rcx, %rax
140001522:  jne           0x1400014b0 <_ZL2q8PKhjPj+0x20>
140001524:  movl          %edx, %eax
140001526:  vzeroupper
140001529:  retq
14000152a:  xorl          %edx, %edx
14000152c:  movl          %edx, %eax
14000152e:  retq
