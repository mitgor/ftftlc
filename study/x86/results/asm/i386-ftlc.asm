
build/x86/i386-ftlc:	file format elf32-i386

Disassembly of section .text:

00010000 <.reg.gz_crc>:
   10000: 55                           	push	ebp
   10001: 53                           	push	ebx
   10002: 57                           	push	edi
   10003: 56                           	push	esi
   10004: 83 ec 0c                     	sub	esp, 0xc
   10007: 89 54 24 04                  	mov	dword ptr [esp + 0x4], edx
   1000b: 89 04 24                     	mov	dword ptr [esp], eax
   1000e: c7 44 24 08 90 1a 01 00      	mov	dword ptr [esp + 0x8], 0x11a90
   10016: 89 cf                        	mov	edi, ecx
   10018: 8b 44 24 08                  	mov	eax, dword ptr [esp + 0x8]
   1001c: c7 07 00 00 00 00            	mov	dword ptr [edi], 0x0
   10022: 83 c7 04                     	add	edi, 0x4
   10025: bb fc ff ff ff               	mov	ebx, 0xfffffffc
   1002a: 8b 28                        	mov	ebp, dword ptr [eax]
   1002c: 89 de                        	mov	esi, ebx
   1002e: 8b 14 1f                     	mov	edx, dword ptr [edi + ebx]
   10031: 31 ea                        	xor	edx, ebp
   10033: 89 17                        	mov	dword ptr [edi], edx
   10035: 83 c7 04                     	add	edi, 0x4
   10038: 83 c6 04                     	add	esi, 0x4
   1003b: 75 f1                        	jne	0x1002e <.reg.gz_crc+0x2e>
   1003d: 83 c0 04                     	add	eax, 0x4
   10040: 01 db                        	add	ebx, ebx
   10042: 81 fb 00 fc ff ff            	cmp	ebx, 0xfffffc00
   10048: 75 e0                        	jne	0x1002a <.reg.gz_crc+0x2a>
   1004a: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   1004e: 85 ed                        	test	ebp, ebp
   10050: 74 67                        	je	0x100b9 <.reg.gz_crc+0xb9>
   10052: 83 fd 02                     	cmp	ebp, 0x2
   10055: 72 67                        	jb	0x100be <.reg.gz_crc+0xbe>
   10057: 83 fd 0a                     	cmp	ebp, 0xa
   1005a: 8b 04 24                     	mov	eax, dword ptr [esp]
   1005d: 72 69                        	jb	0x100c8 <.reg.gz_crc+0xc8>
   1005f: 8d 7d f7                     	lea	edi, [ebp - 0x9]
   10062: 31 db                        	xor	ebx, ebx
   10064: 4b                           	dec	ebx
   10065: 31 d2                        	xor	edx, edx
   10067: 31 f6                        	xor	esi, esi
   10069: 33 1c 30                     	xor	ebx, dword ptr [eax + esi]
   1006c: 88 da                        	mov	dl, bl
   1006e: c1 eb 08                     	shr	ebx, 0x8
   10071: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   10074: 88 da                        	mov	dl, bl
   10076: c1 eb 08                     	shr	ebx, 0x8
   10079: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   1007c: 88 da                        	mov	dl, bl
   1007e: c1 eb 08                     	shr	ebx, 0x8
   10081: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   10084: 88 da                        	mov	dl, bl
   10086: c1 eb 08                     	shr	ebx, 0x8
   10089: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   1008c: 33 5c 30 04                  	xor	ebx, dword ptr [eax + esi + 0x4]
   10090: 88 da                        	mov	dl, bl
   10092: c1 eb 08                     	shr	ebx, 0x8
   10095: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   10098: 88 da                        	mov	dl, bl
   1009a: c1 eb 08                     	shr	ebx, 0x8
   1009d: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   100a0: 88 da                        	mov	dl, bl
   100a2: c1 eb 08                     	shr	ebx, 0x8
   100a5: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   100a8: 88 da                        	mov	dl, bl
   100aa: c1 eb 08                     	shr	ebx, 0x8
   100ad: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   100b0: 83 c6 08                     	add	esi, 0x8
   100b3: 39 fe                        	cmp	esi, edi
   100b5: 72 b2                        	jb	0x10069 <.reg.gz_crc+0x69>
   100b7: eb 14                        	jmp	0x100cd <.reg.gz_crc+0xcd>
   100b9: 31 db                        	xor	ebx, ebx
   100bb: 4b                           	dec	ebx
   100bc: eb 52                        	jmp	0x10110 <.reg.gz_crc+0x110>
   100be: 31 f6                        	xor	esi, esi
   100c0: 31 db                        	xor	ebx, ebx
   100c2: 4b                           	dec	ebx
   100c3: 8b 04 24                     	mov	eax, dword ptr [esp]
   100c6: eb 37                        	jmp	0x100ff <.reg.gz_crc+0xff>
   100c8: 31 f6                        	xor	esi, esi
   100ca: 31 db                        	xor	ebx, ebx
   100cc: 4b                           	dec	ebx
   100cd: 8d 7d ff                     	lea	edi, [ebp - 0x1]
   100d0: bd ff 00 00 00               	mov	ebp, 0xff
   100d5: 0f b6 14 30                  	movzx	edx, byte ptr [eax + esi]
   100d9: 31 da                        	xor	edx, ebx
   100db: c1 eb 08                     	shr	ebx, 0x8
   100de: 21 ea                        	and	edx, ebp
   100e0: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   100e3: 0f b6 54 30 01               	movzx	edx, byte ptr [eax + esi + 0x1]
   100e8: 31 da                        	xor	edx, ebx
   100ea: c1 eb 08                     	shr	ebx, 0x8
   100ed: 21 ea                        	and	edx, ebp
   100ef: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   100f2: 83 c6 02                     	add	esi, 0x2
   100f5: 39 fe                        	cmp	esi, edi
   100f7: 72 dc                        	jb	0x100d5 <.reg.gz_crc+0xd5>
   100f9: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   100fd: eb 0d                        	jmp	0x1010c <.reg.gz_crc+0x10c>
   100ff: 0f b6 d3                     	movzx	edx, bl
   10102: 32 14 30                     	xor	dl, byte ptr [eax + esi]
   10105: c1 eb 08                     	shr	ebx, 0x8
   10108: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   1010b: 46                           	inc	esi
   1010c: 39 ee                        	cmp	esi, ebp
   1010e: 72 ef                        	jb	0x100ff <.reg.gz_crc+0xff>
   10110: f7 d3                        	not	ebx
   10112: 89 d8                        	mov	eax, ebx
   10114: 83 c4 0c                     	add	esp, 0xc
   10117: 5e                           	pop	esi
   10118: 5f                           	pop	edi
   10119: 5b                           	pop	ebx
   1011a: 5d                           	pop	ebp
   1011b: c3                           	ret

