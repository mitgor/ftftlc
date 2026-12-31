
build/x86/pentium-clang:	file format elf32-i386

Disassembly of section .text:

00010000 <gz_symbol>:
   10000: 55                           	push	ebp
   10001: 89 e5                        	mov	ebp, esp
   10003: 53                           	push	ebx
   10004: 57                           	push	edi
   10005: 56                           	push	esi
   10006: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   10009: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1000c: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   1000f: 81 ff 8f 00 00 00            	cmp	edi, 0x8f
   10015: 77 6d                        	ja	0x10084 <gz_symbol+0x84>
   10017: 83 c7 30                     	add	edi, 0x30
   1001a: 66 c1 c7 08                  	rol	di, 0x8
   1001e: 89 f9                        	mov	ecx, edi
   10020: 81 e1 0f 0f 00 00            	and	ecx, 0xf0f
   10026: c1 e1 04                     	shl	ecx, 0x4
   10029: c1 ef 04                     	shr	edi, 0x4
   1002c: 81 e7 0f 0f 00 00            	and	edi, 0xf0f
   10032: 09 cf                        	or	edi, ecx
   10034: 89 f9                        	mov	ecx, edi
   10036: 81 e1 33 33 00 00            	and	ecx, 0x3333
   1003c: c1 ef 02                     	shr	edi, 0x2
   1003f: 81 e7 33 33 00 00            	and	edi, 0x3333
   10045: 8d 0c 8f                     	lea	ecx, [edi + 4*ecx]
   10048: 89 ce                        	mov	esi, ecx
   1004a: 81 e6 00 55 00 00            	and	esi, 0x5500
   10050: d1 e9                        	shr	ecx
   10052: 81 e1 00 55 00 00            	and	ecx, 0x5500
   10058: 8d 34 71                     	lea	esi, [ecx + 2*esi]
   1005b: c1 ee 08                     	shr	esi, 0x8
   1005e: 89 c3                        	mov	ebx, eax
   10060: c1 eb 05                     	shr	ebx, 0x5
   10063: 89 c1                        	mov	ecx, eax
   10065: 83 e1 1f                     	and	ecx, 0x1f
   10068: 0f 84 14 01 00 00            	je	0x10182 <gz_symbol+0x182>
   1006e: 89 f7                        	mov	edi, esi
   10070: d3 e7                        	shl	edi, cl
   10072: 09 3c 9a                     	or	dword ptr [edx + 4*ebx], edi
   10075: bf 08 00 00 00               	mov	edi, 0x8
   1007a: 83 f9 19                     	cmp	ecx, 0x19
   1007d: 73 7c                        	jae	0x100fb <gz_symbol+0xfb>
   1007f: e9 80 01 00 00               	jmp	0x10204 <gz_symbol+0x204>
   10084: 81 ff ff 00 00 00            	cmp	edi, 0xff
   1008a: 77 7c                        	ja	0x10108 <gz_symbol+0x108>
   1008c: 81 cf 00 01 00 00            	or	edi, 0x100
   10092: 66 c1 c7 08                  	rol	di, 0x8
   10096: 89 f9                        	mov	ecx, edi
   10098: 81 e1 0f 0f 00 00            	and	ecx, 0xf0f
   1009e: c1 e1 04                     	shl	ecx, 0x4
   100a1: c1 ef 04                     	shr	edi, 0x4
   100a4: 81 e7 0f 0f 00 00            	and	edi, 0xf0f
   100aa: 09 cf                        	or	edi, ecx
   100ac: 89 f9                        	mov	ecx, edi
   100ae: 81 e1 33 33 00 00            	and	ecx, 0x3333
   100b4: c1 ef 02                     	shr	edi, 0x2
   100b7: 81 e7 33 33 00 00            	and	edi, 0x3333
   100bd: 8d 0c 8f                     	lea	ecx, [edi + 4*ecx]
   100c0: 89 ce                        	mov	esi, ecx
   100c2: 81 e6 40 55 00 00            	and	esi, 0x5540
   100c8: d1 e9                        	shr	ecx
   100ca: 81 e1 00 55 00 00            	and	ecx, 0x5500
   100d0: 8d 34 71                     	lea	esi, [ecx + 2*esi]
   100d3: c1 ee 07                     	shr	esi, 0x7
   100d6: 89 c3                        	mov	ebx, eax
   100d8: c1 eb 05                     	shr	ebx, 0x5
   100db: 89 c1                        	mov	ecx, eax
   100dd: 83 e1 1f                     	and	ecx, 0x1f
   100e0: 0f 84 0c 01 00 00            	je	0x101f2 <gz_symbol+0x1f2>
   100e6: 89 f7                        	mov	edi, esi
   100e8: d3 e7                        	shl	edi, cl
   100ea: 09 3c 9a                     	or	dword ptr [edx + 4*ebx], edi
   100ed: bf 09 00 00 00               	mov	edi, 0x9
   100f2: 83 f9 18                     	cmp	ecx, 0x18
   100f5: 0f 82 09 01 00 00            	jb	0x10204 <gz_symbol+0x204>
   100fb: f6 d9                        	neg	cl
   100fd: d3 ee                        	shr	esi, cl
   100ff: 89 74 9a 04                  	mov	dword ptr [edx + 4*ebx + 0x4], esi
   10103: e9 fc 00 00 00               	jmp	0x10204 <gz_symbol+0x204>
   10108: 89 c6                        	mov	esi, eax
   1010a: c1 ee 05                     	shr	esi, 0x5
   1010d: 89 c1                        	mov	ecx, eax
   1010f: 83 e1 1f                     	and	ecx, 0x1f
   10112: 81 ff 17 01 00 00            	cmp	edi, 0x117
   10118: 77 72                        	ja	0x1018c <gz_symbol+0x18c>
   1011a: 81 c7 00 ff ff ff            	add	edi, 0xffffff00
   10120: 66 c1 c7 08                  	rol	di, 0x8
   10124: 89 fb                        	mov	ebx, edi
   10126: 81 e3 0f 0f 00 00            	and	ebx, 0xf0f
   1012c: c1 e3 04                     	shl	ebx, 0x4
   1012f: c1 ef 04                     	shr	edi, 0x4
   10132: 81 e7 0f 0f 00 00            	and	edi, 0xf0f
   10138: 09 df                        	or	edi, ebx
   1013a: 89 fb                        	mov	ebx, edi
   1013c: 81 e3 33 33 00 00            	and	ebx, 0x3333
   10142: c1 ef 02                     	shr	edi, 0x2
   10145: 81 e7 33 33 00 00            	and	edi, 0x3333
   1014b: 8d 3c 9f                     	lea	edi, [edi + 4*ebx]
   1014e: 89 fb                        	mov	ebx, edi
   10150: 81 e3 00 55 00 00            	and	ebx, 0x5500
   10156: d1 ef                        	shr	edi
   10158: 81 e7 00 54 00 00            	and	edi, 0x5400
   1015e: 8d 1c 5f                     	lea	ebx, [edi + 2*ebx]
   10161: c1 eb 09                     	shr	ebx, 0x9
   10164: 85 c9                        	test	ecx, ecx
   10166: 0f 84 90 00 00 00            	je	0x101fc <gz_symbol+0x1fc>
   1016c: 89 df                        	mov	edi, ebx
   1016e: d3 e7                        	shl	edi, cl
   10170: 09 3c b2                     	or	dword ptr [edx + 4*esi], edi
   10173: bf 07 00 00 00               	mov	edi, 0x7
   10178: 83 f9 1a                     	cmp	ecx, 0x1a
   1017b: 73 6b                        	jae	0x101e8 <gz_symbol+0x1e8>
   1017d: e9 82 00 00 00               	jmp	0x10204 <gz_symbol+0x204>
   10182: 89 34 9a                     	mov	dword ptr [edx + 4*ebx], esi
   10185: bf 08 00 00 00               	mov	edi, 0x8
   1018a: eb 78                        	jmp	0x10204 <gz_symbol+0x204>
   1018c: 83 c7 a8                     	add	edi, -0x58
   1018f: 66 c1 c7 08                  	rol	di, 0x8
   10193: 89 fb                        	mov	ebx, edi
   10195: 81 e3 0f 0f 00 00            	and	ebx, 0xf0f
   1019b: c1 e3 04                     	shl	ebx, 0x4
   1019e: c1 ef 04                     	shr	edi, 0x4
   101a1: 81 e7 0f 0f 00 00            	and	edi, 0xf0f
   101a7: 09 df                        	or	edi, ebx
   101a9: 89 fb                        	mov	ebx, edi
   101ab: 81 e3 33 33 00 00            	and	ebx, 0x3333
   101b1: c1 ef 02                     	shr	edi, 0x2
   101b4: 81 e7 33 33 00 00            	and	edi, 0x3333
   101ba: 8d 3c 9f                     	lea	edi, [edi + 4*ebx]
   101bd: 89 fb                        	mov	ebx, edi
   101bf: 81 e3 00 55 00 00            	and	ebx, 0x5500
   101c5: d1 ef                        	shr	edi
   101c7: 81 e7 00 55 00 00            	and	edi, 0x5500
   101cd: 8d 1c 5f                     	lea	ebx, [edi + 2*ebx]
   101d0: c1 eb 08                     	shr	ebx, 0x8
   101d3: 85 c9                        	test	ecx, ecx
   101d5: 74 34                        	je	0x1020b <gz_symbol+0x20b>
   101d7: 89 df                        	mov	edi, ebx
   101d9: d3 e7                        	shl	edi, cl
   101db: 09 3c b2                     	or	dword ptr [edx + 4*esi], edi
   101de: bf 08 00 00 00               	mov	edi, 0x8
   101e3: 83 f9 19                     	cmp	ecx, 0x19
   101e6: 72 1c                        	jb	0x10204 <gz_symbol+0x204>
   101e8: f6 d9                        	neg	cl
   101ea: d3 eb                        	shr	ebx, cl
   101ec: 89 5c b2 04                  	mov	dword ptr [edx + 4*esi + 0x4], ebx
   101f0: eb 12                        	jmp	0x10204 <gz_symbol+0x204>
   101f2: 89 34 9a                     	mov	dword ptr [edx + 4*ebx], esi
   101f5: bf 09 00 00 00               	mov	edi, 0x9
   101fa: eb 08                        	jmp	0x10204 <gz_symbol+0x204>
   101fc: 89 1c b2                     	mov	dword ptr [edx + 4*esi], ebx
   101ff: bf 07 00 00 00               	mov	edi, 0x7
   10204: 01 f8                        	add	eax, edi
   10206: 5e                           	pop	esi
   10207: 5f                           	pop	edi
   10208: 5b                           	pop	ebx
   10209: 5d                           	pop	ebp
   1020a: c3                           	ret
   1020b: 89 1c b2                     	mov	dword ptr [edx + 4*esi], ebx
   1020e: e9 72 ff ff ff               	jmp	0x10185 <gz_symbol+0x185>
   10213: cc                           	int3
   10214: cc                           	int3
   10215: cc                           	int3
   10216: cc                           	int3
   10217: cc                           	int3
   10218: cc                           	int3
   10219: cc                           	int3
   1021a: cc                           	int3
   1021b: cc                           	int3
   1021c: cc                           	int3
   1021d: cc                           	int3
   1021e: cc                           	int3
   1021f: cc                           	int3

