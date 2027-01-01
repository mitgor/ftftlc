# Windows x64, -O3, llvm-objdump -d --no-show-raw-insn, AT&T syntax.
# Addresses preserved. Instruction annotations omitted. Each block is contiguous.

# FTFTLC, 78336 bytes, SHA-256 45665899282fbf80e7da28e41df6297a24d66ddbd3aa79574754c3cc23082427

# composite main loop
40aa73: movl %r10d, %ecx
40aa76: vmovdqu (%rdi,%rcx,4), %ymm6
40aa7b: vmovdqu (%r8,%rcx,4), %ymm7
40aa81: vpunpcklbw %ymm7, %ymm6, %ymm8
40aa85: vpshufb %ymm0, %ymm8, %ymm9
40aa8a: vpxor %ymm1, %ymm9, %ymm9
40aa8e: vpxor %ymm2, %ymm8, %ymm8
40aa92: vpmaddubsw %ymm8, %ymm9, %ymm8
40aa97: vpxor %ymm3, %ymm8, %ymm8
40aa9b: vpmulhuw %ymm4, %ymm8, %ymm8
40aa9f: vpunpckhbw %ymm7, %ymm6, %ymm6
40aaa3: vpshufb %ymm0, %ymm6, %ymm7
40aaa8: vpxor %ymm1, %ymm7, %ymm7
40aaac: vpxor %ymm2, %ymm6, %ymm6
40aab0: vpmaddubsw %ymm6, %ymm7, %ymm6
40aab5: vpxor %ymm3, %ymm6, %ymm6
40aab9: vpmulhuw %ymm4, %ymm6, %ymm6
40aabd: vpackuswb %ymm6, %ymm8, %ymm6
40aac1: vpor %ymm5, %ymm6, %ymm6
40aac5: vmovdqu %ymm6, (%rdx,%rcx,4)
40aaca: addl $0x8, %r10d
40aace: cmpl %r9d, %r10d
40aad1: jb 0x40aa73 <.text+0x9a73>

# lookup
40b000: testl %esi, %esi
40b002: jbe 0x40b03c <.text+0xa03c>
40b004: xorl %r8d, %r8d
40b007: leal 0x800(%r8), %r9d
40b00e: movl (%rdi,%r9,4), %r9d
40b012: imull $0x9e3779b1, %r9d, %r10d
40b019: shrl $0x16, %r10d
40b01d: movl (%rdi,%r10,8), %ecx
40b021: cmpl %r9d, %ecx
40b024: je 0x40b02a <.text+0xa02a>
40b026: testl %ecx, %ecx
40b028: jne 0x40b040 <.text+0xa040>
40b02a: movl 0x4(%rdi,%r10,8), %r9d
40b02f: movl %r9d, (%rdx,%r8,4)
40b033: addl $0x1, %r8d
40b037: cmpl %esi, %r8d
40b03a: jb 0x40b007 <.text+0xa007>
40b03c: movq %rsi, %rax
40b03f: retq
40b040: leal 0x1(%r10), %ecx
40b044: andl $0x3ff, %ecx
40b04a: movl (%rdi,%rcx,8), %eax
40b04d: testl %eax, %eax
40b04f: jne 0x40b056 <.text+0xa056>
40b051: movq %rcx, %r10
40b054: jmp 0x40b02a <.text+0xa02a>
40b056: cmpl %r9d, %eax
40b059: jne 0x40b060 <.text+0xa060>
40b05b: movq %rcx, %r10
40b05e: jmp 0x40b02a <.text+0xa02a>
40b060: leal 0x2(%r10), %ecx
40b064: andl $0x3ff, %ecx
40b06a: movl (%rdi,%rcx,8), %eax
40b06d: testl %eax, %eax
40b06f: jne 0x40b076 <.text+0xa076>
40b071: movq %rcx, %r10
40b074: jmp 0x40b02a <.text+0xa02a>
40b076: cmpl %r9d, %eax
40b079: jne 0x40b080 <.text+0xa080>
40b07b: movq %rcx, %r10
40b07e: jmp 0x40b02a <.text+0xa02a>
40b080: leal 0x3(%r10), %ecx
40b084: andl $0x3ff, %ecx
40b08a: movl (%rdi,%rcx,8), %eax
40b08d: testl %eax, %eax
40b08f: jne 0x40b096 <.text+0xa096>
40b091: movq %rcx, %r10
40b094: jmp 0x40b02a <.text+0xa02a>
40b096: cmpl %r9d, %eax
40b099: jne 0x40b0a0 <.text+0xa0a0>
40b09b: movq %rcx, %r10
40b09e: jmp 0x40b02a <.text+0xa02a>
40b0a0: addl $0x4, %r10d
40b0a4: andl $0x3ff, %r10d
40b0ab: movl (%rdi,%r10,8), %ecx
40b0af: testl %ecx, %ecx
40b0b1: je 0x40b02a <.text+0xa02a>
40b0b7: cmpl %r9d, %ecx
40b0ba: jne 0x40b040 <.text+0xa040>
40b0bc: jmp 0x40b02a <.text+0xa02a>

