
build/x86/pentium-gcc:	file format elf32-i386

Disassembly of section .text:

00010000 <gz_symbol>:
   10000: 55                           	push	ebp
   10001: 89 e5                        	mov	ebp, esp
   10003: 56                           	push	esi
   10004: 53                           	push	ebx
   10005: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   10008: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1000b: c1 eb 05                     	shr	ebx, 0x5
   1000e: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   10011: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10014: 83 e1 1f                     	and	ecx, 0x1f
   10017: 8d 34 98                     	lea	esi, [eax + 4*ebx]
   1001a: 81 fa 8f 00 00 00            	cmp	edx, 0x8f
   10020: 0f 86 f2 00 00 00            	jbe	0x10118 <gz_symbol+0x118>
   10026: 81 fa ff 00 00 00            	cmp	edx, 0xff
   1002c: 0f 86 3e 01 00 00            	jbe	0x10170 <gz_symbol+0x170>
   10032: 81 fa 17 01 00 00            	cmp	edx, 0x117
   10038: 76 76                        	jbe	0x100b0 <gz_symbol+0xb0>
   1003a: 83 ea 58                     	sub	edx, 0x58
   1003d: 8d 04 12                     	lea	eax, [edx + edx]
   10040: d1 ea                        	shr	edx
   10042: 25 aa aa 00 00               	and	eax, 0xaaaa
   10047: 81 e2 55 55 00 00            	and	edx, 0x5555
   1004d: 09 c2                        	or	edx, eax
   1004f: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   10056: c1 ea 02                     	shr	edx, 0x2
   10059: 25 cc cc 00 00               	and	eax, 0xcccc
   1005e: 81 e2 33 33 00 00            	and	edx, 0x3333
   10064: 09 c2                        	or	edx, eax
   10066: 89 d0                        	mov	eax, edx
   10068: c1 e0 04                     	shl	eax, 0x4
   1006b: c1 ea 04                     	shr	edx, 0x4
   1006e: 25 f0 f0 00 00               	and	eax, 0xf0f0
   10073: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   10079: 09 c2                        	or	edx, eax
   1007b: 81 e2 ff 00 00 00            	and	edx, 0xff
   10081: 85 c9                        	test	ecx, ecx
   10083: 0f 84 d2 00 00 00            	je	0x1015b <gz_symbol+0x15b>
   10089: 89 d0                        	mov	eax, edx
   1008b: d3 e0                        	shl	eax, cl
   1008d: 09 06                        	or	dword ptr [esi], eax
   1008f: 8d 71 08                     	lea	esi, [ecx + 0x8]
   10092: 83 fe 20                     	cmp	esi, 0x20
   10095: 76 0b                        	jbe	0x100a2 <gz_symbol+0xa2>
   10097: f7 d9                        	neg	ecx
   10099: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1009c: d3 ea                        	shr	edx, cl
   1009e: 89 54 98 04                  	mov	dword ptr [eax + 4*ebx + 0x4], edx
   100a2: 5b                           	pop	ebx
   100a3: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   100a6: 5e                           	pop	esi
   100a7: 83 c0 08                     	add	eax, 0x8
   100aa: 5d                           	pop	ebp
   100ab: c3                           	ret
   100ac: 90                           	nop
   100ad: 90                           	nop
   100ae: 90                           	nop
   100af: 90                           	nop
   100b0: 81 ea 00 01 00 00            	sub	edx, 0x100
   100b6: 8d 04 12                     	lea	eax, [edx + edx]
   100b9: d1 ea                        	shr	edx
   100bb: 25 aa aa 00 00               	and	eax, 0xaaaa
   100c0: 81 e2 55 55 00 00            	and	edx, 0x5555
   100c6: 09 c2                        	or	edx, eax
   100c8: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   100cf: c1 ea 02                     	shr	edx, 0x2
   100d2: 25 cc cc 00 00               	and	eax, 0xcccc
   100d7: 81 e2 33 33 00 00            	and	edx, 0x3333
   100dd: 09 c2                        	or	edx, eax
   100df: 89 d0                        	mov	eax, edx
   100e1: c1 e0 04                     	shl	eax, 0x4
   100e4: c1 ea 04                     	shr	edx, 0x4
   100e7: 25 f0 f0 00 00               	and	eax, 0xf0f0
   100ec: 09 c2                        	or	edx, eax
   100ee: d1 ea                        	shr	edx
   100f0: 85 c9                        	test	ecx, ecx
   100f2: 74 74                        	je	0x10168 <gz_symbol+0x168>
   100f4: 89 d0                        	mov	eax, edx
   100f6: d3 e0                        	shl	eax, cl
   100f8: 09 06                        	or	dword ptr [esi], eax
   100fa: 8d 71 07                     	lea	esi, [ecx + 0x7]
   100fd: 83 fe 20                     	cmp	esi, 0x20
   10100: 76 0b                        	jbe	0x1010d <gz_symbol+0x10d>
   10102: f7 d9                        	neg	ecx
   10104: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   10107: d3 ea                        	shr	edx, cl
   10109: 89 54 98 04                  	mov	dword ptr [eax + 4*ebx + 0x4], edx
   1010d: 5b                           	pop	ebx
   1010e: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10111: 5e                           	pop	esi
   10112: 83 c0 07                     	add	eax, 0x7
   10115: 5d                           	pop	ebp
   10116: c3                           	ret
   10117: 90                           	nop
   10118: 83 c2 30                     	add	edx, 0x30
   1011b: 8d 04 12                     	lea	eax, [edx + edx]
   1011e: d1 ea                        	shr	edx
   10120: 25 aa aa 00 00               	and	eax, 0xaaaa
   10125: 81 e2 55 55 00 00            	and	edx, 0x5555
   1012b: 09 c2                        	or	edx, eax
   1012d: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   10134: c1 ea 02                     	shr	edx, 0x2
   10137: 25 cc cc 00 00               	and	eax, 0xcccc
   1013c: 81 e2 33 33 00 00            	and	edx, 0x3333
   10142: 09 c2                        	or	edx, eax
   10144: 89 d0                        	mov	eax, edx
   10146: c1 e0 04                     	shl	eax, 0x4
   10149: c1 ea 04                     	shr	edx, 0x4
   1014c: 25 f0 f0 00 00               	and	eax, 0xf0f0
   10151: 09 c2                        	or	edx, eax
   10153: 85 c9                        	test	ecx, ecx
   10155: 0f 85 2e ff ff ff            	jne	0x10089 <gz_symbol+0x89>
   1015b: 89 16                        	mov	dword ptr [esi], edx
   1015d: e9 40 ff ff ff               	jmp	0x100a2 <gz_symbol+0xa2>
   10162: 90                           	nop
   10163: 90                           	nop
   10164: 90                           	nop
   10165: 90                           	nop
   10166: 90                           	nop
   10167: 90                           	nop
   10168: 89 16                        	mov	dword ptr [esi], edx
   1016a: eb a1                        	jmp	0x1010d <gz_symbol+0x10d>
   1016c: 90                           	nop
   1016d: 90                           	nop
   1016e: 90                           	nop
   1016f: 90                           	nop
   10170: 81 c2 00 01 00 00            	add	edx, 0x100
   10176: 8d 04 12                     	lea	eax, [edx + edx]
   10179: d1 ea                        	shr	edx
   1017b: 25 aa aa 00 00               	and	eax, 0xaaaa
   10180: 81 e2 55 55 00 00            	and	edx, 0x5555
   10186: 09 c2                        	or	edx, eax
   10188: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   1018f: c1 ea 02                     	shr	edx, 0x2
   10192: 25 cc cc 00 00               	and	eax, 0xcccc
   10197: 81 e2 33 33 00 00            	and	edx, 0x3333
   1019d: 09 c2                        	or	edx, eax
   1019f: 89 d0                        	mov	eax, edx
   101a1: c1 e0 04                     	shl	eax, 0x4
   101a4: c1 ea 04                     	shr	edx, 0x4
   101a7: 25 f0 f0 00 00               	and	eax, 0xf0f0
   101ac: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   101b2: 09 c2                        	or	edx, eax
   101b4: 01 d2                        	add	edx, edx
   101b6: 81 e2 ff 01 00 00            	and	edx, 0x1ff
   101bc: 83 ca 01                     	or	edx, 0x1
   101bf: 85 c9                        	test	ecx, ecx
   101c1: 75 0d                        	jne	0x101d0 <gz_symbol+0x1d0>
   101c3: 89 16                        	mov	dword ptr [esi], edx
   101c5: 5b                           	pop	ebx
   101c6: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   101c9: 5e                           	pop	esi
   101ca: 83 c0 09                     	add	eax, 0x9
   101cd: 5d                           	pop	ebp
   101ce: c3                           	ret
   101cf: 90                           	nop
   101d0: 89 d0                        	mov	eax, edx
   101d2: d3 e0                        	shl	eax, cl
   101d4: 09 06                        	or	dword ptr [esi], eax
   101d6: 8d 71 09                     	lea	esi, [ecx + 0x9]
   101d9: 83 fe 20                     	cmp	esi, 0x20
   101dc: 76 e7                        	jbe	0x101c5 <gz_symbol+0x1c5>
   101de: f7 d9                        	neg	ecx
   101e0: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   101e3: d3 ea                        	shr	edx, cl
   101e5: 89 54 98 04                  	mov	dword ptr [eax + 4*ebx + 0x4], edx
   101e9: eb da                        	jmp	0x101c5 <gz_symbol+0x1c5>
   101eb: cc                           	int3
   101ec: cc                           	int3
   101ed: cc                           	int3
   101ee: cc                           	int3
   101ef: cc                           	int3

