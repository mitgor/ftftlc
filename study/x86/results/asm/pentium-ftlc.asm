
build/x86/pentium-ftlc:	file format elf32-i386

Disassembly of section .text:

00010000 <.reg.gz_crc>:
   10000: 55                           	push	ebp
   10001: 53                           	push	ebx
   10002: 57                           	push	edi
   10003: 56                           	push	esi
   10004: 83 ec 0c                     	sub	esp, 0xc
   10007: 89 54 24 04                  	mov	dword ptr [esp + 0x4], edx
   1000b: 89 04 24                     	mov	dword ptr [esp], eax
   1000e: c7 44 24 08 a0 1a 01 00      	mov	dword ptr [esp + 0x8], 0x11aa0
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
   10126: 73 36                        	jae	0x1015e <.reg.gz_symbol+0x41>
   10128: 0f b6 b1 d0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119d0]
   1012f: 89 d7                        	mov	edi, edx
   10131: c1 ef 05                     	shr	edi, 0x5
   10134: 89 d1                        	mov	ecx, edx
   10136: 83 e1 1f                     	and	ecx, 0x1f
   10139: 75 07                        	jne	0x10142 <.reg.gz_symbol+0x25>
   1013b: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   10142: 89 f3                        	mov	ebx, esi
   10144: d3 e3                        	shl	ebx, cl
   10146: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   10149: 83 f9 19                     	cmp	ecx, 0x19
   1014c: 72 08                        	jb	0x10156 <.reg.gz_symbol+0x39>
   1014e: f6 d9                        	neg	cl
   10150: d3 ee                        	shr	esi, cl
   10152: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   10156: 83 c2 08                     	add	edx, 0x8
   10159: e9 83 00 00 00               	jmp	0x101e1 <.reg.gz_symbol+0xc4>
   1015e: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10164: 73 37                        	jae	0x1019d <.reg.gz_symbol+0x80>
   10166: 0f b6 89 a0 19 01 00         	movzx	ecx, byte ptr [ecx + 0x119a0]
   1016d: 8d 74 09 01                  	lea	esi, [ecx + ecx + 0x1]
   10171: 89 d7                        	mov	edi, edx
   10173: c1 ef 05                     	shr	edi, 0x5
   10176: 89 d1                        	mov	ecx, edx
   10178: 83 e1 1f                     	and	ecx, 0x1f
   1017b: 75 07                        	jne	0x10184 <.reg.gz_symbol+0x67>
   1017d: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   10184: 89 f3                        	mov	ebx, esi
   10186: d3 e3                        	shl	ebx, cl
   10188: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   1018b: 83 f9 18                     	cmp	ecx, 0x18
   1018e: 72 08                        	jb	0x10198 <.reg.gz_symbol+0x7b>
   10190: f6 d9                        	neg	cl
   10192: d3 ee                        	shr	esi, cl
   10194: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   10198: 83 c2 09                     	add	edx, 0x9
   1019b: eb 44                        	jmp	0x101e1 <.reg.gz_symbol+0xc4>
   1019d: 81 f9 18 01 00 00            	cmp	ecx, 0x118
   101a3: 73 42                        	jae	0x101e7 <.reg.gz_symbol+0xca>
   101a5: 81 c1 00 ff ff ff            	add	ecx, 0xffffff00
   101ab: 0f b6 c9                     	movzx	ecx, cl
   101ae: 0f b6 b1 a0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119a0]
   101b5: d1 ee                        	shr	esi
   101b7: 89 d7                        	mov	edi, edx
   101b9: c1 ef 05                     	shr	edi, 0x5
   101bc: 89 d1                        	mov	ecx, edx
   101be: 83 e1 1f                     	and	ecx, 0x1f
   101c1: 75 07                        	jne	0x101ca <.reg.gz_symbol+0xad>
   101c3: c7 04 b8 00 00 00 00         	mov	dword ptr [eax + 4*edi], 0x0
   101ca: 89 f3                        	mov	ebx, esi
   101cc: d3 e3                        	shl	ebx, cl
   101ce: 09 1c b8                     	or	dword ptr [eax + 4*edi], ebx
   101d1: 83 f9 1a                     	cmp	ecx, 0x1a
   101d4: 72 08                        	jb	0x101de <.reg.gz_symbol+0xc1>
   101d6: f6 d9                        	neg	cl
   101d8: d3 ee                        	shr	esi, cl
   101da: 89 74 b8 04                  	mov	dword ptr [eax + 4*edi + 0x4], esi
   101de: 83 c2 07                     	add	edx, 0x7
   101e1: 89 d0                        	mov	eax, edx
   101e3: 5e                           	pop	esi
   101e4: 5f                           	pop	edi
   101e5: 5b                           	pop	ebx
   101e6: c3                           	ret
   101e7: 83 c1 a8                     	add	ecx, -0x58
   101ea: 0f b6 c9                     	movzx	ecx, cl
   101ed: 0f b6 b1 a0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119a0]
   101f4: e9 36 ff ff ff               	jmp	0x1012f <.reg.gz_symbol+0x12>

