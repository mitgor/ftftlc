# Windows x64, -O3, llvm-objdump -d --no-show-raw-insn, AT&T syntax.
# Addresses preserved. Instruction annotations omitted. Each block is contiguous.

# FTFTLC, 80384 bytes, SHA-256 58cee29a4334db63b11e1bfe028ec44247c0cb68a985c6516d1880bc66434b08

# composite main loop
40aaf7: movl %eax, %r11d
40aafa: vmovdqu64 (%rdi,%r11,4), %zmm22
40ab01: vmovdqu64 (%r10,%r11,4), %zmm23
40ab08: vpunpcklbw %zmm23, %zmm22, %zmm24
40ab0e: vpshufb %zmm16, %zmm24, %zmm26
40ab14: vpxord %zmm17, %zmm26, %zmm26
40ab1a: vpxord %zmm18, %zmm24, %zmm24
40ab20: vpmaddubsw %zmm24, %zmm26, %zmm24
40ab26: vpxord %zmm19, %zmm24, %zmm24
40ab2c: vpmulhuw %zmm20, %zmm24, %zmm24
40ab32: vpunpckhbw %zmm23, %zmm22, %zmm25
40ab38: vpshufb %zmm16, %zmm25, %zmm27
40ab3e: vpxord %zmm17, %zmm27, %zmm27
40ab44: vpxord %zmm18, %zmm25, %zmm25
40ab4a: vpmaddubsw %zmm25, %zmm27, %zmm25
40ab50: vpxord %zmm19, %zmm25, %zmm25
40ab56: vpmulhuw %zmm20, %zmm25, %zmm25
40ab5c: vpackuswb %zmm25, %zmm24, %zmm24
40ab62: vpord %zmm21, %zmm24, %zmm24
40ab68: vmovdqu64 %zmm24, (%rdx,%r11,4)
40ab6f: vmovdqu64 0x40(%rdi,%r11,4), %zmm22
40ab77: vmovdqu64 0x40(%r10,%r11,4), %zmm23
40ab7f: vpunpcklbw %zmm23, %zmm22, %zmm24
40ab85: vpshufb %zmm16, %zmm24, %zmm26
40ab8b: vpxord %zmm17, %zmm26, %zmm26
40ab91: vpxord %zmm18, %zmm24, %zmm24
40ab97: vpmaddubsw %zmm24, %zmm26, %zmm24
40ab9d: vpxord %zmm19, %zmm24, %zmm24
40aba3: vpmulhuw %zmm20, %zmm24, %zmm24
40aba9: vpunpckhbw %zmm23, %zmm22, %zmm25
40abaf: vpshufb %zmm16, %zmm25, %zmm27
40abb5: vpxord %zmm17, %zmm27, %zmm27
40abbb: vpxord %zmm18, %zmm25, %zmm25
40abc1: vpmaddubsw %zmm25, %zmm27, %zmm25
40abc7: vpxord %zmm19, %zmm25, %zmm25
40abcd: vpmulhuw %zmm20, %zmm25, %zmm25
40abd3: vpackuswb %zmm25, %zmm24, %zmm24
40abd9: vpord %zmm21, %zmm24, %zmm24
40abdf: vmovdqu64 %zmm24, 0x40(%rdx,%r11,4)
40abe7: addl $0x20, %eax
40abea: cmpl %ecx, %eax
40abec: jb 0x40aaf7 <.text+0x9af7>

