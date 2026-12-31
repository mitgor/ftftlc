
build/x86/i386-tiny:	file format elf32-i386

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
   10125: 73 30                        	jae	0x10157 <.reg.gz_symbol+0x3b>
   10127: 0f b6 b1 b0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119b0]
   1012e: 89 d7                        	mov	edi, edx
   10130: c1 ef 05                     	shr	edi, 0x5
   10133: 89 d1                        	mov	ecx, edx
   10135: 83 e1 1f                     	and	ecx, 0x1f
   10138: 75 04                        	jne	0x1013e <.reg.gz_symbol+0x22>
   1013a: 83 24 b8 00                  	and	dword ptr [eax + 4*edi], 0x0
   1013e: 89 f3                        	mov	ebx, esi
   10140: d3 e3                        	shl	ebx, cl
   10142: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   10145: 83 f9 19                     	cmp	ecx, 0x19
   10148: 72 08                        	jb	0x10152 <.reg.gz_symbol+0x36>
   1014a: f6 d9                        	neg	cl
   1014c: d3 ee                        	shr	esi, cl
   1014e: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   10152: 83 c2 08                     	add	edx, 0x8
   10155: eb 7d                        	jmp	0x101d4 <.reg.gz_symbol+0xb8>
   10157: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   1015d: 73 34                        	jae	0x10193 <.reg.gz_symbol+0x77>
   1015f: 0f b6 89 80 19 01 00         	movzx	ecx, byte ptr [ecx + 0x11980]
   10166: 8d 74 09 01                  	lea	esi, [ecx + ecx + 0x1]
   1016a: 89 d7                        	mov	edi, edx
   1016c: c1 ef 05                     	shr	edi, 0x5
   1016f: 89 d1                        	mov	ecx, edx
   10171: 83 e1 1f                     	and	ecx, 0x1f
   10174: 75 04                        	jne	0x1017a <.reg.gz_symbol+0x5e>
   10176: 83 24 b8 00                  	and	dword ptr [eax + 4*edi], 0x0
   1017a: 89 f3                        	mov	ebx, esi
   1017c: d3 e3                        	shl	ebx, cl
   1017e: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   10181: 83 f9 18                     	cmp	ecx, 0x18
   10184: 72 08                        	jb	0x1018e <.reg.gz_symbol+0x72>
   10186: f6 d9                        	neg	cl
   10188: d3 ee                        	shr	esi, cl
   1018a: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   1018e: 83 c2 09                     	add	edx, 0x9
   10191: eb 41                        	jmp	0x101d4 <.reg.gz_symbol+0xb8>
   10193: 81 f9 18 01 00 00            	cmp	ecx, 0x118
   10199: 73 3f                        	jae	0x101da <.reg.gz_symbol+0xbe>
   1019b: 81 c1 00 ff ff ff            	add	ecx, 0xffffff00
   101a1: 0f b6 c9                     	movzx	ecx, cl
   101a4: 0f b6 b1 80 19 01 00         	movzx	esi, byte ptr [ecx + 0x11980]
   101ab: d1 ee                        	shr	esi
   101ad: 89 d7                        	mov	edi, edx
   101af: c1 ef 05                     	shr	edi, 0x5
   101b2: 89 d1                        	mov	ecx, edx
   101b4: 83 e1 1f                     	and	ecx, 0x1f
   101b7: 75 04                        	jne	0x101bd <.reg.gz_symbol+0xa1>
   101b9: 83 24 b8 00                  	and	dword ptr [eax + 4*edi], 0x0
   101bd: 89 f3                        	mov	ebx, esi
   101bf: d3 e3                        	shl	ebx, cl
   101c1: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   101c4: 83 f9 1a                     	cmp	ecx, 0x1a
   101c7: 72 08                        	jb	0x101d1 <.reg.gz_symbol+0xb5>
   101c9: f6 d9                        	neg	cl
   101cb: d3 ee                        	shr	esi, cl
   101cd: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   101d1: 83 c2 07                     	add	edx, 0x7
   101d4: 89 d0                        	mov	eax, edx
   101d6: 5e                           	pop	esi
   101d7: 5f                           	pop	edi
   101d8: 5b                           	pop	ebx
   101d9: c3                           	ret
   101da: 83 c1 a8                     	add	ecx, -0x58
   101dd: 0f b6 c9                     	movzx	ecx, cl
   101e0: 0f b6 b1 80 19 01 00         	movzx	esi, byte ptr [ecx + 0x11980]
   101e7: e9 42 ff ff ff               	jmp	0x1012e <.reg.gz_symbol+0x12>