# FTFTLC PR #17, 77312 bytes, SHA-256 ff58c696492d3e359fb06262cd1a70a723b9db6303a895e4406f1fb100212c3f

# composite main loop
40aa14: movl %r10d, %ecx
40aa17: vmovdqu (%rdi,%rcx,4), %xmm3
40aa1c: vmovdqu (%r8,%rcx,4), %xmm4
40aa22: vpsrld $0x18, %xmm3, %xmm5
40aa27: vpslld $0x10, %xmm5, %xmm6
40aa2c: vpor %xmm6, %xmm5, %xmm5
40aa30: vpxor %xmm0, %xmm5, %xmm6
40aa34: vpand %xmm0, %xmm3, %xmm7
40aa38: vpmullw %xmm5, %xmm7, %xmm7
40aa3c: vpand %xmm4, %xmm0, %xmm8
40aa40: vpmullw %xmm6, %xmm8, %xmm8
40aa44: vpaddw %xmm8, %xmm7, %xmm7
40aa49: vpaddw %xmm1, %xmm7, %xmm7
40aa4d: vpsrlw $0x8, %xmm3, %xmm3
40aa52: vpmullw %xmm5, %xmm3, %xmm3
40aa56: vpsrlw $0x8, %xmm4, %xmm4
40aa5b: vpmullw %xmm6, %xmm4, %xmm4
40aa5f: vpaddw %xmm4, %xmm3, %xmm3
40aa63: vpaddw %xmm1, %xmm3, %xmm3
40aa67: vpsrlw $0x8, %xmm3, %xmm4
40aa6c: vpsrlw $0x8, %xmm7, %xmm5
40aa71: vpaddw %xmm4, %xmm3, %xmm3
40aa75: vpaddw %xmm5, %xmm7, %xmm7
40aa79: vpsrlw $0x8, %xmm3, %xmm3
40aa7e: vpsrlw $0x8, %xmm7, %xmm7
40aa83: vpsllw $0x8, %xmm3, %xmm3
40aa88: vpor %xmm3, %xmm7, %xmm7
40aa8c: vpor %xmm2, %xmm7, %xmm7
40aa90: vmovdqu %xmm7, (%rdx,%rcx,4)
40aa95: addl $0x4, %r10d
40aa99: cmpl %r9d, %r10d
40aa9c: jb 0x40aa14 <.text+0x9a14>

