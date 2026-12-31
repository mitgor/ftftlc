
build/x86/i486-gcc:	file format elf32-i386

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
   10022: 0f 86 08 01 00 00            	jbe	0x10130 <gz_symbol+0x130>
   10028: 81 ff ff 00 00 00            	cmp	edi, 0xff
   1002e: 0f 86 5c 01 00 00            	jbe	0x10190 <gz_symbol+0x190>
   10034: 81 ff 17 01 00 00            	cmp	edi, 0x117
   1003a: 0f 86 80 00 00 00            	jbe	0x100c0 <gz_symbol+0xc0>
   10040: 8d 57 a8                     	lea	edx, [edi - 0x58]
   10043: 8d bc 3f 50 ff ff ff         	lea	edi, [edi + edi - 0xb0]
   1004a: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   10050: d1 ea                        	shr	edx
   10052: 81 e2 55 55 00 00            	and	edx, 0x5555
   10058: 09 fa                        	or	edx, edi
   1005a: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   10061: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   10067: c1 ea 02                     	shr	edx, 0x2
   1006a: 81 e2 33 33 00 00            	and	edx, 0x3333
   10070: 09 fa                        	or	edx, edi
   10072: 89 d7                        	mov	edi, edx
   10074: c1 e7 04                     	shl	edi, 0x4
   10077: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   1007d: c1 ea 04                     	shr	edx, 0x4
   10080: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   10086: 09 fa                        	or	edx, edi
   10088: 81 e2 ff 00 00 00            	and	edx, 0xff
   1008e: 85 c9                        	test	ecx, ecx
   10090: 0f 84 e1 00 00 00            	je	0x10177 <gz_symbol+0x177>
   10096: 89 d7                        	mov	edi, edx
   10098: d3 e7                        	shl	edi, cl
   1009a: 09 3e                        	or	dword ptr [esi], edi
   1009c: 8d 71 08                     	lea	esi, [ecx + 0x8]
   1009f: 83 fe 20                     	cmp	esi, 0x20
   100a2: 76 0b                        	jbe	0x100af <gz_symbol+0xaf>
   100a4: f7 d9                        	neg	ecx
   100a6: d3 ea                        	shr	edx, cl
   100a8: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   100ab: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   100af: 83 c0 08                     	add	eax, 0x8
   100b2: 5b                           	pop	ebx
   100b3: 5e                           	pop	esi
   100b4: 5f                           	pop	edi
   100b5: 5d                           	pop	ebp
   100b6: c3                           	ret
   100b7: 90                           	nop
   100b8: 90                           	nop
   100b9: 90                           	nop
   100ba: 90                           	nop
   100bb: 90                           	nop
   100bc: 90                           	nop
   100bd: 90                           	nop
   100be: 90                           	nop
   100bf: 90                           	nop
   100c0: 8d 97 00 ff ff ff            	lea	edx, [edi - 0x100]
   100c6: 8d bc 3f 00 fe ff ff         	lea	edi, [edi + edi - 0x200]
   100cd: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   100d3: d1 ea                        	shr	edx
   100d5: 81 e2 55 55 00 00            	and	edx, 0x5555
   100db: 09 fa                        	or	edx, edi
   100dd: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   100e4: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   100ea: c1 ea 02                     	shr	edx, 0x2
   100ed: 81 e2 33 33 00 00            	and	edx, 0x3333
   100f3: 09 fa                        	or	edx, edi
   100f5: 89 d7                        	mov	edi, edx
   100f7: c1 e7 04                     	shl	edi, 0x4
   100fa: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   10100: c1 ea 04                     	shr	edx, 0x4
   10103: 09 fa                        	or	edx, edi
   10105: d1 ea                        	shr	edx
   10107: 85 c9                        	test	ecx, ecx
   10109: 74 75                        	je	0x10180 <gz_symbol+0x180>
   1010b: 89 d7                        	mov	edi, edx
   1010d: d3 e7                        	shl	edi, cl
   1010f: 09 3e                        	or	dword ptr [esi], edi
   10111: 8d 71 07                     	lea	esi, [ecx + 0x7]
   10114: 83 fe 20                     	cmp	esi, 0x20
   10117: 76 0b                        	jbe	0x10124 <gz_symbol+0x124>
   10119: f7 d9                        	neg	ecx
   1011b: d3 ea                        	shr	edx, cl
   1011d: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10120: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   10124: 83 c0 07                     	add	eax, 0x7
   10127: 5b                           	pop	ebx
   10128: 5e                           	pop	esi
   10129: 5f                           	pop	edi
   1012a: 5d                           	pop	ebp
   1012b: c3                           	ret
   1012c: 90                           	nop
   1012d: 90                           	nop
   1012e: 90                           	nop
   1012f: 90                           	nop
   10130: 8d 57 30                     	lea	edx, [edi + 0x30]
   10133: 8d 7c 3f 60                  	lea	edi, [edi + edi + 0x60]
   10137: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   1013d: d1 ea                        	shr	edx
   1013f: 81 e2 55 55 00 00            	and	edx, 0x5555
   10145: 09 fa                        	or	edx, edi
   10147: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   1014e: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   10154: c1 ea 02                     	shr	edx, 0x2
   10157: 81 e2 33 33 00 00            	and	edx, 0x3333
   1015d: 09 fa                        	or	edx, edi
   1015f: 89 d7                        	mov	edi, edx
   10161: c1 e7 04                     	shl	edi, 0x4
   10164: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   1016a: c1 ea 04                     	shr	edx, 0x4
   1016d: 09 fa                        	or	edx, edi
   1016f: 85 c9                        	test	ecx, ecx
   10171: 0f 85 1f ff ff ff            	jne	0x10096 <gz_symbol+0x96>
   10177: 89 16                        	mov	dword ptr [esi], edx
   10179: e9 31 ff ff ff               	jmp	0x100af <gz_symbol+0xaf>
   1017e: 90                           	nop
   1017f: 90                           	nop
   10180: 89 16                        	mov	dword ptr [esi], edx
   10182: eb a0                        	jmp	0x10124 <gz_symbol+0x124>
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
   10190: 8d 97 00 01 00 00            	lea	edx, [edi + 0x100]
   10196: 8d bc 3f 00 02 00 00         	lea	edi, [edi + edi + 0x200]
   1019d: 81 e7 aa aa 00 00            	and	edi, 0xaaaa
   101a3: d1 ea                        	shr	edx
   101a5: 81 e2 55 55 00 00            	and	edx, 0x5555
   101ab: 09 fa                        	or	edx, edi
   101ad: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   101b4: 81 e7 cc cc 00 00            	and	edi, 0xcccc
   101ba: c1 ea 02                     	shr	edx, 0x2
   101bd: 81 e2 33 33 00 00            	and	edx, 0x3333
   101c3: 09 fa                        	or	edx, edi
   101c5: 89 d7                        	mov	edi, edx
   101c7: c1 e7 04                     	shl	edi, 0x4
   101ca: 81 e7 f0 f0 00 00            	and	edi, 0xf0f0
   101d0: c1 ea 04                     	shr	edx, 0x4
   101d3: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   101d9: 09 d7                        	or	edi, edx
   101db: 8d 14 3f                     	lea	edx, [edi + edi]
   101de: 81 e2 ff 01 00 00            	and	edx, 0x1ff
   101e4: 83 ca 01                     	or	edx, 0x1
   101e7: 85 c9                        	test	ecx, ecx
   101e9: 75 15                        	jne	0x10200 <gz_symbol+0x200>
   101eb: 89 16                        	mov	dword ptr [esi], edx
   101ed: 83 c0 09                     	add	eax, 0x9
   101f0: 5b                           	pop	ebx
   101f1: 5e                           	pop	esi
   101f2: 5f                           	pop	edi
   101f3: 5d                           	pop	ebp
   101f4: c3                           	ret
   101f5: 90                           	nop
   101f6: 90                           	nop
   101f7: 90                           	nop
   101f8: 90                           	nop
   101f9: 90                           	nop
   101fa: 90                           	nop
   101fb: 90                           	nop
   101fc: 90                           	nop
   101fd: 90                           	nop
   101fe: 90                           	nop
   101ff: 90                           	nop
   10200: 89 d7                        	mov	edi, edx
   10202: d3 e7                        	shl	edi, cl
   10204: 09 3e                        	or	dword ptr [esi], edi
   10206: 8d 71 09                     	lea	esi, [ecx + 0x9]
   10209: 83 fe 20                     	cmp	esi, 0x20
   1020c: 76 df                        	jbe	0x101ed <gz_symbol+0x1ed>
   1020e: f7 d9                        	neg	ecx
   10210: d3 ea                        	shr	edx, cl
   10212: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10215: 89 54 9e 04                  	mov	dword ptr [esi + 4*ebx + 0x4], edx
   10219: eb d2                        	jmp	0x101ed <gz_symbol+0x1ed>
   1021b: cc                           	int3
   1021c: cc                           	int3
   1021d: cc                           	int3
   1021e: cc                           	int3
   1021f: cc                           	int3