000101f9 <gz_block>:
   101f9: 55                           	push	ebp
   101fa: 53                           	push	ebx
   101fb: 57                           	push	edi
   101fc: 56                           	push	esi
   101fd: 83 ec 0c                     	sub	esp, 0xc
   10200: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10204: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   10208: 8b 74 24 24                  	mov	esi, dword ptr [esp + 0x24]
   1020c: 31 db                        	xor	ebx, ebx
   1020e: 31 c0                        	xor	eax, eax
   10210: b9 00 04 00 00               	mov	ecx, 0x400
   10215: f3 ab                        	rep		stosd	dword ptr es:[edi], eax
   10217: 80 4d 0a 03                  	or	byte ptr [ebp + 0xa], 0x3
   1021b: ba 53 00 00 00               	mov	edx, 0x53
   10220: 85 f6                        	test	esi, esi
   10222: 0f 84 b2 02 00 00            	je	0x104da <gz_block+0x2e1>
   10228: 8d 43 02                     	lea	eax, [ebx + 0x2]
   1022b: 39 f0                        	cmp	eax, esi
   1022d: 0f 83 ce 00 00 00            	jae	0x10301 <gz_block+0x108>
   10233: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10237: 0f b6 0c 1f                  	movzx	ecx, byte ptr [edi + ebx]
   1023b: 0f b6 44 1f 01               	movzx	eax, byte ptr [edi + ebx + 0x1]
   10240: 8d 34 89                     	lea	esi, [ecx + 4*ecx]
   10243: c1 e1 08                     	shl	ecx, 0x8
   10246: 29 f1                        	sub	ecx, esi
   10248: 0f b6 74 1f 02               	movzx	esi, byte ptr [edi + ebx + 0x2]
   1024d: 01 f1                        	add	ecx, esi
   1024f: 89 c6                        	mov	esi, eax
   10251: c1 e6 05                     	shl	esi, 0x5
   10254: 29 c6                        	sub	esi, eax
   10256: 8d 43 01                     	lea	eax, [ebx + 0x1]
   10259: 01 ce                        	add	esi, ecx
   1025b: 81 e6 ff 03 00 00            	and	esi, 0x3ff
   10261: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10265: 8b 2c b1                     	mov	ebp, dword ptr [ecx + 4*esi]
   10268: 89 04 b1                     	mov	dword ptr [ecx + 4*esi], eax
   1026b: 85 ed                        	test	ebp, ebp
   1026d: 0f 84 8e 00 00 00            	je	0x10301 <gz_block+0x108>
   10273: 8d 7d ff                     	lea	edi, [ebp - 0x1]
   10276: 8b 4c 24 20                  	mov	ecx, dword ptr [esp + 0x20]
   1027a: 8d 34 19                     	lea	esi, [ecx + ebx]
   1027d: 01 cf                        	add	edi, ecx
   1027f: 8a 0e                        	mov	cl, byte ptr [esi]
   10281: 3a 0f                        	cmp	cl, byte ptr [edi]
   10283: 75 7c                        	jne	0x10301 <gz_block+0x108>
   10285: 89 6c 24 04                  	mov	dword ptr [esp + 0x4], ebp
   10289: 8b 6c 24 24                  	mov	ebp, dword ptr [esp + 0x24]
   1028d: 29 c5                        	sub	ebp, eax
   1028f: b9 01 01 00 00               	mov	ecx, 0x101
   10294: 39 cd                        	cmp	ebp, ecx
   10296: 72 05                        	jb	0x1029d <gz_block+0xa4>
   10298: bd 01 01 00 00               	mov	ebp, 0x101
   1029d: 39 44 24 24                  	cmp	dword ptr [esp + 0x24], eax
   102a1: 76 5e                        	jbe	0x10301 <gz_block+0x108>
   102a3: 46                           	inc	esi
   102a4: 47                           	inc	edi
   102a5: 89 6c 24 08                  	mov	dword ptr [esp + 0x8], ebp
   102a9: 8b 4c 24 08                  	mov	ecx, dword ptr [esp + 0x8]
   102ad: f3 a6                        	rep		cmpsb	byte ptr [esi], byte ptr es:[edi]
   102af: 75 01                        	jne	0x102b2 <gz_block+0xb9>
   102b1: 49                           	dec	ecx
   102b2: 29 4c 24 08                  	sub	dword ptr [esp + 0x8], ecx
   102b6: 8b 44 24 08                  	mov	eax, dword ptr [esp + 0x8]
   102ba: 83 f8 02                     	cmp	eax, 0x2
   102bd: 76 42                        	jbe	0x10301 <gz_block+0x108>
   102bf: 3d 02 01 00 00               	cmp	eax, 0x102
   102c4: 75 62                        	jne	0x10328 <gz_block+0x12f>
   102c6: 89 d0                        	mov	eax, edx
   102c8: c1 e8 05                     	shr	eax, 0x5
   102cb: 89 d1                        	mov	ecx, edx
   102cd: 83 e1 1f                     	and	ecx, 0x1f
   102d0: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   102d4: 75 07                        	jne	0x102dd <gz_block+0xe4>
   102d6: c7 04 87 00 00 00 00         	mov	dword ptr [edi + 4*eax], 0x0
   102dd: be a3 00 00 00               	mov	esi, 0xa3
   102e2: d3 e6                        	shl	esi, cl
   102e4: 09 34 87                     	or	dword ptr [edi + 4*eax], esi
   102e7: 83 f9 19                     	cmp	ecx, 0x19
   102ea: 72 0d                        	jb	0x102f9 <gz_block+0x100>
   102ec: f6 d9                        	neg	cl
   102ee: be a3 00 00 00               	mov	esi, 0xa3
   102f3: d3 ee                        	shr	esi, cl
   102f5: 89 74 87 04                  	mov	dword ptr [edi + 4*eax + 0x4], esi
   102f9: 83 c2 08                     	add	edx, 0x8
   102fc: e9 c0 00 00 00               	jmp	0x103c1 <gz_block+0x1c8>
   10301: 8b 44 24 20                  	mov	eax, dword ptr [esp + 0x20]
   10305: 0f b6 0c 18                  	movzx	ecx, byte ptr [eax + ebx]
   10309: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   1030d: 89 e8                        	mov	eax, ebp
   1030f: e8 09 fe ff ff               	call	0x1011d <.reg.gz_symbol>
   10314: 89 c2                        	mov	edx, eax
   10316: 43                           	inc	ebx
   10317: 8b 74 24 24                  	mov	esi, dword ptr [esp + 0x24]
   1031b: 39 f3                        	cmp	ebx, esi
   1031d: 0f 82 05 ff ff ff            	jb	0x10228 <gz_block+0x2f>
   10323: e9 b2 01 00 00               	jmp	0x104da <gz_block+0x2e1>
   10328: 8d 70 fd                     	lea	esi, [eax - 0x3]
   1032b: 83 fe 08                     	cmp	esi, 0x8
   1032e: 73 13                        	jae	0x10343 <gz_block+0x14a>
   10330: 8d 88 fe 00 00 00            	lea	ecx, [eax + 0xfe]
   10336: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   1033a: e8 de fd ff ff               	call	0x1011d <.reg.gz_symbol>
   1033f: 89 c2                        	mov	edx, eax
   10341: eb 7e                        	jmp	0x103c1 <gz_block+0x1c8>
   10343: 89 f0                        	mov	eax, esi
   10345: d1 e8                        	shr	eax
   10347: 83 f8 08                     	cmp	eax, 0x8
   1034a: b9 01 00 00 00               	mov	ecx, 0x1
   1034f: 72 0f                        	jb	0x10360 <gz_block+0x167>
   10351: 89 f0                        	mov	eax, esi
   10353: c1 e8 04                     	shr	eax, 0x4
   10356: b9 01 00 00 00               	mov	ecx, 0x1
   1035b: 41                           	inc	ecx
   1035c: d1 e8                        	shr	eax
   1035e: 75 fb                        	jne	0x1035b <gz_block+0x162>
   10360: 89 f0                        	mov	eax, esi
   10362: 89 cf                        	mov	edi, ecx
   10364: d3 e8                        	shr	eax, cl
   10366: 8d 8c b8 01 01 00 00         	lea	ecx, [eax + 4*edi + 0x101]
   1036d: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   10371: e8 a7 fd ff ff               	call	0x1011d <.reg.gz_symbol>
   10376: 89 c2                        	mov	edx, eax
   10378: 31 c0                        	xor	eax, eax
   1037a: 40                           	inc	eax
   1037b: 89 f9                        	mov	ecx, edi
   1037d: 89 3c 24                     	mov	dword ptr [esp], edi
   10380: d3 e0                        	shl	eax, cl
   10382: 48                           	dec	eax
   10383: 21 f0                        	and	eax, esi
   10385: 89 d6                        	mov	esi, edx
   10387: c1 ee 05                     	shr	esi, 0x5
   1038a: 89 d1                        	mov	ecx, edx
   1038c: 83 e1 1f                     	and	ecx, 0x1f
   1038f: 75 0b                        	jne	0x1039c <gz_block+0x1a3>
   10391: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10395: c7 04 b7 00 00 00 00         	mov	dword ptr [edi + 4*esi], 0x0
   1039c: 89 c7                        	mov	edi, eax
   1039e: d3 e7                        	shl	edi, cl
   103a0: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   103a4: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   103a8: 8b 3c 24                     	mov	edi, dword ptr [esp]
   103ab: 01 cf                        	add	edi, ecx
   103ad: 83 ff 21                     	cmp	edi, 0x21
   103b0: 72 0c                        	jb	0x103be <gz_block+0x1c5>
   103b2: f6 d9                        	neg	cl
   103b4: d3 e8                        	shr	eax, cl
   103b6: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   103ba: 89 44 b1 04                  	mov	dword ptr [ecx + 4*esi + 0x4], eax
   103be: 03 14 24                     	add	edx, dword ptr [esp]
   103c1: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   103c5: 89 d8                        	mov	eax, ebx
   103c7: 29 c8                        	sub	eax, ecx
   103c9: 83 f8 04                     	cmp	eax, 0x4
   103cc: 73 42                        	jae	0x10410 <gz_block+0x217>
   103ce: 0f b6 c0                     	movzx	eax, al
   103d1: 0f b6 80 a0 19 01 00         	movzx	eax, byte ptr [eax + 0x119a0]
   103d8: 89 d6                        	mov	esi, edx
   103da: c1 ee 05                     	shr	esi, 0x5
   103dd: 89 d1                        	mov	ecx, edx
   103df: 83 e1 1f                     	and	ecx, 0x1f
   103e2: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   103e6: 75 08                        	jne	0x103f0 <gz_block+0x1f7>
   103e8: c7 44 b5 00 00 00 00 00      	mov	dword ptr [ebp + 4*esi], 0x0
   103f0: c1 e8 03                     	shr	eax, 0x3
   103f3: 89 c7                        	mov	edi, eax
   103f5: d3 e7                        	shl	edi, cl
   103f7: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   103fb: 83 f9 1c                     	cmp	ecx, 0x1c
   103fe: 72 08                        	jb	0x10408 <gz_block+0x20f>
   10400: f6 d9                        	neg	cl
   10402: d3 e8                        	shr	eax, cl
   10404: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   10408: 83 c2 05                     	add	edx, 0x5
   1040b: e9 c1 00 00 00               	jmp	0x104d1 <gz_block+0x2d8>
   10410: 89 c1                        	mov	ecx, eax
   10412: d1 e9                        	shr	ecx
   10414: 83 f9 04                     	cmp	ecx, 0x4
   10417: b9 01 00 00 00               	mov	ecx, 0x1
   1041c: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   10420: 72 11                        	jb	0x10433 <gz_block+0x23a>
   10422: 89 c1                        	mov	ecx, eax
   10424: c1 e9 03                     	shr	ecx, 0x3
   10427: be 01 00 00 00               	mov	esi, 0x1
   1042c: 46                           	inc	esi
   1042d: d1 e9                        	shr	ecx
   1042f: 75 fb                        	jne	0x1042c <gz_block+0x233>
   10431: 89 f1                        	mov	ecx, esi
   10433: 89 04 24                     	mov	dword ptr [esp], eax
   10436: d3 2c 24                     	shr	dword ptr [esp], cl
   10439: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   1043d: 8b 34 24                     	mov	esi, dword ptr [esp]
   10440: 8d 0c 4e                     	lea	ecx, [esi + 2*ecx]
   10443: 0f b6 c9                     	movzx	ecx, cl
   10446: 0f b6 b1 a0 19 01 00         	movzx	esi, byte ptr [ecx + 0x119a0]
   1044d: 89 d7                        	mov	edi, edx
   1044f: c1 ef 05                     	shr	edi, 0x5
   10452: 89 d1                        	mov	ecx, edx
   10454: 83 e1 1f                     	and	ecx, 0x1f
   10457: 75 08                        	jne	0x10461 <gz_block+0x268>
   10459: c7 44 bd 00 00 00 00 00      	mov	dword ptr [ebp + 4*edi], 0x0
   10461: c1 ee 03                     	shr	esi, 0x3
   10464: 89 34 24                     	mov	dword ptr [esp], esi
   10467: 89 f5                        	mov	ebp, esi
   10469: d3 e5                        	shl	ebp, cl
   1046b: 89 fe                        	mov	esi, edi
   1046d: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10471: 09 2c b7                     	or	dword ptr [edi + 4*esi], ebp
   10474: 8b 6c 24 28                  	mov	ebp, dword ptr [esp + 0x28]
   10478: 83 f9 1c                     	cmp	ecx, 0x1c
   1047b: 72 0d                        	jb	0x1048a <gz_block+0x291>
   1047d: 89 f7                        	mov	edi, esi
   1047f: f6 d9                        	neg	cl
   10481: 8b 34 24                     	mov	esi, dword ptr [esp]
   10484: d3 ee                        	shr	esi, cl
   10486: 89 74 bd 04                  	mov	dword ptr [ebp + 4*edi + 0x4], esi
   1048a: 83 c2 05                     	add	edx, 0x5
   1048d: 31 f6                        	xor	esi, esi
   1048f: 46                           	inc	esi
   10490: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10494: d3 e6                        	shl	esi, cl
   10496: 4e                           	dec	esi
   10497: 21 f0                        	and	eax, esi
   10499: 89 d6                        	mov	esi, edx
   1049b: c1 ee 05                     	shr	esi, 0x5
   1049e: 89 d1                        	mov	ecx, edx
   104a0: 83 e1 1f                     	and	ecx, 0x1f
   104a3: 75 08                        	jne	0x104ad <gz_block+0x2b4>
   104a5: c7 44 b5 00 00 00 00 00      	mov	dword ptr [ebp + 4*esi], 0x0
   104ad: 89 04 24                     	mov	dword ptr [esp], eax
   104b0: d3 24 24                     	shl	dword ptr [esp], cl
   104b3: 8b 3c 24                     	mov	edi, dword ptr [esp]
   104b6: 09 7c b5 00                  	or	dword ptr [ebp + 4*esi], edi
   104ba: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   104be: 01 cf                        	add	edi, ecx
   104c0: 83 ff 21                     	cmp	edi, 0x21
   104c3: 72 08                        	jb	0x104cd <gz_block+0x2d4>
   104c5: f6 d9                        	neg	cl
   104c7: d3 e8                        	shr	eax, cl
   104c9: 89 44 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], eax
   104cd: 03 54 24 04                  	add	edx, dword ptr [esp + 0x4]
   104d1: 03 5c 24 08                  	add	ebx, dword ptr [esp + 0x8]
   104d5: e9 3d fe ff ff               	jmp	0x10317 <gz_block+0x11e>
   104da: 89 e8                        	mov	eax, ebp
   104dc: b9 00 01 00 00               	mov	ecx, 0x100
   104e1: e8 37 fc ff ff               	call	0x1011d <.reg.gz_symbol>
   104e6: 83 c4 0c                     	add	esp, 0xc
   104e9: 5e                           	pop	esi
   104ea: 5f                           	pop	edi
   104eb: 5b                           	pop	ebx
   104ec: 5d                           	pop	ebp
   104ed: c3                           	ret

