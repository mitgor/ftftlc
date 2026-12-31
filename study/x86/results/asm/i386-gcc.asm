
build/x86/i386-gcc:	file format elf32-i386

Disassembly of section .text:

00010000 <gz_symbol>:
   10000: 55                           	push	ebp
   10001: 89 e5                        	mov	ebp, esp
   10003: 57                           	push	edi
   10004: 56                           	push	esi
   10005: 53                           	push	ebx
   10006: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10009: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   1000c: 89 c1                        	mov	ecx, eax
   1000e: 83 e1 1f                     	and	ecx, 0x1f
   10011: 89 c3                        	mov	ebx, eax
   10013: c1 eb 05                     	shr	ebx, 0x5
   10016: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10019: 8d 34 9e                     	lea	esi, [esi + 4*ebx]
   1001c: 81 ff 8f 00 00 00            	cmp	edi, 0x8f
   10022: 0f 86 f4 00 00 00            	jbe	0x1011c <gz_symbol+0x11c>
   10028: 81 ff ff 00 00 00            	cmp	edi, 0xff
   1002e: 0f 86 3c 01 00 00            	jbe	0x10170 <gz_symbol+0x170>
   10034: 81 ff 17 01 00 00            	cmp	edi, 0x117
   1003a: 76 74                        	jbe	0x100b0 <gz_symbol+0xb0>
   1003c: 8d 57 a8                     	lea	edx, [edi - 0x58]
   1003f: 8d bc 3f 50 ff ff ff         	lea	edi, [edi + edi - 0xb0]
   10046: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   1004c: d1 ea                        	shr	edx
   1004e: 81 e2 55 55 00 00            	and	edx, 0x5555
   10054: 09 fa                        	or	edx, edi
   10056: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   1005d: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   10063: c1 ea 02                     	shr	edx, 0x2
   10066: 81 e2 33 33 00 00            	and	edx, 0x3333
   1006c: 09 fa                        	or	edx, edi
   1006e: 89 d7                        	mov	edi, edx
   10070: c1 e7 04                     	shl	edi, 0x4
   10073: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   10079: c1 ea 04                     	shr	edx, 0x4
   1007c: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   10082: 09 fa                        	or	edx, edi
   10084: 0f b6 d2                     	movzx	edx, dl
   10087: 85 c9                        	test	ecx, ecx
   10089: 0f 84 d4 00 00 00            	je	0x10163 <gz_symbol+0x163>
   1008f: 89 d7                        	mov	edi, edx
   10091: d3 e7                        	shl	edi, cl
   10093: 09 3e                        	or	dword ptr [esi], edi
   10095: 8d 71 08                     	lea	esi, [ecx + 0x8]
   10098: 83 fe 20                     	cmp	esi, 0x20
   1009b: 76 0b                        	jbe	0x100a8 <gz_symbol+0xa8>
   1009d: f7 d9                        	neg	ecx
   1009f: d3 ea                        	shr	edx, cl
   100a1: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   100a4: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   100a8: 83 c0 08                     	add	eax, 0x8
   100ab: 5b                           	pop	ebx
   100ac: 5e                           	pop	esi
   100ad: 5f                           	pop	edi
   100ae: 5d                           	pop	ebp
   100af: c3                           	ret
   100b0: 8d 97 00 ff ff ff            	lea	edx, [edi - 0x100]
   100b6: 8d bc 3f 00 fe ff ff         	lea	edi, [edi + edi - 0x200]
   100bd: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   100c3: d1 ea                        	shr	edx
   100c5: 81 e2 55 55 00 00            	and	edx, 0x5555
   100cb: 09 fa                        	or	edx, edi
   100cd: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   100d4: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   100da: c1 ea 02                     	shr	edx, 0x2
   100dd: 81 e2 33 33 00 00            	and	edx, 0x3333
   100e3: 09 fa                        	or	edx, edi
   100e5: 89 d7                        	mov	edi, edx
   100e7: c1 e7 04                     	shl	edi, 0x4
   100ea: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   100f0: c1 ea 04                     	shr	edx, 0x4
   100f3: 09 fa                        	or	edx, edi
   100f5: d1 ea                        	shr	edx
   100f7: 85 c9                        	test	ecx, ecx
   100f9: 74 71                        	je	0x1016c <gz_symbol+0x16c>
   100fb: 89 d7                        	mov	edi, edx
   100fd: d3 e7                        	shl	edi, cl
   100ff: 09 3e                        	or	dword ptr [esi], edi
   10101: 8d 71 07                     	lea	esi, [ecx + 0x7]
   10104: 83 fe 20                     	cmp	esi, 0x20
   10107: 76 0b                        	jbe	0x10114 <gz_symbol+0x114>
   10109: f7 d9                        	neg	ecx
   1010b: d3 ea                        	shr	edx, cl
   1010d: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10110: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   10114: 83 c0 07                     	add	eax, 0x7
   10117: 5b                           	pop	ebx
   10118: 5e                           	pop	esi
   10119: 5f                           	pop	edi
   1011a: 5d                           	pop	ebp
   1011b: c3                           	ret
   1011c: 8d 57 30                     	lea	edx, [edi + 0x30]
   1011f: 8d 7c 3f 60                  	lea	edi, [edi + edi + 0x60]
   10123: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   10129: d1 ea                        	shr	edx
   1012b: 81 e2 55 55 00 00            	and	edx, 0x5555
   10131: 09 fa                        	or	edx, edi
   10133: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   1013a: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   10140: c1 ea 02                     	shr	edx, 0x2
   10143: 81 e2 33 33 00 00            	and	edx, 0x3333
   10149: 09 fa                        	or	edx, edi
   1014b: 89 d7                        	mov	edi, edx
   1014d: c1 e7 04                     	shl	edi, 0x4
   10150: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   10156: c1 ea 04                     	shr	edx, 0x4
   10159: 09 fa                        	or	edx, edi
   1015b: 85 c9                        	test	ecx, ecx
   1015d: 0f 85 2c ff ff ff            	jne	0x1008f <gz_symbol+0x8f>
   10163: 89 16                        	mov	dword ptr [esi], edx
   10165: e9 3e ff ff ff               	jmp	0x100a8 <gz_symbol+0xa8>
   1016a: 90                           	nop
   1016b: 90                           	nop
   1016c: 89 16                        	mov	dword ptr [esi], edx
   1016e: eb a4                        	jmp	0x10114 <gz_symbol+0x114>
   10170: 8d 97 00 01 00 00            	lea	edx, [edi + 0x100]
   10176: 8d bc 3f 00 02 00 00         	lea	edi, [edi + edi + 0x200]
   1017d: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   10183: d1 ea                        	shr	edx
   10185: 81 e2 55 55 00 00            	and	edx, 0x5555
   1018b: 09 fa                        	or	edx, edi
   1018d: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   10194: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   1019a: c1 ea 02                     	shr	edx, 0x2
   1019d: 81 e2 33 33 00 00            	and	edx, 0x3333
   101a3: 09 fa                        	or	edx, edi
   101a5: 89 d7                        	mov	edi, edx
   101a7: c1 e7 04                     	shl	edi, 0x4
   101aa: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   101b0: c1 ea 04                     	shr	edx, 0x4
   101b3: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   101b9: 09 d7                        	or	edi, edx
   101bb: 8d 14 3f                     	lea	edx, [edi + edi]
   101be: 81 e2 ff 01 00 00            	and	edx, 0x1ff
   101c4: 83 ca 01                     	or	edx, 0x1
   101c7: 85 c9                        	test	ecx, ecx
   101c9: 75 0d                        	jne	0x101d8 <gz_symbol+0x1d8>
   101cb: 89 16                        	mov	dword ptr [esi], edx
   101cd: 83 c0 09                     	add	eax, 0x9
   101d0: 5b                           	pop	ebx
   101d1: 5e                           	pop	esi
   101d2: 5f                           	pop	edi
   101d3: 5d                           	pop	ebp
   101d4: c3                           	ret
   101d5: 90                           	nop
   101d6: 90                           	nop
   101d7: 90                           	nop
   101d8: 89 d7                        	mov	edi, edx
   101da: d3 e7                        	shl	edi, cl
   101dc: 09 3e                        	or	dword ptr [esi], edi
   101de: 8d 71 09                     	lea	esi, [ecx + 0x9]
   101e1: 83 fe 20                     	cmp	esi, 0x20
   101e4: 76 e7                        	jbe	0x101cd <gz_symbol+0x1cd>
   101e6: f7 d9                        	neg	ecx
   101e8: d3 ea                        	shr	edx, cl
   101ea: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   101ed: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   101f1: eb da                        	jmp	0x101cd <gz_symbol+0x1cd>
   101f3: cc                           	int3

