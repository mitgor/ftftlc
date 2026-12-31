# CPU check at PE entry | ftftlc | kernels.cpp
# SHA-256 4d26e01a074cd4bb7cf70ee8c6ab0cd64ae2d7ed83fc912e8f83c1c32d775e04
401000:  pushq         %rbx
401001:  movl          $0x7, %eax
401006:  movl          $0x0, %ecx
40100b:  cpuid
40100d:  cmpl          $0x1, %eax
401010:  jb            0x40102c <.text+0x2c>
401016:  movl          $0x7, %eax
40101b:  movl          $0x1, %ecx
401020:  cpuid
401022:  andl          $0x10, %eax
401025:  movl          %eax, 0x48224c
40102c:  popq          %rbx
40102d:  subq          $0x28, %rsp

# Q8 dispatch, AVX2 fallback and VEX AVX-VNNI loop | ftftlc | kernels.cpp
# SHA-256 4d26e01a074cd4bb7cf70ee8c6ab0cd64ae2d7ed83fc912e8f83c1c32d775e04
401237:  cmpl          $0x0, 0x8100e(%rip)
40123e:  je            0x401251 <.text+0x251>
401240:  movl          $0x476200, %r9d
401246:  movl          $0x47a200, %r10d
40124c:  jmp           0x401347 <.text+0x347>
401251:  movl          $0x476200, %r9d
401257:  movl          $0x47a200, %r10d
40125d:  vmovdqu       (%r9), %ymm3
401262:  vmovdqu       0x2000(%r9), %ymm4
40126b:  vpand         %ymm3, %ymm0, %ymm5
40126f:  vpmaddubsw    %ymm4, %ymm5, %ymm5
401274:  vpmaddwd      %ymm2, %ymm5, %ymm5
401278:  vpand         %ymm1, %ymm3, %ymm3
40127c:  vpmaddubsw    %ymm4, %ymm3, %ymm3
401281:  vpmaddwd      %ymm2, %ymm3, %ymm3
401285:  vpsubd        %ymm3, %ymm5, %ymm5
401289:  vmovdqu       0x20(%r9), %ymm3
40128f:  vmovdqu       0x2020(%r9), %ymm4
401298:  vpand         %ymm3, %ymm0, %ymm6
40129c:  vpmaddubsw    %ymm4, %ymm6, %ymm6
4012a1:  vpmaddwd      %ymm2, %ymm6, %ymm6
4012a5:  vpand         %ymm1, %ymm3, %ymm3
4012a9:  vpmaddubsw    %ymm4, %ymm3, %ymm3
4012ae:  vpmaddwd      %ymm2, %ymm3, %ymm3
4012b2:  vpsubd        %ymm3, %ymm6, %ymm6
4012b6:  vphaddd       %ymm6, %ymm5, %ymm3
4012bb:  vmovdqu       0x40(%r9), %ymm4
4012c1:  vmovdqu       0x2040(%r9), %ymm5
4012ca:  vpand         %ymm4, %ymm0, %ymm6
4012ce:  vpmaddubsw    %ymm5, %ymm6, %ymm6
4012d3:  vpmaddwd      %ymm2, %ymm6, %ymm6
4012d7:  vpand         %ymm1, %ymm4, %ymm4
4012db:  vpmaddubsw    %ymm5, %ymm4, %ymm4
4012e0:  vpmaddwd      %ymm2, %ymm4, %ymm4
4012e4:  vpsubd        %ymm4, %ymm6, %ymm6
4012e8:  vmovdqu       0x60(%r9), %ymm4
4012ee:  vmovdqu       0x2060(%r9), %ymm5
4012f7:  vpand         %ymm4, %ymm0, %ymm7
4012fb:  vpmaddubsw    %ymm5, %ymm7, %ymm7
401300:  vpmaddwd      %ymm2, %ymm7, %ymm7
401304:  vpand         %ymm1, %ymm4, %ymm4
401308:  vpmaddubsw    %ymm5, %ymm4, %ymm4
40130d:  vpmaddwd      %ymm2, %ymm4, %ymm4
401311:  vpsubd        %ymm4, %ymm7, %ymm7
401315:  vphaddd       %ymm7, %ymm6, %ymm4
40131a:  vphaddd       %ymm4, %ymm3, %ymm3
40131f:  vextracti128  $0x1, %ymm3, %xmm4
401325:  vpaddd        %xmm4, %xmm3, %xmm3
401329:  vmovdqu       %xmm3, (%r10)
40132e:  addq          $0x80, %r9
401335:  addq          $0x10, %r10
401339:  cmpq          %r8, %r10
40133c:  jne           0x40125d <.text+0x25d>
401342:  jmp           0x4013ec <.text+0x3ec>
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
# SHA-256 3d3401dd82edd37c6f1cfa3128e8efa98193b37875d8fa565536a2d37cf42345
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
# SHA-256 4d26e01a074cd4bb7cf70ee8c6ab0cd64ae2d7ed83fc912e8f83c1c32d775e04
409d55:  movq          %r14, %r9
409d58:  movq          %r10, %rcx
409d5b:  imull         %esi, %ecx
409d5e:  addq          %rdi, %rcx
409d61:  movq          %rcx, %rax
409d64:  subq          %r8, %rax
409d67:  leaq          (%rcx,%r8), %r11
409d6b:  movl          %r9d, %ebx
409d6e:  leaq          (%rdx,%rbx,4), %rbx
409d72:  leaq          0x40(%r8,%r8), %r12
409d77:  movq          %rbx, %r13
409d7a:  subq          %rax, %r13
409d7d:  addq          $0x1ef, %r12
409d84:  addq          $0x1ef, %r13
409d8b:  movq          $-0xfe00ff, %r14
409d92:  vmovq         %r14, %xmm0
409d97:  vpbroadcastd  %xmm0, %ymm0
409d9c:  movq          $-0x1fd01fe, %r14
409da3:  vmovq         %r14, %xmm1
409da8:  vpbroadcastd  %xmm1, %ymm1
409dad:  leal          0x7c(%r9), %r14d
409db1:  cmpl          $-0x7c, %r9d
409db5:  ja            0x409dc0 <.text+0x8dc0>
409db7:  cmpq          %r12, %r13
409dba:  jae           0x409e4f <.text+0x8e4f>
409dc0:  movq          %rdi, (%rsp)