00010220 <gz_length>:
   10220: 55                           	push	ebp
   10221: 89 e5                        	mov	ebp, esp
   10223: 83 ec 28                     	sub	esp, 0x28
   10226: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   10229: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   1022c: 3d 02 01 00 00               	cmp	eax, 0x102
   10231: 0f 84 19 01 00 00            	je	0x10350 <gz_length+0x130>
   10237: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   1023a: 8d 78 fd                     	lea	edi, [eax - 0x3]
   1023d: 83 ff 07                     	cmp	edi, 0x7
   10240: 0f 86 ba 00 00 00            	jbe	0x10300 <gz_length+0xe0>
   10246: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10249: 89 f8                        	mov	eax, edi
   1024b: d1 e8                        	shr	eax
   1024d: bb 01 00 00 00               	mov	ebx, 0x1
   10252: 89 d9                        	mov	ecx, ebx
   10254: 83 ff 0f                     	cmp	edi, 0xf
   10257: 0f 86 53 01 00 00            	jbe	0x103b0 <gz_length+0x190>
   1025d: 90                           	nop
   1025e: 90                           	nop
   1025f: 90                           	nop
   10260: 41                           	inc	ecx
   10261: 89 f8                        	mov	eax, edi
   10263: d3 e8                        	shr	eax, cl
   10265: 83 f8 07                     	cmp	eax, 0x7
   10268: 77 f6                        	ja	0x10260 <gz_length+0x40>
   1026a: 89 cb                        	mov	ebx, ecx
   1026c: 8d 14 8d 00 00 00 00         	lea	edx, [4*ecx]
   10273: be 01 00 00 00               	mov	esi, 0x1
   10278: d3 e6                        	shl	esi, cl
   1027a: 4e                           	dec	esi
   1027b: 51                           	push	ecx
   1027c: 8d 84 10 01 01 00 00         	lea	eax, [eax + edx + 0x101]
   10283: 50                           	push	eax
   10284: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10287: 50                           	push	eax
   10288: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1028b: 50                           	push	eax
   1028c: e8 6f fd ff ff               	call	0x10000 <gz_symbol>
   10291: 21 f7                        	and	edi, esi
   10293: 89 c6                        	mov	esi, eax
   10295: c1 ee 05                     	shr	esi, 0x5
   10298: 89 75 e0                     	mov	dword ptr [ebp - 0x20], esi
   1029b: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   1029e: 8d 14 b2                     	lea	edx, [edx + 4*esi]
   102a1: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   102a4: 83 c4 10                     	add	esp, 0x10
   102a7: 89 c1                        	mov	ecx, eax
   102a9: 83 e1 1f                     	and	ecx, 0x1f
   102ac: 74 42                        	je	0x102f0 <gz_length+0xd0>
   102ae: 8b 12                        	mov	edx, dword ptr [edx]
   102b0: 89 fe                        	mov	esi, edi
   102b2: d3 e6                        	shl	esi, cl
   102b4: 09 f2                        	or	edx, esi
   102b6: 89 d6                        	mov	esi, edx
   102b8: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   102bb: 89 32                        	mov	dword ptr [edx], esi
   102bd: 8d 14 19                     	lea	edx, [ecx + ebx]
   102c0: 83 fa 20                     	cmp	edx, 0x20
   102c3: 76 10                        	jbe	0x102d5 <gz_length+0xb5>
   102c5: f7 d9                        	neg	ecx
   102c7: 89 fa                        	mov	edx, edi
   102c9: d3 ea                        	shr	edx, cl
   102cb: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   102ce: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   102d1: 89 54 b7 04                  	mov	dword ptr [edi + 4*esi + 0x4], edx
   102d5: 01 d8                        	add	eax, ebx
   102d7: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   102da: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   102dd: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   102e0: 89 ec                        	mov	esp, ebp
   102e2: 5d                           	pop	ebp
   102e3: c3                           	ret
   102e4: 90                           	nop
   102e5: 90                           	nop
   102e6: 90                           	nop
   102e7: 90                           	nop
   102e8: 90                           	nop
   102e9: 90                           	nop
   102ea: 90                           	nop
   102eb: 90                           	nop
   102ec: 90                           	nop
   102ed: 90                           	nop
   102ee: 90                           	nop
   102ef: 90                           	nop
   102f0: 31 d2                        	xor	edx, edx
   102f2: eb bc                        	jmp	0x102b0 <gz_length+0x90>
   102f4: 90                           	nop
   102f5: 90                           	nop
   102f6: 90                           	nop
   102f7: 90                           	nop
   102f8: 90                           	nop
   102f9: 90                           	nop
   102fa: 90                           	nop
   102fb: 90                           	nop
   102fc: 90                           	nop
   102fd: 90                           	nop
   102fe: 90                           	nop
   102ff: 90                           	nop
   10300: 8d 54 00 fc                  	lea	edx, [eax + eax - 0x4]
   10304: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   1030a: 83 e8 02                     	sub	eax, 0x2
   1030d: d1 e8                        	shr	eax
   1030f: 25 55 55 00 00               	and	eax, 0x5555
   10314: 09 c2                        	or	edx, eax
   10316: 8d 04 95 00 00 00 00         	lea	eax, [4*edx]
   1031d: 25 cc cc 00 00               	and	eax, 0xcccc
   10322: c1 ea 02                     	shr	edx, 0x2
   10325: 09 d0                        	or	eax, edx
   10327: c1 e0 03                     	shl	eax, 0x3
   1032a: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   1032d: c1 eb 05                     	shr	ebx, 0x5
   10330: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10333: 8d 14 9a                     	lea	edx, [edx + 4*ebx]
   10336: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10339: 83 e1 1f                     	and	ecx, 0x1f
   1033c: 75 42                        	jne	0x10380 <gz_length+0x160>
   1033e: 89 02                        	mov	dword ptr [edx], eax
   10340: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10343: 83 c0 07                     	add	eax, 0x7
   10346: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10349: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   1034c: 89 ec                        	mov	esp, ebp
   1034e: 5d                           	pop	ebp
   1034f: c3                           	ret
   10350: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10353: c1 e8 05                     	shr	eax, 0x5
   10356: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10359: 8d 1c 83                     	lea	ebx, [ebx + 4*eax]
   1035c: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   1035f: 83 e1 1f                     	and	ecx, 0x1f
   10362: 75 5b                        	jne	0x103bf <gz_length+0x19f>
   10364: c7 03 a3 00 00 00            	mov	dword ptr [ebx], 0xa3
   1036a: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1036d: 83 c0 08                     	add	eax, 0x8
   10370: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10373: 89 ec                        	mov	esp, ebp
   10375: 5d                           	pop	ebp
   10376: c3                           	ret
   10377: 90                           	nop
   10378: 90                           	nop
   10379: 90                           	nop
   1037a: 90                           	nop
   1037b: 90                           	nop
   1037c: 90                           	nop
   1037d: 90                           	nop
   1037e: 90                           	nop
   1037f: 90                           	nop
   10380: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10383: 89 c6                        	mov	esi, eax
   10385: d3 e6                        	shl	esi, cl
   10387: 09 32                        	or	dword ptr [edx], esi
   10389: 8d 51 07                     	lea	edx, [ecx + 0x7]
   1038c: 83 fa 20                     	cmp	edx, 0x20
   1038f: 76 59                        	jbe	0x103ea <gz_length+0x1ca>
   10391: f7 d9                        	neg	ecx
   10393: d3 e8                        	shr	eax, cl
   10395: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   10398: 89 44 9a 04                  	mov	dword ptr [edx + 4*ebx + 0x4], eax
   1039c: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1039f: eb 9f                        	jmp	0x10340 <gz_length+0x120>
   103a1: 90                           	nop
   103a2: 90                           	nop
   103a3: 90                           	nop
   103a4: 90                           	nop
   103a5: 90                           	nop
   103a6: 90                           	nop
   103a7: 90                           	nop
   103a8: 90                           	nop
   103a9: 90                           	nop
   103aa: 90                           	nop
   103ab: 90                           	nop
   103ac: 90                           	nop
   103ad: 90                           	nop
   103ae: 90                           	nop
   103af: 90                           	nop
   103b0: be 01 00 00 00               	mov	esi, 0x1
   103b5: ba 04 00 00 00               	mov	edx, 0x4
   103ba: e9 bc fe ff ff               	jmp	0x1027b <gz_length+0x5b>
   103bf: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   103c2: ba a3 00 00 00               	mov	edx, 0xa3
   103c7: 89 d6                        	mov	esi, edx
   103c9: d3 e6                        	shl	esi, cl
   103cb: 09 33                        	or	dword ptr [ebx], esi
   103cd: 8d 59 08                     	lea	ebx, [ecx + 0x8]
   103d0: 83 fb 20                     	cmp	ebx, 0x20
   103d3: 76 10                        	jbe	0x103e5 <gz_length+0x1c5>
   103d5: f7 d9                        	neg	ecx
   103d7: d3 ea                        	shr	edx, cl
   103d9: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   103dc: 89 54 83 04                  	mov	dword ptr [ebx + 4*eax + 0x4], edx
   103e0: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   103e3: eb 85                        	jmp	0x1036a <gz_length+0x14a>
   103e5: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   103e8: eb 80                        	jmp	0x1036a <gz_length+0x14a>
   103ea: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   103ed: e9 4e ff ff ff               	jmp	0x10340 <gz_length+0x120>
   103f2: cc                           	int3
   103f3: cc                           	int3
   103f4: cc                           	int3
   103f5: cc                           	int3
   103f6: cc                           	int3
   103f7: cc                           	int3
   103f8: cc                           	int3
   103f9: cc                           	int3
   103fa: cc                           	int3
   103fb: cc                           	int3
   103fc: cc                           	int3
   103fd: cc                           	int3
   103fe: cc                           	int3
   103ff: cc                           	int3