0001011c <.reg.gz_symbol>:
   1011c: 53                           	push	ebx
   1011d: 57                           	push	edi
   1011e: 56                           	push	esi
   1011f: 81 f9 90 00 00 00            	cmp	ecx, 0x90
   10125: 73 36                        	jae	0x1015d <.reg.gz_symbol+0x41>
   10127: 0f b6 b1 c0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119c0]
   1012e: 89 d7                        	mov	edi, edx
   10130: c1 ef 05                     	shr	edi, 0x5
   10133: 89 d1                        	mov	ecx, edx
   10135: 83 e1 1f                     	and	ecx, 0x1f
   10138: 75 07                        	jne	0x10141 <.reg.gz_symbol+0x25>
   1013a: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   10141: 89 f3                        	mov	ebx, esi
   10143: d3 e3                        	shl	ebx, cl
   10145: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   10148: 83 f9 19                     	cmp	ecx, 0x19
   1014b: 72 08                        	jb	0x10155 <.reg.gz_symbol+0x39>
   1014d: f6 d9                        	neg	cl
   1014f: d3 ee                        	shr	esi, cl
   10151: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   10155: 83 c2 08                     	add	edx, 0x8
   10158: e9 83 00 00 00               	jmp	0x101e0 <.reg.gz_symbol+0xc4>
   1015d: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10163: 73 37                        	jae	0x1019c <.reg.gz_symbol+0x80>
   10165: 0f b6 89 90 19 01 00         	movzx	ecx, byte ptr [ecx + 0x11990]
   1016c: 8d 74 09 01                  	lea	esi, [ecx + ecx + 0x1]
   10170: 89 d7                        	mov	edi, edx
   10172: c1 ef 05                     	shr	edi, 0x5
   10175: 89 d1                        	mov	ecx, edx
   10177: 83 e1 1f                     	and	ecx, 0x1f
   1017a: 75 07                        	jne	0x10183 <.reg.gz_symbol+0x67>
   1017c: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   10183: 89 f3                        	mov	ebx, esi
   10185: d3 e3                        	shl	ebx, cl
   10187: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   1018a: 83 f9 18                     	cmp	ecx, 0x18
   1018d: 72 08                        	jb	0x10197 <.reg.gz_symbol+0x7b>
   1018f: f6 d9                        	neg	cl
   10191: d3 ee                        	shr	esi, cl
   10193: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   10197: 83 c2 09                     	add	edx, 0x9
   1019a: eb 44                        	jmp	0x101e0 <.reg.gz_symbol+0xc4>
   1019c: 81 f9 18 01 00 00            	cmp	ecx, 0x118
   101a2: 73 42                        	jae	0x101e6 <.reg.gz_symbol+0xca>
   101a4: 81 c1 00 ff ff ff            	add	ecx, 0xffffff00
   101aa: 0f b6 c9                     	movzx	ecx, cl
   101ad: 0f b6 b1 90 19 01 00         	movzx	esi, byte ptr [ecx + 0x11990]
   101b4: d1 ee                        	shr	esi
   101b6: 89 d7                        	mov	edi, edx
   101b8: c1 ef 05                     	shr	edi, 0x5
   101bb: 89 d1                        	mov	ecx, edx
   101bd: 83 e1 1f                     	and	ecx, 0x1f
   101c0: 75 07                        	jne	0x101c9 <.reg.gz_symbol+0xad>
   101c2: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   101c9: 89 f3                        	mov	ebx, esi
   101cb: d3 e3                        	shl	ebx, cl
   101cd: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   101d0: 83 f9 1a                     	cmp	ecx, 0x1a
   101d3: 72 08                        	jb	0x101dd <.reg.gz_symbol+0xc1>
   101d5: f6 d9                        	neg	cl
   101d7: d3 ee                        	shr	esi, cl
   101d9: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   101dd: 83 c2 07                     	add	edx, 0x7
   101e0: 89 d0                        	mov	eax, edx
   101e2: 5e                           	pop	esi
   101e3: 5f                           	pop	edi
   101e4: 5b                           	pop	ebx
   101e5: c3                           	ret
   101e6: 83 c1 a8                     	add	ecx, -0x58
   101e9: 0f b6 c9                     	movzx	ecx, cl
   101ec: 0f b6 b1 90 19 01 00         	movzx	esi, byte ptr [ecx + 0x11990]
   101f3: e9 36 ff ff ff               	jmp	0x1012e <.reg.gz_symbol+0x12>