# Sobel vector path for one row | ftftlc | kernels.cpp
# SHA-256 4d26e01a074cd4bb7cf70ee8c6ab0cd64ae2d7ed83fc912e8f83c1c32d775e04
409e4f:  vmovdqu       0x2(%rax), %ymm2
409e54:  vmovdqu       (%r11), %ymm3
409e59:  vpunpcklbw    %ymm3, %ymm2, %ymm4
409e5d:  vpmaddubsw    %ymm0, %ymm4, %ymm4
409e62:  vpunpckhbw    %ymm3, %ymm2, %ymm2
409e66:  vpmaddubsw    %ymm0, %ymm2, %ymm2
409e6b:  vmovdqu       0x2(%r11), %ymm3
409e71:  vmovdqu       (%rax), %ymm5
409e75:  vpunpcklbw    %ymm5, %ymm3, %ymm6
409e79:  vpmaddubsw    %ymm0, %ymm6, %ymm6
409e7e:  vpunpckhbw    %ymm5, %ymm3, %ymm3
409e82:  vpmaddubsw    %ymm0, %ymm3, %ymm3
409e87:  vmovdqu       0x2(%rcx), %ymm5
409e8c:  vmovdqu       (%rcx), %ymm7
409e90:  vpunpcklbw    %ymm7, %ymm5, %ymm8
409e94:  vpmaddubsw    %ymm1, %ymm8, %ymm8
409e99:  vpunpckhbw    %ymm7, %ymm5, %ymm5
409e9d:  vpmaddubsw    %ymm1, %ymm5, %ymm5
409ea2:  vmovdqu       0x1(%r11), %ymm7
409ea8:  vmovdqu       0x1(%rax), %ymm9
409ead:  vpunpcklbw    %ymm9, %ymm7, %ymm10
409eb2:  vpmaddubsw    %ymm1, %ymm10, %ymm10
409eb7:  vpunpckhbw    %ymm9, %ymm7, %ymm7
409ebc:  vpmaddubsw    %ymm1, %ymm7, %ymm7
409ec1:  vpaddw        %ymm6, %ymm4, %ymm9
409ec5:  vpaddw        %ymm8, %ymm9, %ymm9
409eca:  vpaddw        %ymm10, %ymm6, %ymm6
409ecf:  vpsubw        %ymm4, %ymm6, %ymm6
409ed3:  vpunpcklwd    %ymm6, %ymm9, %ymm4
409ed7:  vextracti128  $0x1, %ymm4, %xmm8
409edd:  vpmovsxwd     %xmm8, %ymm8
409ee2:  vmovdqu       %ymm8, 0x80(%rbx)
409eea:  vpmovsxwd     %xmm4, %ymm4
409eef:  vmovdqu       %ymm4, (%rbx)
409ef3:  vpunpckhwd    %ymm6, %ymm9, %ymm4
409ef7:  vextracti128  $0x1, %ymm4, %xmm6
409efd:  vpmovsxwd     %xmm6, %ymm6
409f02:  vmovdqu       %ymm6, 0xa0(%rbx)
409f0a:  vpmovsxwd     %xmm4, %ymm4
409f0f:  vmovdqu       %ymm4, 0x20(%rbx)
409f14:  vpaddw        %ymm3, %ymm2, %ymm4
409f18:  vpaddw        %ymm5, %ymm4, %ymm4
409f1c:  vpaddw        %ymm7, %ymm3, %ymm3
409f20:  vpsubw        %ymm2, %ymm3, %ymm3
409f24:  vpunpcklwd    %ymm3, %ymm4, %ymm2
409f28:  vextracti128  $0x1, %ymm2, %xmm5
409f2e:  vpmovsxwd     %xmm5, %ymm5
409f33:  vmovdqu       %ymm5, 0xc0(%rbx)
409f3b:  vpmovsxwd     %xmm2, %ymm2
409f40:  vmovdqu       %ymm2, 0x40(%rbx)
409f45:  vpunpckhwd    %ymm3, %ymm4, %ymm2
409f49:  vextracti128  $0x1, %ymm2, %xmm3
409f4f:  vpmovsxwd     %xmm3, %ymm3
409f54:  vmovdqu       %ymm3, 0xe0(%rbx)
409f5c:  vpmovsxwd     %xmm2, %ymm2
409f61:  vmovdqu       %ymm2, 0x60(%rbx)
409f66:  vmovdqu       0x20(%rax), %ymm2
409f6b:  vmovdqu       0x1e(%r11), %ymm3
409f71:  vpunpcklbw    %ymm3, %ymm2, %ymm4
409f75:  vpmaddubsw    %ymm0, %ymm4, %ymm4
409f7a:  vpunpckhbw    %ymm3, %ymm2, %ymm2
409f7e:  vpmaddubsw    %ymm0, %ymm2, %ymm2
409f83:  vmovdqu       0x20(%r11), %ymm3
409f89:  vmovdqu       0x1e(%rax), %ymm5
409f8e:  vpunpcklbw    %ymm5, %ymm3, %ymm6
409f92:  vpmaddubsw    %ymm0, %ymm6, %ymm6
409f97:  vpunpckhbw    %ymm5, %ymm3, %ymm3
409f9b:  vpmaddubsw    %ymm0, %ymm3, %ymm0
409fa0:  vmovdqu       0x20(%rcx), %ymm3
409fa5:  vmovdqu       0x1e(%rcx), %ymm5
409faa:  vpunpcklbw    %ymm5, %ymm3, %ymm7
409fae:  vpmaddubsw    %ymm1, %ymm7, %ymm7
409fb3:  vpunpckhbw    %ymm5, %ymm3, %ymm3
409fb7:  vpmaddubsw    %ymm1, %ymm3, %ymm3
409fbc:  vmovdqu       0x1f(%r11), %ymm5
409fc2:  vmovdqu       0x1f(%rax), %ymm8
409fc7:  vpunpcklbw    %ymm8, %ymm5, %ymm9
409fcc:  vpmaddubsw    %ymm1, %ymm9, %ymm9
409fd1:  vpunpckhbw    %ymm8, %ymm5, %ymm5
409fd6:  vpmaddubsw    %ymm1, %ymm5, %ymm1
409fdb:  vpaddw        %ymm6, %ymm4, %ymm5
409fdf:  vpaddw        %ymm7, %ymm5, %ymm5
409fe3:  vpaddw        %ymm9, %ymm6, %ymm6
409fe8:  vpsubw        %ymm4, %ymm6, %ymm6
409fec:  vpunpcklwd    %ymm6, %ymm5, %ymm4
409ff0:  vextracti128  $0x1, %ymm4, %xmm7
409ff6:  vpmovsxwd     %xmm7, %ymm7
409ffb:  vmovdqu       %ymm7, 0x170(%rbx)
40a003:  vpmovsxwd     %xmm4, %ymm4
40a008:  vmovdqu       %ymm4, 0xf0(%rbx)
40a010:  vpunpckhwd    %ymm6, %ymm5, %ymm4
40a014:  vextracti128  $0x1, %ymm4, %xmm5
40a01a:  vpmovsxwd     %xmm5, %ymm5
40a01f:  vmovdqu       %ymm5, 0x190(%rbx)
40a027:  vpmovsxwd     %xmm4, %ymm4
40a02c:  vmovdqu       %ymm4, 0x110(%rbx)
40a034:  vpaddw        %ymm0, %ymm2, %ymm4
40a038:  vpaddw        %ymm3, %ymm4, %ymm4
40a03c:  vpaddw        %ymm1, %ymm0, %ymm0
40a040:  vpsubw        %ymm2, %ymm0, %ymm0
40a044:  vpunpcklwd    %ymm0, %ymm4, %ymm1
40a048:  vextracti128  $0x1, %ymm1, %xmm2
40a04e:  vpmovsxwd     %xmm2, %ymm2
40a053:  vmovdqu       %ymm2, 0x1b0(%rbx)
40a05b:  vpmovsxwd     %xmm1, %ymm1
40a060:  vmovdqu       %ymm1, 0x130(%rbx)
40a068:  vpunpckhwd    %ymm0, %ymm4, %ymm0
40a06c:  vextracti128  $0x1, %ymm0, %xmm1
40a072:  vpmovsxwd     %xmm1, %ymm1
40a077:  vmovdqu       %ymm1, 0x1d0(%rbx)
40a07f:  vpmovsxwd     %xmm0, %ymm0
40a084:  vmovdqu       %ymm0, 0x150(%rbx)
40a08c:  addl          $0x1, %r10d
40a090:  cmpl          $0x3f, %r10d
40a094:  jb            0x409d55 <.text+0x8d55>