00010400 <gz_distance>:
   10400: 55                           	push	ebp
   10401: 89 e5                        	mov	ebp, esp
   10403: 57                           	push	edi
   10404: 56                           	push	esi
   10405: 53                           	push	ebx
   10406: 83 ec 18                     	sub	esp, 0x18
   10409: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   1040c: 8d 70 ff                     	lea	esi, [eax - 0x1]
   1040f: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10412: 83 e0 1f                     	and	eax, 0x1f
   10415: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   10418: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1041b: c1 e8 05                     	shr	eax, 0x5
   1041e: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10421: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10424: 8d 04 87                     	lea	eax, [edi + 4*eax]
   10427: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   1042a: 89 f3                        	mov	ebx, esi
   1042c: d1 eb                        	shr	ebx
   1042e: 83 fe 03                     	cmp	esi, 0x3
   10431: 0f 86 19 01 00 00            	jbe	0x10550 <gz_distance+0x150>
   10437: b8 01 00 00 00               	mov	eax, 0x1
   1043c: 89 c1                        	mov	ecx, eax
   1043e: 83 fb 03                     	cmp	ebx, 0x3
   10441: 0f 86 69 01 00 00            	jbe	0x105b0 <gz_distance+0x1b0>
   10447: 90                           	nop
   10448: 90                           	nop
   10449: 90                           	nop
   1044a: 90                           	nop
   1044b: 90                           	nop
   1044c: 90                           	nop
   1044d: 90                           	nop
   1044e: 90                           	nop
   1044f: 90                           	nop
   10450: 41                           	inc	ecx
   10451: 89 f3                        	mov	ebx, esi
   10453: d3 eb                        	shr	ebx, cl
   10455: 83 fb 03                     	cmp	ebx, 0x3
   10458: 77 f6                        	ja	0x10450 <gz_distance+0x50>
   1045a: 89 c8                        	mov	eax, ecx
   1045c: 8d 14 09                     	lea	edx, [ecx + ecx]
   1045f: bf 01 00 00 00               	mov	edi, 0x1
   10464: d3 e7                        	shl	edi, cl
   10466: 4f                           	dec	edi
   10467: 01 da                        	add	edx, ebx
   10469: 8d 1c 12                     	lea	ebx, [edx + edx]
   1046c: 81 e3 aa aa 00 00            	and	ebx, 0xaaaa
   10472: d1 ea                        	shr	edx
   10474: 81 e2 55 55 00 00            	and	edx, 0x5555
   1047a: 09 da                        	or	edx, ebx
   1047c: 8d 1c 95 00 00 00 00         	lea	ebx, [4*edx]
   10483: 81 e3 cc cc 00 00            	and	ebx, 0xcccc
   10489: c1 ea 02                     	shr	edx, 0x2
   1048c: 89 d1                        	mov	ecx, edx
   1048e: 81 e1 33 33 00 00            	and	ecx, 0x3333
   10494: 09 d9                        	or	ecx, ebx
   10496: 89 ca                        	mov	edx, ecx
   10498: c1 e2 04                     	shl	edx, 0x4
   1049b: 81 e2 f0 f0 00 00            	and	edx, 0xf0f0
   104a1: c1 e9 04                     	shr	ecx, 0x4
   104a4: 81 e1 0f 0f 00 00            	and	ecx, 0xf0f
   104aa: 09 ca                        	or	edx, ecx
   104ac: c1 ea 03                     	shr	edx, 0x3
   104af: 83 e2 1f                     	and	edx, 0x1f
   104b2: 21 f7                        	and	edi, esi
   104b4: 8b 75 0c                     	mov	esi, dword ptr [ebp + 0xc]
   104b7: 83 c6 05                     	add	esi, 0x5
   104ba: 89 75 e4                     	mov	dword ptr [ebp - 0x1c], esi
   104bd: 89 f3                        	mov	ebx, esi
   104bf: 83 e3 1f                     	and	ebx, 0x1f
   104c2: c1 ee 05                     	shr	esi, 0x5
   104c5: 89 75 dc                     	mov	dword ptr [ebp - 0x24], esi
   104c8: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   104cb: 8d 0c b1                     	lea	ecx, [ecx + 4*esi]
   104ce: 89 4d e8                     	mov	dword ptr [ebp - 0x18], ecx
   104d1: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   104d4: 85 f6                        	test	esi, esi
   104d6: 74 68                        	je	0x10540 <gz_distance+0x140>
   104d8: 89 d6                        	mov	esi, edx
   104da: 8a 4d f0                     	mov	cl, byte ptr [ebp - 0x10]
   104dd: d3 e6                        	shl	esi, cl
   104df: 89 f1                        	mov	ecx, esi
   104e1: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   104e4: 09 0e                        	or	dword ptr [esi], ecx
   104e6: 8b 75 f0                     	mov	esi, dword ptr [ebp - 0x10]
   104e9: 8d 4e 05                     	lea	ecx, [esi + 0x5]
   104ec: 83 f9 20                     	cmp	ecx, 0x20
   104ef: 76 10                        	jbe	0x10501 <gz_distance+0x101>
   104f1: 89 f1                        	mov	ecx, esi
   104f3: f7 d9                        	neg	ecx
   104f5: d3 ea                        	shr	edx, cl
   104f7: 8b 4d 08                     	mov	ecx, dword ptr [ebp + 0x8]
   104fa: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   104fd: 89 54 b1 04                  	mov	dword ptr [ecx + 4*esi + 0x4], edx
   10501: 85 db                        	test	ebx, ebx
   10503: 0f 85 b6 00 00 00            	jne	0x105bf <gz_distance+0x1bf>
   10509: 31 d2                        	xor	edx, edx
   1050b: 89 fe                        	mov	esi, edi
   1050d: 88 d9                        	mov	cl, bl
   1050f: d3 e6                        	shl	esi, cl
   10511: 09 f2                        	or	edx, esi
   10513: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10516: 89 16                        	mov	dword ptr [esi], edx
   10518: 8d 14 18                     	lea	edx, [eax + ebx]
   1051b: 83 fa 20                     	cmp	edx, 0x20
   1051e: 76 10                        	jbe	0x10530 <gz_distance+0x130>
   10520: f7 d9                        	neg	ecx
   10522: d3 ef                        	shr	edi, cl
   10524: 89 fa                        	mov	edx, edi
   10526: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10529: 8b 4d dc                     	mov	ecx, dword ptr [ebp - 0x24]
   1052c: 89 54 8f 04                  	mov	dword ptr [edi + 4*ecx + 0x4], edx
   10530: 03 45 e4                     	add	eax, dword ptr [ebp - 0x1c]
   10533: 83 c4 18                     	add	esp, 0x18
   10536: 5b                           	pop	ebx
   10537: 5e                           	pop	esi
   10538: 5f                           	pop	edi
   10539: 5d                           	pop	ebp
   1053a: c3                           	ret
   1053b: 90                           	nop
   1053c: 90                           	nop
   1053d: 90                           	nop
   1053e: 90                           	nop
   1053f: 90                           	nop
   10540: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   10543: 89 16                        	mov	dword ptr [esi], edx
   10545: 8b 11                        	mov	edx, dword ptr [ecx]
   10547: eb c2                        	jmp	0x1050b <gz_distance+0x10b>
   10549: 90                           	nop
   1054a: 90                           	nop
   1054b: 90                           	nop
   1054c: 90                           	nop
   1054d: 90                           	nop
   1054e: 90                           	nop
   1054f: 90                           	nop
   10550: 8d 04 36                     	lea	eax, [esi + esi]
   10553: 25 aa aa 00 00               	and	eax, 0xaaaa
   10558: 09 d8                        	or	eax, ebx
   1055a: c1 e0 0e                     	shl	eax, 0xe
   1055d: c1 e8 0b                     	shr	eax, 0xb
   10560: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10563: 85 ff                        	test	edi, edi
   10565: 74 39                        	je	0x105a0 <gz_distance+0x1a0>
   10567: 89 c2                        	mov	edx, eax
   10569: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   1056c: 89 f9                        	mov	ecx, edi
   1056e: d3 e2                        	shl	edx, cl
   10570: 8b 75 ec                     	mov	esi, dword ptr [ebp - 0x14]
   10573: 09 16                        	or	dword ptr [esi], edx
   10575: 8d 57 05                     	lea	edx, [edi + 0x5]
   10578: 83 fa 20                     	cmp	edx, 0x20
   1057b: 76 0e                        	jbe	0x1058b <gz_distance+0x18b>
   1057d: f7 d9                        	neg	ecx
   1057f: d3 e8                        	shr	eax, cl
   10581: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10584: 8b 55 e0                     	mov	edx, dword ptr [ebp - 0x20]
   10587: 89 44 97 04                  	mov	dword ptr [edi + 4*edx + 0x4], eax
   1058b: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   1058e: 83 c0 05                     	add	eax, 0x5
   10591: 83 c4 18                     	add	esp, 0x18
   10594: 5b                           	pop	ebx
   10595: 5e                           	pop	esi
   10596: 5f                           	pop	edi
   10597: 5d                           	pop	ebp
   10598: c3                           	ret
   10599: 90                           	nop
   1059a: 90                           	nop
   1059b: 90                           	nop
   1059c: 90                           	nop
   1059d: 90                           	nop
   1059e: 90                           	nop
   1059f: 90                           	nop
   105a0: 8b 7d ec                     	mov	edi, dword ptr [ebp - 0x14]
   105a3: 89 07                        	mov	dword ptr [edi], eax
   105a5: eb e4                        	jmp	0x1058b <gz_distance+0x18b>
   105a7: 90                           	nop
   105a8: 90                           	nop
   105a9: 90                           	nop
   105aa: 90                           	nop
   105ab: 90                           	nop
   105ac: 90                           	nop
   105ad: 90                           	nop
   105ae: 90                           	nop
   105af: 90                           	nop
   105b0: bf 01 00 00 00               	mov	edi, 0x1
   105b5: ba 02 00 00 00               	mov	edx, 0x2
   105ba: e9 a8 fe ff ff               	jmp	0x10467 <gz_distance+0x67>
   105bf: 8b 55 e8                     	mov	edx, dword ptr [ebp - 0x18]
   105c2: 8b 12                        	mov	edx, dword ptr [edx]
   105c4: e9 42 ff ff ff               	jmp	0x1050b <gz_distance+0x10b>
   105c9: cc                           	int3
   105ca: cc                           	int3
   105cb: cc                           	int3
   105cc: cc                           	int3
   105cd: cc                           	int3
   105ce: cc                           	int3
   105cf: cc                           	int3

