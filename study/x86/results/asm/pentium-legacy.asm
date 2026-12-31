
build/x86/pentium-legacy:	file format elf32-i386

Disassembly of section .text:

00010000 <gz_symbol>:
   10000: 53                           	push	ebx
   10001: 57                           	push	edi
   10002: 56                           	push	esi
   10003: 8b 4c 24 18                  	mov	ecx, dword ptr [esp + 0x18]
   10007: 8b 44 24 14                  	mov	eax, dword ptr [esp + 0x14]
   1000b: 8b 54 24 10                  	mov	edx, dword ptr [esp + 0x10]
   1000f: 81 f9 90 00 00 00            	cmp	ecx, 0x90
   10015: 73 3e                        	jae	0x10055 <gz_symbol+0x55>
   10017: 83 c1 30                     	add	ecx, 0x30
   1001a: 0f b6 c9                     	movzx	ecx, cl
   1001d: 0f b6 b1 50 1a 01 00         	movzx	esi, byte ptr [ecx + 0x11a50]
   10024: 89 c7                        	mov	edi, eax
   10026: c1 ef 05                     	shr	edi, 0x5
   10029: 89 c1                        	mov	ecx, eax
   1002b: 83 e1 1f                     	and	ecx, 0x1f
   1002e: 75 07                        	jne	0x10037 <gz_symbol+0x37>
   10030: c7 04 ba 00 00 00 00         	mov	dword ptr [edx + 4*edi], 0x0
   10037: 89 f3                        	mov	ebx, esi
   10039: d3 e3                        	shl	ebx, cl
   1003b: 09 1c ba                     	or	dword ptr [edx + 4*edi], ebx
   1003e: 8d 59 08                     	lea	ebx, [ecx + 0x8]
   10041: 83 fb 21                     	cmp	ebx, 0x21
   10044: 72 08                        	jb	0x1004e <gz_symbol+0x4e>
   10046: f6 d9                        	neg	cl
   10048: d3 ee                        	shr	esi, cl
   1004a: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   1004e: 83 c0 08                     	add	eax, 0x8
   10051: 5e                           	pop	esi
   10052: 5f                           	pop	edi
   10053: 5b                           	pop	ebx
   10054: c3                           	ret
   10055: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   1005b: 73 4d                        	jae	0x100aa <gz_symbol+0xaa>
   1005d: 81 c1 00 01 00 00            	add	ecx, 0x100
   10063: 0f b6 f1                     	movzx	esi, cl
   10066: 0f b6 9e 50 1a 01 00         	movzx	ebx, byte ptr [esi + 0x11a50]
   1006d: 0f b6 f3                     	movzx	esi, bl
   10070: c1 e9 08                     	shr	ecx, 0x8
   10073: 83 e1 01                     	and	ecx, 0x1
   10076: 8d 34 71                     	lea	esi, [ecx + 2*esi]
   10079: 89 c7                        	mov	edi, eax
   1007b: c1 ef 05                     	shr	edi, 0x5
   1007e: 89 c1                        	mov	ecx, eax
   10080: 83 e1 1f                     	and	ecx, 0x1f
   10083: 75 07                        	jne	0x1008c <gz_symbol+0x8c>
   10085: c7 04 ba 00 00 00 00         	mov	dword ptr [edx + 4*edi], 0x0
   1008c: 89 f3                        	mov	ebx, esi
   1008e: d3 e3                        	shl	ebx, cl
   10090: 09 1c ba                     	or	dword ptr [edx + 4*edi], ebx
   10093: 8d 59 09                     	lea	ebx, [ecx + 0x9]
   10096: 83 fb 21                     	cmp	ebx, 0x21
   10099: 72 08                        	jb	0x100a3 <gz_symbol+0xa3>
   1009b: f6 d9                        	neg	cl
   1009d: d3 ee                        	shr	esi, cl
   1009f: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   100a3: 83 c0 09                     	add	eax, 0x9
   100a6: 5e                           	pop	esi
   100a7: 5f                           	pop	edi
   100a8: 5b                           	pop	ebx
   100a9: c3                           	ret
   100aa: 81 f9 18 01 00 00            	cmp	ecx, 0x118
   100b0: 73 46                        	jae	0x100f8 <gz_symbol+0xf8>
   100b2: 81 c1 00 ff ff ff            	add	ecx, 0xffffff00
   100b8: 0f b6 c9                     	movzx	ecx, cl
   100bb: 0f b6 b1 50 1a 01 00         	movzx	esi, byte ptr [ecx + 0x11a50]
   100c2: d1 ee                        	shr	esi
   100c4: 83 e6 7f                     	and	esi, 0x7f
   100c7: 89 c7                        	mov	edi, eax
   100c9: c1 ef 05                     	shr	edi, 0x5
   100cc: 89 c1                        	mov	ecx, eax
   100ce: 83 e1 1f                     	and	ecx, 0x1f
   100d1: 75 07                        	jne	0x100da <gz_symbol+0xda>
   100d3: c7 04 ba 00 00 00 00         	mov	dword ptr [edx + 4*edi], 0x0
   100da: 89 f3                        	mov	ebx, esi
   100dc: d3 e3                        	shl	ebx, cl
   100de: 09 1c ba                     	or	dword ptr [edx + 4*edi], ebx
   100e1: 8d 59 07                     	lea	ebx, [ecx + 0x7]
   100e4: 83 fb 21                     	cmp	ebx, 0x21
   100e7: 72 08                        	jb	0x100f1 <gz_symbol+0xf1>
   100e9: f6 d9                        	neg	cl
   100eb: d3 ee                        	shr	esi, cl
   100ed: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   100f1: 83 c0 07                     	add	eax, 0x7
   100f4: 5e                           	pop	esi
   100f5: 5f                           	pop	edi
   100f6: 5b                           	pop	ebx
   100f7: c3                           	ret
   100f8: 83 c1 a8                     	add	ecx, -0x58
   100fb: e9 1a ff ff ff               	jmp	0x1001a <gz_symbol+0x1a>