000101f4 <gz_length>:
   101f4: 55                           	push	ebp
   101f5: 89 e5                        	mov	ebp, esp
   101f7: 83 ec 28                     	sub	esp, 0x28
   101fa: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   101fd: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10200: 3d 02 01 00 00               	cmp	eax, 0x102
   10205: 0f 84 fd 00 00 00            	je	0x10308 <gz_length+0x114>
   1020b: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   1020e: 8d 78 fd                     	lea	edi, [eax - 0x3]
   10211: 83 ff 07                     	cmp	edi, 0x7
   10214: 0f 86 9e 00 00 00            	jbe	0x102b8 <gz_length+0xc4>
   1021a: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   1021d: 89 f8                        	mov	eax, edi
   1021f: d1 e8                        	shr	eax
   10221: bb 01 00 00 00               	mov	ebx, 0x1
   10226: 89 d9                        	mov	ecx, ebx
   10228: 83 ff 0f                     	cmp	edi, 0xf
   1022b: 0f 86 23 01 00 00            	jbe	0x10354 <gz_length+0x160>
   10231: 90                           	nop
   10232: 90                           	nop
   10233: 90                           	nop
   10234: 41                           	inc	ecx
   10235: 89 f8                        	mov	eax, edi
   10237: d3 e8                        	shr	eax, cl
   10239: 83 f8 07                     	cmp	eax, 0x7
   1023c: 77 f6                        	ja	0x10234 <gz_length+0x40>
   1023e: 89 cb                        	mov	ebx, ecx
   10240: 8d 14 8d 00 00 00 00         	lea	edx, [4*ecx]
   10247: be 01 00 00 00               	mov	esi, 0x1
   1024c: d3 e6                        	shl	esi, cl
   1024e: 4e                           	dec	esi
   1024f: 51                           	push	ecx
   10250: 8d 84 10 01 01 00 00         	lea	eax, [eax + edx + 0x101]
   10257: 50                           	push	eax
   10258: ff 75 0c                     	push	dword ptr [ebp + 0xc]
   1025b: ff 75 08                     	push	dword ptr [ebp + 0x8]
   1025e: e8 9d fd ff ff               	call	0x10000 <gz_symbol>
   10263: 21 f7                        	and	edi, esi
   10265: 89 c6                        	mov	esi, eax
   10267: c1 ee 05                     	shr	esi, 0x5
   1026a: 89 75 e0                     	mov	dword ptr [ebp - 0x20], esi
   1026d: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10270: 8d 14 b2                     	lea	edx, [edx + 4*esi]
   10273: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   10276: 83 c4 10                     	add	esp, 0x10
   10279: 89 c1                        	mov	ecx, eax
   1027b: 83 e1 1f                     	and	ecx, 0x1f
   1027e: 74 34                        	je	0x102b4 <gz_length+0xc0>
   10280: 8b 12                        	mov	edx, dword ptr [edx]
   10282: 89 fe                        	mov	esi, edi
   10284: d3 e6                        	shl	esi, cl
   10286: 09 f2                        	or	edx, esi
   10288: 89 d6                        	mov	esi, edx
   1028a: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   1028d: 89 32                        	mov	dword ptr [edx], esi
   1028f: 8d 14 19                     	lea	edx, [ecx + ebx]
   10292: 83 fa 20                     	cmp	edx, 0x20
   10295: 76 10                        	jbe	0x102a7 <gz_length+0xb3>
   10297: f7 d9                        	neg	ecx
   10299: 89 fa                        	mov	edx, edi
   1029b: d3 ea                        	shr	edx, cl
   1029d: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   102a0: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   102a3: 89 54 b7 04                  	mov	dword ptr [edi + 4*esi + 0x4], edx
   102a7: 01 d8                        	add	eax, ebx
   102a9: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   102ac: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   102af: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   102b2: c9                           	leave
   102b3: c3                           	ret
   102b4: 31 d2                        	xor	edx, edx
   102b6: eb ca                        	jmp	0x10282 <gz_length+0x8e>
   102b8: 8d 54 00 fc                  	lea	edx, [eax + eax - 0x4]
   102bc: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   102c2: 83 e8 02                     	sub	eax, 0x2
   102c5: d1 e8                        	shr	eax
   102c7: 25 55 55 00 00               	and	eax, 0x5555
   102cc: 09 c2                        	or	edx, eax
   102ce: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   102d5: 25 cc cc 00 00               	and	eax, 0xcccc
   102da: c1 ea 02                     	shr	edx, 0x2
   102dd: 09 d0                        	or	eax, edx
   102df: c1 e0 03                     	shl	eax, 0x3
   102e2: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   102e5: c1 eb 05                     	shr	ebx, 0x5
   102e8: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   102eb: 8d 14 9a                     	lea	edx, [edx + 4*ebx]
   102ee: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   102f1: 83 e1 1f                     	and	ecx, 0x1f
   102f4: 75 3a                        	jne	0x10330 <gz_length+0x13c>
   102f6: 89 02                        	mov	dword ptr [edx], eax
   102f8: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   102fb: 83 c0 07                     	add	eax, 0x7
   102fe: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10301: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10304: c9                           	leave
   10305: c3                           	ret
   10306: 90                           	nop
   10307: 90                           	nop
   10308: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1030b: c1 e8 05                     	shr	eax, 0x5
   1030e: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10311: 8d 1c 83                     	lea	ebx, [ebx + 4*eax]
   10314: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10317: 83 e1 1f                     	and	ecx, 0x1f
   1031a: 75 47                        	jne	0x10363 <gz_length+0x16f>
   1031c: c7 03 a3 00 00 00            	mov	dword ptr [ebx], 0xa3
   10322: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10325: 83 c0 08                     	add	eax, 0x8
   10328: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   1032b: c9                           	leave
   1032c: c3                           	ret
   1032d: 90                           	nop
   1032e: 90                           	nop
   1032f: 90                           	nop
   10330: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10333: 89 c6                        	mov	esi, eax
   10335: d3 e6                        	shl	esi, cl
   10337: 09 32                        	or	dword ptr [edx], esi
   10339: 8d 51 07                     	lea	edx, [ecx + 0x7]
   1033c: 83 fa 20                     	cmp	edx, 0x20
   1033f: 76 4d                        	jbe	0x1038e <gz_length+0x19a>
   10341: f7 d9                        	neg	ecx
   10343: d3 e8                        	shr	eax, cl
   10345: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10348: 89 44 9a 04                  	mov	dword ptr [edx + 4*ebx + 0x4], eax
   1034c: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1034f: eb a7                        	jmp	0x102f8 <gz_length+0x104>
   10351: 90                           	nop
   10352: 90                           	nop
   10353: 90                           	nop
   10354: be 01 00 00 00               	mov	esi, 0x1
   10359: ba 04 00 00 00               	mov	edx, 0x4
   1035e: e9 ec fe ff ff               	jmp	0x1024f <gz_length+0x5b>
   10363: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10366: ba a3 00 00 00               	mov	edx, 0xa3
   1036b: 89 d6                        	mov	esi, edx
   1036d: d3 e6                        	shl	esi, cl
   1036f: 09 33                        	or	dword ptr [ebx], esi
   10371: 8d 59 08                     	lea	ebx, [ecx + 0x8]
   10374: 83 fb 20                     	cmp	ebx, 0x20
   10377: 76 10                        	jbe	0x10389 <gz_length+0x195>
   10379: f7 d9                        	neg	ecx
   1037b: d3 ea                        	shr	edx, cl
   1037d: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10380: 89 54 83 04                  	mov	dword ptr [ebx + 4*eax + 0x4], edx
   10384: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10387: eb 99                        	jmp	0x10322 <gz_length+0x12e>
   10389: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1038c: eb 94                        	jmp	0x10322 <gz_length+0x12e>
   1038e: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10391: e9 62 ff ff ff               	jmp	0x102f8 <gz_length+0x104>
   10396: cc                           	int3
   10397: cc                           	int3

