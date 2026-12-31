
build/x86/pentium-tiny:	file format elf32-i386

Disassembly of section .text:

00010000 <.reg.gz_crc>:
   10000: 55                           	push	ebp
   10001: 53                           	push	ebx
   10002: 57                           	push	edi
   10003: 56                           	push	esi
   10004: 83 ec 0c                     	sub	esp, 0xc
   10007: 89 54 24 04                  	mov	dword ptr [esp + 0x4], edx
   1000b: 89 04 24                     	mov	dword ptr [esp], eax
   1000e: c7 44 24 08 80 1a 01 00      	mov	dword ptr [esp + 0x8], 0x11a80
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
   100bc: eb 53                        	jmp	0x10111 <.reg.gz_crc+0x111>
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
   100fd: eb 0e                        	jmp	0x1010d <.reg.gz_crc+0x10d>
   100ff: 31 d2                        	xor	edx, edx
   10101: 88 da                        	mov	dl, bl
   10103: 32 14 30                     	xor	dl, byte ptr [eax + esi]
   10106: c1 eb 08                     	shr	ebx, 0x8
   10109: 33 1c 91                     	xor	ebx, dword ptr [ecx + 4*edx]
   1010c: 46                           	inc	esi
   1010d: 39 ee                        	cmp	esi, ebp
   1010f: 72 ee                        	jb	0x100ff <.reg.gz_crc+0xff>
   10111: f7 d3                        	not	ebx
   10113: 89 d8                        	mov	eax, ebx
   10115: 83 c4 0c                     	add	esp, 0xc
   10118: 5e                           	pop	esi
   10119: 5f                           	pop	edi
   1011a: 5b                           	pop	ebx
   1011b: 5d                           	pop	ebp
   1011c: c3                           	ret

0001011d <.reg.gz_symbol>:
   1011d: 53                           	push	ebx
   1011e: 57                           	push	edi
   1011f: 56                           	push	esi
   10120: 81 f9 90 00 00 00            	cmp	ecx, 0x90
   10126: 73 30                        	jae	0x10158 <.reg.gz_symbol+0x3b>
   10128: 0f b6 b1 b0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119b0]
   1012f: 89 d7                        	mov	edi, edx
   10131: c1 ef 05                     	shr	edi, 0x5
   10134: 89 d1                        	mov	ecx, edx
   10136: 83 e1 1f                     	and	ecx, 0x1f
   10139: 75 04                        	jne	0x1013f <.reg.gz_symbol+0x22>
   1013b: 83 24 b8 00                  	and	dword ptr [eax + 4*edi], 0x0
   1013f: 89 f3                        	mov	ebx, esi
   10141: d3 e3                        	shl	ebx, cl
   10143: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   10146: 83 f9 19                     	cmp	ecx, 0x19
   10149: 72 08                        	jb	0x10153 <.reg.gz_symbol+0x36>
   1014b: f6 d9                        	neg	cl
   1014d: d3 ee                        	shr	esi, cl
   1014f: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   10153: 83 c2 08                     	add	edx, 0x8
   10156: eb 7d                        	jmp	0x101d5 <.reg.gz_symbol+0xb8>
   10158: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   1015e: 73 34                        	jae	0x10194 <.reg.gz_symbol+0x77>
   10160: 0f b6 89 80 19 01 00         	movzx	ecx, byte ptr [ecx + 0x11980]
   10167: 8d 74 09 01                  	lea	esi, [ecx + ecx + 0x1]
   1016b: 89 d7                        	mov	edi, edx
   1016d: c1 ef 05                     	shr	edi, 0x5
   10170: 89 d1                        	mov	ecx, edx
   10172: 83 e1 1f                     	and	ecx, 0x1f
   10175: 75 04                        	jne	0x1017b <.reg.gz_symbol+0x5e>
   10177: 83 24 b8 00                  	and	dword ptr [eax + 4*edi], 0x0
   1017b: 89 f3                        	mov	ebx, esi
   1017d: d3 e3                        	shl	ebx, cl
   1017f: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   10182: 83 f9 18                     	cmp	ecx, 0x18
   10185: 72 08                        	jb	0x1018f <.reg.gz_symbol+0x72>
   10187: f6 d9                        	neg	cl
   10189: d3 ee                        	shr	esi, cl
   1018b: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   1018f: 83 c2 09                     	add	edx, 0x9
   10192: eb 41                        	jmp	0x101d5 <.reg.gz_symbol+0xb8>
   10194: 81 f9 18 01 00 00            	cmp	ecx, 0x118
   1019a: 73 3f                        	jae	0x101db <.reg.gz_symbol+0xbe>
   1019c: 81 c1 00 ff ff ff            	add	ecx, 0xffffff00
   101a2: 0f b6 c9                     	movzx	ecx, cl
   101a5: 0f b6 b1 80 19 01 00         	movzx	esi, byte ptr [ecx + 0x11980]
   101ac: d1 ee                        	shr	esi
   101ae: 89 d7                        	mov	edi, edx
   101b0: c1 ef 05                     	shr	edi, 0x5
   101b3: 89 d1                        	mov	ecx, edx
   101b5: 83 e1 1f                     	and	ecx, 0x1f
   101b8: 75 04                        	jne	0x101be <.reg.gz_symbol+0xa1>
   101ba: 83 24 b8 00                  	and	dword ptr [eax + 4*edi], 0x0
   101be: 89 f3                        	mov	ebx, esi
   101c0: d3 e3                        	shl	ebx, cl
   101c2: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   101c5: 83 f9 1a                     	cmp	ecx, 0x1a
   101c8: 72 08                        	jb	0x101d2 <.reg.gz_symbol+0xb5>
   101ca: f6 d9                        	neg	cl
   101cc: d3 ee                        	shr	esi, cl
   101ce: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   101d2: 83 c2 07                     	add	edx, 0x7
   101d5: 89 d0                        	mov	eax, edx
   101d7: 5e                           	pop	esi
   101d8: 5f                           	pop	edi
   101d9: 5b                           	pop	ebx
   101da: c3                           	ret
   101db: 83 c1 a8                     	add	ecx, -0x58
   101de: 0f b6 c9                     	movzx	ecx, cl
   101e1: 0f b6 b1 80 19 01 00         	movzx	esi, byte ptr [ecx + 0x11980]
   101e8: e9 42 ff ff ff               	jmp	0x1012f <.reg.gz_symbol+0x12>