000101f0 <gz_length>:
   101f0: 55                           	push	ebp
   101f1: 89 e5                        	mov	ebp, esp
   101f3: 83 ec 28                     	sub	esp, 0x28
   101f6: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   101f9: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   101fc: 3d 02 01 00 00               	cmp	eax, 0x102
   10201: 0f 84 19 01 00 00            	je	0x10320 <gz_length+0x130>
   10207: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   1020a: 8d 78 fd                     	lea	edi, [eax - 0x3]
   1020d: 83 ff 07                     	cmp	edi, 0x7
   10210: 0f 86 ba 00 00 00            	jbe	0x102d0 <gz_length+0xe0>
   10216: 89 f8                        	mov	eax, edi
   10218: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   1021b: d1 e8                        	shr	eax
   1021d: bb 01 00 00 00               	mov	ebx, 0x1
   10222: be 01 00 00 00               	mov	esi, 0x1
   10227: ba 04 00 00 00               	mov	edx, 0x4
   1022c: 83 ff 0f                     	cmp	edi, 0xf
   1022f: 76 22                        	jbe	0x10253 <gz_length+0x63>
   10231: 89 d9                        	mov	ecx, ebx
   10233: 90                           	nop
   10234: 90                           	nop
   10235: 90                           	nop
   10236: 90                           	nop
   10237: 90                           	nop
   10238: 41                           	inc	ecx
   10239: 89 f8                        	mov	eax, edi
   1023b: d3 e8                        	shr	eax, cl
   1023d: 83 f8 07                     	cmp	eax, 0x7
   10240: 77 f6                        	ja	0x10238 <gz_length+0x48>
   10242: be 01 00 00 00               	mov	esi, 0x1
   10247: 89 cb                        	mov	ebx, ecx
   10249: d3 e6                        	shl	esi, cl
   1024b: 8d 14 8d 00 00 00 00         	lea	edx, [4*ecx]
   10252: 4e                           	dec	esi
   10253: 8d 84 10 01 01 00 00         	lea	eax, [eax + edx + 0x101]
   1025a: 51                           	push	ecx
   1025b: 50                           	push	eax
   1025c: 21 f7                        	and	edi, esi
   1025e: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10261: 50                           	push	eax
   10262: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   10265: 50                           	push	eax
   10266: e8 95 fd ff ff               	call	0x10000 <gz_symbol>
   1026b: 89 c6                        	mov	esi, eax
   1026d: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10270: c1 ee 05                     	shr	esi, 0x5
   10273: 89 c1                        	mov	ecx, eax
   10275: 89 75 e0                     	mov	dword ptr [ebp - 0x20], esi
   10278: 83 c4 10                     	add	esp, 0x10
   1027b: 8d 14 b2                     	lea	edx, [edx + 4*esi]
   1027e: 31 f6                        	xor	esi, esi
   10280: 83 e1 1f                     	and	ecx, 0x1f
   10283: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   10286: 75 40                        	jne	0x102c8 <gz_length+0xd8>
   10288: 89 fa                        	mov	edx, edi
   1028a: d3 e2                        	shl	edx, cl
   1028c: 09 d6                        	or	esi, edx
   1028e: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   10291: 89 32                        	mov	dword ptr [edx], esi
   10293: 8d 14 19                     	lea	edx, [ecx + ebx]
   10296: 83 fa 20                     	cmp	edx, 0x20
   10299: 77 15                        	ja	0x102b0 <gz_length+0xc0>
   1029b: 01 d8                        	add	eax, ebx
   1029d: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   102a0: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   102a3: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   102a6: 89 ec                        	mov	esp, ebp
   102a8: 5d                           	pop	ebp
   102a9: c3                           	ret
   102aa: 90                           	nop
   102ab: 90                           	nop
   102ac: 90                           	nop
   102ad: 90                           	nop
   102ae: 90                           	nop
   102af: 90                           	nop
   102b0: 89 fa                        	mov	edx, edi
   102b2: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   102b5: f7 d9                        	neg	ecx
   102b7: 8b 7d e0                     	mov	edi, dword ptr [ebp - 0x20]
   102ba: d3 ea                        	shr	edx, cl
   102bc: 89 54 be 04                  	mov	dword ptr [esi + 4*edi + 0x4], edx
   102c0: eb d9                        	jmp	0x1029b <gz_length+0xab>
   102c2: 90                           	nop
   102c3: 90                           	nop
   102c4: 90                           	nop
   102c5: 90                           	nop
   102c6: 90                           	nop
   102c7: 90                           	nop
   102c8: 8b 32                        	mov	esi, dword ptr [edx]
   102ca: eb bc                        	jmp	0x10288 <gz_length+0x98>
   102cc: 90                           	nop
   102cd: 90                           	nop
   102ce: 90                           	nop
   102cf: 90                           	nop
   102d0: 83 e8 02                     	sub	eax, 0x2
   102d3: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   102d6: c1 eb 05                     	shr	ebx, 0x5
   102d9: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   102dc: 8d 14 00                     	lea	edx, [eax + eax]
   102df: d1 e8                        	shr	eax
   102e1: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   102e7: 25 55 55 00 00               	and	eax, 0x5555
   102ec: 09 c2                        	or	edx, eax
   102ee: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   102f5: c1 ea 02                     	shr	edx, 0x2
   102f8: 25 cc cc 00 00               	and	eax, 0xcccc
   102fd: 09 d0                        	or	eax, edx
   102ff: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10302: c1 e0 03                     	shl	eax, 0x3
   10305: 83 e1 1f                     	and	ecx, 0x1f
   10308: 8d 14 9a                     	lea	edx, [edx + 4*ebx]
   1030b: 75 3b                        	jne	0x10348 <gz_length+0x158>
   1030d: 89 02                        	mov	dword ptr [edx], eax
   1030f: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10312: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10315: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10318: 89 ec                        	mov	esp, ebp
   1031a: 83 c0 07                     	add	eax, 0x7
   1031d: 5d                           	pop	ebp
   1031e: c3                           	ret
   1031f: 90                           	nop
   10320: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10323: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10326: c1 e8 05                     	shr	eax, 0x5
   10329: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   1032c: 83 e1 1f                     	and	ecx, 0x1f
   1032f: 8d 1c 83                     	lea	ebx, [ebx + 4*eax]
   10332: 75 39                        	jne	0x1036d <gz_length+0x17d>
   10334: c7 03 a3 00 00 00            	mov	dword ptr [ebx], 0xa3
   1033a: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1033d: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10340: 89 ec                        	mov	esp, ebp
   10342: 83 c0 08                     	add	eax, 0x8
   10345: 5d                           	pop	ebp
   10346: c3                           	ret
   10347: 90                           	nop
   10348: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   1034b: 89 c6                        	mov	esi, eax
   1034d: 8b 3a                        	mov	edi, dword ptr [edx]
   1034f: d3 e6                        	shl	esi, cl
   10351: 09 f7                        	or	edi, esi
   10353: 89 3a                        	mov	dword ptr [edx], edi
   10355: 8d 51 07                     	lea	edx, [ecx + 0x7]
   10358: 83 fa 20                     	cmp	edx, 0x20
   1035b: 76 3b                        	jbe	0x10398 <gz_length+0x1a8>
   1035d: f7 d9                        	neg	ecx
   1035f: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10362: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10365: d3 e8                        	shr	eax, cl
   10367: 89 44 9a 04                  	mov	dword ptr [edx + 4*ebx + 0x4], eax
   1036b: eb a2                        	jmp	0x1030f <gz_length+0x11f>
   1036d: ba a3 00 00 00               	mov	edx, 0xa3
   10372: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10375: 89 d6                        	mov	esi, edx
   10377: d3 e6                        	shl	esi, cl
   10379: 09 33                        	or	dword ptr [ebx], esi
   1037b: 8d 59 08                     	lea	ebx, [ecx + 0x8]
   1037e: 83 fb 20                     	cmp	ebx, 0x20
   10381: 76 10                        	jbe	0x10393 <gz_length+0x1a3>
   10383: f7 d9                        	neg	ecx
   10385: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10388: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1038b: d3 ea                        	shr	edx, cl
   1038d: 89 54 83 04                  	mov	dword ptr [ebx + 4*eax + 0x4], edx
   10391: eb a7                        	jmp	0x1033a <gz_length+0x14a>
   10393: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10396: eb a2                        	jmp	0x1033a <gz_length+0x14a>
   10398: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1039b: e9 6f ff ff ff               	jmp	0x1030f <gz_length+0x11f>