000101ec <gz_block>:
   101ec: 55                           	push	ebp
   101ed: 53                           	push	ebx
   101ee: 57                           	push	edi
   101ef: 56                           	push	esi
   101f0: 83 ec 10                     	sub	esp, 0x10
   101f3: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   101f7: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   101fb: 8b 74 24 28                  	mov	esi, dword ptr [esp + 0x28]
   101ff: 31 db                        	xor	ebx, ebx
   10201: 31 c0                        	xor	eax, eax
   10203: b9 00 04 00 00               	mov	ecx, 0x400
   10208: f3 ab                        	rep		stosd	dword ptr es:[edi], eax
   1020a: 80 4d 0a 03                  	or	byte ptr [ebp + 0xa], 0x3
   1020e: 6a 53                        	push	0x53
   10210: 5a                           	pop	edx
   10211: 85 f6                        	test	esi, esi
   10213: 0f 84 b1 02 00 00            	je	0x104ca <gz_block+0x2de>
   10219: 8d 43 02                     	lea	eax, [ebx + 0x2]
   1021c: 39 f0                        	cmp	eax, esi
   1021e: 0f 83 cb 00 00 00            	jae	0x102ef <gz_block+0x103>
   10224: 8b 7c 24 24                  	mov	edi, dword ptr [esp + 0x24]
   10228: 0f b6 0c 1f                  	movzx	ecx, byte ptr [edi + ebx]
   1022c: 0f b6 44 1f 01               	movzx	eax, byte ptr [edi + ebx + 0x1]
   10231: 8d 34 89                     	lea	esi, [ecx + 4*ecx]
   10234: c1 e1 08                     	shl	ecx, 0x8
   10237: 29 f1                        	sub	ecx, esi
   10239: 0f b6 74 1f 02               	movzx	esi, byte ptr [edi + ebx + 0x2]
   1023e: 6b f8 1f                     	imul	edi, eax, 0x1f
   10241: 01 f7                        	add	edi, esi
   10243: 8d 43 01                     	lea	eax, [ebx + 0x1]
   10246: 01 cf                        	add	edi, ecx
   10248: 81 e7 ff 03 00 00            	and	edi, 0x3ff
   1024e: 8b 4c 24 30                  	mov	ecx, dword ptr [esp + 0x30]
   10252: 8b 2c b9                     	mov	ebp, dword ptr [ecx + 4*edi]
   10255: 89 04 b9                     	mov	dword ptr [ecx + 4*edi], eax
   10258: 85 ed                        	test	ebp, ebp
   1025a: 0f 84 8f 00 00 00            	je	0x102ef <gz_block+0x103>
   10260: 8d 7d ff                     	lea	edi, [ebp - 0x1]
   10263: 8b 4c 24 24                  	mov	ecx, dword ptr [esp + 0x24]
   10267: 8d 34 19                     	lea	esi, [ecx + ebx]
   1026a: 01 cf                        	add	edi, ecx
   1026c: 8a 0e                        	mov	cl, byte ptr [esi]
   1026e: 3a 0f                        	cmp	cl, byte ptr [edi]
   10270: 75 7d                        	jne	0x102ef <gz_block+0x103>
   10272: 89 6c 24 04                  	mov	dword ptr [esp + 0x4], ebp
   10276: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   1027a: 29 c5                        	sub	ebp, eax
   1027c: b9 01 01 00 00               	mov	ecx, 0x101
   10281: 39 cd                        	cmp	ebp, ecx
   10283: 72 05                        	jb	0x1028a <gz_block+0x9e>
   10285: bd 01 01 00 00               	mov	ebp, 0x101
   1028a: 39 44 24 28                  	cmp	dword ptr [esp + 0x28], eax
   1028e: 76 5f                        	jbe	0x102ef <gz_block+0x103>
   10290: 46                           	inc	esi
   10291: 47                           	inc	edi
   10292: 89 6c 24 08                  	mov	dword ptr [esp + 0x8], ebp
   10296: 8b 4c 24 08                  	mov	ecx, dword ptr [esp + 0x8]
   1029a: f3 a6                        	rep		cmpsb	byte ptr [esi], byte ptr es:[edi]
   1029c: 75 01                        	jne	0x1029f <gz_block+0xb3>
   1029e: 49                           	dec	ecx
   1029f: 29 4c 24 08                  	sub	dword ptr [esp + 0x8], ecx
   102a3: 8b 44 24 08                  	mov	eax, dword ptr [esp + 0x8]
   102a7: 83 f8 02                     	cmp	eax, 0x2
   102aa: 76 43                        	jbe	0x102ef <gz_block+0x103>
   102ac: 3d 02 01 00 00               	cmp	eax, 0x102
   102b1: 75 63                        	jne	0x10316 <gz_block+0x12a>
   102b3: 89 d0                        	mov	eax, edx
   102b5: c1 e8 05                     	shr	eax, 0x5
   102b8: 89 d1                        	mov	ecx, edx
   102ba: 83 e1 1f                     	and	ecx, 0x1f
   102bd: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   102c1: 75 04                        	jne	0x102c7 <gz_block+0xdb>
   102c3: 83 24 87 00                  	and	dword ptr [edi + 4*eax], 0x0
   102c7: be a3 00 00 00               	mov	esi, 0xa3
   102cc: d3 e6                        	shl	esi, cl
   102ce: 09 34 87                     	or	dword ptr [edi + 4*eax], esi
   102d1: 83 f9 19                     	cmp	ecx, 0x19
   102d4: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   102d8: 72 0d                        	jb	0x102e7 <gz_block+0xfb>
   102da: f6 d9                        	neg	cl
   102dc: be a3 00 00 00               	mov	esi, 0xa3
   102e1: d3 ee                        	shr	esi, cl
   102e3: 89 74 87 04                  	mov	dword ptr [edi + 4*eax + 0x4], esi
   102e7: 83 c2 08                     	add	edx, 0x8
   102ea: e9 cf 00 00 00               	jmp	0x103be <gz_block+0x1d2>
   102ef: 8b 44 24 24                  	mov	eax, dword ptr [esp + 0x24]
   102f3: 0f b6 0c 18                  	movzx	ecx, byte ptr [eax + ebx]
   102f7: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   102fb: 89 e8                        	mov	eax, ebp
   102fd: e8 1a fe ff ff               	call	0x1011c <.reg.gz_symbol>
   10302: 89 c2                        	mov	edx, eax
   10304: 43                           	inc	ebx
   10305: 8b 74 24 28                  	mov	esi, dword ptr [esp + 0x28]
   10309: 39 f3                        	cmp	ebx, esi
   1030b: 0f 82 08 ff ff ff            	jb	0x10219 <gz_block+0x2d>
   10311: e9 b4 01 00 00               	jmp	0x104ca <gz_block+0x2de>
   10316: 8d 70 fd                     	lea	esi, [eax - 0x3]
   10319: 83 fe 08                     	cmp	esi, 0x8
   1031c: 73 16                        	jae	0x10334 <gz_block+0x148>
   1031e: 8d 88 fe 00 00 00            	lea	ecx, [eax + 0xfe]
   10324: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   10328: e8 ef fd ff ff               	call	0x1011c <.reg.gz_symbol>
   1032d: 89 c2                        	mov	edx, eax
   1032f: e9 86 00 00 00               	jmp	0x103ba <gz_block+0x1ce>
   10334: 89 f0                        	mov	eax, esi
   10336: d1 e8                        	shr	eax
   10338: 83 f8 08                     	cmp	eax, 0x8
   1033b: b9 01 00 00 00               	mov	ecx, 0x1
   10340: 72 0f                        	jb	0x10351 <gz_block+0x165>
   10342: 89 f0                        	mov	eax, esi
   10344: c1 e8 04                     	shr	eax, 0x4
   10347: b9 01 00 00 00               	mov	ecx, 0x1
   1034c: 41                           	inc	ecx
   1034d: d1 e8                        	shr	eax
   1034f: 75 fb                        	jne	0x1034c <gz_block+0x160>
   10351: 89 f0                        	mov	eax, esi
   10353: 89 cf                        	mov	edi, ecx
   10355: d3 e8                        	shr	eax, cl
   10357: 8d 8c b8 01 01 00 00         	lea	ecx, [eax + 4*edi + 0x101]
   1035e: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   10362: e8 b5 fd ff ff               	call	0x1011c <.reg.gz_symbol>
   10367: 89 c2                        	mov	edx, eax
   10369: 31 c0                        	xor	eax, eax
   1036b: 40                           	inc	eax
   1036c: 89 f9                        	mov	ecx, edi
   1036e: 89 3c 24                     	mov	dword ptr [esp], edi
   10371: d3 e0                        	shl	eax, cl
   10373: 48                           	dec	eax
   10374: 21 f0                        	and	eax, esi
   10376: 89 d6                        	mov	esi, edx
   10378: c1 ee 05                     	shr	esi, 0x5
   1037b: 89 d1                        	mov	ecx, edx
   1037d: 83 e1 1f                     	and	ecx, 0x1f
   10380: 75 08                        	jne	0x1038a <gz_block+0x19e>
   10382: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10386: 83 24 b7 00                  	and	dword ptr [edi + 4*esi], 0x0
   1038a: 89 c7                        	mov	edi, eax
   1038c: d3 e7                        	shl	edi, cl
   1038e: 89 74 24 0c                  	mov	dword ptr [esp + 0xc], esi
   10392: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   10396: 8b 6c 24 0c                  	mov	ebp, dword ptr [esp + 0xc]
   1039a: 09 3c ae                     	or	dword ptr [esi + 4*ebp], edi
   1039d: 8b 74 24 0c                  	mov	esi, dword ptr [esp + 0xc]
   103a1: 8b 3c 24                     	mov	edi, dword ptr [esp]
   103a4: 01 cf                        	add	edi, ecx
   103a6: 83 ff 21                     	cmp	edi, 0x21
   103a9: 72 0c                        	jb	0x103b7 <gz_block+0x1cb>
   103ab: f6 d9                        	neg	cl
   103ad: d3 e8                        	shr	eax, cl
   103af: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   103b3: 89 44 b1 04                  	mov	dword ptr [ecx + 4*esi + 0x4], eax
   103b7: 03 14 24                     	add	edx, dword ptr [esp]
   103ba: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   103be: 89 d8                        	mov	eax, ebx
   103c0: 29 e8                        	sub	eax, ebp
   103c2: 83 f8 04                     	cmp	eax, 0x4
   103c5: 73 3f                        	jae	0x10406 <gz_block+0x21a>
   103c7: 0f b6 c0                     	movzx	eax, al
   103ca: 0f b6 80 80 19 01 00         	movzx	eax, byte ptr [eax + 0x11980]
   103d1: 89 d6                        	mov	esi, edx
   103d3: c1 ee 05                     	shr	esi, 0x5
   103d6: 89 d1                        	mov	ecx, edx
   103d8: 83 e1 1f                     	and	ecx, 0x1f
   103db: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   103df: 75 05                        	jne	0x103e6 <gz_block+0x1fa>
   103e1: 83 64 b5 00 00               	and	dword ptr [ebp + 4*esi], 0x0
   103e6: c1 e8 03                     	shr	eax, 0x3
   103e9: 89 c7                        	mov	edi, eax
   103eb: d3 e7                        	shl	edi, cl
   103ed: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   103f1: 83 f9 1c                     	cmp	ecx, 0x1c
   103f4: 72 08                        	jb	0x103fe <gz_block+0x212>
   103f6: f6 d9                        	neg	cl
   103f8: d3 e8                        	shr	eax, cl
   103fa: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   103fe: 83 c2 05                     	add	edx, 0x5
   10401: e9 bb 00 00 00               	jmp	0x104c1 <gz_block+0x2d5>
   10406: 89 c1                        	mov	ecx, eax
   10408: d1 e9                        	shr	ecx
   1040a: 83 f9 04                     	cmp	ecx, 0x4
   1040d: b9 01 00 00 00               	mov	ecx, 0x1
   10412: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   10416: 72 11                        	jb	0x10429 <gz_block+0x23d>
   10418: 89 c1                        	mov	ecx, eax
   1041a: c1 e9 03                     	shr	ecx, 0x3
   1041d: be 01 00 00 00               	mov	esi, 0x1
   10422: 46                           	inc	esi
   10423: d1 e9                        	shr	ecx
   10425: 75 fb                        	jne	0x10422 <gz_block+0x236>
   10427: 89 f1                        	mov	ecx, esi
   10429: 89 04 24                     	mov	dword ptr [esp], eax
   1042c: d3 2c 24                     	shr	dword ptr [esp], cl
   1042f: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   10433: 8b 34 24                     	mov	esi, dword ptr [esp]
   10436: 8d 0c 4e                     	lea	ecx, [esi + 2*ecx]
   10439: 0f b6 c9                     	movzx	ecx, cl
   1043c: 0f b6 b1 80 19 01 00         	movzx	esi, byte ptr [ecx + 0x11980]
   10443: 89 d7                        	mov	edi, edx
   10445: c1 ef 05                     	shr	edi, 0x5
   10448: 89 d1                        	mov	ecx, edx
   1044a: 83 e1 1f                     	and	ecx, 0x1f
   1044d: 75 05                        	jne	0x10454 <gz_block+0x268>
   1044f: 83 64 bd 00 00               	and	dword ptr [ebp + 4*edi], 0x0
   10454: c1 ee 03                     	shr	esi, 0x3
   10457: 89 34 24                     	mov	dword ptr [esp], esi
   1045a: 89 f5                        	mov	ebp, esi
   1045c: d3 e5                        	shl	ebp, cl
   1045e: 89 fe                        	mov	esi, edi
   10460: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10464: 09 2c b7                     	or	dword ptr [edi + 4*esi], ebp
   10467: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   1046b: 83 f9 1c                     	cmp	ecx, 0x1c
   1046e: 72 0d                        	jb	0x1047d <gz_block+0x291>
   10470: 89 f7                        	mov	edi, esi
   10472: f6 d9                        	neg	cl
   10474: 8b 34 24                     	mov	esi, dword ptr [esp]
   10477: d3 ee                        	shr	esi, cl
   10479: 89 74 bd 04                  	mov	dword ptr [ebp + 4*edi + 0x4], esi
   1047d: 83 c2 05                     	add	edx, 0x5
   10480: 31 f6                        	xor	esi, esi
   10482: 46                           	inc	esi
   10483: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10487: d3 e6                        	shl	esi, cl
   10489: 4e                           	dec	esi
   1048a: 21 f0                        	and	eax, esi
   1048c: 89 d6                        	mov	esi, edx
   1048e: c1 ee 05                     	shr	esi, 0x5
   10491: 89 d1                        	mov	ecx, edx
   10493: 83 e1 1f                     	and	ecx, 0x1f
   10496: 75 05                        	jne	0x1049d <gz_block+0x2b1>
   10498: 83 64 b5 00 00               	and	dword ptr [ebp + 4*esi], 0x0
   1049d: 89 04 24                     	mov	dword ptr [esp], eax
   104a0: d3 24 24                     	shl	dword ptr [esp], cl
   104a3: 8b 3c 24                     	mov	edi, dword ptr [esp]
   104a6: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   104aa: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   104ae: 01 cf                        	add	edi, ecx
   104b0: 83 ff 21                     	cmp	edi, 0x21
   104b3: 72 08                        	jb	0x104bd <gz_block+0x2d1>
   104b5: f6 d9                        	neg	cl
   104b7: d3 e8                        	shr	eax, cl
   104b9: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   104bd: 03 54 24 04                  	add	edx, dword ptr [esp + 0x4]
   104c1: 03 5c 24 08                  	add	ebx, dword ptr [esp + 0x8]
   104c5: e9 3b fe ff ff               	jmp	0x10305 <gz_block+0x119>
   104ca: 89 e8                        	mov	eax, ebp
   104cc: b9 00 01 00 00               	mov	ecx, 0x100
   104d1: e8 46 fc ff ff               	call	0x1011c <.reg.gz_symbol>
   104d6: 83 c4 10                     	add	esp, 0x10
   104d9: 5e                           	pop	esi
   104da: 5f                           	pop	edi
   104db: 5b                           	pop	ebx
   104dc: 5d                           	pop	ebp
   104dd: c3                           	ret