000105d0 <gz_block>:
   105d0: 55                           	push	ebp
   105d1: 89 e5                        	mov	ebp, esp
   105d3: 83 ec 38                     	sub	esp, 0x38
   105d6: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   105d9: 8d 90 00 10 00 00            	lea	edx, [eax + 0x1000]
   105df: 90                           	nop
   105e0: c7 00 00 00 00 00            	mov	dword ptr [eax], 0x0
   105e6: c7 40 04 00 00 00 00         	mov	dword ptr [eax + 0x4], 0x0
   105ed: 83 c0 08                     	add	eax, 0x8
   105f0: 39 c2                        	cmp	edx, eax
   105f2: 75 ec                        	jne	0x105e0 <gz_block+0x10>
   105f4: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   105f7: 81 48 08 00 00 03 00         	or	dword ptr [eax + 0x8], 0x30000
   105fe: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10601: 85 c0                        	test	eax, eax
   10603: 0f 84 eb 01 00 00            	je	0x107f4 <gz_block+0x224>
   10609: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   1060c: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   1060f: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   10612: c7 45 d8 53 00 00 00         	mov	dword ptr [ebp - 0x28], 0x53
   10619: 31 f6                        	xor	esi, esi
   1061b: eb 33                        	jmp	0x10650 <gz_block+0x80>
   1061d: 90                           	nop
   1061e: 90                           	nop
   1061f: 90                           	nop
   10620: 50                           	push	eax
   10621: 8b 45 d4                     	mov	eax, dword ptr [ebp - 0x2c]
   10624: 8b 00                        	mov	eax, dword ptr [eax]
   10626: 8a 4d d0                     	mov	cl, byte ptr [ebp - 0x30]
   10629: d3 e8                        	shr	eax, cl
   1062b: 25 ff 00 00 00               	and	eax, 0xff
   10630: 50                           	push	eax
   10631: 8b 55 d8                     	mov	edx, dword ptr [ebp - 0x28]
   10634: 52                           	push	edx
   10635: 8b 4d 10                     	mov	ecx, dword ptr [ebp + 0x10]
   10638: 51                           	push	ecx
   10639: e8 c2 f9 ff ff               	call	0x10000 <gz_symbol>
   1063e: 89 45 d8                     	mov	dword ptr [ebp - 0x28], eax
   10641: 83 c4 10                     	add	esp, 0x10
   10644: 8b 75 e0                     	mov	esi, dword ptr [ebp - 0x20]
   10647: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   1064a: 0f 83 5d 01 00 00            	jae	0x107ad <gz_block+0x1dd>
   10650: 8d 4e 02                     	lea	ecx, [esi + 0x2]
   10653: 8d 7e 01                     	lea	edi, [esi + 0x1]
   10656: 89 7d e0                     	mov	dword ptr [ebp - 0x20], edi
   10659: 8d 3c f5 00 00 00 00         	lea	edi, [8*esi]
   10660: 89 7d e4                     	mov	dword ptr [ebp - 0x1c], edi
   10663: 89 f0                        	mov	eax, esi
   10665: 83 e0 fc                     	and	eax, -0x4
   10668: 03 45 08                     	add	eax, dword ptr [ebp + 0x8]
   1066b: 89 c3                        	mov	ebx, eax
   1066d: 89 45 d4                     	mov	dword ptr [ebp - 0x2c], eax
   10670: 89 f8                        	mov	eax, edi
   10672: 83 e0 18                     	and	eax, 0x18
   10675: 89 c2                        	mov	edx, eax
   10677: 89 45 d0                     	mov	dword ptr [ebp - 0x30], eax
   1067a: 3b 4d 0c                     	cmp	ecx, dword ptr [ebp + 0xc]
   1067d: 73 a1                        	jae	0x10620 <gz_block+0x50>
   1067f: 89 c8                        	mov	eax, ecx
   10681: c1 e8 02                     	shr	eax, 0x2
   10684: c1 e1 03                     	shl	ecx, 0x3
   10687: 83 e1 18                     	and	ecx, 0x18
   1068a: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   1068d: 8b 3c 87                     	mov	edi, dword ptr [edi + 4*eax]
   10690: d3 ef                        	shr	edi, cl
   10692: 81 e7 ff 00 00 00            	and	edi, 0xff
   10698: 8b 1b                        	mov	ebx, dword ptr [ebx]
   1069a: 88 d1                        	mov	cl, dl
   1069c: d3 eb                        	shr	ebx, cl
   1069e: 89 d9                        	mov	ecx, ebx
   106a0: 81 e1 ff 00 00 00            	and	ecx, 0xff
   106a6: 8d 04 89                     	lea	eax, [ecx + 4*ecx]
   106a9: 8d 04 80                     	lea	eax, [eax + 4*eax]
   106ac: 8d 04 80                     	lea	eax, [eax + 4*eax]
   106af: 01 c0                        	add	eax, eax
   106b1: 01 c8                        	add	eax, ecx
   106b3: 8d 1c 07                     	lea	ebx, [edi + eax]
   106b6: 8b 7d e0                     	mov	edi, dword ptr [ebp - 0x20]
   106b9: 89 f8                        	mov	eax, edi
   106bb: c1 e8 02                     	shr	eax, 0x2
   106be: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   106c5: 83 e1 18                     	and	ecx, 0x18
   106c8: 8b 55 08                     	mov	edx, dword ptr [ebp + 0x8]
   106cb: 8b 04 82                     	mov	eax, dword ptr [edx + 4*eax]
   106ce: d3 e8                        	shr	eax, cl
   106d0: 25 ff 00 00 00               	and	eax, 0xff
   106d5: 89 c1                        	mov	ecx, eax
   106d7: c1 e1 05                     	shl	ecx, 0x5
   106da: 29 c1                        	sub	ecx, eax
   106dc: 01 cb                        	add	ebx, ecx
   106de: 81 e3 ff 03 00 00            	and	ebx, 0x3ff
   106e4: 8b 45 14                     	mov	eax, dword ptr [ebp + 0x14]
   106e7: 8d 04 98                     	lea	eax, [eax + 4*ebx]
   106ea: 8b 18                        	mov	ebx, dword ptr [eax]
   106ec: 89 5d dc                     	mov	dword ptr [ebp - 0x24], ebx
   106ef: 89 38                        	mov	dword ptr [eax], edi
   106f1: 85 db                        	test	ebx, ebx
   106f3: 0f 84 27 ff ff ff            	je	0x10620 <gz_block+0x50>
   106f9: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   106fc: 0f 83 1e ff ff ff            	jae	0x10620 <gz_block+0x50>
   10702: 89 d8                        	mov	eax, ebx
   10704: 29 f0                        	sub	eax, esi
   10706: 89 f7                        	mov	edi, esi
   10708: 31 db                        	xor	ebx, ebx
   1070a: 8d 04 c5 f8 ff ff ff         	lea	eax, [8*eax - 0x8]
   10711: 89 45 cc                     	mov	dword ptr [ebp - 0x34], eax
   10714: 89 75 c8                     	mov	dword ptr [ebp - 0x38], esi
   10717: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   1071a: eb 16                        	jmp	0x10732 <gz_block+0x162>
   1071c: 90                           	nop
   1071d: 90                           	nop
   1071e: 90                           	nop
   1071f: 90                           	nop
   10720: 43                           	inc	ebx
   10721: 47                           	inc	edi
   10722: 83 c2 08                     	add	edx, 0x8
   10725: 81 fb 02 01 00 00            	cmp	ebx, 0x102
   1072b: 74 3e                        	je	0x1076b <gz_block+0x19b>
   1072d: 3b 7d 0c                     	cmp	edi, dword ptr [ebp + 0xc]
   10730: 73 39                        	jae	0x1076b <gz_block+0x19b>
   10732: 8b 45 dc                     	mov	eax, dword ptr [ebp - 0x24]
   10735: 8d 44 18 ff                  	lea	eax, [eax + ebx - 0x1]
   10739: c1 e8 02                     	shr	eax, 0x2
   1073c: 8b 75 cc                     	mov	esi, dword ptr [ebp - 0x34]
   1073f: 8d 0c 16                     	lea	ecx, [esi + edx]
   10742: 83 e1 18                     	and	ecx, 0x18
   10745: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10748: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   1074b: d3 e8                        	shr	eax, cl
   1074d: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10750: 89 fe                        	mov	esi, edi
   10752: c1 ee 02                     	shr	esi, 0x2
   10755: 89 d1                        	mov	ecx, edx
   10757: 83 e1 18                     	and	ecx, 0x18
   1075a: 8b 45 08                     	mov	eax, dword ptr [ebp + 0x8]
   1075d: 8b 34 b0                     	mov	esi, dword ptr [eax + 4*esi]
   10760: d3 ee                        	shr	esi, cl
   10762: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10765: 31 f0                        	xor	eax, esi
   10767: 84 c0                        	test	al, al
   10769: 74 b5                        	je	0x10720 <gz_block+0x150>
   1076b: 8b 75 c8                     	mov	esi, dword ptr [ebp - 0x38]
   1076e: 83 fb 02                     	cmp	ebx, 0x2
   10771: 0f 86 a9 fe ff ff            	jbe	0x10620 <gz_block+0x50>
   10777: 57                           	push	edi
   10778: 53                           	push	ebx
   10779: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   1077c: 50                           	push	eax
   1077d: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10780: 50                           	push	eax
   10781: e8 9a fa ff ff               	call	0x10220 <gz_length>
   10786: 89 c2                        	mov	edx, eax
   10788: 83 c4 0c                     	add	esp, 0xc
   1078b: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   1078e: 2b 45 dc                     	sub	eax, dword ptr [ebp - 0x24]
   10791: 50                           	push	eax
   10792: 52                           	push	edx
   10793: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10796: 50                           	push	eax
   10797: e8 64 fc ff ff               	call	0x10400 <gz_distance>
   1079c: 89 45 d8                     	mov	dword ptr [ebp - 0x28], eax
   1079f: 01 de                        	add	esi, ebx
   107a1: 83 c4 10                     	add	esp, 0x10
   107a4: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   107a7: 0f 82 a3 fe ff ff            	jb	0x10650 <gz_block+0x80>
   107ad: 8b 7d d8                     	mov	edi, dword ptr [ebp - 0x28]
   107b0: 89 f9                        	mov	ecx, edi
   107b2: c1 e9 05                     	shr	ecx, 0x5
   107b5: 8d 47 07                     	lea	eax, [edi + 0x7]
   107b8: 83 e7 1f                     	and	edi, 0x1f
   107bb: 75 17                        	jne	0x107d4 <gz_block+0x204>
   107bd: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   107c0: c7 04 8f 00 00 00 00         	mov	dword ptr [edi + 4*ecx], 0x0
   107c7: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   107ca: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   107cd: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   107d0: 89 ec                        	mov	esp, ebp
   107d2: 5d                           	pop	ebp
   107d3: c3                           	ret
   107d4: 8d 57 07                     	lea	edx, [edi + 0x7]
   107d7: 83 fa 20                     	cmp	edx, 0x20
   107da: 76 21                        	jbe	0x107fd <gz_block+0x22d>
   107dc: 8b 7d 10                     	mov	edi, dword ptr [ebp + 0x10]
   107df: c7 44 8f 04 00 00 00 00      	mov	dword ptr [edi + 4*ecx + 0x4], 0x0
   107e7: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   107ea: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   107ed: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   107f0: 89 ec                        	mov	esp, ebp
   107f2: 5d                           	pop	ebp
   107f3: c3                           	ret
   107f4: b8 5a 00 00 00               	mov	eax, 0x5a
   107f9: 89 ec                        	mov	esp, ebp
   107fb: 5d                           	pop	ebp
   107fc: c3                           	ret
   107fd: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   10800: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   10803: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   10806: eb c8                        	jmp	0x107d0 <gz_block+0x200>
   10808: cc                           	int3
   10809: cc                           	int3
   1080a: cc                           	int3
   1080b: cc                           	int3
   1080c: cc                           	int3
   1080d: cc                           	int3
   1080e: cc                           	int3
   1080f: cc                           	int3