000101f8 <gz_block>:
   101f8: 55                           	push	ebp
   101f9: 53                           	push	ebx
   101fa: 57                           	push	edi
   101fb: 56                           	push	esi
   101fc: 83 ec 0c                     	sub	esp, 0xc
   101ff: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10203: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   10207: 8b 74 24 24                  	mov	esi, dword ptr [esp + 0x24]
   1020b: 31 db                        	xor	ebx, ebx
   1020d: 31 c0                        	xor	eax, eax
   1020f: b9 00 04 00 00               	mov	ecx, 0x400
   10214: f3 ab                        	rep		stosd	dword ptr es:[edi], eax
   10216: 80 4d 0a 03                  	or	byte ptr [ebp + 0xa], 0x3
   1021a: ba 53 00 00 00               	mov	edx, 0x53
   1021f: 85 f6                        	test	esi, esi
   10221: 0f 84 b2 02 00 00            	je	0x104d9 <gz_block+0x2e1>
   10227: 8d 43 02                     	lea	eax, [ebx + 0x2]
   1022a: 39 f0                        	cmp	eax, esi
   1022c: 0f 83 ce 00 00 00            	jae	0x10300 <gz_block+0x108>
   10232: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10236: 0f b6 0c 1f                  	movzx	ecx, byte ptr [edi + ebx]
   1023a: 0f b6 44 1f 01               	movzx	eax, byte ptr [edi + ebx + 0x1]
   1023f: 8d 34 89                     	lea	esi, [ecx + 4*ecx]
   10242: c1 e1 08                     	shl	ecx, 0x8
   10245: 29 f1                        	sub	ecx, esi
   10247: 0f b6 74 1f 02               	movzx	esi, byte ptr [edi + ebx + 0x2]
   1024c: 01 f1                        	add	ecx, esi
   1024e: 89 c6                        	mov	esi, eax
   10250: c1 e6 05                     	shl	esi, 0x5
   10253: 29 c6                        	sub	esi, eax
   10255: 8d 43 01                     	lea	eax, [ebx + 0x1]
   10258: 01 ce                        	add	esi, ecx
   1025a: 81 e6 ff 03 00 00            	and	esi, 0x3ff
   10260: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10264: 8b 2c b1                     	mov	ebp, dword ptr [ecx + 4*esi]
   10267: 89 04 b1                     	mov	dword ptr [ecx + 4*esi], eax
   1026a: 85 ed                        	test	ebp, ebp
   1026c: 0f 84 8e 00 00 00            	je	0x10300 <gz_block+0x108>
   10272: 8d 7d ff                     	lea	edi, [ebp - 0x1]
   10275: 8b 4c 24 20                  	mov	ecx, dword ptr [esp + 0x20]
   10279: 8d 34 19                     	lea	esi, [ecx + ebx]
   1027c: 01 cf                        	add	edi, ecx
   1027e: 8a 0e                        	mov	cl, byte ptr [esi]
   10280: 3a 0f                        	cmp	cl, byte ptr [edi]
   10282: 75 7c                        	jne	0x10300 <gz_block+0x108>
   10284: 89 6c 24 04                  	mov	dword ptr [esp + 0x4], ebp
   10288: 8b 6c 24 24                  	mov	ebp, dword ptr [esp + 0x24]
   1028c: 29 c5                        	sub	ebp, eax
   1028e: b9 01 01 00 00               	mov	ecx, 0x101
   10293: 39 cd                        	cmp	ebp, ecx
   10295: 72 05                        	jb	0x1029c <gz_block+0xa4>
   10297: bd 01 01 00 00               	mov	ebp, 0x101
   1029c: 39 44 24 24                  	cmp	dword ptr [esp + 0x24], eax
   102a0: 76 5e                        	jbe	0x10300 <gz_block+0x108>
   102a2: 46                           	inc	esi
   102a3: 47                           	inc	edi
   102a4: 89 6c 24 08                  	mov	dword ptr [esp + 0x8], ebp
   102a8: 8b 4c 24 08                  	mov	ecx, dword ptr [esp + 0x8]
   102ac: f3 a6                        	rep		cmpsb	byte ptr [esi], byte ptr es:[edi]
   102ae: 75 01                        	jne	0x102b1 <gz_block+0xb9>
   102b0: 49                           	dec	ecx
   102b1: 29 4c 24 08                  	sub	dword ptr [esp + 0x8], ecx
   102b5: 8b 44 24 08                  	mov	eax, dword ptr [esp + 0x8]
   102b9: 83 f8 02                     	cmp	eax, 0x2
   102bc: 76 42                        	jbe	0x10300 <gz_block+0x108>
   102be: 3d 02 01 00 00               	cmp	eax, 0x102
   102c3: 75 62                        	jne	0x10327 <gz_block+0x12f>
   102c5: 89 d0                        	mov	eax, edx
   102c7: c1 e8 05                     	shr	eax, 0x5
   102ca: 89 d1                        	mov	ecx, edx
   102cc: 83 e1 1f                     	and	ecx, 0x1f
   102cf: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   102d3: 75 07                        	jne	0x102dc <gz_block+0xe4>
   102d5: c7 04 87 00 00 00 00         	mov	dword ptr [edi + 4*eax], 0x0
   102dc: be a3 00 00 00               	mov	esi, 0xa3
   102e1: d3 e6                        	shl	esi, cl
   102e3: 09 34 87                     	or	dword ptr [edi + 4*eax], esi
   102e6: 83 f9 19                     	cmp	ecx, 0x19
   102e9: 72 0d                        	jb	0x102f8 <gz_block+0x100>
   102eb: f6 d9                        	neg	cl
   102ed: be a3 00 00 00               	mov	esi, 0xa3
   102f2: d3 ee                        	shr	esi, cl
   102f4: 89 74 87 04                  	mov	dword ptr [edi + 4*eax + 0x4], esi
   102f8: 83 c2 08                     	add	edx, 0x8
   102fb: e9 c0 00 00 00               	jmp	0x103c0 <gz_block+0x1c8>
   10300: 8b 44 24 20                  	mov	eax, dword ptr [esp + 0x20]
   10304: 0f b6 0c 18                  	movzx	ecx, byte ptr [eax + ebx]
   10308: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   1030c: 89 e8                        	mov	eax, ebp
   1030e: e8 09 fe ff ff               	call	0x1011c <.reg.gz_symbol>
   10313: 89 c2                        	mov	edx, eax
   10315: 43                           	inc	ebx
   10316: 8b 74 24 24                  	mov	esi, dword ptr [esp + 0x24]
   1031a: 39 f3                        	cmp	ebx, esi
   1031c: 0f 82 05 ff ff ff            	jb	0x10227 <gz_block+0x2f>
   10322: e9 b2 01 00 00               	jmp	0x104d9 <gz_block+0x2e1>
   10327: 8d 70 fd                     	lea	esi, [eax - 0x3]
   1032a: 83 fe 08                     	cmp	esi, 0x8
   1032d: 73 13                        	jae	0x10342 <gz_block+0x14a>
   1032f: 8d 88 fe 00 00 00            	lea	ecx, [eax + 0xfe]
   10335: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   10339: e8 de fd ff ff               	call	0x1011c <.reg.gz_symbol>
   1033e: 89 c2                        	mov	edx, eax
   10340: eb 7e                        	jmp	0x103c0 <gz_block+0x1c8>
   10342: 89 f0                        	mov	eax, esi
   10344: d1 e8                        	shr	eax
   10346: 83 f8 08                     	cmp	eax, 0x8
   10349: b9 01 00 00 00               	mov	ecx, 0x1
   1034e: 72 0f                        	jb	0x1035f <gz_block+0x167>
   10350: 89 f0                        	mov	eax, esi
   10352: c1 e8 04                     	shr	eax, 0x4
   10355: b9 01 00 00 00               	mov	ecx, 0x1
   1035a: 41                           	inc	ecx
   1035b: d1 e8                        	shr	eax
   1035d: 75 fb                        	jne	0x1035a <gz_block+0x162>
   1035f: 89 f0                        	mov	eax, esi
   10361: 89 cf                        	mov	edi, ecx
   10363: d3 e8                        	shr	eax, cl
   10365: 8d 8c b8 01 01 00 00         	lea	ecx, [eax + 4*edi + 0x101]
   1036c: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   10370: e8 a7 fd ff ff               	call	0x1011c <.reg.gz_symbol>
   10375: 89 c2                        	mov	edx, eax
   10377: 31 c0                        	xor	eax, eax
   10379: 40                           	inc	eax
   1037a: 89 f9                        	mov	ecx, edi
   1037c: 89 3c 24                     	mov	dword ptr [esp], edi
   1037f: d3 e0                        	shl	eax, cl
   10381: 48                           	dec	eax
   10382: 21 f0                        	and	eax, esi
   10384: 89 d6                        	mov	esi, edx
   10386: c1 ee 05                     	shr	esi, 0x5
   10389: 89 d1                        	mov	ecx, edx
   1038b: 83 e1 1f                     	and	ecx, 0x1f
   1038e: 75 0b                        	jne	0x1039b <gz_block+0x1a3>
   10390: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10394: c7 04 b7 00 00 00 00         	mov	dword ptr [edi + 4*esi], 0x0
   1039b: 89 c7                        	mov	edi, eax
   1039d: d3 e7                        	shl	edi, cl
   1039f: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   103a3: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   103a7: 8b 3c 24                     	mov	edi, dword ptr [esp]
   103aa: 01 cf                        	add	edi, ecx
   103ac: 83 ff 21                     	cmp	edi, 0x21
   103af: 72 0c                        	jb	0x103bd <gz_block+0x1c5>
   103b1: f6 d9                        	neg	cl
   103b3: d3 e8                        	shr	eax, cl
   103b5: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   103b9: 89 44 b1 04                  	mov	dword ptr [ecx + 4*esi + 0x4], eax
   103bd: 03 14 24                     	add	edx, dword ptr [esp]
   103c0: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   103c4: 89 d8                        	mov	eax, ebx
   103c6: 29 c8                        	sub	eax, ecx
   103c8: 83 f8 04                     	cmp	eax, 0x4
   103cb: 73 42                        	jae	0x1040f <gz_block+0x217>
   103cd: 0f b6 c0                     	movzx	eax, al
   103d0: 0f b6 80 90 19 01 00         	movzx	eax, byte ptr [eax + 0x11990]
   103d7: 89 d6                        	mov	esi, edx
   103d9: c1 ee 05                     	shr	esi, 0x5
   103dc: 89 d1                        	mov	ecx, edx
   103de: 83 e1 1f                     	and	ecx, 0x1f
   103e1: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   103e5: 75 08                        	jne	0x103ef <gz_block+0x1f7>
   103e7: c7 44 b5 00 00 00 00 00      	mov	dword ptr [ebp + 4*esi], 0x0
   103ef: c1 e8 03                     	shr	eax, 0x3
   103f2: 89 c7                        	mov	edi, eax
   103f4: d3 e7                        	shl	edi, cl
   103f6: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   103fa: 83 f9 1c                     	cmp	ecx, 0x1c
   103fd: 72 08                        	jb	0x10407 <gz_block+0x20f>
   103ff: f6 d9                        	neg	cl
   10401: d3 e8                        	shr	eax, cl
   10403: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   10407: 83 c2 05                     	add	edx, 0x5
   1040a: e9 c1 00 00 00               	jmp	0x104d0 <gz_block+0x2d8>
   1040f: 89 c1                        	mov	ecx, eax
   10411: d1 e9                        	shr	ecx
   10413: 83 f9 04                     	cmp	ecx, 0x4
   10416: b9 01 00 00 00               	mov	ecx, 0x1
   1041b: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   1041f: 72 11                        	jb	0x10432 <gz_block+0x23a>
   10421: 89 c1                        	mov	ecx, eax
   10423: c1 e9 03                     	shr	ecx, 0x3
   10426: be 01 00 00 00               	mov	esi, 0x1
   1042b: 46                           	inc	esi
   1042c: d1 e9                        	shr	ecx
   1042e: 75 fb                        	jne	0x1042b <gz_block+0x233>
   10430: 89 f1                        	mov	ecx, esi
   10432: 89 04 24                     	mov	dword ptr [esp], eax
   10435: d3 2c 24                     	shr	dword ptr [esp], cl
   10438: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   1043c: 8b 34 24                     	mov	esi, dword ptr [esp]
   1043f: 8d 0c 4e                     	lea	ecx, [esi + 2*ecx]
   10442: 0f b6 c9                     	movzx	ecx, cl
   10445: 0f b6 b1 90 19 01 00         	movzx	esi, byte ptr [ecx + 0x11990]
   1044c: 89 d7                        	mov	edi, edx
   1044e: c1 ef 05                     	shr	edi, 0x5
   10451: 89 d1                        	mov	ecx, edx
   10453: 83 e1 1f                     	and	ecx, 0x1f
   10456: 75 08                        	jne	0x10460 <gz_block+0x268>
   10458: c7 44 bd 00 00 00 00 00      	mov	dword ptr [ebp + 4*edi], 0x0
   10460: c1 ee 03                     	shr	esi, 0x3
   10463: 89 34 24                     	mov	dword ptr [esp], esi
   10466: 89 f5                        	mov	ebp, esi
   10468: d3 e5                        	shl	ebp, cl
   1046a: 89 fe                        	mov	esi, edi
   1046c: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10470: 09 2c b7                     	or	dword ptr [edi + 4*esi], ebp
   10473: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   10477: 83 f9 1c                     	cmp	ecx, 0x1c
   1047a: 72 0d                        	jb	0x10489 <gz_block+0x291>
   1047c: 89 f7                        	mov	edi, esi
   1047e: f6 d9                        	neg	cl
   10480: 8b 34 24                     	mov	esi, dword ptr [esp]
   10483: d3 ee                        	shr	esi, cl
   10485: 89 74 bd 04                  	mov	dword ptr [ebp + 4*edi + 0x4], esi
   10489: 83 c2 05                     	add	edx, 0x5
   1048c: 31 f6                        	xor	esi, esi
   1048e: 46                           	inc	esi
   1048f: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10493: d3 e6                        	shl	esi, cl
   10495: 4e                           	dec	esi
   10496: 21 f0                        	and	eax, esi
   10498: 89 d6                        	mov	esi, edx
   1049a: c1 ee 05                     	shr	esi, 0x5
   1049d: 89 d1                        	mov	ecx, edx
   1049f: 83 e1 1f                     	and	ecx, 0x1f
   104a2: 75 08                        	jne	0x104ac <gz_block+0x2b4>
   104a4: c7 44 b5 00 00 00 00 00      	mov	dword ptr [ebp + 4*esi], 0x0
   104ac: 89 04 24                     	mov	dword ptr [esp], eax
   104af: d3 24 24                     	shl	dword ptr [esp], cl
   104b2: 8b 3c 24                     	mov	edi, dword ptr [esp]
   104b5: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   104b9: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   104bd: 01 cf                        	add	edi, ecx
   104bf: 83 ff 21                     	cmp	edi, 0x21
   104c2: 72 08                        	jb	0x104cc <gz_block+0x2d4>
   104c4: f6 d9                        	neg	cl
   104c6: d3 e8                        	shr	eax, cl
   104c8: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   104cc: 03 54 24 04                  	add	edx, dword ptr [esp + 0x4]
   104d0: 03 5c 24 08                  	add	ebx, dword ptr [esp + 0x8]
   104d4: e9 3d fe ff ff               	jmp	0x10316 <gz_block+0x11e>
   104d9: 89 e8                        	mov	eax, ebp
   104db: b9 00 01 00 00               	mov	ecx, 0x100
   104e0: e8 37 fc ff ff               	call	0x1011c <.reg.gz_symbol>
   104e5: 83 c4 0c                     	add	esp, 0xc
   104e8: 5e                           	pop	esi
   104e9: 5f                           	pop	edi
   104ea: 5b                           	pop	ebx
   104eb: 5d                           	pop	ebp
   104ec: c3                           	ret