00010220 <gz_length>:
   10220: 55                           	push	ebp
   10221: 89 e5                        	mov	ebp, esp
   10223: 53                           	push	ebx
   10224: 57                           	push	edi
   10225: 56                           	push	esi
   10226: 83 ec 0c                     	sub	esp, 0xc
   10229: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   1022c: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1022f: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10232: 81 f9 02 01 00 00            	cmp	ecx, 0x102
   10238: 75 34                        	jne	0x1026e <gz_length+0x4e>
   1023a: 89 c2                        	mov	edx, eax
   1023c: c1 ea 05                     	shr	edx, 0x5
   1023f: 89 c1                        	mov	ecx, eax
   10241: 83 e1 1f                     	and	ecx, 0x1f
   10244: 0f 84 9c 00 00 00            	je	0x102e6 <gz_length+0xc6>
   1024a: be a3 00 00 00               	mov	esi, 0xa3
   1024f: d3 e6                        	shl	esi, cl
   10251: 09 34 97                     	or	dword ptr [edi + 4*edx], esi
   10254: be a3 00 00 00               	mov	esi, 0xa3
   10259: 83 f9 19                     	cmp	ecx, 0x19
   1025c: 72 08                        	jb	0x10266 <gz_length+0x46>
   1025e: f6 d9                        	neg	cl
   10260: d3 ee                        	shr	esi, cl
   10262: 89 74 97 04                  	mov	dword ptr [edi + 4*edx + 0x4], esi
   10266: 83 c0 08                     	add	eax, 0x8
   10269: e9 b6 00 00 00               	jmp	0x10324 <gz_length+0x104>
   1026e: 8d 71 fd                     	lea	esi, [ecx - 0x3]
   10271: 83 fe 08                     	cmp	esi, 0x8
   10274: 73 16                        	jae	0x1028c <gz_length+0x6c>
   10276: 81 c1 fe 00 00 00            	add	ecx, 0xfe
   1027c: 51                           	push	ecx
   1027d: 50                           	push	eax
   1027e: 57                           	push	edi
   1027f: e8 7c fd ff ff               	call	0x10000 <gz_symbol>
   10284: 83 c4 18                     	add	esp, 0x18
   10287: e9 9b 00 00 00               	jmp	0x10327 <gz_length+0x107>
   1028c: ba 01 01 00 00               	mov	edx, 0x101
   10291: 31 db                        	xor	ebx, ebx
   10293: 90                           	nop
   10294: 90                           	nop
   10295: 90                           	nop
   10296: 90                           	nop
   10297: 90                           	nop
   10298: 90                           	nop
   10299: 90                           	nop
   1029a: 90                           	nop
   1029b: 90                           	nop
   1029c: 90                           	nop
   1029d: 90                           	nop
   1029e: 90                           	nop
   1029f: 90                           	nop
   102a0: 43                           	inc	ebx
   102a1: 89 f7                        	mov	edi, esi
   102a3: 89 d9                        	mov	ecx, ebx
   102a5: d3 ef                        	shr	edi, cl
   102a7: 83 c2 04                     	add	edx, 0x4
   102aa: 83 ff 07                     	cmp	edi, 0x7
   102ad: 77 f1                        	ja	0x102a0 <gz_length+0x80>
   102af: 01 d7                        	add	edi, edx
   102b1: 57                           	push	edi
   102b2: 50                           	push	eax
   102b3: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   102b6: 57                           	push	edi
   102b7: e8 44 fd ff ff               	call	0x10000 <gz_symbol>
   102bc: 83 c4 0c                     	add	esp, 0xc
   102bf: ba ff ff ff ff               	mov	edx, 0xffffffff
   102c4: 89 d9                        	mov	ecx, ebx
   102c6: d3 e2                        	shl	edx, cl
   102c8: f7 d2                        	not	edx
   102ca: 21 d6                        	and	esi, edx
   102cc: 89 c2                        	mov	edx, eax
   102ce: c1 ea 05                     	shr	edx, 0x5
   102d1: 89 c1                        	mov	ecx, eax
   102d3: 83 e1 1f                     	and	ecx, 0x1f
   102d6: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   102d9: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   102dc: 74 14                        	je	0x102f2 <gz_length+0xd2>
   102de: 8b 3c 97                     	mov	edi, dword ptr [edi + 4*edx]
   102e1: 89 7d f0                     	mov	dword ptr [ebp - 0x10], edi
   102e4: eb 13                        	jmp	0x102f9 <gz_length+0xd9>
   102e6: c7 04 97 a3 00 00 00         	mov	dword ptr [edi + 4*edx], 0xa3
   102ed: 83 c0 08                     	add	eax, 0x8
   102f0: eb 32                        	jmp	0x10324 <gz_length+0x104>
   102f2: c7 45 f0 00 00 00 00         	mov	dword ptr [ebp - 0x10], 0x0
   102f9: 89 f0                        	mov	eax, esi
   102fb: d3 e0                        	shl	eax, cl
   102fd: 0b 45 f0                     	or	eax, dword ptr [ebp - 0x10]
   10300: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10303: 8b 7d ec                     	mov	edi, dword ptr [ebp - 0x14]
   10306: 89 04 ba                     	mov	dword ptr [edx + 4*edi], eax
   10309: 8d 3c 19                     	lea	edi, [ecx + ebx]
   1030c: 83 ff 21                     	cmp	edi, 0x21
   1030f: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10312: 72 0b                        	jb	0x1031f <gz_length+0xff>
   10314: f6 d9                        	neg	cl
   10316: d3 ee                        	shr	esi, cl
   10318: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   1031b: 89 74 91 04                  	mov	dword ptr [ecx + 4*edx + 0x4], esi
   1031f: 8b 45 e8                     	mov	eax, dword ptr [ebp - 0x18]
   10322: 01 d8                        	add	eax, ebx
   10324: 83 c4 0c                     	add	esp, 0xc
   10327: 5e                           	pop	esi
   10328: 5f                           	pop	edi
   10329: 5b                           	pop	ebx
   1032a: 5d                           	pop	ebp
   1032b: c3                           	ret
   1032c: cc                           	int3
   1032d: cc                           	int3
   1032e: cc                           	int3
   1032f: cc                           	int3

