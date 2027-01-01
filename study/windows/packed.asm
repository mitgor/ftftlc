# CPU check at PE entry | ftftlc | kernels.cpp
# SHA-256 5ee059559ba813001705ca5a3c56e5b8624585eef9c06f13264329cfc4d9b8c6
401000:  pushq         %rbx
401001:  movl          $0x7, %eax
401006:  movl          $0x0, %ecx
40100b:  cpuid
40100d:  cmpl          $0x1, %eax
401010:  jb            0x401091 <.text+0x91>
401016:  movl          $0x7, %eax
40101b:  movl          $0x1, %ecx
401020:  cpuid
401022:  andl          $0x10, %eax
401025:  movl          %eax, %r8d
401028:  je            0x401087 <.text+0x87>
40102e:  movl          $0x7, %eax
401033:  movl          $0x0, %ecx
401038:  cpuid
40103a:  andl          $0xc0010000, %ebx
401040:  cmpl          $0xc0010000, %ebx
401046:  jne           0x401087 <.text+0x87>
40104c:  testl         $0x800, %ecx
401052:  je            0x401087 <.text+0x87>
401058:  movl          $0x1, %eax
40105d:  cpuid
40105f:  testl         $0x8000000, %ecx
401065:  je            0x401087 <.text+0x87>
40106b:  movl          $0x0, %ecx
401070:  xgetbv
401073:  andl          $0xe6, %eax
401078:  cmpl          $0xe6, %eax
40107d:  jne           0x401087 <.text+0x87>
401083:  orl           $0x1, %r8d
401087:  movl          %r8d, %eax
40108a:  movl          %eax, 0x48224c
401091:  popq          %rbx

# Q8 dispatch and AVX2 fallback | ftftlc | kernels.cpp
# SHA-256 5ee059559ba813001705ca5a3c56e5b8624585eef9c06f13264329cfc4d9b8c6
401264:  testl         %edi, %edi
401266:  je            0x401270 <.text+0x270>
401268:  cmpl          $0x100, %edi
40126e:  jbe           0x401277 <.text+0x277>
401270:  xorl          %edi, %edi
401272:  jmp           0x40156c <.text+0x56c>
401277:  movl          0x80fce(%rip), %r9d
40127e:  testl         %r9d, %r9d
401281:  jne           0x40137d <.text+0x37d>
401287:  movl          $0x476200, %r9d
40128d:  movl          $0x47a200, %r10d
401293:  vmovdqu       (%r9), %ymm3
401298:  vmovdqu       0x2000(%r9), %ymm4
4012a1:  vpand         %ymm3, %ymm0, %ymm5
4012a5:  vpmaddubsw    %ymm4, %ymm5, %ymm5
4012aa:  vpmaddwd      %ymm2, %ymm5, %ymm5
4012ae:  vpand         %ymm1, %ymm3, %ymm3
4012b2:  vpmaddubsw    %ymm4, %ymm3, %ymm3
4012b7:  vpmaddwd      %ymm2, %ymm3, %ymm3
4012bb:  vpsubd        %ymm3, %ymm5, %ymm5
4012bf:  vmovdqu       0x20(%r9), %ymm3
4012c5:  vmovdqu       0x2020(%r9), %ymm4
4012ce:  vpand         %ymm3, %ymm0, %ymm6
4012d2:  vpmaddubsw    %ymm4, %ymm6, %ymm6
4012d7:  vpmaddwd      %ymm2, %ymm6, %ymm6
4012db:  vpand         %ymm1, %ymm3, %ymm3
4012df:  vpmaddubsw    %ymm4, %ymm3, %ymm3
4012e4:  vpmaddwd      %ymm2, %ymm3, %ymm3
4012e8:  vpsubd        %ymm3, %ymm6, %ymm6
4012ec:  vphaddd       %ymm6, %ymm5, %ymm3
4012f1:  vmovdqu       0x40(%r9), %ymm4
4012f7:  vmovdqu       0x2040(%r9), %ymm5
401300:  vpand         %ymm4, %ymm0, %ymm6
401304:  vpmaddubsw    %ymm5, %ymm6, %ymm6
401309:  vpmaddwd      %ymm2, %ymm6, %ymm6
40130d:  vpand         %ymm1, %ymm4, %ymm4
401311:  vpmaddubsw    %ymm5, %ymm4, %ymm4
401316:  vpmaddwd      %ymm2, %ymm4, %ymm4
40131a:  vpsubd        %ymm4, %ymm6, %ymm6
40131e:  vmovdqu       0x60(%r9), %ymm4
401324:  vmovdqu       0x2060(%r9), %ymm5
40132d:  vpand         %ymm4, %ymm0, %ymm7
401331:  vpmaddubsw    %ymm5, %ymm7, %ymm7
401336:  vpmaddwd      %ymm2, %ymm7, %ymm7
40133a:  vpand         %ymm1, %ymm4, %ymm4
40133e:  vpmaddubsw    %ymm5, %ymm4, %ymm4
401343:  vpmaddwd      %ymm2, %ymm4, %ymm4
401347:  vpsubd        %ymm4, %ymm7, %ymm7
40134b:  vphaddd       %ymm7, %ymm6, %ymm4
401350:  vphaddd       %ymm4, %ymm3, %ymm3
401355:  vextracti128  $0x1, %ymm3, %xmm4
40135b:  vpaddd        %xmm4, %xmm3, %xmm3
40135f:  vmovdqu       %xmm3, (%r10)
401364:  addq          $0x80, %r9
40136b:  addq          $0x10, %r10
40136f:  cmpq          %r8, %r10
401372:  jne           0x401293 <.text+0x293>
401378:  jmp           0x401568 <.text+0x568>