000103a0 <gz_distance>:
   103a0: 55                           	push	ebp
   103a1: 89 e5                        	mov	ebp, esp
   103a3: 57                           	push	edi
   103a4: 56                           	push	esi
   103a5: 53                           	push	ebx
   103a6: 83 ec 18                     	sub	esp, 0x18
   103a9: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   103ac: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   103af: 8d 70 ff                     	lea	esi, [eax - 0x1]
   103b2: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   103b5: 83 e0 1f                     	and	eax, 0x1f
   103b8: 89 f3                        	mov	ebx, esi
   103ba: d1 eb                        	shr	ebx
   103bc: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   103bf: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   103c2: c1 e8 05                     	shr	eax, 0x5
   103c5: 83 fe 03                     	cmp	esi, 0x3
   103c8: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   103cb: 8d 04 87                     	lea	eax, [edi + 4*eax]
   103ce: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   103d1: 0f 86 19 01 00 00            	jbe	0x104f0 <gz_distance+0x150>
   103d7: b8 01 00 00 00               	mov	eax, 0x1
   103dc: bf 01 00 00 00               	mov	edi, 0x1
   103e1: ba 02 00 00 00               	mov	edx, 0x2
   103e6: 83 fb 03                     	cmp	ebx, 0x3
   103e9: 76 1c                        	jbe	0x10407 <gz_distance+0x67>
   103eb: 89 c1                        	mov	ecx, eax
   103ed: 90                           	nop
   103ee: 90                           	nop
   103ef: 90                           	nop
   103f0: 41                           	inc	ecx
   103f1: 89 f3                        	mov	ebx, esi
   103f3: d3 eb                        	shr	ebx, cl
   103f5: 83 fb 03                     	cmp	ebx, 0x3
   103f8: 77 f6                        	ja	0x103f0 <gz_distance+0x50>
   103fa: bf 01 00 00 00               	mov	edi, 0x1
   103ff: 89 c8                        	mov	eax, ecx
   10401: d3 e7                        	shl	edi, cl
   10403: 8d 14 09                     	lea	edx, [ecx + ecx]
   10406: 4f                           	dec	edi
   10407: 01 da                        	add	edx, ebx
   10409: 21 f7                        	and	edi, esi
   1040b: 8b 75 0c                     	mov	esi, dword ptr [ebp + 0xc]
   1040e: 8d 1c 12                     	lea	ebx, [edx + edx]
   10411: 83 c6 05                     	add	esi, 0x5
   10414: d1 ea                        	shr	edx
   10416: 81 e3 aa aa 00 00            	and	ebx, 0xaaaa
   1041c: 81 e2 55 55 00 00            	and	edx, 0x5555
   10422: 89 75 e4                     	mov	dword ptr [ebp - 0x1c], esi
   10425: 89 d1                        	mov	ecx, edx
   10427: 09 d9                        	or	ecx, ebx
   10429: 8d 1c 8d 00 00 00 00         	lea	ebx, [4*ecx]
   10430: c1 e9 02                     	shr	ecx, 0x2
   10433: 81 e3 cc cc 00 00            	and	ebx, 0xcccc
   10439: 81 e1 33 33 00 00            	and	ecx, 0x3333
   1043f: 09 d9                        	or	ecx, ebx
   10441: 89 f3                        	mov	ebx, esi
   10443: 89 ca                        	mov	edx, ecx
   10445: 83 e3 1f                     	and	ebx, 0x1f
   10448: c1 e2 04                     	shl	edx, 0x4
   1044b: c1 e9 04                     	shr	ecx, 0x4
   1044e: 81 e2 f0 f0 00 00            	and	edx, 0xf0f0
   10454: c1 ee 05                     	shr	esi, 0x5
   10457: 81 e1 0f 0f 00 00            	and	ecx, 0xf0f
   1045d: 09 ca                        	or	edx, ecx
   1045f: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   10462: c1 ea 03                     	shr	edx, 0x3
   10465: 89 75 dc                     	mov	dword ptr [ebp - 0x24], esi
   10468: 8d 0c b1                     	lea	ecx, [ecx + 4*esi]
   1046b: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   1046e: 83 e2 1f                     	and	edx, 0x1f
   10471: 89 4d e8                     	mov	dword ptr [ebp - 0x18], ecx
   10474: 85 f6                        	test	esi, esi
   10476: 74 68                        	je	0x104e0 <gz_distance+0x140>
   10478: 8a 4d f0                     	mov	cl, byte ptr [ebp - 0x10]
   1047b: 89 d6                        	mov	esi, edx
   1047d: d3 e6                        	shl	esi, cl
   1047f: 89 f1                        	mov	ecx, esi
   10481: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   10484: 09 0e                        	or	dword ptr [esi], ecx
   10486: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   10489: 8d 4e 05                     	lea	ecx, [esi + 0x5]
   1048c: 83 f9 20                     	cmp	ecx, 0x20
   1048f: 76 10                        	jbe	0x104a1 <gz_distance+0x101>
   10491: 89 f1                        	mov	ecx, esi
   10493: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10496: f7 d9                        	neg	ecx
   10498: d3 ea                        	shr	edx, cl
   1049a: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   1049d: 89 54 8e 04                  	mov	dword ptr [esi + 4*ecx + 0x4], edx
   104a1: 85 db                        	test	ebx, ebx
   104a3: 0f 85 9e 00 00 00            	jne	0x10547 <gz_distance+0x1a7>
   104a9: 31 d2                        	xor	edx, edx
   104ab: 89 fe                        	mov	esi, edi
   104ad: 88 d9                        	mov	cl, bl
   104af: d3 e6                        	shl	esi, cl
   104b1: 09 f2                        	or	edx, esi
   104b3: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   104b6: 89 16                        	mov	dword ptr [esi], edx
   104b8: 8d 14 18                     	lea	edx, [eax + ebx]
   104bb: 83 fa 20                     	cmp	edx, 0x20
   104be: 76 10                        	jbe	0x104d0 <gz_distance+0x130>
   104c0: f7 d9                        	neg	ecx
   104c2: d3 ef                        	shr	edi, cl
   104c4: 89 fa                        	mov	edx, edi
   104c6: 8b 75 dc                     	mov	esi, dword ptr [ebp - 0x24]
   104c9: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   104cc: 89 54 b7 04                  	mov	dword ptr [edi + 4*esi + 0x4], edx
   104d0: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   104d3: 83 c4 18                     	add	esp, 0x18
   104d6: 01 d0                        	add	eax, edx
   104d8: 5b                           	pop	ebx
   104d9: 5e                           	pop	esi
   104da: 5f                           	pop	edi
   104db: 5d                           	pop	ebp
   104dc: c3                           	ret
   104dd: 90                           	nop
   104de: 90                           	nop
   104df: 90                           	nop
   104e0: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   104e3: 89 16                        	mov	dword ptr [esi], edx
   104e5: 8b 11                        	mov	edx, dword ptr [ecx]
   104e7: eb c2                        	jmp	0x104ab <gz_distance+0x10b>
   104e9: 90                           	nop
   104ea: 90                           	nop
   104eb: 90                           	nop
   104ec: 90                           	nop
   104ed: 90                           	nop
   104ee: 90                           	nop
   104ef: 90                           	nop
   104f0: 8d 04 36                     	lea	eax, [esi + esi]
   104f3: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   104f6: 25 aa aa 00 00               	and	eax, 0xaaaa
   104fb: 09 d8                        	or	eax, ebx
   104fd: c1 e0 0e                     	shl	eax, 0xe
   10500: c1 e8 0b                     	shr	eax, 0xb
   10503: 85 f6                        	test	esi, esi
   10505: 74 39                        	je	0x10540 <gz_distance+0x1a0>
   10507: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   1050a: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   1050d: 89 c2                        	mov	edx, eax
   1050f: 89 f9                        	mov	ecx, edi
   10511: d3 e2                        	shl	edx, cl
   10513: 8b 1e                        	mov	ebx, dword ptr [esi]
   10515: 09 d3                        	or	ebx, edx
   10517: 8d 57 05                     	lea	edx, [edi + 0x5]
   1051a: 89 1e                        	mov	dword ptr [esi], ebx
   1051c: 83 fa 20                     	cmp	edx, 0x20
   1051f: 76 0e                        	jbe	0x1052f <gz_distance+0x18f>
   10521: f7 d9                        	neg	ecx
   10523: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10526: 8b 55 e0                     	mov	edx, dword ptr [ebp - 0x20]
   10529: d3 e8                        	shr	eax, cl
   1052b: 89 44 97 04                  	mov	dword ptr [edi + 4*edx + 0x4], eax
   1052f: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10532: 83 c4 18                     	add	esp, 0x18
   10535: 83 c0 05                     	add	eax, 0x5
   10538: 5b                           	pop	ebx
   10539: 5e                           	pop	esi
   1053a: 5f                           	pop	edi
   1053b: 5d                           	pop	ebp
   1053c: c3                           	ret
   1053d: 90                           	nop
   1053e: 90                           	nop
   1053f: 90                           	nop
   10540: 8b 7d ec                     	mov	edi, dword ptr [ebp - 0x14]
   10543: 89 07                        	mov	dword ptr [edi], eax
   10545: eb e8                        	jmp	0x1052f <gz_distance+0x18f>
   10547: 8b 55 e8                     	mov	edx, dword ptr [ebp - 0x18]
   1054a: 8b 12                        	mov	edx, dword ptr [edx]
   1054c: e9 5a ff ff ff               	jmp	0x104ab <gz_distance+0x10b>
   10551: cc                           	int3
   10552: cc                           	int3
   10553: cc                           	int3
   10554: cc                           	int3
   10555: cc                           	int3
   10556: cc                           	int3
   10557: cc                           	int3
   10558: cc                           	int3
   10559: cc                           	int3
   1055a: cc                           	int3
   1055b: cc                           	int3
   1055c: cc                           	int3
   1055d: cc                           	int3
   1055e: cc                           	int3
   1055f: cc                           	int3