00010330 <gz_distance>:
   10330: 55                           	push	ebp
   10331: 89 e5                        	mov	ebp, esp
   10333: 53                           	push	ebx
   10334: 57                           	push	edi
   10335: 56                           	push	esi
   10336: 83 ec 0c                     	sub	esp, 0xc
   10339: 8b 75 0c                     	mov	esi, dword ptr [ebp + 0xc]
   1033c: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   1033f: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   10342: 4f                           	dec	edi
   10343: 83 ff 04                     	cmp	edi, 0x4
   10346: 73 6d                        	jae	0x103b5 <gz_distance+0x85>
   10348: 66 c1 c7 08                  	rol	di, 0x8
   1034c: 89 f8                        	mov	eax, edi
   1034e: 25 0f 0f 00 00               	and	eax, 0xf0f
   10353: c1 e0 04                     	shl	eax, 0x4
   10356: c1 ef 04                     	shr	edi, 0x4
   10359: 81 e7 0f 0f 00 00            	and	edi, 0xf0f
   1035f: 09 c7                        	or	edi, eax
   10361: 89 f8                        	mov	eax, edi
   10363: 25 33 33 00 00               	and	eax, 0x3333
   10368: c1 ef 02                     	shr	edi, 0x2
   1036b: 81 e7 33 33 00 00            	and	edi, 0x3333
   10371: 8d 04 87                     	lea	eax, [edi + 4*eax]
   10374: 89 c1                        	mov	ecx, eax
   10376: 81 e1 00 54 00 00            	and	ecx, 0x5400
   1037c: d1 e8                        	shr	eax
   1037e: 25 00 50 00 00               	and	eax, 0x5000
   10383: 8d 14 48                     	lea	edx, [eax + 2*ecx]
   10386: c1 ea 0b                     	shr	edx, 0xb
   10389: 89 f7                        	mov	edi, esi
   1038b: c1 ef 05                     	shr	edi, 0x5
   1038e: 89 f1                        	mov	ecx, esi
   10390: 83 e1 1f                     	and	ecx, 0x1f
   10393: 0f 84 b6 00 00 00            	je	0x1044f <gz_distance+0x11f>
   10399: 89 d0                        	mov	eax, edx
   1039b: d3 e0                        	shl	eax, cl
   1039d: 09 04 bb                     	or	dword ptr [ebx + 4*edi], eax
   103a0: 83 f9 1c                     	cmp	ecx, 0x1c
   103a3: 72 08                        	jb	0x103ad <gz_distance+0x7d>
   103a5: f6 d9                        	neg	cl
   103a7: d3 ea                        	shr	edx, cl
   103a9: 89 54 bb 04                  	mov	dword ptr [ebx + 4*edi + 0x4], edx
   103ad: 83 c6 05                     	add	esi, 0x5
   103b0: e9 02 01 00 00               	jmp	0x104b7 <gz_distance+0x187>
   103b5: 31 d2                        	xor	edx, edx
   103b7: 31 c0                        	xor	eax, eax
   103b9: 90                           	nop
   103ba: 90                           	nop
   103bb: 90                           	nop
   103bc: 90                           	nop
   103bd: 90                           	nop
   103be: 90                           	nop
   103bf: 90                           	nop
   103c0: 42                           	inc	edx
   103c1: 89 fb                        	mov	ebx, edi
   103c3: 89 d1                        	mov	ecx, edx
   103c5: d3 eb                        	shr	ebx, cl
   103c7: 83 c0 02                     	add	eax, 0x2
   103ca: 83 fb 03                     	cmp	ebx, 0x3
   103cd: 77 f1                        	ja	0x103c0 <gz_distance+0x90>
   103cf: 01 c3                        	add	ebx, eax
   103d1: 66 c1 c3 08                  	rol	bx, 0x8
   103d5: 89 d8                        	mov	eax, ebx
   103d7: 25 0f 0f 00 00               	and	eax, 0xf0f
   103dc: c1 e0 04                     	shl	eax, 0x4
   103df: c1 eb 04                     	shr	ebx, 0x4
   103e2: 81 e3 0f 0f 00 00            	and	ebx, 0xf0f
   103e8: 09 c3                        	or	ebx, eax
   103ea: 89 d8                        	mov	eax, ebx
   103ec: 25 33 33 00 00               	and	eax, 0x3333
   103f1: c1 eb 02                     	shr	ebx, 0x2
   103f4: 81 e3 33 33 00 00            	and	ebx, 0x3333
   103fa: 8d 04 83                     	lea	eax, [ebx + 4*eax]
   103fd: 89 c1                        	mov	ecx, eax
   103ff: 81 e1 00 54 00 00            	and	ecx, 0x5400
   10405: d1 e8                        	shr	eax
   10407: 25 00 50 00 00               	and	eax, 0x5000
   1040c: 8d 1c 48                     	lea	ebx, [eax + 2*ecx]
   1040f: c1 eb 0b                     	shr	ebx, 0xb
   10412: 89 f0                        	mov	eax, esi
   10414: c1 e8 05                     	shr	eax, 0x5
   10417: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   1041a: 89 f1                        	mov	ecx, esi
   1041c: 83 e1 1f                     	and	ecx, 0x1f
   1041f: 74 36                        	je	0x10457 <gz_distance+0x127>
   10421: 89 5d e8                     	mov	dword ptr [ebp - 0x18], ebx
   10424: 89 d8                        	mov	eax, ebx
   10426: d3 e0                        	shl	eax, cl
   10428: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   1042b: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1042e: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   10431: 8b 5d ec                     	mov	ebx, dword ptr [ebp - 0x14]
   10434: 09 1c b0                     	or	dword ptr [eax + 4*esi], ebx
   10437: 8b 75 0c                     	mov	esi, dword ptr [ebp + 0xc]
   1043a: 83 f9 1c                     	cmp	ecx, 0x1c
   1043d: 72 21                        	jb	0x10460 <gz_distance+0x130>
   1043f: f6 d9                        	neg	cl
   10441: 8b 5d e8                     	mov	ebx, dword ptr [ebp - 0x18]
   10444: d3 eb                        	shr	ebx, cl
   10446: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   10449: 89 5c 88 04                  	mov	dword ptr [eax + 4*ecx + 0x4], ebx
   1044d: eb 11                        	jmp	0x10460 <gz_distance+0x130>
   1044f: 89 14 bb                     	mov	dword ptr [ebx + 4*edi], edx
   10452: 83 c6 05                     	add	esi, 0x5
   10455: eb 60                        	jmp	0x104b7 <gz_distance+0x187>
   10457: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1045a: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   1045d: 89 1c 88                     	mov	dword ptr [eax + 4*ecx], ebx
   10460: 83 c6 05                     	add	esi, 0x5
   10463: b8 ff ff ff ff               	mov	eax, 0xffffffff
   10468: 89 d1                        	mov	ecx, edx
   1046a: d3 e0                        	shl	eax, cl
   1046c: f7 d0                        	not	eax
   1046e: 21 c7                        	and	edi, eax
   10470: 89 f3                        	mov	ebx, esi
   10472: c1 eb 05                     	shr	ebx, 0x5
   10475: 89 f1                        	mov	ecx, esi
   10477: 83 e1 1f                     	and	ecx, 0x1f
   1047a: 89 75 f0                     	mov	dword ptr [ebp - 0x10], esi
   1047d: 74 0d                        	je	0x1048c <gz_distance+0x15c>
   1047f: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10482: 89 f0                        	mov	eax, esi
   10484: 8b 34 9e                     	mov	esi, dword ptr [esi + 4*ebx]
   10487: 89 75 ec                     	mov	dword ptr [ebp - 0x14], esi
   1048a: eb 0a                        	jmp	0x10496 <gz_distance+0x166>
   1048c: c7 45 ec 00 00 00 00         	mov	dword ptr [ebp - 0x14], 0x0
   10493: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   10496: 89 fe                        	mov	esi, edi
   10498: d3 e6                        	shl	esi, cl
   1049a: 0b 75 ec                     	or	esi, dword ptr [ebp - 0x14]
   1049d: 89 34 98                     	mov	dword ptr [eax + 4*ebx], esi
   104a0: 89 c6                        	mov	esi, eax
   104a2: 8d 04 11                     	lea	eax, [ecx + edx]
   104a5: 83 f8 21                     	cmp	eax, 0x21
   104a8: 72 08                        	jb	0x104b2 <gz_distance+0x182>
   104aa: f6 d9                        	neg	cl
   104ac: d3 ef                        	shr	edi, cl
   104ae: 89 7c 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edi
   104b2: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   104b5: 01 d6                        	add	esi, edx
   104b7: 89 f0                        	mov	eax, esi
   104b9: 83 c4 0c                     	add	esp, 0xc
   104bc: 5e                           	pop	esi
   104bd: 5f                           	pop	edi
   104be: 5b                           	pop	ebx
   104bf: 5d                           	pop	ebp
   104c0: c3                           	ret
   104c1: cc                           	int3
   104c2: cc                           	int3
   104c3: cc                           	int3
   104c4: cc                           	int3
   104c5: cc                           	int3
   104c6: cc                           	int3
   104c7: cc                           	int3
   104c8: cc                           	int3
   104c9: cc                           	int3
   104ca: cc                           	int3
   104cb: cc                           	int3
   104cc: cc                           	int3
   104cd: cc                           	int3
   104ce: cc                           	int3
   104cf: cc                           	int3