# lookup
40b240: testl %esi, %esi
40b242: jbe 0x40b593 <.text+0xa593>
40b248: movq %rsi, %r8
40b24b: andl $-0x10, %r8d
40b24f: movl %r8d, %r9d
40b252: shlq $0x2, %r9
40b256: cmpl $0xfffff800, %esi
40b25c: ja 0x40b269 <.text+0xa269>
40b25e: testl %r8d, %r8d
40b261: je 0x40b269 <.text+0xa269>
40b263: pushq %rbx
40b264: xorl %r10d, %r10d
40b267: jmp 0x40b271 <.text+0xa271>
40b269: xorl %r8d, %r8d
40b26c: jmp 0x40b543 <.text+0xa543>
40b271: movl 0x2000(%rdi,%r10), %ecx
40b279: imull $0x9e3779b1, %ecx, %eax
40b27f: shrl $0x16, %eax
40b282: movl (%rdi,%rax,8), %r11d
40b286: cmpl %ecx, %r11d
40b289: je 0x40b294 <.text+0xa294>
40b28b: testl %r11d, %r11d
40b28e: jne 0x40b597 <.text+0xa597>
40b294: movl 0x4(%rdi,%rax,8), %ecx
40b298: movl %ecx, (%rdx,%r10)
40b29c: movl 0x2004(%rdi,%r10), %ecx
40b2a4: imull $0x9e3779b1, %ecx, %eax
40b2aa: shrl $0x16, %eax
40b2ad: movl (%rdi,%rax,8), %r11d
40b2b1: cmpl %ecx, %r11d
40b2b4: je 0x40b2bf <.text+0xa2bf>
40b2b6: testl %r11d, %r11d
40b2b9: jne 0x40b5dd <.text+0xa5dd>
40b2bf: movl 0x4(%rdi,%rax,8), %ecx
40b2c3: movl %ecx, 0x4(%rdx,%r10)
40b2c8: movl 0x2008(%rdi,%r10), %ecx
40b2d0: imull $0x9e3779b1, %ecx, %eax
40b2d6: shrl $0x16, %eax
40b2d9: movl (%rdi,%rax,8), %r11d
40b2dd: cmpl %ecx, %r11d
40b2e0: je 0x40b2eb <.text+0xa2eb>
40b2e2: testl %r11d, %r11d
40b2e5: jne 0x40b623 <.text+0xa623>
40b2eb: movl 0x4(%rdi,%rax,8), %ecx
40b2ef: movl %ecx, 0x8(%rdx,%r10)
40b2f4: movl 0x200c(%rdi,%r10), %ecx
40b2fc: imull $0x9e3779b1, %ecx, %eax
40b302: shrl $0x16, %eax
40b305: movl (%rdi,%rax,8), %r11d
40b309: cmpl %ecx, %r11d
40b30c: je 0x40b317 <.text+0xa317>
40b30e: testl %r11d, %r11d
40b311: jne 0x40b669 <.text+0xa669>
40b317: movl 0x4(%rdi,%rax,8), %ecx
40b31b: movl %ecx, 0xc(%rdx,%r10)
40b320: movl 0x2010(%rdi,%r10), %ecx
40b328: imull $0x9e3779b1, %ecx, %eax
40b32e: shrl $0x16, %eax
40b331: movl (%rdi,%rax,8), %r11d
40b335: cmpl %ecx, %r11d
40b338: je 0x40b343 <.text+0xa343>
40b33a: testl %r11d, %r11d
40b33d: jne 0x40b6af <.text+0xa6af>
40b343: movl 0x4(%rdi,%rax,8), %ecx
40b347: movl %ecx, 0x10(%rdx,%r10)
40b34c: movl 0x2014(%rdi,%r10), %ecx
40b354: imull $0x9e3779b1, %ecx, %eax
40b35a: shrl $0x16, %eax
40b35d: movl (%rdi,%rax,8), %r11d
40b361: cmpl %ecx, %r11d
40b364: je 0x40b36f <.text+0xa36f>
40b366: testl %r11d, %r11d
40b369: jne 0x40b6f5 <.text+0xa6f5>
40b36f: movl 0x4(%rdi,%rax,8), %ecx
40b373: movl %ecx, 0x14(%rdx,%r10)
40b378: movl 0x2018(%rdi,%r10), %ecx
40b380: imull $0x9e3779b1, %ecx, %eax
40b386: shrl $0x16, %eax
40b389: movl (%rdi,%rax,8), %r11d
40b38d: cmpl %ecx, %r11d
40b390: je 0x40b39b <.text+0xa39b>
40b392: testl %r11d, %r11d
40b395: jne 0x40b73b <.text+0xa73b>
40b39b: movl 0x4(%rdi,%rax,8), %ecx
40b39f: movl %ecx, 0x18(%rdx,%r10)
40b3a4: movl 0x201c(%rdi,%r10), %ecx
40b3ac: imull $0x9e3779b1, %ecx, %eax
40b3b2: shrl $0x16, %eax
40b3b5: movl (%rdi,%rax,8), %r11d
40b3b9: cmpl %ecx, %r11d
40b3bc: je 0x40b3c7 <.text+0xa3c7>
40b3be: testl %r11d, %r11d
40b3c1: jne 0x40b781 <.text+0xa781>
40b3c7: movl 0x4(%rdi,%rax,8), %ecx
40b3cb: movl %ecx, 0x1c(%rdx,%r10)
40b3d0: movl 0x2020(%rdi,%r10), %ecx
40b3d8: imull $0x9e3779b1, %ecx, %eax
40b3de: shrl $0x16, %eax
40b3e1: movl (%rdi,%rax,8), %r11d
40b3e5: cmpl %ecx, %r11d
40b3e8: je 0x40b3f3 <.text+0xa3f3>
40b3ea: testl %r11d, %r11d
40b3ed: jne 0x40b7c7 <.text+0xa7c7>
40b3f3: movl 0x4(%rdi,%rax,8), %ecx
40b3f7: movl %ecx, 0x20(%rdx,%r10)
40b3fc: movl 0x2024(%rdi,%r10), %ecx
40b404: imull $0x9e3779b1, %ecx, %eax
40b40a: shrl $0x16, %eax
40b40d: movl (%rdi,%rax,8), %r11d
40b411: cmpl %ecx, %r11d
40b414: je 0x40b41f <.text+0xa41f>
40b416: testl %r11d, %r11d
40b419: jne 0x40b80d <.text+0xa80d>
40b41f: movl 0x4(%rdi,%rax,8), %ecx
40b423: movl %ecx, 0x24(%rdx,%r10)
40b428: movl 0x2028(%rdi,%r10), %ecx
40b430: imull $0x9e3779b1, %ecx, %eax
40b436: shrl $0x16, %eax
40b439: movl (%rdi,%rax,8), %r11d
40b43d: cmpl %ecx, %r11d
40b440: je 0x40b44b <.text+0xa44b>
40b442: testl %r11d, %r11d
40b445: jne 0x40b853 <.text+0xa853>
40b44b: movl 0x4(%rdi,%rax,8), %ecx
40b44f: movl %ecx, 0x28(%rdx,%r10)
40b454: movl 0x202c(%rdi,%r10), %ecx
40b45c: imull $0x9e3779b1, %ecx, %eax
40b462: shrl $0x16, %eax
40b465: movl (%rdi,%rax,8), %r11d
40b469: cmpl %ecx, %r11d
40b46c: je 0x40b477 <.text+0xa477>
40b46e: testl %r11d, %r11d
40b471: jne 0x40b899 <.text+0xa899>
40b477: movl 0x4(%rdi,%rax,8), %ecx
40b47b: movl %ecx, 0x2c(%rdx,%r10)
40b480: movl 0x2030(%rdi,%r10), %ecx
40b488: imull $0x9e3779b1, %ecx, %eax
40b48e: shrl $0x16, %eax
40b491: movl (%rdi,%rax,8), %r11d
40b495: cmpl %ecx, %r11d
40b498: je 0x40b4a3 <.text+0xa4a3>
40b49a: testl %r11d, %r11d
40b49d: jne 0x40b8df <.text+0xa8df>
40b4a3: movl 0x4(%rdi,%rax,8), %ecx
40b4a7: movl %ecx, 0x30(%rdx,%r10)
40b4ac: movl 0x2034(%rdi,%r10), %ecx
40b4b4: imull $0x9e3779b1, %ecx, %eax
40b4ba: shrl $0x16, %eax
40b4bd: movl (%rdi,%rax,8), %r11d
40b4c1: cmpl %ecx, %r11d
40b4c4: je 0x40b4cf <.text+0xa4cf>
40b4c6: testl %r11d, %r11d
40b4c9: jne 0x40b925 <.text+0xa925>
40b4cf: movl 0x4(%rdi,%rax,8), %ecx
40b4d3: movl %ecx, 0x34(%rdx,%r10)
40b4d8: movl 0x2038(%rdi,%r10), %ecx
40b4e0: imull $0x9e3779b1, %ecx, %eax
40b4e6: shrl $0x16, %eax
40b4e9: movl (%rdi,%rax,8), %r11d
40b4ed: cmpl %ecx, %r11d
40b4f0: je 0x40b4fb <.text+0xa4fb>
40b4f2: testl %r11d, %r11d
40b4f5: jne 0x40b96b <.text+0xa96b>
40b4fb: movl 0x4(%rdi,%rax,8), %ecx
40b4ff: movl %ecx, 0x38(%rdx,%r10)
40b504: movl 0x203c(%rdi,%r10), %ecx
40b50c: imull $0x9e3779b1, %ecx, %eax
40b512: shrl $0x16, %eax
40b515: movl (%rdi,%rax,8), %r11d
40b519: cmpl %ecx, %r11d
40b51c: je 0x40b527 <.text+0xa527>
40b51e: testl %r11d, %r11d
40b521: jne 0x40b9b1 <.text+0xa9b1>
40b527: movl 0x4(%rdi,%rax,8), %ecx
40b52b: movl %ecx, 0x3c(%rdx,%r10)
40b530: addq $0x40, %r10
40b534: cmpq %r9, %r10
40b537: jne 0x40b271 <.text+0xa271>
40b53d: popq %rbx
40b53e: cmpl %esi, %r8d
40b541: je 0x40b593 <.text+0xa593>
40b543: leal 0x800(%r8), %r9d
40b54a: movl (%rdi,%r9,4), %r9d
40b54e: imull $0x9e3779b1, %r9d, %r10d
40b555: shrl $0x16, %r10d
40b559: movl (%rdi,%r10,8), %ecx
40b55d: cmpl %r9d, %ecx
40b560: je 0x40b57e <.text+0xa57e>
40b562: testl %ecx, %ecx
40b564: je 0x40b57e <.text+0xa57e>
40b566: addl $0x1, %r10d
40b56a: andl $0x3ff, %r10d
40b571: movl (%rdi,%r10,8), %ecx
40b575: testl %ecx, %ecx
40b577: je 0x40b57e <.text+0xa57e>
40b579: cmpl %r9d, %ecx
40b57c: jne 0x40b566 <.text+0xa566>
40b57e: movl 0x4(%rdi,%r10,8), %r9d
40b583: movl %r8d, %r10d
40b586: movl %r9d, (%rdx,%r10,4)
40b58a: addl $0x1, %r8d
40b58e: cmpl %esi, %r8d
40b591: jb 0x40b543 <.text+0xa543>
40b593: movq %rsi, %rax
40b596: retq
40b597: leal 0x1(%rax), %r11d
40b59b: andl $0x3ff, %r11d
40b5a2: movl (%rdi,%r11,8), %ebx
40b5a6: testl %ebx, %ebx
40b5a8: jne 0x40b5b2 <.text+0xa5b2>
40b5aa: movq %r11, %rax
40b5ad: jmp 0x40b294 <.text+0xa294>
40b5b2: cmpl %ecx, %ebx
40b5b4: jne 0x40b5be <.text+0xa5be>
40b5b6: movq %r11, %rax
40b5b9: jmp 0x40b294 <.text+0xa294>
40b5be: addl $0x2, %eax
40b5c1: andl $0x3ff, %eax
40b5c6: movl (%rdi,%rax,8), %r11d
40b5ca: testl %r11d, %r11d
40b5cd: je 0x40b294 <.text+0xa294>
40b5d3: cmpl %ecx, %r11d
40b5d6: jne 0x40b597 <.text+0xa597>
40b5d8: jmp 0x40b294 <.text+0xa294>
40b5dd: leal 0x1(%rax), %r11d
40b5e1: andl $0x3ff, %r11d
40b5e8: movl (%rdi,%r11,8), %ebx
40b5ec: testl %ebx, %ebx
40b5ee: jne 0x40b5f8 <.text+0xa5f8>
40b5f0: movq %r11, %rax
40b5f3: jmp 0x40b2bf <.text+0xa2bf>
40b5f8: cmpl %ecx, %ebx
40b5fa: jne 0x40b604 <.text+0xa604>
40b5fc: movq %r11, %rax
40b5ff: jmp 0x40b2bf <.text+0xa2bf>
40b604: addl $0x2, %eax
40b607: andl $0x3ff, %eax
40b60c: movl (%rdi,%rax,8), %r11d
40b610: testl %r11d, %r11d
40b613: je 0x40b2bf <.text+0xa2bf>
40b619: cmpl %ecx, %r11d
40b61c: jne 0x40b5dd <.text+0xa5dd>
40b61e: jmp 0x40b2bf <.text+0xa2bf>
40b623: leal 0x1(%rax), %r11d
40b627: andl $0x3ff, %r11d
40b62e: movl (%rdi,%r11,8), %ebx
40b632: testl %ebx, %ebx
40b634: jne 0x40b63e <.text+0xa63e>
40b636: movq %r11, %rax
40b639: jmp 0x40b2eb <.text+0xa2eb>
40b63e: cmpl %ecx, %ebx
40b640: jne 0x40b64a <.text+0xa64a>
40b642: movq %r11, %rax
40b645: jmp 0x40b2eb <.text+0xa2eb>
40b64a: addl $0x2, %eax
40b64d: andl $0x3ff, %eax
40b652: movl (%rdi,%rax,8), %r11d
40b656: testl %r11d, %r11d
40b659: je 0x40b2eb <.text+0xa2eb>
40b65f: cmpl %ecx, %r11d
40b662: jne 0x40b623 <.text+0xa623>
40b664: jmp 0x40b2eb <.text+0xa2eb>
40b669: leal 0x1(%rax), %r11d
40b66d: andl $0x3ff, %r11d
40b674: movl (%rdi,%r11,8), %ebx
40b678: testl %ebx, %ebx
40b67a: jne 0x40b684 <.text+0xa684>
40b67c: movq %r11, %rax
40b67f: jmp 0x40b317 <.text+0xa317>
40b684: cmpl %ecx, %ebx
40b686: jne 0x40b690 <.text+0xa690>
40b688: movq %r11, %rax
40b68b: jmp 0x40b317 <.text+0xa317>
40b690: addl $0x2, %eax
40b693: andl $0x3ff, %eax
40b698: movl (%rdi,%rax,8), %r11d
40b69c: testl %r11d, %r11d
40b69f: je 0x40b317 <.text+0xa317>
40b6a5: cmpl %ecx, %r11d
40b6a8: jne 0x40b669 <.text+0xa669>
40b6aa: jmp 0x40b317 <.text+0xa317>
40b6af: leal 0x1(%rax), %r11d
40b6b3: andl $0x3ff, %r11d
40b6ba: movl (%rdi,%r11,8), %ebx
40b6be: testl %ebx, %ebx
40b6c0: jne 0x40b6ca <.text+0xa6ca>
40b6c2: movq %r11, %rax
40b6c5: jmp 0x40b343 <.text+0xa343>
40b6ca: cmpl %ecx, %ebx
40b6cc: jne 0x40b6d6 <.text+0xa6d6>
40b6ce: movq %r11, %rax
40b6d1: jmp 0x40b343 <.text+0xa343>
40b6d6: addl $0x2, %eax
40b6d9: andl $0x3ff, %eax
40b6de: movl (%rdi,%rax,8), %r11d
40b6e2: testl %r11d, %r11d
40b6e5: je 0x40b343 <.text+0xa343>
40b6eb: cmpl %ecx, %r11d
40b6ee: jne 0x40b6af <.text+0xa6af>
40b6f0: jmp 0x40b343 <.text+0xa343>
40b6f5: leal 0x1(%rax), %r11d
40b6f9: andl $0x3ff, %r11d
40b700: movl (%rdi,%r11,8), %ebx
40b704: testl %ebx, %ebx
40b706: jne 0x40b710 <.text+0xa710>
40b708: movq %r11, %rax
40b70b: jmp 0x40b36f <.text+0xa36f>
40b710: cmpl %ecx, %ebx
40b712: jne 0x40b71c <.text+0xa71c>
40b714: movq %r11, %rax
40b717: jmp 0x40b36f <.text+0xa36f>
40b71c: addl $0x2, %eax
40b71f: andl $0x3ff, %eax
40b724: movl (%rdi,%rax,8), %r11d
40b728: testl %r11d, %r11d
40b72b: je 0x40b36f <.text+0xa36f>
40b731: cmpl %ecx, %r11d
40b734: jne 0x40b6f5 <.text+0xa6f5>
40b736: jmp 0x40b36f <.text+0xa36f>
40b73b: leal 0x1(%rax), %r11d
40b73f: andl $0x3ff, %r11d
40b746: movl (%rdi,%r11,8), %ebx
40b74a: testl %ebx, %ebx
40b74c: jne 0x40b756 <.text+0xa756>
40b74e: movq %r11, %rax
40b751: jmp 0x40b39b <.text+0xa39b>
40b756: cmpl %ecx, %ebx
40b758: jne 0x40b762 <.text+0xa762>
40b75a: movq %r11, %rax
40b75d: jmp 0x40b39b <.text+0xa39b>
40b762: addl $0x2, %eax
40b765: andl $0x3ff, %eax
40b76a: movl (%rdi,%rax,8), %r11d
40b76e: testl %r11d, %r11d
40b771: je 0x40b39b <.text+0xa39b>
40b777: cmpl %ecx, %r11d
40b77a: jne 0x40b73b <.text+0xa73b>
40b77c: jmp 0x40b39b <.text+0xa39b>
40b781: leal 0x1(%rax), %r11d
40b785: andl $0x3ff, %r11d
40b78c: movl (%rdi,%r11,8), %ebx
40b790: testl %ebx, %ebx
40b792: jne 0x40b79c <.text+0xa79c>
40b794: movq %r11, %rax
40b797: jmp 0x40b3c7 <.text+0xa3c7>
40b79c: cmpl %ecx, %ebx
40b79e: jne 0x40b7a8 <.text+0xa7a8>
40b7a0: movq %r11, %rax
40b7a3: jmp 0x40b3c7 <.text+0xa3c7>
40b7a8: addl $0x2, %eax
40b7ab: andl $0x3ff, %eax
40b7b0: movl (%rdi,%rax,8), %r11d
40b7b4: testl %r11d, %r11d
40b7b7: je 0x40b3c7 <.text+0xa3c7>
40b7bd: cmpl %ecx, %r11d
40b7c0: jne 0x40b781 <.text+0xa781>
40b7c2: jmp 0x40b3c7 <.text+0xa3c7>
40b7c7: leal 0x1(%rax), %r11d
40b7cb: andl $0x3ff, %r11d
40b7d2: movl (%rdi,%r11,8), %ebx
40b7d6: testl %ebx, %ebx
40b7d8: jne 0x40b7e2 <.text+0xa7e2>
40b7da: movq %r11, %rax
40b7dd: jmp 0x40b3f3 <.text+0xa3f3>
40b7e2: cmpl %ecx, %ebx
40b7e4: jne 0x40b7ee <.text+0xa7ee>
40b7e6: movq %r11, %rax
40b7e9: jmp 0x40b3f3 <.text+0xa3f3>
40b7ee: addl $0x2, %eax
40b7f1: andl $0x3ff, %eax
40b7f6: movl (%rdi,%rax,8), %r11d
40b7fa: testl %r11d, %r11d
40b7fd: je 0x40b3f3 <.text+0xa3f3>
40b803: cmpl %ecx, %r11d
40b806: jne 0x40b7c7 <.text+0xa7c7>
40b808: jmp 0x40b3f3 <.text+0xa3f3>
40b80d: leal 0x1(%rax), %r11d
40b811: andl $0x3ff, %r11d
40b818: movl (%rdi,%r11,8), %ebx
40b81c: testl %ebx, %ebx
40b81e: jne 0x40b828 <.text+0xa828>
40b820: movq %r11, %rax
40b823: jmp 0x40b41f <.text+0xa41f>
40b828: cmpl %ecx, %ebx
40b82a: jne 0x40b834 <.text+0xa834>
40b82c: movq %r11, %rax
40b82f: jmp 0x40b41f <.text+0xa41f>
40b834: addl $0x2, %eax
40b837: andl $0x3ff, %eax
40b83c: movl (%rdi,%rax,8), %r11d
40b840: testl %r11d, %r11d
40b843: je 0x40b41f <.text+0xa41f>
40b849: cmpl %ecx, %r11d
40b84c: jne 0x40b80d <.text+0xa80d>
40b84e: jmp 0x40b41f <.text+0xa41f>
40b853: leal 0x1(%rax), %r11d
40b857: andl $0x3ff, %r11d
40b85e: movl (%rdi,%r11,8), %ebx
40b862: testl %ebx, %ebx
40b864: jne 0x40b86e <.text+0xa86e>
40b866: movq %r11, %rax
40b869: jmp 0x40b44b <.text+0xa44b>
40b86e: cmpl %ecx, %ebx
40b870: jne 0x40b87a <.text+0xa87a>
40b872: movq %r11, %rax
40b875: jmp 0x40b44b <.text+0xa44b>
40b87a: addl $0x2, %eax
40b87d: andl $0x3ff, %eax
40b882: movl (%rdi,%rax,8), %r11d
40b886: testl %r11d, %r11d
40b889: je 0x40b44b <.text+0xa44b>
40b88f: cmpl %ecx, %r11d
40b892: jne 0x40b853 <.text+0xa853>
40b894: jmp 0x40b44b <.text+0xa44b>
40b899: leal 0x1(%rax), %r11d
40b89d: andl $0x3ff, %r11d
40b8a4: movl (%rdi,%r11,8), %ebx
40b8a8: testl %ebx, %ebx
40b8aa: jne 0x40b8b4 <.text+0xa8b4>
40b8ac: movq %r11, %rax
40b8af: jmp 0x40b477 <.text+0xa477>
40b8b4: cmpl %ecx, %ebx
40b8b6: jne 0x40b8c0 <.text+0xa8c0>
40b8b8: movq %r11, %rax
40b8bb: jmp 0x40b477 <.text+0xa477>
40b8c0: addl $0x2, %eax
40b8c3: andl $0x3ff, %eax
40b8c8: movl (%rdi,%rax,8), %r11d
40b8cc: testl %r11d, %r11d
40b8cf: je 0x40b477 <.text+0xa477>
40b8d5: cmpl %ecx, %r11d
40b8d8: jne 0x40b899 <.text+0xa899>
40b8da: jmp 0x40b477 <.text+0xa477>
40b8df: leal 0x1(%rax), %r11d
40b8e3: andl $0x3ff, %r11d
40b8ea: movl (%rdi,%r11,8), %ebx
40b8ee: testl %ebx, %ebx
40b8f0: jne 0x40b8fa <.text+0xa8fa>
40b8f2: movq %r11, %rax
40b8f5: jmp 0x40b4a3 <.text+0xa4a3>
40b8fa: cmpl %ecx, %ebx
40b8fc: jne 0x40b906 <.text+0xa906>
40b8fe: movq %r11, %rax
40b901: jmp 0x40b4a3 <.text+0xa4a3>
40b906: addl $0x2, %eax
40b909: andl $0x3ff, %eax
40b90e: movl (%rdi,%rax,8), %r11d
40b912: testl %r11d, %r11d
40b915: je 0x40b4a3 <.text+0xa4a3>
40b91b: cmpl %ecx, %r11d
40b91e: jne 0x40b8df <.text+0xa8df>
40b920: jmp 0x40b4a3 <.text+0xa4a3>
40b925: leal 0x1(%rax), %r11d
40b929: andl $0x3ff, %r11d
40b930: movl (%rdi,%r11,8), %ebx
40b934: testl %ebx, %ebx
40b936: jne 0x40b940 <.text+0xa940>
40b938: movq %r11, %rax
40b93b: jmp 0x40b4cf <.text+0xa4cf>
40b940: cmpl %ecx, %ebx
40b942: jne 0x40b94c <.text+0xa94c>
40b944: movq %r11, %rax
40b947: jmp 0x40b4cf <.text+0xa4cf>
40b94c: addl $0x2, %eax
40b94f: andl $0x3ff, %eax
40b954: movl (%rdi,%rax,8), %r11d
40b958: testl %r11d, %r11d
40b95b: je 0x40b4cf <.text+0xa4cf>
40b961: cmpl %ecx, %r11d
40b964: jne 0x40b925 <.text+0xa925>
40b966: jmp 0x40b4cf <.text+0xa4cf>
40b96b: leal 0x1(%rax), %r11d
40b96f: andl $0x3ff, %r11d
40b976: movl (%rdi,%r11,8), %ebx
40b97a: testl %ebx, %ebx
40b97c: jne 0x40b986 <.text+0xa986>
40b97e: movq %r11, %rax
40b981: jmp 0x40b4fb <.text+0xa4fb>
40b986: cmpl %ecx, %ebx
40b988: jne 0x40b992 <.text+0xa992>
40b98a: movq %r11, %rax
40b98d: jmp 0x40b4fb <.text+0xa4fb>
40b992: addl $0x2, %eax
40b995: andl $0x3ff, %eax
40b99a: movl (%rdi,%rax,8), %r11d
40b99e: testl %r11d, %r11d
40b9a1: je 0x40b4fb <.text+0xa4fb>
40b9a7: cmpl %ecx, %r11d
40b9aa: jne 0x40b96b <.text+0xa96b>
40b9ac: jmp 0x40b4fb <.text+0xa4fb>
40b9b1: leal 0x1(%rax), %r11d
40b9b5: andl $0x3ff, %r11d
40b9bc: movl (%rdi,%r11,8), %ebx
40b9c0: testl %ebx, %ebx
40b9c2: jne 0x40b9cc <.text+0xa9cc>
40b9c4: movq %r11, %rax
40b9c7: jmp 0x40b527 <.text+0xa527>
40b9cc: cmpl %ecx, %ebx
40b9ce: jne 0x40b9d8 <.text+0xa9d8>
40b9d0: movq %r11, %rax
40b9d3: jmp 0x40b527 <.text+0xa527>
40b9d8: addl $0x2, %eax
40b9db: andl $0x3ff, %eax
40b9e0: movl (%rdi,%rax,8), %r11d
40b9e4: testl %r11d, %r11d
40b9e7: je 0x40b527 <.text+0xa527>
40b9ed: cmpl %ecx, %r11d
40b9f0: jne 0x40b9b1 <.text+0xa9b1>
40b9f2: jmp 0x40b527 <.text+0xa527>

# FTFTLC PR #19, 78336 bytes, SHA-256 45665899282fbf80e7da28e41df6297a24d66ddbd3aa79574754c3cc23082427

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

# Clang, 70144 bytes, SHA-256 0e0c3b1cfab0f8460bfc3844e05eb38b6215432b28c1c0d15141128edb694d3d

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