# URI escape main loop | ftftlc | kernels.c
# SHA-256 7d5aa7c1c1bbace448e6219c8055adaf49bae3c175131854ab74b0759a0d681b
40a092:  movzbl        (%rcx), %r11d
40a096:  movl          0x40f488(,%r11,4), %r11d
40a09e:  movzbl        0x1(%rcx), %ebx
40a0a2:  movl          0x40f488(,%rbx,4), %ebx
40a0a9:  movzbl        0x2(%rcx), %r12d
40a0ae:  movl          0x40f488(,%r12,4), %r12d
40a0b6:  movzbl        0x3(%rcx), %r13d
40a0bb:  movl          0x40f488(,%r13,4), %r13d
40a0c3:  leal          (%r11,%rbx), %r14d
40a0c7:  shrl          $0x18, %r14d
40a0cb:  movl          %r11d, (%r8,%rax)
40a0cf:  shrl          $0x18, %r11d
40a0d3:  addl          %eax, %r11d
40a0d6:  movl          %ebx, (%r8,%r11)
40a0da:  addl          %r14d, %eax
40a0dd:  leal          (%r12,%r13), %r11d
40a0e1:  shrl          $0x18, %r11d
40a0e5:  movl          %r12d, (%r8,%rax)
40a0e9:  shrl          $0x18, %r12d
40a0ed:  leal          (%rax,%r12), %ebx
40a0f1:  movl          %r13d, (%r8,%rbx)
40a0f5:  addl          %r11d, %eax
40a0f8:  movzbl        0x4(%rcx), %r11d
40a0fd:  movl          0x40f488(,%r11,4), %r11d
40a105:  movzbl        0x5(%rcx), %ebx
40a109:  movl          0x40f488(,%rbx,4), %ebx
40a110:  movzbl        0x6(%rcx), %r12d
40a115:  movl          0x40f488(,%r12,4), %r12d
40a11d:  movzbl        0x7(%rcx), %r13d
40a122:  movl          0x40f488(,%r13,4), %r13d
40a12a:  leal          (%r11,%rbx), %r14d
40a12e:  shrl          $0x18, %r14d
40a132:  movl          %r11d, (%r8,%rax)
40a136:  shrl          $0x18, %r11d
40a13a:  addl          %eax, %r11d
40a13d:  movl          %ebx, (%r8,%r11)
40a141:  addl          %r14d, %eax
40a144:  leal          (%r12,%r13), %r11d
40a148:  shrl          $0x18, %r11d
40a14c:  movl          %r12d, (%r8,%rax)
40a150:  shrl          $0x18, %r12d
40a154:  leal          (%rax,%r12), %ebx
40a158:  movl          %r13d, (%r8,%rbx)
40a15c:  addl          %r11d, %eax
40a15f:  movzbl        0x8(%rcx), %r11d
40a164:  movl          0x40f488(,%r11,4), %r11d
40a16c:  movzbl        0x9(%rcx), %ebx
40a170:  movl          0x40f488(,%rbx,4), %ebx
40a177:  movzbl        0xa(%rcx), %r12d
40a17c:  movl          0x40f488(,%r12,4), %r12d
40a184:  movzbl        0xb(%rcx), %r13d
40a189:  movl          0x40f488(,%r13,4), %r13d
40a191:  leal          (%r11,%rbx), %r14d
40a195:  shrl          $0x18, %r14d
40a199:  movl          %r11d, (%r8,%rax)
40a19d:  shrl          $0x18, %r11d
40a1a1:  addl          %eax, %r11d
40a1a4:  movl          %ebx, (%r8,%r11)
40a1a8:  addl          %r14d, %eax
40a1ab:  leal          (%r12,%r13), %r11d
40a1af:  shrl          $0x18, %r11d
40a1b3:  movl          %r12d, (%r8,%rax)
40a1b7:  shrl          $0x18, %r12d
40a1bb:  leal          (%rax,%r12), %ebx
40a1bf:  movl          %r13d, (%r8,%rbx)
40a1c3:  addl          %r11d, %eax
40a1c6:  movzbl        0xc(%rcx), %r11d
40a1cb:  movl          0x40f488(,%r11,4), %r11d
40a1d3:  movzbl        0xd(%rcx), %ebx
40a1d7:  movl          0x40f488(,%rbx,4), %ebx
40a1de:  movzbl        0xe(%rcx), %r12d
40a1e3:  movl          0x40f488(,%r12,4), %r12d
40a1eb:  movzbl        0xf(%rcx), %r13d
40a1f0:  movl          0x40f488(,%r13,4), %r13d
40a1f8:  leal          (%r11,%rbx), %r14d
40a1fc:  shrl          $0x18, %r14d
40a200:  movl          %r11d, (%r8,%rax)
40a204:  shrl          $0x18, %r11d
40a208:  addl          %eax, %r11d
40a20b:  movl          %ebx, (%r8,%r11)
40a20f:  addl          %r14d, %eax
40a212:  leal          (%r12,%r13), %r11d
40a216:  shrl          $0x18, %r11d
40a21a:  movl          %r12d, (%r8,%rax)
40a21e:  shrl          $0x18, %r12d
40a222:  leal          (%rax,%r12), %ebx
40a226:  movl          %r13d, (%r8,%rbx)
40a22a:  addl          %r11d, %eax
40a22d:  addq          $0x10, %rcx
40a231:  cmpq          %r10, %rcx
40a234:  jne           0x40a092 <.text+0x9092>