000104d0 <gz_block>:
   104d0: 55                           	push	ebp
   104d1: 89 e5                        	mov	ebp, esp
   104d3: 53                           	push	ebx
   104d4: 57                           	push	edi
   104d5: 56                           	push	esi
   104d6: 83 ec 20                     	sub	esp, 0x20
   104d9: b8 00 f0 ff ff               	mov	eax, 0xfffff000
   104de: 8b 4d 14                     	mov	ecx, dword ptr [ebp + 0x14]
   104e1: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   104e4: 90                           	nop
   104e5: 90                           	nop
   104e6: 90                           	nop
   104e7: 90                           	nop
   104e8: 90                           	nop
   104e9: 90                           	nop
   104ea: 90                           	nop
   104eb: 90                           	nop
   104ec: 90                           	nop
   104ed: 90                           	nop
   104ee: 90                           	nop
   104ef: 90                           	nop
   104f0: c7 84 01 00 10 00 00 00 00 00 00     	mov	dword ptr [ecx + eax + 0x1000], 0x0
   104fb: 83 c0 04                     	add	eax, 0x4
   104fe: 75 f0                        	jne	0x104f0 <gz_block+0x20>
   10500: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10503: 80 48 0a 03                  	or	byte ptr [eax + 0xa], 0x3
   10507: be 53 00 00 00               	mov	esi, 0x53
   1050c: 85 d2                        	test	edx, edx
   1050e: 0f 84 a7 01 00 00            	je	0x106bb <gz_block+0x1eb>
   10514: 31 c0                        	xor	eax, eax
   10516: eb 43                        	jmp	0x1055b <gz_block+0x8b>
   10518: 90                           	nop
   10519: 90                           	nop
   1051a: 90                           	nop
   1051b: 90                           	nop
   1051c: 90                           	nop
   1051d: 90                           	nop
   1051e: 90                           	nop
   1051f: 90                           	nop
   10520: 8d 14 c5 00 00 00 00         	lea	edx, [8*eax]
   10527: 83 e2 18                     	and	edx, 0x18
   1052a: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1052d: 8b 04 88                     	mov	eax, dword ptr [eax + 4*ecx]
   10530: 89 d1                        	mov	ecx, edx
   10532: d3 e8                        	shr	eax, cl
   10534: 0f b6 c0                     	movzx	eax, al
   10537: bf 01 00 00 00               	mov	edi, 0x1
   1053c: 50                           	push	eax
   1053d: 56                           	push	esi
   1053e: ff 75 10                     	push	dword ptr [ebp + 0x10]
   10541: e8 ba fa ff ff               	call	0x10000 <gz_symbol>
   10546: 83 c4 0c                     	add	esp, 0xc
   10549: 89 c6                        	mov	esi, eax
   1054b: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   1054e: 01 f8                        	add	eax, edi
   10550: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10553: 39 d0                        	cmp	eax, edx
   10555: 0f 83 38 01 00 00            	jae	0x10693 <gz_block+0x1c3>
   1055b: 8d 78 02                     	lea	edi, [eax + 0x2]
   1055e: 89 c1                        	mov	ecx, eax
   10560: c1 e9 02                     	shr	ecx, 0x2
   10563: 39 d7                        	cmp	edi, edx
   10565: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10568: 73 b6                        	jae	0x10520 <gz_block+0x50>
   1056a: 89 fb                        	mov	ebx, edi
   1056c: 89 75 e4                     	mov	dword ptr [ebp - 0x1c], esi
   1056f: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10572: 89 4d e8                     	mov	dword ptr [ebp - 0x18], ecx
   10575: 8b 14 8f                     	mov	edx, dword ptr [edi + 4*ecx]
   10578: 8d 0c c5 00 00 00 00         	lea	ecx, [8*eax]
   1057f: 89 4d d8                     	mov	dword ptr [ebp - 0x28], ecx
   10582: 83 e1 18                     	and	ecx, 0x18
   10585: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10588: d3 ea                        	shr	edx, cl
   1058a: 8d 70 01                     	lea	esi, [eax + 0x1]
   1058d: 89 c1                        	mov	ecx, eax
   1058f: 89 f0                        	mov	eax, esi
   10591: 83 e0 fc                     	and	eax, -0x4
   10594: 8b 04 07                     	mov	eax, dword ptr [edi + eax]
   10597: 8d 0c cd 08 00 00 00         	lea	ecx, [8*ecx + 0x8]
   1059e: d3 e8                        	shr	eax, cl
   105a0: 0f b6 c8                     	movzx	ecx, al
   105a3: c1 e0 05                     	shl	eax, 0x5
   105a6: 29 c8                        	sub	eax, ecx
   105a8: 0f b6 ca                     	movzx	ecx, dl
   105ab: 69 c9 fb 00 00 00            	imul	ecx, ecx, 0xfb
   105b1: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   105b4: 89 da                        	mov	edx, ebx
   105b6: 89 d9                        	mov	ecx, ebx
   105b8: 83 e1 fc                     	and	ecx, -0x4
   105bb: 8b 1c 0f                     	mov	ebx, dword ptr [edi + ecx]
   105be: c1 e2 03                     	shl	edx, 0x3
   105c1: 89 d1                        	mov	ecx, edx
   105c3: d3 eb                        	shr	ebx, cl
   105c5: 0f b6 cb                     	movzx	ecx, bl
   105c8: 03 4d f0                     	add	ecx, dword ptr [ebp - 0x10]
   105cb: 01 c1                        	add	ecx, eax
   105cd: 81 e1 ff 03 00 00            	and	ecx, 0x3ff
   105d3: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   105d6: 8b 14 88                     	mov	edx, dword ptr [eax + 4*ecx]
   105d9: 89 75 f0                     	mov	dword ptr [ebp - 0x10], esi
   105dc: 89 34 88                     	mov	dword ptr [eax + 4*ecx], esi
   105df: 85 d2                        	test	edx, edx
   105e1: 74 6d                        	je	0x10650 <gz_block+0x180>
   105e3: 8d 42 ff                     	lea	eax, [edx - 0x1]
   105e6: 89 45 d4                     	mov	dword ptr [ebp - 0x2c], eax
   105e9: 89 55 dc                     	mov	dword ptr [ebp - 0x24], edx
   105ec: 8d 14 d5 f8 ff ff ff         	lea	edx, [8*edx - 0x8]
   105f3: 31 f6                        	xor	esi, esi
   105f5: 8b 5d d8                     	mov	ebx, dword ptr [ebp - 0x28]
   105f8: 90                           	nop
   105f9: 90                           	nop
   105fa: 90                           	nop
   105fb: 90                           	nop
   105fc: 90                           	nop
   105fd: 90                           	nop
   105fe: 90                           	nop
   105ff: 90                           	nop
   10600: 8b 45 d4                     	mov	eax, dword ptr [ebp - 0x2c]
   10603: 8d 3c 30                     	lea	edi, [eax + esi]
   10606: 83 e7 fc                     	and	edi, -0x4
   10609: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   1060c: 01 cf                        	add	edi, ecx
   1060e: 89 d0                        	mov	eax, edx
   10610: 83 e0 18                     	and	eax, 0x18
   10613: c1 e8 03                     	shr	eax, 0x3
   10616: 0f b6 04 38                  	movzx	eax, byte ptr [eax + edi]
   1061a: 8b 7d e0                     	mov	edi, dword ptr [ebp - 0x20]
   1061d: 01 f7                        	add	edi, esi
   1061f: 83 e7 fc                     	and	edi, -0x4
   10622: 01 cf                        	add	edi, ecx
   10624: 89 d9                        	mov	ecx, ebx
   10626: 83 e3 18                     	and	ebx, 0x18
   10629: c1 eb 03                     	shr	ebx, 0x3
   1062c: 32 04 3b                     	xor	al, byte ptr [ebx + edi]
   1062f: 75 2d                        	jne	0x1065e <gz_block+0x18e>
   10631: 8d 7e 01                     	lea	edi, [esi + 0x1]
   10634: 81 fe 00 01 00 00            	cmp	esi, 0x100
   1063a: 77 24                        	ja	0x10660 <gz_block+0x190>
   1063c: 03 75 f0                     	add	esi, dword ptr [ebp - 0x10]
   1063f: 83 c2 08                     	add	edx, 0x8
   10642: 89 cb                        	mov	ebx, ecx
   10644: 83 c3 08                     	add	ebx, 0x8
   10647: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   1064a: 89 fe                        	mov	esi, edi
   1064c: 72 b2                        	jb	0x10600 <gz_block+0x130>
   1064e: eb 10                        	jmp	0x10660 <gz_block+0x190>
   10650: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10653: 8b 75 e4                     	mov	esi, dword ptr [ebp - 0x1c]
   10656: 8b 4d e8                     	mov	ecx, dword ptr [ebp - 0x18]
   10659: e9 cc fe ff ff               	jmp	0x1052a <gz_block+0x5a>
   1065e: 89 f7                        	mov	edi, esi
   10660: 83 ff 03                     	cmp	edi, 0x3
   10663: 8b 75 e4                     	mov	esi, dword ptr [ebp - 0x1c]
   10666: 8b 4d e8                     	mov	ecx, dword ptr [ebp - 0x18]
   10669: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   1066c: 0f 82 b8 fe ff ff            	jb	0x1052a <gz_block+0x5a>
   10672: 57                           	push	edi
   10673: 56                           	push	esi
   10674: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10677: 56                           	push	esi
   10678: e8 a3 fb ff ff               	call	0x10220 <gz_length>
   1067d: 83 c4 0c                     	add	esp, 0xc
   10680: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   10683: 2b 4d dc                     	sub	ecx, dword ptr [ebp - 0x24]
   10686: 51                           	push	ecx
   10687: 50                           	push	eax
   10688: 56                           	push	esi
   10689: e8 a2 fc ff ff               	call	0x10330 <gz_distance>
   1068e: e9 b3 fe ff ff               	jmp	0x10546 <gz_block+0x76>
   10693: 89 f0                        	mov	eax, esi
   10695: c1 e8 05                     	shr	eax, 0x5
   10698: 89 f1                        	mov	ecx, esi
   1069a: 83 e1 1f                     	and	ecx, 0x1f
   1069d: 74 12                        	je	0x106b1 <gz_block+0x1e1>
   1069f: 83 f9 1a                     	cmp	ecx, 0x1a
   106a2: 72 17                        	jb	0x106bb <gz_block+0x1eb>
   106a4: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   106a7: c7 44 81 04 00 00 00 00      	mov	dword ptr [ecx + 4*eax + 0x4], 0x0
   106af: eb 0a                        	jmp	0x106bb <gz_block+0x1eb>
   106b1: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   106b4: c7 04 81 00 00 00 00         	mov	dword ptr [ecx + 4*eax], 0x0
   106bb: 83 c6 07                     	add	esi, 0x7
   106be: 89 f0                        	mov	eax, esi
   106c0: 83 c4 20                     	add	esp, 0x20
   106c3: 5e                           	pop	esi
   106c4: 5f                           	pop	edi
   106c5: 5b                           	pop	ebx
   106c6: 5d                           	pop	ebp
   106c7: c3                           	ret
   106c8: cc                           	int3
   106c9: cc                           	int3
   106ca: cc                           	int3
   106cb: cc                           	int3
   106cc: cc                           	int3
   106cd: cc                           	int3
   106ce: cc                           	int3
   106cf: cc                           	int3