# Q8 width selection and AVX-VNNI loop | ftftlc | kernels.cpp
# SHA-256 5ee059559ba813001705ca5a3c56e5b8624585eef9c06f13264329cfc4d9b8c6
40137d:  andl          $0x1, %r9d
401381:  movq          %rdi, %r10
401384:  andl          $0x4, %r10d
401388:  cmpl          %r10d, %r9d
40138b:  jbe           0x40139e <.text+0x39e>
40138d:  movl          $0x476200, %r9d
401393:  movl          $0x47a200, %r10d
401399:  jmp           0x401454 <.text+0x454>
40139e:  movl          $0x476200, %r9d
4013a4:  movl          $0x47a200, %r10d
4013aa:  vmovdqu       0x2000(%r9), %ymm0
4013b3:  vpxor         (%r9), %ymm1, %ymm2
4013b8:  vpmaddubsw    %ymm0, %ymm1, %ymm4
4013bd:  vpmaddwd      %ymm3, %ymm4, %ymm4
4013c1:  vpdpbusd      %ymm0, %ymm2, %ymm4
4013c6:  vmovdqu       0x2020(%r9), %ymm0
4013cf:  vpxor         0x20(%r9), %ymm1, %ymm2
4013d5:  vpmaddubsw    %ymm0, %ymm1, %ymm5
4013da:  vpmaddwd      %ymm3, %ymm5, %ymm5
4013de:  vpdpbusd      %ymm0, %ymm2, %ymm5
4013e3:  vphaddd       %ymm5, %ymm4, %ymm0
4013e8:  vmovdqu       0x2040(%r9), %ymm2
4013f1:  vpxor         0x40(%r9), %ymm1, %ymm4
4013f7:  vpmaddubsw    %ymm2, %ymm1, %ymm5
4013fc:  vpmaddwd      %ymm3, %ymm5, %ymm5
401400:  vpdpbusd      %ymm2, %ymm4, %ymm5
401405:  vmovdqu       0x2060(%r9), %ymm2
40140e:  vpxor         0x60(%r9), %ymm1, %ymm4
401414:  vpmaddubsw    %ymm2, %ymm1, %ymm6
401419:  vpmaddwd      %ymm3, %ymm6, %ymm6
40141d:  vpdpbusd      %ymm2, %ymm4, %ymm6
401422:  vphaddd       %ymm6, %ymm5, %ymm2
401427:  vphaddd       %ymm2, %ymm0, %ymm0
40142c:  vextracti128  $0x1, %ymm0, %xmm2
401432:  vpaddd        %xmm2, %xmm0, %xmm0
401436:  vmovdqu       %xmm0, (%r10)
40143b:  addq          $0x80, %r9
401442:  addq          $0x10, %r10
401446:  cmpq          %r8, %r10
401449:  jne           0x4013aa <.text+0x3aa>
40144f:  jmp           0x401568 <.text+0x568>