00010398 <gz_distance>:
   10398: 55                           	push	ebp
   10399: 89 e5                        	mov	ebp, esp
   1039b: 57                           	push	edi
   1039c: 56                           	push	esi
   1039d: 53                           	push	ebx
   1039e: 83 ec 18                     	sub	esp, 0x18
   103a1: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   103a4: 8d 70 ff                     	lea	esi, [eax - 0x1]
   103a7: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   103aa: 83 e0 1f                     	and	eax, 0x1f
   103ad: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   103b0: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   103b3: c1 e8 05                     	shr	eax, 0x5
   103b6: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   103b9: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   103bc: 8d 04 87                     	lea	eax, [edi + 4*eax]
   103bf: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   103c2: 89 f3                        	mov	ebx, esi
   103c4: d1 eb                        	shr	ebx
   103c6: 83 fe 03                     	cmp	esi, 0x3
   103c9: 0f 86 09 01 00 00            	jbe	0x104d8 <gz_distance+0x140>
   103cf: b8 01 00 00 00               	mov	eax, 0x1
   103d4: 89 c1                        	mov	ecx, eax
   103d6: 83 fb 03                     	cmp	ebx, 0x3
   103d9: 0f 86 4d 01 00 00            	jbe	0x1052c <gz_distance+0x194>
   103df: 90                           	nop
   103e0: 41                           	inc	ecx
   103e1: 89 f3                        	mov	ebx, esi
   103e3: d3 eb                        	shr	ebx, cl
   103e5: 83 fb 03                     	cmp	ebx, 0x3
   103e8: 77 f6                        	ja	0x103e0 <gz_distance+0x48>
   103ea: 89 c8                        	mov	eax, ecx
   103ec: 8d 14 09                     	lea	edx, [ecx + ecx]
   103ef: bf 01 00 00 00               	mov	edi, 0x1
   103f4: d3 e7                        	shl	edi, cl
   103f6: 4f                           	dec	edi
   103f7: 01 da                        	add	edx, ebx
   103f9: 8d 1c 12                     	lea	ebx, [edx + edx]
   103fc: 81 e3 aa aa 00 00            	and	ebx, 0xaaaa
   10402: d1 ea                        	shr	edx
   10404: 81 e2 55 55 00 00            	and	edx, 0x5555
   1040a: 09 da                        	or	edx, ebx
   1040c: 8d 1c 95 00 00 00 00         	lea	ebx, [4*edx]
   10413: 81 e3 cc cc 00 00            	and	ebx, 0xcccc
   10419: c1 ea 02                     	shr	edx, 0x2
   1041c: 89 d1                        	mov	ecx, edx
   1041e: 81 e1 33 33 00 00            	and	ecx, 0x3333
   10424: 09 d9                        	or	ecx, ebx
   10426: 89 ca                        	mov	edx, ecx
   10428: c1 e2 04                     	shl	edx, 0x4
   1042b: 81 e2 f0 f0 00 00            	and	edx, 0xf0f0
   10431: c1 e9 04                     	shr	ecx, 0x4
   10434: 81 e1 0f 0f 00 00            	and	ecx, 0xf0f
   1043a: 09 ca                        	or	edx, ecx
   1043c: c1 ea 03                     	shr	edx, 0x3
   1043f: 83 e2 1f                     	and	edx, 0x1f
   10442: 21 f7                        	and	edi, esi
   10444: 8b 75 0c                     	mov	esi, dword ptr [ebp + 0xc]
   10447: 83 c6 05                     	add	esi, 0x5
   1044a: 89 75 e4                     	mov	dword ptr [ebp - 0x1c], esi
   1044d: 89 f3                        	mov	ebx, esi
   1044f: 83 e3 1f                     	and	ebx, 0x1f
   10452: c1 ee 05                     	shr	esi, 0x5
   10455: 89 75 dc                     	mov	dword ptr [ebp - 0x24], esi
   10458: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   1045b: 8d 0c b1                     	lea	ecx, [ecx + 4*esi]
   1045e: 89 4d e8                     	mov	dword ptr [ebp - 0x18], ecx
   10461: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   10464: 85 f6                        	test	esi, esi
   10466: 74 64                        	je	0x104cc <gz_distance+0x134>
   10468: 89 d6                        	mov	esi, edx
   1046a: 8a 4d f0                     	mov	cl, byte ptr [ebp - 0x10]
   1046d: d3 e6                        	shl	esi, cl
   1046f: 89 f1                        	mov	ecx, esi
   10471: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   10474: 09 0e                        	or	dword ptr [esi], ecx
   10476: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   10479: 8d 4e 05                     	lea	ecx, [esi + 0x5]
   1047c: 83 f9 20                     	cmp	ecx, 0x20
   1047f: 76 10                        	jbe	0x10491 <gz_distance+0xf9>
   10481: 89 f1                        	mov	ecx, esi
   10483: f7 d9                        	neg	ecx
   10485: d3 ea                        	shr	edx, cl
   10487: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   1048a: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   1048d: 89 54 b1 04                  	mov	dword ptr [ecx + 4*esi + 0x4], edx
   10491: 85 db                        	test	ebx, ebx
   10493: 0f 85 a2 00 00 00            	jne	0x1053b <gz_distance+0x1a3>
   10499: 31 d2                        	xor	edx, edx
   1049b: 89 fe                        	mov	esi, edi
   1049d: 88 d9                        	mov	cl, bl
   1049f: d3 e6                        	shl	esi, cl
   104a1: 09 f2                        	or	edx, esi
   104a3: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   104a6: 89 16                        	mov	dword ptr [esi], edx
   104a8: 8d 14 18                     	lea	edx, [eax + ebx]
   104ab: 83 fa 20                     	cmp	edx, 0x20
   104ae: 76 10                        	jbe	0x104c0 <gz_distance+0x128>
   104b0: f7 d9                        	neg	ecx
   104b2: d3 ef                        	shr	edi, cl
   104b4: 89 fa                        	mov	edx, edi
   104b6: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   104b9: 8b 4d dc                     	mov	ecx, dword ptr [ebp - 0x24]
   104bc: 89 54 8f 04                  	mov	dword ptr [edi + 4*ecx + 0x4], edx
   104c0: 03 45 e4                     	add	eax, dword ptr [ebp - 0x1c]
   104c3: 83 c4 18                     	add	esp, 0x18
   104c6: 5b                           	pop	ebx
   104c7: 5e                           	pop	esi
   104c8: 5f                           	pop	edi
   104c9: 5d                           	pop	ebp
   104ca: c3                           	ret
   104cb: 90                           	nop
   104cc: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   104cf: 89 16                        	mov	dword ptr [esi], edx
   104d1: 8b 11                        	mov	edx, dword ptr [ecx]
   104d3: eb c6                        	jmp	0x1049b <gz_distance+0x103>
   104d5: 90                           	nop
   104d6: 90                           	nop
   104d7: 90                           	nop
   104d8: 8d 04 36                     	lea	eax, [esi + esi]
   104db: 25 aa aa 00 00               	and	eax, 0xaaaa
   104e0: 09 d8                        	or	eax, ebx
   104e2: c1 e0 0e                     	shl	eax, 0xe
   104e5: c1 e8 0b                     	shr	eax, 0xb
   104e8: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   104eb: 85 ff                        	test	edi, edi
   104ed: 74 35                        	je	0x10524 <gz_distance+0x18c>
   104ef: 89 c2                        	mov	edx, eax
   104f1: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   104f4: 89 f9                        	mov	ecx, edi
   104f6: d3 e2                        	shl	edx, cl
   104f8: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   104fb: 09 16                        	or	dword ptr [esi], edx
   104fd: 8d 57 05                     	lea	edx, [edi + 0x5]
   10500: 83 fa 20                     	cmp	edx, 0x20
   10503: 76 0e                        	jbe	0x10513 <gz_distance+0x17b>
   10505: f7 d9                        	neg	ecx
   10507: d3 e8                        	shr	eax, cl
   10509: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   1050c: 8b 55 e0                     	mov	edx, dword ptr [ebp - 0x20]
   1050f: 89 44 97 04                  	mov	dword ptr [edi + 4*edx + 0x4], eax
   10513: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10516: 83 c0 05                     	add	eax, 0x5
   10519: 83 c4 18                     	add	esp, 0x18
   1051c: 5b                           	pop	ebx
   1051d: 5e                           	pop	esi
   1051e: 5f                           	pop	edi
   1051f: 5d                           	pop	ebp
   10520: c3                           	ret
   10521: 90                           	nop
   10522: 90                           	nop
   10523: 90                           	nop
   10524: 8b 7d ec                     	mov	edi, dword ptr [ebp - 0x14]
   10527: 89 07                        	mov	dword ptr [edi], eax
   10529: eb e8                        	jmp	0x10513 <gz_distance+0x17b>
   1052b: 90                           	nop
   1052c: bf 01 00 00 00               	mov	edi, 0x1
   10531: ba 02 00 00 00               	mov	edx, 0x2
   10536: e9 bc fe ff ff               	jmp	0x103f7 <gz_distance+0x5f>
   1053b: 8b 55 e8                     	mov	edx, dword ptr [ebp - 0x18]
   1053e: 8b 12                        	mov	edx, dword ptr [edx]
   10540: e9 56 ff ff ff               	jmp	0x1049b <gz_distance+0x103>
   10545: cc                           	int3
   10546: cc                           	int3
   10547: cc                           	int3