# lookup
40afc0: testl %esi, %esi
40afc2: jbe 0x40afff <.text+0x9fff>
40afc4: xorl %r8d, %r8d
40afc7: leal 0x800(%r8), %r9d
40afce: movl (%rdi,%r9,4), %r9d
40afd2: imull $0x9e3779b1, %r9d, %r10d
40afd9: shrl $0x16, %r10d
40afdd: movl (%rdi,%r10,8), %ecx
40afe1: cmpl %r9d, %ecx
40afe4: je 0x40afea <.text+0x9fea>
40afe6: testl %ecx, %ecx
40afe8: jne 0x40b003 <.text+0xa003>
40afea: movl 0x4(%rdi,%r10,8), %r9d
40afef: movl %r8d, %r10d
40aff2: movl %r9d, (%rdx,%r10,4)
40aff6: addl $0x1, %r8d
40affa: cmpl %esi, %r8d
40affd: jb 0x40afc7 <.text+0x9fc7>
40afff: movq %rsi, %rax
40b002: retq
40b003: addl $0x1, %r10d
40b007: andl $0x3ff, %r10d
40b00e: movl (%rdi,%r10,8), %ecx
40b012: testl %ecx, %ecx
40b014: je 0x40afea <.text+0x9fea>
40b016: cmpl %r9d, %ecx
40b019: je 0x40afea <.text+0x9fea>
40b01b: addl $0x1, %r10d
40b01f: andl $0x3ff, %r10d
40b026: movl (%rdi,%r10,8), %ecx
40b02a: testl %ecx, %ecx
40b02c: je 0x40afea <.text+0x9fea>
40b02e: cmpl %r9d, %ecx
40b031: je 0x40afea <.text+0x9fea>
40b033: addl $0x1, %r10d
40b037: andl $0x3ff, %r10d
40b03e: movl (%rdi,%r10,8), %ecx
40b042: testl %ecx, %ecx
40b044: je 0x40afea <.text+0x9fea>
40b046: cmpl %r9d, %ecx
40b049: jne 0x40b003 <.text+0xa003>
40b04b: jmp 0x40afea <.text+0x9fea>

# FTLC, 66048 bytes, SHA-256 e4c45520708c52d5ea6c7422a77e5e132e09258f328932f3a19bcf162aa1df29

# composite main loop
40a350: movl %r8d, %r9d
40a353: movl (%rdi,%r9,4), %r10d
40a357: leal (%r8,%rsi), %ecx
40a35b: movl (%rdi,%rcx,4), %ecx
40a35e: movq %r10, %rax
40a361: shrl $0x18, %eax
40a364: movl $0xff, %r11d
40a36a: subl %eax, %r11d
40a36d: movzbl %r10b, %ebx
40a371: movzbl %cl, %r12d
40a375: imull %eax, %ebx
40a378: imull %r11d, %r12d
40a37c: leal 0x80(%rbx,%r12), %ebx
40a384: movq %r10, %r12
40a387: shrl $0x8, %r12d
40a38b: movq %rcx, %r13
40a38e: shrl $0x8, %r13d
40a392: movzbl %r12b, %r12d
40a396: movzbl %r13b, %r13d
40a39a: imull %eax, %r12d
40a39e: imull %r11d, %r13d
40a3a2: leal 0x80(%r12,%r13), %r12d
40a3aa: movq %rbx, %r13
40a3ad: shrl $0x8, %r13d
40a3b1: addl %r13d, %ebx
40a3b4: movq %r12, %r13
40a3b7: shrl $0x8, %r13d
40a3bb: shrl $0x8, %ebx
40a3be: addl %r13d, %r12d
40a3c1: orl $0xff000000, %ebx
40a3c7: andl $0xffffff00, %r12d
40a3ce: orl %r12d, %ebx
40a3d1: shrl $0x10, %r10d
40a3d5: shrl $0x10, %ecx
40a3d8: movzbl %r10b, %r10d
40a3dc: movzbl %cl, %ecx
40a3df: imull %eax, %r10d
40a3e3: imull %r11d, %ecx
40a3e7: leal 0x80(%r10,%rcx), %r10d
40a3ef: movq %r10, %rcx
40a3f2: shrl $0x8, %ecx
40a3f5: addl %ecx, %r10d
40a3f8: shrl $0x8, %r10d
40a3fc: shll $0x10, %r10d
40a400: orl %r10d, %ebx
40a403: movl %ebx, (%rdx,%r9,4)
40a407: addl $0x1, %r8d
40a40b: cmpl %esi, %r8d
40a40e: jb 0x40a350 <.text+0x9350>