# Q8 paired AVX-512 VNNI loop | ftftlc | kernels.cpp
# SHA-256 5ee059559ba813001705ca5a3c56e5b8624585eef9c06f13264329cfc4d9b8c6
401454:  vpbroadcastd  %xmm1, %zmm16
40145a:  vpternlogd    $0xff, %zmm17, %zmm17, %zmm17
401461:  vmovdqu64     0x2000(%r9), %zmm26
40146b:  vpxord        (%r9), %zmm16, %zmm22
401471:  vpmaddubsw    %zmm26, %zmm16, %zmm18
401477:  vpmaddwd      %zmm17, %zmm18, %zmm18
40147d:  vpdpbusd      %zmm26, %zmm22, %zmm18
401483:  vmovdqu64     0x2040(%r9), %zmm27
40148d:  vpxord        0x40(%r9), %zmm16, %zmm23
401494:  vpmaddubsw    %zmm27, %zmm16, %zmm19
40149a:  vpmaddwd      %zmm17, %zmm19, %zmm19
4014a0:  vpdpbusd      %zmm27, %zmm23, %zmm19
4014a6:  vmovdqu64     0x2080(%r9), %zmm28
4014b0:  vpxord        0x80(%r9), %zmm16, %zmm24
4014b7:  vpmaddubsw    %zmm28, %zmm16, %zmm20
4014bd:  vpmaddwd      %zmm17, %zmm20, %zmm20
4014c3:  vpdpbusd      %zmm28, %zmm24, %zmm20
4014c9:  vmovdqu64     0x20c0(%r9), %zmm29
4014d3:  vpxord        0xc0(%r9), %zmm16, %zmm25
4014da:  vpmaddubsw    %zmm29, %zmm16, %zmm21
4014e0:  vpmaddwd      %zmm17, %zmm21, %zmm21
4014e6:  vpdpbusd      %zmm29, %zmm25, %zmm21
4014ec:  vshufps       $0x88, %zmm19, %zmm18, %zmm22
4014f3:  vshufps       $0xdd, %zmm19, %zmm18, %zmm23
4014fa:  vpaddd        %zmm23, %zmm22, %zmm18
401500:  vshufps       $0x88, %zmm21, %zmm20, %zmm22
401507:  vshufps       $0xdd, %zmm21, %zmm20, %zmm23
40150e:  vpaddd        %zmm23, %zmm22, %zmm20
401514:  vshufps       $0x88, %zmm20, %zmm18, %zmm22
40151b:  vshufps       $0xdd, %zmm20, %zmm18, %zmm23
401522:  vpaddd        %zmm23, %zmm22, %zmm18
401528:  vextracti64x4 $0x1, %zmm18, %ymm19
40152f:  vpunpckldq    %ymm19, %ymm18, %ymm20
401535:  vpunpckhdq    %ymm19, %ymm18, %ymm21
40153b:  vshufi32x4    $0x0, %ymm21, %ymm20, %ymm18
401542:  vshufi32x4    $0x3, %ymm21, %ymm20, %ymm19
401549:  vpaddd        %ymm19, %ymm18, %ymm0
40154f:  vmovdqu       %ymm0, (%r10)
401554:  addq          $0x100, %r9
40155b:  addq          $0x20, %r10
40155f:  cmpq          %r8, %r10
401562:  jne           0x401454 <.text+0x454>
401568:  cmpl          %esi, %edi
40156a:  jae           0x4015de <.text+0x5de>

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
# SHA-256 f73e7417fb3be52070b4941fba982ca1860a6d76fb8c9bbf48e7027b04fdf3d1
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
# SHA-256 5ee059559ba813001705ca5a3c56e5b8624585eef9c06f13264329cfc4d9b8c6
409ec7:  movl          %esi, %r8d
409eca:  leaq          0x22f(%r8,%r8), %r9
409ed2:  movq          $-0xfe00ff, %r11
409ed9:  vmovq         %r11, %xmm0
409ede:  vpbroadcastd  %xmm0, %ymm0
409ee3:  movq          $-0x1fd01fe, %r11
409eea:  vmovq         %r11, %xmm1
409eef:  vpbroadcastd  %xmm1, %ymm1
409ef4:  xorl          %r10d, %r10d
409ef7:  movl          $0x1, %ecx
409efc:  jmp           0x409f01 <.text+0x8f01>
409efe:  movq          %r14, %r10
409f01:  movq          %rcx, %rax
409f04:  imull         %esi, %eax
409f07:  addq          %rdi, %rax
409f0a:  movq          %rax, %r11
409f0d:  subq          %r8, %r11
409f10:  leaq          (%rax,%r8), %rbx
409f14:  movl          %r10d, %r12d
409f17:  leaq          (%rdx,%r12,4), %r12
409f1b:  movq          %r12, %r13
409f1e:  subq          %r11, %r13
409f21:  addq          $0x1ef, %r13
409f28:  leal          0x7c(%r10), %r14d
409f2c:  cmpl          $-0x7c, %r10d
409f30:  ja            0x409f3b <.text+0x8f3b>
409f32:  cmpq          %r9, %r13
409f35:  jae           0x409fd6 <.text+0x8fd6>