00010810 <gz_encode>:
   10810: 55                           	push	ebp
   10811: 89 e5                        	mov	ebp, esp
   10813: 83 ec 38                     	sub	esp, 0x38
   10816: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10819: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   1081c: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   1081f: 81 7d 0c 00 10 00 00         	cmp	dword ptr [ebp + 0xc], 0x1000
   10826: 76 09                        	jbe	0x10831 <gz_encode+0x21>
   10828: 31 c0                        	xor	eax, eax
   1082a: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1082d: 89 ec                        	mov	esp, ebp
   1082f: 5d                           	pop	ebp
   10830: c3                           	ret
   10831: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   10834: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   10837: c7 06 1f 8b 08 00            	mov	dword ptr [esi], 0x88b1f
   1083d: c7 46 04 00 00 00 00         	mov	dword ptr [esi + 0x4], 0x0
   10844: c7 46 08 00 ff 00 00         	mov	dword ptr [esi + 0x8], 0xff00
   1084b: 52                           	push	edx
   1084c: 56                           	push	esi
   1084d: 8b 5d 0c                     	mov	ebx, dword ptr [ebp + 0xc]
   10850: 53                           	push	ebx
   10851: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10854: 57                           	push	edi
   10855: e8 76 fd ff ff               	call	0x105d0 <gz_block>
   1085a: 83 c0 07                     	add	eax, 0x7
   1085d: 89 c2                        	mov	edx, eax
   1085f: 83 e2 f8                     	and	edx, -0x8
   10862: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   10865: 83 c4 10                     	add	esp, 0x10
   10868: 31 c9                        	xor	ecx, ecx
   1086a: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   1086d: 90                           	nop
   1086e: 90                           	nop
   1086f: 90                           	nop
   10870: 89 cb                        	mov	ebx, ecx
   10872: 83 e3 01                     	and	ebx, 0x1
   10875: f7 db                        	neg	ebx
   10877: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   1087d: 89 cf                        	mov	edi, ecx
   1087f: d1 ef                        	shr	edi
   10881: 31 fb                        	xor	ebx, edi
   10883: 89 df                        	mov	edi, ebx
   10885: d1 ef                        	shr	edi
   10887: 83 e3 01                     	and	ebx, 0x1
   1088a: f7 db                        	neg	ebx
   1088c: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10892: 31 df                        	xor	edi, ebx
   10894: 89 fb                        	mov	ebx, edi
   10896: d1 eb                        	shr	ebx
   10898: 83 e7 01                     	and	edi, 0x1
   1089b: f7 df                        	neg	edi
   1089d: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   108a3: 31 fb                        	xor	ebx, edi
   108a5: 89 df                        	mov	edi, ebx
   108a7: d1 ef                        	shr	edi
   108a9: 83 e3 01                     	and	ebx, 0x1
   108ac: f7 db                        	neg	ebx
   108ae: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   108b4: 31 df                        	xor	edi, ebx
   108b6: 89 fb                        	mov	ebx, edi
   108b8: d1 eb                        	shr	ebx
   108ba: 83 e7 01                     	and	edi, 0x1
   108bd: f7 df                        	neg	edi
   108bf: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   108c5: 31 fb                        	xor	ebx, edi
   108c7: 89 df                        	mov	edi, ebx
   108c9: d1 ef                        	shr	edi
   108cb: 83 e3 01                     	and	ebx, 0x1
   108ce: f7 db                        	neg	ebx
   108d0: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   108d6: 31 df                        	xor	edi, ebx
   108d8: 89 fb                        	mov	ebx, edi
   108da: d1 eb                        	shr	ebx
   108dc: 83 e7 01                     	and	edi, 0x1
   108df: f7 df                        	neg	edi
   108e1: 81 e7 20 83 b8 ed            	and	edi, 0xedb88320
   108e7: 31 fb                        	xor	ebx, edi
   108e9: 89 df                        	mov	edi, ebx
   108eb: d1 ef                        	shr	edi
   108ed: 83 e3 01                     	and	ebx, 0x1
   108f0: f7 db                        	neg	ebx
   108f2: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   108f8: 31 df                        	xor	edi, ebx
   108fa: 89 3c 8a                     	mov	dword ptr [edx + 4*ecx], edi
   108fd: 41                           	inc	ecx
   108fe: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10904: 0f 85 66 ff ff ff            	jne	0x10870 <gz_encode+0x60>
   1090a: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   1090d: 85 c9                        	test	ecx, ecx
   1090f: 0f 84 97 01 00 00            	je	0x10aac <gz_encode+0x29c>
   10915: bb ff ff ff ff               	mov	ebx, 0xffffffff
   1091a: 31 ff                        	xor	edi, edi
   1091c: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   1091f: 89 75 10                     	mov	dword ptr [ebp + 0x10], esi
   10922: 8b 75 08                     	mov	esi, dword ptr [ebp + 0x8]
   10925: 89 f8                        	mov	eax, edi
   10927: c1 e8 02                     	shr	eax, 0x2
   1092a: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   10931: 83 e1 18                     	and	ecx, 0x18
   10934: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   10937: d3 e8                        	shr	eax, cl
   10939: 31 d8                        	xor	eax, ebx
   1093b: 25 ff 00 00 00               	and	eax, 0xff
   10940: c1 eb 08                     	shr	ebx, 0x8
   10943: 33 1c 82                     	xor	ebx, dword ptr [edx + 4*eax]
   10946: 47                           	inc	edi
   10947: 39 7d 0c                     	cmp	dword ptr [ebp + 0xc], edi
   1094a: 75 d9                        	jne	0x10925 <gz_encode+0x115>
   1094c: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   1094f: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10952: f7 d3                        	not	ebx
   10954: 89 da                        	mov	edx, ebx
   10956: 81 e2 ff ff 00 00            	and	edx, 0xffff
   1095c: c1 eb 10                     	shr	ebx, 0x10
   1095f: 89 5d d8                     	mov	dword ptr [ebp - 0x28], ebx
   10962: 8b 5d e4                     	mov	ebx, dword ptr [ebp - 0x1c]
   10965: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   10968: 89 cf                        	mov	edi, ecx
   1096a: c1 ef 05                     	shr	edi, 0x5
   1096d: c1 eb 05                     	shr	ebx, 0x5
   10970: 89 5d d0                     	mov	dword ptr [ebp - 0x30], ebx
   10973: 8d 1c 9e                     	lea	ebx, [esi + 4*ebx]
   10976: 89 5d d4                     	mov	dword ptr [ebp - 0x2c], ebx
   10979: 83 e0 18                     	and	eax, 0x18
   1097c: 89 45 dc                     	mov	dword ptr [ebp - 0x24], eax
   1097f: 75 30                        	jne	0x109b1 <gz_encode+0x1a1>
   10981: 89 13                        	mov	dword ptr [ebx], edx
   10983: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   10986: c1 e0 10                     	shl	eax, 0x10
   10989: 09 04 be                     	or	dword ptr [esi + 4*edi], eax
   1098c: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   1098f: 8d 41 20                     	lea	eax, [ecx + 0x20]
   10992: c1 e8 05                     	shr	eax, 0x5
   10995: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10998: 89 14 86                     	mov	dword ptr [esi + 4*eax], edx
   1099b: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   1099e: 83 c0 40                     	add	eax, 0x40
   109a1: c1 e8 03                     	shr	eax, 0x3
   109a4: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   109a7: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   109aa: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   109ad: 89 ec                        	mov	esp, ebp
   109af: 5d                           	pop	ebp
   109b0: c3                           	ret
   109b1: 89 c8                        	mov	eax, ecx
   109b3: 83 e0 1f                     	and	eax, 0x1f
   109b6: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   109b9: 89 d3                        	mov	ebx, edx
   109bb: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   109be: d3 e3                        	shl	ebx, cl
   109c0: 8b 45 d4                     	mov	eax, dword ptr [ebp - 0x2c]
   109c3: 09 18                        	or	dword ptr [eax], ebx
   109c5: 8b 4d dc                     	mov	ecx, dword ptr [ebp - 0x24]
   109c8: 83 c1 10                     	add	ecx, 0x10
   109cb: 89 4d d4                     	mov	dword ptr [ebp - 0x2c], ecx
   109ce: 83 f9 20                     	cmp	ecx, 0x20
   109d1: 76 11                        	jbe	0x109e4 <gz_encode+0x1d4>
   109d3: c1 ea 08                     	shr	edx, 0x8
   109d6: 8b 45 d0                     	mov	eax, dword ptr [ebp - 0x30]
   109d9: 89 54 86 04                  	mov	dword ptr [esi + 4*eax + 0x4], edx
   109dd: c7 45 d4 28 00 00 00         	mov	dword ptr [ebp - 0x2c], 0x28
   109e4: 8b 55 e0                     	mov	edx, dword ptr [ebp - 0x20]
   109e7: 85 d2                        	test	edx, edx
   109e9: 75 50                        	jne	0x10a3b <gz_encode+0x22b>
   109eb: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   109ee: 89 04 be                     	mov	dword ptr [esi + 4*edi], eax
   109f1: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   109f4: 8d 51 30                     	lea	edx, [ecx + 0x30]
   109f7: c1 ea 05                     	shr	edx, 0x5
   109fa: 89 d3                        	mov	ebx, edx
   109fc: 8d 51 20                     	lea	edx, [ecx + 0x20]
   109ff: c1 ea 05                     	shr	edx, 0x5
   10a02: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   10a09: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10a0c: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10a0f: d3 e0                        	shl	eax, cl
   10a11: 09 04 96                     	or	dword ptr [esi + 4*edx], eax
   10a14: 83 7d d4 20                  	cmp	dword ptr [ebp - 0x2c], 0x20
   10a18: 76 15                        	jbe	0x10a2f <gz_encode+0x21f>
   10a1a: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10a1d: f7 d9                        	neg	ecx
   10a1f: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10a22: d3 ea                        	shr	edx, cl
   10a24: 89 54 3e 04                  	mov	dword ptr [esi + edi + 0x4], edx
   10a28: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   10a2b: 85 c0                        	test	eax, eax
   10a2d: 75 61                        	jne	0x10a90 <gz_encode+0x280>
   10a2f: c7 04 9e 00 00 00 00         	mov	dword ptr [esi + 4*ebx], 0x0
   10a36: e9 60 ff ff ff               	jmp	0x1099b <gz_encode+0x18b>
   10a3b: 8b 5d d8                     	mov	ebx, dword ptr [ebp - 0x28]
   10a3e: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   10a41: 88 c1                        	mov	cl, al
   10a43: d3 e3                        	shl	ebx, cl
   10a45: 09 1c be                     	or	dword ptr [esi + 4*edi], ebx
   10a48: 83 c0 10                     	add	eax, 0x10
   10a4b: 83 f8 20                     	cmp	eax, 0x20
   10a4e: 76 0a                        	jbe	0x10a5a <gz_encode+0x24a>
   10a50: 8b 45 d8                     	mov	eax, dword ptr [ebp - 0x28]
   10a53: c1 e8 08                     	shr	eax, 0x8
   10a56: 89 44 be 04                  	mov	dword ptr [esi + 4*edi + 0x4], eax
   10a5a: 8b 55 e4                     	mov	edx, dword ptr [ebp - 0x1c]
   10a5d: 8d 42 30                     	lea	eax, [edx + 0x30]
   10a60: 89 c3                        	mov	ebx, eax
   10a62: c1 eb 05                     	shr	ebx, 0x5
   10a65: 83 e0 1f                     	and	eax, 0x1f
   10a68: 89 45 e0                     	mov	dword ptr [ebp - 0x20], eax
   10a6b: 83 c2 20                     	add	edx, 0x20
   10a6e: c1 ea 05                     	shr	edx, 0x5
   10a71: 8d 3c 95 00 00 00 00         	lea	edi, [4*edx]
   10a78: 8d 14 3e                     	lea	edx, [esi + edi]
   10a7b: 8b 45 0c                     	mov	eax, dword ptr [ebp + 0xc]
   10a7e: 8a 4d dc                     	mov	cl, byte ptr [ebp - 0x24]
   10a81: d3 e0                        	shl	eax, cl
   10a83: 09 02                        	or	dword ptr [edx], eax
   10a85: 83 7d d4 20                  	cmp	dword ptr [ebp - 0x2c], 0x20
   10a89: 77 8f                        	ja	0x10a1a <gz_encode+0x20a>
   10a8b: eb 9b                        	jmp	0x10a28 <gz_encode+0x218>
   10a8d: 90                           	nop
   10a8e: 90                           	nop
   10a8f: 90                           	nop
   10a90: 8b 45 e0                     	mov	eax, dword ptr [ebp - 0x20]
   10a93: 83 c0 10                     	add	eax, 0x10
   10a96: 83 f8 20                     	cmp	eax, 0x20
   10a99: 0f 86 fc fe ff ff            	jbe	0x1099b <gz_encode+0x18b>
   10a9f: c7 44 9e 04 00 00 00 00      	mov	dword ptr [esi + 4*ebx + 0x4], 0x0
   10aa7: e9 ef fe ff ff               	jmp	0x1099b <gz_encode+0x18b>
   10aac: c7 45 d8 00 00 00 00         	mov	dword ptr [ebp - 0x28], 0x0
   10ab3: 31 d2                        	xor	edx, edx
   10ab5: e9 a8 fe ff ff               	jmp	0x10962 <gz_encode+0x152>
   10aba: cc                           	int3
   10abb: cc                           	int3
   10abc: cc                           	int3
   10abd: cc                           	int3
   10abe: cc                           	int3
   10abf: cc                           	int3