# lookup
40a540: testl %esi, %esi
40a542: jbe 0x40a5b6 <.text+0x95b6>
40a544: xorl %r8d, %r8d
40a547: leal 0x800(%r8), %r9d
40a54e: movl (%rdi,%r9,4), %r9d
40a552: imull $0x9e3779b1, %r9d, %r10d
40a559: shrl $0x16, %r10d
40a55d: movl %r10d, %ecx
40a560: shlq %rcx
40a563: movl (%rdi,%rcx,4), %ecx
40a566: testl %ecx, %ecx
40a568: je 0x40a59d <.text+0x959d>
40a56a: cmpl %r9d, %ecx
40a56d: je 0x40a59d <.text+0x959d>
40a56f: jmp 0x40a580 <.text+0x9580>
40a571: int3
40a572: int3
40a573: int3
40a574: int3
40a575: int3
40a576: int3
40a577: int3
40a578: int3
40a579: int3
40a57a: int3
40a57b: int3
40a57c: int3
40a57d: int3
40a57e: int3
40a57f: int3
40a580: addl $0x1, %r10d
40a584: andl $0x3ff, %r10d
40a58b: movl %r10d, %ecx
40a58e: shlq %rcx
40a591: movl (%rdi,%rcx,4), %ecx
40a594: testl %ecx, %ecx
40a596: je 0x40a59d <.text+0x959d>
40a598: cmpl %r9d, %ecx
40a59b: jne 0x40a580 <.text+0x9580>
40a59d: leal 0x1(%r10,%r10), %r9d
40a5a2: movl (%rdi,%r9,4), %r9d
40a5a6: movl %r8d, %r10d
40a5a9: movl %r9d, (%rdx,%r10,4)
40a5ad: addl $0x1, %r8d
40a5b1: cmpl %esi, %r8d
40a5b4: jb 0x40a547 <.text+0x9547>
40a5b6: movq %rsi, %rax
40a5b9: retq

# Clang, 70144 bytes, SHA-256 23a75afa0b5073f88151144028027c0f408b52ea7d272ac88fb5aad45abce783