# Sobel vector path for one row | ftftlc | kernels.cpp
# SHA-256 5ee059559ba813001705ca5a3c56e5b8624585eef9c06f13264329cfc4d9b8c6
409fd6:  vmovdqu       0x2(%r11), %ymm2
409fdc:  vmovdqu       (%rbx), %ymm3
409fe0:  vpunpcklbw    %ymm3, %ymm2, %ymm4
409fe4:  vpmaddubsw    %ymm0, %ymm4, %ymm4
409fe9:  vpunpckhbw    %ymm3, %ymm2, %ymm2
409fed:  vpmaddubsw    %ymm0, %ymm2, %ymm2
409ff2:  vmovdqu       0x2(%rbx), %ymm3
409ff7:  vmovdqu       (%r11), %ymm5
409ffc:  vpunpcklbw    %ymm5, %ymm3, %ymm6
40a000:  vpmaddubsw    %ymm0, %ymm6, %ymm6
40a005:  vpunpckhbw    %ymm5, %ymm3, %ymm3
40a009:  vpmaddubsw    %ymm0, %ymm3, %ymm3
40a00e:  vmovdqu       0x2(%rax), %ymm5
40a013:  vmovdqu       (%rax), %ymm7
40a017:  vpunpcklbw    %ymm7, %ymm5, %ymm8
40a01b:  vpmaddubsw    %ymm1, %ymm8, %ymm8
40a020:  vpunpckhbw    %ymm7, %ymm5, %ymm5
40a024:  vpmaddubsw    %ymm1, %ymm5, %ymm5
40a029:  vmovdqu       0x1(%rbx), %ymm7
40a02e:  vmovdqu       0x1(%r11), %ymm9
40a034:  vpunpcklbw    %ymm9, %ymm7, %ymm10
40a039:  vpmaddubsw    %ymm1, %ymm10, %ymm10
40a03e:  vpunpckhbw    %ymm9, %ymm7, %ymm7
40a043:  vpmaddubsw    %ymm1, %ymm7, %ymm7
40a048:  vpaddw        %ymm4, %ymm6, %ymm9
40a04c:  vpaddw        %ymm8, %ymm9, %ymm9
40a051:  vpsubw        %ymm4, %ymm6, %ymm6
40a055:  vpaddw        %ymm10, %ymm6, %ymm6
40a05a:  vpunpcklwd    %ymm6, %ymm9, %ymm4
40a05e:  vextracti128  $0x1, %ymm4, %xmm8
40a064:  vpmovsxwd     %xmm8, %ymm8
40a069:  vmovdqu       %ymm8, 0x80(%r12)
40a073:  vpmovsxwd     %xmm4, %ymm4
40a078:  vmovdqu       %ymm4, (%r12)
40a07e:  vpunpckhwd    %ymm6, %ymm9, %ymm4
40a082:  vextracti128  $0x1, %ymm4, %xmm6
40a088:  vpmovsxwd     %xmm6, %ymm6
40a08d:  vmovdqu       %ymm6, 0xa0(%r12)
40a097:  vpmovsxwd     %xmm4, %ymm4
40a09c:  vmovdqu       %ymm4, 0x20(%r12)
40a0a3:  vpaddw        %ymm2, %ymm3, %ymm4
40a0a7:  vpaddw        %ymm5, %ymm4, %ymm4
40a0ab:  vpsubw        %ymm2, %ymm3, %ymm3
40a0af:  vpaddw        %ymm7, %ymm3, %ymm3
40a0b3:  vpunpcklwd    %ymm3, %ymm4, %ymm2
40a0b7:  vextracti128  $0x1, %ymm2, %xmm5
40a0bd:  vpmovsxwd     %xmm5, %ymm5
40a0c2:  vmovdqu       %ymm5, 0xc0(%r12)
40a0cc:  vpmovsxwd     %xmm2, %ymm2
40a0d1:  vmovdqu       %ymm2, 0x40(%r12)
40a0d8:  vpunpckhwd    %ymm3, %ymm4, %ymm2
40a0dc:  vextracti128  $0x1, %ymm2, %xmm3
40a0e2:  vpmovsxwd     %xmm3, %ymm3
40a0e7:  vmovdqu       %ymm3, 0xe0(%r12)
40a0f1:  vpmovsxwd     %xmm2, %ymm2
40a0f6:  vmovdqu       %ymm2, 0x60(%r12)
40a0fd:  vmovdqu       0x20(%r11), %ymm2
40a103:  vmovdqu       0x1e(%rbx), %ymm3
40a108:  vpunpcklbw    %ymm3, %ymm2, %ymm4
40a10c:  vpmaddubsw    %ymm0, %ymm4, %ymm4
40a111:  vpunpckhbw    %ymm3, %ymm2, %ymm2
40a115:  vpmaddubsw    %ymm0, %ymm2, %ymm2
40a11a:  vmovdqu       0x20(%rbx), %ymm3
40a11f:  vmovdqu       0x1e(%r11), %ymm5
40a125:  vpunpcklbw    %ymm5, %ymm3, %ymm6
40a129:  vpmaddubsw    %ymm0, %ymm6, %ymm6
40a12e:  vpunpckhbw    %ymm5, %ymm3, %ymm3
40a132:  vpmaddubsw    %ymm0, %ymm3, %ymm3
40a137:  vmovdqu       0x20(%rax), %ymm5
40a13c:  vmovdqu       0x1e(%rax), %ymm7
40a141:  vpunpcklbw    %ymm7, %ymm5, %ymm8
40a145:  vpmaddubsw    %ymm1, %ymm8, %ymm8
40a14a:  vpunpckhbw    %ymm7, %ymm5, %ymm5
40a14e:  vpmaddubsw    %ymm1, %ymm5, %ymm5
40a153:  vmovdqu       0x1f(%rbx), %ymm7
40a158:  vmovdqu       0x1f(%r11), %ymm9
40a15e:  vpunpcklbw    %ymm9, %ymm7, %ymm10
40a163:  vpmaddubsw    %ymm1, %ymm10, %ymm10
40a168:  vpunpckhbw    %ymm9, %ymm7, %ymm7
40a16d:  vpmaddubsw    %ymm1, %ymm7, %ymm7
40a172:  vpaddw        %ymm4, %ymm6, %ymm9
40a176:  vpaddw        %ymm8, %ymm9, %ymm9
40a17b:  vpsubw        %ymm4, %ymm6, %ymm6
40a17f:  vpaddw        %ymm10, %ymm6, %ymm6
40a184:  vpunpcklwd    %ymm6, %ymm9, %ymm4
40a188:  vextracti128  $0x1, %ymm4, %xmm8
40a18e:  vpmovsxwd     %xmm8, %ymm8
40a193:  vmovdqu       %ymm8, 0x170(%r12)
40a19d:  vpmovsxwd     %xmm4, %ymm4
40a1a2:  vmovdqu       %ymm4, 0xf0(%r12)
40a1ac:  vpunpckhwd    %ymm6, %ymm9, %ymm4
40a1b0:  vextracti128  $0x1, %ymm4, %xmm6
40a1b6:  vpmovsxwd     %xmm6, %ymm6
40a1bb:  vmovdqu       %ymm6, 0x190(%r12)
40a1c5:  vpmovsxwd     %xmm4, %ymm4
40a1ca:  vmovdqu       %ymm4, 0x110(%r12)
40a1d4:  vpaddw        %ymm2, %ymm3, %ymm4
40a1d8:  vpaddw        %ymm5, %ymm4, %ymm4
40a1dc:  vpsubw        %ymm2, %ymm3, %ymm3
40a1e0:  vpaddw        %ymm7, %ymm3, %ymm3
40a1e4:  vpunpcklwd    %ymm3, %ymm4, %ymm2
40a1e8:  vextracti128  $0x1, %ymm2, %xmm5
40a1ee:  vpmovsxwd     %xmm5, %ymm5
40a1f3:  vmovdqu       %ymm5, 0x1b0(%r12)
40a1fd:  vpmovsxwd     %xmm2, %ymm2
40a202:  vmovdqu       %ymm2, 0x130(%r12)
40a20c:  vpunpckhwd    %ymm3, %ymm4, %ymm2
40a210:  vextracti128  $0x1, %ymm2, %xmm3
40a216:  vpmovsxwd     %xmm3, %ymm3
40a21b:  vmovdqu       %ymm3, 0x1d0(%r12)
40a225:  vpmovsxwd     %xmm2, %ymm2
40a22a:  vmovdqu       %ymm2, 0x150(%r12)
40a234:  addl          $0x1, %ecx
40a237:  cmpl          $0x3f, %ecx
40a23a:  jb            0x409efe <.text+0x8efe>