00010560 <gz_block>:
   10560: 55                           	push	ebp
   10561: 89 e5                        	mov	ebp, esp
   10563: 83 ec 38                     	sub	esp, 0x38
   10566: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   10569: 8d 90 00 10 00 00            	lea	edx, [eax + 0x1000]
   1056f: 90                           	nop
   10570: c7 00 00 00 00 00            	mov	dword ptr [eax], 0x0
   10576: c7 40 04 00 00 00 00         	mov	dword ptr [eax + 0x4], 0x0
   1057d: 83 c0 08                     	add	eax, 0x8
   10580: 39 c2                        	cmp	edx, eax
   10582: 75 ec                        	jne	0x10570 <gz_block+0x10>
   10584: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10587: 8b 48 08                     	mov	ecx, dword ptr [eax + 0x8]
   1058a: 81 c9 00 00 03 00            	or	ecx, 0x30000
   10590: 89 48 08                     	mov	dword ptr [eax + 0x8], ecx
   10593: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10596: 85 c0                        	test	eax, eax
   10598: 0f 84 e6 01 00 00            	je	0x10784 <gz_block+0x224>
   1059e: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   105a1: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   105a4: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   105a7: c7 45 dc 53 00 00 00         	mov	dword ptr [ebp - 0x24], 0x53
   105ae: 31 db                        	xor	ebx, ebx
   105b0: eb 35                        	jmp	0x105e7 <gz_block+0x87>
   105b2: 90                           	nop
   105b3: 90                           	nop
   105b4: 90                           	nop
   105b5: 90                           	nop
   105b6: 90                           	nop
   105b7: 90                           	nop
   105b8: 50                           	push	eax
   105b9: 89 fb                        	mov	ebx, edi
   105bb: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   105be: 8a 4d e0                     	mov	cl, byte ptr [ebp - 0x20]
   105c1: 8b 55 dc                     	mov	edx, dword ptr [ebp - 0x24]
   105c4: 8b 00                        	mov	eax, dword ptr [eax]
   105c6: d3 e8                        	shr	eax, cl
   105c8: 25 ff 00 00 00               	and	eax, 0xff
   105cd: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   105d0: 50                           	push	eax
   105d1: 52                           	push	edx
   105d2: 51                           	push	ecx
   105d3: e8 28 fa ff ff               	call	0x10000 <gz_symbol>
   105d8: 83 c4 10                     	add	esp, 0x10
   105db: 89 45 dc                     	mov	dword ptr [ebp - 0x24], eax
   105de: 3b 5d 0c                     	cmp	ebx, dword ptr [ebp + 0xc]
   105e1: 0f 83 56 01 00 00            	jae	0x1073d <gz_block+0x1dd>
   105e7: 89 d8                        	mov	eax, ebx
   105e9: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   105ec: 83 e0 fc                     	and	eax, -0x4
   105ef: 8d 4b 02                     	lea	ecx, [ebx + 0x2]
   105f2: 01 d0                        	add	eax, edx
   105f4: 8d 7b 01                     	lea	edi, [ebx + 0x1]
   105f7: 89 c6                        	mov	esi, eax
   105f9: 89 45 d8                     	mov	dword ptr [ebp - 0x28], eax
   105fc: 8d 04 dd 00 00 00 00         	lea	eax, [8*ebx]
   10603: 83 e0 18                     	and	eax, 0x18
   10606: 3b 4d 0c                     	cmp	ecx, dword ptr [ebp + 0xc]
   10609: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   1060c: 73 aa                        	jae	0x105b8 <gz_block+0x58>
   1060e: 89 ca                        	mov	edx, ecx
   10610: 8b 36                        	mov	esi, dword ptr [esi]
   10612: c1 ea 02                     	shr	edx, 0x2
   10615: 89 75 e4                     	mov	dword ptr [ebp - 0x1c], esi
   10618: c1 e1 03                     	shl	ecx, 0x3
   1061b: 89 d0                        	mov	eax, edx
   1061d: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10620: 83 e1 18                     	and	ecx, 0x18
   10623: 8b 14 82                     	mov	edx, dword ptr [edx + 4*eax]
   10626: d3 ea                        	shr	edx, cl
   10628: 8a 4d e0                     	mov	cl, byte ptr [ebp - 0x20]
   1062b: 81 e2 ff 00 00 00            	and	edx, 0xff
   10631: d3 ee                        	shr	esi, cl
   10633: 89 f0                        	mov	eax, esi
   10635: 25 ff 00 00 00               	and	eax, 0xff
   1063a: 89 c1                        	mov	ecx, eax
   1063c: c1 e1 06                     	shl	ecx, 0x6
   1063f: 29 c1                        	sub	ecx, eax
   10641: 8d 34 8a                     	lea	esi, [edx + 4*ecx]
   10644: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10647: 29 c6                        	sub	esi, eax
   10649: 89 f8                        	mov	eax, edi
   1064b: c1 e8 02                     	shr	eax, 0x2
   1064e: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   10655: 83 e1 18                     	and	ecx, 0x18
   10658: 8b 04 82                     	mov	eax, dword ptr [edx + 4*eax]
   1065b: d3 e8                        	shr	eax, cl
   1065d: 25 ff 00 00 00               	and	eax, 0xff
   10662: 89 c2                        	mov	edx, eax
   10664: c1 e2 05                     	shl	edx, 0x5
   10667: 29 c2                        	sub	edx, eax
   10669: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   1066c: 01 d6                        	add	esi, edx
   1066e: 81 e6 ff 03 00 00            	and	esi, 0x3ff
   10674: 8b 0c b0                     	mov	ecx, dword ptr [eax + 4*esi]
   10677: 89 3c b0                     	mov	dword ptr [eax + 4*esi], edi
   1067a: 85 c9                        	test	ecx, ecx
   1067c: 0f 84 36 ff ff ff            	je	0x105b8 <gz_block+0x58>
   10682: 3b 5d 0c                     	cmp	ebx, dword ptr [ebp + 0xc]
   10685: 0f 83 2d ff ff ff            	jae	0x105b8 <gz_block+0x58>
   1068b: 89 7d cc                     	mov	dword ptr [ebp - 0x34], edi
   1068e: 8d 71 ff                     	lea	esi, [ecx - 0x1]
   10691: 89 da                        	mov	edx, ebx
   10693: c7 45 e4 00 00 00 00         	mov	dword ptr [ebp - 0x1c], 0x0
   1069a: 89 4d d4                     	mov	dword ptr [ebp - 0x2c], ecx
   1069d: 89 5d d0                     	mov	dword ptr [ebp - 0x30], ebx
   106a0: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   106a3: eb 1a                        	jmp	0x106bf <gz_block+0x15f>
   106a5: 90                           	nop
   106a6: 90                           	nop
   106a7: 90                           	nop
   106a8: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   106ab: 42                           	inc	edx
   106ac: 40                           	inc	eax
   106ad: 46                           	inc	esi
   106ae: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   106b1: 81 7d e4 02 01 00 00         	cmp	dword ptr [ebp - 0x1c], 0x102
   106b8: 74 33                        	je	0x106ed <gz_block+0x18d>
   106ba: 3b 55 0c                     	cmp	edx, dword ptr [ebp + 0xc]
   106bd: 73 2e                        	jae	0x106ed <gz_block+0x18d>
   106bf: 89 d0                        	mov	eax, edx
   106c1: 8d 0c d5 00 00 00 00         	lea	ecx, [8*edx]
   106c8: c1 e8 02                     	shr	eax, 0x2
   106cb: 89 f3                        	mov	ebx, esi
   106cd: c1 eb 02                     	shr	ebx, 0x2
   106d0: 83 e1 18                     	and	ecx, 0x18
   106d3: 8b 04 87                     	mov	eax, dword ptr [edi + 4*eax]
   106d6: d3 e8                        	shr	eax, cl
   106d8: 8d 0c f5 00 00 00 00         	lea	ecx, [8*esi]
   106df: 8b 1c 9f                     	mov	ebx, dword ptr [edi + 4*ebx]
   106e2: 83 e1 18                     	and	ecx, 0x18
   106e5: d3 eb                        	shr	ebx, cl
   106e7: 31 d8                        	xor	eax, ebx
   106e9: 84 c0                        	test	al, al
   106eb: 74 bb                        	je	0x106a8 <gz_block+0x148>
   106ed: 83 7d e4 02                  	cmp	dword ptr [ebp - 0x1c], 0x2
   106f1: 8b 4d d4                     	mov	ecx, dword ptr [ebp - 0x2c]
   106f4: 8b 5d d0                     	mov	ebx, dword ptr [ebp - 0x30]
   106f7: 8b 7d cc                     	mov	edi, dword ptr [ebp - 0x34]
   106fa: 0f 86 b8 fe ff ff            	jbe	0x105b8 <gz_block+0x58>
   10700: 89 4d e0                     	mov	dword ptr [ebp - 0x20], ecx
   10703: 56                           	push	esi
   10704: 8b 75 e4                     	mov	esi, dword ptr [ebp - 0x1c]
   10707: 8b 45 dc                     	mov	eax, dword ptr [ebp - 0x24]
   1070a: 56                           	push	esi
   1070b: 01 f3                        	add	ebx, esi
   1070d: 50                           	push	eax
   1070e: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10711: 50                           	push	eax
   10712: e8 d9 fa ff ff               	call	0x101f0 <gz_length>
   10717: 83 c4 0c                     	add	esp, 0xc
   1071a: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   1071d: 89 c2                        	mov	edx, eax
   1071f: 89 f8                        	mov	eax, edi
   10721: 29 c8                        	sub	eax, ecx
   10723: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   10726: 50                           	push	eax
   10727: 52                           	push	edx
   10728: 57                           	push	edi
   10729: e8 72 fc ff ff               	call	0x103a0 <gz_distance>
   1072e: 83 c4 10                     	add	esp, 0x10
   10731: 89 45 dc                     	mov	dword ptr [ebp - 0x24], eax
   10734: 3b 5d 0c                     	cmp	ebx, dword ptr [ebp + 0xc]
   10737: 0f 82 aa fe ff ff            	jb	0x105e7 <gz_block+0x87>
   1073d: 8b 7d dc                     	mov	edi, dword ptr [ebp - 0x24]
   10740: 89 f9                        	mov	ecx, edi
   10742: c1 e9 05                     	shr	ecx, 0x5
   10745: 8d 47 07                     	lea	eax, [edi + 0x7]
   10748: 83 e7 1f                     	and	edi, 0x1f
   1074b: 75 17                        	jne	0x10764 <gz_block+0x204>
   1074d: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   10750: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10753: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10756: c7 04 8f 00 00 00 00         	mov	dword ptr [edi + 4*ecx], 0x0
   1075d: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10760: 89 ec                        	mov	esp, ebp
   10762: 5d                           	pop	ebp
   10763: c3                           	ret
   10764: 8d 57 07                     	lea	edx, [edi + 0x7]
   10767: 83 fa 20                     	cmp	edx, 0x20
   1076a: 76 21                        	jbe	0x1078d <gz_block+0x22d>
   1076c: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   1076f: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10772: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10775: c7 44 8f 04 00 00 00 00      	mov	dword ptr [edi + 4*ecx + 0x4], 0x0
   1077d: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10780: 89 ec                        	mov	esp, ebp
   10782: 5d                           	pop	ebp
   10783: c3                           	ret
   10784: 89 ec                        	mov	esp, ebp
   10786: b8 5a 00 00 00               	mov	eax, 0x5a
   1078b: 5d                           	pop	ebp
   1078c: c3                           	ret
   1078d: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10790: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10793: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10796: eb c8                        	jmp	0x10760 <gz_block+0x200>
   10798: cc                           	int3
   10799: cc                           	int3
   1079a: cc                           	int3
   1079b: cc                           	int3
   1079c: cc                           	int3
   1079d: cc                           	int3
   1079e: cc                           	int3
   1079f: cc                           	int3