00010548 <gz_block>:
   10548: 55                           	push	ebp
   10549: 89 e5                        	mov	ebp, esp
   1054b: 83 ec 38                     	sub	esp, 0x38
   1054e: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   10551: 8d 90 00 10 00 00            	lea	edx, [eax + 0x1000]
   10557: 90                           	nop
   10558: c7 00 00 00 00 00            	mov	dword ptr [eax], 0x0
   1055e: c7 40 04 00 00 00 00         	mov	dword ptr [eax + 0x4], 0x0
   10565: 83 c0 08                     	add	eax, 0x8
   10568: 39 c2                        	cmp	edx, eax
   1056a: 75 ec                        	jne	0x10558 <gz_block+0x10>
   1056c: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   1056f: 81 48 08 00 00 03 00         	or	dword ptr [eax + 0x8], 0x30000
   10576: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10579: 85 c9                        	test	ecx, ecx
   1057b: 0f 84 d4 01 00 00            	je	0x10755 <gz_block+0x20d>
   10581: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   10584: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10587: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   1058a: c7 45 d8 53 00 00 00         	mov	dword ptr [ebp - 0x28], 0x53
   10591: 31 f6                        	xor	esi, esi
   10593: eb 2f                        	jmp	0x105c4 <gz_block+0x7c>
   10595: 90                           	nop
   10596: 90                           	nop
   10597: 90                           	nop
   10598: 50                           	push	eax
   10599: 8b 45 d4                     	mov	eax, dword ptr [ebp - 0x2c]
   1059c: 8b 00                        	mov	eax, dword ptr [eax]
   1059e: 8a 4d d0                     	mov	cl, byte ptr [ebp - 0x30]
   105a1: d3 e8                        	shr	eax, cl
   105a3: 0f b6 c0                     	movzx	eax, al
   105a6: 50                           	push	eax
   105a7: ff 75 d8                     	push	dword ptr [ebp - 0x28]
   105aa: ff 75 10                     	push	dword ptr [ebp + 0x10]
   105ad: e8 4e fa ff ff               	call	0x10000 <gz_symbol>
   105b2: 89 45 d8                     	mov	dword ptr [ebp - 0x28], eax
   105b5: 83 c4 10                     	add	esp, 0x10
   105b8: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   105bb: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   105be: 0f 83 4e 01 00 00            	jae	0x10712 <gz_block+0x1ca>
   105c4: 8d 4e 02                     	lea	ecx, [esi + 0x2]
   105c7: 8d 7e 01                     	lea	edi, [esi + 0x1]
   105ca: 89 7d e0                     	mov	dword ptr [ebp - 0x20], edi
   105cd: 8d 3c f5 00 00 00 00         	lea	edi, [8*esi]
   105d4: 89 7d e4                     	mov	dword ptr [ebp - 0x1c], edi
   105d7: 89 f0                        	mov	eax, esi
   105d9: 83 e0 fc                     	and	eax, -0x4
   105dc: 03 45 08                     	add	eax, dword ptr [ebp + 0x8]
   105df: 89 c3                        	mov	ebx, eax
   105e1: 89 45 d4                     	mov	dword ptr [ebp - 0x2c], eax
   105e4: 89 f8                        	mov	eax, edi
   105e6: 83 e0 18                     	and	eax, 0x18
   105e9: 89 c2                        	mov	edx, eax
   105eb: 89 45 d0                     	mov	dword ptr [ebp - 0x30], eax
   105ee: 3b 4d 0c                     	cmp	ecx, dword ptr [ebp + 0xc]
   105f1: 73 a5                        	jae	0x10598 <gz_block+0x50>
   105f3: 89 c8                        	mov	eax, ecx
   105f5: c1 e8 02                     	shr	eax, 0x2
   105f8: c1 e1 03                     	shl	ecx, 0x3
   105fb: 83 e1 18                     	and	ecx, 0x18
   105fe: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10601: 8b 3c 87                     	mov	edi, dword ptr [edi + 4*eax]
   10604: d3 ef                        	shr	edi, cl
   10606: 89 f8                        	mov	eax, edi
   10608: 0f b6 f8                     	movzx	edi, al
   1060b: 8b 1b                        	mov	ebx, dword ptr [ebx]
   1060d: 88 d1                        	mov	cl, dl
   1060f: d3 eb                        	shr	ebx, cl
   10611: 0f b6 cb                     	movzx	ecx, bl
   10614: 8d 04 89                     	lea	eax, [ecx + 4*ecx]
   10617: 8d 04 80                     	lea	eax, [eax + 4*eax]
   1061a: 8d 04 80                     	lea	eax, [eax + 4*eax]
   1061d: 01 c0                        	add	eax, eax
   1061f: 01 c8                        	add	eax, ecx
   10621: 8d 1c 07                     	lea	ebx, [edi + eax]
   10624: 8b 7d e0                     	mov	edi, dword ptr [ebp - 0x20]
   10627: 89 f8                        	mov	eax, edi
   10629: c1 e8 02                     	shr	eax, 0x2
   1062c: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   10633: 83 e1 18                     	and	ecx, 0x18
   10636: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10639: 8b 04 82                     	mov	eax, dword ptr [edx + 4*eax]
   1063c: d3 e8                        	shr	eax, cl
   1063e: 0f b6 c0                     	movzx	eax, al
   10641: 89 c1                        	mov	ecx, eax
   10643: c1 e1 05                     	shl	ecx, 0x5
   10646: 29 c1                        	sub	ecx, eax
   10648: 01 cb                        	add	ebx, ecx
   1064a: 81 e3 ff 03 00 00            	and	ebx, 0x3ff
   10650: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   10653: 8d 04 98                     	lea	eax, [eax + 4*ebx]
   10656: 8b 18                        	mov	ebx, dword ptr [eax]
   10658: 89 5d dc                     	mov	dword ptr [ebp - 0x24], ebx
   1065b: 89 38                        	mov	dword ptr [eax], edi
   1065d: 85 db                        	test	ebx, ebx
   1065f: 0f 84 33 ff ff ff            	je	0x10598 <gz_block+0x50>
   10665: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10668: 0f 83 2a ff ff ff            	jae	0x10598 <gz_block+0x50>
   1066e: 89 d8                        	mov	eax, ebx
   10670: 29 f0                        	sub	eax, esi
   10672: 89 f7                        	mov	edi, esi
   10674: 31 db                        	xor	ebx, ebx
   10676: 8d 04 c5 f8 ff ff ff         	lea	eax, [8*eax - 0x8]
   1067d: 89 45 cc                     	mov	dword ptr [ebp - 0x34], eax
   10680: 89 75 c8                     	mov	dword ptr [ebp - 0x38], esi
   10683: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   10686: eb 12                        	jmp	0x1069a <gz_block+0x152>
   10688: 43                           	inc	ebx
   10689: 47                           	inc	edi
   1068a: 83 c2 08                     	add	edx, 0x8
   1068d: 81 fb 02 01 00 00            	cmp	ebx, 0x102
   10693: 74 3e                        	je	0x106d3 <gz_block+0x18b>
   10695: 3b 7d 0c                     	cmp	edi, dword ptr [ebp + 0xc]
   10698: 73 39                        	jae	0x106d3 <gz_block+0x18b>
   1069a: 8b 45 dc                     	mov	eax, dword ptr [ebp - 0x24]
   1069d: 8d 44 18 ff                  	lea	eax, [eax + ebx - 0x1]
   106a1: c1 e8 02                     	shr	eax, 0x2
   106a4: 8b 75 cc                     	mov	esi, dword ptr [ebp - 0x34]
   106a7: 8d 0c 16                     	lea	ecx, [esi + edx]
   106aa: 83 e1 18                     	and	ecx, 0x18
   106ad: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   106b0: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   106b3: d3 e8                        	shr	eax, cl
   106b5: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   106b8: 89 fe                        	mov	esi, edi
   106ba: c1 ee 02                     	shr	esi, 0x2
   106bd: 89 d1                        	mov	ecx, edx
   106bf: 83 e1 18                     	and	ecx, 0x18
   106c2: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   106c5: 8b 34 b0                     	mov	esi, dword ptr [eax + 4*esi]
   106c8: d3 ee                        	shr	esi, cl
   106ca: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   106cd: 31 f0                        	xor	eax, esi
   106cf: 84 c0                        	test	al, al
   106d1: 74 b5                        	je	0x10688 <gz_block+0x140>
   106d3: 8b 75 c8                     	mov	esi, dword ptr [ebp - 0x38]
   106d6: 83 fb 02                     	cmp	ebx, 0x2
   106d9: 0f 86 b9 fe ff ff            	jbe	0x10598 <gz_block+0x50>
   106df: 52                           	push	edx
   106e0: 53                           	push	ebx
   106e1: ff 75 d8                     	push	dword ptr [ebp - 0x28]
   106e4: ff 75 10                     	push	dword ptr [ebp + 0x10]
   106e7: e8 08 fb ff ff               	call	0x101f4 <gz_length>
   106ec: 89 c2                        	mov	edx, eax
   106ee: 83 c4 0c                     	add	esp, 0xc
   106f1: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   106f4: 2b 45 dc                     	sub	eax, dword ptr [ebp - 0x24]
   106f7: 50                           	push	eax
   106f8: 52                           	push	edx
   106f9: ff 75 10                     	push	dword ptr [ebp + 0x10]
   106fc: e8 97 fc ff ff               	call	0x10398 <gz_distance>
   10701: 89 45 d8                     	mov	dword ptr [ebp - 0x28], eax
   10704: 01 de                        	add	esi, ebx
   10706: 83 c4 10                     	add	esp, 0x10
   10709: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   1070c: 0f 82 b2 fe ff ff            	jb	0x105c4 <gz_block+0x7c>
   10712: 8b 7d d8                     	mov	edi, dword ptr [ebp - 0x28]
   10715: 89 f9                        	mov	ecx, edi
   10717: c1 e9 05                     	shr	ecx, 0x5
   1071a: 8d 47 07                     	lea	eax, [edi + 0x7]
   1071d: 83 e7 1f                     	and	edi, 0x1f
   10720: 74 1e                        	je	0x10740 <gz_block+0x1f8>
   10722: 8d 57 07                     	lea	edx, [edi + 0x7]
   10725: 83 fa 20                     	cmp	edx, 0x20
   10728: 76 32                        	jbe	0x1075c <gz_block+0x214>
   1072a: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   1072d: c7 44 8f 04 00 00 00 00      	mov	dword ptr [edi + 4*ecx + 0x4], 0x0
   10735: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10738: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1073b: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   1073e: c9                           	leave
   1073f: c3                           	ret
   10740: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   10743: c7 04 8f 00 00 00 00         	mov	dword ptr [edi + 4*ecx], 0x0
   1074a: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   1074d: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10750: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10753: c9                           	leave
   10754: c3                           	ret
   10755: b8 5a 00 00 00               	mov	eax, 0x5a
   1075a: c9                           	leave
   1075b: c3                           	ret
   1075c: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   1075f: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10762: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10765: c9                           	leave
   10766: c3                           	ret
   10767: cc                           	int3