000101ed <gz_block>:
   101ed: 55                           	push	ebp
   101ee: 53                           	push	ebx
   101ef: 57                           	push	edi
   101f0: 56                           	push	esi
   101f1: 83 ec 10                     	sub	esp, 0x10
   101f4: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   101f8: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   101fc: 8b 74 24 28                  	mov	esi, dword ptr [esp + 0x28]
   10200: 31 db                        	xor	ebx, ebx
   10202: 31 c0                        	xor	eax, eax
   10204: b9 00 04 00 00               	mov	ecx, 0x400
   10209: f3 ab                        	rep		stosd	dword ptr es:[edi], eax
   1020b: 80 4d 0a 03                  	or	byte ptr [ebp + 0xa], 0x3
   1020f: 6a 53                        	push	0x53
   10211: 5a                           	pop	edx
   10212: 85 f6                        	test	esi, esi
   10214: 0f 84 b1 02 00 00            	je	0x104cb <gz_block+0x2de>
   1021a: 8d 43 02                     	lea	eax, [ebx + 0x2]
   1021d: 39 f0                        	cmp	eax, esi
   1021f: 0f 83 cb 00 00 00            	jae	0x102f0 <gz_block+0x103>
   10225: 8b 7c 24 24                  	mov	edi, dword ptr [esp + 0x24]
   10229: 0f b6 0c 1f                  	movzx	ecx, byte ptr [edi + ebx]
   1022d: 0f b6 44 1f 01               	movzx	eax, byte ptr [edi + ebx + 0x1]
   10232: 8d 34 89                     	lea	esi, [ecx + 4*ecx]
   10235: c1 e1 08                     	shl	ecx, 0x8
   10238: 29 f1                        	sub	ecx, esi
   1023a: 0f b6 74 1f 02               	movzx	esi, byte ptr [edi + ebx + 0x2]
   1023f: 6b f8 1f                     	imul	edi, eax, 0x1f
   10242: 01 f7                        	add	edi, esi
   10244: 8d 43 01                     	lea	eax, [ebx + 0x1]
   10247: 01 cf                        	add	edi, ecx
   10249: 81 e7 ff 03 00 00            	and	edi, 0x3ff
   1024f: 8b 4c 24 30                  	mov	ecx, dword ptr [esp + 0x30]
   10253: 8b 2c b9                     	mov	ebp, dword ptr [ecx + 4*edi]
   10256: 89 04 b9                     	mov	dword ptr [ecx + 4*edi], eax
   10259: 85 ed                        	test	ebp, ebp
   1025b: 0f 84 8f 00 00 00            	je	0x102f0 <gz_block+0x103>
   10261: 8d 7d ff                     	lea	edi, [ebp - 0x1]
   10264: 8b 4c 24 24                  	mov	ecx, dword ptr [esp + 0x24]
   10268: 8d 34 19                     	lea	esi, [ecx + ebx]
   1026b: 01 cf                        	add	edi, ecx
   1026d: 8a 0e                        	mov	cl, byte ptr [esi]
   1026f: 3a 0f                        	cmp	cl, byte ptr [edi]
   10271: 75 7d                        	jne	0x102f0 <gz_block+0x103>
   10273: 89 6c 24 04                  	mov	dword ptr [esp + 0x4], ebp
   10277: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   1027b: 29 c5                        	sub	ebp, eax
   1027d: b9 01 01 00 00               	mov	ecx, 0x101
   10282: 39 cd                        	cmp	ebp, ecx
   10284: 72 05                        	jb	0x1028b <gz_block+0x9e>
   10286: bd 01 01 00 00               	mov	ebp, 0x101
   1028b: 39 44 24 28                  	cmp	dword ptr [esp + 0x28], eax
   1028f: 76 5f                        	jbe	0x102f0 <gz_block+0x103>
   10291: 46                           	inc	esi
   10292: 47                           	inc	edi
   10293: 89 6c 24 08                  	mov	dword ptr [esp + 0x8], ebp
   10297: 8b 4c 24 08                  	mov	ecx, dword ptr [esp + 0x8]
   1029b: f3 a6                        	rep		cmpsb	byte ptr [esi], byte ptr es:[edi]
   1029d: 75 01                        	jne	0x102a0 <gz_block+0xb3>
   1029f: 49                           	dec	ecx
   102a0: 29 4c 24 08                  	sub	dword ptr [esp + 0x8], ecx
   102a4: 8b 44 24 08                  	mov	eax, dword ptr [esp + 0x8]
   102a8: 83 f8 02                     	cmp	eax, 0x2
   102ab: 76 43                        	jbe	0x102f0 <gz_block+0x103>
   102ad: 3d 02 01 00 00               	cmp	eax, 0x102
   102b2: 75 63                        	jne	0x10317 <gz_block+0x12a>
   102b4: 89 d0                        	mov	eax, edx
   102b6: c1 e8 05                     	shr	eax, 0x5
   102b9: 89 d1                        	mov	ecx, edx
   102bb: 83 e1 1f                     	and	ecx, 0x1f
   102be: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   102c2: 75 04                        	jne	0x102c8 <gz_block+0xdb>
   102c4: 83 24 87 00                  	and	dword ptr [edi + 4*eax], 0x0
   102c8: be a3 00 00 00               	mov	esi, 0xa3
   102cd: d3 e6                        	shl	esi, cl
   102cf: 09 34 87                     	or	dword ptr [edi + 4*eax], esi
   102d2: 83 f9 19                     	cmp	ecx, 0x19
   102d5: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   102d9: 72 0d                        	jb	0x102e8 <gz_block+0xfb>
   102db: f6 d9                        	neg	cl
   102dd: be a3 00 00 00               	mov	esi, 0xa3
   102e2: d3 ee                        	shr	esi, cl
   102e4: 89 74 87 04                  	mov	dword ptr [edi + 4*eax + 0x4], esi
   102e8: 83 c2 08                     	add	edx, 0x8
   102eb: e9 cf 00 00 00               	jmp	0x103bf <gz_block+0x1d2>
   102f0: 8b 44 24 24                  	mov	eax, dword ptr [esp + 0x24]
   102f4: 0f b6 0c 18                  	movzx	ecx, byte ptr [eax + ebx]
   102f8: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   102fc: 89 e8                        	mov	eax, ebp
   102fe: e8 1a fe ff ff               	call	0x1011d <.reg.gz_symbol>
   10303: 89 c2                        	mov	edx, eax
   10305: 43                           	inc	ebx
   10306: 8b 74 24 28                  	mov	esi, dword ptr [esp + 0x28]
   1030a: 39 f3                        	cmp	ebx, esi
   1030c: 0f 82 08 ff ff ff            	jb	0x1021a <gz_block+0x2d>
   10312: e9 b4 01 00 00               	jmp	0x104cb <gz_block+0x2de>
   10317: 8d 70 fd                     	lea	esi, [eax - 0x3]
   1031a: 83 fe 08                     	cmp	esi, 0x8
   1031d: 73 16                        	jae	0x10335 <gz_block+0x148>
   1031f: 8d 88 fe 00 00 00            	lea	ecx, [eax + 0xfe]
   10325: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   10329: e8 ef fd ff ff               	call	0x1011d <.reg.gz_symbol>
   1032e: 89 c2                        	mov	edx, eax
   10330: e9 86 00 00 00               	jmp	0x103bb <gz_block+0x1ce>
   10335: 89 f0                        	mov	eax, esi
   10337: d1 e8                        	shr	eax
   10339: 83 f8 08                     	cmp	eax, 0x8
   1033c: b9 01 00 00 00               	mov	ecx, 0x1
   10341: 72 0f                        	jb	0x10352 <gz_block+0x165>
   10343: 89 f0                        	mov	eax, esi
   10345: c1 e8 04                     	shr	eax, 0x4
   10348: b9 01 00 00 00               	mov	ecx, 0x1
   1034d: 41                           	inc	ecx
   1034e: d1 e8                        	shr	eax
   10350: 75 fb                        	jne	0x1034d <gz_block+0x160>
   10352: 89 f0                        	mov	eax, esi
   10354: 89 cf                        	mov	edi, ecx
   10356: d3 e8                        	shr	eax, cl
   10358: 8d 8c b8 01 01 00 00         	lea	ecx, [eax + 4*edi + 0x101]
   1035f: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   10363: e8 b5 fd ff ff               	call	0x1011d <.reg.gz_symbol>
   10368: 89 c2                        	mov	edx, eax
   1036a: 31 c0                        	xor	eax, eax
   1036c: 40                           	inc	eax
   1036d: 89 f9                        	mov	ecx, edi
   1036f: 89 3c 24                     	mov	dword ptr [esp], edi
   10372: d3 e0                        	shl	eax, cl
   10374: 48                           	dec	eax
   10375: 21 f0                        	and	eax, esi
   10377: 89 d6                        	mov	esi, edx
   10379: c1 ee 05                     	shr	esi, 0x5
   1037c: 89 d1                        	mov	ecx, edx
   1037e: 83 e1 1f                     	and	ecx, 0x1f
   10381: 75 08                        	jne	0x1038b <gz_block+0x19e>
   10383: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10387: 83 24 b7 00                  	and	dword ptr [edi + 4*esi], 0x0
   1038b: 89 c7                        	mov	edi, eax
   1038d: d3 e7                        	shl	edi, cl
   1038f: 89 74 24 0c                  	mov	dword ptr [esp + 0xc], esi
   10393: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   10397: 8b 6c 24 0c                  	mov	ebp, dword ptr [esp + 0xc]
   1039b: 09 3c ae                     	or	dword ptr [esi + 4*ebp], edi
   1039e: 8b 74 24 0c                  	mov	esi, dword ptr [esp + 0xc]
   103a2: 8b 3c 24                     	mov	edi, dword ptr [esp]
   103a5: 01 cf                        	add	edi, ecx
   103a7: 83 ff 21                     	cmp	edi, 0x21
   103aa: 72 0c                        	jb	0x103b8 <gz_block+0x1cb>
   103ac: f6 d9                        	neg	cl
   103ae: d3 e8                        	shr	eax, cl
   103b0: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   103b4: 89 44 b1 04                  	mov	dword ptr [ecx + 4*esi + 0x4], eax
   103b8: 03 14 24                     	add	edx, dword ptr [esp]
   103bb: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   103bf: 89 d8                        	mov	eax, ebx
   103c1: 29 e8                        	sub	eax, ebp
   103c3: 83 f8 04                     	cmp	eax, 0x4
   103c6: 73 3f                        	jae	0x10407 <gz_block+0x21a>
   103c8: 0f b6 c0                     	movzx	eax, al
   103cb: 0f b6 80 80 19 01 00         	movzx	eax, byte ptr [eax + 0x11980]
   103d2: 89 d6                        	mov	esi, edx
   103d4: c1 ee 05                     	shr	esi, 0x5
   103d7: 89 d1                        	mov	ecx, edx
   103d9: 83 e1 1f                     	and	ecx, 0x1f
   103dc: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   103e0: 75 05                        	jne	0x103e7 <gz_block+0x1fa>
   103e2: 83 64 b5 00 00               	and	dword ptr [ebp + 4*esi], 0x0
   103e7: c1 e8 03                     	shr	eax, 0x3
   103ea: 89 c7                        	mov	edi, eax
   103ec: d3 e7                        	shl	edi, cl
   103ee: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   103f2: 83 f9 1c                     	cmp	ecx, 0x1c
   103f5: 72 08                        	jb	0x103ff <gz_block+0x212>
   103f7: f6 d9                        	neg	cl
   103f9: d3 e8                        	shr	eax, cl
   103fb: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   103ff: 83 c2 05                     	add	edx, 0x5
   10402: e9 bb 00 00 00               	jmp	0x104c2 <gz_block+0x2d5>
   10407: 89 c1                        	mov	ecx, eax
   10409: d1 e9                        	shr	ecx
   1040b: 83 f9 04                     	cmp	ecx, 0x4
   1040e: b9 01 00 00 00               	mov	ecx, 0x1
   10413: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   10417: 72 11                        	jb	0x1042a <gz_block+0x23d>
   10419: 89 c1                        	mov	ecx, eax
   1041b: c1 e9 03                     	shr	ecx, 0x3
   1041e: be 01 00 00 00               	mov	esi, 0x1
   10423: 46                           	inc	esi
   10424: d1 e9                        	shr	ecx
   10426: 75 fb                        	jne	0x10423 <gz_block+0x236>
   10428: 89 f1                        	mov	ecx, esi
   1042a: 89 04 24                     	mov	dword ptr [esp], eax
   1042d: d3 2c 24                     	shr	dword ptr [esp], cl
   10430: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   10434: 8b 34 24                     	mov	esi, dword ptr [esp]
   10437: 8d 0c 4e                     	lea	ecx, [esi + 2*ecx]
   1043a: 0f b6 c9                     	movzx	ecx, cl
   1043d: 0f b6 b1 80 19 01 00         	movzx	esi, byte ptr [ecx + 0x11980]
   10444: 89 d7                        	mov	edi, edx
   10446: c1 ef 05                     	shr	edi, 0x5
   10449: 89 d1                        	mov	ecx, edx
   1044b: 83 e1 1f                     	and	ecx, 0x1f
   1044e: 75 05                        	jne	0x10455 <gz_block+0x268>
   10450: 83 64 bd 00 00               	and	dword ptr [ebp + 4*edi], 0x0
   10455: c1 ee 03                     	shr	esi, 0x3
   10458: 89 34 24                     	mov	dword ptr [esp], esi
   1045b: 89 f5                        	mov	ebp, esi
   1045d: d3 e5                        	shl	ebp, cl
   1045f: 89 fe                        	mov	esi, edi
   10461: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10465: 09 2c b7                     	or	dword ptr [edi + 4*esi], ebp
   10468: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   1046c: 83 f9 1c                     	cmp	ecx, 0x1c
   1046f: 72 0d                        	jb	0x1047e <gz_block+0x291>
   10471: 89 f7                        	mov	edi, esi
   10473: f6 d9                        	neg	cl
   10475: 8b 34 24                     	mov	esi, dword ptr [esp]
   10478: d3 ee                        	shr	esi, cl
   1047a: 89 74 bd 04                  	mov	dword ptr [ebp + 4*edi + 0x4], esi
   1047e: 83 c2 05                     	add	edx, 0x5
   10481: 31 f6                        	xor	esi, esi
   10483: 46                           	inc	esi
   10484: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10488: d3 e6                        	shl	esi, cl
   1048a: 4e                           	dec	esi
   1048b: 21 f0                        	and	eax, esi
   1048d: 89 d6                        	mov	esi, edx
   1048f: c1 ee 05                     	shr	esi, 0x5
   10492: 89 d1                        	mov	ecx, edx
   10494: 83 e1 1f                     	and	ecx, 0x1f
   10497: 75 05                        	jne	0x1049e <gz_block+0x2b1>
   10499: 83 64 b5 00 00               	and	dword ptr [ebp + 4*esi], 0x0
   1049e: 89 04 24                     	mov	dword ptr [esp], eax
   104a1: d3 24 24                     	shl	dword ptr [esp], cl
   104a4: 8b 3c 24                     	mov	edi, dword ptr [esp]
   104a7: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   104ab: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   104af: 01 cf                        	add	edi, ecx
   104b1: 83 ff 21                     	cmp	edi, 0x21
   104b4: 72 08                        	jb	0x104be <gz_block+0x2d1>
   104b6: f6 d9                        	neg	cl
   104b8: d3 e8                        	shr	eax, cl
   104ba: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   104be: 03 54 24 04                  	add	edx, dword ptr [esp + 0x4]
   104c2: 03 5c 24 08                  	add	ebx, dword ptr [esp + 0x8]
   104c6: e9 3b fe ff ff               	jmp	0x10306 <gz_block+0x119>
   104cb: 89 e8                        	mov	eax, ebp
   104cd: b9 00 01 00 00               	mov	ecx, 0x100
   104d2: e8 46 fc ff ff               	call	0x1011d <.reg.gz_symbol>
   104d7: 83 c4 10                     	add	esp, 0x10
   104da: 5e                           	pop	esi
   104db: 5f                           	pop	edi
   104dc: 5b                           	pop	ebx
   104dd: 5d                           	pop	ebp
   104de: c3                           	ret

