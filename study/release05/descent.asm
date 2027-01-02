# PR #30 merge | Windows x64 | heapsort | -O3
# Native worker SHA-256 aed81b8672cba8a96b931ff6decb85d78157169e0202641188c4d79128f8672d
40a95f:         movslq  %r9d, %rcx
40a962:         shlq    $0x6, %rcx
40a966:         prefetcht0      0x3c(%rdx,%rcx)
40a96b:         prefetcht0      0x7b(%rdx,%rcx)
40a970:         movl    $0x1, %ecx
40a975:         leal    (%rcx,%r9,2), %ecx
40a979:         movl    $0x2, %eax
40a97e:         leal    (%rax,%r9,2), %eax
40a982:         cmpl    %edi, %eax
40a984:         jb      0x40a98c <.text+0x998c>
40a986:         movl    (%rdx,%rcx,4), %r11d
40a98a:         jmp     0x40a99d <.text+0x999d>
40a98c:         movl    (%rdx,%rcx,4), %r11d
40a990:         movl    (%rdx,%rax,4), %ebx
40a993:         cmpl    %ebx, %r11d
40a996:         cmovbl  %eax, %ecx
40a999:         cmovbl  %ebx, %r11d
40a99d:         cmpl    %r10d, %r11d
40a9a0:         jbe     0x40a9b3 <.text+0x99b3>
40a9a2:         movl    %r11d, (%rdx,%r9,4)
40a9a6:         leal    0x1(%rcx,%rcx), %r9d
40a9ab:         cmpl    %edi, %r9d
40a9ae:         jb      0x40a95c <.text+0x995c>

# Release | Windows x64 | heapsort | -O3
# Native worker SHA-256 dae0c484796519c50bd527e11fcb99ba43ee85cb07875d3fee855d08e86a9b00
40a95e:         cmpl    $0x900, %edi            # imm = 0x900
40a964:         jbe     0x40a9c3 <.text+0x99c3>
40a966:         jmp     0x40a96b <.text+0x996b>
40a968:         movq    %rax, %r9
40a96b:         movslq  %r9d, %rax
40a96e:         shlq    $0x6, %rax
40a972:         prefetcht0      0x3c(%rdx,%rax)
40a977:         prefetcht0      0x7b(%rdx,%rax)
40a97c:         leal    0x1(%rcx), %eax
40a97f:         movl    (%rdx,%rcx,4), %r11d
40a983:         cmpl    %edi, %eax
40a985:         jb      0x40a98c <.text+0x998c>
40a987:         movq    %rcx, %rax
40a98a:         jmp     0x40a99d <.text+0x999d>
40a98c:         movl    0x4(%rdx,%rcx,4), %ebx
40a990:         cmpl    %ebx, %r11d
40a993:         cmovbl  %eax, %ecx
40a996:         cmovbl  %ebx, %r11d
40a99a:         movq    %rcx, %rax
40a99d:         cmpl    %r10d, %r11d
40a9a0:         jbe     0x40a9f3 <.text+0x99f3>
40a9a2:         movl    %r11d, (%rdx,%r9,4)
40a9a6:         leal    0x1(%rax,%rax), %ecx
40a9aa:         cmpl    %edi, %ecx
40a9ac:         jb      0x40a968 <.text+0x9968>
40a9ae:         movq    %rax, %r9
40a9b1:         jmp     0x40a9f3 <.text+0x99f3>
40a9b3:         jmp     0x40a9c0 <.text+0x99c0>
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