00010768 <gz_encode>:
   10768: 55                           	push	ebp
   10769: 89 e5                        	mov	ebp, esp
   1076b: 83 ec 38                     	sub	esp, 0x38
   1076e: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10771: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10774: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10777: 81 7d 0c 00 10 00 00         	cmp	dword ptr [ebp + 0xc], 0x1000
   1077e: 76 07                        	jbe	0x10787 <gz_encode+0x1f>
   10780: 31 c0                        	xor	eax, eax
   10782: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10785: c9                           	leave
   10786: c3                           	ret
   10787: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   1078a: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   1078d: c7 06 1f 8b 08 00            	mov	dword ptr [esi], 0x88b1f
   10793: c7 46 04 00 00 00 00         	mov	dword ptr [esi + 0x4], 0x0
   1079a: c7 46 08 00 ff 00 00         	mov	dword ptr [esi + 0x8], 0xff00
   107a1: 52                           	push	edx
   107a2: 56                           	push	esi
   107a3: ff 75 0c                     	push	dword ptr [ebp + 0xc]
   107a6: ff 75 08                     	push	dword ptr [ebp + 0x8]
   107a9: e8 9a fd ff ff               	call	0x10548 <gz_block>
   107ae: 83 c0 07                     	add	eax, 0x7
   107b1: 89 c2                        	mov	edx, eax
   107b3: 83 e2 f8                     	and	edx, -0x8
   107b6: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   107b9: 83 c4 10                     	add	esp, 0x10
   107bc: 31 c9                        	xor	ecx, ecx
   107be: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   107c1: 90                           	nop
   107c2: 90                           	nop
   107c3: 90                           	nop
   107c4: 89 cb                        	mov	ebx, ecx
   107c6: 83 e3 01                     	and	ebx, 0x1
   107c9: f7 db                        	neg	ebx
   107cb: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   107d1: 89 cf                        	mov	edi, ecx
   107d3: d1 ef                        	shr	edi
   107d5: 31 fb                        	xor	ebx, edi
   107d7: 89 df                        	mov	edi, ebx
   107d9: d1 ef                        	shr	edi
   107db: 83 e3 01                     	and	ebx, 0x1
   107de: f7 db                        	neg	ebx
   107e0: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   107e6: 31 df                        	xor	edi, ebx
   107e8: 89 fb                        	mov	ebx, edi
   107ea: d1 eb                        	shr	ebx
   107ec: 83 e7 01                     	and	edi, 0x1
   107ef: f7 df                        	neg	edi
   107f1: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   107f7: 31 fb                        	xor	ebx, edi
   107f9: 89 df                        	mov	edi, ebx
   107fb: d1 ef                        	shr	edi
   107fd: 83 e3 01                     	and	ebx, 0x1
   10800: f7 db                        	neg	ebx
   10802: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10808: 31 df                        	xor	edi, ebx
   1080a: 89 fb                        	mov	ebx, edi
   1080c: d1 eb                        	shr	ebx
   1080e: 83 e7 01                     	and	edi, 0x1
   10811: f7 df                        	neg	edi
   10813: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   10819: 31 fb                        	xor	ebx, edi
   1081b: 89 df                        	mov	edi, ebx
   1081d: d1 ef                        	shr	edi
   1081f: 83 e3 01                     	and	ebx, 0x1
   10822: f7 db                        	neg	ebx
   10824: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   1082a: 31 df                        	xor	edi, ebx
   1082c: 89 fb                        	mov	ebx, edi
   1082e: d1 eb                        	shr	ebx
   10830: 83 e7 01                     	and	edi, 0x1
   10833: f7 df                        	neg	edi
   10835: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   1083b: 31 fb                        	xor	ebx, edi
   1083d: 89 df                        	mov	edi, ebx
   1083f: d1 ef                        	shr	edi
   10841: 83 e3 01                     	and	ebx, 0x1
   10844: f7 db                        	neg	ebx
   10846: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   1084c: 31 df                        	xor	edi, ebx
   1084e: 89 3c 8a                     	mov	dword ptr [edx + 4*ecx], edi
   10851: 41                           	inc	ecx
   10852: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10858: 0f 85 66 ff ff ff            	jne	0x107c4 <gz_encode+0x5c>
   1085e: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10861: 85 c9                        	test	ecx, ecx
   10863: 0f 84 8b 01 00 00            	je	0x109f4 <gz_encode+0x28c>
   10869: bb ff ff ff ff               	mov	ebx, 0xffffffff
   1086e: 31 ff                        	xor	edi, edi
   10870: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10873: 89 75 10                     	mov	dword ptr [ebp + 0x10], esi
   10876: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10879: 89 f8                        	mov	eax, edi
   1087b: c1 e8 02                     	shr	eax, 0x2
   1087e: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   10885: 83 e1 18                     	and	ecx, 0x18
   10888: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   1088b: d3 e8                        	shr	eax, cl
   1088d: 31 d8                        	xor	eax, ebx
   1088f: 0f b6 c0                     	movzx	eax, al
   10892: c1 eb 08                     	shr	ebx, 0x8
   10895: 33 1c 82                     	xor	ebx, dword ptr [edx + 4*eax]
   10898: 47                           	inc	edi
   10899: 39 7d 0c                     	cmp	dword ptr [ebp + 0xc], edi
   1089c: 75 db                        	jne	0x10879 <gz_encode+0x111>
   1089e: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   108a1: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   108a4: f7 d3                        	not	ebx
   108a6: 0f b7 d3                     	movzx	edx, bx
   108a9: c1 eb 10                     	shr	ebx, 0x10
   108ac: 89 5d d8                     	mov	dword ptr [ebp - 0x28], ebx
   108af: 8b 5d e4                     	mov	ebx, dword ptr [ebp - 0x1c]
   108b2: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   108b5: 89 cf                        	mov	edi, ecx
   108b7: c1 ef 05                     	shr	edi, 0x5
   108ba: c1 eb 05                     	shr	ebx, 0x5
   108bd: 89 5d d0                     	mov	dword ptr [ebp - 0x30], ebx
   108c0: 8d 1c 9e                     	lea	ebx, [esi + 4*ebx]
   108c3: 89 5d d4                     	mov	dword ptr [ebp - 0x2c], ebx
   108c6: 83 e0 18                     	and	eax, 0x18
   108c9: 89 45 dc                     	mov	dword ptr [ebp - 0x24], eax
   108cc: 75 2e                        	jne	0x108fc <gz_encode+0x194>
   108ce: 89 13                        	mov	dword ptr [ebx], edx
   108d0: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   108d3: c1 e0 10                     	shl	eax, 0x10
   108d6: 09 04 be                     	or	dword ptr [esi + 4*edi], eax
   108d9: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   108dc: 8d 41 20                     	lea	eax, [ecx + 0x20]
   108df: c1 e8 05                     	shr	eax, 0x5
   108e2: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   108e5: 89 14 86                     	mov	dword ptr [esi + 4*eax], edx
   108e8: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   108eb: 83 c0 40                     	add	eax, 0x40
   108ee: c1 e8 03                     	shr	eax, 0x3
   108f1: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   108f4: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   108f7: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   108fa: c9                           	leave
   108fb: c3                           	ret
   108fc: 89 c8                        	mov	eax, ecx
   108fe: 83 e0 1f                     	and	eax, 0x1f
   10901: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10904: 89 d3                        	mov	ebx, edx
   10906: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10909: d3 e3                        	shl	ebx, cl
   1090b: 8b 45 d4                     	mov	eax, dword ptr [ebp - 0x2c]
   1090e: 09 18                        	or	dword ptr [eax], ebx
   10910: 8b 4d dc                     	mov	ecx, dword ptr [ebp - 0x24]
   10913: 83 c1 10                     	add	ecx, 0x10
   10916: 89 4d d4                     	mov	dword ptr [ebp - 0x2c], ecx
   10919: 83 f9 20                     	cmp	ecx, 0x20
   1091c: 76 11                        	jbe	0x1092f <gz_encode+0x1c7>
   1091e: c1 ea 08                     	shr	edx, 0x8
   10921: 8b 45 d0                     	mov	eax, dword ptr [ebp - 0x30]
   10924: 89 54 86 04                  	mov	dword ptr [esi + 4*eax + 0x4], edx
   10928: c7 45 d4 28 00 00 00         	mov	dword ptr [ebp - 0x2c], 0x28
   1092f: 8b 55 e0                     	mov	edx, dword ptr [ebp - 0x20]
   10932: 85 d2                        	test	edx, edx
   10934: 75 50                        	jne	0x10986 <gz_encode+0x21e>
   10936: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   10939: 89 04 be                     	mov	dword ptr [esi + 4*edi], eax
   1093c: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   1093f: 8d 51 30                     	lea	edx, [ecx + 0x30]
   10942: c1 ea 05                     	shr	edx, 0x5
   10945: 89 d3                        	mov	ebx, edx
   10947: 8d 51 20                     	lea	edx, [ecx + 0x20]
   1094a: c1 ea 05                     	shr	edx, 0x5
   1094d: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   10954: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10957: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   1095a: d3 e0                        	shl	eax, cl
   1095c: 09 04 96                     	or	dword ptr [esi + 4*edx], eax
   1095f: 83 7d d4 20                  	cmp	dword ptr [ebp - 0x2c], 0x20
   10963: 76 15                        	jbe	0x1097a <gz_encode+0x212>
   10965: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10968: f7 d9                        	neg	ecx
   1096a: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   1096d: d3 ea                        	shr	edx, cl
   1096f: 89 54 3e 04                  	mov	dword ptr [esi + edi + 0x4], edx
   10973: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   10976: 85 c0                        	test	eax, eax
   10978: 75 5e                        	jne	0x109d8 <gz_encode+0x270>
   1097a: c7 04 9e 00 00 00 00         	mov	dword ptr [esi + 4*ebx], 0x0
   10981: e9 62 ff ff ff               	jmp	0x108e8 <gz_encode+0x180>
   10986: 8b 5d d8                     	mov	ebx, dword ptr [ebp - 0x28]
   10989: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   1098c: 88 c1                        	mov	cl, al
   1098e: d3 e3                        	shl	ebx, cl
   10990: 09 1c be                     	or	dword ptr [esi + 4*edi], ebx
   10993: 83 c0 10                     	add	eax, 0x10
   10996: 83 f8 20                     	cmp	eax, 0x20
   10999: 76 0a                        	jbe	0x109a5 <gz_encode+0x23d>
   1099b: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   1099e: c1 e8 08                     	shr	eax, 0x8
   109a1: 89 44 be 04                  	mov	dword ptr [esi + 4*edi + 0x4], eax
   109a5: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   109a8: 8d 42 30                     	lea	eax, [edx + 0x30]
   109ab: 89 c3                        	mov	ebx, eax
   109ad: c1 eb 05                     	shr	ebx, 0x5
   109b0: 83 e0 1f                     	and	eax, 0x1f
   109b3: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   109b6: 83 c2 20                     	add	edx, 0x20
   109b9: c1 ea 05                     	shr	edx, 0x5
   109bc: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   109c3: 8d 14 3e                     	lea	edx, [esi + edi]
   109c6: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   109c9: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   109cc: d3 e0                        	shl	eax, cl
   109ce: 09 02                        	or	dword ptr [edx], eax
   109d0: 83 7d d4 20                  	cmp	dword ptr [ebp - 0x2c], 0x20
   109d4: 77 8f                        	ja	0x10965 <gz_encode+0x1fd>
   109d6: eb 9b                        	jmp	0x10973 <gz_encode+0x20b>
   109d8: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   109db: 83 c0 10                     	add	eax, 0x10
   109de: 83 f8 20                     	cmp	eax, 0x20
   109e1: 0f 86 01 ff ff ff            	jbe	0x108e8 <gz_encode+0x180>
   109e7: c7 44 9e 04 00 00 00 00      	mov	dword ptr [esi + 4*ebx + 0x4], 0x0
   109ef: e9 f4 fe ff ff               	jmp	0x108e8 <gz_encode+0x180>
   109f4: c7 45 d8 00 00 00 00         	mov	dword ptr [ebp - 0x28], 0x0
   109fb: 31 d2                        	xor	edx, edx
   109fd: e9 ad fe ff ff               	jmp	0x108af <gz_encode+0x147>
   10a02: cc                           	int3
   10a03: cc                           	int3