# composite main loop
1400032b0: movdqu (%rcx,%r10,4), %xmm7
1400032b6: leal (%r11,%r10), %edx
1400032ba: movdqu (%rcx,%rdx,4), %xmm8
1400032c0: movdqa %xmm7, %xmm9
1400032c5: psrld $0x18, %xmm9
1400032cb: movdqa %xmm9, %xmm6
1400032d0: pxor %xmm0, %xmm6
1400032d4: packssdw %xmm6, %xmm6
1400032d8: pshuflw $0xe8, %xmm7, %xmm10
1400032de: pshufhw $0xe8, %xmm10, %xmm10
1400032e4: pand %xmm1, %xmm10
1400032e9: pshufd $0xe8, %xmm10, %xmm10
1400032ef: pshuflw $0xe8, %xmm8, %xmm11
1400032f5: pshufhw $0xe8, %xmm11, %xmm11
1400032fb: pand %xmm1, %xmm11
140003300: pshufd $0xe8, %xmm11, %xmm11
140003306: punpcklwd %xmm10, %xmm11
14000330b: packssdw %xmm9, %xmm9
140003310: punpcklwd %xmm9, %xmm6
140003315: pmaddwd %xmm6, %xmm11
14000331a: paddd %xmm2, %xmm11
14000331f: movdqa %xmm11, %xmm10
140003324: psrld $0x8, %xmm10
14000332a: paddd %xmm11, %xmm10
14000332f: psrld $0x8, %xmm10
140003335: movdqa %xmm7, %xmm9
14000333a: psrld $0x8, %xmm9
140003340: movdqa %xmm8, %xmm11
140003345: psrld $0x8, %xmm11
14000334b: pshuflw $0xe8, %xmm9, %xmm9
140003351: pshufhw $0xe8, %xmm9, %xmm9
140003357: pand %xmm1, %xmm9
14000335c: pshufd $0xe8, %xmm9, %xmm9
140003362: pshuflw $0xe8, %xmm11, %xmm11
140003368: pshufhw $0xe8, %xmm11, %xmm11
14000336e: pand %xmm1, %xmm11
140003373: pshufd $0xe8, %xmm11, %xmm11
140003379: punpcklwd %xmm9, %xmm11
14000337e: pmaddwd %xmm6, %xmm11
140003383: paddd %xmm2, %xmm11
140003388: movdqa %xmm11, %xmm9
14000338d: psrld $0x8, %xmm9
140003393: paddd %xmm11, %xmm9
140003398: pand %xmm3, %xmm9
14000339d: por %xmm10, %xmm9
1400033a2: psrld $0x10, %xmm7
1400033a7: psrld $0x10, %xmm8
1400033ad: pshuflw $0xe8, %xmm7, %xmm7
1400033b2: pshufhw $0xe8, %xmm7, %xmm7
1400033b7: pand %xmm1, %xmm7
1400033bb: pshufd $0xe8, %xmm7, %xmm7
1400033c0: pshuflw $0xe8, %xmm8, %xmm8
1400033c6: pshufhw $0xe8, %xmm8, %xmm8
1400033cc: pand %xmm1, %xmm8
1400033d1: pshufd $0xe8, %xmm8, %xmm8
1400033d7: punpcklwd %xmm7, %xmm8
1400033dc: pmaddwd %xmm6, %xmm8
1400033e1: paddd %xmm2, %xmm8
1400033e6: movdqa %xmm8, %xmm6
1400033eb: pslld $0x8, %xmm6
1400033f0: paddd %xmm8, %xmm6
1400033f5: pand %xmm4, %xmm6
1400033f9: por %xmm9, %xmm6
1400033fe: por %xmm5, %xmm6
140003402: movdqu %xmm6, (%r8,%r10,4)
140003408: addq $0x4, %r10
14000340c: cmpq %r10, %r9
14000340f: jne 0x1400032b0 <composite+0xe0>

# lookup
140003600: pushq %rsi
140003601: pushq %rdi
140003602: movl %edx, %eax
140003604: testl %edx, %edx
140003606: je 0x14000366d <lookup+0x6d>
140003608: movl %eax, %edx
14000360a: xorl %r9d, %r9d
14000360d: jmp 0x140003621 <lookup+0x21>
14000360f: nop
140003610: movl 0x4(%rcx,%rsi,4), %r10d
140003615: movl %r10d, (%r8,%r9,4)
140003619: incq %r9
14000361c: cmpq %rdx, %r9
14000361f: je 0x14000366d <lookup+0x6d>
140003621: leal 0x800(%r9), %r10d
140003628: movl (%rcx,%r10,4), %r10d
14000362c: imull $0x9e3779b1, %r10d, %r11d
140003633: shrl $0x16, %r11d
140003637: leal (%r11,%r11), %esi
14000363b: movl (%rcx,%r11,8), %edi
14000363f: testl %edi, %edi
140003641: je 0x140003610 <lookup+0x10>
140003643: nopw %cs:(%rax,%rax)
140003650: cmpl %r10d, %edi
140003653: je 0x140003610 <lookup+0x10>
140003655: incl %r11d
140003658: andl $0x3ff, %r11d
14000365f: leal (%r11,%r11), %esi
140003663: movl (%rcx,%r11,8), %edi
140003667: testl %edi, %edi
140003669: jne 0x140003650 <lookup+0x50>
14000366b: jmp 0x140003610 <lookup+0x10>
14000366d: popq %rdi
14000366e: popq %rsi
14000366f: retq

