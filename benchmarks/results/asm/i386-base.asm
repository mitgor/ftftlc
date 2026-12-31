00010000 <decimal>:
   10000: 55                           	push	ebp
   10001: 53                           	push	ebx
   10002: 57                           	push	edi
   10003: 56                           	push	esi
   10004: 8b 74 24 18                  	mov	esi, dword ptr [esp + 0x18]
   10008: 85 f6                        	test	esi, esi
   1000a: 74 53                        	je	0x1005f <decimal+0x5f>
   1000c: 8b 7c 24 14                  	mov	edi, dword ptr [esp + 0x14]
   10010: 31 c0                        	xor	eax, eax
   10012: 31 db                        	xor	ebx, ebx
   10014: 31 ed                        	xor	ebp, ebp
   10016: 90                           	nop
   10017: 90                           	nop
   10018: 90                           	nop
   10019: 90                           	nop
   1001a: 90                           	nop
   1001b: 90                           	nop
   1001c: 90                           	nop
   1001d: 90                           	nop
   1001e: 90                           	nop
   1001f: 90                           	nop
   10020: 89 d9                        	mov	ecx, ebx
   10022: 83 e1 fc                     	and	ecx, -0x4
   10025: 8b 14 0f                     	mov	edx, dword ptr [edi + ecx]
   10028: 89 d9                        	mov	ecx, ebx
   1002a: 83 e1 03                     	and	ecx, 0x3
   1002d: c1 e1 03                     	shl	ecx, 0x3
   10030: d3 ea                        	shr	edx, cl
   10032: 0f b6 ca                     	movzx	ecx, dl
   10035: 83 f9 2c                     	cmp	ecx, 0x2c
   10038: 74 16                        	je	0x10050 <decimal+0x50>
   1003a: 8d 54 ad 00                  	lea	edx, [ebp + 4*ebp]
   1003e: 8d 6c 51 d0                  	lea	ebp, [ecx + 2*edx - 0x30]
   10042: 43                           	inc	ebx
   10043: 39 f3                        	cmp	ebx, esi
   10045: 72 d9                        	jb	0x10020 <decimal+0x20>
   10047: eb 18                        	jmp	0x10061 <decimal+0x61>
   10049: 90                           	nop
   1004a: 90                           	nop
   1004b: 90                           	nop
   1004c: 90                           	nop
   1004d: 90                           	nop
   1004e: 90                           	nop
   1004f: 90                           	nop
   10050: 8b 4c 24 1c                  	mov	ecx, dword ptr [esp + 0x1c]
   10054: 89 2c 81                     	mov	dword ptr [ecx + 4*eax], ebp
   10057: 40                           	inc	eax
   10058: 43                           	inc	ebx
   10059: 39 f3                        	cmp	ebx, esi
   1005b: 72 b7                        	jb	0x10014 <decimal+0x14>
   1005d: eb 02                        	jmp	0x10061 <decimal+0x61>
   1005f: 31 c0                        	xor	eax, eax
   10061: 5e                           	pop	esi
   10062: 5f                           	pop	edi
   10063: 5b                           	pop	ebx
   10064: 5d                           	pop	ebp
   10065: c3                           	ret
   10066: cc                           	int3
   10067: cc                           	int3
   10068: cc                           	int3
   10069: cc                           	int3
   1006a: cc                           	int3
   1006b: cc                           	int3
   1006c: cc                           	int3
   1006d: cc                           	int3
   1006e: cc                           	int3
   1006f: cc                           	int3