# Additional Q8 run | fallback | -O3 -mno-avxvnni
# SHA-256 ab4b0a32cffbc0eb06bfd50144ab46d7364b5d8aafa88cf8378d8cfecde62939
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

# Additional Q8 run | clang | -O3 -mavx2 -mbmi2 -mavxvnni
# SHA-256 c5325f09d4d8b1a2bcab3ee1af30b258d402d2e96016d9e164eba22bfbf2e709
0000000140001520  <_ZL2q8PKhjPj>:
140001520:  leal          -0x101(%rdx), %r9d
140001527:  xorl          %eax, %eax
140001529:  cmpl          $0xffffff00, %r9d
140001530:  jb            0x14000159a <_ZL2q8PKhjPj+0x7a>
140001532:  movl          %edx, %eax
140001534:  shlq          $0x2, %rax
140001538:  xorl          %r9d, %r9d
14000153b:  nopl          (%rax,%rax)
140001540:  vpmovsxbw     0x10(%rcx,%r9,8), %ymm0
140001547:  vpmovsxbw     (%rcx,%r9,8), %ymm1
14000154d:  vpmovsxbw     0x2010(%rcx,%r9,8), %ymm2
140001557:  vpmovsxbw     0x2000(%rcx,%r9,8), %ymm3
140001561:  vpmaddwd      %ymm0, %ymm2, %ymm0
140001565:  vpmaddwd      %ymm1, %ymm3, %ymm1
140001569:  vpaddd        %ymm0, %ymm1, %ymm0
14000156d:  vextracti128  $0x1, %ymm0, %xmm1
140001573:  vpaddd        %xmm1, %xmm0, %xmm0
140001577:  vpshufd       $0xee, %xmm0, %xmm1
14000157c:  vpaddd        %xmm1, %xmm0, %xmm0
140001580:  vpshufd       $0x55, %xmm0, %xmm1
140001585:  vpaddd        %xmm1, %xmm0, %xmm0
140001589:  vmovd         %xmm0, (%r8,%r9)
14000158f:  addq          $0x4, %r9
140001593:  cmpq          %r9, %rax
140001596:  jne           0x140001540 <_ZL2q8PKhjPj+0x20>
140001598:  movl          %edx, %eax
14000159a:  vzeroupper
14000159d:  retq