000104ed <gz_encode>:
   104ed: 55                           	push	ebp
   104ee: 53                           	push	ebx
   104ef: 57                           	push	edi
   104f0: 56                           	push	esi
   104f1: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   104f5: 81 ff 00 10 00 00            	cmp	edi, 0x1000
   104fb: 76 07                        	jbe	0x10504 <gz_encode+0x17>
   104fd: 31 c0                        	xor	eax, eax
   104ff: e9 fe 00 00 00               	jmp	0x10602 <gz_encode+0x115>
   10504: 8b 5c 24 20                  	mov	ebx, dword ptr [esp + 0x20]
   10508: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1050c: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   10510: c7 40 04 00 00 00 00         	mov	dword ptr [eax + 0x4], 0x0
   10517: c7 00 1f 8b 08 00            	mov	dword ptr [eax], 0x88b1f
   1051d: c7 40 08 00 ff 00 00         	mov	dword ptr [eax + 0x8], 0xff00
   10524: 53                           	push	ebx
   10525: 50                           	push	eax
   10526: 57                           	push	edi
   10527: 55                           	push	ebp
   10528: e8 cb fc ff ff               	call	0x101f8 <gz_block>
   1052d: 83 c4 10                     	add	esp, 0x10
   10530: 89 c6                        	mov	esi, eax
   10532: 83 c6 07                     	add	esi, 0x7
   10535: 89 e8                        	mov	eax, ebp
   10537: 89 fa                        	mov	edx, edi
   10539: 89 d9                        	mov	ecx, ebx
   1053b: e8 c0 fa ff ff               	call	0x10000 <.reg.gz_crc>
   10540: 0f b7 d8                     	movzx	ebx, ax
   10543: 89 f5                        	mov	ebp, esi
   10545: c1 ed 05                     	shr	ebp, 0x5
   10548: 89 f1                        	mov	ecx, esi
   1054a: 83 e1 18                     	and	ecx, 0x18
   1054d: 75 0b                        	jne	0x1055a <gz_encode+0x6d>
   1054f: 8b 54 24 1c                  	mov	edx, dword ptr [esp + 0x1c]
   10553: c7 04 aa 00 00 00 00         	mov	dword ptr [edx + 4*ebp], 0x0
   1055a: 83 e6 f8                     	and	esi, -0x8
   1055d: 89 da                        	mov	edx, ebx
   1055f: d3 e2                        	shl	edx, cl
   10561: 8b 7c 24 1c                  	mov	edi, dword ptr [esp + 0x1c]
   10565: 09 14 af                     	or	dword ptr [edi + 4*ebp], edx
   10568: 83 f9 11                     	cmp	ecx, 0x11
   1056b: 72 0c                        	jb	0x10579 <gz_encode+0x8c>
   1056d: f6 d9                        	neg	cl
   1056f: d3 eb                        	shr	ebx, cl
   10571: 8b 4c 24 1c                  	mov	ecx, dword ptr [esp + 0x1c]
   10575: 89 5c a9 04                  	mov	dword ptr [ecx + 4*ebp + 0x4], ebx
   10579: 8d 4e 10                     	lea	ecx, [esi + 0x10]
   1057c: c1 e8 10                     	shr	eax, 0x10
   1057f: 89 ca                        	mov	edx, ecx
   10581: c1 ea 05                     	shr	edx, 0x5
   10584: 83 e1 1f                     	and	ecx, 0x1f
   10587: 8b 6c 24 1c                  	mov	ebp, dword ptr [esp + 0x1c]
   1058b: 75 08                        	jne	0x10595 <gz_encode+0xa8>
   1058d: c7 44 95 00 00 00 00 00      	mov	dword ptr [ebp + 4*edx], 0x0
   10595: 89 c3                        	mov	ebx, eax
   10597: d3 e3                        	shl	ebx, cl
   10599: 09 5c 95 00                  	or	dword ptr [ebp + 4*edx], ebx
   1059d: 83 f9 11                     	cmp	ecx, 0x11
   105a0: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   105a4: 72 08                        	jb	0x105ae <gz_encode+0xc1>
   105a6: f6 d9                        	neg	cl
   105a8: d3 e8                        	shr	eax, cl
   105aa: 89 44 95 04                  	mov	dword ptr [ebp + 4*edx + 0x4], eax
   105ae: 8d 4e 20                     	lea	ecx, [esi + 0x20]
   105b1: 89 c8                        	mov	eax, ecx
   105b3: c1 e8 05                     	shr	eax, 0x5
   105b6: 83 e1 1f                     	and	ecx, 0x1f
   105b9: 75 08                        	jne	0x105c3 <gz_encode+0xd6>
   105bb: c7 44 85 00 00 00 00 00      	mov	dword ptr [ebp + 4*eax], 0x0
   105c3: 89 fa                        	mov	edx, edi
   105c5: d3 e2                        	shl	edx, cl
   105c7: 09 54 85 00                  	or	dword ptr [ebp + 4*eax], edx
   105cb: 83 f9 11                     	cmp	ecx, 0x11
   105ce: 72 08                        	jb	0x105d8 <gz_encode+0xeb>
   105d0: f6 d9                        	neg	cl
   105d2: d3 ef                        	shr	edi, cl
   105d4: 89 7c 85 04                  	mov	dword ptr [ebp + 4*eax + 0x4], edi
   105d8: 8d 4e 30                     	lea	ecx, [esi + 0x30]
   105db: 89 c8                        	mov	eax, ecx
   105dd: c1 e8 05                     	shr	eax, 0x5
   105e0: 83 e1 1f                     	and	ecx, 0x1f
   105e3: 75 08                        	jne	0x105ed <gz_encode+0x100>
   105e5: c7 44 85 00 00 00 00 00      	mov	dword ptr [ebp + 4*eax], 0x0
   105ed: 83 f9 11                     	cmp	ecx, 0x11
   105f0: 72 08                        	jb	0x105fa <gz_encode+0x10d>
   105f2: c7 44 85 04 00 00 00 00      	mov	dword ptr [ebp + 4*eax + 0x4], 0x0
   105fa: 83 c6 40                     	add	esi, 0x40
   105fd: c1 ee 03                     	shr	esi, 0x3
   10600: 89 f0                        	mov	eax, esi
   10602: 5e                           	pop	esi
   10603: 5f                           	pop	edi
   10604: 5b                           	pop	ebx
   10605: 5d                           	pop	ebp
   10606: c3                           	ret