000107a0 <gz_encode>:
   107a0: 55                           	push	ebp
   107a1: 31 c0                        	xor	eax, eax
   107a3: 89 e5                        	mov	ebp, esp
   107a5: 83 ec 38                     	sub	esp, 0x38
   107a8: 81 7d 0c 00 10 00 00         	cmp	dword ptr [ebp + 0xc], 0x1000
   107af: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   107b2: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   107b5: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   107b8: 76 07                        	jbe	0x107c1 <gz_encode+0x21>
   107ba: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   107bd: 89 ec                        	mov	esp, ebp
   107bf: 5d                           	pop	ebp
   107c0: c3                           	ret
   107c1: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   107c4: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   107c7: c7 06 1f 8b 08 00            	mov	dword ptr [esi], 0x88b1f
   107cd: c7 46 04 00 00 00 00         	mov	dword ptr [esi + 0x4], 0x0
   107d4: c7 46 08 00 ff 00 00         	mov	dword ptr [esi + 0x8], 0xff00
   107db: 52                           	push	edx
   107dc: 56                           	push	esi
   107dd: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   107e0: 53                           	push	ebx
   107e1: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   107e4: 57                           	push	edi
   107e5: e8 76 fd ff ff               	call	0x10560 <gz_block>
   107ea: 83 c0 07                     	add	eax, 0x7
   107ed: 83 c4 10                     	add	esp, 0x10
   107f0: 89 c2                        	mov	edx, eax
   107f2: 31 c9                        	xor	ecx, ecx
   107f4: 83 e2 f8                     	and	edx, -0x8
   107f7: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   107fa: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   107fd: 90                           	nop
   107fe: 90                           	nop
   107ff: 90                           	nop
   10800: 89 cb                        	mov	ebx, ecx
   10802: 89 cf                        	mov	edi, ecx
   10804: d1 ef                        	shr	edi
   10806: 83 e3 01                     	and	ebx, 0x1
   10809: f7 db                        	neg	ebx
   1080b: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10811: 31 fb                        	xor	ebx, edi
   10813: 89 df                        	mov	edi, ebx
   10815: 83 e3 01                     	and	ebx, 0x1
   10818: f7 db                        	neg	ebx
   1081a: d1 ef                        	shr	edi
   1081c: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10822: 31 df                        	xor	edi, ebx
   10824: 89 fb                        	mov	ebx, edi
   10826: 83 e7 01                     	and	edi, 0x1
   10829: f7 df                        	neg	edi
   1082b: d1 eb                        	shr	ebx
   1082d: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   10833: 31 fb                        	xor	ebx, edi
   10835: 89 df                        	mov	edi, ebx
   10837: 83 e3 01                     	and	ebx, 0x1
   1083a: f7 db                        	neg	ebx
   1083c: d1 ef                        	shr	edi
   1083e: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10844: 31 df                        	xor	edi, ebx
   10846: 89 fb                        	mov	ebx, edi
   10848: 83 e7 01                     	and	edi, 0x1
   1084b: f7 df                        	neg	edi
   1084d: d1 eb                        	shr	ebx
   1084f: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   10855: 31 fb                        	xor	ebx, edi
   10857: 89 df                        	mov	edi, ebx
   10859: 83 e3 01                     	and	ebx, 0x1
   1085c: f7 db                        	neg	ebx
   1085e: d1 ef                        	shr	edi
   10860: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10866: 31 df                        	xor	edi, ebx
   10868: 89 fb                        	mov	ebx, edi
   1086a: 83 e7 01                     	and	edi, 0x1
   1086d: d1 eb                        	shr	ebx
   1086f: f7 df                        	neg	edi
   10871: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   10877: 31 fb                        	xor	ebx, edi
   10879: 89 df                        	mov	edi, ebx
   1087b: 83 e3 01                     	and	ebx, 0x1
   1087e: f7 db                        	neg	ebx
   10880: d1 ef                        	shr	edi
   10882: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10888: 31 df                        	xor	edi, ebx
   1088a: 89 3c 8a                     	mov	dword ptr [edx + 4*ecx], edi
   1088d: 41                           	inc	ecx
   1088e: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10894: 0f 85 66 ff ff ff            	jne	0x10800 <gz_encode+0x60>
   1089a: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   1089d: 31 ff                        	xor	edi, edi
   1089f: bb ff ff ff ff               	mov	ebx, 0xffffffff
   108a4: 85 c9                        	test	ecx, ecx
   108a6: 0f 84 a8 01 00 00            	je	0x10a54 <gz_encode+0x2b4>
   108ac: 89 75 10                     	mov	dword ptr [ebp + 0x10], esi
   108af: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   108b2: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   108b5: 89 f8                        	mov	eax, edi
   108b7: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   108be: c1 e8 02                     	shr	eax, 0x2
   108c1: 83 e1 18                     	and	ecx, 0x18
   108c4: 47                           	inc	edi
   108c5: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   108c8: d3 e8                        	shr	eax, cl
   108ca: 31 d8                        	xor	eax, ebx
   108cc: c1 eb 08                     	shr	ebx, 0x8
   108cf: 25 ff 00 00 00               	and	eax, 0xff
   108d4: 8b 0c 82                     	mov	ecx, dword ptr [edx + 4*eax]
   108d7: 31 cb                        	xor	ebx, ecx
   108d9: 39 7d 0c                     	cmp	dword ptr [ebp + 0xc], edi
   108dc: 75 d7                        	jne	0x108b5 <gz_encode+0x115>
   108de: 83 f3 ff                     	xor	ebx, -0x1
   108e1: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   108e4: 89 da                        	mov	edx, ebx
   108e6: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   108e9: c1 eb 10                     	shr	ebx, 0x10
   108ec: 81 e2 ff ff 00 00            	and	edx, 0xffff
   108f2: 89 5d d8                     	mov	dword ptr [ebp - 0x28], ebx
   108f5: 8b 5d e4                     	mov	ebx, dword ptr [ebp - 0x1c]
   108f8: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   108fb: c1 eb 05                     	shr	ebx, 0x5
   108fe: 89 cf                        	mov	edi, ecx
   10900: c1 ef 05                     	shr	edi, 0x5
   10903: 89 5d d0                     	mov	dword ptr [ebp - 0x30], ebx
   10906: 83 e0 18                     	and	eax, 0x18
   10909: 8d 1c 9e                     	lea	ebx, [esi + 4*ebx]
   1090c: 89 5d d4                     	mov	dword ptr [ebp - 0x2c], ebx
   1090f: 89 45 dc                     	mov	dword ptr [ebp - 0x24], eax
   10912: 75 35                        	jne	0x10949 <gz_encode+0x1a9>
   10914: 89 13                        	mov	dword ptr [ebx], edx
   10916: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   10919: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   1091c: 8b 1c be                     	mov	ebx, dword ptr [esi + 4*edi]
   1091f: c1 e0 10                     	shl	eax, 0x10
   10922: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10925: 09 c3                        	or	ebx, eax
   10927: 8d 41 20                     	lea	eax, [ecx + 0x20]
   1092a: c1 e8 05                     	shr	eax, 0x5
   1092d: 89 1c be                     	mov	dword ptr [esi + 4*edi], ebx
   10930: 89 14 86                     	mov	dword ptr [esi + 4*eax], edx
   10933: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10936: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10939: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   1093c: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1093f: 89 ec                        	mov	esp, ebp
   10941: 83 c0 40                     	add	eax, 0x40
   10944: c1 e8 03                     	shr	eax, 0x3
   10947: 5d                           	pop	ebp
   10948: c3                           	ret
   10949: 89 c8                        	mov	eax, ecx
   1094b: 89 d3                        	mov	ebx, edx
   1094d: 83 e0 1f                     	and	eax, 0x1f
   10950: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10953: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10956: 8b 45 d4                     	mov	eax, dword ptr [ebp - 0x2c]
   10959: d3 e3                        	shl	ebx, cl
   1095b: 8b 08                        	mov	ecx, dword ptr [eax]
   1095d: 09 d9                        	or	ecx, ebx
   1095f: 89 08                        	mov	dword ptr [eax], ecx
   10961: 8b 4d dc                     	mov	ecx, dword ptr [ebp - 0x24]
   10964: 83 c1 10                     	add	ecx, 0x10
   10967: 89 4d d4                     	mov	dword ptr [ebp - 0x2c], ecx
   1096a: 83 f9 20                     	cmp	ecx, 0x20
   1096d: 76 11                        	jbe	0x10980 <gz_encode+0x1e0>
   1096f: 8b 45 d0                     	mov	eax, dword ptr [ebp - 0x30]
   10972: c7 45 d4 28 00 00 00         	mov	dword ptr [ebp - 0x2c], 0x28
   10979: c1 ea 08                     	shr	edx, 0x8
   1097c: 89 54 86 04                  	mov	dword ptr [esi + 4*eax + 0x4], edx
   10980: 8b 5d e0                     	mov	ebx, dword ptr [ebp - 0x20]
   10983: 85 db                        	test	ebx, ebx
   10985: 75 55                        	jne	0x109dc <gz_encode+0x23c>
   10987: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   1098a: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   1098d: 89 04 be                     	mov	dword ptr [esi + 4*edi], eax
   10990: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10993: 8d 51 30                     	lea	edx, [ecx + 0x30]
   10996: c1 ea 05                     	shr	edx, 0x5
   10999: 89 d3                        	mov	ebx, edx
   1099b: 8d 51 20                     	lea	edx, [ecx + 0x20]
   1099e: c1 ea 05                     	shr	edx, 0x5
   109a1: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   109a4: d3 e0                        	shl	eax, cl
   109a6: 8b 0c 96                     	mov	ecx, dword ptr [esi + 4*edx]
   109a9: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   109b0: 09 c1                        	or	ecx, eax
   109b2: 89 0c 96                     	mov	dword ptr [esi + 4*edx], ecx
   109b5: 83 7d d4 20                  	cmp	dword ptr [ebp - 0x2c], 0x20
   109b9: 76 15                        	jbe	0x109d0 <gz_encode+0x230>
   109bb: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   109be: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   109c1: f7 d9                        	neg	ecx
   109c3: d3 ea                        	shr	edx, cl
   109c5: 89 54 3e 04                  	mov	dword ptr [esi + edi + 0x4], edx
   109c9: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   109cc: 85 c0                        	test	eax, eax
   109ce: 75 68                        	jne	0x10a38 <gz_encode+0x298>
   109d0: c7 04 9e 00 00 00 00         	mov	dword ptr [esi + 4*ebx], 0x0
   109d7: e9 57 ff ff ff               	jmp	0x10933 <gz_encode+0x193>
   109dc: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   109df: 8b 5d d8                     	mov	ebx, dword ptr [ebp - 0x28]
   109e2: 88 c1                        	mov	cl, al
   109e4: 8b 14 be                     	mov	edx, dword ptr [esi + 4*edi]
   109e7: d3 e3                        	shl	ebx, cl
   109e9: 09 da                        	or	edx, ebx
   109eb: 83 c0 10                     	add	eax, 0x10
   109ee: 89 14 be                     	mov	dword ptr [esi + 4*edi], edx
   109f1: 83 f8 20                     	cmp	eax, 0x20
   109f4: 76 0a                        	jbe	0x10a00 <gz_encode+0x260>
   109f6: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   109f9: c1 e8 08                     	shr	eax, 0x8
   109fc: 89 44 be 04                  	mov	dword ptr [esi + 4*edi + 0x4], eax
   10a00: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   10a03: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10a06: 8d 42 30                     	lea	eax, [edx + 0x30]
   10a09: 83 c2 20                     	add	edx, 0x20
   10a0c: c1 ea 05                     	shr	edx, 0x5
   10a0f: 89 c3                        	mov	ebx, eax
   10a11: c1 eb 05                     	shr	ebx, 0x5
   10a14: 83 e0 1f                     	and	eax, 0x1f
   10a17: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   10a1e: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10a21: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10a24: 8d 14 3e                     	lea	edx, [esi + edi]
   10a27: d3 e0                        	shl	eax, cl
   10a29: 8b 0a                        	mov	ecx, dword ptr [edx]
   10a2b: 09 c1                        	or	ecx, eax
   10a2d: 89 0a                        	mov	dword ptr [edx], ecx
   10a2f: 83 7d d4 20                  	cmp	dword ptr [ebp - 0x2c], 0x20
   10a33: 77 86                        	ja	0x109bb <gz_encode+0x21b>
   10a35: eb 92                        	jmp	0x109c9 <gz_encode+0x229>
   10a37: 90                           	nop
   10a38: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   10a3b: 83 c0 10                     	add	eax, 0x10
   10a3e: 83 f8 20                     	cmp	eax, 0x20
   10a41: 0f 86 ec fe ff ff            	jbe	0x10933 <gz_encode+0x193>
   10a47: c7 44 9e 04 00 00 00 00      	mov	dword ptr [esi + 4*ebx + 0x4], 0x0
   10a4f: e9 df fe ff ff               	jmp	0x10933 <gz_encode+0x193>
   10a54: c7 45 d8 00 00 00 00         	mov	dword ptr [ebp - 0x28], 0x0
   10a5b: 31 d2                        	xor	edx, edx
   10a5d: e9 93 fe ff ff               	jmp	0x108f5 <gz_encode+0x155>
   10a62: cc                           	int3
   10a63: cc                           	int3
   10a64: cc                           	int3
   10a65: cc                           	int3
   10a66: cc                           	int3
   10a67: cc                           	int3
   10a68: cc                           	int3
   10a69: cc                           	int3
   10a6a: cc                           	int3
   10a6b: cc                           	int3
   10a6c: cc                           	int3
   10a6d: cc                           	int3
   10a6e: cc                           	int3
   10a6f: cc                           	int3