000104df <gz_encode>:
   104df: 55                           	push	ebp
   104e0: 53                           	push	ebx
   104e1: 57                           	push	edi
   104e2: 56                           	push	esi
   104e3: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   104e7: 81 ff 00 10 00 00            	cmp	edi, 0x1000
   104ed: 76 07                        	jbe	0x104f6 <gz_encode+0x17>
   104ef: 31 c0                        	xor	eax, eax
   104f1: e9 ec 00 00 00               	jmp	0x105e2 <gz_encode+0x103>
   104f6: 8b 5c 24 20                  	mov	ebx, dword ptr [esp + 0x20]
   104fa: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   104fe: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   10502: 83 60 04 00                  	and	dword ptr [eax + 0x4], 0x0
   10506: c7 00 1f 8b 08 00            	mov	dword ptr [eax], 0x88b1f
   1050c: c7 40 08 00 ff 00 00         	mov	dword ptr [eax + 0x8], 0xff00
   10513: 53                           	push	ebx
   10514: 50                           	push	eax
   10515: 57                           	push	edi
   10516: 55                           	push	ebp
   10517: e8 d1 fc ff ff               	call	0x101ed <gz_block>
   1051c: 83 c4 10                     	add	esp, 0x10
   1051f: 89 c6                        	mov	esi, eax
   10521: 83 c6 07                     	add	esi, 0x7
   10524: 89 e8                        	mov	eax, ebp
   10526: 89 fa                        	mov	edx, edi
   10528: 89 d9                        	mov	ecx, ebx
   1052a: e8 d1 fa ff ff               	call	0x10000 <.reg.gz_crc>
   1052f: 0f b7 d8                     	movzx	ebx, ax
   10532: 89 f5                        	mov	ebp, esi
   10534: c1 ed 05                     	shr	ebp, 0x5
   10537: 89 f1                        	mov	ecx, esi
   10539: 83 e1 18                     	and	ecx, 0x18
   1053c: 75 08                        	jne	0x10546 <gz_encode+0x67>
   1053e: 8b 54 24 1c                  	mov	edx, dword ptr [esp + 0x1c]
   10542: 83 24 aa 00                  	and	dword ptr [edx + 4*ebp], 0x0
   10546: 83 e6 f8                     	and	esi, -0x8
   10549: 89 da                        	mov	edx, ebx
   1054b: d3 e2                        	shl	edx, cl
   1054d: 8b 7c 24 1c                  	mov	edi, dword ptr [esp + 0x1c]
   10551: 09 14 af                     	or	dword ptr [edi + 4*ebp], edx
   10554: 83 f9 11                     	cmp	ecx, 0x11
   10557: 72 0c                        	jb	0x10565 <gz_encode+0x86>
   10559: f6 d9                        	neg	cl
   1055b: d3 eb                        	shr	ebx, cl
   1055d: 8b 4c 24 1c                  	mov	ecx, dword ptr [esp + 0x1c]
   10561: 89 5c a9 04                  	mov	dword ptr [ecx + 4*ebp + 0x4], ebx
   10565: 8d 4e 10                     	lea	ecx, [esi + 0x10]
   10568: c1 e8 10                     	shr	eax, 0x10
   1056b: 89 ca                        	mov	edx, ecx
   1056d: c1 ea 05                     	shr	edx, 0x5
   10570: 83 e1 1f                     	and	ecx, 0x1f
   10573: 8b 6c 24 1c                  	mov	ebp, dword ptr [esp + 0x1c]
   10577: 75 05                        	jne	0x1057e <gz_encode+0x9f>
   10579: 83 64 95 00 00               	and	dword ptr [ebp + 4*edx], 0x0
   1057e: 89 c3                        	mov	ebx, eax
   10580: d3 e3                        	shl	ebx, cl
   10582: 09 5c 95 00                  	or	dword ptr [ebp + 4*edx], ebx
   10586: 83 f9 11                     	cmp	ecx, 0x11
   10589: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   1058d: 72 08                        	jb	0x10597 <gz_encode+0xb8>
   1058f: f6 d9                        	neg	cl
   10591: d3 e8                        	shr	eax, cl
   10593: 89 44 95 04                  	mov	dword ptr [ebp + 4*edx + 0x4], eax
   10597: 8d 4e 20                     	lea	ecx, [esi + 0x20]
   1059a: 89 c8                        	mov	eax, ecx
   1059c: c1 e8 05                     	shr	eax, 0x5
   1059f: 83 e1 1f                     	and	ecx, 0x1f
   105a2: 75 05                        	jne	0x105a9 <gz_encode+0xca>
   105a4: 83 64 85 00 00               	and	dword ptr [ebp + 4*eax], 0x0
   105a9: 89 fa                        	mov	edx, edi
   105ab: d3 e2                        	shl	edx, cl
   105ad: 09 54 85 00                  	or	dword ptr [ebp + 4*eax], edx
   105b1: 83 f9 11                     	cmp	ecx, 0x11
   105b4: 72 08                        	jb	0x105be <gz_encode+0xdf>
   105b6: f6 d9                        	neg	cl
   105b8: d3 ef                        	shr	edi, cl
   105ba: 89 7c 85 04                  	mov	dword ptr [ebp + 4*eax + 0x4], edi
   105be: 8d 4e 30                     	lea	ecx, [esi + 0x30]
   105c1: 89 c8                        	mov	eax, ecx
   105c3: c1 e8 05                     	shr	eax, 0x5
   105c6: 83 e1 1f                     	and	ecx, 0x1f
   105c9: 75 05                        	jne	0x105d0 <gz_encode+0xf1>
   105cb: 83 64 85 00 00               	and	dword ptr [ebp + 4*eax], 0x0
   105d0: 83 f9 11                     	cmp	ecx, 0x11
   105d3: 72 05                        	jb	0x105da <gz_encode+0xfb>
   105d5: 83 64 85 04 00               	and	dword ptr [ebp + 4*eax + 0x4], 0x0
   105da: 83 c6 40                     	add	esi, 0x40
   105dd: c1 ee 03                     	shr	esi, 0x3
   105e0: 89 f0                        	mov	eax, esi
   105e2: 5e                           	pop	esi
   105e3: 5f                           	pop	edi
   105e4: 5b                           	pop	ebx
   105e5: 5d                           	pop	ebp
   105e6: c3                           	ret