00010607 <gz_unpack>:
   10607: 55                           	push	ebp
   10608: 53                           	push	ebx
   10609: 57                           	push	edi
   1060a: 56                           	push	esi
   1060b: 83 ec 0c                     	sub	esp, 0xc
   1060e: 83 7c 24 24 54               	cmp	dword ptr [esp + 0x24], 0x54
   10613: 0f 82 4a 02 00 00            	jb	0x10863 <gz_unpack+0x25c>
   10619: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1061d: 31 db                        	xor	ebx, ebx
   1061f: bd 53 00 00 00               	mov	ebp, 0x53
   10624: be ff 01 00 00               	mov	esi, 0x1ff
   10629: 89 ea                        	mov	edx, ebp
   1062b: 89 e8                        	mov	eax, ebp
   1062d: c1 e8 03                     	shr	eax, 0x3
   10630: 0f b7 04 07                  	movzx	eax, word ptr [edi + eax]
   10634: 89 d1                        	mov	ecx, edx
   10636: 80 e1 07                     	and	cl, 0x7
   10639: d3 e8                        	shr	eax, cl
   1063b: 21 f0                        	and	eax, esi
   1063d: 0f b7 84 00 b0 1a 01 00      	movzx	eax, word ptr [eax + eax + 0x11ab0]
   10645: 89 c5                        	mov	ebp, eax
   10647: c1 ed 0c                     	shr	ebp, 0xc
   1064a: 01 d5                        	add	ebp, edx
   1064c: 21 f0                        	and	eax, esi
   1064e: 3d 00 01 00 00               	cmp	eax, 0x100
   10653: 73 29                        	jae	0x1067e <gz_unpack+0x77>
   10655: 39 5c 24 2c                  	cmp	dword ptr [esp + 0x2c], ebx
   10659: 0f 86 04 02 00 00            	jbe	0x10863 <gz_unpack+0x25c>
   1065f: 89 d9                        	mov	ecx, ebx
   10661: 81 e1 ff ff ff 1f            	and	ecx, 0x1fffffff
   10667: 03 4c 24 28                  	add	ecx, dword ptr [esp + 0x28]
   1066b: f6 c3 03                     	test	bl, 0x3
   1066e: 75 06                        	jne	0x10676 <gz_unpack+0x6f>
   10670: c7 01 00 00 00 00            	mov	dword ptr [ecx], 0x0
   10676: 88 01                        	mov	byte ptr [ecx], al
   10678: 43                           	inc	ebx
   10679: e9 db 01 00 00               	jmp	0x10859 <gz_unpack+0x252>
   1067e: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10683: 0f 87 da 01 00 00            	ja	0x10863 <gz_unpack+0x25c>
   10689: 3d 00 01 00 00               	cmp	eax, 0x100
   1068e: 0f 84 d9 01 00 00            	je	0x1086d <gz_unpack+0x266>
   10694: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10699: ba 02 01 00 00               	mov	edx, 0x102
   1069e: 74 76                        	je	0x10716 <gz_unpack+0x10f>
   106a0: 3d 09 01 00 00               	cmp	eax, 0x109
   106a5: 73 08                        	jae	0x106af <gz_unpack+0xa8>
   106a7: 8d 90 02 ff ff ff            	lea	edx, [eax - 0xfe]
   106ad: eb 67                        	jmp	0x10716 <gz_unpack+0x10f>
   106af: 8d b0 ff fe ff ff            	lea	esi, [eax - 0x101]
   106b5: 89 f1                        	mov	ecx, esi
   106b7: c1 e9 02                     	shr	ecx, 0x2
   106ba: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   106be: 49                           	dec	ecx
   106bf: 83 e6 03                     	and	esi, 0x3
   106c2: 83 ce 04                     	or	esi, 0x4
   106c5: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   106c9: d3 e6                        	shl	esi, cl
   106cb: 89 fa                        	mov	edx, edi
   106cd: 89 ef                        	mov	edi, ebp
   106cf: c1 ef 05                     	shr	edi, 0x5
   106d2: 89 e9                        	mov	ecx, ebp
   106d4: 83 e1 1f                     	and	ecx, 0x1f
   106d7: 8b 14 ba                     	mov	edx, dword ptr [edx + 4*edi]
   106da: d3 ea                        	shr	edx, cl
   106dc: 89 14 24                     	mov	dword ptr [esp], edx
   106df: 8b 54 24 08                  	mov	edx, dword ptr [esp + 0x8]
   106e3: 8d 54 11 ff                  	lea	edx, [ecx + edx - 0x1]
   106e7: 83 fa 21                     	cmp	edx, 0x21
   106ea: 72 13                        	jb	0x106ff <gz_unpack+0xf8>
   106ec: 8b 54 24 20                  	mov	edx, dword ptr [esp + 0x20]
   106f0: 8b 54 ba 04                  	mov	edx, dword ptr [edx + 4*edi + 0x4]
   106f4: f6 d9                        	neg	cl
   106f6: d3 e2                        	shl	edx, cl
   106f8: 8b 3c 24                     	mov	edi, dword ptr [esp]
   106fb: 09 d7                        	or	edi, edx
   106fd: eb 03                        	jmp	0x10702 <gz_unpack+0xfb>
   106ff: 8b 3c 24                     	mov	edi, dword ptr [esp]
   10702: 31 d2                        	xor	edx, edx
   10704: 42                           	inc	edx
   10705: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10709: d3 e2                        	shl	edx, cl
   1070b: 4a                           	dec	edx
   1070c: 21 fa                        	and	edx, edi
   1070e: 8d 54 16 03                  	lea	edx, [esi + edx + 0x3]
   10712: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10716: 8d 88 f7 fe ff ff            	lea	ecx, [eax - 0x109]
   1071c: 83 f9 14                     	cmp	ecx, 0x14
   1071f: 73 0c                        	jae	0x1072d <gz_unpack+0x126>
   10721: 05 ff fe ff ff               	add	eax, 0xfffffeff
   10726: c1 e8 02                     	shr	eax, 0x2
   10729: 8d 6c 28 ff                  	lea	ebp, [eax + ebp - 0x1]
   1072d: 89 ee                        	mov	esi, ebp
   1072f: c1 ee 05                     	shr	esi, 0x5
   10732: 89 e9                        	mov	ecx, ebp
   10734: 83 e1 1f                     	and	ecx, 0x1f
   10737: 8b 04 b7                     	mov	eax, dword ptr [edi + 4*esi]
   1073a: d3 e8                        	shr	eax, cl
   1073c: 83 f9 1c                     	cmp	ecx, 0x1c
   1073f: 72 0a                        	jb	0x1074b <gz_unpack+0x144>
   10741: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10745: f6 d9                        	neg	cl
   10747: d3 e6                        	shl	esi, cl
   10749: 09 f0                        	or	eax, esi
   1074b: 83 e0 1f                     	and	eax, 0x1f
   1074e: 0f b6 80 90 19 01 00         	movzx	eax, byte ptr [eax + 0x11990]
   10755: c1 e8 03                     	shr	eax, 0x3
   10758: 83 f8 1d                     	cmp	eax, 0x1d
   1075b: 0f 87 02 01 00 00            	ja	0x10863 <gz_unpack+0x25c>
   10761: 83 c5 05                     	add	ebp, 0x5
   10764: 83 f8 04                     	cmp	eax, 0x4
   10767: 72 4b                        	jb	0x107b4 <gz_unpack+0x1ad>
   10769: 89 c1                        	mov	ecx, eax
   1076b: d1 e9                        	shr	ecx
   1076d: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   10771: 49                           	dec	ecx
   10772: 83 e0 01                     	and	eax, 0x1
   10775: 83 c8 02                     	or	eax, 0x2
   10778: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   1077c: d3 e0                        	shl	eax, cl
   1077e: 89 ee                        	mov	esi, ebp
   10780: c1 ee 05                     	shr	esi, 0x5
   10783: 89 e9                        	mov	ecx, ebp
   10785: 83 e1 1f                     	and	ecx, 0x1f
   10788: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1078c: 8b 3c b7                     	mov	edi, dword ptr [edi + 4*esi]
   1078f: d3 ef                        	shr	edi, cl
   10791: 89 3c 24                     	mov	dword ptr [esp], edi
   10794: 8b 7c 24 08                  	mov	edi, dword ptr [esp + 0x8]
   10798: 8d 7c 39 ff                  	lea	edi, [ecx + edi - 0x1]
   1079c: 83 ff 21                     	cmp	edi, 0x21
   1079f: 72 16                        	jb	0x107b7 <gz_unpack+0x1b0>
   107a1: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   107a5: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   107a9: f6 d9                        	neg	cl
   107ab: d3 e6                        	shl	esi, cl
   107ad: 8b 3c 24                     	mov	edi, dword ptr [esp]
   107b0: 09 f7                        	or	edi, esi
   107b2: eb 06                        	jmp	0x107ba <gz_unpack+0x1b3>
   107b4: 40                           	inc	eax
   107b5: eb 15                        	jmp	0x107cc <gz_unpack+0x1c5>
   107b7: 8b 3c 24                     	mov	edi, dword ptr [esp]
   107ba: 31 f6                        	xor	esi, esi
   107bc: 46                           	inc	esi
   107bd: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   107c1: d3 e6                        	shl	esi, cl
   107c3: 4e                           	dec	esi
   107c4: 21 fe                        	and	esi, edi
   107c6: 8d 44 30 01                  	lea	eax, [eax + esi + 0x1]
   107ca: 01 cd                        	add	ebp, ecx
   107cc: 39 d8                        	cmp	eax, ebx
   107ce: 0f 87 8f 00 00 00            	ja	0x10863 <gz_unpack+0x25c>
   107d4: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   107d8: 29 d9                        	sub	ecx, ebx
   107da: 39 ca                        	cmp	edx, ecx
   107dc: 0f 87 81 00 00 00            	ja	0x10863 <gz_unpack+0x25c>
   107e2: 85 d2                        	test	edx, edx
   107e4: 74 6a                        	je	0x10850 <gz_unpack+0x249>
   107e6: 89 d9                        	mov	ecx, ebx
   107e8: 09 d1                        	or	ecx, edx
   107ea: 81 f9 ff ff ff 0f            	cmp	ecx, 0xfffffff
   107f0: 77 33                        	ja	0x10825 <gz_unpack+0x21e>
   107f2: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   107f5: 39 d9                        	cmp	ecx, ebx
   107f7: 73 2c                        	jae	0x10825 <gz_unpack+0x21e>
   107f9: 85 d2                        	test	edx, edx
   107fb: 74 28                        	je	0x10825 <gz_unpack+0x21e>
   107fd: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   10801: 8d 3c 19                     	lea	edi, [ecx + ebx]
   10804: 89 fe                        	mov	esi, edi
   10806: 29 c6                        	sub	esi, eax
   10808: 01 d3                        	add	ebx, edx
   1080a: 89 d8                        	mov	eax, ebx
   1080c: f7 d8                        	neg	eax
   1080e: 83 e0 03                     	and	eax, 0x3
   10811: 89 44 24 04                  	mov	dword ptr [esp + 0x4], eax
   10815: 31 c0                        	xor	eax, eax
   10817: 89 d1                        	mov	ecx, edx
   10819: 8b 54 24 04                  	mov	edx, dword ptr [esp + 0x4]
   1081d: f3 a4                        	rep		movsb	byte ptr es:[edi], byte ptr [esi]
   1081f: 89 d1                        	mov	ecx, edx
   10821: f3 aa                        	rep		stosb	byte ptr es:[edi], al
   10823: eb 2b                        	jmp	0x10850 <gz_unpack+0x249>
   10825: f7 d8                        	neg	eax
   10827: 4a                           	dec	edx
   10828: 8d 0c 18                     	lea	ecx, [eax + ebx]
   1082b: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   1082f: 0f b6 0c 0f                  	movzx	ecx, byte ptr [edi + ecx]
   10833: 89 de                        	mov	esi, ebx
   10835: 81 e6 ff ff ff 1f            	and	esi, 0x1fffffff
   1083b: 01 fe                        	add	esi, edi
   1083d: f6 c3 03                     	test	bl, 0x3
   10840: 75 06                        	jne	0x10848 <gz_unpack+0x241>
   10842: c7 06 00 00 00 00            	mov	dword ptr [esi], 0x0
   10848: 88 0e                        	mov	byte ptr [esi], cl
   1084a: 43                           	inc	ebx
   1084b: 83 c2 ff                     	add	edx, -0x1
   1084e: 72 d8                        	jb	0x10828 <gz_unpack+0x221>
   10850: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10854: be ff 01 00 00               	mov	esi, 0x1ff
   10859: 3b 6c 24 24                  	cmp	ebp, dword ptr [esp + 0x24]
   1085d: 0f 82 c6 fd ff ff            	jb	0x10629 <gz_unpack+0x22>
   10863: 31 c0                        	xor	eax, eax
   10865: 83 c4 0c                     	add	esp, 0xc
   10868: 5e                           	pop	esi
   10869: 5f                           	pop	edi
   1086a: 5b                           	pop	ebx
   1086b: 5d                           	pop	ebp
   1086c: c3                           	ret
   1086d: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10871: 31 d9                        	xor	ecx, ebx
   10873: 83 c5 07                     	add	ebp, 0x7
   10876: 33 6c 24 24                  	xor	ebp, dword ptr [esp + 0x24]
   1087a: c1 ed 03                     	shr	ebp, 0x3
   1087d: 31 c0                        	xor	eax, eax
   1087f: 09 cd                        	or	ebp, ecx
   10881: 0f 94 c0                     	sete	al
   10884: eb df                        	jmp	0x10865 <gz_unpack+0x25e>