000104de <gz_encode>:
   104de: 55                           	push	ebp
   104df: 53                           	push	ebx
   104e0: 57                           	push	edi
   104e1: 56                           	push	esi
   104e2: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   104e6: 81 ff 00 10 00 00            	cmp	edi, 0x1000
   104ec: 76 07                        	jbe	0x104f5 <gz_encode+0x17>
   104ee: 31 c0                        	xor	eax, eax
   104f0: e9 ec 00 00 00               	jmp	0x105e1 <gz_encode+0x103>
   104f5: 8b 5c 24 20                  	mov	ebx, dword ptr [esp + 0x20]
   104f9: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   104fd: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   10501: 83 60 04 00                  	and	dword ptr [eax + 0x4], 0x0
   10505: c7 00 1f 8b 08 00            	mov	dword ptr [eax], 0x88b1f
   1050b: c7 40 08 00 ff 00 00         	mov	dword ptr [eax + 0x8], 0xff00
   10512: 53                           	push	ebx
   10513: 50                           	push	eax
   10514: 57                           	push	edi
   10515: 55                           	push	ebp
   10516: e8 d1 fc ff ff               	call	0x101ec <gz_block>
   1051b: 83 c4 10                     	add	esp, 0x10
   1051e: 89 c6                        	mov	esi, eax
   10520: 83 c6 07                     	add	esi, 0x7
   10523: 89 e8                        	mov	eax, ebp
   10525: 89 fa                        	mov	edx, edi
   10527: 89 d9                        	mov	ecx, ebx
   10529: e8 d2 fa ff ff               	call	0x10000 <.reg.gz_crc>
   1052e: 0f b7 d8                     	movzx	ebx, ax
   10531: 89 f5                        	mov	ebp, esi
   10533: c1 ed 05                     	shr	ebp, 0x5
   10536: 89 f1                        	mov	ecx, esi
   10538: 83 e1 18                     	and	ecx, 0x18
   1053b: 75 08                        	jne	0x10545 <gz_encode+0x67>
   1053d: 8b 54 24 1c                  	mov	edx, dword ptr [esp + 0x1c]
   10541: 83 24 aa 00                  	and	dword ptr [edx + 4*ebp], 0x0
   10545: 83 e6 f8                     	and	esi, -0x8
   10548: 89 da                        	mov	edx, ebx
   1054a: d3 e2                        	shl	edx, cl
   1054c: 8b 7c 24 1c                  	mov	edi, dword ptr [esp + 0x1c]
   10550: 09 14 af                     	or	dword ptr [edi + 4*ebp], edx
   10553: 83 f9 11                     	cmp	ecx, 0x11
   10556: 72 0c                        	jb	0x10564 <gz_encode+0x86>
   10558: f6 d9                        	neg	cl
   1055a: d3 eb                        	shr	ebx, cl
   1055c: 8b 4c 24 1c                  	mov	ecx, dword ptr [esp + 0x1c]
   10560: 89 5c a9 04                  	mov	dword ptr [ecx + 4*ebp + 0x4], ebx
   10564: 8d 4e 10                     	lea	ecx, [esi + 0x10]
   10567: c1 e8 10                     	shr	eax, 0x10
   1056a: 89 ca                        	mov	edx, ecx
   1056c: c1 ea 05                     	shr	edx, 0x5
   1056f: 83 e1 1f                     	and	ecx, 0x1f
   10572: 8b 6c 24 1c                  	mov	ebp, dword ptr [esp + 0x1c]
   10576: 75 05                        	jne	0x1057d <gz_encode+0x9f>
   10578: 83 64 95 00 00               	and	dword ptr [ebp + 4*edx], 0x0
   1057d: 89 c3                        	mov	ebx, eax
   1057f: d3 e3                        	shl	ebx, cl
   10581: 09 5c 95 00                  	or	dword ptr [ebp + 4*edx], ebx
   10585: 83 f9 11                     	cmp	ecx, 0x11
   10588: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   1058c: 72 08                        	jb	0x10596 <gz_encode+0xb8>
   1058e: f6 d9                        	neg	cl
   10590: d3 e8                        	shr	eax, cl
   10592: 89 44 95 04                  	mov	dword ptr [ebp + 4*edx + 0x4], eax
   10596: 8d 4e 20                     	lea	ecx, [esi + 0x20]
   10599: 89 c8                        	mov	eax, ecx
   1059b: c1 e8 05                     	shr	eax, 0x5
   1059e: 83 e1 1f                     	and	ecx, 0x1f
   105a1: 75 05                        	jne	0x105a8 <gz_encode+0xca>
   105a3: 83 64 85 00 00               	and	dword ptr [ebp + 4*eax], 0x0
   105a8: 89 fa                        	mov	edx, edi
   105aa: d3 e2                        	shl	edx, cl
   105ac: 09 54 85 00                  	or	dword ptr [ebp + 4*eax], edx
   105b0: 83 f9 11                     	cmp	ecx, 0x11
   105b3: 72 08                        	jb	0x105bd <gz_encode+0xdf>
   105b5: f6 d9                        	neg	cl
   105b7: d3 ef                        	shr	edi, cl
   105b9: 89 7c 85 04                  	mov	dword ptr [ebp + 4*eax + 0x4], edi
   105bd: 8d 4e 30                     	lea	ecx, [esi + 0x30]
   105c0: 89 c8                        	mov	eax, ecx
   105c2: c1 e8 05                     	shr	eax, 0x5
   105c5: 83 e1 1f                     	and	ecx, 0x1f
   105c8: 75 05                        	jne	0x105cf <gz_encode+0xf1>
   105ca: 83 64 85 00 00               	and	dword ptr [ebp + 4*eax], 0x0
   105cf: 83 f9 11                     	cmp	ecx, 0x11
   105d2: 72 05                        	jb	0x105d9 <gz_encode+0xfb>
   105d4: 83 64 85 04 00               	and	dword ptr [ebp + 4*eax + 0x4], 0x0
   105d9: 83 c6 40                     	add	esi, 0x40
   105dc: c1 ee 03                     	shr	esi, 0x3
   105df: 89 f0                        	mov	eax, esi
   105e1: 5e                           	pop	esi
   105e2: 5f                           	pop	edi
   105e3: 5b                           	pop	ebx
   105e4: 5d                           	pop	ebp
   105e5: c3                           	ret