000105e7 <gz_unpack>:
   105e7: 55                           	push	ebp
   105e8: 53                           	push	ebx
   105e9: 57                           	push	edi
   105ea: 56                           	push	esi
   105eb: 83 ec 0c                     	sub	esp, 0xc
   105ee: 83 7c 24 24 54               	cmp	dword ptr [esp + 0x24], 0x54
   105f3: 0f 82 4c 02 00 00            	jb	0x10845 <gz_unpack+0x25e>
   105f9: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   105fd: 31 db                        	xor	ebx, ebx
   105ff: 6a 53                        	push	0x53
   10601: 5d                           	pop	ebp
   10602: 89 ea                        	mov	edx, ebp
   10604: 89 e8                        	mov	eax, ebp
   10606: c1 e8 03                     	shr	eax, 0x3
   10609: 0f b7 04 07                  	movzx	eax, word ptr [edi + eax]
   1060d: 89 d1                        	mov	ecx, edx
   1060f: 80 e1 07                     	and	cl, 0x7
   10612: d3 e8                        	shr	eax, cl
   10614: 89 c1                        	mov	ecx, eax
   10616: 83 e1 1f                     	and	ecx, 0x1f
   10619: 0f b7 b4 09 a0 1a 01 00      	movzx	esi, word ptr [ecx + ecx + 0x11aa0]
   10621: c1 e8 05                     	shr	eax, 0x5
   10624: 83 e0 0f                     	and	eax, 0xf
   10627: 0f b6 a8 80 19 01 00         	movzx	ebp, byte ptr [eax + 0x11980]
   1062e: 89 f0                        	mov	eax, esi
   10630: c1 e8 0c                     	shr	eax, 0xc
   10633: b1 0d                        	mov	cl, 0xd
   10635: 28 c1                        	sub	cl, al
   10637: 89 e8                        	mov	eax, ebp
   10639: d3 e8                        	shr	eax, cl
   1063b: 01 f0                        	add	eax, esi
   1063d: 89 c5                        	mov	ebp, eax
   1063f: c1 ed 0c                     	shr	ebp, 0xc
   10642: 01 d5                        	add	ebp, edx
   10644: 25 ff 01 00 00               	and	eax, 0x1ff
   10649: 3d 00 01 00 00               	cmp	eax, 0x100
   1064e: 73 26                        	jae	0x10676 <gz_unpack+0x8f>
   10650: 39 5c 24 2c                  	cmp	dword ptr [esp + 0x2c], ebx
   10654: 0f 86 eb 01 00 00            	jbe	0x10845 <gz_unpack+0x25e>
   1065a: 89 d9                        	mov	ecx, ebx
   1065c: 81 e1 ff ff ff 1f            	and	ecx, 0x1fffffff
   10662: 03 4c 24 28                  	add	ecx, dword ptr [esp + 0x28]
   10666: f6 c3 03                     	test	bl, 0x3
   10669: 75 03                        	jne	0x1066e <gz_unpack+0x87>
   1066b: 83 21 00                     	and	dword ptr [ecx], 0x0
   1066e: 88 01                        	mov	byte ptr [ecx], al
   10670: 43                           	inc	ebx
   10671: e9 c5 01 00 00               	jmp	0x1083b <gz_unpack+0x254>
   10676: 3d 1d 01 00 00               	cmp	eax, 0x11d
   1067b: 0f 87 c4 01 00 00            	ja	0x10845 <gz_unpack+0x25e>
   10681: 3d 00 01 00 00               	cmp	eax, 0x100
   10686: 0f 84 c3 01 00 00            	je	0x1084f <gz_unpack+0x268>
   1068c: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10691: ba 02 01 00 00               	mov	edx, 0x102
   10696: 74 6b                        	je	0x10703 <gz_unpack+0x11c>
   10698: 3d 09 01 00 00               	cmp	eax, 0x109
   1069d: 73 08                        	jae	0x106a7 <gz_unpack+0xc0>
   1069f: 8d 90 02 ff ff ff            	lea	edx, [eax - 0xfe]
   106a5: eb 5c                        	jmp	0x10703 <gz_unpack+0x11c>
   106a7: 89 04 24                     	mov	dword ptr [esp], eax
   106aa: 8d b0 ff fe ff ff            	lea	esi, [eax - 0x101]
   106b0: 89 f0                        	mov	eax, esi
   106b2: c1 e8 02                     	shr	eax, 0x2
   106b5: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   106b8: 83 e6 03                     	and	esi, 0x3
   106bb: 83 ce 04                     	or	esi, 0x4
   106be: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   106c2: d3 e6                        	shl	esi, cl
   106c4: 89 fa                        	mov	edx, edi
   106c6: 89 ef                        	mov	edi, ebp
   106c8: c1 ef 05                     	shr	edi, 0x5
   106cb: 89 e9                        	mov	ecx, ebp
   106cd: 83 e1 1f                     	and	ecx, 0x1f
   106d0: 8b 14 ba                     	mov	edx, dword ptr [edx + 4*edi]
   106d3: d3 ea                        	shr	edx, cl
   106d5: 8d 44 01 ff                  	lea	eax, [ecx + eax - 0x1]
   106d9: 83 f8 21                     	cmp	eax, 0x21
   106dc: 72 0e                        	jb	0x106ec <gz_unpack+0x105>
   106de: 8b 44 24 20                  	mov	eax, dword ptr [esp + 0x20]
   106e2: 8b 44 b8 04                  	mov	eax, dword ptr [eax + 4*edi + 0x4]
   106e6: f6 d9                        	neg	cl
   106e8: d3 e0                        	shl	eax, cl
   106ea: 09 c2                        	or	edx, eax
   106ec: 31 c0                        	xor	eax, eax
   106ee: 40                           	inc	eax
   106ef: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   106f3: d3 e0                        	shl	eax, cl
   106f5: 48                           	dec	eax
   106f6: 21 d0                        	and	eax, edx
   106f8: 8d 54 06 03                  	lea	edx, [esi + eax + 0x3]
   106fc: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10700: 8b 04 24                     	mov	eax, dword ptr [esp]
   10703: 89 c1                        	mov	ecx, eax
   10705: 05 f7 fe ff ff               	add	eax, 0xfffffef7
   1070a: 83 f8 14                     	cmp	eax, 0x14
   1070d: 73 0d                        	jae	0x1071c <gz_unpack+0x135>
   1070f: 81 c1 ff fe ff ff            	add	ecx, 0xfffffeff
   10715: c1 e9 02                     	shr	ecx, 0x2
   10718: 8d 6c 29 ff                  	lea	ebp, [ecx + ebp - 0x1]
   1071c: 89 ee                        	mov	esi, ebp
   1071e: c1 ee 05                     	shr	esi, 0x5
   10721: 89 e9                        	mov	ecx, ebp
   10723: 83 e1 1f                     	and	ecx, 0x1f
   10726: 8b 04 b7                     	mov	eax, dword ptr [edi + 4*esi]
   10729: d3 e8                        	shr	eax, cl
   1072b: 83 f9 1c                     	cmp	ecx, 0x1c
   1072e: 72 0a                        	jb	0x1073a <gz_unpack+0x153>
   10730: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10734: f6 d9                        	neg	cl
   10736: d3 e6                        	shl	esi, cl
   10738: 09 f0                        	or	eax, esi
   1073a: 83 e0 1f                     	and	eax, 0x1f
   1073d: 0f b6 80 80 19 01 00         	movzx	eax, byte ptr [eax + 0x11980]
   10744: c1 e8 03                     	shr	eax, 0x3
   10747: 83 f8 1d                     	cmp	eax, 0x1d
   1074a: 0f 87 f5 00 00 00            	ja	0x10845 <gz_unpack+0x25e>
   10750: 83 c5 05                     	add	ebp, 0x5
   10753: 83 f8 04                     	cmp	eax, 0x4
   10756: 72 4c                        	jb	0x107a4 <gz_unpack+0x1bd>
   10758: 89 c1                        	mov	ecx, eax
   1075a: d1 e9                        	shr	ecx
   1075c: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   10760: 49                           	dec	ecx
   10761: 83 e0 01                     	and	eax, 0x1
   10764: 83 c8 02                     	or	eax, 0x2
   10767: 89 0c 24                     	mov	dword ptr [esp], ecx
   1076a: d3 e0                        	shl	eax, cl
   1076c: 89 ee                        	mov	esi, ebp
   1076e: c1 ee 05                     	shr	esi, 0x5
   10771: 89 e9                        	mov	ecx, ebp
   10773: 83 e1 1f                     	and	ecx, 0x1f
   10776: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1077a: 8b 3c b7                     	mov	edi, dword ptr [edi + 4*esi]
   1077d: d3 ef                        	shr	edi, cl
   1077f: 89 7c 24 04                  	mov	dword ptr [esp + 0x4], edi
   10783: 8b 7c 24 08                  	mov	edi, dword ptr [esp + 0x8]
   10787: 8d 7c 39 ff                  	lea	edi, [ecx + edi - 0x1]
   1078b: 83 ff 21                     	cmp	edi, 0x21
   1078e: 72 17                        	jb	0x107a7 <gz_unpack+0x1c0>
   10790: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10794: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10798: f6 d9                        	neg	cl
   1079a: d3 e6                        	shl	esi, cl
   1079c: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   107a0: 09 f7                        	or	edi, esi
   107a2: eb 07                        	jmp	0x107ab <gz_unpack+0x1c4>
   107a4: 40                           	inc	eax
   107a5: eb 15                        	jmp	0x107bc <gz_unpack+0x1d5>
   107a7: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   107ab: 31 f6                        	xor	esi, esi
   107ad: 46                           	inc	esi
   107ae: 8b 0c 24                     	mov	ecx, dword ptr [esp]
   107b1: d3 e6                        	shl	esi, cl
   107b3: 4e                           	dec	esi
   107b4: 21 fe                        	and	esi, edi
   107b6: 8d 44 30 01                  	lea	eax, [eax + esi + 0x1]
   107ba: 01 cd                        	add	ebp, ecx
   107bc: 39 d8                        	cmp	eax, ebx
   107be: 0f 87 81 00 00 00            	ja	0x10845 <gz_unpack+0x25e>
   107c4: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   107c8: 29 d9                        	sub	ecx, ebx
   107ca: 39 ca                        	cmp	edx, ecx
   107cc: 77 77                        	ja	0x10845 <gz_unpack+0x25e>
   107ce: 85 d2                        	test	edx, edx
   107d0: 74 65                        	je	0x10837 <gz_unpack+0x250>
   107d2: 89 d9                        	mov	ecx, ebx
   107d4: 09 d1                        	or	ecx, edx
   107d6: 81 f9 ff ff ff 0f            	cmp	ecx, 0xfffffff
   107dc: 77 31                        	ja	0x1080f <gz_unpack+0x228>
   107de: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   107e1: 39 d9                        	cmp	ecx, ebx
   107e3: 73 2a                        	jae	0x1080f <gz_unpack+0x228>
   107e5: 85 d2                        	test	edx, edx
   107e7: 74 26                        	je	0x1080f <gz_unpack+0x228>
   107e9: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   107ed: 8d 3c 19                     	lea	edi, [ecx + ebx]
   107f0: 89 fe                        	mov	esi, edi
   107f2: 29 c6                        	sub	esi, eax
   107f4: 01 d3                        	add	ebx, edx
   107f6: 89 d8                        	mov	eax, ebx
   107f8: f7 d8                        	neg	eax
   107fa: 83 e0 03                     	and	eax, 0x3
   107fd: 89 04 24                     	mov	dword ptr [esp], eax
   10800: 31 c0                        	xor	eax, eax
   10802: 89 d1                        	mov	ecx, edx
   10804: 8b 14 24                     	mov	edx, dword ptr [esp]
   10807: f3 a4                        	rep		movsb	byte ptr es:[edi], byte ptr [esi]
   10809: 89 d1                        	mov	ecx, edx
   1080b: f3 aa                        	rep		stosb	byte ptr es:[edi], al
   1080d: eb 28                        	jmp	0x10837 <gz_unpack+0x250>
   1080f: f7 d8                        	neg	eax
   10811: 4a                           	dec	edx
   10812: 8d 0c 18                     	lea	ecx, [eax + ebx]
   10815: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10819: 0f b6 0c 0f                  	movzx	ecx, byte ptr [edi + ecx]
   1081d: 89 de                        	mov	esi, ebx
   1081f: 81 e6 ff ff ff 1f            	and	esi, 0x1fffffff
   10825: 01 fe                        	add	esi, edi
   10827: f6 c3 03                     	test	bl, 0x3
   1082a: 75 03                        	jne	0x1082f <gz_unpack+0x248>
   1082c: 83 26 00                     	and	dword ptr [esi], 0x0
   1082f: 88 0e                        	mov	byte ptr [esi], cl
   10831: 43                           	inc	ebx
   10832: 83 c2 ff                     	add	edx, -0x1
   10835: 72 db                        	jb	0x10812 <gz_unpack+0x22b>
   10837: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1083b: 3b 6c 24 24                  	cmp	ebp, dword ptr [esp + 0x24]
   1083f: 0f 82 bd fd ff ff            	jb	0x10602 <gz_unpack+0x1b>
   10845: 31 c0                        	xor	eax, eax
   10847: 83 c4 0c                     	add	esp, 0xc
   1084a: 5e                           	pop	esi
   1084b: 5f                           	pop	edi
   1084c: 5b                           	pop	ebx
   1084d: 5d                           	pop	ebp
   1084e: c3                           	ret
   1084f: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10853: 31 d9                        	xor	ecx, ebx
   10855: 83 c5 07                     	add	ebp, 0x7
   10858: 33 6c 24 24                  	xor	ebp, dword ptr [esp + 0x24]
   1085c: c1 ed 03                     	shr	ebp, 0x3
   1085f: 31 c0                        	xor	eax, eax
   10861: 09 cd                        	or	ebp, ecx
   10863: 0f 94 c0                     	sete	al
   10866: eb df                        	jmp	0x10847 <gz_unpack+0x260>