00010100 <gz_encode>:
   10100: 55                           	push	ebp
   10101: 53                           	push	ebx
   10102: 57                           	push	edi
   10103: 56                           	push	esi
   10104: 83 ec 10                     	sub	esp, 0x10
   10107: 81 7c 24 28 00 10 00 00      	cmp	dword ptr [esp + 0x28], 0x1000
   1010f: 76 07                        	jbe	0x10118 <gz_encode+0x18>
   10111: 31 c0                        	xor	eax, eax
   10113: e9 2e 05 00 00               	jmp	0x10646 <gz_encode+0x546>
   10118: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   1011c: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   10120: 8d 41 08                     	lea	eax, [ecx + 0x8]
   10123: c7 41 04 00 00 00 00         	mov	dword ptr [ecx + 0x4], 0x0
   1012a: 89 cd                        	mov	ebp, ecx
   1012c: c7 01 1f 8b 08 00            	mov	dword ptr [ecx], 0x88b1f
   10132: c7 00 00 ff 00 00            	mov	dword ptr [eax], 0xff00
   10138: 31 c9                        	xor	ecx, ecx
   1013a: 31 d2                        	xor	edx, edx
   1013c: 90                           	nop
   1013d: 90                           	nop
   1013e: 90                           	nop
   1013f: 90                           	nop
   10140: c7 44 8f 04 00 00 00 00      	mov	dword ptr [edi + 4*ecx + 0x4], 0x0
   10148: c7 04 8f 00 00 00 00         	mov	dword ptr [edi + 4*ecx], 0x0
   1014f: c7 44 8f 0c 00 00 00 00      	mov	dword ptr [edi + 4*ecx + 0xc], 0x0
   10157: c7 44 8f 08 00 00 00 00      	mov	dword ptr [edi + 4*ecx + 0x8], 0x0
   1015f: 83 c1 04                     	add	ecx, 0x4
   10162: 83 d2 00                     	adc	edx, 0x0
   10165: 81 f9 fd 03 00 00            	cmp	ecx, 0x3fd
   1016b: 89 d6                        	mov	esi, edx
   1016d: 83 de 00                     	sbb	esi, 0x0
   10170: 7c ce                        	jl	0x10140 <gz_encode+0x40>
   10172: 31 f6                        	xor	esi, esi
   10174: bf ff 03 00 00               	mov	edi, 0x3ff
   10179: 39 cf                        	cmp	edi, ecx
   1017b: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   1017f: 19 d6                        	sbb	esi, edx
   10181: 7c 27                        	jl	0x101aa <gz_encode+0xaa>
   10183: 90                           	nop
   10184: 90                           	nop
   10185: 90                           	nop
   10186: 90                           	nop
   10187: 90                           	nop
   10188: 90                           	nop
   10189: 90                           	nop
   1018a: 90                           	nop
   1018b: 90                           	nop
   1018c: 90                           	nop
   1018d: 90                           	nop
   1018e: 90                           	nop
   1018f: 90                           	nop
   10190: c7 04 8f 00 00 00 00         	mov	dword ptr [edi + 4*ecx], 0x0
   10197: 83 c1 01                     	add	ecx, 0x1
   1019a: 83 d2 00                     	adc	edx, 0x0
   1019d: 81 f9 00 04 00 00            	cmp	ecx, 0x400
   101a3: 89 d6                        	mov	esi, edx
   101a5: 83 de 00                     	sbb	esi, 0x0
   101a8: 7c e6                        	jl	0x10190 <gz_encode+0x90>
   101aa: 80 48 02 03                  	or	byte ptr [eax + 0x2], 0x3
   101ae: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   101b2: bb 53 00 00 00               	mov	ebx, 0x53
   101b7: 89 ee                        	mov	esi, ebp
   101b9: 85 c0                        	test	eax, eax
   101bb: 0f 84 1d 03 00 00            	je	0x104de <gz_encode+0x3de>
   101c1: 31 ed                        	xor	ebp, ebp
   101c3: eb 2d                        	jmp	0x101f2 <gz_encode+0xf2>
   101c5: 90                           	nop
   101c6: 90                           	nop
   101c7: 90                           	nop
   101c8: 90                           	nop
   101c9: 90                           	nop
   101ca: 90                           	nop
   101cb: 90                           	nop
   101cc: 90                           	nop
   101cd: 90                           	nop
   101ce: 90                           	nop
   101cf: 90                           	nop
   101d0: 8b 44 24 24                  	mov	eax, dword ptr [esp + 0x24]
   101d4: 0f b6 0c 28                  	movzx	ecx, byte ptr [eax + ebp]
   101d8: 51                           	push	ecx
   101d9: 53                           	push	ebx
   101da: 56                           	push	esi
   101db: e8 20 fe ff ff               	call	0x10000 <gz_symbol>
   101e0: 83 c4 0c                     	add	esp, 0xc
   101e3: 89 c3                        	mov	ebx, eax
   101e5: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   101e9: 45                           	inc	ebp
   101ea: 39 c5                        	cmp	ebp, eax
   101ec: 0f 83 ec 02 00 00            	jae	0x104de <gz_encode+0x3de>
   101f2: 8d 4d 02                     	lea	ecx, [ebp + 0x2]
   101f5: 39 c1                        	cmp	ecx, eax
   101f7: 73 d7                        	jae	0x101d0 <gz_encode+0xd0>
   101f9: 8b 54 24 24                  	mov	edx, dword ptr [esp + 0x24]
   101fd: 89 6c 24 04                  	mov	dword ptr [esp + 0x4], ebp
   10201: 89 d5                        	mov	ebp, edx
   10203: 8b 54 24 04                  	mov	edx, dword ptr [esp + 0x4]
   10207: 0f b6 54 15 00               	movzx	edx, byte ptr [ebp + edx]
   1020c: 8d 3c 92                     	lea	edi, [edx + 4*edx]
   1020f: c1 e2 08                     	shl	edx, 0x8
   10212: 29 fa                        	sub	edx, edi
   10214: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   10218: 0f b6 7c 3d 01               	movzx	edi, byte ptr [ebp + edi + 0x1]
   1021d: 0f b6 4c 0d 00               	movzx	ecx, byte ptr [ebp + ecx]
   10222: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   10226: 01 ca                        	add	edx, ecx
   10228: 89 1c 24                     	mov	dword ptr [esp], ebx
   1022b: 89 fb                        	mov	ebx, edi
   1022d: c1 e3 05                     	shl	ebx, 0x5
   10230: 29 fb                        	sub	ebx, edi
   10232: 8d 4d 01                     	lea	ecx, [ebp + 0x1]
   10235: 01 d3                        	add	ebx, edx
   10237: 81 e3 ff 03 00 00            	and	ebx, 0x3ff
   1023d: 8b 54 24 30                  	mov	edx, dword ptr [esp + 0x30]
   10241: 8b 3c 9a                     	mov	edi, dword ptr [edx + 4*ebx]
   10244: 89 0c 9a                     	mov	dword ptr [edx + 4*ebx], ecx
   10247: 8b 1c 24                     	mov	ebx, dword ptr [esp]
   1024a: 89 7c 24 08                  	mov	dword ptr [esp + 0x8], edi
   1024e: 85 ff                        	test	edi, edi
   10250: 0f 84 7a ff ff ff            	je	0x101d0 <gz_encode+0xd0>
   10256: 8b 54 24 08                  	mov	edx, dword ptr [esp + 0x8]
   1025a: 4a                           	dec	edx
   1025b: 31 db                        	xor	ebx, ebx
   1025d: 90                           	nop
   1025e: 90                           	nop
   1025f: 90                           	nop
   10260: 89 df                        	mov	edi, ebx
   10262: 8b 74 24 04                  	mov	esi, dword ptr [esp + 0x4]
   10266: 01 f3                        	add	ebx, esi
   10268: 8b 74 24 24                  	mov	esi, dword ptr [esp + 0x24]
   1026c: 0f b6 1c 1e                  	movzx	ebx, byte ptr [esi + ebx]
   10270: 8d 2c 3a                     	lea	ebp, [edx + edi]
   10273: 3a 1c 2e                     	cmp	bl, byte ptr [esi + ebp]
   10276: 75 13                        	jne	0x1028b <gz_encode+0x18b>
   10278: 8d 5f 01                     	lea	ebx, [edi + 0x1]
   1027b: 81 fb 01 01 00 00            	cmp	ebx, 0x101
   10281: 77 07                        	ja	0x1028a <gz_encode+0x18a>
   10283: 8d 2c 39                     	lea	ebp, [ecx + edi]
   10286: 39 c5                        	cmp	ebp, eax
   10288: 72 d6                        	jb	0x10260 <gz_encode+0x160>
   1028a: 47                           	inc	edi
   1028b: 83 ff 02                     	cmp	edi, 0x2
   1028e: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   10292: 8b 1c 24                     	mov	ebx, dword ptr [esp]
   10295: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   10299: 0f 86 31 ff ff ff            	jbe	0x101d0 <gz_encode+0xd0>
   1029f: 81 ff 02 01 00 00            	cmp	edi, 0x102
   102a5: 75 3d                        	jne	0x102e4 <gz_encode+0x1e4>
   102a7: 89 da                        	mov	edx, ebx
   102a9: c1 ea 05                     	shr	edx, 0x5
   102ac: 89 d9                        	mov	ecx, ebx
   102ae: 83 e1 1f                     	and	ecx, 0x1f
   102b1: 75 07                        	jne	0x102ba <gz_encode+0x1ba>
   102b3: c7 04 96 00 00 00 00         	mov	dword ptr [esi + 4*edx], 0x0
   102ba: bb a3 00 00 00               	mov	ebx, 0xa3
   102bf: d3 e3                        	shl	ebx, cl
   102c1: 09 1c 96                     	or	dword ptr [esi + 4*edx], ebx
   102c4: 8d 59 08                     	lea	ebx, [ecx + 0x8]
   102c7: 83 fb 21                     	cmp	ebx, 0x21
   102ca: 72 0d                        	jb	0x102d9 <gz_encode+0x1d9>
   102cc: f6 d9                        	neg	cl
   102ce: bb a3 00 00 00               	mov	ebx, 0xa3
   102d3: d3 eb                        	shr	ebx, cl
   102d5: 89 5c 96 04                  	mov	dword ptr [esi + 4*edx + 0x4], ebx
   102d9: 8b 04 24                     	mov	eax, dword ptr [esp]
   102dc: 83 c0 08                     	add	eax, 0x8
   102df: e9 bc 00 00 00               	jmp	0x103a0 <gz_encode+0x2a0>
   102e4: 8d 47 fd                     	lea	eax, [edi - 0x3]
   102e7: 83 f8 08                     	cmp	eax, 0x8
   102ea: 73 16                        	jae	0x10302 <gz_encode+0x202>
   102ec: 8d 8f fe 00 00 00            	lea	ecx, [edi + 0xfe]
   102f2: 51                           	push	ecx
   102f3: 53                           	push	ebx
   102f4: 56                           	push	esi
   102f5: e8 06 fd ff ff               	call	0x10000 <gz_symbol>
   102fa: 83 c4 0c                     	add	esp, 0xc
   102fd: e9 9e 00 00 00               	jmp	0x103a0 <gz_encode+0x2a0>
   10302: 89 c1                        	mov	ecx, eax
   10304: d1 e9                        	shr	ecx
   10306: bb 01 00 00 00               	mov	ebx, 0x1
   1030b: 83 f9 08                     	cmp	ecx, 0x8
   1030e: 72 0c                        	jb	0x1031c <gz_encode+0x21c>
   10310: 43                           	inc	ebx
   10311: 89 c2                        	mov	edx, eax
   10313: 89 d9                        	mov	ecx, ebx
   10315: d3 ea                        	shr	edx, cl
   10317: 83 fa 07                     	cmp	edx, 0x7
   1031a: 77 f4                        	ja	0x10310 <gz_encode+0x210>
   1031c: 89 c2                        	mov	edx, eax
   1031e: 89 d9                        	mov	ecx, ebx
   10320: d3 ea                        	shr	edx, cl
   10322: 8d 8c 9a 01 01 00 00         	lea	ecx, [edx + 4*ebx + 0x101]
   10329: 51                           	push	ecx
   1032a: ff 74 24 04                  	push	dword ptr [esp + 0x4]
   1032e: 56                           	push	esi
   1032f: 89 c5                        	mov	ebp, eax
   10331: e8 ca fc ff ff               	call	0x10000 <gz_symbol>
   10336: 83 c4 0c                     	add	esp, 0xc
   10339: ba 01 00 00 00               	mov	edx, 0x1
   1033e: 89 d9                        	mov	ecx, ebx
   10340: d3 e2                        	shl	edx, cl
   10342: 4a                           	dec	edx
   10343: 21 ea                        	and	edx, ebp
   10345: 89 c1                        	mov	ecx, eax
   10347: c1 e9 05                     	shr	ecx, 0x5
   1034a: 89 4c 24 0c                  	mov	dword ptr [esp + 0xc], ecx
   1034e: 89 04 24                     	mov	dword ptr [esp], eax
   10351: 89 c1                        	mov	ecx, eax
   10353: 83 e1 1f                     	and	ecx, 0x1f
   10356: 75 0b                        	jne	0x10363 <gz_encode+0x263>
   10358: 8b 44 24 0c                  	mov	eax, dword ptr [esp + 0xc]
   1035c: c7 04 86 00 00 00 00         	mov	dword ptr [esi + 4*eax], 0x0
   10363: 89 d5                        	mov	ebp, edx
   10365: d3 e5                        	shl	ebp, cl
   10367: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   1036b: 8b 74 24 0c                  	mov	esi, dword ptr [esp + 0xc]
   1036f: 09 2c b0                     	or	dword ptr [eax + 4*esi], ebp
   10372: 8d 2c 19                     	lea	ebp, [ecx + ebx]
   10375: 83 fd 21                     	cmp	ebp, 0x21
   10378: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   1037c: 72 0c                        	jb	0x1038a <gz_encode+0x28a>
   1037e: f6 d9                        	neg	cl
   10380: d3 ea                        	shr	edx, cl
   10382: 8b 44 24 0c                  	mov	eax, dword ptr [esp + 0xc]
   10386: 89 54 86 04                  	mov	dword ptr [esi + 4*eax + 0x4], edx
   1038a: 8b 04 24                     	mov	eax, dword ptr [esp]
   1038d: 01 d8                        	add	eax, ebx
   1038f: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   10393: 90                           	nop
   10394: 90                           	nop
   10395: 90                           	nop
   10396: 90                           	nop
   10397: 90                           	nop
   10398: 90                           	nop
   10399: 90                           	nop
   1039a: 90                           	nop
   1039b: 90                           	nop
   1039c: 90                           	nop
   1039d: 90                           	nop
   1039e: 90                           	nop
   1039f: 90                           	nop
   103a0: 89 ea                        	mov	edx, ebp
   103a2: 2b 54 24 08                  	sub	edx, dword ptr [esp + 0x8]
   103a6: 83 fa 04                     	cmp	edx, 0x4
   103a9: 89 04 24                     	mov	dword ptr [esp], eax
   103ac: 73 53                        	jae	0x10401 <gz_encode+0x301>
   103ae: 0f b6 ca                     	movzx	ecx, dl
   103b1: 0f b6 91 50 1a 01 00         	movzx	edx, byte ptr [ecx + 0x11a50]
   103b8: 89 c1                        	mov	ecx, eax
   103ba: 89 c3                        	mov	ebx, eax
   103bc: c1 eb 05                     	shr	ebx, 0x5
   103bf: 83 e1 1f                     	and	ecx, 0x1f
   103c2: 75 07                        	jne	0x103cb <gz_encode+0x2cb>
   103c4: c7 04 9e 00 00 00 00         	mov	dword ptr [esi + 4*ebx], 0x0
   103cb: c1 ea 03                     	shr	edx, 0x3
   103ce: 83 e2 1f                     	and	edx, 0x1f
   103d1: 89 d0                        	mov	eax, edx
   103d3: d3 e0                        	shl	eax, cl
   103d5: 09 04 9e                     	or	dword ptr [esi + 4*ebx], eax
   103d8: 8d 41 05                     	lea	eax, [ecx + 0x5]
   103db: 83 f8 21                     	cmp	eax, 0x21
   103de: 72 08                        	jb	0x103e8 <gz_encode+0x2e8>
   103e0: f6 d9                        	neg	cl
   103e2: d3 ea                        	shr	edx, cl
   103e4: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   103e8: 8b 1c 24                     	mov	ebx, dword ptr [esp]
   103eb: 83 c3 05                     	add	ebx, 0x5
   103ee: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   103f2: 01 fd                        	add	ebp, edi
   103f4: 39 c5                        	cmp	ebp, eax
   103f6: 0f 82 f6 fd ff ff            	jb	0x101f2 <gz_encode+0xf2>
   103fc: e9 dd 00 00 00               	jmp	0x104de <gz_encode+0x3de>
   10401: 89 d1                        	mov	ecx, edx
   10403: d1 e9                        	shr	ecx
   10405: 83 f9 04                     	cmp	ecx, 0x4
   10408: 89 d0                        	mov	eax, edx
   1040a: ba 01 00 00 00               	mov	edx, 0x1
   1040f: 72 1b                        	jb	0x1042c <gz_encode+0x32c>
   10411: 90                           	nop
   10412: 90                           	nop
   10413: 90                           	nop
   10414: 90                           	nop
   10415: 90                           	nop
   10416: 90                           	nop
   10417: 90                           	nop
   10418: 90                           	nop
   10419: 90                           	nop
   1041a: 90                           	nop
   1041b: 90                           	nop
   1041c: 90                           	nop
   1041d: 90                           	nop
   1041e: 90                           	nop
   1041f: 90                           	nop
   10420: 42                           	inc	edx
   10421: 89 c3                        	mov	ebx, eax
   10423: 89 d1                        	mov	ecx, edx
   10425: d3 eb                        	shr	ebx, cl
   10427: 83 fb 03                     	cmp	ebx, 0x3
   1042a: 77 f4                        	ja	0x10420 <gz_encode+0x320>
   1042c: 89 c3                        	mov	ebx, eax
   1042e: 89 d1                        	mov	ecx, edx
   10430: d3 eb                        	shr	ebx, cl
   10432: 8d 0c 53                     	lea	ecx, [ebx + 2*edx]
   10435: 0f b6 c9                     	movzx	ecx, cl
   10438: 0f b6 a9 50 1a 01 00         	movzx	ebp, byte ptr [ecx + 0x11a50]
   1043f: 8b 0c 24                     	mov	ecx, dword ptr [esp]
   10442: 89 ce                        	mov	esi, ecx
   10444: c1 ee 05                     	shr	esi, 0x5
   10447: 83 e1 1f                     	and	ecx, 0x1f
   1044a: 8b 5c 24 2c                  	mov	ebx, dword ptr [esp + 0x2c]
   1044e: 75 07                        	jne	0x10457 <gz_encode+0x357>
   10450: c7 04 b3 00 00 00 00         	mov	dword ptr [ebx + 4*esi], 0x0
   10457: 89 44 24 08                  	mov	dword ptr [esp + 0x8], eax
   1045b: 89 d8                        	mov	eax, ebx
   1045d: c1 ed 03                     	shr	ebp, 0x3
   10460: 83 e5 1f                     	and	ebp, 0x1f
   10463: 89 eb                        	mov	ebx, ebp
   10465: d3 e3                        	shl	ebx, cl
   10467: 09 1c b0                     	or	dword ptr [eax + 4*esi], ebx
   1046a: 8d 59 05                     	lea	ebx, [ecx + 0x5]
   1046d: 83 fb 21                     	cmp	ebx, 0x21
   10470: 72 08                        	jb	0x1047a <gz_encode+0x37a>
   10472: f6 d9                        	neg	cl
   10474: d3 ed                        	shr	ebp, cl
   10476: 89 6c b0 04                  	mov	dword ptr [eax + 4*esi + 0x4], ebp
   1047a: 8b 04 24                     	mov	eax, dword ptr [esp]
   1047d: 83 c0 05                     	add	eax, 0x5
   10480: bb 01 00 00 00               	mov	ebx, 0x1
   10485: 89 d1                        	mov	ecx, edx
   10487: d3 e3                        	shl	ebx, cl
   10489: 4b                           	dec	ebx
   1048a: 8b 74 24 08                  	mov	esi, dword ptr [esp + 0x8]
   1048e: 21 de                        	and	esi, ebx
   10490: 89 c5                        	mov	ebp, eax
   10492: c1 ed 05                     	shr	ebp, 0x5
   10495: 89 04 24                     	mov	dword ptr [esp], eax
   10498: 89 c1                        	mov	ecx, eax
   1049a: 83 e1 1f                     	and	ecx, 0x1f
   1049d: 75 0b                        	jne	0x104aa <gz_encode+0x3aa>
   1049f: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   104a3: c7 04 a8 00 00 00 00         	mov	dword ptr [eax + 4*ebp], 0x0
   104aa: 89 f0                        	mov	eax, esi
   104ac: 89 f3                        	mov	ebx, esi
   104ae: d3 e3                        	shl	ebx, cl
   104b0: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   104b4: 09 1c ae                     	or	dword ptr [esi + 4*ebp], ebx
   104b7: 8d 1c 11                     	lea	ebx, [ecx + edx]
   104ba: 83 fb 21                     	cmp	ebx, 0x21
   104bd: 72 08                        	jb	0x104c7 <gz_encode+0x3c7>
   104bf: f6 d9                        	neg	cl
   104c1: d3 e8                        	shr	eax, cl
   104c3: 89 44 ae 04                  	mov	dword ptr [esi + 4*ebp + 0x4], eax
   104c7: 8b 1c 24                     	mov	ebx, dword ptr [esp]
   104ca: 01 d3                        	add	ebx, edx
   104cc: 8b 44 24 28                  	mov	eax, dword ptr [esp + 0x28]
   104d0: 8b 6c 24 04                  	mov	ebp, dword ptr [esp + 0x4]
   104d4: 01 fd                        	add	ebp, edi
   104d6: 39 c5                        	cmp	ebp, eax
   104d8: 0f 82 14 fd ff ff            	jb	0x101f2 <gz_encode+0xf2>
   104de: 89 d9                        	mov	ecx, ebx
   104e0: c1 e9 05                     	shr	ecx, 0x5
   104e3: 89 da                        	mov	edx, ebx
   104e5: 83 e2 1f                     	and	edx, 0x1f
   104e8: 75 07                        	jne	0x104f1 <gz_encode+0x3f1>
   104ea: c7 04 8e 00 00 00 00         	mov	dword ptr [esi + 4*ecx], 0x0
   104f1: 83 c2 07                     	add	edx, 0x7
   104f4: 83 fa 21                     	cmp	edx, 0x21
   104f7: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   104fb: 72 08                        	jb	0x10505 <gz_encode+0x405>
   104fd: c7 44 8e 04 00 00 00 00      	mov	dword ptr [esi + 4*ecx + 0x4], 0x0
   10505: 83 c3 0e                     	add	ebx, 0xe
   10508: be 50 1b 01 00               	mov	esi, 0x11b50
   1050d: b9 00 01 00 00               	mov	ecx, 0x100
   10512: f3 a5                        	rep		movsd	dword ptr es:[edi], dword ptr [esi]
   10514: 85 c0                        	test	eax, eax
   10516: 74 3d                        	je	0x10555 <gz_encode+0x455>
   10518: 83 f8 02                     	cmp	eax, 0x2
   1051b: 72 3f                        	jb	0x1055c <gz_encode+0x45c>
   1051d: 8d 70 ff                     	lea	esi, [eax - 0x1]
   10520: 31 c9                        	xor	ecx, ecx
   10522: ba ff ff ff ff               	mov	edx, 0xffffffff
   10527: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   1052b: 8b 6c 24 24                  	mov	ebp, dword ptr [esp + 0x24]
   1052f: 90                           	nop
   10530: 31 c0                        	xor	eax, eax
   10532: 88 d0                        	mov	al, dl
   10534: 32 44 0d 00                  	xor	al, byte ptr [ebp + ecx]
   10538: c1 ea 08                     	shr	edx, 0x8
   1053b: 33 14 87                     	xor	edx, dword ptr [edi + 4*eax]
   1053e: 31 c0                        	xor	eax, eax
   10540: 88 d0                        	mov	al, dl
   10542: 32 44 0d 01                  	xor	al, byte ptr [ebp + ecx + 0x1]
   10546: c1 ea 08                     	shr	edx, 0x8
   10549: 33 14 87                     	xor	edx, dword ptr [edi + 4*eax]
   1054c: 83 c1 02                     	add	ecx, 0x2
   1054f: 39 f1                        	cmp	ecx, esi
   10551: 72 dd                        	jb	0x10530 <gz_encode+0x430>
   10553: eb 25                        	jmp	0x1057a <gz_encode+0x47a>
   10555: ba ff ff ff ff               	mov	edx, 0xffffffff
   1055a: eb 24                        	jmp	0x10580 <gz_encode+0x480>
   1055c: 31 c9                        	xor	ecx, ecx
   1055e: ba ff ff ff ff               	mov	edx, 0xffffffff
   10563: 8b 7c 24 30                  	mov	edi, dword ptr [esp + 0x30]
   10567: 8b 6c 24 24                  	mov	ebp, dword ptr [esp + 0x24]
   1056b: 31 c0                        	xor	eax, eax
   1056d: 88 d0                        	mov	al, dl
   1056f: 32 44 0d 00                  	xor	al, byte ptr [ebp + ecx]
   10573: c1 ea 08                     	shr	edx, 0x8
   10576: 33 14 87                     	xor	edx, dword ptr [edi + 4*eax]
   10579: 41                           	inc	ecx
   1057a: 3b 4c 24 28                  	cmp	ecx, dword ptr [esp + 0x28]
   1057e: 72 eb                        	jb	0x1056b <gz_encode+0x46b>
   10580: f7 d2                        	not	edx
   10582: 0f b7 f2                     	movzx	esi, dx
   10585: 89 df                        	mov	edi, ebx
   10587: c1 ef 05                     	shr	edi, 0x5
   1058a: 89 d9                        	mov	ecx, ebx
   1058c: 83 e1 18                     	and	ecx, 0x18
   1058f: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   10593: 75 08                        	jne	0x1059d <gz_encode+0x49d>
   10595: c7 44 bd 00 00 00 00 00      	mov	dword ptr [ebp + 4*edi], 0x0
   1059d: 83 e3 f8                     	and	ebx, -0x8
   105a0: 89 f0                        	mov	eax, esi
   105a2: d3 e0                        	shl	eax, cl
   105a4: 09 44 bd 00                  	or	dword ptr [ebp + 4*edi], eax
   105a8: 8d 41 10                     	lea	eax, [ecx + 0x10]
   105ab: 83 f8 21                     	cmp	eax, 0x21
   105ae: 72 08                        	jb	0x105b8 <gz_encode+0x4b8>
   105b0: f6 d9                        	neg	cl
   105b2: d3 ee                        	shr	esi, cl
   105b4: 89 74 bd 04                  	mov	dword ptr [ebp + 4*edi + 0x4], esi
   105b8: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   105bb: c1 ea 10                     	shr	edx, 0x10
   105be: 89 ce                        	mov	esi, ecx
   105c0: c1 ee 05                     	shr	esi, 0x5
   105c3: 83 e1 1f                     	and	ecx, 0x1f
   105c6: 75 08                        	jne	0x105d0 <gz_encode+0x4d0>
   105c8: c7 44 b5 00 00 00 00 00      	mov	dword ptr [ebp + 4*esi], 0x0
   105d0: 89 d0                        	mov	eax, edx
   105d2: d3 e0                        	shl	eax, cl
   105d4: 09 44 b5 00                  	or	dword ptr [ebp + 4*esi], eax
   105d8: 8d 41 10                     	lea	eax, [ecx + 0x10]
   105db: 83 f8 21                     	cmp	eax, 0x21
   105de: 72 08                        	jb	0x105e8 <gz_encode+0x4e8>
   105e0: f6 d9                        	neg	cl
   105e2: d3 ea                        	shr	edx, cl
   105e4: 89 54 b5 04                  	mov	dword ptr [ebp + 4*esi + 0x4], edx
   105e8: 8d 4b 20                     	lea	ecx, [ebx + 0x20]
   105eb: 89 ca                        	mov	edx, ecx
   105ed: c1 ea 05                     	shr	edx, 0x5
   105f0: 83 e1 1f                     	and	ecx, 0x1f
   105f3: 8b 74 24 28                  	mov	esi, dword ptr [esp + 0x28]
   105f7: 75 08                        	jne	0x10601 <gz_encode+0x501>
   105f9: c7 44 95 00 00 00 00 00      	mov	dword ptr [ebp + 4*edx], 0x0
   10601: 89 f0                        	mov	eax, esi
   10603: d3 e0                        	shl	eax, cl
   10605: 09 44 95 00                  	or	dword ptr [ebp + 4*edx], eax
   10609: 8d 41 10                     	lea	eax, [ecx + 0x10]
   1060c: 83 f8 21                     	cmp	eax, 0x21
   1060f: 72 08                        	jb	0x10619 <gz_encode+0x519>
   10611: f6 d9                        	neg	cl
   10613: d3 ee                        	shr	esi, cl
   10615: 89 74 95 04                  	mov	dword ptr [ebp + 4*edx + 0x4], esi
   10619: 8d 53 30                     	lea	edx, [ebx + 0x30]
   1061c: 89 d1                        	mov	ecx, edx
   1061e: c1 e9 05                     	shr	ecx, 0x5
   10621: 83 e2 1f                     	and	edx, 0x1f
   10624: 75 08                        	jne	0x1062e <gz_encode+0x52e>
   10626: c7 44 8d 00 00 00 00 00      	mov	dword ptr [ebp + 4*ecx], 0x0
   1062e: 83 c2 10                     	add	edx, 0x10
   10631: 83 fa 21                     	cmp	edx, 0x21
   10634: 72 08                        	jb	0x1063e <gz_encode+0x53e>
   10636: c7 44 8d 04 00 00 00 00      	mov	dword ptr [ebp + 4*ecx + 0x4], 0x0
   1063e: 83 c3 40                     	add	ebx, 0x40
   10641: c1 eb 03                     	shr	ebx, 0x3
   10644: 89 d8                        	mov	eax, ebx
   10646: 83 c4 10                     	add	esp, 0x10
   10649: 5e                           	pop	esi
   1064a: 5f                           	pop	edi
   1064b: 5b                           	pop	ebx
   1064c: 5d                           	pop	ebp
   1064d: c3                           	ret
   1064e: cc                           	int3
   1064f: cc                           	int3