000106d0 <gz_encode>:
   106d0: 55                           	push	ebp
   106d1: 89 e5                        	mov	ebp, esp
   106d3: 53                           	push	ebx
   106d4: 57                           	push	edi
   106d5: 56                           	push	esi
   106d6: 83 ec 14                     	sub	esp, 0x14
   106d9: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   106dc: 31 c0                        	xor	eax, eax
   106de: 81 f9 00 10 00 00            	cmp	ecx, 0x1000
   106e4: 0f 87 0b 02 00 00            	ja	0x108f5 <gz_encode+0x225>
   106ea: 8b 7d 14                     	mov	edi, dword ptr [ebp + 0x14]
   106ed: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   106f0: c7 00 1f 8b 08 00            	mov	dword ptr [eax], 0x88b1f
   106f6: c7 40 04 00 00 00 00         	mov	dword ptr [eax + 0x4], 0x0
   106fd: c7 40 08 00 ff 00 00         	mov	dword ptr [eax + 0x8], 0xff00
   10704: 31 f6                        	xor	esi, esi
   10706: 57                           	push	edi
   10707: 50                           	push	eax
   10708: 51                           	push	ecx
   10709: ff 75 08                     	push	dword ptr [ebp + 0x8]
   1070c: e8 bf fd ff ff               	call	0x104d0 <gz_block>
   10711: 83 c4 10                     	add	esp, 0x10
   10714: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10717: 90                           	nop
   10718: 90                           	nop
   10719: 90                           	nop
   1071a: 90                           	nop
   1071b: 90                           	nop
   1071c: 90                           	nop
   1071d: 90                           	nop
   1071e: 90                           	nop
   1071f: 90                           	nop
   10720: 89 f1                        	mov	ecx, esi
   10722: d1 e9                        	shr	ecx
   10724: 89 f0                        	mov	eax, esi
   10726: 83 e0 01                     	and	eax, 0x1
   10729: f7 d8                        	neg	eax
   1072b: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10730: 31 c8                        	xor	eax, ecx
   10732: 89 c2                        	mov	edx, eax
   10734: d1 ea                        	shr	edx
   10736: 89 f1                        	mov	ecx, esi
   10738: c1 e1 1e                     	shl	ecx, 0x1e
   1073b: c1 f9 1f                     	sar	ecx, 0x1f
   1073e: 81 e1 20 83 b8 ed            	and	ecx, 0xedb88320
   10744: 31 d1                        	xor	ecx, edx
   10746: 89 f3                        	mov	ebx, esi
   10748: c1 e3 1d                     	shl	ebx, 0x1d
   1074b: c1 fb 1f                     	sar	ebx, 0x1f
   1074e: 81 e3 64 10 b7 1d            	and	ebx, 0x1db71064
   10754: 89 f2                        	mov	edx, esi
   10756: c1 e2 1c                     	shl	edx, 0x1c
   10759: c1 fa 1f                     	sar	edx, 0x1f
   1075c: 81 e2 c8 20 6e 3b            	and	edx, 0x3b6e20c8
   10762: 31 da                        	xor	edx, ebx
   10764: 89 f3                        	mov	ebx, esi
   10766: c1 e3 1b                     	shl	ebx, 0x1b
   10769: c1 fb 1f                     	sar	ebx, 0x1f
   1076c: 81 e3 90 41 dc 76            	and	ebx, 0x76dc4190
   10772: 89 cf                        	mov	edi, ecx
   10774: c1 ef 04                     	shr	edi, 0x4
   10777: 31 d7                        	xor	edi, edx
   10779: 89 f2                        	mov	edx, esi
   1077b: c1 e2 1a                     	shl	edx, 0x1a
   1077e: c1 fa 1f                     	sar	edx, 0x1f
   10781: 81 e2 20 83 b8 ed            	and	edx, 0xedb88320
   10787: 31 da                        	xor	edx, ebx
   10789: 8b 5d 14                     	mov	ebx, dword ptr [ebp + 0x14]
   1078c: 31 fa                        	xor	edx, edi
   1078e: c1 e0 1a                     	shl	eax, 0x1a
   10791: c1 f8 1f                     	sar	eax, 0x1f
   10794: 25 90 41 dc 76               	and	eax, 0x76dc4190
   10799: c1 e1 1a                     	shl	ecx, 0x1a
   1079c: c1 f9 1f                     	sar	ecx, 0x1f
   1079f: 81 e1 20 83 b8 ed            	and	ecx, 0xedb88320
   107a5: 31 c1                        	xor	ecx, eax
   107a7: c1 ea 02                     	shr	edx, 0x2
   107aa: 31 d1                        	xor	ecx, edx
   107ac: 89 0c b3                     	mov	dword ptr [ebx + 4*esi], ecx
   107af: 46                           	inc	esi
   107b0: 81 fe 00 01 00 00            	cmp	esi, 0x100
   107b6: 0f 85 64 ff ff ff            	jne	0x10720 <gz_encode+0x50>
   107bc: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   107bf: 8d 48 07                     	lea	ecx, [eax + 0x7]
   107c2: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   107c5: 85 d2                        	test	edx, edx
   107c7: 74 4a                        	je	0x10813 <gz_encode+0x143>
   107c9: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   107cc: be ff ff ff ff               	mov	esi, 0xffffffff
   107d1: 31 c0                        	xor	eax, eax
   107d3: 31 db                        	xor	ebx, ebx
   107d5: 90                           	nop
   107d6: 90                           	nop
   107d7: 90                           	nop
   107d8: 90                           	nop
   107d9: 90                           	nop
   107da: 90                           	nop
   107db: 90                           	nop
   107dc: 90                           	nop
   107dd: 90                           	nop
   107de: 90                           	nop
   107df: 90                           	nop
   107e0: 89 d9                        	mov	ecx, ebx
   107e2: 83 e1 fc                     	and	ecx, -0x4
   107e5: 89 d7                        	mov	edi, edx
   107e7: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   107ea: 8b 14 0a                     	mov	edx, dword ptr [edx + ecx]
   107ed: 89 c1                        	mov	ecx, eax
   107ef: 80 e1 18                     	and	cl, 0x18
   107f2: d3 ea                        	shr	edx, cl
   107f4: 31 f2                        	xor	edx, esi
   107f6: 0f b6 ca                     	movzx	ecx, dl
   107f9: 89 fa                        	mov	edx, edi
   107fb: c1 ee 08                     	shr	esi, 0x8
   107fe: 8b 7d 14                     	mov	edi, dword ptr [ebp + 0x14]
   10801: 33 34 8f                     	xor	esi, dword ptr [edi + 4*ecx]
   10804: 43                           	inc	ebx
   10805: 83 c0 08                     	add	eax, 0x8
   10808: 39 da                        	cmp	edx, ebx
   1080a: 75 d4                        	jne	0x107e0 <gz_encode+0x110>
   1080c: f7 d6                        	not	esi
   1080e: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   10811: eb 02                        	jmp	0x10815 <gz_encode+0x145>
   10813: 31 f6                        	xor	esi, esi
   10815: 89 cb                        	mov	ebx, ecx
   10817: 83 e3 f8                     	and	ebx, -0x8
   1081a: 0f b7 c6                     	movzx	eax, si
   1081d: 89 cf                        	mov	edi, ecx
   1081f: c1 ef 05                     	shr	edi, 0x5
   10822: 83 e1 18                     	and	ecx, 0x18
   10825: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   10828: 74 26                        	je	0x10850 <gz_encode+0x180>
   1082a: 89 c2                        	mov	edx, eax
   1082c: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   1082f: d3 e2                        	shl	edx, cl
   10831: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   10834: 09 14 b9                     	or	dword ptr [ecx + 4*edi], edx
   10837: 89 ca                        	mov	edx, ecx
   10839: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   1083c: 83 f9 11                     	cmp	ecx, 0x11
   1083f: 72 15                        	jb	0x10856 <gz_encode+0x186>
   10841: f6 d9                        	neg	cl
   10843: d3 e8                        	shr	eax, cl
   10845: 89 44 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], eax
   10849: b0 01                        	mov	al, 0x1
   1084b: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   1084e: eb 0d                        	jmp	0x1085d <gz_encode+0x18d>
   10850: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   10853: 89 04 ba                     	mov	dword ptr [edx + 4*edi], eax
   10856: c7 45 ec 00 00 00 00         	mov	dword ptr [ebp - 0x14], 0x0
   1085d: 89 5d e0                     	mov	dword ptr [ebp - 0x20], ebx
   10860: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   10863: c1 ee 10                     	shr	esi, 0x10
   10866: 89 cf                        	mov	edi, ecx
   10868: c1 ef 05                     	shr	edi, 0x5
   1086b: 83 e1 18                     	and	ecx, 0x18
   1086e: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10871: 74 1c                        	je	0x1088f <gz_encode+0x1bf>
   10873: 89 f2                        	mov	edx, esi
   10875: d3 e2                        	shl	edx, cl
   10877: 8b 5d 10                     	mov	ebx, dword ptr [ebp + 0x10]
   1087a: 09 14 bb                     	or	dword ptr [ebx + 4*edi], edx
   1087d: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   10880: 83 f9 11                     	cmp	ecx, 0x11
   10883: 72 0d                        	jb	0x10892 <gz_encode+0x1c2>
   10885: f6 d9                        	neg	cl
   10887: d3 ee                        	shr	esi, cl
   10889: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   1088d: eb 03                        	jmp	0x10892 <gz_encode+0x1c2>
   1088f: 89 34 ba                     	mov	dword ptr [edx + 4*edi], esi
   10892: 8d 78 27                     	lea	edi, [eax + 0x27]
   10895: c1 ef 05                     	shr	edi, 0x5
   10898: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   1089b: 85 c9                        	test	ecx, ecx
   1089d: 74 08                        	je	0x108a7 <gz_encode+0x1d7>
   1089f: 8b 34 ba                     	mov	esi, dword ptr [edx + 4*edi]
   108a2: 89 75 e8                     	mov	dword ptr [ebp - 0x18], esi
   108a5: eb 07                        	jmp	0x108ae <gz_encode+0x1de>
   108a7: c7 45 e8 00 00 00 00         	mov	dword ptr [ebp - 0x18], 0x0
   108ae: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   108b1: 89 de                        	mov	esi, ebx
   108b3: d3 e6                        	shl	esi, cl
   108b5: 0b 75 e8                     	or	esi, dword ptr [ebp - 0x18]
   108b8: 89 34 ba                     	mov	dword ptr [edx + 4*edi], esi
   108bb: 80 7d ec 00                  	cmp	byte ptr [ebp - 0x14], 0x0
   108bf: 74 08                        	je	0x108c9 <gz_encode+0x1f9>
   108c1: f6 d9                        	neg	cl
   108c3: d3 eb                        	shr	ebx, cl
   108c5: 89 5c ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], ebx
   108c9: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   108cc: 83 c6 30                     	add	esi, 0x30
   108cf: 89 f1                        	mov	ecx, esi
   108d1: c1 e9 05                     	shr	ecx, 0x5
   108d4: 83 e6 18                     	and	esi, 0x18
   108d7: 74 0f                        	je	0x108e8 <gz_encode+0x218>
   108d9: 83 fe 11                     	cmp	esi, 0x11
   108dc: 72 11                        	jb	0x108ef <gz_encode+0x21f>
   108de: c7 44 8a 04 00 00 00 00      	mov	dword ptr [edx + 4*ecx + 0x4], 0x0
   108e6: eb 07                        	jmp	0x108ef <gz_encode+0x21f>
   108e8: c7 04 8a 00 00 00 00         	mov	dword ptr [edx + 4*ecx], 0x0
   108ef: 83 c0 47                     	add	eax, 0x47
   108f2: c1 e8 03                     	shr	eax, 0x3
   108f5: 83 c4 14                     	add	esp, 0x14
   108f8: 5e                           	pop	esi
   108f9: 5f                           	pop	edi
   108fa: 5b                           	pop	ebx
   108fb: 5d                           	pop	ebp
   108fc: c3                           	ret
   108fd: cc                           	int3
   108fe: cc                           	int3
   108ff: cc                           	int3