00010ac0 <gz_unpack>:
   10ac0: 55                           	push	ebp
   10ac1: 89 e5                        	mov	ebp, esp
   10ac3: 57                           	push	edi
   10ac4: 56                           	push	esi
   10ac5: 53                           	push	ebx
   10ac6: 83 ec 14                     	sub	esp, 0x14
   10ac9: 8b 7d 08                     	mov	edi, dword ptr [ebp + 0x8]
   10acc: c7 45 f0 00 00 00 00         	mov	dword ptr [ebp - 0x10], 0x0
   10ad3: be 53 00 00 00               	mov	esi, 0x53
   10ad8: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10adb: 0f 83 af 02 00 00            	jae	0x10d90 <gz_unpack+0x2d0>
   10ae1: 90                           	nop
   10ae2: 90                           	nop
   10ae3: 90                           	nop
   10ae4: 90                           	nop
   10ae5: 90                           	nop
   10ae6: 90                           	nop
   10ae7: 90                           	nop
   10ae8: 90                           	nop
   10ae9: 90                           	nop
   10aea: 90                           	nop
   10aeb: 90                           	nop
   10aec: 90                           	nop
   10aed: 90                           	nop
   10aee: 90                           	nop
   10aef: 90                           	nop
   10af0: 89 f2                        	mov	edx, esi
   10af2: 83 e2 1f                     	and	edx, 0x1f
   10af5: 89 f3                        	mov	ebx, esi
   10af7: c1 eb 05                     	shr	ebx, 0x5
   10afa: 8b 04 9f                     	mov	eax, dword ptr [edi + 4*ebx]
   10afd: 89 f1                        	mov	ecx, esi
   10aff: d3 e8                        	shr	eax, cl
   10b01: 8d 4a 09                     	lea	ecx, [edx + 0x9]
   10b04: 83 f9 20                     	cmp	ecx, 0x20
   10b07: 76 0c                        	jbe	0x10b15 <gz_unpack+0x55>
   10b09: 8b 5c 9f 04                  	mov	ebx, dword ptr [edi + 4*ebx + 0x4]
   10b0d: 88 d1                        	mov	cl, dl
   10b0f: f7 d9                        	neg	ecx
   10b11: d3 e3                        	shl	ebx, cl
   10b13: 09 d8                        	or	eax, ebx
   10b15: 25 ff 01 00 00               	and	eax, 0x1ff
   10b1a: 8d 14 00                     	lea	edx, [eax + eax]
   10b1d: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   10b23: d1 e8                        	shr	eax
   10b25: 25 55 55 00 00               	and	eax, 0x5555
   10b2a: 89 d1                        	mov	ecx, edx
   10b2c: 09 c1                        	or	ecx, eax
   10b2e: 8d 04 8d 00 00 00 00         	lea	eax, [4*ecx]
   10b35: 25 cc cc 00 00               	and	eax, 0xcccc
   10b3a: c1 e9 02                     	shr	ecx, 0x2
   10b3d: 89 ca                        	mov	edx, ecx
   10b3f: 81 e2 33 33 00 00            	and	edx, 0x3333
   10b45: 09 c2                        	or	edx, eax
   10b47: 89 d0                        	mov	eax, edx
   10b49: c1 e0 04                     	shl	eax, 0x4
   10b4c: 25 f0 f0 00 00               	and	eax, 0xf0f0
   10b51: c1 ea 04                     	shr	edx, 0x4
   10b54: 81 e2 0f 0f 00 00            	and	edx, 0xf0f
   10b5a: 09 c2                        	or	edx, eax
   10b5c: 89 d0                        	mov	eax, edx
   10b5e: c1 e0 08                     	shl	eax, 0x8
   10b61: 25 ff ff 00 00               	and	eax, 0xffff
   10b66: c1 ea 08                     	shr	edx, 0x8
   10b69: 09 d0                        	or	eax, edx
   10b6b: 89 c2                        	mov	edx, eax
   10b6d: c1 ea 07                     	shr	edx, 0x7
   10b70: 3d 80 2f 00 00               	cmp	eax, 0x2f80
   10b75: 0f 87 a5 01 00 00            	ja	0x10d20 <gz_unpack+0x260>
   10b7b: c1 e8 09                     	shr	eax, 0x9
   10b7e: 89 c2                        	mov	edx, eax
   10b80: 8d 80 00 01 00 00            	lea	eax, [eax + 0x100]
   10b86: 0f 84 14 02 00 00            	je	0x10da0 <gz_unpack+0x2e0>
   10b8c: 83 c6 07                     	add	esi, 0x7
   10b8f: 3d 08 01 00 00               	cmp	eax, 0x108
   10b94: 0f 86 8b 02 00 00            	jbe	0x10e25 <gz_unpack+0x365>
   10b9a: 90                           	nop
   10b9b: 90                           	nop
   10b9c: 90                           	nop
   10b9d: 90                           	nop
   10b9e: 90                           	nop
   10b9f: 90                           	nop
   10ba0: 2d 01 01 00 00               	sub	eax, 0x101
   10ba5: 89 c3                        	mov	ebx, eax
   10ba7: c1 eb 02                     	shr	ebx, 0x2
   10baa: 89 5d e4                     	mov	dword ptr [ebp - 0x1c], ebx
   10bad: 8d 53 ff                     	lea	edx, [ebx - 0x1]
   10bb0: 83 e0 03                     	and	eax, 0x3
   10bb3: 83 c0 04                     	add	eax, 0x4
   10bb6: 88 d1                        	mov	cl, dl
   10bb8: d3 e0                        	shl	eax, cl
   10bba: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10bbd: 89 f3                        	mov	ebx, esi
   10bbf: 83 e3 1f                     	and	ebx, 0x1f
   10bc2: 89 5d e0                     	mov	dword ptr [ebp - 0x20], ebx
   10bc5: 89 f0                        	mov	eax, esi
   10bc7: c1 e8 05                     	shr	eax, 0x5
   10bca: 8b 1c 87                     	mov	ebx, dword ptr [edi + 4*eax]
   10bcd: 89 f1                        	mov	ecx, esi
   10bcf: d3 eb                        	shr	ebx, cl
   10bd1: 89 5d ec                     	mov	dword ptr [ebp - 0x14], ebx
   10bd4: 8b 4d e0                     	mov	ecx, dword ptr [ebp - 0x20]
   10bd7: 01 d1                        	add	ecx, edx
   10bd9: 83 f9 20                     	cmp	ecx, 0x20
   10bdc: 76 0e                        	jbe	0x10bec <gz_unpack+0x12c>
   10bde: 8b 44 87 04                  	mov	eax, dword ptr [edi + 4*eax + 0x4]
   10be2: 8a 4d e0                     	mov	cl, byte ptr [ebp - 0x20]
   10be5: f7 d9                        	neg	ecx
   10be7: d3 e0                        	shl	eax, cl
   10be9: 09 45 ec                     	or	dword ptr [ebp - 0x14], eax
   10bec: b8 01 00 00 00               	mov	eax, 0x1
   10bf1: 88 d1                        	mov	cl, dl
   10bf3: d3 e0                        	shl	eax, cl
   10bf5: 48                           	dec	eax
   10bf6: 23 45 ec                     	and	eax, dword ptr [ebp - 0x14]
   10bf9: 8b 5d e8                     	mov	ebx, dword ptr [ebp - 0x18]
   10bfc: 8d 44 03 03                  	lea	eax, [ebx + eax + 0x3]
   10c00: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10c03: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10c06: 8d 74 06 ff                  	lea	esi, [esi + eax - 0x1]
   10c0a: 89 f0                        	mov	eax, esi
   10c0c: 83 e0 1f                     	and	eax, 0x1f
   10c0f: 89 f2                        	mov	edx, esi
   10c11: c1 ea 05                     	shr	edx, 0x5
   10c14: 8b 1c 97                     	mov	ebx, dword ptr [edi + 4*edx]
   10c17: 89 f1                        	mov	ecx, esi
   10c19: d3 eb                        	shr	ebx, cl
   10c1b: 8d 48 05                     	lea	ecx, [eax + 0x5]
   10c1e: 83 f9 20                     	cmp	ecx, 0x20
   10c21: 76 0c                        	jbe	0x10c2f <gz_unpack+0x16f>
   10c23: 8b 54 97 04                  	mov	edx, dword ptr [edi + 4*edx + 0x4]
   10c27: 88 c1                        	mov	cl, al
   10c29: f7 d9                        	neg	ecx
   10c2b: d3 e2                        	shl	edx, cl
   10c2d: 09 d3                        	or	ebx, edx
   10c2f: 89 d8                        	mov	eax, ebx
   10c31: 83 e0 1f                     	and	eax, 0x1f
   10c34: 8d 14 00                     	lea	edx, [eax + eax]
   10c37: 81 e2 aa aa 00 00            	and	edx, 0xaaaa
   10c3d: d1 e8                        	shr	eax
   10c3f: 25 55 55 00 00               	and	eax, 0x5555
   10c44: 09 d0                        	or	eax, edx
   10c46: 8d 14 85 00 00 00 00         	lea	edx, [4*eax]
   10c4d: 81 e2 cc cc 00 00            	and	edx, 0xcccc
   10c53: c1 e8 02                     	shr	eax, 0x2
   10c56: 25 33 33 00 00               	and	eax, 0x3333
   10c5b: 09 d0                        	or	eax, edx
   10c5d: 89 c2                        	mov	edx, eax
   10c5f: c1 e2 04                     	shl	edx, 0x4
   10c62: 81 e2 f0 f0 00 00            	and	edx, 0xf0f0
   10c68: c1 e8 04                     	shr	eax, 0x4
   10c6b: 09 d0                        	or	eax, edx
   10c6d: 89 c1                        	mov	ecx, eax
   10c6f: c1 e1 08                     	shl	ecx, 0x8
   10c72: 89 c2                        	mov	edx, eax
   10c74: c1 ea 03                     	shr	edx, 0x3
   10c77: 3d e8 00 00 00               	cmp	eax, 0xe8
   10c7c: 0f 87 0e 01 00 00            	ja	0x10d90 <gz_unpack+0x2d0>
   10c82: 83 c6 05                     	add	esi, 0x5
   10c85: 83 fa 03                     	cmp	edx, 0x3
   10c88: 0f 87 3a 01 00 00            	ja	0x10dc8 <gz_unpack+0x308>
   10c8e: 8d 42 01                     	lea	eax, [edx + 0x1]
   10c91: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10c94: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10c97: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10c9a: 29 da                        	sub	edx, ebx
   10c9c: 8b 45 e8                     	mov	eax, dword ptr [ebp - 0x18]
   10c9f: 39 c2                        	cmp	edx, eax
   10ca1: 0f 82 e9 00 00 00            	jb	0x10d90 <gz_unpack+0x2d0>
   10ca7: 89 d9                        	mov	ecx, ebx
   10ca9: 3b 5d ec                     	cmp	ebx, dword ptr [ebp - 0x14]
   10cac: 0f 82 de 00 00 00            	jb	0x10d90 <gz_unpack+0x2d0>
   10cb2: 89 da                        	mov	edx, ebx
   10cb4: 2b 55 ec                     	sub	edx, dword ptr [ebp - 0x14]
   10cb7: 8d 1c dd 00 00 00 00         	lea	ebx, [8*ebx]
   10cbe: 01 c1                        	add	ecx, eax
   10cc0: 89 4d f0                     	mov	dword ptr [ebp - 0x10], ecx
   10cc3: 2b 4d ec                     	sub	ecx, dword ptr [ebp - 0x14]
   10cc6: 89 4d ec                     	mov	dword ptr [ebp - 0x14], ecx
   10cc9: 89 75 e8                     	mov	dword ptr [ebp - 0x18], esi
   10ccc: eb 0f                        	jmp	0x10cdd <gz_unpack+0x21d>
   10cce: 90                           	nop
   10ccf: 90                           	nop
   10cd0: d3 e0                        	shl	eax, cl
   10cd2: 09 06                        	or	dword ptr [esi], eax
   10cd4: 42                           	inc	edx
   10cd5: 3b 55 ec                     	cmp	edx, dword ptr [ebp - 0x14]
   10cd8: 74 36                        	je	0x10d10 <gz_unpack+0x250>
   10cda: 83 c3 08                     	add	ebx, 0x8
   10cdd: 89 d0                        	mov	eax, edx
   10cdf: c1 e8 02                     	shr	eax, 0x2
   10ce2: 8d 0c d5 00 00 00 00         	lea	ecx, [8*edx]
   10ce9: 83 e1 18                     	and	ecx, 0x18
   10cec: 8b 75 10                     	mov	esi, dword ptr [ebp + 0x10]
   10cef: 8b 04 86                     	mov	eax, dword ptr [esi + 4*eax]
   10cf2: d3 e8                        	shr	eax, cl
   10cf4: 25 ff 00 00 00               	and	eax, 0xff
   10cf9: 89 d9                        	mov	ecx, ebx
   10cfb: c1 e9 05                     	shr	ecx, 0x5
   10cfe: 8d 34 8e                     	lea	esi, [esi + 4*ecx]
   10d01: 89 d9                        	mov	ecx, ebx
   10d03: 83 e1 1f                     	and	ecx, 0x1f
   10d06: 75 c8                        	jne	0x10cd0 <gz_unpack+0x210>
   10d08: 89 06                        	mov	dword ptr [esi], eax
   10d0a: 42                           	inc	edx
   10d0b: 39 55 ec                     	cmp	dword ptr [ebp - 0x14], edx
   10d0e: 75 ca                        	jne	0x10cda <gz_unpack+0x21a>
   10d10: 8b 75 e8                     	mov	esi, dword ptr [ebp - 0x18]
   10d13: e9 c0 fd ff ff               	jmp	0x10ad8 <gz_unpack+0x18>
   10d18: 90                           	nop
   10d19: 90                           	nop
   10d1a: 90                           	nop
   10d1b: 90                           	nop
   10d1c: 90                           	nop
   10d1d: 90                           	nop
   10d1e: 90                           	nop
   10d1f: 90                           	nop
   10d20: 8d 4a a0                     	lea	ecx, [edx - 0x60]
   10d23: 81 f9 1f 01 00 00            	cmp	ecx, 0x11f
   10d29: 0f 87 01 01 00 00            	ja	0x10e30 <gz_unpack+0x370>
   10d2f: c1 e8 08                     	shr	eax, 0x8
   10d32: 83 e8 30                     	sub	eax, 0x30
   10d35: 83 c6 08                     	add	esi, 0x8
   10d38: 8b 5d f0                     	mov	ebx, dword ptr [ebp - 0x10]
   10d3b: 3b 5d 14                     	cmp	ebx, dword ptr [ebp + 0x14]
   10d3e: 73 50                        	jae	0x10d90 <gz_unpack+0x2d0>
   10d40: 8d 0c dd 00 00 00 00         	lea	ecx, [8*ebx]
   10d47: 89 ca                        	mov	edx, ecx
   10d49: c1 ea 05                     	shr	edx, 0x5
   10d4c: 8b 5d 10                     	mov	ebx, dword ptr [ebp + 0x10]
   10d4f: 8d 14 93                     	lea	edx, [ebx + 4*edx]
   10d52: 83 e1 1f                     	and	ecx, 0x1f
   10d55: 74 19                        	je	0x10d70 <gz_unpack+0x2b0>
   10d57: d3 e0                        	shl	eax, cl
   10d59: 09 02                        	or	dword ptr [edx], eax
   10d5b: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10d5e: 73 30                        	jae	0x10d90 <gz_unpack+0x2d0>
   10d60: ff 45 f0                     	inc	dword ptr [ebp - 0x10]
   10d63: e9 88 fd ff ff               	jmp	0x10af0 <gz_unpack+0x30>
   10d68: 90                           	nop
   10d69: 90                           	nop
   10d6a: 90                           	nop
   10d6b: 90                           	nop
   10d6c: 90                           	nop
   10d6d: 90                           	nop
   10d6e: 90                           	nop
   10d6f: 90                           	nop
   10d70: 89 02                        	mov	dword ptr [edx], eax
   10d72: 3b 75 0c                     	cmp	esi, dword ptr [ebp + 0xc]
   10d75: 72 e9                        	jb	0x10d60 <gz_unpack+0x2a0>
   10d77: 89 c8                        	mov	eax, ecx
   10d79: 83 c4 14                     	add	esp, 0x14
   10d7c: 5b                           	pop	ebx
   10d7d: 5e                           	pop	esi
   10d7e: 5f                           	pop	edi
   10d7f: 5d                           	pop	ebp
   10d80: c3                           	ret
   10d81: 90                           	nop
   10d82: 90                           	nop
   10d83: 90                           	nop
   10d84: 90                           	nop
   10d85: 90                           	nop
   10d86: 90                           	nop
   10d87: 90                           	nop
   10d88: 90                           	nop
   10d89: 90                           	nop
   10d8a: 90                           	nop
   10d8b: 90                           	nop
   10d8c: 90                           	nop
   10d8d: 90                           	nop
   10d8e: 90                           	nop
   10d8f: 90                           	nop
   10d90: 31 c9                        	xor	ecx, ecx
   10d92: 89 c8                        	mov	eax, ecx
   10d94: 83 c4 14                     	add	esp, 0x14
   10d97: 5b                           	pop	ebx
   10d98: 5e                           	pop	esi
   10d99: 5f                           	pop	edi
   10d9a: 5d                           	pop	ebp
   10d9b: c3                           	ret
   10d9c: 90                           	nop
   10d9d: 90                           	nop
   10d9e: 90                           	nop
   10d9f: 90                           	nop
   10da0: 8d 46 0e                     	lea	eax, [esi + 0xe]
   10da3: c1 e8 03                     	shr	eax, 0x3
   10da6: 8b 55 0c                     	mov	edx, dword ptr [ebp + 0xc]
   10da9: c1 ea 03                     	shr	edx, 0x3
   10dac: 39 d0                        	cmp	eax, edx
   10dae: 0f 94 c0                     	sete	al
   10db1: 8b 7d f0                     	mov	edi, dword ptr [ebp - 0x10]
   10db4: 31 c9                        	xor	ecx, ecx
   10db6: 3b 7d 14                     	cmp	edi, dword ptr [ebp + 0x14]
   10db9: 0f 94 c1                     	sete	cl
   10dbc: 21 c1                        	and	ecx, eax
   10dbe: 89 c8                        	mov	eax, ecx
   10dc0: 83 c4 14                     	add	esp, 0x14
   10dc3: 5b                           	pop	ebx
   10dc4: 5e                           	pop	esi
   10dc5: 5f                           	pop	edi
   10dc6: 5d                           	pop	ebp
   10dc7: c3                           	ret
   10dc8: 89 c8                        	mov	eax, ecx
   10dca: c1 e8 0c                     	shr	eax, 0xc
   10dcd: 8d 58 ff                     	lea	ebx, [eax - 0x1]
   10dd0: 83 e2 01                     	and	edx, 0x1
   10dd3: 8d 42 02                     	lea	eax, [edx + 0x2]
   10dd6: 88 d9                        	mov	cl, bl
   10dd8: d3 e0                        	shl	eax, cl
   10dda: 89 45 e4                     	mov	dword ptr [ebp - 0x1c], eax
   10ddd: 89 f2                        	mov	edx, esi
   10ddf: 83 e2 1f                     	and	edx, 0x1f
   10de2: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10de5: 89 f0                        	mov	eax, esi
   10de7: c1 e8 05                     	shr	eax, 0x5
   10dea: 8b 14 87                     	mov	edx, dword ptr [edi + 4*eax]
   10ded: 89 f1                        	mov	ecx, esi
   10def: d3 ea                        	shr	edx, cl
   10df1: 8b 4d ec                     	mov	ecx, dword ptr [ebp - 0x14]
   10df4: 01 d9                        	add	ecx, ebx
   10df6: 83 f9 20                     	cmp	ecx, 0x20
   10df9: 76 0d                        	jbe	0x10e08 <gz_unpack+0x348>
   10dfb: 8b 44 87 04                  	mov	eax, dword ptr [edi + 4*eax + 0x4]
   10dff: 8a 4d ec                     	mov	cl, byte ptr [ebp - 0x14]
   10e02: f7 d9                        	neg	ecx
   10e04: d3 e0                        	shl	eax, cl
   10e06: 09 c2                        	or	edx, eax
   10e08: b8 01 00 00 00               	mov	eax, 0x1
   10e0d: 88 d9                        	mov	cl, bl
   10e0f: d3 e0                        	shl	eax, cl
   10e11: 48                           	dec	eax
   10e12: 21 d0                        	and	eax, edx
   10e14: 8b 4d e4                     	mov	ecx, dword ptr [ebp - 0x1c]
   10e17: 8d 44 01 01                  	lea	eax, [ecx + eax + 0x1]
   10e1b: 89 45 ec                     	mov	dword ptr [ebp - 0x14], eax
   10e1e: 01 de                        	add	esi, ebx
   10e20: e9 6f fe ff ff               	jmp	0x10c94 <gz_unpack+0x1d4>
   10e25: 8d 42 02                     	lea	eax, [edx + 0x2]
   10e28: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10e2b: e9 da fd ff ff               	jmp	0x10c0a <gz_unpack+0x14a>
   10e30: 8d 8a 80 fe ff ff            	lea	ecx, [edx - 0x180]
   10e36: 83 f9 0f                     	cmp	ecx, 0xf
   10e39: 77 35                        	ja	0x10e70 <gz_unpack+0x3b0>
   10e3b: c1 e8 08                     	shr	eax, 0x8
   10e3e: 83 c0 58                     	add	eax, 0x58
   10e41: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10e46: 0f 87 44 ff ff ff            	ja	0x10d90 <gz_unpack+0x2d0>
   10e4c: 83 c6 08                     	add	esi, 0x8
   10e4f: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10e54: 0f 85 46 fd ff ff            	jne	0x10ba0 <gz_unpack+0xe0>
   10e5a: c7 45 e8 02 01 00 00         	mov	dword ptr [ebp - 0x18], 0x102
   10e61: e9 a4 fd ff ff               	jmp	0x10c0a <gz_unpack+0x14a>
   10e66: 90                           	nop
   10e67: 90                           	nop
   10e68: 90                           	nop
   10e69: 90                           	nop
   10e6a: 90                           	nop
   10e6b: 90                           	nop
   10e6c: 90                           	nop
   10e6d: 90                           	nop
   10e6e: 90                           	nop
   10e6f: 90                           	nop
   10e70: 8d 82 00 ff ff ff            	lea	eax, [edx - 0x100]
   10e76: 83 c6 09                     	add	esi, 0x9
   10e79: e9 ba fe ff ff               	jmp	0x10d38 <gz_unpack+0x278>
   10e7e: cc                           	int3
   10e7f: cc                           	int3