00010a04 <gz_unpack>:
   10a04: 55                           	push	ebp
   10a05: 89 e5                        	mov	ebp, esp
   10a07: 57                           	push	edi
   10a08: 56                           	push	esi
   10a09: 53                           	push	ebx
   10a0a: 83 ec 14                     	sub	esp, 0x14
   10a0d: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10a10: c7 45 f0 00 00 00 00         	mov	dword ptr [ebp - 0x10], 0x0
   10a17: be 53 00 00 00               	mov	esi, 0x53
   10a1c: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10a1f: 0f 83 7f 02 00 00            	jae	0x10ca4 <gz_unpack+0x2a0>
   10a25: 90                           	nop
   10a26: 90                           	nop
   10a27: 90                           	nop
   10a28: 89 f2                        	mov	edx, esi
   10a2a: 83 e2 1f                     	and	edx, 0x1f
   10a2d: 89 f3                        	mov	ebx, esi
   10a2f: c1 eb 05                     	shr	ebx, 0x5
   10a32: 8b 04 9f                     	mov	eax, dword ptr [edi + 4*ebx]
   10a35: 89 f1                        	mov	ecx, esi
   10a37: d3 e8                        	shr	eax, cl
   10a39: 8d 4a 09                     	lea	ecx, [edx + 0x9]
   10a3c: 83 f9 20                     	cmp	ecx, 0x20
   10a3f: 76 0c                        	jbe	0x10a4d <gz_unpack+0x49>
   10a41: 8b 5c 9f 04                  	mov	ebx, dword ptr [edi + 4*ebx + 0x4]
   10a45: 88 d1                        	mov	cl, dl
   10a47: f7 d9                        	neg	ecx
   10a49: d3 e3                        	shl	ebx, cl
   10a4b: 09 d8                        	or	eax, ebx
   10a4d: 25 ff 01 00 00               	and	eax, 0x1ff
   10a52: 8d 14 00                     	lea	edx, [eax + eax]
   10a55: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   10a5b: d1 e8                        	shr	eax
   10a5d: 25 55 55 00 00               	and	eax, 0x5555
   10a62: 89 d1                        	mov	ecx, edx
   10a64: 09 c1                        	or	ecx, eax
   10a66: 8d 04 8d 00 00 00 00         	lea	eax, [4*ecx]
   10a6d: 25 cc cc 00 00               	and	eax, 0xcccc
   10a72: c1 e9 02                     	shr	ecx, 0x2
   10a75: 89 ca                        	mov	edx, ecx
   10a77: 81 e2 33 33 00 00            	and	edx, 0x3333
   10a7d: 09 c2                        	or	edx, eax
   10a7f: 89 d0                        	mov	eax, edx
   10a81: c1 e0 04                     	shl	eax, 0x4
   10a84: 25 f0 f0 00 00               	and	eax, 0xf0f0
   10a89: c1 ea 04                     	shr	edx, 0x4
   10a8c: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   10a92: 09 d0                        	or	eax, edx
   10a94: 89 c2                        	mov	edx, eax
   10a96: c1 e2 08                     	shl	edx, 0x8
   10a99: 0f b7 d2                     	movzx	edx, dx
   10a9c: c1 e8 08                     	shr	eax, 0x8
   10a9f: 09 d0                        	or	eax, edx
   10aa1: 89 c2                        	mov	edx, eax
   10aa3: c1 ea 07                     	shr	edx, 0x7
   10aa6: 3d 80 2f 00 00               	cmp	eax, 0x2f80
   10aab: 0f 87 97 01 00 00            	ja	0x10c48 <gz_unpack+0x244>
   10ab1: c1 e8 09                     	shr	eax, 0x9
   10ab4: 89 c2                        	mov	edx, eax
   10ab6: 8d 80 00 01 00 00            	lea	eax, [eax + 0x100]
   10abc: 0f 84 ee 01 00 00            	je	0x10cb0 <gz_unpack+0x2ac>
   10ac2: 83 c6 07                     	add	esi, 0x7
   10ac5: 3d 08 01 00 00               	cmp	eax, 0x108
   10aca: 0f 86 65 02 00 00            	jbe	0x10d35 <gz_unpack+0x331>
   10ad0: 2d 01 01 00 00               	sub	eax, 0x101
   10ad5: 89 c3                        	mov	ebx, eax
   10ad7: c1 eb 02                     	shr	ebx, 0x2
   10ada: 89 5d e4                     	mov	dword ptr [ebp - 0x1c], ebx
   10add: 8d 53 ff                     	lea	edx, [ebx - 0x1]
   10ae0: 83 e0 03                     	and	eax, 0x3
   10ae3: 83 c0 04                     	add	eax, 0x4
   10ae6: 88 d1                        	mov	cl, dl
   10ae8: d3 e0                        	shl	eax, cl
   10aea: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10aed: 89 f3                        	mov	ebx, esi
   10aef: 83 e3 1f                     	and	ebx, 0x1f
   10af2: 89 5d e0                     	mov	dword ptr [ebp - 0x20], ebx
   10af5: 89 f0                        	mov	eax, esi
   10af7: c1 e8 05                     	shr	eax, 0x5
   10afa: 8b 1c 87                     	mov	ebx, dword ptr [edi + 4*eax]
   10afd: 89 f1                        	mov	ecx, esi
   10aff: d3 eb                        	shr	ebx, cl
   10b01: 89 5d ec                     	mov	dword ptr [ebp - 0x14], ebx
   10b04: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   10b07: 01 d1                        	add	ecx, edx
   10b09: 83 f9 20                     	cmp	ecx, 0x20
   10b0c: 76 0e                        	jbe	0x10b1c <gz_unpack+0x118>
   10b0e: 8b 44 87 04                  	mov	eax, dword ptr [edi + 4*eax + 0x4]
   10b12: 8a 4d e0                     	mov	cl, byte ptr [ebp - 0x20]
   10b15: f7 d9                        	neg	ecx
   10b17: d3 e0                        	shl	eax, cl
   10b19: 09 45 ec                     	or	dword ptr [ebp - 0x14], eax
   10b1c: b8 01 00 00 00               	mov	eax, 0x1
   10b21: 88 d1                        	mov	cl, dl
   10b23: d3 e0                        	shl	eax, cl
   10b25: 48                           	dec	eax
   10b26: 23 45 ec                     	and	eax, dword ptr [ebp - 0x14]
   10b29: 8b 5d e8                     	mov	ebx, dword ptr [ebp - 0x18]
   10b2c: 8d 44 03 03                  	lea	eax, [ebx + eax + 0x3]
   10b30: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10b33: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10b36: 8d 74 06 ff                  	lea	esi, [esi + eax - 0x1]
   10b3a: 89 f0                        	mov	eax, esi
   10b3c: 83 e0 1f                     	and	eax, 0x1f
   10b3f: 89 f2                        	mov	edx, esi
   10b41: c1 ea 05                     	shr	edx, 0x5
   10b44: 8b 1c 97                     	mov	ebx, dword ptr [edi + 4*edx]
   10b47: 89 f1                        	mov	ecx, esi
   10b49: d3 eb                        	shr	ebx, cl
   10b4b: 8d 48 05                     	lea	ecx, [eax + 0x5]
   10b4e: 83 f9 20                     	cmp	ecx, 0x20
   10b51: 76 0c                        	jbe	0x10b5f <gz_unpack+0x15b>
   10b53: 8b 54 97 04                  	mov	edx, dword ptr [edi + 4*edx + 0x4]
   10b57: 88 c1                        	mov	cl, al
   10b59: f7 d9                        	neg	ecx
   10b5b: d3 e2                        	shl	edx, cl
   10b5d: 09 d3                        	or	ebx, edx
   10b5f: 89 d8                        	mov	eax, ebx
   10b61: 83 e0 1f                     	and	eax, 0x1f
   10b64: 8d 14 00                     	lea	edx, [eax + eax]
   10b67: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   10b6d: d1 e8                        	shr	eax
   10b6f: 25 55 55 00 00               	and	eax, 0x5555
   10b74: 09 d0                        	or	eax, edx
   10b76: 8d 14 85 00 00 00 00         	lea	edx, [4*eax]
   10b7d: 81 e2 cc cc 00 00            	and	edx, 0xcccc
   10b83: c1 e8 02                     	shr	eax, 0x2
   10b86: 25 33 33 00 00               	and	eax, 0x3333
   10b8b: 09 d0                        	or	eax, edx
   10b8d: 89 c2                        	mov	edx, eax
   10b8f: c1 e2 04                     	shl	edx, 0x4
   10b92: 81 e2 f0 f0 00 00            	and	edx, 0xf0f0
   10b98: c1 e8 04                     	shr	eax, 0x4
   10b9b: 09 d0                        	or	eax, edx
   10b9d: 89 c1                        	mov	ecx, eax
   10b9f: c1 e1 08                     	shl	ecx, 0x8
   10ba2: 89 c2                        	mov	edx, eax
   10ba4: c1 ea 03                     	shr	edx, 0x3
   10ba7: 3d e8 00 00 00               	cmp	eax, 0xe8
   10bac: 0f 87 f2 00 00 00            	ja	0x10ca4 <gz_unpack+0x2a0>
   10bb2: 83 c6 05                     	add	esi, 0x5
   10bb5: 83 fa 03                     	cmp	edx, 0x3
   10bb8: 0f 87 1a 01 00 00            	ja	0x10cd8 <gz_unpack+0x2d4>
   10bbe: 8d 42 01                     	lea	eax, [edx + 0x1]
   10bc1: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10bc4: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10bc7: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10bca: 29 da                        	sub	edx, ebx
   10bcc: 8b 45 e8                     	mov	eax, dword ptr [ebp - 0x18]
   10bcf: 39 c2                        	cmp	edx, eax
   10bd1: 0f 82 cd 00 00 00            	jb	0x10ca4 <gz_unpack+0x2a0>
   10bd7: 89 d9                        	mov	ecx, ebx
   10bd9: 3b 5d ec                     	cmp	ebx, dword ptr [ebp - 0x14]
   10bdc: 0f 82 c2 00 00 00            	jb	0x10ca4 <gz_unpack+0x2a0>
   10be2: 89 da                        	mov	edx, ebx
   10be4: 2b 55 ec                     	sub	edx, dword ptr [ebp - 0x14]
   10be7: 8d 1c dd 00 00 00 00         	lea	ebx, [8*ebx]
   10bee: 01 c1                        	add	ecx, eax
   10bf0: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   10bf3: 2b 4d ec                     	sub	ecx, dword ptr [ebp - 0x14]
   10bf6: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10bf9: 89 75 e8                     	mov	dword ptr [ebp - 0x18], esi
   10bfc: eb 0f                        	jmp	0x10c0d <gz_unpack+0x209>
   10bfe: 90                           	nop
   10bff: 90                           	nop
   10c00: d3 e0                        	shl	eax, cl
   10c02: 09 06                        	or	dword ptr [esi], eax
   10c04: 42                           	inc	edx
   10c05: 3b 55 ec                     	cmp	edx, dword ptr [ebp - 0x14]
   10c08: 74 34                        	je	0x10c3e <gz_unpack+0x23a>
   10c0a: 83 c3 08                     	add	ebx, 0x8
   10c0d: 89 d0                        	mov	eax, edx
   10c0f: c1 e8 02                     	shr	eax, 0x2
   10c12: 8d 0c d5 00 00 00 00         	lea	ecx, [8*edx]
   10c19: 83 e1 18                     	and	ecx, 0x18
   10c1c: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10c1f: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   10c22: d3 e8                        	shr	eax, cl
   10c24: 0f b6 c0                     	movzx	eax, al
   10c27: 89 d9                        	mov	ecx, ebx
   10c29: c1 e9 05                     	shr	ecx, 0x5
   10c2c: 8d 34 8e                     	lea	esi, [esi + 4*ecx]
   10c2f: 89 d9                        	mov	ecx, ebx
   10c31: 83 e1 1f                     	and	ecx, 0x1f
   10c34: 75 ca                        	jne	0x10c00 <gz_unpack+0x1fc>
   10c36: 89 06                        	mov	dword ptr [esi], eax
   10c38: 42                           	inc	edx
   10c39: 39 55 ec                     	cmp	dword ptr [ebp - 0x14], edx
   10c3c: 75 cc                        	jne	0x10c0a <gz_unpack+0x206>
   10c3e: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10c41: e9 d6 fd ff ff               	jmp	0x10a1c <gz_unpack+0x18>
   10c46: 90                           	nop
   10c47: 90                           	nop
   10c48: 8d 4a a0                     	lea	ecx, [edx - 0x60]
   10c4b: 81 f9 1f 01 00 00            	cmp	ecx, 0x11f
   10c51: 0f 87 e9 00 00 00            	ja	0x10d40 <gz_unpack+0x33c>
   10c57: c1 e8 08                     	shr	eax, 0x8
   10c5a: 83 e8 30                     	sub	eax, 0x30
   10c5d: 83 c6 08                     	add	esi, 0x8
   10c60: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10c63: 3b 5d 14                     	cmp	ebx, dword ptr [ebp + 0x14]
   10c66: 73 3c                        	jae	0x10ca4 <gz_unpack+0x2a0>
   10c68: 8d 0c dd 00 00 00 00         	lea	ecx, [8*ebx]
   10c6f: 89 ca                        	mov	edx, ecx
   10c71: c1 ea 05                     	shr	edx, 0x5
   10c74: 8b 5d 10                     	mov	ebx, dword ptr [ebp + 0x10]
   10c77: 8d 14 93                     	lea	edx, [ebx + 4*edx]
   10c7a: 83 e1 1f                     	and	ecx, 0x1f
   10c7d: 74 11                        	je	0x10c90 <gz_unpack+0x28c>
   10c7f: d3 e0                        	shl	eax, cl
   10c81: 09 02                        	or	dword ptr [edx], eax
   10c83: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10c86: 73 1c                        	jae	0x10ca4 <gz_unpack+0x2a0>
   10c88: ff 45 f0                     	inc	dword ptr [ebp - 0x10]
   10c8b: e9 98 fd ff ff               	jmp	0x10a28 <gz_unpack+0x24>
   10c90: 89 02                        	mov	dword ptr [edx], eax
   10c92: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10c95: 72 f1                        	jb	0x10c88 <gz_unpack+0x284>
   10c97: 89 c8                        	mov	eax, ecx
   10c99: 83 c4 14                     	add	esp, 0x14
   10c9c: 5b                           	pop	ebx
   10c9d: 5e                           	pop	esi
   10c9e: 5f                           	pop	edi
   10c9f: 5d                           	pop	ebp
   10ca0: c3                           	ret
   10ca1: 90                           	nop
   10ca2: 90                           	nop
   10ca3: 90                           	nop
   10ca4: 31 c9                        	xor	ecx, ecx
   10ca6: 89 c8                        	mov	eax, ecx
   10ca8: 83 c4 14                     	add	esp, 0x14
   10cab: 5b                           	pop	ebx
   10cac: 5e                           	pop	esi
   10cad: 5f                           	pop	edi
   10cae: 5d                           	pop	ebp
   10caf: c3                           	ret
   10cb0: 8d 46 0e                     	lea	eax, [esi + 0xe]
   10cb3: c1 e8 03                     	shr	eax, 0x3
   10cb6: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10cb9: c1 ea 03                     	shr	edx, 0x3
   10cbc: 39 d0                        	cmp	eax, edx
   10cbe: 0f 94 c0                     	sete	al
   10cc1: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10cc4: 31 c9                        	xor	ecx, ecx
   10cc6: 3b 7d 14                     	cmp	edi, dword ptr [ebp + 0x14]
   10cc9: 0f 94 c1                     	sete	cl
   10ccc: 21 c1                        	and	ecx, eax
   10cce: 89 c8                        	mov	eax, ecx
   10cd0: 83 c4 14                     	add	esp, 0x14
   10cd3: 5b                           	pop	ebx
   10cd4: 5e                           	pop	esi
   10cd5: 5f                           	pop	edi
   10cd6: 5d                           	pop	ebp
   10cd7: c3                           	ret
   10cd8: 89 c8                        	mov	eax, ecx
   10cda: c1 e8 0c                     	shr	eax, 0xc
   10cdd: 8d 58 ff                     	lea	ebx, [eax - 0x1]
   10ce0: 83 e2 01                     	and	edx, 0x1
   10ce3: 8d 42 02                     	lea	eax, [edx + 0x2]
   10ce6: 88 d9                        	mov	cl, bl
   10ce8: d3 e0                        	shl	eax, cl
   10cea: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10ced: 89 f2                        	mov	edx, esi
   10cef: 83 e2 1f                     	and	edx, 0x1f
   10cf2: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10cf5: 89 f0                        	mov	eax, esi
   10cf7: c1 e8 05                     	shr	eax, 0x5
   10cfa: 8b 14 87                     	mov	edx, dword ptr [edi + 4*eax]
   10cfd: 89 f1                        	mov	ecx, esi
   10cff: d3 ea                        	shr	edx, cl
   10d01: 8b 4d ec                     	mov	ecx, dword ptr [ebp - 0x14]
   10d04: 01 d9                        	add	ecx, ebx
   10d06: 83 f9 20                     	cmp	ecx, 0x20
   10d09: 76 0d                        	jbe	0x10d18 <gz_unpack+0x314>
   10d0b: 8b 44 87 04                  	mov	eax, dword ptr [edi + 4*eax + 0x4]
   10d0f: 8a 4d ec                     	mov	cl, byte ptr [ebp - 0x14]
   10d12: f7 d9                        	neg	ecx
   10d14: d3 e0                        	shl	eax, cl
   10d16: 09 c2                        	or	edx, eax
   10d18: b8 01 00 00 00               	mov	eax, 0x1
   10d1d: 88 d9                        	mov	cl, bl
   10d1f: d3 e0                        	shl	eax, cl
   10d21: 48                           	dec	eax
   10d22: 21 d0                        	and	eax, edx
   10d24: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   10d27: 8d 44 01 01                  	lea	eax, [ecx + eax + 0x1]
   10d2b: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10d2e: 01 de                        	add	esi, ebx
   10d30: e9 8f fe ff ff               	jmp	0x10bc4 <gz_unpack+0x1c0>
   10d35: 8d 42 02                     	lea	eax, [edx + 0x2]
   10d38: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10d3b: e9 fa fd ff ff               	jmp	0x10b3a <gz_unpack+0x136>
   10d40: 8d 8a 80 fe ff ff            	lea	ecx, [edx - 0x180]
   10d46: 83 f9 0f                     	cmp	ecx, 0xf
   10d49: 77 2d                        	ja	0x10d78 <gz_unpack+0x374>
   10d4b: c1 e8 08                     	shr	eax, 0x8
   10d4e: 83 c0 58                     	add	eax, 0x58
   10d51: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10d56: 0f 87 48 ff ff ff            	ja	0x10ca4 <gz_unpack+0x2a0>
   10d5c: 83 c6 08                     	add	esi, 0x8
   10d5f: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10d64: 0f 85 66 fd ff ff            	jne	0x10ad0 <gz_unpack+0xcc>
   10d6a: c7 45 e8 02 01 00 00         	mov	dword ptr [ebp - 0x18], 0x102
   10d71: e9 c4 fd ff ff               	jmp	0x10b3a <gz_unpack+0x136>
   10d76: 90                           	nop
   10d77: 90                           	nop
   10d78: 8d 82 00 ff ff ff            	lea	eax, [edx - 0x100]
   10d7e: 83 c6 09                     	add	esi, 0x9
   10d81: e9 da fe ff ff               	jmp	0x10c60 <gz_unpack+0x25c>
   10d86: cc                           	int3
   10d87: cc                           	int3