# GCC, 101508 bytes, SHA-256 c3ecd700b93621a621f50b5ae6144df2f2d4540ff79faaebd1ac54e939dfa1b0

# composite main loop
140001990: movl (%r14,%rdx,4), %eax
140001994: leal (%r9,%rdx), %ebx
140001998: movl $0xff, %ebp
14000199d: movl (%r14,%rbx,4), %esi
1400019a1: movl %eax, %r12d
1400019a4: movzbl %al, %edi
1400019a7: shrl $0x18, %r12d
1400019ab: movzbl %sil, %ebx
1400019af: movl %esi, %ecx
1400019b1: shrl $0x10, %esi
1400019b4: subl %r12d, %ebp
1400019b7: imull %r12d, %edi
1400019bb: movzbl %sil, %esi
1400019bf: imull %ebp, %ebx
1400019c2: imull %ebp, %esi
1400019c5: leal 0x80(%rdi,%rbx), %ebx
1400019cc: movzbl %ah, %edi
1400019cf: shrl $0x10, %eax
1400019d2: imull %r12d, %edi
1400019d6: movzbl %al, %eax
1400019d9: imull %r12d, %eax
1400019dd: movl %edi, %r13d
1400019e0: movzbl %ch, %edi
1400019e3: imull %ebp, %edi
1400019e6: leal 0x80(%rax,%rsi), %ebp
1400019ed: movl %ebp, %esi
1400019ef: shrl $0x8, %esi
1400019f2: leal 0x80(%r13,%rdi), %edi
1400019fa: addl %ebp, %esi
1400019fc: movl %edi, %eax
1400019fe: shrl $0x8, %esi
140001a01: shrl $0x8, %eax
140001a04: shll $0x10, %esi
140001a07: addl %edi, %eax
140001a09: xorb %al, %al
140001a0b: orl %esi, %eax
140001a0d: movl %ebx, %esi
140001a0f: shrl $0x8, %esi
140001a12: addl %esi, %ebx
140001a14: shrl $0x8, %ebx
140001a17: orl %ebx, %eax
140001a19: orl $0xff000000, %eax
140001a1e: movl %eax, (%r8,%rdx,4)
140001a22: addq $0x1, %rdx
140001a26: cmpq %rdx, %r11
140001a29: jne 0x140001990 <composite+0x20>

# lookup
140001c30: pushq %rsi
140001c31: pushq %rbx
140001c32: movq %rcx, %r9
140001c35: movl %edx, %ebx
140001c37: testl %edx, %edx
140001c39: je 0x140001c8f <lookup+0x5f>
140001c3b: movl %edx, %esi
140001c3d: xorl %r11d, %r11d
140001c40: leal 0x800(%r11), %eax
140001c47: movl (%r9,%rax,4), %r10d
140001c4b: imull $0x9e3779b1, %r10d, %eax
140001c52: shrl $0x16, %eax
140001c55: jmp 0x140001c6d <lookup+0x3d>
140001c57: nopw (%rax,%rax)
140001c60: cmpl %edx, %r10d
140001c63: je 0x140001c7b <lookup+0x4b>
140001c65: addl $0x1, %eax
140001c68: andl $0x3ff, %eax
140001c6d: leal (%rax,%rax), %edx
140001c70: movq %rdx, %rcx
140001c73: movl (%r9,%rdx,4), %edx
140001c77: testl %edx, %edx
140001c79: jne 0x140001c60 <lookup+0x30>
140001c7b: leal 0x1(%rcx), %eax
140001c7e: movl (%r9,%rax,4), %eax
140001c82: movl %eax, (%r8,%r11,4)
140001c86: addq $0x1, %r11
140001c8a: cmpq %r11, %rsi
140001c8d: jne 0x140001c40 <lookup+0x10>
140001c8f: movl %ebx, %eax
140001c91: popq %rbx
140001c92: popq %rsi
140001c93: retq