00010900 <gz_unpack>:
   10900: 55                           	push	ebp
   10901: 89 e5                        	mov	ebp, esp
   10903: 53                           	push	ebx
   10904: 57                           	push	edi
   10905: 56                           	push	esi
   10906: 83 ec 1c                     	sub	esp, 0x1c
   10909: 31 c0                        	xor	eax, eax
   1090b: 83 7d 0c 54                  	cmp	dword ptr [ebp + 0xc], 0x54
   1090f: 0f 82 fc 03 00 00            	jb	0x10d11 <gz_unpack+0x411>
   10915: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10918: be 53 00 00 00               	mov	esi, 0x53
   1091d: 31 ff                        	xor	edi, edi
   1091f: eb 23                        	jmp	0x10944 <gz_unpack+0x44>
   10921: 90                           	nop
   10922: 90                           	nop
   10923: 90                           	nop
   10924: 90                           	nop
   10925: 90                           	nop
   10926: 90                           	nop
   10927: 90                           	nop
   10928: 90                           	nop
   10929: 90                           	nop
   1092a: 90                           	nop
   1092b: 90                           	nop
   1092c: 90                           	nop
   1092d: 90                           	nop
   1092e: 90                           	nop
   1092f: 90                           	nop
   10930: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10933: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10936: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10939: b8 00 00 00 00               	mov	eax, 0x0
   1093e: 0f 83 cd 03 00 00            	jae	0x10d11 <gz_unpack+0x411>
   10944: 89 f2                        	mov	edx, esi
   10946: c1 ea 05                     	shr	edx, 0x5
   10949: 89 f1                        	mov	ecx, esi
   1094b: 83 e1 1f                     	and	ecx, 0x1f
   1094e: 8b 04 93                     	mov	eax, dword ptr [ebx + 4*edx]
   10951: d3 e8                        	shr	eax, cl
   10953: 83 f9 18                     	cmp	ecx, 0x18
   10956: 72 0a                        	jb	0x10962 <gz_unpack+0x62>
   10958: 8b 54 93 04                  	mov	edx, dword ptr [ebx + 4*edx + 0x4]
   1095c: f6 d9                        	neg	cl
   1095e: d3 e2                        	shl	edx, cl
   10960: 09 d0                        	or	eax, edx
   10962: 25 ff 01 00 00               	and	eax, 0x1ff
   10967: 66 c1 c0 08                  	rol	ax, 0x8
   1096b: 89 c1                        	mov	ecx, eax
   1096d: c1 e1 04                     	shl	ecx, 0x4
   10970: c1 e8 04                     	shr	eax, 0x4
   10973: 25 00 0f 00 00               	and	eax, 0xf00
   10978: 09 c8                        	or	eax, ecx
   1097a: 89 c1                        	mov	ecx, eax
   1097c: 81 e1 10 33 00 00            	and	ecx, 0x3310
   10982: c1 e8 02                     	shr	eax, 0x2
   10985: 25 00 33 00 00               	and	eax, 0x3300
   1098a: 8d 04 88                     	lea	eax, [eax + 4*ecx]
   1098d: 89 c1                        	mov	ecx, eax
   1098f: 81 e1 40 55 00 00            	and	ecx, 0x5540
   10995: d1 e8                        	shr	eax
   10997: 25 00 55 00 00               	and	eax, 0x5500
   1099c: 8d 0c 48                     	lea	ecx, [eax + 2*ecx]
   1099f: 89 c8                        	mov	eax, ecx
   109a1: c1 e8 07                     	shr	eax, 0x7
   109a4: 81 f9 00 30 00 00            	cmp	ecx, 0x3000
   109aa: 89 7d f0                     	mov	dword ptr [ebp - 0x10], edi
   109ad: 72 11                        	jb	0x109c0 <gz_unpack+0xc0>
   109af: 89 f3                        	mov	ebx, esi
   109b1: 31 d2                        	xor	edx, edx
   109b3: eb 1b                        	jmp	0x109d0 <gz_unpack+0xd0>
   109b5: 90                           	nop
   109b6: 90                           	nop
   109b7: 90                           	nop
   109b8: 90                           	nop
   109b9: 90                           	nop
   109ba: 90                           	nop
   109bb: 90                           	nop
   109bc: 90                           	nop
   109bd: 90                           	nop
   109be: 90                           	nop
   109bf: 90                           	nop
   109c0: 89 ca                        	mov	edx, ecx
   109c2: c1 ea 09                     	shr	edx, 0x9
   109c5: 81 ca 00 01 00 00            	or	edx, 0x100
   109cb: 83 c6 07                     	add	esi, 0x7
   109ce: 89 f3                        	mov	ebx, esi
   109d0: 8d 70 a0                     	lea	esi, [eax - 0x60]
   109d3: 0f b7 f6                     	movzx	esi, si
   109d6: 89 cf                        	mov	edi, ecx
   109d8: c1 ef 08                     	shr	edi, 0x8
   109db: 81 fe 20 01 00 00            	cmp	esi, 0x120
   109e1: 72 2d                        	jb	0x10a10 <gz_unpack+0x110>
   109e3: 89 c6                        	mov	esi, eax
   109e5: 83 e6 f0                     	and	esi, -0x10
   109e8: 81 fe 80 01 00 00            	cmp	esi, 0x180
   109ee: 74 33                        	je	0x10a23 <gz_unpack+0x123>
   109f0: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   109f3: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   109f6: 81 f9 81 c7 00 00            	cmp	ecx, 0xc781
   109fc: 73 3b                        	jae	0x10a39 <gz_unpack+0x139>
   109fe: 81 fa 00 01 00 00            	cmp	edx, 0x100
   10a04: 75 49                        	jne	0x10a4f <gz_unpack+0x14f>
   10a06: e9 ef 02 00 00               	jmp	0x10cfa <gz_unpack+0x3fa>
   10a0b: 90                           	nop
   10a0c: 90                           	nop
   10a0d: 90                           	nop
   10a0e: 90                           	nop
   10a0f: 90                           	nop
   10a10: 8d 57 d0                     	lea	edx, [edi - 0x30]
   10a13: 83 c3 08                     	add	ebx, 0x8
   10a16: 89 c6                        	mov	esi, eax
   10a18: 83 e6 f0                     	and	esi, -0x10
   10a1b: 81 fe 80 01 00 00            	cmp	esi, 0x180
   10a21: 75 cd                        	jne	0x109f0 <gz_unpack+0xf0>
   10a23: 83 c7 58                     	add	edi, 0x58
   10a26: 83 c3 08                     	add	ebx, 0x8
   10a29: 89 fa                        	mov	edx, edi
   10a2b: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10a2e: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10a31: 81 f9 81 c7 00 00            	cmp	ecx, 0xc781
   10a37: 72 c5                        	jb	0x109fe <gz_unpack+0xfe>
   10a39: 05 00 ff ff ff               	add	eax, 0xffffff00
   10a3e: 83 c3 09                     	add	ebx, 0x9
   10a41: 89 c2                        	mov	edx, eax
   10a43: 81 fa 00 01 00 00            	cmp	edx, 0x100
   10a49: 0f 84 ab 02 00 00            	je	0x10cfa <gz_unpack+0x3fa>
   10a4f: 31 c0                        	xor	eax, eax
   10a51: 81 fa 1d 01 00 00            	cmp	edx, 0x11d
   10a57: 0f 87 b4 02 00 00            	ja	0x10d11 <gz_unpack+0x411>
   10a5d: 81 fa ff 00 00 00            	cmp	edx, 0xff
   10a63: 77 2b                        	ja	0x10a90 <gz_unpack+0x190>
   10a65: 39 7d 14                     	cmp	dword ptr [ebp + 0x14], edi
   10a68: 0f 86 a3 02 00 00            	jbe	0x10d11 <gz_unpack+0x411>
   10a6e: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   10a75: 89 c8                        	mov	eax, ecx
   10a77: c1 e8 05                     	shr	eax, 0x5
   10a7a: 83 e1 18                     	and	ecx, 0x18
   10a7d: 74 4e                        	je	0x10acd <gz_unpack+0x1cd>
   10a7f: 8b 3c 86                     	mov	edi, dword ptr [esi + 4*eax]
   10a82: eb 4b                        	jmp	0x10acf <gz_unpack+0x1cf>
   10a84: 90                           	nop
   10a85: 90                           	nop
   10a86: 90                           	nop
   10a87: 90                           	nop
   10a88: 90                           	nop
   10a89: 90                           	nop
   10a8a: 90                           	nop
   10a8b: 90                           	nop
   10a8c: 90                           	nop
   10a8d: 90                           	nop
   10a8e: 90                           	nop
   10a8f: 90                           	nop
   10a90: b8 02 01 00 00               	mov	eax, 0x102
   10a95: 81 fa 1d 01 00 00            	cmp	edx, 0x11d
   10a9b: 74 0e                        	je	0x10aab <gz_unpack+0x1ab>
   10a9d: 81 fa 08 01 00 00            	cmp	edx, 0x108
   10aa3: 77 4d                        	ja	0x10af2 <gz_unpack+0x1f2>
   10aa5: 8d 82 02 ff ff ff            	lea	eax, [edx - 0xfe]
   10aab: 81 fa 1d 01 00 00            	cmp	edx, 0x11d
   10ab1: 0f 85 ba 00 00 00            	jne	0x10b71 <gz_unpack+0x271>
   10ab7: 31 c9                        	xor	ecx, ecx
   10ab9: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10abc: 81 fa 09 01 00 00            	cmp	edx, 0x109
   10ac2: 0f 82 be 00 00 00            	jb	0x10b86 <gz_unpack+0x286>
   10ac8: e9 bb 00 00 00               	jmp	0x10b88 <gz_unpack+0x288>
   10acd: 31 ff                        	xor	edi, edi
   10acf: d3 e2                        	shl	edx, cl
   10ad1: 09 fa                        	or	edx, edi
   10ad3: 89 14 86                     	mov	dword ptr [esi + 4*eax], edx
   10ad6: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10ad9: 47                           	inc	edi
   10ada: 89 de                        	mov	esi, ebx
   10adc: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10adf: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10ae2: b8 00 00 00 00               	mov	eax, 0x0
   10ae7: 0f 82 57 fe ff ff            	jb	0x10944 <gz_unpack+0x44>
   10aed: e9 1f 02 00 00               	jmp	0x10d11 <gz_unpack+0x411>
   10af2: 8d ba ff fe ff ff            	lea	edi, [edx - 0x101]
   10af8: 89 f8                        	mov	eax, edi
   10afa: c1 e8 02                     	shr	eax, 0x2
   10afd: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10b00: 8d 48 ff                     	lea	ecx, [eax - 0x1]
   10b03: 83 e7 03                     	and	edi, 0x3
   10b06: 83 cf 04                     	or	edi, 0x4
   10b09: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10b0c: d3 e7                        	shl	edi, cl
   10b0e: 89 7d e8                     	mov	dword ptr [ebp - 0x18], edi
   10b11: 89 d9                        	mov	ecx, ebx
   10b13: 89 d8                        	mov	eax, ebx
   10b15: c1 e8 05                     	shr	eax, 0x5
   10b18: 83 e1 1f                     	and	ecx, 0x1f
   10b1b: 89 45 d8                     	mov	dword ptr [ebp - 0x28], eax
   10b1e: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10b21: 8b 04 87                     	mov	eax, dword ptr [edi + 4*eax]
   10b24: d3 e8                        	shr	eax, cl
   10b26: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10b29: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   10b2c: 89 4d dc                     	mov	dword ptr [ebp - 0x24], ecx
   10b2f: 8d 44 08 ff                  	lea	eax, [eax + ecx - 0x1]
   10b33: 83 f8 21                     	cmp	eax, 0x21
   10b36: 72 14                        	jb	0x10b4c <gz_unpack+0x24c>
   10b38: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   10b3b: 8b 4d d8                     	mov	ecx, dword ptr [ebp - 0x28]
   10b3e: 8b 44 88 04                  	mov	eax, dword ptr [eax + 4*ecx + 0x4]
   10b42: 8b 4d dc                     	mov	ecx, dword ptr [ebp - 0x24]
   10b45: f6 d9                        	neg	cl
   10b47: d3 e0                        	shl	eax, cl
   10b49: 01 45 e4                     	add	dword ptr [ebp - 0x1c], eax
   10b4c: b8 ff ff ff ff               	mov	eax, 0xffffffff
   10b51: 8b 4d ec                     	mov	ecx, dword ptr [ebp - 0x14]
   10b54: d3 e0                        	shl	eax, cl
   10b56: f7 d0                        	not	eax
   10b58: 23 45 e4                     	and	eax, dword ptr [ebp - 0x1c]
   10b5b: 8b 4d e8                     	mov	ecx, dword ptr [ebp - 0x18]
   10b5e: 8d 44 01 03                  	lea	eax, [ecx + eax + 0x3]
   10b62: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10b65: 81 fa 1d 01 00 00            	cmp	edx, 0x11d
   10b6b: 0f 84 46 ff ff ff            	je	0x10ab7 <gz_unpack+0x1b7>
   10b71: 8d 8a ff fe ff ff            	lea	ecx, [edx - 0x101]
   10b77: c1 e9 02                     	shr	ecx, 0x2
   10b7a: 49                           	dec	ecx
   10b7b: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10b7e: 81 fa 09 01 00 00            	cmp	edx, 0x109
   10b84: 73 02                        	jae	0x10b88 <gz_unpack+0x288>
   10b86: 31 c9                        	xor	ecx, ecx
   10b88: 01 d9                        	add	ecx, ebx
   10b8a: 89 ca                        	mov	edx, ecx
   10b8c: c1 ea 05                     	shr	edx, 0x5
   10b8f: 89 4d e8                     	mov	dword ptr [ebp - 0x18], ecx
   10b92: 83 e1 1f                     	and	ecx, 0x1f
   10b95: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10b98: 8b 04 93                     	mov	eax, dword ptr [ebx + 4*edx]
   10b9b: d3 e8                        	shr	eax, cl
   10b9d: 83 f9 1c                     	cmp	ecx, 0x1c
   10ba0: 72 0a                        	jb	0x10bac <gz_unpack+0x2ac>
   10ba2: 8b 54 93 04                  	mov	edx, dword ptr [ebx + 4*edx + 0x4]
   10ba6: f6 d9                        	neg	cl
   10ba8: d3 e2                        	shl	edx, cl
   10baa: 09 d0                        	or	eax, edx
   10bac: 83 e0 1f                     	and	eax, 0x1f
   10baf: 66 c1 c0 08                  	rol	ax, 0x8
   10bb3: 89 c2                        	mov	edx, eax
   10bb5: c1 e2 04                     	shl	edx, 0x4
   10bb8: 89 c1                        	mov	ecx, eax
   10bba: c1 e9 04                     	shr	ecx, 0x4
   10bbd: 81 e1 00 01 00 00            	and	ecx, 0x100
   10bc3: 09 d1                        	or	ecx, edx
   10bc5: c1 e1 02                     	shl	ecx, 0x2
   10bc8: c1 e0 02                     	shl	eax, 0x2
   10bcb: 25 00 30 00 00               	and	eax, 0x3000
   10bd0: 09 c8                        	or	eax, ecx
   10bd2: 89 c1                        	mov	ecx, eax
   10bd4: 81 e1 40 55 00 00            	and	ecx, 0x5540
   10bda: d1 e8                        	shr	eax
   10bdc: 25 40 55 00 00               	and	eax, 0x5540
   10be1: 8d 1c 48                     	lea	ebx, [eax + 2*ecx]
   10be4: 31 c0                        	xor	eax, eax
   10be6: 81 fb 00 e8 00 00            	cmp	ebx, 0xe800
   10bec: 0f 87 1f 01 00 00            	ja	0x10d11 <gz_unpack+0x411>
   10bf2: 89 d9                        	mov	ecx, ebx
   10bf4: c1 eb 0b                     	shr	ebx, 0xb
   10bf7: 8b 55 e8                     	mov	edx, dword ptr [ebp - 0x18]
   10bfa: 83 c2 05                     	add	edx, 0x5
   10bfd: 0f b7 c9                     	movzx	ecx, cx
   10c00: 81 f9 01 18 00 00            	cmp	ecx, 0x1801
   10c06: 89 55 e8                     	mov	dword ptr [ebp - 0x18], edx
   10c09: 72 65                        	jb	0x10c70 <gz_unpack+0x370>
   10c0b: 89 de                        	mov	esi, ebx
   10c0d: d1 ee                        	shr	esi
   10c0f: 8d 4e ff                     	lea	ecx, [esi - 0x1]
   10c12: 83 e3 01                     	and	ebx, 0x1
   10c15: 83 cb 02                     	or	ebx, 0x2
   10c18: 89 4d e0                     	mov	dword ptr [ebp - 0x20], ecx
   10c1b: d3 e3                        	shl	ebx, cl
   10c1d: 89 5d ec                     	mov	dword ptr [ebp - 0x14], ebx
   10c20: 89 d7                        	mov	edi, edx
   10c22: c1 ef 05                     	shr	edi, 0x5
   10c25: 89 d1                        	mov	ecx, edx
   10c27: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10c2a: 83 e1 1f                     	and	ecx, 0x1f
   10c2d: 8b 1c ba                     	mov	ebx, dword ptr [edx + 4*edi]
   10c30: d3 eb                        	shr	ebx, cl
   10c32: 8d 74 0e ff                  	lea	esi, [esi + ecx - 0x1]
   10c36: 83 fe 21                     	cmp	esi, 0x21
   10c39: 72 0a                        	jb	0x10c45 <gz_unpack+0x345>
   10c3b: 8b 54 ba 04                  	mov	edx, dword ptr [edx + 4*edi + 0x4]
   10c3f: f6 d9                        	neg	cl
   10c41: d3 e2                        	shl	edx, cl
   10c43: 09 d3                        	or	ebx, edx
   10c45: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10c48: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10c4b: ba ff ff ff ff               	mov	edx, 0xffffffff
   10c50: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   10c53: d3 e2                        	shl	edx, cl
   10c55: f7 d2                        	not	edx
   10c57: 21 da                        	and	edx, ebx
   10c59: 01 55 ec                     	add	dword ptr [ebp - 0x14], edx
   10c5c: 01 4d e8                     	add	dword ptr [ebp - 0x18], ecx
   10c5f: eb 12                        	jmp	0x10c73 <gz_unpack+0x373>
   10c61: 90                           	nop
   10c62: 90                           	nop
   10c63: 90                           	nop
   10c64: 90                           	nop
   10c65: 90                           	nop
   10c66: 90                           	nop
   10c67: 90                           	nop
   10c68: 90                           	nop
   10c69: 90                           	nop
   10c6a: 90                           	nop
   10c6b: 90                           	nop
   10c6c: 90                           	nop
   10c6d: 90                           	nop
   10c6e: 90                           	nop
   10c6f: 90                           	nop
   10c70: 89 5d ec                     	mov	dword ptr [ebp - 0x14], ebx
   10c73: 8b 4d 14                     	mov	ecx, dword ptr [ebp + 0x14]
   10c76: 29 f9                        	sub	ecx, edi
   10c78: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   10c7b: 39 ca                        	cmp	edx, ecx
   10c7d: 0f 87 8e 00 00 00            	ja	0x10d11 <gz_unpack+0x411>
   10c83: 89 d1                        	mov	ecx, edx
   10c85: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10c88: 39 fa                        	cmp	edx, edi
   10c8a: 0f 83 81 00 00 00            	jae	0x10d11 <gz_unpack+0x411>
   10c90: f7 d2                        	not	edx
   10c92: 8d 04 fd 00 00 00 00         	lea	eax, [8*edi]
   10c99: 8d 1c d5 00 00 00 00         	lea	ebx, [8*edx]
   10ca0: 89 5d e0                     	mov	dword ptr [ebp - 0x20], ebx
   10ca3: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10ca6: eb 26                        	jmp	0x10cce <gz_unpack+0x3ce>
   10ca8: 90                           	nop
   10ca9: 90                           	nop
   10caa: 90                           	nop
   10cab: 90                           	nop
   10cac: 90                           	nop
   10cad: 90                           	nop
   10cae: 90                           	nop
   10caf: 90                           	nop
   10cb0: 8b 3c 96                     	mov	edi, dword ptr [esi + 4*edx]
   10cb3: d3 e3                        	shl	ebx, cl
   10cb5: 09 fb                        	or	ebx, edi
   10cb7: 89 1c 96                     	mov	dword ptr [esi + 4*edx], ebx
   10cba: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10cbd: 47                           	inc	edi
   10cbe: 83 c0 08                     	add	eax, 0x8
   10cc1: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   10cc4: 49                           	dec	ecx
   10cc5: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10cc8: 0f 84 62 fc ff ff            	je	0x10930 <gz_unpack+0x30>
   10cce: 89 4d e4                     	mov	dword ptr [ebp - 0x1c], ecx
   10cd1: 89 7d f0                     	mov	dword ptr [ebp - 0x10], edi
   10cd4: 8d 0c 3a                     	lea	ecx, [edx + edi]
   10cd7: 83 e1 fc                     	and	ecx, -0x4
   10cda: 8b 14 0e                     	mov	edx, dword ptr [esi + ecx]
   10cdd: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   10ce0: 01 c1                        	add	ecx, eax
   10ce2: 80 e1 18                     	and	cl, 0x18
   10ce5: d3 ea                        	shr	edx, cl
   10ce7: 0f b6 da                     	movzx	ebx, dl
   10cea: 89 c2                        	mov	edx, eax
   10cec: c1 ea 05                     	shr	edx, 0x5
   10cef: 89 c1                        	mov	ecx, eax
   10cf1: 83 e1 18                     	and	ecx, 0x18
   10cf4: 75 ba                        	jne	0x10cb0 <gz_unpack+0x3b0>
   10cf6: 31 ff                        	xor	edi, edi
   10cf8: eb b9                        	jmp	0x10cb3 <gz_unpack+0x3b3>
   10cfa: 39 7d 14                     	cmp	dword ptr [ebp + 0x14], edi
   10cfd: 0f 94 c0                     	sete	al
   10d00: 83 c3 07                     	add	ebx, 0x7
   10d03: 33 5d 0c                     	xor	ebx, dword ptr [ebp + 0xc]
   10d06: 83 fb 08                     	cmp	ebx, 0x8
   10d09: 0f 92 c1                     	setb	cl
   10d0c: 20 c1                        	and	cl, al
   10d0e: 0f b6 c1                     	movzx	eax, cl
   10d11: 83 c4 1c                     	add	esp, 0x1c
   10d14: 5e                           	pop	esi
   10d15: 5f                           	pop	edi
   10d16: 5b                           	pop	ebx
   10d17: 5d                           	pop	ebp
   10d18: c3                           	ret
   10d19: cc                           	int3
   10d1a: cc                           	int3
   10d1b: cc                           	int3
   10d1c: cc                           	int3
   10d1d: cc                           	int3
   10d1e: cc                           	int3
   10d1f: cc                           	int3