# Additional Q8 run | gcc | -O3 -mavx2 -mbmi2 -mavxvnni
# SHA-256 76b35ea275d57fda3f9622035664eee1efc121674d60094958a4bee8e5978a19
0000000140001490  <_ZL2q8PKhjPj>:
140001490:  leal          -0x1(%rdx), %eax
140001493:  cmpl          $0xff, %eax
140001498:  ja            0x140001527 <_ZL2q8PKhjPj+0x97>
14000149e:  movl          %edx, %eax
1400014a0:  shlq          $0x5, %rax
1400014a4:  addq          %rcx, %rax
1400014a7:  nopw          (%rax,%rax)
1400014b0:  vmovdqu       0x2000(%rcx), %ymm1
1400014b8:  vmovdqu       (%rcx), %ymm0
1400014bc:  addq          $0x20, %rcx
1400014c0:  addq          $0x4, %r8
1400014c4:  vpmovsxbw     %xmm1, %ymm5
1400014c9:  vextracti128  $0x1, %ymm1, %xmm1
1400014cf:  vpmovsxbw     %xmm0, %ymm3
1400014d4:  vpmovsxbw     %xmm1, %ymm2
1400014d9:  vextracti128  $0x1, %ymm0, %xmm0
1400014df:  vpxor         %xmm1, %xmm1, %xmm1
1400014e3:  vpdpwssd      %ymm5, %ymm3, %ymm1
1400014e8:  vpmovsxbw     %xmm0, %ymm0
1400014ed:  vpxor         %xmm3, %xmm3, %xmm3
1400014f1:  vpdpwssd      %ymm2, %ymm0, %ymm3
1400014f6:  vpaddd        %ymm3, %ymm1, %ymm1
1400014fa:  vextracti128  $0x1, %ymm1, %xmm0
140001500:  vpaddd        %xmm1, %xmm0, %xmm0
140001504:  vpsrldq       $0x8, %xmm0, %xmm1
140001509:  vpaddd        %xmm1, %xmm0, %xmm0
14000150d:  vpsrldq       $0x4, %xmm0, %xmm1
140001512:  vpaddd        %xmm1, %xmm0, %xmm0
140001516:  vmovd         %xmm0, -0x4(%r8)
14000151c:  cmpq          %rcx, %rax
14000151f:  jne           0x1400014b0 <_ZL2q8PKhjPj+0x20>
140001521:  movl          %edx, %eax
140001523:  vzeroupper
140001526:  retq
140001527:  xorl          %edx, %edx
140001529:  movl          %edx, %eax
14000152b:  retq