# URI escape main loop | ftftlc | kernels.c
# SHA-256 0520f97121e76acd7cea991d2ddc474b3f2e8a11b1900e195eb6cde286e8a66f
40a0a3:  movzbl        (%rcx), %r11d
40a0a7:  movl          0x40f488(,%r11,4), %r11d
40a0af:  movzbl        0x1(%rcx), %ebx
40a0b3:  movl          0x40f488(,%rbx,4), %ebx
40a0ba:  movzbl        0x2(%rcx), %r12d
40a0bf:  movl          0x40f488(,%r12,4), %r12d
40a0c7:  movzbl        0x3(%rcx), %r13d
40a0cc:  movl          0x40f488(,%r13,4), %r13d
40a0d4:  movzbl        0x4(%rcx), %r14d
40a0d9:  movl          0x40f488(,%r14,4), %r14d
40a0e1:  movzbl        0x5(%rcx), %r15d
40a0e6:  movl          0x40f488(,%r15,4), %r15d
40a0ee:  movzbl        0x6(%rcx), %ebp
40a0f2:  movl          0x40f488(,%rbp,4), %ebp
40a0f9:  movzbl        0x7(%rcx), %esi
40a0fd:  movl          0x40f488(,%rsi,4), %esi
40a104:  leal          (%r11,%rbx), %edx
40a108:  shrq          $0x18, %rdx
40a10c:  movl          %r11d, (%rax)
40a10f:  shrq          $0x18, %r11
40a113:  movl          %ebx, (%rax,%r11)
40a117:  addq          %rdx, %rax
40a11a:  leal          (%r12,%r13), %edx
40a11e:  shrq          $0x18, %rdx
40a122:  movl          %r12d, (%rax)
40a125:  shrq          $0x18, %r12
40a129:  movl          %r13d, (%rax,%r12)
40a12d:  addq          %rdx, %rax
40a130:  leal          (%r14,%r15), %edx
40a134:  shrq          $0x18, %rdx
40a138:  movl          %r14d, (%rax)
40a13b:  shrq          $0x18, %r14
40a13f:  movl          %r15d, (%rax,%r14)
40a143:  addq          %rdx, %rax
40a146:  leal          (%rbp,%rsi), %edx
40a14a:  shrq          $0x18, %rdx
40a14e:  movl          %ebp, (%rax)
40a150:  shrq          $0x18, %rbp
40a154:  movl          %esi, (%rax,%rbp)
40a157:  addq          %rdx, %rax
40a15a:  movzbl        0x8(%rcx), %esi
40a15e:  movl          0x40f488(,%rsi,4), %esi
40a165:  movzbl        0x9(%rcx), %edx
40a169:  movl          0x40f488(,%rdx,4), %edx
40a170:  movzbl        0xa(%rcx), %r11d
40a175:  movl          0x40f488(,%r11,4), %r11d
40a17d:  movzbl        0xb(%rcx), %ebx
40a181:  movl          0x40f488(,%rbx,4), %ebx
40a188:  movzbl        0xc(%rcx), %r12d
40a18d:  movl          0x40f488(,%r12,4), %r12d
40a195:  movzbl        0xd(%rcx), %r13d
40a19a:  movl          0x40f488(,%r13,4), %r13d
40a1a2:  movzbl        0xe(%rcx), %r14d
40a1a7:  movl          0x40f488(,%r14,4), %r14d
40a1af:  movzbl        0xf(%rcx), %r15d
40a1b4:  movl          0x40f488(,%r15,4), %r15d
40a1bc:  leal          (%rsi,%rdx), %ebp
40a1bf:  shrq          $0x18, %rbp
40a1c3:  movl          %esi, (%rax)
40a1c5:  shrq          $0x18, %rsi
40a1c9:  movl          %edx, (%rax,%rsi)
40a1cc:  addq          %rbp, %rax
40a1cf:  leal          (%r11,%rbx), %esi
40a1d3:  shrq          $0x18, %rsi
40a1d7:  movl          %r11d, (%rax)
40a1da:  shrq          $0x18, %r11
40a1de:  movl          %ebx, (%rax,%r11)
40a1e2:  addq          %rsi, %rax
40a1e5:  leal          (%r12,%r13), %esi
40a1e9:  shrq          $0x18, %rsi
40a1ed:  movl          %r12d, (%rax)
40a1f0:  shrq          $0x18, %r12
40a1f4:  movl          %r13d, (%rax,%r12)
40a1f8:  addq          %rsi, %rax
40a1fb:  leal          (%r14,%r15), %esi
40a1ff:  shrq          $0x18, %rsi
40a203:  movl          %r14d, (%rax)
40a206:  shrq          $0x18, %r14
40a20a:  movl          %r15d, (%rax,%r14)
40a20e:  addq          %rsi, %rax
40a211:  movzbl        0x10(%rcx), %esi
40a215:  movl          0x40f488(,%rsi,4), %esi
40a21c:  movzbl        0x11(%rcx), %edx
40a220:  movl          0x40f488(,%rdx,4), %edx
40a227:  movzbl        0x12(%rcx), %r11d
40a22c:  movl          0x40f488(,%r11,4), %r11d
40a234:  movzbl        0x13(%rcx), %ebx
40a238:  movl          0x40f488(,%rbx,4), %ebx
40a23f:  movzbl        0x14(%rcx), %r12d
40a244:  movl          0x40f488(,%r12,4), %r12d
40a24c:  movzbl        0x15(%rcx), %r13d
40a251:  movl          0x40f488(,%r13,4), %r13d
40a259:  movzbl        0x16(%rcx), %r14d
40a25e:  movl          0x40f488(,%r14,4), %r14d
40a266:  movzbl        0x17(%rcx), %r15d
40a26b:  movl          0x40f488(,%r15,4), %r15d
40a273:  leal          (%rsi,%rdx), %ebp
40a276:  shrq          $0x18, %rbp
40a27a:  movl          %esi, (%rax)
40a27c:  shrq          $0x18, %rsi
40a280:  movl          %edx, (%rax,%rsi)
40a283:  addq          %rbp, %rax
40a286:  leal          (%r11,%rbx), %esi
40a28a:  shrq          $0x18, %rsi
40a28e:  movl          %r11d, (%rax)
40a291:  shrq          $0x18, %r11
40a295:  movl          %ebx, (%rax,%r11)
40a299:  addq          %rsi, %rax
40a29c:  leal          (%r12,%r13), %esi
40a2a0:  shrq          $0x18, %rsi
40a2a4:  movl          %r12d, (%rax)
40a2a7:  shrq          $0x18, %r12
40a2ab:  movl          %r13d, (%rax,%r12)
40a2af:  addq          %rsi, %rax
40a2b2:  leal          (%r14,%r15), %esi
40a2b6:  shrq          $0x18, %rsi
40a2ba:  movl          %r14d, (%rax)
40a2bd:  shrq          $0x18, %r14
40a2c1:  movl          %r15d, (%rax,%r14)
40a2c5:  addq          %rsi, %rax
40a2c8:  movzbl        0x18(%rcx), %esi
40a2cc:  movl          0x40f488(,%rsi,4), %esi
40a2d3:  movzbl        0x19(%rcx), %edx
40a2d7:  movl          0x40f488(,%rdx,4), %edx
40a2de:  movzbl        0x1a(%rcx), %r11d
40a2e3:  movl          0x40f488(,%r11,4), %r11d
40a2eb:  movzbl        0x1b(%rcx), %ebx
40a2ef:  movl          0x40f488(,%rbx,4), %ebx
40a2f6:  movzbl        0x1c(%rcx), %r12d
40a2fb:  movl          0x40f488(,%r12,4), %r12d
40a303:  movzbl        0x1d(%rcx), %r13d
40a308:  movl          0x40f488(,%r13,4), %r13d
40a310:  movzbl        0x1e(%rcx), %r14d
40a315:  movl          0x40f488(,%r14,4), %r14d
40a31d:  movzbl        0x1f(%rcx), %r15d
40a322:  movl          0x40f488(,%r15,4), %r15d
40a32a:  leal          (%rsi,%rdx), %ebp
40a32d:  shrq          $0x18, %rbp
40a331:  movl          %esi, (%rax)
40a333:  shrq          $0x18, %rsi
40a337:  movl          %edx, (%rax,%rsi)
40a33a:  addq          %rbp, %rax
40a33d:  leal          (%r11,%rbx), %esi
40a341:  shrq          $0x18, %rsi
40a345:  movl          %r11d, (%rax)
40a348:  shrq          $0x18, %r11
40a34c:  movl          %ebx, (%rax,%r11)
40a350:  addq          %rsi, %rax
40a353:  leal          (%r12,%r13), %esi
40a357:  shrq          $0x18, %rsi
40a35b:  movl          %r12d, (%rax)
40a35e:  shrq          $0x18, %r12
40a362:  movl          %r13d, (%rax,%r12)
40a366:  addq          %rsi, %rax
40a369:  leal          (%r14,%r15), %esi
40a36d:  shrq          $0x18, %rsi
40a371:  movl          %r14d, (%rax)
40a374:  shrq          $0x18, %r14
40a378:  movl          %r15d, (%rax,%r14)
40a37c:  addq          %rsi, %rax
40a37f:  addq          $0x20, %rcx
40a383:  cmpq          %r10, %rcx
40a386:  jne           0x40a0a3 <.text+0x90a3>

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
# SHA-256 fbd439c6d16ed77e28292e318adc491357a21cfc73bd4417f7b8cb907bee4edb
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