00010a70 <gz_unpack>:
   10a70: 55                           	push	ebp
   10a71: 89 e5                        	mov	ebp, esp
   10a73: 57                           	push	edi
   10a74: 56                           	push	esi
   10a75: be 53 00 00 00               	mov	esi, 0x53
   10a7a: 53                           	push	ebx
   10a7b: 83 ec 14                     	sub	esp, 0x14
   10a7e: c7 45 f0 00 00 00 00         	mov	dword ptr [ebp - 0x10], 0x0
   10a85: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10a88: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10a8b: 0f 83 af 02 00 00            	jae	0x10d40 <gz_unpack+0x2d0>
   10a91: 90                           	nop
   10a92: 90                           	nop
   10a93: 90                           	nop
   10a94: 90                           	nop
   10a95: 90                           	nop
   10a96: 90                           	nop
   10a97: 90                           	nop
   10a98: 89 f3                        	mov	ebx, esi
   10a9a: 89 f2                        	mov	edx, esi
   10a9c: c1 eb 05                     	shr	ebx, 0x5
   10a9f: 83 e2 1f                     	and	edx, 0x1f
   10aa2: 89 f1                        	mov	ecx, esi
   10aa4: 8b 04 9f                     	mov	eax, dword ptr [edi + 4*ebx]
   10aa7: d3 e8                        	shr	eax, cl
   10aa9: 8d 4a 09                     	lea	ecx, [edx + 0x9]
   10aac: 83 f9 20                     	cmp	ecx, 0x20
   10aaf: 76 0c                        	jbe	0x10abd <gz_unpack+0x4d>
   10ab1: 88 d1                        	mov	cl, dl
   10ab3: 8b 5c 9f 04                  	mov	ebx, dword ptr [edi + 4*ebx + 0x4]
   10ab7: f7 d9                        	neg	ecx
   10ab9: d3 e3                        	shl	ebx, cl
   10abb: 09 d8                        	or	eax, ebx
   10abd: 25 ff 01 00 00               	and	eax, 0x1ff
   10ac2: 8d 14 00                     	lea	edx, [eax + eax]
   10ac5: d1 e8                        	shr	eax
   10ac7: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   10acd: 25 55 55 00 00               	and	eax, 0x5555
   10ad2: 89 d1                        	mov	ecx, edx
   10ad4: 09 c1                        	or	ecx, eax
   10ad6: 8d 04 8d 00 00 00 00         	lea	eax, [4*ecx]
   10add: c1 e9 02                     	shr	ecx, 0x2
   10ae0: 25 cc cc 00 00               	and	eax, 0xcccc
   10ae5: 89 ca                        	mov	edx, ecx
   10ae7: 81 e2 33 33 00 00            	and	edx, 0x3333
   10aed: 09 c2                        	or	edx, eax
   10aef: 89 d0                        	mov	eax, edx
   10af1: c1 e0 04                     	shl	eax, 0x4
   10af4: c1 ea 04                     	shr	edx, 0x4
   10af7: 25 f0 f0 00 00               	and	eax, 0xf0f0
   10afc: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   10b02: 09 c2                        	or	edx, eax
   10b04: 89 d0                        	mov	eax, edx
   10b06: c1 e0 08                     	shl	eax, 0x8
   10b09: c1 ea 08                     	shr	edx, 0x8
   10b0c: 25 ff ff 00 00               	and	eax, 0xffff
   10b11: 09 d0                        	or	eax, edx
   10b13: 89 c2                        	mov	edx, eax
   10b15: c1 ea 07                     	shr	edx, 0x7
   10b18: 3d 80 2f 00 00               	cmp	eax, 0x2f80
   10b1d: 0f 87 b5 01 00 00            	ja	0x10cd8 <gz_unpack+0x268>
   10b23: c1 e8 09                     	shr	eax, 0x9
   10b26: 89 c2                        	mov	edx, eax
   10b28: 8d 80 00 01 00 00            	lea	eax, [eax + 0x100]
   10b2e: 0f 84 1c 02 00 00            	je	0x10d50 <gz_unpack+0x2e0>
   10b34: 83 c6 07                     	add	esi, 0x7
   10b37: 3d 08 01 00 00               	cmp	eax, 0x108
   10b3c: 0f 86 93 02 00 00            	jbe	0x10dd5 <gz_unpack+0x365>
   10b42: 90                           	nop
   10b43: 90                           	nop
   10b44: 90                           	nop
   10b45: 90                           	nop
   10b46: 90                           	nop
   10b47: 90                           	nop
   10b48: 2d 01 01 00 00               	sub	eax, 0x101
   10b4d: 89 c3                        	mov	ebx, eax
   10b4f: 83 e0 03                     	and	eax, 0x3
   10b52: c1 eb 02                     	shr	ebx, 0x2
   10b55: 83 c0 04                     	add	eax, 0x4
   10b58: 89 5d e4                     	mov	dword ptr [ebp - 0x1c], ebx
   10b5b: 8d 53 ff                     	lea	edx, [ebx - 0x1]
   10b5e: 89 f3                        	mov	ebx, esi
   10b60: 88 d1                        	mov	cl, dl
   10b62: 83 e3 1f                     	and	ebx, 0x1f
   10b65: d3 e0                        	shl	eax, cl
   10b67: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10b6a: 89 f0                        	mov	eax, esi
   10b6c: c1 e8 05                     	shr	eax, 0x5
   10b6f: 89 5d e0                     	mov	dword ptr [ebp - 0x20], ebx
   10b72: 89 f1                        	mov	ecx, esi
   10b74: 8b 1c 87                     	mov	ebx, dword ptr [edi + 4*eax]
   10b77: d3 eb                        	shr	ebx, cl
   10b79: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   10b7c: 89 5d ec                     	mov	dword ptr [ebp - 0x14], ebx
   10b7f: 01 d1                        	add	ecx, edx
   10b81: 83 f9 20                     	cmp	ecx, 0x20
   10b84: 76 13                        	jbe	0x10b99 <gz_unpack+0x129>
   10b86: 8a 4d e0                     	mov	cl, byte ptr [ebp - 0x20]
   10b89: 8b 44 87 04                  	mov	eax, dword ptr [edi + 4*eax + 0x4]
   10b8d: f7 d9                        	neg	ecx
   10b8f: d3 e0                        	shl	eax, cl
   10b91: 8b 4d ec                     	mov	ecx, dword ptr [ebp - 0x14]
   10b94: 09 c1                        	or	ecx, eax
   10b96: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10b99: 88 d1                        	mov	cl, dl
   10b9b: b8 01 00 00 00               	mov	eax, 0x1
   10ba0: d3 e0                        	shl	eax, cl
   10ba2: 48                           	dec	eax
   10ba3: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10ba6: 8b 5d e8                     	mov	ebx, dword ptr [ebp - 0x18]
   10ba9: 21 d0                        	and	eax, edx
   10bab: 8d 44 03 03                  	lea	eax, [ebx + eax + 0x3]
   10baf: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10bb2: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10bb5: 8d 74 06 ff                  	lea	esi, [esi + eax - 0x1]
   10bb9: 89 f2                        	mov	edx, esi
   10bbb: 89 f0                        	mov	eax, esi
   10bbd: c1 ea 05                     	shr	edx, 0x5
   10bc0: 83 e0 1f                     	and	eax, 0x1f
   10bc3: 89 f1                        	mov	ecx, esi
   10bc5: 8b 1c 97                     	mov	ebx, dword ptr [edi + 4*edx]
   10bc8: d3 eb                        	shr	ebx, cl
   10bca: 8d 48 05                     	lea	ecx, [eax + 0x5]
   10bcd: 83 f9 20                     	cmp	ecx, 0x20
   10bd0: 76 0c                        	jbe	0x10bde <gz_unpack+0x16e>
   10bd2: 88 c1                        	mov	cl, al
   10bd4: 8b 54 97 04                  	mov	edx, dword ptr [edi + 4*edx + 0x4]
   10bd8: f7 d9                        	neg	ecx
   10bda: d3 e2                        	shl	edx, cl
   10bdc: 09 d3                        	or	ebx, edx
   10bde: 89 d8                        	mov	eax, ebx
   10be0: 83 e0 1f                     	and	eax, 0x1f
   10be3: 8d 14 00                     	lea	edx, [eax + eax]
   10be6: d1 e8                        	shr	eax
   10be8: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   10bee: 25 55 55 00 00               	and	eax, 0x5555
   10bf3: 09 d0                        	or	eax, edx
   10bf5: 8d 14 85 00 00 00 00         	lea	edx, [4*eax]
   10bfc: c1 e8 02                     	shr	eax, 0x2
   10bff: 81 e2 cc cc 00 00            	and	edx, 0xcccc
   10c05: 25 33 33 00 00               	and	eax, 0x3333
   10c0a: 09 d0                        	or	eax, edx
   10c0c: 89 c2                        	mov	edx, eax
   10c0e: c1 e2 04                     	shl	edx, 0x4
   10c11: c1 e8 04                     	shr	eax, 0x4
   10c14: 81 e2 f0 f0 00 00            	and	edx, 0xf0f0
   10c1a: 09 d0                        	or	eax, edx
   10c1c: 89 c1                        	mov	ecx, eax
   10c1e: 89 c2                        	mov	edx, eax
   10c20: c1 e1 08                     	shl	ecx, 0x8
   10c23: c1 ea 03                     	shr	edx, 0x3
   10c26: 3d e8 00 00 00               	cmp	eax, 0xe8
   10c2b: 0f 87 0f 01 00 00            	ja	0x10d40 <gz_unpack+0x2d0>
   10c31: 83 c6 05                     	add	esi, 0x5
   10c34: 83 fa 03                     	cmp	edx, 0x3
   10c37: 0f 87 3b 01 00 00            	ja	0x10d78 <gz_unpack+0x308>
   10c3d: 8d 42 01                     	lea	eax, [edx + 0x1]
   10c40: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10c43: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10c46: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10c49: 29 da                        	sub	edx, ebx
   10c4b: 8b 45 e8                     	mov	eax, dword ptr [ebp - 0x18]
   10c4e: 39 c2                        	cmp	edx, eax
   10c50: 0f 82 ea 00 00 00            	jb	0x10d40 <gz_unpack+0x2d0>
   10c56: 3b 5d ec                     	cmp	ebx, dword ptr [ebp - 0x14]
   10c59: 89 d9                        	mov	ecx, ebx
   10c5b: 0f 82 df 00 00 00            	jb	0x10d40 <gz_unpack+0x2d0>
   10c61: 89 da                        	mov	edx, ebx
   10c63: 8b 5d ec                     	mov	ebx, dword ptr [ebp - 0x14]
   10c66: 29 da                        	sub	edx, ebx
   10c68: 8d 1c cd 00 00 00 00         	lea	ebx, [8*ecx]
   10c6f: 01 c1                        	add	ecx, eax
   10c71: 8b 45 ec                     	mov	eax, dword ptr [ebp - 0x14]
   10c74: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   10c77: 29 c1                        	sub	ecx, eax
   10c79: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10c7c: 89 75 e8                     	mov	dword ptr [ebp - 0x18], esi
   10c7f: eb 18                        	jmp	0x10c99 <gz_unpack+0x229>
   10c81: 90                           	nop
   10c82: 90                           	nop
   10c83: 90                           	nop
   10c84: 90                           	nop
   10c85: 90                           	nop
   10c86: 90                           	nop
   10c87: 90                           	nop
   10c88: d3 e0                        	shl	eax, cl
   10c8a: 8b 0e                        	mov	ecx, dword ptr [esi]
   10c8c: 42                           	inc	edx
   10c8d: 09 c1                        	or	ecx, eax
   10c8f: 3b 55 ec                     	cmp	edx, dword ptr [ebp - 0x14]
   10c92: 89 0e                        	mov	dword ptr [esi], ecx
   10c94: 74 36                        	je	0x10ccc <gz_unpack+0x25c>
   10c96: 83 c3 08                     	add	ebx, 0x8
   10c99: 89 d0                        	mov	eax, edx
   10c9b: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10c9e: c1 e8 02                     	shr	eax, 0x2
   10ca1: 8d 0c d5 00 00 00 00         	lea	ecx, [8*edx]
   10ca8: 83 e1 18                     	and	ecx, 0x18
   10cab: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   10cae: d3 e8                        	shr	eax, cl
   10cb0: 89 d9                        	mov	ecx, ebx
   10cb2: 25 ff 00 00 00               	and	eax, 0xff
   10cb7: c1 e9 05                     	shr	ecx, 0x5
   10cba: 8d 34 8e                     	lea	esi, [esi + 4*ecx]
   10cbd: 89 d9                        	mov	ecx, ebx
   10cbf: 83 e1 1f                     	and	ecx, 0x1f
   10cc2: 75 c4                        	jne	0x10c88 <gz_unpack+0x218>
   10cc4: 42                           	inc	edx
   10cc5: 89 06                        	mov	dword ptr [esi], eax
   10cc7: 39 55 ec                     	cmp	dword ptr [ebp - 0x14], edx
   10cca: 75 ca                        	jne	0x10c96 <gz_unpack+0x226>
   10ccc: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10ccf: e9 b4 fd ff ff               	jmp	0x10a88 <gz_unpack+0x18>
   10cd4: 90                           	nop
   10cd5: 90                           	nop
   10cd6: 90                           	nop
   10cd7: 90                           	nop
   10cd8: 8d 4a a0                     	lea	ecx, [edx - 0x60]
   10cdb: 81 f9 1f 01 00 00            	cmp	ecx, 0x11f
   10ce1: 0f 87 f9 00 00 00            	ja	0x10de0 <gz_unpack+0x370>
   10ce7: c1 e8 08                     	shr	eax, 0x8
   10cea: 83 c6 08                     	add	esi, 0x8
   10ced: 83 e8 30                     	sub	eax, 0x30
   10cf0: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10cf3: 3b 5d 14                     	cmp	ebx, dword ptr [ebp + 0x14]
   10cf6: 73 48                        	jae	0x10d40 <gz_unpack+0x2d0>
   10cf8: 8d 0c dd 00 00 00 00         	lea	ecx, [8*ebx]
   10cff: 8b 5d 10                     	mov	ebx, dword ptr [ebp + 0x10]
   10d02: 89 ca                        	mov	edx, ecx
   10d04: c1 ea 05                     	shr	edx, 0x5
   10d07: 83 e1 1f                     	and	ecx, 0x1f
   10d0a: 8d 14 93                     	lea	edx, [ebx + 4*edx]
   10d0d: 74 19                        	je	0x10d28 <gz_unpack+0x2b8>
   10d0f: d3 e0                        	shl	eax, cl
   10d11: 8b 0a                        	mov	ecx, dword ptr [edx]
   10d13: 09 c1                        	or	ecx, eax
   10d15: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10d18: 89 0a                        	mov	dword ptr [edx], ecx
   10d1a: 73 24                        	jae	0x10d40 <gz_unpack+0x2d0>
   10d1c: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10d1f: 43                           	inc	ebx
   10d20: 89 5d f0                     	mov	dword ptr [ebp - 0x10], ebx
   10d23: e9 70 fd ff ff               	jmp	0x10a98 <gz_unpack+0x28>
   10d28: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10d2b: 89 02                        	mov	dword ptr [edx], eax
   10d2d: 72 ed                        	jb	0x10d1c <gz_unpack+0x2ac>
   10d2f: 83 c4 14                     	add	esp, 0x14
   10d32: 89 c8                        	mov	eax, ecx
   10d34: 5b                           	pop	ebx
   10d35: 5e                           	pop	esi
   10d36: 5f                           	pop	edi
   10d37: 5d                           	pop	ebp
   10d38: c3                           	ret
   10d39: 90                           	nop
   10d3a: 90                           	nop
   10d3b: 90                           	nop
   10d3c: 90                           	nop
   10d3d: 90                           	nop
   10d3e: 90                           	nop
   10d3f: 90                           	nop
   10d40: 83 c4 14                     	add	esp, 0x14
   10d43: 31 c9                        	xor	ecx, ecx
   10d45: 89 c8                        	mov	eax, ecx
   10d47: 5b                           	pop	ebx
   10d48: 5e                           	pop	esi
   10d49: 5f                           	pop	edi
   10d4a: 5d                           	pop	ebp
   10d4b: c3                           	ret
   10d4c: 90                           	nop
   10d4d: 90                           	nop
   10d4e: 90                           	nop
   10d4f: 90                           	nop
   10d50: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10d53: 8d 46 0e                     	lea	eax, [esi + 0xe]
   10d56: c1 e8 03                     	shr	eax, 0x3
   10d59: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10d5c: c1 ea 03                     	shr	edx, 0x3
   10d5f: 39 d0                        	cmp	eax, edx
   10d61: 0f 94 c0                     	sete	al
   10d64: 31 c9                        	xor	ecx, ecx
   10d66: 3b 7d 14                     	cmp	edi, dword ptr [ebp + 0x14]
   10d69: 0f 94 c1                     	sete	cl
   10d6c: 83 c4 14                     	add	esp, 0x14
   10d6f: 21 c1                        	and	ecx, eax
   10d71: 89 c8                        	mov	eax, ecx
   10d73: 5b                           	pop	ebx
   10d74: 5e                           	pop	esi
   10d75: 5f                           	pop	edi
   10d76: 5d                           	pop	ebp
   10d77: c3                           	ret
   10d78: 89 c8                        	mov	eax, ecx
   10d7a: 83 e2 01                     	and	edx, 0x1
   10d7d: c1 e8 0c                     	shr	eax, 0xc
   10d80: 8d 58 ff                     	lea	ebx, [eax - 0x1]
   10d83: 8d 42 02                     	lea	eax, [edx + 0x2]
   10d86: 88 d9                        	mov	cl, bl
   10d88: 89 f2                        	mov	edx, esi
   10d8a: d3 e0                        	shl	eax, cl
   10d8c: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10d8f: 89 f0                        	mov	eax, esi
   10d91: c1 e8 05                     	shr	eax, 0x5
   10d94: 83 e2 1f                     	and	edx, 0x1f
   10d97: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10d9a: 89 f1                        	mov	ecx, esi
   10d9c: 8b 14 87                     	mov	edx, dword ptr [edi + 4*eax]
   10d9f: d3 ea                        	shr	edx, cl
   10da1: 8b 4d ec                     	mov	ecx, dword ptr [ebp - 0x14]
   10da4: 01 d9                        	add	ecx, ebx
   10da6: 83 f9 20                     	cmp	ecx, 0x20
   10da9: 76 0d                        	jbe	0x10db8 <gz_unpack+0x348>
   10dab: 8a 4d ec                     	mov	cl, byte ptr [ebp - 0x14]
   10dae: 8b 44 87 04                  	mov	eax, dword ptr [edi + 4*eax + 0x4]
   10db2: f7 d9                        	neg	ecx
   10db4: d3 e0                        	shl	eax, cl
   10db6: 09 c2                        	or	edx, eax
   10db8: 88 d9                        	mov	cl, bl
   10dba: b8 01 00 00 00               	mov	eax, 0x1
   10dbf: d3 e0                        	shl	eax, cl
   10dc1: 48                           	dec	eax
   10dc2: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   10dc5: 21 d0                        	and	eax, edx
   10dc7: 01 de                        	add	esi, ebx
   10dc9: 8d 44 01 01                  	lea	eax, [ecx + eax + 0x1]
   10dcd: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10dd0: e9 6e fe ff ff               	jmp	0x10c43 <gz_unpack+0x1d3>
   10dd5: 8d 42 02                     	lea	eax, [edx + 0x2]
   10dd8: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10ddb: e9 d9 fd ff ff               	jmp	0x10bb9 <gz_unpack+0x149>
   10de0: 8d 8a 80 fe ff ff            	lea	ecx, [edx - 0x180]
   10de6: 83 f9 0f                     	cmp	ecx, 0xf
   10de9: 77 2d                        	ja	0x10e18 <gz_unpack+0x3a8>
   10deb: c1 e8 08                     	shr	eax, 0x8
   10dee: 83 c0 58                     	add	eax, 0x58
   10df1: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10df6: 0f 87 44 ff ff ff            	ja	0x10d40 <gz_unpack+0x2d0>
   10dfc: 83 c6 08                     	add	esi, 0x8
   10dff: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10e04: 0f 85 3e fd ff ff            	jne	0x10b48 <gz_unpack+0xd8>
   10e0a: c7 45 e8 02 01 00 00         	mov	dword ptr [ebp - 0x18], 0x102
   10e11: e9 a3 fd ff ff               	jmp	0x10bb9 <gz_unpack+0x149>
   10e16: 90                           	nop
   10e17: 90                           	nop
   10e18: 8d 82 00 ff ff ff            	lea	eax, [edx - 0x100]
   10e1e: 83 c6 09                     	add	esi, 0x9
   10e21: e9 ca fe ff ff               	jmp	0x10cf0 <gz_unpack+0x280>
   10e26: cc                           	int3
   10e27: cc                           	int3
   10e28: cc                           	int3
   10e29: cc                           	int3
   10e2a: cc                           	int3
   10e2b: cc                           	int3
   10e2c: cc                           	int3
   10e2d: cc                           	int3
   10e2e: cc                           	int3
   10e2f: cc                           	int3