000104ee <gz_encode>:
   104ee: 55                           	push	ebp
   104ef: 53                           	push	ebx
   104f0: 57                           	push	edi
   104f1: 56                           	push	esi
   104f2: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   104f6: 81 ff 00 10 00 00            	cmp	edi, 0x1000
   104fc: 76 07                        	jbe	0x10505 <gz_encode+0x17>
   104fe: 31 c0                        	xor	eax, eax
   10500: e9 fe 00 00 00               	jmp	0x10603 <gz_encode+0x115>
   10505: 8b 5c 24 20                  	mov	ebx, dword ptr [esp + 0x20]
   10509: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1050d: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   10511: c7 40 04 00 00 00 00         	mov	dword ptr [eax + 0x4], 0x0
   10518: c7 00 1f 8b 08 00            	mov	dword ptr [eax], 0x88b1f
   1051e: c7 40 08 00 ff 00 00         	mov	dword ptr [eax + 0x8], 0xff00
   10525: 53                           	push	ebx
   10526: 50                           	push	eax
   10527: 57                           	push	edi
   10528: 55                           	push	ebp
   10529: e8 cb fc ff ff               	call	0x101f9 <gz_block>
   1052e: 83 c4 10                     	add	esp, 0x10
   10531: 89 c6                        	mov	esi, eax
   10533: 83 c6 07                     	add	esi, 0x7
   10536: 89 e8                        	mov	eax, ebp
   10538: 89 fa                        	mov	edx, edi
   1053a: 89 d9                        	mov	ecx, ebx
   1053c: e8 bf fa ff ff               	call	0x10000 <.reg.gz_crc>
   10541: 0f b7 d8                     	movzx	ebx, ax
   10544: 89 f5                        	mov	ebp, esi
   10546: c1 ed 05                     	shr	ebp, 0x5
   10549: 89 f1                        	mov	ecx, esi
   1054b: 83 e1 18                     	and	ecx, 0x18
   1054e: 75 0b                        	jne	0x1055b <gz_encode+0x6d>
   10550: 8b 54 24 1c                  	mov	edx, dword ptr [esp + 0x1c]
   10554: c7 04 aa 00 00 00 00         	mov	dword ptr [edx + 4*ebp], 0x0
   1055b: 83 e6 f8                     	and	esi, -0x8
   1055e: 89 da                        	mov	edx, ebx
   10560: d3 e2                        	shl	edx, cl
   10562: 8b 7c 24 1c                  	mov	edi, dword ptr [esp + 0x1c]
   10566: 09 14 af                     	or	dword ptr [edi + 4*ebp], edx
   10569: 83 f9 11                     	cmp	ecx, 0x11
   1056c: 72 0c                        	jb	0x1057a <gz_encode+0x8c>
   1056e: f6 d9                        	neg	cl
   10570: d3 eb                        	shr	ebx, cl
   10572: 8b 4c 24 1c                  	mov	ecx, dword ptr [esp + 0x1c]
   10576: 89 5c a9 04                  	mov	dword ptr [ecx + 4*ebp + 0x4], ebx
   1057a: 8d 4e 10                     	lea	ecx, [esi + 0x10]
   1057d: c1 e8 10                     	shr	eax, 0x10
   10580: 89 ca                        	mov	edx, ecx
   10582: c1 ea 05                     	shr	edx, 0x5
   10585: 83 e1 1f                     	and	ecx, 0x1f
   10588: 8b 6c 24 1c                  	mov	ebp, dword ptr [esp + 0x1c]
   1058c: 75 08                        	jne	0x10596 <gz_encode+0xa8>
   1058e: c7 44 95 00 00 00 00 00      	mov	dword ptr [ebp + 4*edx], 0x0
   10596: 89 c3                        	mov	ebx, eax
   10598: d3 e3                        	shl	ebx, cl
   1059a: 09 5c 95 00                  	or	dword ptr [ebp + 4*edx], ebx
   1059e: 83 f9 11                     	cmp	ecx, 0x11
   105a1: 8b 7c 24 18                  	mov	edi, dword ptr [esp + 0x18]
   105a5: 72 08                        	jb	0x105af <gz_encode+0xc1>
   105a7: f6 d9                        	neg	cl
   105a9: d3 e8                        	shr	eax, cl
   105ab: 89 44 95 04                  	mov	dword ptr [ebp + 4*edx + 0x4], eax
   105af: 8d 4e 20                     	lea	ecx, [esi + 0x20]
   105b2: 89 c8                        	mov	eax, ecx
   105b4: c1 e8 05                     	shr	eax, 0x5
   105b7: 83 e1 1f                     	and	ecx, 0x1f
   105ba: 75 08                        	jne	0x105c4 <gz_encode+0xd6>
   105bc: c7 44 85 00 00 00 00 00      	mov	dword ptr [ebp + 4*eax], 0x0
   105c4: 89 fa                        	mov	edx, edi
   105c6: d3 e2                        	shl	edx, cl
   105c8: 09 54 85 00                  	or	dword ptr [ebp + 4*eax], edx
   105cc: 83 f9 11                     	cmp	ecx, 0x11
   105cf: 72 08                        	jb	0x105d9 <gz_encode+0xeb>
   105d1: f6 d9                        	neg	cl
   105d3: d3 ef                        	shr	edi, cl
   105d5: 89 7c 85 04                  	mov	dword ptr [ebp + 4*eax + 0x4], edi
   105d9: 8d 4e 30                     	lea	ecx, [esi + 0x30]
   105dc: 89 c8                        	mov	eax, ecx
   105de: c1 e8 05                     	shr	eax, 0x5
   105e1: 83 e1 1f                     	and	ecx, 0x1f
   105e4: 75 08                        	jne	0x105ee <gz_encode+0x100>
   105e6: c7 44 85 00 00 00 00 00      	mov	dword ptr [ebp + 4*eax], 0x0
   105ee: 83 f9 11                     	cmp	ecx, 0x11
   105f1: 72 08                        	jb	0x105fb <gz_encode+0x10d>
   105f3: c7 44 85 04 00 00 00 00      	mov	dword ptr [ebp + 4*eax + 0x4], 0x0
   105fb: 83 c6 40                     	add	esi, 0x40
   105fe: c1 ee 03                     	shr	esi, 0x3
   10601: 89 f0                        	mov	eax, esi
   10603: 5e                           	pop	esi
   10604: 5f                           	pop	edi
   10605: 5b                           	pop	ebx
   10606: 5d                           	pop	ebp
   10607: c3                           	ret

