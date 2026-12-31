# Q8, four signed products of 32-byte blocks (kernels.cpp)
401202:  vmovdqu       (%r9), %ymm3
401207:  vmovdqu       0x2000(%r9), %ymm4
401210:  vpand         %ymm3, %ymm0, %ymm5
401214:  vpmaddubsw    %ymm4, %ymm5, %ymm5
401219:  vpmaddwd      %ymm2, %ymm5, %ymm5
40121d:  vpand         %ymm1, %ymm3, %ymm3
401221:  vpmaddubsw    %ymm4, %ymm3, %ymm3
401226:  vpmaddwd      %ymm2, %ymm3, %ymm3
40122a:  vpsubd        %ymm3, %ymm5, %ymm5
40122e:  vmovdqu       0x20(%r9), %ymm3
401234:  vmovdqu       0x2020(%r9), %ymm4
40123d:  vpand         %ymm3, %ymm0, %ymm6
401241:  vpmaddubsw    %ymm4, %ymm6, %ymm6
401246:  vpmaddwd      %ymm2, %ymm6, %ymm6
40124a:  vpand         %ymm1, %ymm3, %ymm3
40124e:  vpmaddubsw    %ymm4, %ymm3, %ymm3
401253:  vpmaddwd      %ymm2, %ymm3, %ymm3
401257:  vpsubd        %ymm3, %ymm6, %ymm6
40125b:  vphaddd       %ymm6, %ymm5, %ymm3
401260:  vmovdqu       0x40(%r9), %ymm4
401266:  vmovdqu       0x2040(%r9), %ymm5
40126f:  vpand         %ymm4, %ymm0, %ymm6
401273:  vpmaddubsw    %ymm5, %ymm6, %ymm6
401278:  vpmaddwd      %ymm2, %ymm6, %ymm6
40127c:  vpand         %ymm1, %ymm4, %ymm4
401280:  vpmaddubsw    %ymm5, %ymm4, %ymm4
401285:  vpmaddwd      %ymm2, %ymm4, %ymm4
401289:  vpsubd        %ymm4, %ymm6, %ymm6
40128d:  vmovdqu       0x60(%r9), %ymm4
401293:  vmovdqu       0x2060(%r9), %ymm5
40129c:  vpand         %ymm4, %ymm0, %ymm7
4012a0:  vpmaddubsw    %ymm5, %ymm7, %ymm7
4012a5:  vpmaddwd      %ymm2, %ymm7, %ymm7
4012a9:  vpand         %ymm1, %ymm4, %ymm4
4012ad:  vpmaddubsw    %ymm5, %ymm4, %ymm4
4012b2:  vpmaddwd      %ymm2, %ymm4, %ymm4
4012b6:  vpsubd        %ymm4, %ymm7, %ymm7
4012ba:  vphaddd       %ymm7, %ymm6, %ymm4
4012bf:  vphaddd       %ymm4, %ymm3, %ymm3
4012c4:  vextracti128  $0x1, %ymm3, %xmm4
4012ca:  vpaddd        %xmm4, %xmm3, %xmm3
4012ce:  vmovdqu       %xmm3, (%r10)
4012d3:  addq          $0x80, %r9
4012da:  addq          $0x10, %r10
4012de:  cmpq          %r8, %r10
4012e1:  jne           0x401202 <.text+0x202>

# Sobel, first 16 output pairs (kernels.cpp)
409db5:  vpmovzxbw     0x2(%rax), %ymm0
409dbb:  vpmovzxbw     (%r11), %ymm1
409dc0:  vpsubw        %ymm1, %ymm0, %ymm0
409dc4:  vpmovzxbw     0x2(%r11), %ymm1
409dca:  vpmovzxbw     (%rax), %ymm2
409dcf:  vpsubw        %ymm2, %ymm1, %ymm1
409dd3:  vpmovzxbw     0x2(%rcx), %ymm2
409dd9:  vpmovzxbw     (%rcx), %ymm3
409dde:  vpsubw        %ymm3, %ymm2, %ymm2
409de2:  vpmovzxbw     0x1(%r11), %ymm3
409de8:  vpmovzxbw     0x1(%rax), %ymm4
409dee:  vpsubw        %ymm4, %ymm3, %ymm3
409df2:  vpaddw        %ymm1, %ymm0, %ymm4
409df6:  vpsllw        $0x1, %ymm2, %ymm2
409dfb:  vpaddw        %ymm2, %ymm4, %ymm4
409dff:  vpsllw        $0x1, %ymm3, %ymm3
409e04:  vpaddw        %ymm3, %ymm1, %ymm1
409e08:  vpsubw        %ymm0, %ymm1, %ymm1
409e0c:  vpunpcklwd    %ymm1, %ymm4, %ymm0
409e10:  vextracti128  $0x1, %ymm0, %xmm2
409e16:  vpmovsxwd     %xmm2, %ymm2
409e1b:  vmovdqu       %ymm2, 0x40(%rbx)
409e20:  vpmovsxwd     %xmm0, %ymm0
409e25:  vmovdqu       %ymm0, (%rbx)
409e29:  vpunpckhwd    %ymm1, %ymm4, %ymm0
409e2d:  vextracti128  $0x1, %ymm0, %xmm1
409e33:  vpmovsxwd     %xmm1, %ymm1
409e38:  vmovdqu       %ymm1, 0x60(%rbx)
409e3d:  vpmovsxwd     %xmm0, %ymm0
409e42:  vmovdqu       %ymm0, 0x20(%rbx)

# Byte expansion, four inputs (kernels.c)
40a087:  movzbl        (%rdi,%r10), %eax
40a08c:  movl          0x40f488(,%rax,4), %eax
40a093:  movzbl        0x1(%rdi,%r10), %r11d
40a099:  movl          0x40f488(,%r11,4), %r11d
40a0a1:  movzbl        0x2(%rdi,%r10), %ebx
40a0a7:  movl          0x40f488(,%rbx,4), %ebx
40a0ae:  movzbl        0x3(%rdi,%r10), %r12d
40a0b4:  movl          0x40f488(,%r12,4), %r12d
40a0bc:  movl          %eax, (%r8,%rcx)
40a0c0:  shrl          $0x18, %eax
40a0c3:  addl          %eax, %ecx
40a0c5:  movl          %r11d, (%r8,%rcx)
40a0c9:  shrl          $0x18, %r11d
40a0cd:  addl          %r11d, %ecx
40a0d0:  movl          %ebx, (%r8,%rcx)
40a0d4:  shrl          $0x18, %ebx
40a0d7:  addl          %ebx, %ecx
40a0d9:  movl          %r12d, (%r8,%rcx)
40a0dd:  shrl          $0x18, %r12d
40a0e1:  addl          %r12d, %ecx
40a0e4:  addq          $0x4, %r10
40a0e8:  movq          %r10, %rax
40a0eb:  cmpq          %r9, %r10
40a0ee:  jne           0x40a087 <.text+0x9087>