00010d88 <gz_decode>:
   10d88: 55                           	push	ebp
   10d89: 89 e5                        	mov	ebp, esp
   10d8b: 83 ec 28                     	sub	esp, 0x28
   10d8e: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   10d91: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10d94: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10d97: 8d 41 ec                     	lea	eax, [ecx - 0x14]
   10d9a: 3d ec 1f 00 00               	cmp	eax, 0x1fec
   10d9f: 0f 87 ed 01 00 00            	ja	0x10f92 <gz_decode+0x20a>
   10da5: 8b 43 08                     	mov	eax, dword ptr [ebx + 0x8]
   10da8: 25 00 00 07 00               	and	eax, 0x70000
   10dad: 3d 00 00 03 00               	cmp	eax, 0x30000
   10db2: 0f 85 da 01 00 00            	jne	0x10f92 <gz_decode+0x20a>
   10db8: 81 3b 1f 8b 08 00            	cmp	dword ptr [ebx], 0x88b1f
   10dbe: 0f 85 ce 01 00 00            	jne	0x10f92 <gz_decode+0x20a>
   10dc4: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10dc7: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   10dca: 8d 34 cd c0 ff ff ff         	lea	esi, [8*ecx - 0x40]
   10dd1: 89 f7                        	mov	edi, esi
   10dd3: c1 ef 05                     	shr	edi, 0x5
   10dd6: 89 7d dc                     	mov	dword ptr [ebp - 0x24], edi
   10dd9: 89 f0                        	mov	eax, esi
   10ddb: 83 e0 1f                     	and	eax, 0x1f
   10dde: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10de1: 8d 3c bd 04 00 00 00         	lea	edi, [4*edi + 0x4]
   10de8: 89 7d f0                     	mov	dword ptr [ebp - 0x10], edi
   10deb: 8d 14 3b                     	lea	edx, [ebx + edi]
   10dee: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   10df1: 8b 12                        	mov	edx, dword ptr [edx]
   10df3: 88 c1                        	mov	cl, al
   10df5: d3 ea                        	shr	edx, cl
   10df7: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10dfa: 8d 50 10                     	lea	edx, [eax + 0x10]
   10dfd: 89 55 e0                     	mov	dword ptr [ebp - 0x20], edx
   10e00: 8d 46 30                     	lea	eax, [esi + 0x30]
   10e03: 89 c1                        	mov	ecx, eax
   10e05: 83 e1 1f                     	and	ecx, 0x1f
   10e08: 89 4d d8                     	mov	dword ptr [ebp - 0x28], ecx
   10e0b: c1 e8 05                     	shr	eax, 0x5
   10e0e: 8b 3c 83                     	mov	edi, dword ptr [ebx + 4*eax]
   10e11: d3 ef                        	shr	edi, cl
   10e13: 89 f9                        	mov	ecx, edi
   10e15: 83 fa 20                     	cmp	edx, 0x20
   10e18: 0f 86 7b 01 00 00            	jbe	0x10f99 <gz_decode+0x211>
   10e1e: 8b 45 f0                     	mov	eax, dword ptr [ebp - 0x10]
   10e21: 8b 44 03 04                  	mov	eax, dword ptr [ebx + eax + 0x4]
   10e25: c1 e0 08                     	shl	eax, 0x8
   10e28: 0b 45 ec                     	or	eax, dword ptr [ebp - 0x14]
   10e2b: 0f b7 f8                     	movzx	edi, ax
   10e2e: 66 3d 00 10                  	cmp	ax, 0x1000
   10e32: 0f 97 45 f0                  	seta	byte ptr [ebp - 0x10]
   10e36: 66 85 c9                     	test	cx, cx
   10e39: 0f 85 4d 01 00 00            	jne	0x10f8c <gz_decode+0x204>
   10e3f: 80 7d f0 00                  	cmp	byte ptr [ebp - 0x10], 0x0
   10e43: 0f 85 43 01 00 00            	jne	0x10f8c <gz_decode+0x204>
   10e49: 57                           	push	edi
   10e4a: ff 75 10                     	push	dword ptr [ebp + 0x10]
   10e4d: 56                           	push	esi
   10e4e: 53                           	push	ebx
   10e4f: e8 b0 fb ff ff               	call	0x10a04 <gz_unpack>
   10e54: 83 c4 10                     	add	esp, 0x10
   10e57: 85 c0                        	test	eax, eax
   10e59: 0f 84 66 01 00 00            	je	0x10fc5 <gz_decode+0x23d>
   10e5f: 8b 45 dc                     	mov	eax, dword ptr [ebp - 0x24]
   10e62: 8b 04 83                     	mov	eax, dword ptr [ebx + 4*eax]
   10e65: 8a 4d e8                     	mov	cl, byte ptr [ebp - 0x18]
   10e68: d3 e8                        	shr	eax, cl
   10e6a: 89 c2                        	mov	edx, eax
   10e6c: 8d 46 10                     	lea	eax, [esi + 0x10]
   10e6f: 89 c1                        	mov	ecx, eax
   10e71: 83 e1 1f                     	and	ecx, 0x1f
   10e74: c1 e8 05                     	shr	eax, 0x5
   10e77: 8b 34 83                     	mov	esi, dword ptr [ebx + 4*eax]
   10e7a: d3 ee                        	shr	esi, cl
   10e7c: 89 75 f0                     	mov	dword ptr [ebp - 0x10], esi
   10e7f: 83 7d e0 20                  	cmp	dword ptr [ebp - 0x20], 0x20
   10e83: 0f 86 44 01 00 00            	jbe	0x10fcd <gz_decode+0x245>
   10e89: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10e8c: 8b 30                        	mov	esi, dword ptr [eax]
   10e8e: c1 e6 08                     	shl	esi, 0x8
   10e91: 09 d6                        	or	esi, edx
   10e93: 0f b7 f6                     	movzx	esi, si
   10e96: 8b 45 f0                     	mov	eax, dword ptr [ebp - 0x10]
   10e99: c1 e0 10                     	shl	eax, 0x10
   10e9c: 09 f0                        	or	eax, esi
   10e9e: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   10ea1: 31 c9                        	xor	ecx, ecx
   10ea3: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10ea6: 90                           	nop
   10ea7: 90                           	nop
   10ea8: 89 c8                        	mov	eax, ecx
   10eaa: 83 e0 01                     	and	eax, 0x1
   10ead: f7 d8                        	neg	eax
   10eaf: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10eb4: 89 cb                        	mov	ebx, ecx
   10eb6: d1 eb                        	shr	ebx
   10eb8: 31 d8                        	xor	eax, ebx
   10eba: 89 c3                        	mov	ebx, eax
   10ebc: d1 eb                        	shr	ebx
   10ebe: 83 e0 01                     	and	eax, 0x1
   10ec1: f7 d8                        	neg	eax
   10ec3: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10ec8: 31 c3                        	xor	ebx, eax
   10eca: 89 d8                        	mov	eax, ebx
   10ecc: d1 e8                        	shr	eax
   10ece: 83 e3 01                     	and	ebx, 0x1
   10ed1: f7 db                        	neg	ebx
   10ed3: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10ed9: 31 d8                        	xor	eax, ebx
   10edb: 89 c3                        	mov	ebx, eax
   10edd: d1 eb                        	shr	ebx
   10edf: 83 e0 01                     	and	eax, 0x1
   10ee2: f7 d8                        	neg	eax
   10ee4: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10ee9: 31 c3                        	xor	ebx, eax
   10eeb: 89 d8                        	mov	eax, ebx
   10eed: d1 e8                        	shr	eax
   10eef: 83 e3 01                     	and	ebx, 0x1
   10ef2: f7 db                        	neg	ebx
   10ef4: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10efa: 31 d8                        	xor	eax, ebx
   10efc: 89 c3                        	mov	ebx, eax
   10efe: d1 eb                        	shr	ebx
   10f00: 83 e0 01                     	and	eax, 0x1
   10f03: f7 d8                        	neg	eax
   10f05: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10f0a: 31 c3                        	xor	ebx, eax
   10f0c: 89 d8                        	mov	eax, ebx
   10f0e: d1 e8                        	shr	eax
   10f10: 83 e3 01                     	and	ebx, 0x1
   10f13: f7 db                        	neg	ebx
   10f15: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10f1b: 31 d8                        	xor	eax, ebx
   10f1d: 89 c3                        	mov	ebx, eax
   10f1f: d1 eb                        	shr	ebx
   10f21: 83 e0 01                     	and	eax, 0x1
   10f24: f7 d8                        	neg	eax
   10f26: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10f2b: 31 c3                        	xor	ebx, eax
   10f2d: 89 1c 8a                     	mov	dword ptr [edx + 4*ecx], ebx
   10f30: 41                           	inc	ecx
   10f31: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10f37: 0f 85 6b ff ff ff            	jne	0x10ea8 <gz_decode+0x120>
   10f3d: 89 55 14                     	mov	dword ptr [ebp + 0x14], edx
   10f40: 85 ff                        	test	edi, edi
   10f42: 74 35                        	je	0x10f79 <gz_decode+0x1f1>
   10f44: bb ff ff ff ff               	mov	ebx, 0xffffffff
   10f49: 31 f6                        	xor	esi, esi
   10f4b: 89 f0                        	mov	eax, esi
   10f4d: c1 e8 02                     	shr	eax, 0x2
   10f50: 8d 0c f5 00 00 00 00         	lea	ecx, [8*esi]
   10f57: 83 e1 18                     	and	ecx, 0x18
   10f5a: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   10f5d: 8b 04 82                     	mov	eax, dword ptr [edx + 4*eax]
   10f60: d3 e8                        	shr	eax, cl
   10f62: 31 d8                        	xor	eax, ebx
   10f64: 0f b6 c0                     	movzx	eax, al
   10f67: c1 eb 08                     	shr	ebx, 0x8
   10f6a: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10f6d: 33 1c 82                     	xor	ebx, dword ptr [edx + 4*eax]
   10f70: 46                           	inc	esi
   10f71: 39 fe                        	cmp	esi, edi
   10f73: 75 d6                        	jne	0x10f4b <gz_decode+0x1c3>
   10f75: 89 df                        	mov	edi, ebx
   10f77: f7 d7                        	not	edi
   10f79: 31 c0                        	xor	eax, eax
   10f7b: 39 7d f0                     	cmp	dword ptr [ebp - 0x10], edi
   10f7e: 0f 94 c0                     	sete	al
   10f81: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10f84: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10f87: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10f8a: c9                           	leave
   10f8b: c3                           	ret
   10f8c: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10f8f: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10f92: 31 c0                        	xor	eax, eax
   10f94: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10f97: c9                           	leave
   10f98: c3                           	ret
   10f99: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   10f9c: 0f b7 fa                     	movzx	edi, dx
   10f9f: 66 81 fa 00 10               	cmp	dx, 0x1000
   10fa4: 0f 97 45 f0                  	seta	byte ptr [ebp - 0x10]
   10fa8: 8b 55 d8                     	mov	edx, dword ptr [ebp - 0x28]
   10fab: 83 c2 10                     	add	edx, 0x10
   10fae: 83 fa 20                     	cmp	edx, 0x20
   10fb1: 0f 86 7f fe ff ff            	jbe	0x10e36 <gz_decode+0xae>
   10fb7: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   10fbb: c1 e0 08                     	shl	eax, 0x8
   10fbe: 09 c1                        	or	ecx, eax
   10fc0: e9 71 fe ff ff               	jmp	0x10e36 <gz_decode+0xae>
   10fc5: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10fc8: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10fcb: eb c7                        	jmp	0x10f94 <gz_decode+0x20c>
   10fcd: 0f b7 f2                     	movzx	esi, dx
   10fd0: 83 c1 10                     	add	ecx, 0x10
   10fd3: 83 f9 20                     	cmp	ecx, 0x20
   10fd6: 0f 86 ba fe ff ff            	jbe	0x10e96 <gz_decode+0x10e>
   10fdc: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   10fe0: c1 e0 08                     	shl	eax, 0x8
   10fe3: 09 45 f0                     	or	dword ptr [ebp - 0x10], eax
   10fe6: e9 ab fe ff ff               	jmp	0x10e96 <gz_decode+0x10e>