00010e80 <gz_decode>:
   10e80: 55                           	push	ebp
   10e81: 89 e5                        	mov	ebp, esp
   10e83: 83 ec 28                     	sub	esp, 0x28
   10e86: 89 5d f4                     	mov	dword ptr [ebp - 0xc], ebx
   10e89: 8b 5d 08                     	mov	ebx, dword ptr [ebp + 0x8]
   10e8c: 8b 4d 0c                     	mov	ecx, dword ptr [ebp + 0xc]
   10e8f: 8d 41 ec                     	lea	eax, [ecx - 0x14]
   10e92: 3d ec 1f 00 00               	cmp	eax, 0x1fec
   10e97: 0f 87 01 02 00 00            	ja	0x1109e <gz_decode+0x21e>
   10e9d: 8b 43 08                     	mov	eax, dword ptr [ebx + 0x8]
   10ea0: 25 00 00 07 00               	and	eax, 0x70000
   10ea5: 3d 00 00 03 00               	cmp	eax, 0x30000
   10eaa: 0f 85 ee 01 00 00            	jne	0x1109e <gz_decode+0x21e>
   10eb0: 81 3b 1f 8b 08 00            	cmp	dword ptr [ebx], 0x88b1f
   10eb6: 0f 85 e2 01 00 00            	jne	0x1109e <gz_decode+0x21e>
   10ebc: 89 75 f8                     	mov	dword ptr [ebp - 0x8], esi
   10ebf: 89 7d fc                     	mov	dword ptr [ebp - 0x4], edi
   10ec2: 8d 34 cd c0 ff ff ff         	lea	esi, [8*ecx - 0x40]
   10ec9: 89 f7                        	mov	edi, esi
   10ecb: c1 ef 05                     	shr	edi, 0x5
   10ece: 89 7d dc                     	mov	dword ptr [ebp - 0x24], edi
   10ed1: 89 f0                        	mov	eax, esi
   10ed3: 83 e0 1f                     	and	eax, 0x1f
   10ed6: 89 45 e8                     	mov	dword ptr [ebp - 0x18], eax
   10ed9: 8d 3c bd 04 00 00 00         	lea	edi, [4*edi + 0x4]
   10ee0: 89 7d f0                     	mov	dword ptr [ebp - 0x10], edi
   10ee3: 8d 14 3b                     	lea	edx, [ebx + edi]
   10ee6: 89 55 e4                     	mov	dword ptr [ebp - 0x1c], edx
   10ee9: 8b 12                        	mov	edx, dword ptr [edx]
   10eeb: 88 c1                        	mov	cl, al
   10eed: d3 ea                        	shr	edx, cl
   10eef: 89 55 ec                     	mov	dword ptr [ebp - 0x14], edx
   10ef2: 8d 50 10                     	lea	edx, [eax + 0x10]
   10ef5: 89 55 e0                     	mov	dword ptr [ebp - 0x20], edx
   10ef8: 8d 46 30                     	lea	eax, [esi + 0x30]
   10efb: 89 c1                        	mov	ecx, eax
   10efd: 83 e1 1f                     	and	ecx, 0x1f
   10f00: 89 4d d8                     	mov	dword ptr [ebp - 0x28], ecx
   10f03: c1 e8 05                     	shr	eax, 0x5
   10f06: 8b 3c 83                     	mov	edi, dword ptr [ebx + 4*eax]
   10f09: d3 ef                        	shr	edi, cl
   10f0b: 89 f9                        	mov	ecx, edi
   10f0d: 83 fa 20                     	cmp	edx, 0x20
   10f10: 0f 86 91 01 00 00            	jbe	0x110a7 <gz_decode+0x227>
   10f16: 8b 45 f0                     	mov	eax, dword ptr [ebp - 0x10]
   10f19: 8b 44 03 04                  	mov	eax, dword ptr [ebx + eax + 0x4]
   10f1d: c1 e0 08                     	shl	eax, 0x8
   10f20: 0b 45 ec                     	or	eax, dword ptr [ebp - 0x14]
   10f23: 89 c7                        	mov	edi, eax
   10f25: 81 e7 ff ff 00 00            	and	edi, 0xffff
   10f2b: 66 3d 00 10                  	cmp	ax, 0x1000
   10f2f: 0f 97 45 f0                  	seta	byte ptr [ebp - 0x10]
   10f33: 66 85 c9                     	test	cx, cx
   10f36: 0f 85 5c 01 00 00            	jne	0x11098 <gz_decode+0x218>
   10f3c: 80 7d f0 00                  	cmp	byte ptr [ebp - 0x10], 0x0
   10f40: 0f 85 52 01 00 00            	jne	0x11098 <gz_decode+0x218>
   10f46: 57                           	push	edi
   10f47: 8b 45 10                     	mov	eax, dword ptr [ebp + 0x10]
   10f4a: 50                           	push	eax
   10f4b: 56                           	push	esi
   10f4c: 53                           	push	ebx
   10f4d: e8 6e fb ff ff               	call	0x10ac0 <gz_unpack>
   10f52: 83 c4 10                     	add	esp, 0x10
   10f55: 85 c0                        	test	eax, eax
   10f57: 0f 84 7b 01 00 00            	je	0x110d8 <gz_decode+0x258>
   10f5d: 8b 45 dc                     	mov	eax, dword ptr [ebp - 0x24]
   10f60: 8b 04 83                     	mov	eax, dword ptr [ebx + 4*eax]
   10f63: 8a 4d e8                     	mov	cl, byte ptr [ebp - 0x18]
   10f66: d3 e8                        	shr	eax, cl
   10f68: 89 c2                        	mov	edx, eax
   10f6a: 8d 46 10                     	lea	eax, [esi + 0x10]
   10f6d: 89 c1                        	mov	ecx, eax
   10f6f: 83 e1 1f                     	and	ecx, 0x1f
   10f72: c1 e8 05                     	shr	eax, 0x5
   10f75: 8b 34 83                     	mov	esi, dword ptr [ebx + 4*eax]
   10f78: d3 ee                        	shr	esi, cl
   10f7a: 83 7d e0 20                  	cmp	dword ptr [ebp - 0x20], 0x20
   10f7e: 0f 86 5c 01 00 00            	jbe	0x110e0 <gz_decode+0x260>
   10f84: 8b 45 e4                     	mov	eax, dword ptr [ebp - 0x1c]
   10f87: 8b 00                        	mov	eax, dword ptr [eax]
   10f89: c1 e0 08                     	shl	eax, 0x8
   10f8c: 09 d0                        	or	eax, edx
   10f8e: 25 ff ff 00 00               	and	eax, 0xffff
   10f93: 89 c2                        	mov	edx, eax
   10f95: c1 e6 10                     	shl	esi, 0x10
   10f98: 89 d0                        	mov	eax, edx
   10f9a: 09 f0                        	or	eax, esi
   10f9c: 89 45 f0                     	mov	dword ptr [ebp - 0x10], eax
   10f9f: 31 c9                        	xor	ecx, ecx
   10fa1: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   10fa4: 90                           	nop
   10fa5: 90                           	nop
   10fa6: 90                           	nop
   10fa7: 90                           	nop
   10fa8: 90                           	nop
   10fa9: 90                           	nop
   10faa: 90                           	nop
   10fab: 90                           	nop
   10fac: 90                           	nop
   10fad: 90                           	nop
   10fae: 90                           	nop
   10faf: 90                           	nop
   10fb0: 89 c8                        	mov	eax, ecx
   10fb2: 83 e0 01                     	and	eax, 0x1
   10fb5: f7 d8                        	neg	eax
   10fb7: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10fbc: 89 cb                        	mov	ebx, ecx
   10fbe: d1 eb                        	shr	ebx
   10fc0: 31 d8                        	xor	eax, ebx
   10fc2: 89 c3                        	mov	ebx, eax
   10fc4: d1 eb                        	shr	ebx
   10fc6: 83 e0 01                     	and	eax, 0x1
   10fc9: f7 d8                        	neg	eax
   10fcb: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10fd0: 31 c3                        	xor	ebx, eax
   10fd2: 89 d8                        	mov	eax, ebx
   10fd4: d1 e8                        	shr	eax
   10fd6: 83 e3 01                     	and	ebx, 0x1
   10fd9: f7 db                        	neg	ebx
   10fdb: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10fe1: 31 d8                        	xor	eax, ebx
   10fe3: 89 c3                        	mov	ebx, eax
   10fe5: d1 eb                        	shr	ebx
   10fe7: 83 e0 01                     	and	eax, 0x1
   10fea: f7 d8                        	neg	eax
   10fec: 25 20 83 b8 ed               	and	eax, 0xedb88320
   10ff1: 31 c3                        	xor	ebx, eax
   10ff3: 89 d8                        	mov	eax, ebx
   10ff5: d1 e8                        	shr	eax
   10ff7: 83 e3 01                     	and	ebx, 0x1
   10ffa: f7 db                        	neg	ebx
   10ffc: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   11002: 31 d8                        	xor	eax, ebx
   11004: 89 c3                        	mov	ebx, eax
   11006: d1 eb                        	shr	ebx
   11008: 83 e0 01                     	and	eax, 0x1
   1100b: f7 d8                        	neg	eax
   1100d: 25 20 83 b8 ed               	and	eax, 0xedb88320
   11012: 31 c3                        	xor	ebx, eax
   11014: 89 d8                        	mov	eax, ebx
   11016: d1 e8                        	shr	eax
   11018: 83 e3 01                     	and	ebx, 0x1
   1101b: f7 db                        	neg	ebx
   1101d: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   11023: 31 d8                        	xor	eax, ebx
   11025: 89 c3                        	mov	ebx, eax
   11027: d1 eb                        	shr	ebx
   11029: 83 e0 01                     	and	eax, 0x1
   1102c: f7 d8                        	neg	eax
   1102e: 25 20 83 b8 ed               	and	eax, 0xedb88320
   11033: 31 c3                        	xor	ebx, eax
   11035: 89 1c 8a                     	mov	dword ptr [edx + 4*ecx], ebx
   11038: 41                           	inc	ecx
   11039: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   1103f: 0f 85 6b ff ff ff            	jne	0x10fb0 <gz_decode+0x130>
   11045: 89 55 14                     	mov	dword ptr [ebp + 0x14], edx
   11048: 85 ff                        	test	edi, edi
   1104a: 74 37                        	je	0x11083 <gz_decode+0x203>
   1104c: bb ff ff ff ff               	mov	ebx, 0xffffffff
   11051: 31 f6                        	xor	esi, esi
   11053: 89 f0                        	mov	eax, esi
   11055: c1 e8 02                     	shr	eax, 0x2
   11058: 8d 0c f5 00 00 00 00         	lea	ecx, [8*esi]
   1105f: 83 e1 18                     	and	ecx, 0x18
   11062: 8b 55 10                     	mov	edx, dword ptr [ebp + 0x10]
   11065: 8b 04 82                     	mov	eax, dword ptr [edx + 4*eax]
   11068: d3 e8                        	shr	eax, cl
   1106a: 31 d8                        	xor	eax, ebx
   1106c: 25 ff 00 00 00               	and	eax, 0xff
   11071: c1 eb 08                     	shr	ebx, 0x8
   11074: 8b 55 14                     	mov	edx, dword ptr [ebp + 0x14]
   11077: 33 1c 82                     	xor	ebx, dword ptr [edx + 4*eax]
   1107a: 46                           	inc	esi
   1107b: 39 fe                        	cmp	esi, edi
   1107d: 75 d4                        	jne	0x11053 <gz_decode+0x1d3>
   1107f: 89 df                        	mov	edi, ebx
   11081: f7 d7                        	not	edi
   11083: 31 c0                        	xor	eax, eax
   11085: 39 7d f0                     	cmp	dword ptr [ebp - 0x10], edi
   11088: 0f 94 c0                     	sete	al
   1108b: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1108e: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   11091: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   11094: 89 ec                        	mov	esp, ebp
   11096: 5d                           	pop	ebp
   11097: c3                           	ret
   11098: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   1109b: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   1109e: 31 c0                        	xor	eax, eax
   110a0: 8b 5d f4                     	mov	ebx, dword ptr [ebp - 0xc]
   110a3: 89 ec                        	mov	esp, ebp
   110a5: 5d                           	pop	ebp
   110a6: c3                           	ret
   110a7: 8b 55 ec                     	mov	edx, dword ptr [ebp - 0x14]
   110aa: 89 d7                        	mov	edi, edx
   110ac: 81 e7 ff ff 00 00            	and	edi, 0xffff
   110b2: 66 81 fa 00 10               	cmp	dx, 0x1000
   110b7: 0f 97 45 f0                  	seta	byte ptr [ebp - 0x10]
   110bb: 8b 55 d8                     	mov	edx, dword ptr [ebp - 0x28]
   110be: 83 c2 10                     	add	edx, 0x10
   110c1: 83 fa 20                     	cmp	edx, 0x20
   110c4: 0f 86 69 fe ff ff            	jbe	0x10f33 <gz_decode+0xb3>
   110ca: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   110ce: c1 e0 08                     	shl	eax, 0x8
   110d1: 09 c1                        	or	ecx, eax
   110d3: e9 5b fe ff ff               	jmp	0x10f33 <gz_decode+0xb3>
   110d8: 8b 75 f8                     	mov	esi, dword ptr [ebp - 0x8]
   110db: 8b 7d fc                     	mov	edi, dword ptr [ebp - 0x4]
   110de: eb c0                        	jmp	0x110a0 <gz_decode+0x220>
   110e0: 81 e2 ff ff 00 00            	and	edx, 0xffff
   110e6: 83 c1 10                     	add	ecx, 0x10
   110e9: 83 f9 20                     	cmp	ecx, 0x20
   110ec: 0f 86 a3 fe ff ff            	jbe	0x10f95 <gz_decode+0x115>
   110f2: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   110f6: c1 e0 08                     	shl	eax, 0x8
   110f9: 09 c6                        	or	esi, eax
   110fb: e9 95 fe ff ff               	jmp	0x10f95 <gz_decode+0x115>