000105e6 <gz_unpack>:
   105e6: 55                           	push	ebp
   105e7: 53                           	push	ebx
   105e8: 57                           	push	edi
   105e9: 56                           	push	esi
   105ea: 83 ec 0c                     	sub	esp, 0xc
   105ed: 83 7c 24 24 54               	cmp	dword ptr [esp + 0x24], 0x54
   105f2: 0f 82 4c 02 00 00            	jb	0x10844 <gz_unpack+0x25e>
   105f8: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   105fc: 31 db                        	xor	ebx, ebx
   105fe: 6a 53                        	push	0x53
   10600: 5d                           	pop	ebp
   10601: 89 ea                        	mov	edx, ebp
   10603: 89 e8                        	mov	eax, ebp
   10605: c1 e8 03                     	shr	eax, 0x3
   10608: 0f b7 04 07                  	movzx	eax, word ptr [edi + eax]
   1060c: 89 d1                        	mov	ecx, edx
   1060e: 80 e1 07                     	and	cl, 0x7
   10611: d3 e8                        	shr	eax, cl
   10613: 89 c1                        	mov	ecx, eax
   10615: 83 e1 1f                     	and	ecx, 0x1f
   10618: 0f b7 b4 09 a0 1a 01 00      	movzx	esi, word ptr [ecx + ecx + 0x11aa0]
   10620: c1 e8 05                     	shr	eax, 0x5
   10623: 83 e0 0f                     	and	eax, 0xf
   10626: 0f b6 a8 80 19 01 00         	movzx	ebp, byte ptr [eax + 0x11980]
   1062d: 89 f0                        	mov	eax, esi
   1062f: c1 e8 0c                     	shr	eax, 0xc
   10632: b1 0d                        	mov	cl, 0xd
   10634: 28 c1                        	sub	cl, al
   10636: 89 e8                        	mov	eax, ebp
   10638: d3 e8                        	shr	eax, cl
   1063a: 01 f0                        	add	eax, esi
   1063c: 89 c5                        	mov	ebp, eax
   1063e: c1 ed 0c                     	shr	ebp, 0xc
   10641: 01 d5                        	add	ebp, edx
   10643: 25 ff 01 00 00               	and	eax, 0x1ff
   10648: 3d 00 01 00 00               	cmp	eax, 0x100
   1064d: 73 26                        	jae	0x10675 <gz_unpack+0x8f>
   1064f: 39 5c 24 2c                  	cmp	dword ptr [esp + 0x2c], ebx
   10653: 0f 86 eb 01 00 00            	jbe	0x10844 <gz_unpack+0x25e>
   10659: 89 d9                        	mov	ecx, ebx
   1065b: 81 e1 ff ff ff 1f            	and	ecx, 0x1fffffff
   10661: 03 4c 24 28                  	add	ecx, dword ptr [esp + 0x28]
   10665: f6 c3 03                     	test	bl, 0x3
   10668: 75 03                        	jne	0x1066d <gz_unpack+0x87>
   1066a: 83 21 00                     	and	dword ptr [ecx], 0x0
   1066d: 88 01                        	mov	byte ptr [ecx], al
   1066f: 43                           	inc	ebx
   10670: e9 c5 01 00 00               	jmp	0x1083a <gz_unpack+0x254>
   10675: 3d 1d 01 00 00               	cmp	eax, 0x11d
   1067a: 0f 87 c4 01 00 00            	ja	0x10844 <gz_unpack+0x25e>
   10680: 3d 00 01 00 00               	cmp	eax, 0x100
   10685: 0f 84 c3 01 00 00            	je	0x1084e <gz_unpack+0x268>
   1068b: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10690: ba 02 01 00 00               	mov	edx, 0x102
   10695: 74 6b                        	je	0x10702 <gz_unpack+0x11c>
   10697: 3d 09 01 00 00               	cmp	eax, 0x109
   1069c: 73 08                        	jae	0x106a6 <gz_unpack+0xc0>
   1069e: 8d 90 02 ff ff ff            	lea	edx, [eax - 0xfe]
   106a4: eb 5c                        	jmp	0x10702 <gz_unpack+0x11c>
   106a6: 89 04 24                     	mov	dword ptr [esp], eax
   106a9: 8d b0 ff fe ff ff            	lea	esi, [eax - 0x101]
   106af: 89 f0                        	mov	eax, esi
   106b1: c1 e8 02                     	shr	eax, 0x2
   106b4: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   106b7: 83 e6 03                     	and	esi, 0x3
   106ba: 83 ce 04                     	or	esi, 0x4
   106bd: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   106c1: d3 e6                        	shl	esi, cl
   106c3: 89 fa                        	mov	edx, edi
   106c5: 89 ef                        	mov	edi, ebp
   106c7: c1 ef 05                     	shr	edi, 0x5
   106ca: 89 e9                        	mov	ecx, ebp
   106cc: 83 e1 1f                     	and	ecx, 0x1f
   106cf: 8b 14 ba                     	mov	edx, dword ptr [edx + 4*edi]
   106d2: d3 ea                        	shr	edx, cl
   106d4: 8d 44 01 ff                  	lea	eax, [ecx + eax - 0x1]
   106d8: 83 f8 21                     	cmp	eax, 0x21
   106db: 72 0e                        	jb	0x106eb <gz_unpack+0x105>
   106dd: 8b 44 24 20                  	mov	eax, dword ptr [esp + 0x20]
   106e1: 8b 44 b8 04                  	mov	eax, dword ptr [eax + 4*edi + 0x4]
   106e5: f6 d9                        	neg	cl
   106e7: d3 e0                        	shl	eax, cl
   106e9: 09 c2                        	or	edx, eax
   106eb: 31 c0                        	xor	eax, eax
   106ed: 40                           	inc	eax
   106ee: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   106f2: d3 e0                        	shl	eax, cl
   106f4: 48                           	dec	eax
   106f5: 21 d0                        	and	eax, edx
   106f7: 8d 54 06 03                  	lea	edx, [esi + eax + 0x3]
   106fb: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   106ff: 8b 04 24                     	mov	eax, dword ptr [esp]
   10702: 89 c1                        	mov	ecx, eax
   10704: 05 f7 fe ff ff               	add	eax, 0xfffffef7
   10709: 83 f8 14                     	cmp	eax, 0x14
   1070c: 73 0d                        	jae	0x1071b <gz_unpack+0x135>
   1070e: 81 c1 ff fe ff ff            	add	ecx, 0xfffffeff
   10714: c1 e9 02                     	shr	ecx, 0x2
   10717: 8d 6c 29 ff                  	lea	ebp, [ecx + ebp - 0x1]
   1071b: 89 ee                        	mov	esi, ebp
   1071d: c1 ee 05                     	shr	esi, 0x5
   10720: 89 e9                        	mov	ecx, ebp
   10722: 83 e1 1f                     	and	ecx, 0x1f
   10725: 8b 04 b7                     	mov	eax, dword ptr [edi + 4*esi]
   10728: d3 e8                        	shr	eax, cl
   1072a: 83 f9 1c                     	cmp	ecx, 0x1c
   1072d: 72 0a                        	jb	0x10739 <gz_unpack+0x153>
   1072f: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10733: f6 d9                        	neg	cl
   10735: d3 e6                        	shl	esi, cl
   10737: 09 f0                        	or	eax, esi
   10739: 83 e0 1f                     	and	eax, 0x1f
   1073c: 0f b6 80 80 19 01 00         	movzx	eax, byte ptr [eax + 0x11980]
   10743: c1 e8 03                     	shr	eax, 0x3
   10746: 83 f8 1d                     	cmp	eax, 0x1d
   10749: 0f 87 f5 00 00 00            	ja	0x10844 <gz_unpack+0x25e>
   1074f: 83 c5 05                     	add	ebp, 0x5
   10752: 83 f8 04                     	cmp	eax, 0x4
   10755: 72 4c                        	jb	0x107a3 <gz_unpack+0x1bd>
   10757: 89 c1                        	mov	ecx, eax
   10759: d1 e9                        	shr	ecx
   1075b: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   1075f: 49                           	dec	ecx
   10760: 83 e0 01                     	and	eax, 0x1
   10763: 83 c8 02                     	or	eax, 0x2
   10766: 89 0c 24                     	mov	dword ptr [esp], ecx
   10769: d3 e0                        	shl	eax, cl
   1076b: 89 ee                        	mov	esi, ebp
   1076d: c1 ee 05                     	shr	esi, 0x5
   10770: 89 e9                        	mov	ecx, ebp
   10772: 83 e1 1f                     	and	ecx, 0x1f
   10775: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10779: 8b 3c b7                     	mov	edi, dword ptr [edi + 4*esi]
   1077c: d3 ef                        	shr	edi, cl
   1077e: 89 7c 24 04                  	mov	dword ptr [esp + 0x4], edi
   10782: 8b 7c 24 08                  	mov	edi, dword ptr [esp + 0x8]
   10786: 8d 7c 39 ff                  	lea	edi, [ecx + edi - 0x1]
   1078a: 83 ff 21                     	cmp	edi, 0x21
   1078d: 72 17                        	jb	0x107a6 <gz_unpack+0x1c0>
   1078f: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10793: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10797: f6 d9                        	neg	cl
   10799: d3 e6                        	shl	esi, cl
   1079b: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   1079f: 09 f7                        	or	edi, esi
   107a1: eb 07                        	jmp	0x107aa <gz_unpack+0x1c4>
   107a3: 40                           	inc	eax
   107a4: eb 15                        	jmp	0x107bb <gz_unpack+0x1d5>
   107a6: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   107aa: 31 f6                        	xor	esi, esi
   107ac: 46                           	inc	esi
   107ad: 8b 0c 24                     	mov	ecx, dword ptr [esp]
   107b0: d3 e6                        	shl	esi, cl
   107b2: 4e                           	dec	esi
   107b3: 21 fe                        	and	esi, edi
   107b5: 8d 44 30 01                  	lea	eax, [eax + esi + 0x1]
   107b9: 01 cd                        	add	ebp, ecx
   107bb: 39 d8                        	cmp	eax, ebx
   107bd: 0f 87 81 00 00 00            	ja	0x10844 <gz_unpack+0x25e>
   107c3: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   107c7: 29 d9                        	sub	ecx, ebx
   107c9: 39 ca                        	cmp	edx, ecx
   107cb: 77 77                        	ja	0x10844 <gz_unpack+0x25e>
   107cd: 85 d2                        	test	edx, edx
   107cf: 74 65                        	je	0x10836 <gz_unpack+0x250>
   107d1: 89 d9                        	mov	ecx, ebx
   107d3: 09 d1                        	or	ecx, edx
   107d5: 81 f9 ff ff ff 0f            	cmp	ecx, 0xfffffff
   107db: 77 31                        	ja	0x1080e <gz_unpack+0x228>
   107dd: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   107e0: 39 d9                        	cmp	ecx, ebx
   107e2: 73 2a                        	jae	0x1080e <gz_unpack+0x228>
   107e4: 85 d2                        	test	edx, edx
   107e6: 74 26                        	je	0x1080e <gz_unpack+0x228>
   107e8: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   107ec: 8d 3c 19                     	lea	edi, [ecx + ebx]
   107ef: 89 fe                        	mov	esi, edi
   107f1: 29 c6                        	sub	esi, eax
   107f3: 01 d3                        	add	ebx, edx
   107f5: 89 d8                        	mov	eax, ebx
   107f7: f7 d8                        	neg	eax
   107f9: 83 e0 03                     	and	eax, 0x3
   107fc: 89 04 24                     	mov	dword ptr [esp], eax
   107ff: 31 c0                        	xor	eax, eax
   10801: 89 d1                        	mov	ecx, edx
   10803: 8b 14 24                     	mov	edx, dword ptr [esp]
   10806: f3 a4                        	rep		movsb	byte ptr es:[edi], byte ptr [esi]
   10808: 89 d1                        	mov	ecx, edx
   1080a: f3 aa                        	rep		stosb	byte ptr es:[edi], al
   1080c: eb 28                        	jmp	0x10836 <gz_unpack+0x250>
   1080e: f7 d8                        	neg	eax
   10810: 4a                           	dec	edx
   10811: 8d 0c 18                     	lea	ecx, [eax + ebx]
   10814: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10818: 0f b6 0c 0f                  	movzx	ecx, byte ptr [edi + ecx]
   1081c: 89 de                        	mov	esi, ebx
   1081e: 81 e6 ff ff ff 1f            	and	esi, 0x1fffffff
   10824: 01 fe                        	add	esi, edi
   10826: f6 c3 03                     	test	bl, 0x3
   10829: 75 03                        	jne	0x1082e <gz_unpack+0x248>
   1082b: 83 26 00                     	and	dword ptr [esi], 0x0
   1082e: 88 0e                        	mov	byte ptr [esi], cl
   10830: 43                           	inc	ebx
   10831: 83 c2 ff                     	add	edx, -0x1
   10834: 72 db                        	jb	0x10811 <gz_unpack+0x22b>
   10836: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1083a: 3b 6c 24 24                  	cmp	ebp, dword ptr [esp + 0x24]
   1083e: 0f 82 bd fd ff ff            	jb	0x10601 <gz_unpack+0x1b>
   10844: 31 c0                        	xor	eax, eax
   10846: 83 c4 0c                     	add	esp, 0xc
   10849: 5e                           	pop	esi
   1084a: 5f                           	pop	edi
   1084b: 5b                           	pop	ebx
   1084c: 5d                           	pop	ebp
   1084d: c3                           	ret
   1084e: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10852: 31 d9                        	xor	ecx, ebx
   10854: 83 c5 07                     	add	ebp, 0x7
   10857: 33 6c 24 24                  	xor	ebp, dword ptr [esp + 0x24]
   1085b: c1 ed 03                     	shr	ebp, 0x3
   1085e: 31 c0                        	xor	eax, eax
   10860: 09 cd                        	or	ebp, ecx
   10862: 0f 94 c0                     	sete	al
   10865: eb df                        	jmp	0x10846 <gz_unpack+0x260>