00010886 <gz_decode>:
   10886: 55                           	push	ebp
   10887: 53                           	push	ebx
   10888: 57                           	push	edi
   10889: 56                           	push	esi
   1088a: 8b 44 24 18                  	mov	eax, dword ptr [esp + 0x18]
   1088e: 8d 48 ec                     	lea	ecx, [eax - 0x14]
   10891: 81 f9 ec 1f 00 00            	cmp	ecx, 0x1fec
   10897: 0f 87 87 00 00 00            	ja	0x10924 <gz_decode+0x9e>
   1089d: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   108a1: 81 7d 00 1f 8b 08 00         	cmp	dword ptr [ebp], 0x88b1f
   108a8: 75 7a                        	jne	0x10924 <gz_decode+0x9e>
   108aa: 0f b7 4d 0a                  	movzx	ecx, word ptr [ebp + 0xa]
   108ae: 83 e1 07                     	and	ecx, 0x7
   108b1: 83 f9 03                     	cmp	ecx, 0x3
   108b4: 75 6e                        	jne	0x10924 <gz_decode+0x9e>
   108b6: 8d 1c c5 c0 ff ff ff         	lea	ebx, [8*eax - 0x40]
   108bd: 8d 0c c5 e0 ff ff ff         	lea	ecx, [8*eax - 0x20]
   108c4: 89 ca                        	mov	edx, ecx
   108c6: c1 ea 05                     	shr	edx, 0x5
   108c9: 83 e1 18                     	and	ecx, 0x18
   108cc: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108d0: d3 e8                        	shr	eax, cl
   108d2: 83 f9 11                     	cmp	ecx, 0x11
   108d5: 72 0a                        	jb	0x108e1 <gz_decode+0x5b>
   108d7: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108db: f6 d9                        	neg	cl
   108dd: d3 e2                        	shl	edx, cl
   108df: 09 d0                        	or	eax, edx
   108e1: 0f b7 f0                     	movzx	esi, ax
   108e4: 8d 4b 30                     	lea	ecx, [ebx + 0x30]
   108e7: 89 ca                        	mov	edx, ecx
   108e9: c1 ea 05                     	shr	edx, 0x5
   108ec: 83 e1 1f                     	and	ecx, 0x1f
   108ef: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108f3: d3 e8                        	shr	eax, cl
   108f5: 83 f9 11                     	cmp	ecx, 0x11
   108f8: 72 0a                        	jb	0x10904 <gz_decode+0x7e>
   108fa: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108fe: f6 d9                        	neg	cl
   10900: d3 e2                        	shl	edx, cl
   10902: 09 d0                        	or	eax, edx
   10904: 81 fe 00 10 00 00            	cmp	esi, 0x1000
   1090a: 77 18                        	ja	0x10924 <gz_decode+0x9e>
   1090c: 66 85 c0                     	test	ax, ax
   1090f: 75 13                        	jne	0x10924 <gz_decode+0x9e>
   10911: 56                           	push	esi
   10912: ff 74 24 20                  	push	dword ptr [esp + 0x20]
   10916: 53                           	push	ebx
   10917: 55                           	push	ebp
   10918: e8 ea fc ff ff               	call	0x10607 <gz_unpack>
   1091d: 83 c4 10                     	add	esp, 0x10
   10920: 85 c0                        	test	eax, eax
   10922: 75 07                        	jne	0x1092b <gz_decode+0xa5>
   10924: 31 c0                        	xor	eax, eax
   10926: 5e                           	pop	esi
   10927: 5f                           	pop	edi
   10928: 5b                           	pop	ebx
   10929: 5d                           	pop	ebp
   1092a: c3                           	ret
   1092b: 89 da                        	mov	edx, ebx
   1092d: c1 ea 05                     	shr	edx, 0x5
   10930: 89 d9                        	mov	ecx, ebx
   10932: 83 e1 1f                     	and	ecx, 0x1f
   10935: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   10939: d3 e8                        	shr	eax, cl
   1093b: 83 f9 11                     	cmp	ecx, 0x11
   1093e: 72 0a                        	jb	0x1094a <gz_decode+0xc4>
   10940: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10944: f6 d9                        	neg	cl
   10946: d3 e2                        	shl	edx, cl
   10948: 09 d0                        	or	eax, edx
   1094a: 0f b7 f8                     	movzx	edi, ax
   1094d: 83 c3 10                     	add	ebx, 0x10
   10950: 89 da                        	mov	edx, ebx
   10952: c1 ea 05                     	shr	edx, 0x5
   10955: 83 e3 1f                     	and	ebx, 0x1f
   10958: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1095c: 89 d9                        	mov	ecx, ebx
   1095e: d3 e8                        	shr	eax, cl
   10960: 83 fb 11                     	cmp	ebx, 0x11
   10963: 72 0c                        	jb	0x10971 <gz_decode+0xeb>
   10965: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10969: f6 db                        	neg	bl
   1096b: 89 d9                        	mov	ecx, ebx
   1096d: d3 e2                        	shl	edx, cl
   1096f: 09 d0                        	or	eax, edx
   10971: c1 e0 10                     	shl	eax, 0x10
   10974: 09 c7                        	or	edi, eax
   10976: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1097a: 89 f2                        	mov	edx, esi
   1097c: 8b 4c 24 20                  	mov	ecx, dword ptr [esp + 0x20]
   10980: e8 7b f6 ff ff               	call	0x10000 <.reg.gz_crc>
   10985: 31 c9                        	xor	ecx, ecx
   10987: 39 f8                        	cmp	eax, edi
   10989: 0f 94 c1                     	sete	cl
   1098c: 89 c8                        	mov	eax, ecx
   1098e: eb 96                        	jmp	0x10926 <gz_decode+0xa0>