00010650 <gz_decode>:
   10650: 55                           	push	ebp
   10651: 53                           	push	ebx
   10652: 57                           	push	edi
   10653: 56                           	push	esi
   10654: 83 ec 18                     	sub	esp, 0x18
   10657: 8b 6c 24 30                  	mov	ebp, dword ptr [esp + 0x30]
   1065b: 8d 45 ec                     	lea	eax, [ebp - 0x14]
   1065e: 3d ec 1f 00 00               	cmp	eax, 0x1fec
   10663: 0f 87 89 00 00 00            	ja	0x106f2 <gz_decode+0xa2>
   10669: 8b 5c 24 2c                  	mov	ebx, dword ptr [esp + 0x2c]
   1066d: 81 3b 1f 8b 08 00            	cmp	dword ptr [ebx], 0x88b1f
   10673: 75 7d                        	jne	0x106f2 <gz_decode+0xa2>
   10675: 0f b7 43 0a                  	movzx	eax, word ptr [ebx + 0xa]
   10679: 83 e0 07                     	and	eax, 0x7
   1067c: 83 f8 03                     	cmp	eax, 0x3
   1067f: 75 71                        	jne	0x106f2 <gz_decode+0xa2>
   10681: 8d 04 ed c0 ff ff ff         	lea	eax, [8*ebp - 0x40]
   10688: 89 44 24 08                  	mov	dword ptr [esp + 0x8], eax
   1068c: 8d 0c ed e0 ff ff ff         	lea	ecx, [8*ebp - 0x20]
   10693: 89 ca                        	mov	edx, ecx
   10695: c1 ea 05                     	shr	edx, 0x5
   10698: 83 e1 18                     	and	ecx, 0x18
   1069b: 8b 04 93                     	mov	eax, dword ptr [ebx + 4*edx]
   1069e: d3 e8                        	shr	eax, cl
   106a0: 8d 71 10                     	lea	esi, [ecx + 0x10]
   106a3: 83 fe 21                     	cmp	esi, 0x21
   106a6: 72 0a                        	jb	0x106b2 <gz_decode+0x62>
   106a8: 8b 54 93 04                  	mov	edx, dword ptr [ebx + 4*edx + 0x4]
   106ac: f6 d9                        	neg	cl
   106ae: d3 e2                        	shl	edx, cl
   106b0: 09 d0                        	or	eax, edx
   106b2: 0f b7 f8                     	movzx	edi, ax
   106b5: 8d 04 ed c0 ff ff ff         	lea	eax, [8*ebp - 0x40]
   106bc: 8d 48 30                     	lea	ecx, [eax + 0x30]
   106bf: 89 ca                        	mov	edx, ecx
   106c1: c1 ea 05                     	shr	edx, 0x5
   106c4: 83 e1 1f                     	and	ecx, 0x1f
   106c7: 8b 04 93                     	mov	eax, dword ptr [ebx + 4*edx]
   106ca: d3 e8                        	shr	eax, cl
   106cc: 8d 71 10                     	lea	esi, [ecx + 0x10]
   106cf: 83 fe 21                     	cmp	esi, 0x21
   106d2: 72 0a                        	jb	0x106de <gz_decode+0x8e>
   106d4: 8b 54 93 04                  	mov	edx, dword ptr [ebx + 4*edx + 0x4]
   106d8: f6 d9                        	neg	cl
   106da: d3 e2                        	shl	edx, cl
   106dc: 09 d0                        	or	eax, edx
   106de: 81 ff 00 10 00 00            	cmp	edi, 0x1000
   106e4: 8d 0c ed c0 ff ff ff         	lea	ecx, [8*ebp - 0x40]
   106eb: 77 05                        	ja	0x106f2 <gz_decode+0xa2>
   106ed: 66 85 c0                     	test	ax, ax
   106f0: 74 0a                        	je	0x106fc <gz_decode+0xac>
   106f2: 31 c0                        	xor	eax, eax
   106f4: 83 c4 18                     	add	esp, 0x18
   106f7: 5e                           	pop	esi
   106f8: 5f                           	pop	edi
   106f9: 5b                           	pop	ebx
   106fa: 5d                           	pop	ebp
   106fb: c3                           	ret
   106fc: 89 6c 24 10                  	mov	dword ptr [esp + 0x10], ebp
   10700: 89 7c 24 04                  	mov	dword ptr [esp + 0x4], edi
   10704: 83 f9 54                     	cmp	ecx, 0x54
   10707: 72 e9                        	jb	0x106f2 <gz_decode+0xa2>
   10709: 8b 74 24 34                  	mov	esi, dword ptr [esp + 0x34]
   1070d: 83 44 24 10 f8               	add	dword ptr [esp + 0x10], -0x8
   10712: 31 ed                        	xor	ebp, ebp
   10714: ba 53 00 00 00               	mov	edx, 0x53
   10719: eb 09                        	jmp	0x10724 <gz_decode+0xd4>
   1071b: 8b 14 24                     	mov	edx, dword ptr [esp]
   1071e: 3b 54 24 08                  	cmp	edx, dword ptr [esp + 0x8]
   10722: 73 ce                        	jae	0x106f2 <gz_decode+0xa2>
   10724: 89 d3                        	mov	ebx, edx
   10726: 89 d0                        	mov	eax, edx
   10728: c1 e8 03                     	shr	eax, 0x3
   1072b: 8b 4c 24 2c                  	mov	ecx, dword ptr [esp + 0x2c]
   1072f: 0f b7 04 01                  	movzx	eax, word ptr [ecx + eax]
   10733: 89 d9                        	mov	ecx, ebx
   10735: 80 e1 07                     	and	cl, 0x7
   10738: d3 e8                        	shr	eax, cl
   1073a: 25 ff 01 00 00               	and	eax, 0x1ff
   1073f: 0f b7 84 00 50 1f 01 00      	movzx	eax, word ptr [eax + eax + 0x11f50]
   10747: 89 c2                        	mov	edx, eax
   10749: c1 ea 0c                     	shr	edx, 0xc
   1074c: 01 da                        	add	edx, ebx
   1074e: 25 ff 0f 00 00               	and	eax, 0xfff
   10753: 3d 00 01 00 00               	cmp	eax, 0x100
   10758: 0f 84 e4 01 00 00            	je	0x10942 <gz_decode+0x2f2>
   1075e: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10763: 77 8d                        	ja	0x106f2 <gz_decode+0xa2>
   10765: 3d ff 00 00 00               	cmp	eax, 0xff
   1076a: 77 29                        	ja	0x10795 <gz_decode+0x145>
   1076c: 3b 6c 24 04                  	cmp	ebp, dword ptr [esp + 0x4]
   10770: 73 80                        	jae	0x106f2 <gz_decode+0xa2>
   10772: 8d 0c ed 00 00 00 00         	lea	ecx, [8*ebp]
   10779: f6 c1 18                     	test	cl, 0x18
   1077c: 75 0a                        	jne	0x10788 <gz_decode+0x138>
   1077e: c1 e9 05                     	shr	ecx, 0x5
   10781: c7 04 8e 00 00 00 00         	mov	dword ptr [esi + 4*ecx], 0x0
   10788: 89 e9                        	mov	ecx, ebp
   1078a: 81 e1 ff ff ff 1f            	and	ecx, 0x1fffffff
   10790: 01 f1                        	add	ecx, esi
   10792: 08 01                        	or	byte ptr [ecx], al
   10794: 45                           	inc	ebp
   10795: 3d 01 01 00 00               	cmp	eax, 0x101
   1079a: 72 82                        	jb	0x1071e <gz_decode+0xce>
   1079c: 3d 1d 01 00 00               	cmp	eax, 0x11d
   107a1: bb 02 01 00 00               	mov	ebx, 0x102
   107a6: 74 6d                        	je	0x10815 <gz_decode+0x1c5>
   107a8: 3d 09 01 00 00               	cmp	eax, 0x109
   107ad: 73 08                        	jae	0x107b7 <gz_decode+0x167>
   107af: 8d 98 02 ff ff ff            	lea	ebx, [eax - 0xfe]
   107b5: eb 5e                        	jmp	0x10815 <gz_decode+0x1c5>
   107b7: 8d b0 ff fe ff ff            	lea	esi, [eax - 0x101]
   107bd: 89 f3                        	mov	ebx, esi
   107bf: c1 eb 02                     	shr	ebx, 0x2
   107c2: 8d 4b ff                     	lea	ecx, [ebx - 0x1]
   107c5: 83 e6 03                     	and	esi, 0x3
   107c8: 83 ce 04                     	or	esi, 0x4
   107cb: 89 4c 24 14                  	mov	dword ptr [esp + 0x14], ecx
   107cf: d3 e6                        	shl	esi, cl
   107d1: 89 74 24 0c                  	mov	dword ptr [esp + 0xc], esi
   107d5: 89 d1                        	mov	ecx, edx
   107d7: c1 ea 05                     	shr	edx, 0x5
   107da: 89 0c 24                     	mov	dword ptr [esp], ecx
   107dd: 83 e1 1f                     	and	ecx, 0x1f
   107e0: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   107e4: 8b 3c 96                     	mov	edi, dword ptr [esi + 4*edx]
   107e7: d3 ef                        	shr	edi, cl
   107e9: 8d 5c 19 ff                  	lea	ebx, [ecx + ebx - 0x1]
   107ed: 83 fb 21                     	cmp	ebx, 0x21
   107f0: 72 0a                        	jb	0x107fc <gz_decode+0x1ac>
   107f2: 8b 54 96 04                  	mov	edx, dword ptr [esi + 4*edx + 0x4]
   107f6: f6 d9                        	neg	cl
   107f8: d3 e2                        	shl	edx, cl
   107fa: 09 d7                        	or	edi, edx
   107fc: ba 01 00 00 00               	mov	edx, 0x1
   10801: 8b 4c 24 14                  	mov	ecx, dword ptr [esp + 0x14]
   10805: d3 e2                        	shl	edx, cl
   10807: 4a                           	dec	edx
   10808: 21 fa                        	and	edx, edi
   1080a: 8b 4c 24 0c                  	mov	ecx, dword ptr [esp + 0xc]
   1080e: 8d 5c 11 03                  	lea	ebx, [ecx + edx + 0x3]
   10812: 8b 14 24                     	mov	edx, dword ptr [esp]
   10815: 8d 88 f7 fe ff ff            	lea	ecx, [eax - 0x109]
   1081b: 83 f9 14                     	cmp	ecx, 0x14
   1081e: 73 0c                        	jae	0x1082c <gz_decode+0x1dc>
   10820: 05 ff fe ff ff               	add	eax, 0xfffffeff
   10825: c1 e8 02                     	shr	eax, 0x2
   10828: 8d 54 10 ff                  	lea	edx, [eax + edx - 0x1]
   1082c: 89 d1                        	mov	ecx, edx
   1082e: c1 ea 05                     	shr	edx, 0x5
   10831: 89 0c 24                     	mov	dword ptr [esp], ecx
   10834: 83 e1 1f                     	and	ecx, 0x1f
   10837: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   1083b: 8b 04 97                     	mov	eax, dword ptr [edi + 4*edx]
   1083e: d3 e8                        	shr	eax, cl
   10840: 8d 71 05                     	lea	esi, [ecx + 0x5]
   10843: 83 fe 21                     	cmp	esi, 0x21
   10846: 72 0a                        	jb	0x10852 <gz_decode+0x202>
   10848: 8b 54 97 04                  	mov	edx, dword ptr [edi + 4*edx + 0x4]
   1084c: f6 d9                        	neg	cl
   1084e: d3 e2                        	shl	edx, cl
   10850: 09 d0                        	or	eax, edx
   10852: 8b 74 24 34                  	mov	esi, dword ptr [esp + 0x34]
   10856: 83 e0 1f                     	and	eax, 0x1f
   10859: 0f b6 b8 50 1a 01 00         	movzx	edi, byte ptr [eax + 0x11a50]
   10860: c1 ef 03                     	shr	edi, 0x3
   10863: 83 e7 1f                     	and	edi, 0x1f
   10866: 83 ff 1d                     	cmp	edi, 0x1d
   10869: 8b 14 24                     	mov	edx, dword ptr [esp]
   1086c: 0f 87 80 fe ff ff            	ja	0x106f2 <gz_decode+0xa2>
   10872: 83 c2 05                     	add	edx, 0x5
   10875: 83 ff 04                     	cmp	edi, 0x4
   10878: 72 5b                        	jb	0x108d5 <gz_decode+0x285>
   1087a: 89 fe                        	mov	esi, edi
   1087c: d1 ee                        	shr	esi
   1087e: 8d 4e ff                     	lea	ecx, [esi - 0x1]
   10881: 83 e7 01                     	and	edi, 0x1
   10884: 83 cf 02                     	or	edi, 0x2
   10887: 89 4c 24 0c                  	mov	dword ptr [esp + 0xc], ecx
   1088b: d3 e7                        	shl	edi, cl
   1088d: 89 d1                        	mov	ecx, edx
   1088f: c1 ea 05                     	shr	edx, 0x5
   10892: 89 0c 24                     	mov	dword ptr [esp], ecx
   10895: 83 e1 1f                     	and	ecx, 0x1f
   10898: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   1089c: 8b 04 90                     	mov	eax, dword ptr [eax + 4*edx]
   1089f: d3 e8                        	shr	eax, cl
   108a1: 8d 74 31 ff                  	lea	esi, [ecx + esi - 0x1]
   108a5: 83 fe 21                     	cmp	esi, 0x21
   108a8: 72 0e                        	jb	0x108b8 <gz_decode+0x268>
   108aa: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   108ae: 8b 54 96 04                  	mov	edx, dword ptr [esi + 4*edx + 0x4]
   108b2: f6 d9                        	neg	cl
   108b4: d3 e2                        	shl	edx, cl
   108b6: 09 d0                        	or	eax, edx
   108b8: ba 01 00 00 00               	mov	edx, 0x1
   108bd: 8b 4c 24 0c                  	mov	ecx, dword ptr [esp + 0xc]
   108c1: d3 e2                        	shl	edx, cl
   108c3: 4a                           	dec	edx
   108c4: 21 c2                        	and	edx, eax
   108c6: 8d 7c 17 01                  	lea	edi, [edi + edx + 0x1]
   108ca: 8b 14 24                     	mov	edx, dword ptr [esp]
   108cd: 01 ca                        	add	edx, ecx
   108cf: 8b 74 24 34                  	mov	esi, dword ptr [esp + 0x34]
   108d3: eb 01                        	jmp	0x108d6 <gz_decode+0x286>
   108d5: 47                           	inc	edi
   108d6: 39 ef                        	cmp	edi, ebp
   108d8: 0f 87 14 fe ff ff            	ja	0x106f2 <gz_decode+0xa2>
   108de: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   108e2: 29 e9                        	sub	ecx, ebp
   108e4: 39 cb                        	cmp	ebx, ecx
   108e6: 0f 87 06 fe ff ff            	ja	0x106f2 <gz_decode+0xa2>
   108ec: 85 db                        	test	ebx, ebx
   108ee: 0f 84 2a fe ff ff            	je	0x1071e <gz_decode+0xce>
   108f4: 89 14 24                     	mov	dword ptr [esp], edx
   108f7: f7 df                        	neg	edi
   108f9: 8d 04 ed 00 00 00 00         	lea	eax, [8*ebp]
   10900: 4b                           	dec	ebx
   10901: eb 26                        	jmp	0x10929 <gz_decode+0x2d9>
   10903: 90                           	nop
   10904: 90                           	nop
   10905: 90                           	nop
   10906: 90                           	nop
   10907: 90                           	nop
   10908: 90                           	nop
   10909: 90                           	nop
   1090a: 90                           	nop
   1090b: 90                           	nop
   1090c: 90                           	nop
   1090d: 90                           	nop
   1090e: 90                           	nop
   1090f: 90                           	nop
   10910: 89 e9                        	mov	ecx, ebp
   10912: 81 e1 ff ff ff 1f            	and	ecx, 0x1fffffff
   10918: 01 f1                        	add	ecx, esi
   1091a: 08 11                        	or	byte ptr [ecx], dl
   1091c: 45                           	inc	ebp
   1091d: 83 c0 08                     	add	eax, 0x8
   10920: 83 c3 ff                     	add	ebx, -0x1
   10923: 0f 83 f2 fd ff ff            	jae	0x1071b <gz_decode+0xcb>
   10929: 8d 14 2f                     	lea	edx, [edi + ebp]
   1092c: 0f b6 14 16                  	movzx	edx, byte ptr [esi + edx]
   10930: a8 1f                        	test	al, 0x1f
   10932: 75 dc                        	jne	0x10910 <gz_decode+0x2c0>
   10934: 89 c1                        	mov	ecx, eax
   10936: c1 e9 05                     	shr	ecx, 0x5
   10939: c7 04 8e 00 00 00 00         	mov	dword ptr [esi + 4*ecx], 0x0
   10940: eb ce                        	jmp	0x10910 <gz_decode+0x2c0>
   10942: 33 6c 24 04                  	xor	ebp, dword ptr [esp + 0x4]
   10946: 83 c2 07                     	add	edx, 0x7
   10949: c1 ea 03                     	shr	edx, 0x3
   1094c: 8b 44 24 10                  	mov	eax, dword ptr [esp + 0x10]
   10950: 25 ff ff ff 1f               	and	eax, 0x1fffffff
   10955: 31 d0                        	xor	eax, edx
   10957: 09 e8                        	or	eax, ebp
   10959: 0f 85 93 fd ff ff            	jne	0x106f2 <gz_decode+0xa2>
   1095f: 8b 5c 24 08                  	mov	ebx, dword ptr [esp + 0x8]
   10963: 89 da                        	mov	edx, ebx
   10965: c1 ea 05                     	shr	edx, 0x5
   10968: 89 d9                        	mov	ecx, ebx
   1096a: 83 e1 1f                     	and	ecx, 0x1f
   1096d: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10971: 8b 04 97                     	mov	eax, dword ptr [edi + 4*edx]
   10974: d3 e8                        	shr	eax, cl
   10976: 8d 71 10                     	lea	esi, [ecx + 0x10]
   10979: 83 fe 21                     	cmp	esi, 0x21
   1097c: 72 0a                        	jb	0x10988 <gz_decode+0x338>
   1097e: 8b 54 97 04                  	mov	edx, dword ptr [edi + 4*edx + 0x4]
   10982: f6 d9                        	neg	cl
   10984: d3 e2                        	shl	edx, cl
   10986: 09 d0                        	or	eax, edx
   10988: 8b 6c 24 38                  	mov	ebp, dword ptr [esp + 0x38]
   1098c: 0f b7 d0                     	movzx	edx, ax
   1098f: 83 c3 10                     	add	ebx, 0x10
   10992: 89 de                        	mov	esi, ebx
   10994: c1 ee 05                     	shr	esi, 0x5
   10997: 83 e3 1f                     	and	ebx, 0x1f
   1099a: 8b 04 b7                     	mov	eax, dword ptr [edi + 4*esi]
   1099d: 89 d9                        	mov	ecx, ebx
   1099f: d3 e8                        	shr	eax, cl
   109a1: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   109a4: 83 f9 21                     	cmp	ecx, 0x21
   109a7: 72 0c                        	jb	0x109b5 <gz_decode+0x365>
   109a9: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   109ad: f6 db                        	neg	bl
   109af: 89 d9                        	mov	ecx, ebx
   109b1: d3 e6                        	shl	esi, cl
   109b3: 09 f0                        	or	eax, esi
   109b5: c1 e0 10                     	shl	eax, 0x10
   109b8: 09 c2                        	or	edx, eax
   109ba: be 50 1b 01 00               	mov	esi, 0x11b50
   109bf: 89 ef                        	mov	edi, ebp
   109c1: b9 00 01 00 00               	mov	ecx, 0x100
   109c6: f3 a5                        	rep		movsd	dword ptr es:[edi], dword ptr [esi]
   109c8: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   109cc: 85 ff                        	test	edi, edi
   109ce: 89 54 24 08                  	mov	dword ptr [esp + 0x8], edx
   109d2: 74 39                        	je	0x10a0d <gz_decode+0x3bd>
   109d4: 83 ff 02                     	cmp	edi, 0x2
   109d7: 72 3b                        	jb	0x10a14 <gz_decode+0x3c4>
   109d9: 8d 77 ff                     	lea	esi, [edi - 0x1]
   109dc: 31 c0                        	xor	eax, eax
   109de: b9 ff ff ff ff               	mov	ecx, 0xffffffff
   109e3: 8b 54 24 34                  	mov	edx, dword ptr [esp + 0x34]
   109e7: 31 db                        	xor	ebx, ebx
   109e9: 88 cb                        	mov	bl, cl
   109eb: 32 1c 02                     	xor	bl, byte ptr [edx + eax]
   109ee: c1 e9 08                     	shr	ecx, 0x8
   109f1: 33 4c 9d 00                  	xor	ecx, dword ptr [ebp + 4*ebx]
   109f5: 31 db                        	xor	ebx, ebx
   109f7: 88 cb                        	mov	bl, cl
   109f9: 32 5c 02 01                  	xor	bl, byte ptr [edx + eax + 0x1]
   109fd: c1 e9 08                     	shr	ecx, 0x8
   10a00: 33 4c 9d 00                  	xor	ecx, dword ptr [ebp + 4*ebx]
   10a04: 83 c0 02                     	add	eax, 0x2
   10a07: 39 f0                        	cmp	eax, esi
   10a09: 72 dc                        	jb	0x109e7 <gz_decode+0x397>
   10a0b: eb 21                        	jmp	0x10a2e <gz_decode+0x3de>
   10a0d: b9 ff ff ff ff               	mov	ecx, 0xffffffff
   10a12: eb 1e                        	jmp	0x10a32 <gz_decode+0x3e2>
   10a14: 31 c0                        	xor	eax, eax
   10a16: b9 ff ff ff ff               	mov	ecx, 0xffffffff
   10a1b: 8b 54 24 34                  	mov	edx, dword ptr [esp + 0x34]
   10a1f: 31 db                        	xor	ebx, ebx
   10a21: 88 cb                        	mov	bl, cl
   10a23: 32 1c 02                     	xor	bl, byte ptr [edx + eax]
   10a26: c1 e9 08                     	shr	ecx, 0x8
   10a29: 33 4c 9d 00                  	xor	ecx, dword ptr [ebp + 4*ebx]
   10a2d: 40                           	inc	eax
   10a2e: 39 f8                        	cmp	eax, edi
   10a30: 72 ed                        	jb	0x10a1f <gz_decode+0x3cf>
   10a32: f7 d1                        	not	ecx
   10a34: 31 c0                        	xor	eax, eax
   10a36: 3b 4c 24 08                  	cmp	ecx, dword ptr [esp + 0x8]
   10a3a: 0f 94 c0                     	sete	al
   10a3d: e9 b2 fc ff ff               	jmp	0x106f4 <gz_decode+0xa4>