00010608 <gz_unpack>:
   10608: 55                           	push	ebp
   10609: 53                           	push	ebx
   1060a: 57                           	push	edi
   1060b: 56                           	push	esi
   1060c: 83 ec 0c                     	sub	esp, 0xc
   1060f: 83 7c 24 24 54               	cmp	dword ptr [esp + 0x24], 0x54
   10614: 0f 82 4a 02 00 00            	jb	0x10864 <gz_unpack+0x25c>
   1061a: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1061e: 31 db                        	xor	ebx, ebx
   10620: bd 53 00 00 00               	mov	ebp, 0x53
   10625: be ff 01 00 00               	mov	esi, 0x1ff
   1062a: 89 ea                        	mov	edx, ebp
   1062c: 89 e8                        	mov	eax, ebp
   1062e: c1 e8 03                     	shr	eax, 0x3
   10631: 0f b7 04 07                  	movzx	eax, word ptr [edi + eax]
   10635: 89 d1                        	mov	ecx, edx
   10637: 80 e1 07                     	and	cl, 0x7
   1063a: d3 e8                        	shr	eax, cl
   1063c: 21 f0                        	and	eax, esi
   1063e: 0f b7 84 00 c0 1a 01 00      	movzx	eax, word ptr [eax + eax + 0x11ac0]
   10646: 89 c5                        	mov	ebp, eax
   10648: c1 ed 0c                     	shr	ebp, 0xc
   1064b: 01 d5                        	add	ebp, edx
   1064d: 21 f0                        	and	eax, esi
   1064f: 3d 00 01 00 00               	cmp	eax, 0x100
   10654: 73 29                        	jae	0x1067f <gz_unpack+0x77>
   10656: 39 5c 24 2c                  	cmp	dword ptr [esp + 0x2c], ebx
   1065a: 0f 86 04 02 00 00            	jbe	0x10864 <gz_unpack+0x25c>
   10660: 89 d9                        	mov	ecx, ebx
   10662: 81 e1 ff ff ff 1f            	and	ecx, 0x1fffffff
   10668: 03 4c 24 28                  	add	ecx, dword ptr [esp + 0x28]
   1066c: f6 c3 03                     	test	bl, 0x3
   1066f: 75 06                        	jne	0x10677 <gz_unpack+0x6f>
   10671: c7 01 00 00 00 00            	mov	dword ptr [ecx], 0x0
   10677: 88 01                        	mov	byte ptr [ecx], al
   10679: 43                           	inc	ebx
   1067a: e9 db 01 00 00               	jmp	0x1085a <gz_unpack+0x252>
   1067f: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10684: 0f 87 da 01 00 00            	ja	0x10864 <gz_unpack+0x25c>
   1068a: 3d 00 01 00 00               	cmp	eax, 0x100
   1068f: 0f 84 d9 01 00 00            	je	0x1086e <gz_unpack+0x266>
   10695: 3d 1d 01 00 00               	cmp	eax, 0x11d
   1069a: ba 02 01 00 00               	mov	edx, 0x102
   1069f: 74 76                        	je	0x10717 <gz_unpack+0x10f>
   106a1: 3d 09 01 00 00               	cmp	eax, 0x109
   106a6: 73 08                        	jae	0x106b0 <gz_unpack+0xa8>
   106a8: 8d 90 02 ff ff ff            	lea	edx, [eax - 0xfe]
   106ae: eb 67                        	jmp	0x10717 <gz_unpack+0x10f>
   106b0: 8d b0 ff fe ff ff            	lea	esi, [eax - 0x101]
   106b6: 89 f1                        	mov	ecx, esi
   106b8: c1 e9 02                     	shr	ecx, 0x2
   106bb: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   106bf: 49                           	dec	ecx
   106c0: 83 e6 03                     	and	esi, 0x3
   106c3: 83 ce 04                     	or	esi, 0x4
   106c6: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   106ca: d3 e6                        	shl	esi, cl
   106cc: 89 fa                        	mov	edx, edi
   106ce: 89 ef                        	mov	edi, ebp
   106d0: c1 ef 05                     	shr	edi, 0x5
   106d3: 89 e9                        	mov	ecx, ebp
   106d5: 83 e1 1f                     	and	ecx, 0x1f
   106d8: 8b 14 ba                     	mov	edx, dword ptr [edx + 4*edi]
   106db: d3 ea                        	shr	edx, cl
   106dd: 89 14 24                     	mov	dword ptr [esp], edx
   106e0: 8b 54 24 08                  	mov	edx, dword ptr [esp + 0x8]
   106e4: 8d 54 11 ff                  	lea	edx, [ecx + edx - 0x1]
   106e8: 83 fa 21                     	cmp	edx, 0x21
   106eb: 72 13                        	jb	0x10700 <gz_unpack+0xf8>
   106ed: 8b 54 24 20                  	mov	edx, dword ptr [esp + 0x20]
   106f1: 8b 54 ba 04                  	mov	edx, dword ptr [edx + 4*edi + 0x4]
   106f5: f6 d9                        	neg	cl
   106f7: d3 e2                        	shl	edx, cl
   106f9: 8b 3c 24                     	mov	edi, dword ptr [esp]
   106fc: 09 d7                        	or	edi, edx
   106fe: eb 03                        	jmp	0x10703 <gz_unpack+0xfb>
   10700: 8b 3c 24                     	mov	edi, dword ptr [esp]
   10703: 31 d2                        	xor	edx, edx
   10705: 42                           	inc	edx
   10706: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   1070a: d3 e2                        	shl	edx, cl
   1070c: 4a                           	dec	edx
   1070d: 21 fa                        	and	edx, edi
   1070f: 8d 54 16 03                  	lea	edx, [esi + edx + 0x3]
   10713: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10717: 8d 88 f7 fe ff ff            	lea	ecx, [eax - 0x109]
   1071d: 83 f9 14                     	cmp	ecx, 0x14
   10720: 73 0c                        	jae	0x1072e <gz_unpack+0x126>
   10722: 05 ff fe ff ff               	add	eax, 0xfffffeff
   10727: c1 e8 02                     	shr	eax, 0x2
   1072a: 8d 6c 28 ff                  	lea	ebp, [eax + ebp - 0x1]
   1072e: 89 ee                        	mov	esi, ebp
   10730: c1 ee 05                     	shr	esi, 0x5
   10733: 89 e9                        	mov	ecx, ebp
   10735: 83 e1 1f                     	and	ecx, 0x1f
   10738: 8b 04 b7                     	mov	eax, dword ptr [edi + 4*esi]
   1073b: d3 e8                        	shr	eax, cl
   1073d: 83 f9 1c                     	cmp	ecx, 0x1c
   10740: 72 0a                        	jb	0x1074c <gz_unpack+0x144>
   10742: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10746: f6 d9                        	neg	cl
   10748: d3 e6                        	shl	esi, cl
   1074a: 09 f0                        	or	eax, esi
   1074c: 83 e0 1f                     	and	eax, 0x1f
   1074f: 0f b6 80 a0 19 01 00         	movzx	eax, byte ptr [eax + 0x119a0]
   10756: c1 e8 03                     	shr	eax, 0x3
   10759: 83 f8 1d                     	cmp	eax, 0x1d
   1075c: 0f 87 02 01 00 00            	ja	0x10864 <gz_unpack+0x25c>
   10762: 83 c5 05                     	add	ebp, 0x5
   10765: 83 f8 04                     	cmp	eax, 0x4
   10768: 72 4b                        	jb	0x107b5 <gz_unpack+0x1ad>
   1076a: 89 c1                        	mov	ecx, eax
   1076c: d1 e9                        	shr	ecx
   1076e: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   10772: 49                           	dec	ecx
   10773: 83 e0 01                     	and	eax, 0x1
   10776: 83 c8 02                     	or	eax, 0x2
   10779: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   1077d: d3 e0                        	shl	eax, cl
   1077f: 89 ee                        	mov	esi, ebp
   10781: c1 ee 05                     	shr	esi, 0x5
   10784: 89 e9                        	mov	ecx, ebp
   10786: 83 e1 1f                     	and	ecx, 0x1f
   10789: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   1078d: 8b 3c b7                     	mov	edi, dword ptr [edi + 4*esi]
   10790: d3 ef                        	shr	edi, cl
   10792: 89 3c 24                     	mov	dword ptr [esp], edi
   10795: 8b 7c 24 08                  	mov	edi, dword ptr [esp + 0x8]
   10799: 8d 7c 39 ff                  	lea	edi, [ecx + edi - 0x1]
   1079d: 83 ff 21                     	cmp	edi, 0x21
   107a0: 72 16                        	jb	0x107b8 <gz_unpack+0x1b0>
   107a2: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   107a6: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   107aa: f6 d9                        	neg	cl
   107ac: d3 e6                        	shl	esi, cl
   107ae: 8b 3c 24                     	mov	edi, dword ptr [esp]
   107b1: 09 f7                        	or	edi, esi
   107b3: eb 06                        	jmp	0x107bb <gz_unpack+0x1b3>
   107b5: 40                           	inc	eax
   107b6: eb 15                        	jmp	0x107cd <gz_unpack+0x1c5>
   107b8: 8b 3c 24                     	mov	edi, dword ptr [esp]
   107bb: 31 f6                        	xor	esi, esi
   107bd: 46                           	inc	esi
   107be: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   107c2: d3 e6                        	shl	esi, cl
   107c4: 4e                           	dec	esi
   107c5: 21 fe                        	and	esi, edi
   107c7: 8d 44 30 01                  	lea	eax, [eax + esi + 0x1]
   107cb: 01 cd                        	add	ebp, ecx
   107cd: 39 d8                        	cmp	eax, ebx
   107cf: 0f 87 8f 00 00 00            	ja	0x10864 <gz_unpack+0x25c>
   107d5: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   107d9: 29 d9                        	sub	ecx, ebx
   107db: 39 ca                        	cmp	edx, ecx
   107dd: 0f 87 81 00 00 00            	ja	0x10864 <gz_unpack+0x25c>
   107e3: 85 d2                        	test	edx, edx
   107e5: 74 6a                        	je	0x10851 <gz_unpack+0x249>
   107e7: 89 d9                        	mov	ecx, ebx
   107e9: 09 d1                        	or	ecx, edx
   107eb: 81 f9 ff ff ff 0f            	cmp	ecx, 0xfffffff
   107f1: 77 33                        	ja	0x10826 <gz_unpack+0x21e>
   107f3: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   107f6: 39 d9                        	cmp	ecx, ebx
   107f8: 73 2c                        	jae	0x10826 <gz_unpack+0x21e>
   107fa: 85 d2                        	test	edx, edx
   107fc: 74 28                        	je	0x10826 <gz_unpack+0x21e>
   107fe: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   10802: 8d 3c 19                     	lea	edi, [ecx + ebx]
   10805: 89 fe                        	mov	esi, edi
   10807: 29 c6                        	sub	esi, eax
   10809: 01 d3                        	add	ebx, edx
   1080b: 89 d8                        	mov	eax, ebx
   1080d: f7 d8                        	neg	eax
   1080f: 83 e0 03                     	and	eax, 0x3
   10812: 89 44 24 04                  	mov	dword ptr [esp + 0x4], eax
   10816: 31 c0                        	xor	eax, eax
   10818: 89 d1                        	mov	ecx, edx
   1081a: 8b 54 24 04                  	mov	edx, dword ptr [esp + 0x4]
   1081e: f3 a4                        	rep		movsb	byte ptr es:[edi], byte ptr [esi]
   10820: 89 d1                        	mov	ecx, edx
   10822: f3 aa                        	rep		stosb	byte ptr es:[edi], al
   10824: eb 2b                        	jmp	0x10851 <gz_unpack+0x249>
   10826: f7 d8                        	neg	eax
   10828: 4a                           	dec	edx
   10829: 8d 0c 18                     	lea	ecx, [eax + ebx]
   1082c: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   10830: 0f b6 0c 0f                  	movzx	ecx, byte ptr [edi + ecx]
   10834: 89 de                        	mov	esi, ebx
   10836: 81 e6 ff ff ff 1f            	and	esi, 0x1fffffff
   1083c: 01 fe                        	add	esi, edi
   1083e: f6 c3 03                     	test	bl, 0x3
   10841: 75 06                        	jne	0x10849 <gz_unpack+0x241>
   10843: c7 06 00 00 00 00            	mov	dword ptr [esi], 0x0
   10849: 88 0e                        	mov	byte ptr [esi], cl
   1084b: 43                           	inc	ebx
   1084c: 83 c2 ff                     	add	edx, -0x1
   1084f: 72 d8                        	jb	0x10829 <gz_unpack+0x221>
   10851: 8b 7c 24 20                  	mov	edi, dword ptr [esp + 0x20]
   10855: be ff 01 00 00               	mov	esi, 0x1ff
   1085a: 3b 6c 24 24                  	cmp	ebp, dword ptr [esp + 0x24]
   1085e: 0f 82 c6 fd ff ff            	jb	0x1062a <gz_unpack+0x22>
   10864: 31 c0                        	xor	eax, eax
   10866: 83 c4 0c                     	add	esp, 0xc
   10869: 5e                           	pop	esi
   1086a: 5f                           	pop	edi
   1086b: 5b                           	pop	ebx
   1086c: 5d                           	pop	ebp
   1086d: c3                           	ret
   1086e: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10872: 31 d9                        	xor	ecx, ebx
   10874: 83 c5 07                     	add	ebp, 0x7
   10877: 33 6c 24 24                  	xor	ebp, dword ptr [esp + 0x24]
   1087b: c1 ed 03                     	shr	ebp, 0x3
   1087e: 31 c0                        	xor	eax, eax
   10880: 09 cd                        	or	ebp, ecx
   10882: 0f 94 c0                     	sete	al
   10885: eb df                        	jmp	0x10866 <gz_unpack+0x25e>