00010868 <gz_decode>:
   10868: 55                           	push	ebp
   10869: 53                           	push	ebx
   1086a: 57                           	push	edi
   1086b: 56                           	push	esi
   1086c: 8b 44 24 18                  	mov	eax, dword ptr [esp + 0x18]
   10870: 8d 48 ec                     	lea	ecx, [eax - 0x14]
   10873: 81 f9 ec 1f 00 00            	cmp	ecx, 0x1fec
   10879: 0f 87 87 00 00 00            	ja	0x10906 <gz_decode+0x9e>
   1087f: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   10883: 81 7d 00 1f 8b 08 00         	cmp	dword ptr [ebp], 0x88b1f
   1088a: 75 7a                        	jne	0x10906 <gz_decode+0x9e>
   1088c: 0f b7 4d 0a                  	movzx	ecx, word ptr [ebp + 0xa]
   10890: 83 e1 07                     	and	ecx, 0x7
   10893: 83 f9 03                     	cmp	ecx, 0x3
   10896: 75 6e                        	jne	0x10906 <gz_decode+0x9e>
   10898: 8d 1c c5 c0 ff ff ff         	lea	ebx, [8*eax - 0x40]
   1089f: 8d 0c c5 e0 ff ff ff         	lea	ecx, [8*eax - 0x20]
   108a6: 89 ca                        	mov	edx, ecx
   108a8: c1 ea 05                     	shr	edx, 0x5
   108ab: 83 e1 18                     	and	ecx, 0x18
   108ae: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108b2: d3 e8                        	shr	eax, cl
   108b4: 83 f9 11                     	cmp	ecx, 0x11
   108b7: 72 0a                        	jb	0x108c3 <gz_decode+0x5b>
   108b9: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108bd: f6 d9                        	neg	cl
   108bf: d3 e2                        	shl	edx, cl
   108c1: 09 d0                        	or	eax, edx
   108c3: 0f b7 f0                     	movzx	esi, ax
   108c6: 8d 4b 30                     	lea	ecx, [ebx + 0x30]
   108c9: 89 ca                        	mov	edx, ecx
   108cb: c1 ea 05                     	shr	edx, 0x5
   108ce: 83 e1 1f                     	and	ecx, 0x1f
   108d1: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108d5: d3 e8                        	shr	eax, cl
   108d7: 83 f9 11                     	cmp	ecx, 0x11
   108da: 72 0a                        	jb	0x108e6 <gz_decode+0x7e>
   108dc: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108e0: f6 d9                        	neg	cl
   108e2: d3 e2                        	shl	edx, cl
   108e4: 09 d0                        	or	eax, edx
   108e6: 81 fe 00 10 00 00            	cmp	esi, 0x1000
   108ec: 77 18                        	ja	0x10906 <gz_decode+0x9e>
   108ee: 66 85 c0                     	test	ax, ax
   108f1: 75 13                        	jne	0x10906 <gz_decode+0x9e>
   108f3: 56                           	push	esi
   108f4: ff 74 24 20                  	push	dword ptr [esp + 0x20]
   108f8: 53                           	push	ebx
   108f9: 55                           	push	ebp
   108fa: e8 e8 fc ff ff               	call	0x105e7 <gz_unpack>
   108ff: 83 c4 10                     	add	esp, 0x10
   10902: 85 c0                        	test	eax, eax
   10904: 75 07                        	jne	0x1090d <gz_decode+0xa5>
   10906: 31 c0                        	xor	eax, eax
   10908: 5e                           	pop	esi
   10909: 5f                           	pop	edi
   1090a: 5b                           	pop	ebx
   1090b: 5d                           	pop	ebp
   1090c: c3                           	ret
   1090d: 89 da                        	mov	edx, ebx
   1090f: c1 ea 05                     	shr	edx, 0x5
   10912: 89 d9                        	mov	ecx, ebx
   10914: 83 e1 1f                     	and	ecx, 0x1f
   10917: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1091b: d3 e8                        	shr	eax, cl
   1091d: 83 f9 11                     	cmp	ecx, 0x11
   10920: 72 0a                        	jb	0x1092c <gz_decode+0xc4>
   10922: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10926: f6 d9                        	neg	cl
   10928: d3 e2                        	shl	edx, cl
   1092a: 09 d0                        	or	eax, edx
   1092c: 0f b7 f8                     	movzx	edi, ax
   1092f: 83 c3 10                     	add	ebx, 0x10
   10932: 89 da                        	mov	edx, ebx
   10934: c1 ea 05                     	shr	edx, 0x5
   10937: 83 e3 1f                     	and	ebx, 0x1f
   1093a: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1093e: 89 d9                        	mov	ecx, ebx
   10940: d3 e8                        	shr	eax, cl
   10942: 83 fb 11                     	cmp	ebx, 0x11
   10945: 72 0c                        	jb	0x10953 <gz_decode+0xeb>
   10947: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   1094b: f6 db                        	neg	bl
   1094d: 89 d9                        	mov	ecx, ebx
   1094f: d3 e2                        	shl	edx, cl
   10951: 09 d0                        	or	eax, edx
   10953: c1 e0 10                     	shl	eax, 0x10
   10956: 09 c7                        	or	edi, eax
   10958: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1095c: 89 f2                        	mov	edx, esi
   1095e: 8b 4c 24 20                  	mov	ecx, dword ptr [esp + 0x20]
   10962: e8 99 f6 ff ff               	call	0x10000 <.reg.gz_crc>
   10967: 31 c9                        	xor	ecx, ecx
   10969: 39 f8                        	cmp	eax, edi
   1096b: 0f 94 c1                     	sete	cl
   1096e: 89 c8                        	mov	eax, ecx
   10970: eb 96                        	jmp	0x10908 <gz_decode+0xa0>