00010e30 <gz_decode>:
   10e30: 55                           	push	ebp
   10e31: 89 e5                        	mov	ebp, esp
   10e33: 83 ec 28                     	sub	esp, 0x28
   10e36: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10e39: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   10e3c: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10e3f: 8d 41 ec                     	lea	eax, [ecx - 0x14]
   10e42: 3d ec 1f 00 00               	cmp	eax, 0x1fec
   10e47: 0f 87 fc 01 00 00            	ja	0x11049 <gz_decode+0x219>
   10e4d: 8b 43 08                     	mov	eax, dword ptr [ebx + 0x8]
   10e50: 25 00 00 07 00               	and	eax, 0x70000
   10e55: 3d 00 00 03 00               	cmp	eax, 0x30000
   10e5a: 0f 85 e9 01 00 00            	jne	0x11049 <gz_decode+0x219>
   10e60: 81 3b 1f 8b 08 00            	cmp	dword ptr [ebx], 0x88b1f
   10e66: 0f 85 dd 01 00 00            	jne	0x11049 <gz_decode+0x219>
   10e6c: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10e6f: 8d 34 cd c0 ff ff ff         	lea	esi, [8*ecx - 0x40]
   10e76: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   10e79: 89 f7                        	mov	edi, esi
   10e7b: c1 ef 05                     	shr	edi, 0x5
   10e7e: 89 f0                        	mov	eax, esi
   10e80: 89 7d dc                     	mov	dword ptr [ebp - 0x24], edi
   10e83: 83 e0 1f                     	and	eax, 0x1f
   10e86: 8d 3c bd 04 00 00 00         	lea	edi, [4*edi + 0x4]
   10e8d: 88 c1                        	mov	cl, al
   10e8f: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10e92: 89 7d f0                     	mov	dword ptr [ebp - 0x10], edi
   10e95: 8d 14 3b                     	lea	edx, [ebx + edi]
   10e98: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   10e9b: 8b 12                        	mov	edx, dword ptr [edx]
   10e9d: d3 ea                        	shr	edx, cl
   10e9f: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10ea2: 8d 50 10                     	lea	edx, [eax + 0x10]
   10ea5: 8d 46 30                     	lea	eax, [esi + 0x30]
   10ea8: 89 55 e0                     	mov	dword ptr [ebp - 0x20], edx
   10eab: 89 c1                        	mov	ecx, eax
   10ead: c1 e8 05                     	shr	eax, 0x5
   10eb0: 83 e1 1f                     	and	ecx, 0x1f
   10eb3: 89 4d d8                     	mov	dword ptr [ebp - 0x28], ecx
   10eb6: 8b 3c 83                     	mov	edi, dword ptr [ebx + 4*eax]
   10eb9: d3 ef                        	shr	edi, cl
   10ebb: 89 f9                        	mov	ecx, edi
   10ebd: 83 fa 20                     	cmp	edx, 0x20
   10ec0: 0f 86 8c 01 00 00            	jbe	0x11052 <gz_decode+0x222>
   10ec6: 8b 45 f0                     	mov	eax, dword ptr [ebp - 0x10]
   10ec9: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10ecc: 8b 44 03 04                  	mov	eax, dword ptr [ebx + eax + 0x4]
   10ed0: c1 e0 08                     	shl	eax, 0x8
   10ed3: 09 d0                        	or	eax, edx
   10ed5: 89 c7                        	mov	edi, eax
   10ed7: 81 e7 ff ff 00 00            	and	edi, 0xffff
   10edd: 66 3d 00 10                  	cmp	ax, 0x1000
   10ee1: 0f 97 45 f0                  	seta	byte ptr [ebp - 0x10]
   10ee5: 66 85 c9                     	test	cx, cx
   10ee8: 0f 85 55 01 00 00            	jne	0x11043 <gz_decode+0x213>
   10eee: 80 7d f0 00                  	cmp	byte ptr [ebp - 0x10], 0x0
   10ef2: 0f 85 4b 01 00 00            	jne	0x11043 <gz_decode+0x213>
   10ef8: 57                           	push	edi
   10ef9: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10efc: 50                           	push	eax
   10efd: 56                           	push	esi
   10efe: 53                           	push	ebx
   10eff: e8 6c fb ff ff               	call	0x10a70 <gz_unpack>
   10f04: 83 c4 10                     	add	esp, 0x10
   10f07: 85 c0                        	test	eax, eax
   10f09: 0f 84 74 01 00 00            	je	0x11083 <gz_decode+0x253>
   10f0f: 8b 45 dc                     	mov	eax, dword ptr [ebp - 0x24]
   10f12: 8a 4d e8                     	mov	cl, byte ptr [ebp - 0x18]
   10f15: 8b 04 83                     	mov	eax, dword ptr [ebx + 4*eax]
   10f18: d3 e8                        	shr	eax, cl
   10f1a: 89 c2                        	mov	edx, eax
   10f1c: 8d 46 10                     	lea	eax, [esi + 0x10]
   10f1f: 89 c1                        	mov	ecx, eax
   10f21: c1 e8 05                     	shr	eax, 0x5
   10f24: 83 e1 1f                     	and	ecx, 0x1f
   10f27: 8b 34 83                     	mov	esi, dword ptr [ebx + 4*eax]
   10f2a: d3 ee                        	shr	esi, cl
   10f2c: 83 7d e0 20                  	cmp	dword ptr [ebp - 0x20], 0x20
   10f30: 0f 86 55 01 00 00            	jbe	0x1108b <gz_decode+0x25b>
   10f36: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10f39: 8b 00                        	mov	eax, dword ptr [eax]
   10f3b: c1 e0 08                     	shl	eax, 0x8
   10f3e: 09 d0                        	or	eax, edx
   10f40: 25 ff ff 00 00               	and	eax, 0xffff
   10f45: 89 c2                        	mov	edx, eax
   10f47: 89 d0                        	mov	eax, edx
   10f49: 31 c9                        	xor	ecx, ecx
   10f4b: c1 e6 10                     	shl	esi, 0x10
   10f4e: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10f51: 09 f0                        	or	eax, esi
   10f53: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   10f56: 90                           	nop
   10f57: 90                           	nop
   10f58: 89 c8                        	mov	eax, ecx
   10f5a: 89 cb                        	mov	ebx, ecx
   10f5c: d1 eb                        	shr	ebx
   10f5e: 83 e0 01                     	and	eax, 0x1
   10f61: f7 d8                        	neg	eax
   10f63: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10f68: 31 d8                        	xor	eax, ebx
   10f6a: 89 c3                        	mov	ebx, eax
   10f6c: 83 e0 01                     	and	eax, 0x1
   10f6f: f7 d8                        	neg	eax
   10f71: d1 eb                        	shr	ebx
   10f73: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10f78: 31 c3                        	xor	ebx, eax
   10f7a: 89 d8                        	mov	eax, ebx
   10f7c: 83 e3 01                     	and	ebx, 0x1
   10f7f: f7 db                        	neg	ebx
   10f81: d1 e8                        	shr	eax
   10f83: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10f89: 31 d8                        	xor	eax, ebx
   10f8b: 89 c3                        	mov	ebx, eax
   10f8d: 83 e0 01                     	and	eax, 0x1
   10f90: f7 d8                        	neg	eax
   10f92: d1 eb                        	shr	ebx
   10f94: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10f99: 31 c3                        	xor	ebx, eax
   10f9b: 89 d8                        	mov	eax, ebx
   10f9d: 83 e3 01                     	and	ebx, 0x1
   10fa0: f7 db                        	neg	ebx
   10fa2: d1 e8                        	shr	eax
   10fa4: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10faa: 31 d8                        	xor	eax, ebx
   10fac: 89 c3                        	mov	ebx, eax
   10fae: 83 e0 01                     	and	eax, 0x1
   10fb1: f7 d8                        	neg	eax
   10fb3: d1 eb                        	shr	ebx
   10fb5: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10fba: 31 c3                        	xor	ebx, eax
   10fbc: 89 d8                        	mov	eax, ebx
   10fbe: 83 e3 01                     	and	ebx, 0x1
   10fc1: d1 e8                        	shr	eax
   10fc3: f7 db                        	neg	ebx
   10fc5: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10fcb: 31 d8                        	xor	eax, ebx
   10fcd: 89 c3                        	mov	ebx, eax
   10fcf: 83 e0 01                     	and	eax, 0x1
   10fd2: f7 d8                        	neg	eax
   10fd4: d1 eb                        	shr	ebx
   10fd6: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10fdb: 31 c3                        	xor	ebx, eax
   10fdd: 89 1c 8a                     	mov	dword ptr [edx + 4*ecx], ebx
   10fe0: 41                           	inc	ecx
   10fe1: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10fe7: 0f 85 6b ff ff ff            	jne	0x10f58 <gz_decode+0x128>
   10fed: 31 f6                        	xor	esi, esi
   10fef: 89 55 14                     	mov	dword ptr [ebp + 0x14], edx
   10ff2: bb ff ff ff ff               	mov	ebx, 0xffffffff
   10ff7: 85 ff                        	test	edi, edi
   10ff9: 74 33                        	je	0x1102e <gz_decode+0x1fe>
   10ffb: 89 f0                        	mov	eax, esi
   10ffd: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   11000: c1 e8 02                     	shr	eax, 0x2
   11003: 8d 0c f5 00 00 00 00         	lea	ecx, [8*esi]
   1100a: 83 e1 18                     	and	ecx, 0x18
   1100d: 46                           	inc	esi
   1100e: 8b 04 82                     	mov	eax, dword ptr [edx + 4*eax]
   11011: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   11014: d3 e8                        	shr	eax, cl
   11016: 31 d8                        	xor	eax, ebx
   11018: c1 eb 08                     	shr	ebx, 0x8
   1101b: 25 ff 00 00 00               	and	eax, 0xff
   11020: 8b 0c 82                     	mov	ecx, dword ptr [edx + 4*eax]
   11023: 31 cb                        	xor	ebx, ecx
   11025: 39 fe                        	cmp	esi, edi
   11027: 75 d2                        	jne	0x10ffb <gz_decode+0x1cb>
   11029: 89 df                        	mov	edi, ebx
   1102b: 83 f7 ff                     	xor	edi, -0x1
   1102e: 31 c0                        	xor	eax, eax
   11030: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   11033: 39 7d f0                     	cmp	dword ptr [ebp - 0x10], edi
   11036: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   11039: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   1103c: 89 ec                        	mov	esp, ebp
   1103e: 0f 94 c0                     	sete	al
   11041: 5d                           	pop	ebp
   11042: c3                           	ret
   11043: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   11046: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   11049: 31 c0                        	xor	eax, eax
   1104b: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   1104e: 89 ec                        	mov	esp, ebp
   11050: 5d                           	pop	ebp
   11051: c3                           	ret
   11052: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   11055: 89 d7                        	mov	edi, edx
   11057: 81 e7 ff ff 00 00            	and	edi, 0xffff
   1105d: 66 81 fa 00 10               	cmp	dx, 0x1000
   11062: 8b 55 d8                     	mov	edx, dword ptr [ebp - 0x28]
   11065: 0f 97 45 f0                  	seta	byte ptr [ebp - 0x10]
   11069: 83 c2 10                     	add	edx, 0x10
   1106c: 83 fa 20                     	cmp	edx, 0x20
   1106f: 0f 86 70 fe ff ff            	jbe	0x10ee5 <gz_decode+0xb5>
   11075: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   11079: c1 e0 08                     	shl	eax, 0x8
   1107c: 09 c1                        	or	ecx, eax
   1107e: e9 62 fe ff ff               	jmp	0x10ee5 <gz_decode+0xb5>
   11083: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   11086: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   11089: eb c0                        	jmp	0x1104b <gz_decode+0x21b>
   1108b: 83 c1 10                     	add	ecx, 0x10
   1108e: 81 e2 ff ff 00 00            	and	edx, 0xffff
   11094: 83 f9 20                     	cmp	ecx, 0x20
   11097: 0f 86 aa fe ff ff            	jbe	0x10f47 <gz_decode+0x117>
   1109d: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   110a1: c1 e0 08                     	shl	eax, 0x8
   110a4: 09 c6                        	or	esi, eax
   110a6: e9 9c fe ff ff               	jmp	0x10f47 <gz_decode+0x117>