00010887 <gz_decode>:
   10887: 55                           	push	ebp
   10888: 53                           	push	ebx
   10889: 57                           	push	edi
   1088a: 56                           	push	esi
   1088b: 8b 44 24 18                  	mov	eax, dword ptr [esp + 0x18]
   1088f: 8d 48 ec                     	lea	ecx, [eax - 0x14]
   10892: 81 f9 ec 1f 00 00            	cmp	ecx, 0x1fec
   10898: 0f 87 87 00 00 00            	ja	0x10925 <gz_decode+0x9e>
   1089e: 8b 6c 24 14                  	mov	ebp, dword ptr [esp + 0x14]
   108a2: 81 7d 00 1f 8b 08 00         	cmp	dword ptr [ebp], 0x88b1f
   108a9: 75 7a                        	jne	0x10925 <gz_decode+0x9e>
   108ab: 0f b7 4d 0a                  	movzx	ecx, word ptr [ebp + 0xa]
   108af: 83 e1 07                     	and	ecx, 0x7
   108b2: 83 f9 03                     	cmp	ecx, 0x3
   108b5: 75 6e                        	jne	0x10925 <gz_decode+0x9e>
   108b7: 8d 1c c5 c0 ff ff ff         	lea	ebx, [8*eax - 0x40]
   108be: 8d 0c c5 e0 ff ff ff         	lea	ecx, [8*eax - 0x20]
   108c5: 89 ca                        	mov	edx, ecx
   108c7: c1 ea 05                     	shr	edx, 0x5
   108ca: 83 e1 18                     	and	ecx, 0x18
   108cd: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108d1: d3 e8                        	shr	eax, cl
   108d3: 83 f9 11                     	cmp	ecx, 0x11
   108d6: 72 0a                        	jb	0x108e2 <gz_decode+0x5b>
   108d8: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108dc: f6 d9                        	neg	cl
   108de: d3 e2                        	shl	edx, cl
   108e0: 09 d0                        	or	eax, edx
   108e2: 0f b7 f0                     	movzx	esi, ax
   108e5: 8d 4b 30                     	lea	ecx, [ebx + 0x30]
   108e8: 89 ca                        	mov	edx, ecx
   108ea: c1 ea 05                     	shr	edx, 0x5
   108ed: 83 e1 1f                     	and	ecx, 0x1f
   108f0: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108f4: d3 e8                        	shr	eax, cl
   108f6: 83 f9 11                     	cmp	ecx, 0x11
   108f9: 72 0a                        	jb	0x10905 <gz_decode+0x7e>
   108fb: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108ff: f6 d9                        	neg	cl
   10901: d3 e2                        	shl	edx, cl
   10903: 09 d0                        	or	eax, edx
   10905: 81 fe 00 10 00 00            	cmp	esi, 0x1000
   1090b: 77 18                        	ja	0x10925 <gz_decode+0x9e>
   1090d: 66 85 c0                     	test	ax, ax
   10910: 75 13                        	jne	0x10925 <gz_decode+0x9e>
   10912: 56                           	push	esi
   10913: ff 74 24 20                  	push	dword ptr [esp + 0x20]
   10917: 53                           	push	ebx
   10918: 55                           	push	ebp
   10919: e8 ea fc ff ff               	call	0x10608 <gz_unpack>
   1091e: 83 c4 10                     	add	esp, 0x10
   10921: 85 c0                        	test	eax, eax
   10923: 75 07                        	jne	0x1092c <gz_decode+0xa5>
   10925: 31 c0                        	xor	eax, eax
   10927: 5e                           	pop	esi
   10928: 5f                           	pop	edi
   10929: 5b                           	pop	ebx
   1092a: 5d                           	pop	ebp
   1092b: c3                           	ret
   1092c: 89 da                        	mov	edx, ebx
   1092e: c1 ea 05                     	shr	edx, 0x5
   10931: 89 d9                        	mov	ecx, ebx
   10933: 83 e1 1f                     	and	ecx, 0x1f
   10936: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1093a: d3 e8                        	shr	eax, cl
   1093c: 83 f9 11                     	cmp	ecx, 0x11
   1093f: 72 0a                        	jb	0x1094b <gz_decode+0xc4>
   10941: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10945: f6 d9                        	neg	cl
   10947: d3 e2                        	shl	edx, cl
   10949: 09 d0                        	or	eax, edx
   1094b: 0f b7 f8                     	movzx	edi, ax
   1094e: 83 c3 10                     	add	ebx, 0x10
   10951: 89 da                        	mov	edx, ebx
   10953: c1 ea 05                     	shr	edx, 0x5
   10956: 83 e3 1f                     	and	ebx, 0x1f
   10959: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1095d: 89 d9                        	mov	ecx, ebx
   1095f: d3 e8                        	shr	eax, cl
   10961: 83 fb 11                     	cmp	ebx, 0x11
   10964: 72 0c                        	jb	0x10972 <gz_decode+0xeb>
   10966: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   1096a: f6 db                        	neg	bl
   1096c: 89 d9                        	mov	ecx, ebx
   1096e: d3 e2                        	shl	edx, cl
   10970: 09 d0                        	or	eax, edx
   10972: c1 e0 10                     	shl	eax, 0x10
   10975: 09 c7                        	or	edi, eax
   10977: 8b 44 24 1c                  	mov	eax, dword ptr [esp + 0x1c]
   1097b: 89 f2                        	mov	edx, esi
   1097d: 8b 4c 24 20                  	mov	ecx, dword ptr [esp + 0x20]
   10981: e8 7a f6 ff ff               	call	0x10000 <.reg.gz_crc>
   10986: 31 c9                        	xor	ecx, ecx
   10988: 39 f8                        	cmp	eax, edi
   1098a: 0f 94 c1                     	sete	cl
   1098d: 89 c8                        	mov	eax, ecx
   1098f: eb 96                        	jmp	0x10927 <gz_decode+0xa0>