00010070 <histogram>:
   10070: 55                           	push	ebp
   10071: 53                           	push	ebx
   10072: 57                           	push	edi
   10073: 56                           	push	esi
   10074: 31 f6                        	xor	esi, esi
   10076: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1007a: 8b 4c 24 18                  	mov	ecx, dword ptr [esp + 0x18]
   1007e: 8b 54 24 14                  	mov	edx, dword ptr [esp + 0x14]
   10082: 31 ff                        	xor	edi, edi
   10084: 90                           	nop
   10085: 90                           	nop
   10086: 90                           	nop
   10087: 90                           	nop
   10088: 90                           	nop
   10089: 90                           	nop
   1008a: 90                           	nop
   1008b: 90                           	nop
   1008c: 90                           	nop
   1008d: 90                           	nop
   1008e: 90                           	nop
   1008f: 90                           	nop
   10090: c7 44 b8 04 00 00 00 00      	mov	dword ptr [eax + 4*edi + 0x4], 0x0
   10098: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   1009f: c7 44 b8 0c 00 00 00 00      	mov	dword ptr [eax + 4*edi + 0xc], 0x0
   100a7: c7 44 b8 08 00 00 00 00      	mov	dword ptr [eax + 4*edi + 0x8], 0x0
   100af: 83 c7 04                     	add	edi, 0x4
   100b2: 83 d6 00                     	adc	esi, 0x0
   100b5: 81 ff fd 00 00 00            	cmp	edi, 0xfd
   100bb: 89 f3                        	mov	ebx, esi
   100bd: 83 db 00                     	sbb	ebx, 0x0
   100c0: 7c ce                        	jl	0x10090 <histogram+0x20>
   100c2: 31 db                        	xor	ebx, ebx
   100c4: bd ff 00 00 00               	mov	ebp, 0xff
   100c9: 39 fd                        	cmp	ebp, edi
   100cb: 19 f3                        	sbb	ebx, esi
   100cd: 7c 1b                        	jl	0x100ea <histogram+0x7a>
   100cf: 90                           	nop
   100d0: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   100d7: 83 c7 01                     	add	edi, 0x1
   100da: 83 d6 00                     	adc	esi, 0x0
   100dd: 81 ff 00 01 00 00            	cmp	edi, 0x100
   100e3: 89 f3                        	mov	ebx, esi
   100e5: 83 db 00                     	sbb	ebx, 0x0
   100e8: 7c e6                        	jl	0x100d0 <histogram+0x60>
   100ea: 85 c9                        	test	ecx, ecx
   100ec: 74 2a                        	je	0x10118 <histogram+0xa8>
   100ee: 31 f6                        	xor	esi, esi
   100f0: 8b 1c b2                     	mov	ebx, dword ptr [edx + 4*esi]
   100f3: 0f b6 fb                     	movzx	edi, bl
   100f6: ff 04 b8                     	inc	dword ptr [eax + 4*edi]
   100f9: 0f b6 ff                     	movzx	edi, bh
   100fc: ff 04 b8                     	inc	dword ptr [eax + 4*edi]
   100ff: 89 df                        	mov	edi, ebx
   10101: c1 ef 0e                     	shr	edi, 0xe
   10104: 81 e7 fc 03 00 00            	and	edi, 0x3fc
   1010a: ff 04 38                     	inc	dword ptr [eax + edi]
   1010d: c1 eb 18                     	shr	ebx, 0x18
   10110: ff 04 98                     	inc	dword ptr [eax + 4*ebx]
   10113: 46                           	inc	esi
   10114: 39 ce                        	cmp	esi, ecx
   10116: 72 d8                        	jb	0x100f0 <histogram+0x80>
   10118: b8 00 01 00 00               	mov	eax, 0x100
   1011d: 5e                           	pop	esi
   1011e: 5f                           	pop	edi
   1011f: 5b                           	pop	ebx
   10120: 5d                           	pop	ebp
   10121: c3                           	ret
   10122: cc                           	int3
   10123: cc                           	int3
   10124: cc                           	int3
   10125: cc                           	int3
   10126: cc                           	int3
   10127: cc                           	int3
   10128: cc                           	int3
   10129: cc                           	int3
   1012a: cc                           	int3
   1012b: cc                           	int3
   1012c: cc                           	int3
   1012d: cc                           	int3
   1012e: cc                           	int3
   1012f: cc                           	int3