00010867 <gz_decode>:
   10867: 55                           	push	ebp
   10868: 53                           	push	ebx
   10869: 57                           	push	edi
   1086a: 56                           	push	esi
   1086b: 8b 44 24 18                  	mov	eax, dword ptr [esp + 0x18]
   1086f: 8d 48 ec                     	lea	ecx, [eax - 0x14]
   10872: 81 f9 ec 1f 00 00            	cmp	ecx, 0x1fec
   10878: 0f 87 87 00 00 00            	ja	0x10905 <gz_decode+0x9e>
   1087e: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   10882: 81 7d 00 1f 8b 08 00         	cmp	dword ptr [ebp], 0x88b1f
   10889: 75 7a                        	jne	0x10905 <gz_decode+0x9e>
   1088b: 0f b7 4d 0a                  	movzx	ecx, word ptr [ebp + 0xa]
   1088f: 83 e1 07                     	and	ecx, 0x7
   10892: 83 f9 03                     	cmp	ecx, 0x3
   10895: 75 6e                        	jne	0x10905 <gz_decode+0x9e>
   10897: 8d 1c c5 c0 ff ff ff         	lea	ebx, [8*eax - 0x40]
   1089e: 8d 0c c5 e0 ff ff ff         	lea	ecx, [8*eax - 0x20]
   108a5: 89 ca                        	mov	edx, ecx
   108a7: c1 ea 05                     	shr	edx, 0x5
   108aa: 83 e1 18                     	and	ecx, 0x18
   108ad: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108b1: d3 e8                        	shr	eax, cl
   108b3: 83 f9 11                     	cmp	ecx, 0x11
   108b6: 72 0a                        	jb	0x108c2 <gz_decode+0x5b>
   108b8: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108bc: f6 d9                        	neg	cl
   108be: d3 e2                        	shl	edx, cl
   108c0: 09 d0                        	or	eax, edx
   108c2: 0f b7 f0                     	movzx	esi, ax
   108c5: 8d 4b 30                     	lea	ecx, [ebx + 0x30]
   108c8: 89 ca                        	mov	edx, ecx
   108ca: c1 ea 05                     	shr	edx, 0x5
   108cd: 83 e1 1f                     	and	ecx, 0x1f
   108d0: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108d4: d3 e8                        	shr	eax, cl
   108d6: 83 f9 11                     	cmp	ecx, 0x11
   108d9: 72 0a                        	jb	0x108e5 <gz_decode+0x7e>
   108db: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108df: f6 d9                        	neg	cl
   108e1: d3 e2                        	shl	edx, cl
   108e3: 09 d0                        	or	eax, edx
   108e5: 81 fe 00 10 00 00            	cmp	esi, 0x1000
   108eb: 77 18                        	ja	0x10905 <gz_decode+0x9e>
   108ed: 66 85 c0                     	test	ax, ax
   108f0: 75 13                        	jne	0x10905 <gz_decode+0x9e>
   108f2: 56                           	push	esi
   108f3: ff 74 24 20                  	push	dword ptr [esp + 0x20]
   108f7: 53                           	push	ebx
   108f8: 55                           	push	ebp
   108f9: e8 e8 fc ff ff               	call	0x105e6 <gz_unpack>
   108fe: 83 c4 10                     	add	esp, 0x10
   10901: 85 c0                        	test	eax, eax
   10903: 75 07                        	jne	0x1090c <gz_decode+0xa5>
   10905: 31 c0                        	xor	eax, eax
   10907: 5e                           	pop	esi
   10908: 5f                           	pop	edi
   10909: 5b                           	pop	ebx
   1090a: 5d                           	pop	ebp
   1090b: c3                           	ret
   1090c: 89 da                        	mov	edx, ebx
   1090e: c1 ea 05                     	shr	edx, 0x5
   10911: 89 d9                        	mov	ecx, ebx
   10913: 83 e1 1f                     	and	ecx, 0x1f
   10916: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1091a: d3 e8                        	shr	eax, cl
   1091c: 83 f9 11                     	cmp	ecx, 0x11
   1091f: 72 0a                        	jb	0x1092b <gz_decode+0xc4>
   10921: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10925: f6 d9                        	neg	cl
   10927: d3 e2                        	shl	edx, cl
   10929: 09 d0                        	or	eax, edx
   1092b: 0f b7 f8                     	movzx	edi, ax
   1092e: 83 c3 10                     	add	ebx, 0x10
   10931: 89 da                        	mov	edx, ebx
   10933: c1 ea 05                     	shr	edx, 0x5
   10936: 83 e3 1f                     	and	ebx, 0x1f
   10939: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1093d: 89 d9                        	mov	ecx, ebx
   1093f: d3 e8                        	shr	eax, cl
   10941: 83 fb 11                     	cmp	ebx, 0x11
   10944: 72 0c                        	jb	0x10952 <gz_decode+0xeb>
   10946: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   1094a: f6 db                        	neg	bl
   1094c: 89 d9                        	mov	ecx, ebx
   1094e: d3 e2                        	shl	edx, cl
   10950: 09 d0                        	or	eax, edx
   10952: c1 e0 10                     	shl	eax, 0x10
   10955: 09 c7                        	or	edi, eax
   10957: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1095b: 89 f2                        	mov	edx, esi
   1095d: 8b 4c 24 20                  	mov	ecx, dword ptr [esp + 0x20]
   10961: e8 9a f6 ff ff               	call	0x10000 <.reg.gz_crc>
   10966: 31 c9                        	xor	ecx, ecx
   10968: 39 f8                        	cmp	eax, edi
   1096a: 0f 94 c1                     	sete	cl
   1096d: 89 c8                        	mov	eax, ecx
   1096f: eb 96                        	jmp	0x10907 <gz_decode+0xa0>