00010d20 <gz_decode>:
   10d20: 55                           	push	ebp
   10d21: 89 e5                        	mov	ebp, esp
   10d23: 53                           	push	ebx
   10d24: 57                           	push	edi
   10d25: 56                           	push	esi
   10d26: 83 ec 0c                     	sub	esp, 0xc
   10d29: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10d2c: 8d 88 ff df ff ff            	lea	ecx, [eax - 0x2001]
   10d32: 31 db                        	xor	ebx, ebx
   10d34: 81 f9 13 e0 ff ff            	cmp	ecx, 0xffffe013
   10d3a: 73 0a                        	jae	0x10d46 <gz_decode+0x26>
   10d3c: 89 d8                        	mov	eax, ebx
   10d3e: 83 c4 0c                     	add	esp, 0xc
   10d41: 5e                           	pop	esi
   10d42: 5f                           	pop	edi
   10d43: 5b                           	pop	ebx
   10d44: 5d                           	pop	ebp
   10d45: c3                           	ret
   10d46: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10d49: 81 3f 1f 8b 08 00            	cmp	dword ptr [edi], 0x88b1f
   10d4f: 75 eb                        	jne	0x10d3c <gz_decode+0x1c>
   10d51: b9 00 00 07 00               	mov	ecx, 0x70000
   10d56: 23 4f 08                     	and	ecx, dword ptr [edi + 0x8]
   10d59: 81 f9 00 00 03 00            	cmp	ecx, 0x30000
   10d5f: 75 db                        	jne	0x10d3c <gz_decode+0x1c>
   10d61: 8d 0c c5 00 00 00 00         	lea	ecx, [8*eax]
   10d68: 8d 34 c5 e0 ff ff ff         	lea	esi, [8*eax - 0x20]
   10d6f: c1 ee 05                     	shr	esi, 0x5
   10d72: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   10d75: 83 e1 18                     	and	ecx, 0x18
   10d78: 8b 14 b7                     	mov	edx, dword ptr [edi + 4*esi]
   10d7b: d3 ea                        	shr	edx, cl
   10d7d: 83 f9 11                     	cmp	ecx, 0x11
   10d80: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10d83: 72 0a                        	jb	0x10d8f <gz_decode+0x6f>
   10d85: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10d89: f6 d9                        	neg	cl
   10d8b: d3 e6                        	shl	esi, cl
   10d8d: 09 f2                        	or	edx, esi
   10d8f: 0f b7 ca                     	movzx	ecx, dx
   10d92: 89 4d e8                     	mov	dword ptr [ebp - 0x18], ecx
   10d95: 8d 0c c5 00 00 00 00         	lea	ecx, [8*eax]
   10d9c: 83 c1 f0                     	add	ecx, -0x10
   10d9f: 89 ce                        	mov	esi, ecx
   10da1: c1 ee 05                     	shr	esi, 0x5
   10da4: 83 e1 18                     	and	ecx, 0x18
   10da7: 8b 14 b7                     	mov	edx, dword ptr [edi + 4*esi]
   10daa: d3 ea                        	shr	edx, cl
   10dac: 83 f9 11                     	cmp	ecx, 0x11
   10daf: 72 0a                        	jb	0x10dbb <gz_decode+0x9b>
   10db1: 8b 74 b7 04                  	mov	esi, dword ptr [edi + 4*esi + 0x4]
   10db5: f6 d9                        	neg	cl
   10db7: d3 e6                        	shl	esi, cl
   10db9: 09 f2                        	or	edx, esi
   10dbb: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10dbe: 81 fe 00 10 00 00            	cmp	esi, 0x1000
   10dc4: 0f 87 72 ff ff ff            	ja	0x10d3c <gz_decode+0x1c>
   10dca: 0f b7 ca                     	movzx	ecx, dx
   10dcd: 85 c9                        	test	ecx, ecx
   10dcf: 0f 85 67 ff ff ff            	jne	0x10d3c <gz_decode+0x1c>
   10dd5: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   10dd8: 89 fa                        	mov	edx, edi
   10dda: 8d 3c c5 c0 ff ff ff         	lea	edi, [8*eax - 0x40]
   10de1: 56                           	push	esi
   10de2: 89 d6                        	mov	esi, edx
   10de4: 51                           	push	ecx
   10de5: 57                           	push	edi
   10de6: 52                           	push	edx
   10de7: e8 14 fb ff ff               	call	0x10900 <gz_unpack>
   10dec: 83 c4 10                     	add	esp, 0x10
   10def: 85 c0                        	test	eax, eax
   10df1: 0f 84 45 ff ff ff            	je	0x10d3c <gz_decode+0x1c>
   10df7: c1 ef 05                     	shr	edi, 0x5
   10dfa: 8b 1c be                     	mov	ebx, dword ptr [esi + 4*edi]
   10dfd: 8b 4d ec                     	mov	ecx, dword ptr [ebp - 0x14]
   10e00: d3 eb                        	shr	ebx, cl
   10e02: 83 f9 11                     	cmp	ecx, 0x11
   10e05: 72 0a                        	jb	0x10e11 <gz_decode+0xf1>
   10e07: 8b 44 be 04                  	mov	eax, dword ptr [esi + 4*edi + 0x4]
   10e0b: f6 d9                        	neg	cl
   10e0d: d3 e0                        	shl	eax, cl
   10e0f: 09 c3                        	or	ebx, eax
   10e11: 8b 4d f0                     	mov	ecx, dword ptr [ebp - 0x10]
   10e14: 83 c1 d0                     	add	ecx, -0x30
   10e17: 89 c8                        	mov	eax, ecx
   10e19: c1 e8 05                     	shr	eax, 0x5
   10e1c: 83 e1 18                     	and	ecx, 0x18
   10e1f: 8b 14 86                     	mov	edx, dword ptr [esi + 4*eax]
   10e22: d3 ea                        	shr	edx, cl
   10e24: 83 f9 11                     	cmp	ecx, 0x11
   10e27: 72 0a                        	jb	0x10e33 <gz_decode+0x113>
   10e29: 8b 44 86 04                  	mov	eax, dword ptr [esi + 4*eax + 0x4]
   10e2d: f6 d9                        	neg	cl
   10e2f: d3 e0                        	shl	eax, cl
   10e31: 09 c2                        	or	edx, eax
   10e33: 89 55 f0                     	mov	dword ptr [ebp - 0x10], edx
   10e36: 0f b7 c3                     	movzx	eax, bx
   10e39: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10e3c: 31 f6                        	xor	esi, esi
   10e3e: 90                           	nop
   10e3f: 90                           	nop
   10e40: 89 f0                        	mov	eax, esi
   10e42: d1 e8                        	shr	eax
   10e44: 89 f3                        	mov	ebx, esi
   10e46: 83 e3 01                     	and	ebx, 0x1
   10e49: f7 db                        	neg	ebx
   10e4b: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10e51: 31 c3                        	xor	ebx, eax
   10e53: 89 d8                        	mov	eax, ebx
   10e55: d1 e8                        	shr	eax
   10e57: 89 f7                        	mov	edi, esi
   10e59: c1 e7 1e                     	shl	edi, 0x1e
   10e5c: c1 ff 1f                     	sar	edi, 0x1f
   10e5f: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   10e65: 31 c7                        	xor	edi, eax
   10e67: 89 f1                        	mov	ecx, esi
   10e69: c1 e1 1d                     	shl	ecx, 0x1d
   10e6c: c1 f9 1f                     	sar	ecx, 0x1f
   10e6f: 81 e1 64 10 b7 1d            	and	ecx, 0x1db71064
   10e75: 89 f0                        	mov	eax, esi
   10e77: c1 e0 1c                     	shl	eax, 0x1c
   10e7a: c1 f8 1f                     	sar	eax, 0x1f
   10e7d: 25 c8 20 6e 3b               	and	eax, 0x3b6e20c8
   10e82: 31 c8                        	xor	eax, ecx
   10e84: 89 f1                        	mov	ecx, esi
   10e86: c1 e1 1b                     	shl	ecx, 0x1b
   10e89: c1 f9 1f                     	sar	ecx, 0x1f
   10e8c: 81 e1 90 41 dc 76            	and	ecx, 0x76dc4190
   10e92: 89 fa                        	mov	edx, edi
   10e94: c1 ea 04                     	shr	edx, 0x4
   10e97: 31 c2                        	xor	edx, eax
   10e99: 89 f0                        	mov	eax, esi
   10e9b: c1 e0 1a                     	shl	eax, 0x1a
   10e9e: c1 f8 1f                     	sar	eax, 0x1f
   10ea1: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10ea6: 31 c8                        	xor	eax, ecx
   10ea8: 8b 4d 14                     	mov	ecx, dword ptr [ebp + 0x14]
   10eab: 31 d0                        	xor	eax, edx
   10ead: c1 e3 1a                     	shl	ebx, 0x1a
   10eb0: c1 fb 1f                     	sar	ebx, 0x1f
   10eb3: 81 e3 90 41 dc 76            	and	ebx, 0x76dc4190
   10eb9: c1 e7 1a                     	shl	edi, 0x1a
   10ebc: c1 ff 1f                     	sar	edi, 0x1f
   10ebf: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   10ec5: 31 df                        	xor	edi, ebx
   10ec7: c1 e8 02                     	shr	eax, 0x2
   10eca: 31 c7                        	xor	edi, eax
   10ecc: 89 3c b1                     	mov	dword ptr [ecx + 4*esi], edi
   10ecf: 46                           	inc	esi
   10ed0: 81 fe 00 01 00 00            	cmp	esi, 0x100
   10ed6: 0f 85 64 ff ff ff            	jne	0x10e40 <gz_decode+0x120>
   10edc: 8b 45 f0                     	mov	eax, dword ptr [ebp - 0x10]
   10edf: c1 e0 10                     	shl	eax, 0x10
   10ee2: 03 45 ec                     	add	eax, dword ptr [ebp - 0x14]
   10ee5: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10ee8: 85 f6                        	test	esi, esi
   10eea: 74 43                        	je	0x10f2f <gz_decode+0x20f>
   10eec: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   10eef: bf ff ff ff ff               	mov	edi, 0xffffffff
   10ef4: 31 db                        	xor	ebx, ebx
   10ef6: 31 c0                        	xor	eax, eax
   10ef8: 90                           	nop
   10ef9: 90                           	nop
   10efa: 90                           	nop
   10efb: 90                           	nop
   10efc: 90                           	nop
   10efd: 90                           	nop
   10efe: 90                           	nop
   10eff: 90                           	nop
   10f00: 89 c1                        	mov	ecx, eax
   10f02: 83 e1 fc                     	and	ecx, -0x4
   10f05: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   10f08: 8b 14 0a                     	mov	edx, dword ptr [edx + ecx]
   10f0b: 89 d9                        	mov	ecx, ebx
   10f0d: 80 e1 18                     	and	cl, 0x18
   10f10: d3 ea                        	shr	edx, cl
   10f12: 31 fa                        	xor	edx, edi
   10f14: 0f b6 ca                     	movzx	ecx, dl
   10f17: c1 ef 08                     	shr	edi, 0x8
   10f1a: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10f1d: 33 3c 8a                     	xor	edi, dword ptr [edx + 4*ecx]
   10f20: 40                           	inc	eax
   10f21: 83 c3 08                     	add	ebx, 0x8
   10f24: 39 c6                        	cmp	esi, eax
   10f26: 75 d8                        	jne	0x10f00 <gz_decode+0x1e0>
   10f28: f7 d7                        	not	edi
   10f2a: 8b 45 f0                     	mov	eax, dword ptr [ebp - 0x10]
   10f2d: eb 02                        	jmp	0x10f31 <gz_decode+0x211>
   10f2f: 31 ff                        	xor	edi, edi
   10f31: 31 db                        	xor	ebx, ebx
   10f33: 39 c7                        	cmp	edi, eax
   10f35: 0f 94 c3                     	sete	bl
   10f38: e9 ff fd ff ff               	jmp	0x10d3c <gz_decode+0x1c>
