
build/ia/pentium-base:	file format elf32-i386

Disassembly of section .text:

00010000 <gz_symbol>:
   10000: 53                           	push	ebx
   10001: 57                           	push	edi
   10002: 56                           	push	esi
   10003: 8b 4c 24 18                  	mov	ecx, dword ptr [esp + 0x18]
   10007: 8b 44 24 14                  	mov	eax, dword ptr [esp + 0x14]
   1000b: 8b 54 24 10                  	mov	edx, dword ptr [esp + 0x10]
   1000f: 81 f9 90 00 00 00            	cmp	ecx, 0x90
   10015: 73 6b                        	jae	0x10082 <gz_symbol+0x82>
   10017: 83 c1 30                     	add	ecx, 0x30
   1001a: 89 ce                        	mov	esi, ecx
   1001c: 81 e6 55 55 00 00            	and	esi, 0x5555
   10022: d1 e9                        	shr	ecx
   10024: 81 e1 55 55 00 00            	and	ecx, 0x5555
   1002a: 8d 0c 71                     	lea	ecx, [ecx + 2*esi]
   1002d: 89 ce                        	mov	esi, ecx
   1002f: 81 e6 33 33 00 00            	and	esi, 0x3333
   10035: c1 e9 02                     	shr	ecx, 0x2
   10038: 81 e1 33 33 00 00            	and	ecx, 0x3333
   1003e: 8d 34 b1                     	lea	esi, [ecx + 4*esi]
   10041: 89 f1                        	mov	ecx, esi
   10043: c1 e9 04                     	shr	ecx, 0x4
   10046: c1 e6 04                     	shl	esi, 0x4
   10049: 83 e1 0f                     	and	ecx, 0xf
   1004c: 09 f1                        	or	ecx, esi
   1004e: 0f b6 f1                     	movzx	esi, cl
   10051: 89 c7                        	mov	edi, eax
   10053: c1 ef 05                     	shr	edi, 0x5
   10056: 89 c1                        	mov	ecx, eax
   10058: 83 e1 1f                     	and	ecx, 0x1f
   1005b: 75 07                        	jne	0x10064 <gz_symbol+0x64>
   1005d: c7 04 ba 00 00 00 00         	mov	dword ptr [edx + 4*edi], 0x0
   10064: 89 f3                        	mov	ebx, esi
   10066: d3 e3                        	shl	ebx, cl
   10068: 09 1c ba                     	or	dword ptr [edx + 4*edi], ebx
   1006b: 8d 59 08                     	lea	ebx, [ecx + 0x8]
   1006e: 83 fb 21                     	cmp	ebx, 0x21
   10071: 72 08                        	jb	0x1007b <gz_symbol+0x7b>
   10073: f6 d9                        	neg	cl
   10075: d3 ee                        	shr	esi, cl
   10077: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   1007b: 83 c0 08                     	add	eax, 0x8
   1007e: 5e                           	pop	esi
   1007f: 5f                           	pop	edi
   10080: 5b                           	pop	ebx
   10081: c3                           	ret
   10082: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   10088: 73 7a                        	jae	0x10104 <gz_symbol+0x104>
   1008a: 81 c1 00 01 00 00            	add	ecx, 0x100
   10090: 89 ce                        	mov	esi, ecx
   10092: 81 e6 55 55 00 00            	and	esi, 0x5555
   10098: d1 e9                        	shr	ecx
   1009a: 81 e1 55 55 00 00            	and	ecx, 0x5555
   100a0: 8d 0c 71                     	lea	ecx, [ecx + 2*esi]
   100a3: 89 ce                        	mov	esi, ecx
   100a5: 81 e6 33 33 00 00            	and	esi, 0x3333
   100ab: c1 e9 02                     	shr	ecx, 0x2
   100ae: 81 e1 33 33 00 00            	and	ecx, 0x3333
   100b4: 8d 0c b1                     	lea	ecx, [ecx + 4*esi]
   100b7: 89 ce                        	mov	esi, ecx
   100b9: 81 e6 0f 0f 00 00            	and	esi, 0xf0f
   100bf: c1 e6 04                     	shl	esi, 0x4
   100c2: c1 e9 04                     	shr	ecx, 0x4
   100c5: 83 e1 0f                     	and	ecx, 0xf
   100c8: 09 f1                        	or	ecx, esi
   100ca: 0f b6 c9                     	movzx	ecx, cl
   100cd: c1 ee 0f                     	shr	esi, 0xf
   100d0: 8d 34 4e                     	lea	esi, [esi + 2*ecx]
   100d3: 89 c7                        	mov	edi, eax
   100d5: c1 ef 05                     	shr	edi, 0x5
   100d8: 89 c1                        	mov	ecx, eax
   100da: 83 e1 1f                     	and	ecx, 0x1f
   100dd: 75 07                        	jne	0x100e6 <gz_symbol+0xe6>
   100df: c7 04 ba 00 00 00 00         	mov	dword ptr [edx + 4*edi], 0x0
   100e6: 89 f3                        	mov	ebx, esi
   100e8: d3 e3                        	shl	ebx, cl
   100ea: 09 1c ba                     	or	dword ptr [edx + 4*edi], ebx
   100ed: 8d 59 09                     	lea	ebx, [ecx + 0x9]
   100f0: 83 fb 21                     	cmp	ebx, 0x21
   100f3: 72 08                        	jb	0x100fd <gz_symbol+0xfd>
   100f5: f6 d9                        	neg	cl
   100f7: d3 ee                        	shr	esi, cl
   100f9: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   100fd: 83 c0 09                     	add	eax, 0x9
   10100: 5e                           	pop	esi
   10101: 5f                           	pop	edi
   10102: 5b                           	pop	ebx
   10103: c3                           	ret
   10104: 81 f9 18 01 00 00            	cmp	ecx, 0x118
   1010a: 73 70                        	jae	0x1017c <gz_symbol+0x17c>
   1010c: 81 c1 00 ff ff ff            	add	ecx, 0xffffff00
   10112: 89 ce                        	mov	esi, ecx
   10114: 81 e6 55 55 00 00            	and	esi, 0x5555
   1011a: d1 e9                        	shr	ecx
   1011c: 81 e1 55 55 00 00            	and	ecx, 0x5555
   10122: 8d 0c 71                     	lea	ecx, [ecx + 2*esi]
   10125: 89 ce                        	mov	esi, ecx
   10127: 81 e6 33 33 00 00            	and	esi, 0x3333
   1012d: c1 e9 02                     	shr	ecx, 0x2
   10130: 81 e1 33 33 00 00            	and	ecx, 0x3333
   10136: 8d 34 b1                     	lea	esi, [ecx + 4*esi]
   10139: 89 f1                        	mov	ecx, esi
   1013b: 83 e1 0f                     	and	ecx, 0xf
   1013e: c1 ee 04                     	shr	esi, 0x4
   10141: c1 e1 04                     	shl	ecx, 0x4
   10144: 83 e6 0e                     	and	esi, 0xe
   10147: 09 ce                        	or	esi, ecx
   10149: d1 ee                        	shr	esi
   1014b: 89 c7                        	mov	edi, eax
   1014d: c1 ef 05                     	shr	edi, 0x5
   10150: 89 c1                        	mov	ecx, eax
   10152: 83 e1 1f                     	and	ecx, 0x1f
   10155: 75 07                        	jne	0x1015e <gz_symbol+0x15e>
   10157: c7 04 ba 00 00 00 00         	mov	dword ptr [edx + 4*edi], 0x0
   1015e: 89 f3                        	mov	ebx, esi
   10160: d3 e3                        	shl	ebx, cl
   10162: 09 1c ba                     	or	dword ptr [edx + 4*edi], ebx
   10165: 8d 59 07                     	lea	ebx, [ecx + 0x7]
   10168: 83 fb 21                     	cmp	ebx, 0x21
   1016b: 72 08                        	jb	0x10175 <gz_symbol+0x175>
   1016d: f6 d9                        	neg	cl
   1016f: d3 ee                        	shr	esi, cl
   10171: 89 74 ba 04                  	mov	dword ptr [edx + 4*edi + 0x4], esi
   10175: 83 c0 07                     	add	eax, 0x7
   10178: 5e                           	pop	esi
   10179: 5f                           	pop	edi
   1017a: 5b                           	pop	ebx
   1017b: c3                           	ret
   1017c: 83 c1 a8                     	add	ecx, -0x58
   1017f: e9 96 fe ff ff               	jmp	0x1001a <gz_symbol+0x1a>
   10184: cc                           	int3
   10185: cc                           	int3
   10186: cc                           	int3
   10187: cc                           	int3
   10188: cc                           	int3
   10189: cc                           	int3
   1018a: cc                           	int3
   1018b: cc                           	int3
   1018c: cc                           	int3
   1018d: cc                           	int3
   1018e: cc                           	int3
   1018f: cc                           	int3

00010190 <gz_encode>:
   10190: 55                           	push	ebp
   10191: 53                           	push	ebx
   10192: 57                           	push	edi
   10193: 56                           	push	esi
   10194: 83 ec 14                     	sub	esp, 0x14
   10197: 81 7c 24 2c 00 10 00 00      	cmp	dword ptr [esp + 0x2c], 0x1000
   1019f: 76 07                        	jbe	0x101a8 <gz_encode+0x18>
   101a1: 31 c0                        	xor	eax, eax
   101a3: e9 e6 06 00 00               	jmp	0x1088e <gz_encode+0x6fe>
   101a8: 8b 6c 24 34                  	mov	ebp, dword ptr [esp + 0x34]
   101ac: 8b 5c 24 30                  	mov	ebx, dword ptr [esp + 0x30]
   101b0: 8d 43 08                     	lea	eax, [ebx + 0x8]
   101b3: c7 43 04 00 00 00 00         	mov	dword ptr [ebx + 0x4], 0x0
   101ba: c7 03 1f 8b 08 00            	mov	dword ptr [ebx], 0x88b1f
   101c0: c7 00 00 ff 00 00            	mov	dword ptr [eax], 0xff00
   101c6: 31 c9                        	xor	ecx, ecx
   101c8: 31 d2                        	xor	edx, edx
   101ca: 90                           	nop
   101cb: 90                           	nop
   101cc: 90                           	nop
   101cd: 90                           	nop
   101ce: 90                           	nop
   101cf: 90                           	nop
   101d0: c7 44 8d 04 00 00 00 00      	mov	dword ptr [ebp + 4*ecx + 0x4], 0x0
   101d8: c7 44 8d 00 00 00 00 00      	mov	dword ptr [ebp + 4*ecx], 0x0
   101e0: c7 44 8d 0c 00 00 00 00      	mov	dword ptr [ebp + 4*ecx + 0xc], 0x0
   101e8: c7 44 8d 08 00 00 00 00      	mov	dword ptr [ebp + 4*ecx + 0x8], 0x0
   101f0: 83 c1 04                     	add	ecx, 0x4
   101f3: 83 d2 00                     	adc	edx, 0x0
   101f6: 81 f9 fd 03 00 00            	cmp	ecx, 0x3fd
   101fc: 89 d6                        	mov	esi, edx
   101fe: 83 de 00                     	sbb	esi, 0x0
   10201: 7c cd                        	jl	0x101d0 <gz_encode+0x40>
   10203: 31 f6                        	xor	esi, esi
   10205: bf ff 03 00 00               	mov	edi, 0x3ff
   1020a: 39 cf                        	cmp	edi, ecx
   1020c: 19 d6                        	sbb	esi, edx
   1020e: 7c 1b                        	jl	0x1022b <gz_encode+0x9b>
   10210: c7 44 8d 00 00 00 00 00      	mov	dword ptr [ebp + 4*ecx], 0x0
   10218: 83 c1 01                     	add	ecx, 0x1
   1021b: 83 d2 00                     	adc	edx, 0x0
   1021e: 81 f9 00 04 00 00            	cmp	ecx, 0x400
   10224: 89 d6                        	mov	esi, edx
   10226: 83 de 00                     	sbb	esi, 0x0
   10229: 7c e5                        	jl	0x10210 <gz_encode+0x80>
   1022b: 80 48 02 03                  	or	byte ptr [eax + 0x2], 0x3
   1022f: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   10233: b9 53 00 00 00               	mov	ecx, 0x53
   10238: 85 c0                        	test	eax, eax
   1023a: 0f 84 fd 03 00 00            	je	0x1063d <gz_encode+0x4ad>
   10240: 31 ed                        	xor	ebp, ebp
   10242: eb 42                        	jmp	0x10286 <gz_encode+0xf6>
   10244: 90                           	nop
   10245: 90                           	nop
   10246: 90                           	nop
   10247: 90                           	nop
   10248: 90                           	nop
   10249: 90                           	nop
   1024a: 90                           	nop
   1024b: 90                           	nop
   1024c: 90                           	nop
   1024d: 90                           	nop
   1024e: 90                           	nop
   1024f: 90                           	nop
   10250: 89 e8                        	mov	eax, ebp
   10252: 83 e0 fc                     	and	eax, -0x4
   10255: 8b 4c 24 28                  	mov	ecx, dword ptr [esp + 0x28]
   10259: 8b 04 01                     	mov	eax, dword ptr [ecx + eax]
   1025c: 89 e9                        	mov	ecx, ebp
   1025e: 83 e1 03                     	and	ecx, 0x3
   10261: c1 e1 03                     	shl	ecx, 0x3
   10264: d3 e8                        	shr	eax, cl
   10266: 0f b6 c0                     	movzx	eax, al
   10269: 50                           	push	eax
   1026a: ff 74 24 08                  	push	dword ptr [esp + 0x8]
   1026e: 53                           	push	ebx
   1026f: e8 8c fd ff ff               	call	0x10000 <gz_symbol>
   10274: 83 c4 0c                     	add	esp, 0xc
   10277: 89 c1                        	mov	ecx, eax
   10279: 45                           	inc	ebp
   1027a: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   1027e: 39 c5                        	cmp	ebp, eax
   10280: 0f 83 b7 03 00 00            	jae	0x1063d <gz_encode+0x4ad>
   10286: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   1028a: 8d 55 02                     	lea	edx, [ebp + 0x2]
   1028d: 39 c2                        	cmp	edx, eax
   1028f: 73 bf                        	jae	0x10250 <gz_encode+0xc0>
   10291: 89 e8                        	mov	eax, ebp
   10293: 83 e0 fc                     	and	eax, -0x4
   10296: 8b 7c 24 28                  	mov	edi, dword ptr [esp + 0x28]
   1029a: 8b 04 07                     	mov	eax, dword ptr [edi + eax]
   1029d: 89 e9                        	mov	ecx, ebp
   1029f: 83 e1 03                     	and	ecx, 0x3
   102a2: c1 e1 03                     	shl	ecx, 0x3
   102a5: d3 e8                        	shr	eax, cl
   102a7: 89 04 24                     	mov	dword ptr [esp], eax
   102aa: 8d 75 01                     	lea	esi, [ebp + 0x1]
   102ad: 89 f0                        	mov	eax, esi
   102af: 83 e0 fc                     	and	eax, -0x4
   102b2: 8b 1c 07                     	mov	ebx, dword ptr [edi + eax]
   102b5: 89 f1                        	mov	ecx, esi
   102b7: 83 e1 03                     	and	ecx, 0x3
   102ba: c1 e1 03                     	shl	ecx, 0x3
   102bd: d3 eb                        	shr	ebx, cl
   102bf: 89 d0                        	mov	eax, edx
   102c1: 83 e0 fc                     	and	eax, -0x4
   102c4: 8b 04 07                     	mov	eax, dword ptr [edi + eax]
   102c7: 83 e2 03                     	and	edx, 0x3
   102ca: c1 e2 03                     	shl	edx, 0x3
   102cd: 89 d1                        	mov	ecx, edx
   102cf: d3 e8                        	shr	eax, cl
   102d1: 0f b6 0c 24                  	movzx	ecx, byte ptr [esp]
   102d5: 69 c9 fb 00 00 00            	imul	ecx, ecx, 0xfb
   102db: 0f b6 c0                     	movzx	eax, al
   102de: 01 c8                        	add	eax, ecx
   102e0: 0f b6 cb                     	movzx	ecx, bl
   102e3: c1 e3 05                     	shl	ebx, 0x5
   102e6: 29 cb                        	sub	ebx, ecx
   102e8: 01 c3                        	add	ebx, eax
   102ea: 81 e3 ff 03 00 00            	and	ebx, 0x3ff
   102f0: 8b 44 24 34                  	mov	eax, dword ptr [esp + 0x34]
   102f4: 8b 0c 98                     	mov	ecx, dword ptr [eax + 4*ebx]
   102f7: 89 34 24                     	mov	dword ptr [esp], esi
   102fa: 89 34 98                     	mov	dword ptr [eax + 4*ebx], esi
   102fd: 8b 5c 24 30                  	mov	ebx, dword ptr [esp + 0x30]
   10301: 85 c9                        	test	ecx, ecx
   10303: 0f 84 47 ff ff ff            	je	0x10250 <gz_encode+0xc0>
   10309: 89 ea                        	mov	edx, ebp
   1030b: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   1030f: 8d 69 ff                     	lea	ebp, [ecx - 0x1]
   10312: 31 c0                        	xor	eax, eax
   10314: 90                           	nop
   10315: 90                           	nop
   10316: 90                           	nop
   10317: 90                           	nop
   10318: 90                           	nop
   10319: 90                           	nop
   1031a: 90                           	nop
   1031b: 90                           	nop
   1031c: 90                           	nop
   1031d: 90                           	nop
   1031e: 90                           	nop
   1031f: 90                           	nop
   10320: 89 c7                        	mov	edi, eax
   10322: 8d 0c 02                     	lea	ecx, [edx + eax]
   10325: 89 c8                        	mov	eax, ecx
   10327: 83 e0 fc                     	and	eax, -0x4
   1032a: 8b 74 24 28                  	mov	esi, dword ptr [esp + 0x28]
   1032e: 8b 04 06                     	mov	eax, dword ptr [esi + eax]
   10331: 83 e1 03                     	and	ecx, 0x3
   10334: c1 e1 03                     	shl	ecx, 0x3
   10337: d3 e8                        	shr	eax, cl
   10339: 0f b6 c0                     	movzx	eax, al
   1033c: 8d 4c 3d 00                  	lea	ecx, [ebp + edi]
   10340: 89 cb                        	mov	ebx, ecx
   10342: 83 e3 fc                     	and	ebx, -0x4
   10345: 8b 1c 1e                     	mov	ebx, dword ptr [esi + ebx]
   10348: 83 e1 03                     	and	ecx, 0x3
   1034b: c1 e1 03                     	shl	ecx, 0x3
   1034e: d3 eb                        	shr	ebx, cl
   10350: 0f b6 cb                     	movzx	ecx, bl
   10353: 39 c8                        	cmp	eax, ecx
   10355: 75 16                        	jne	0x1036d <gz_encode+0x1dd>
   10357: 8d 47 01                     	lea	eax, [edi + 0x1]
   1035a: 3d 01 01 00 00               	cmp	eax, 0x101
   1035f: 77 0b                        	ja	0x1036c <gz_encode+0x1dc>
   10361: 8b 0c 24                     	mov	ecx, dword ptr [esp]
   10364: 01 f9                        	add	ecx, edi
   10366: 3b 4c 24 2c                  	cmp	ecx, dword ptr [esp + 0x2c]
   1036a: 72 b4                        	jb	0x10320 <gz_encode+0x190>
   1036c: 47                           	inc	edi
   1036d: 83 ff 02                     	cmp	edi, 0x2
   10370: 8b 5c 24 30                  	mov	ebx, dword ptr [esp + 0x30]
   10374: 8b 74 24 08                  	mov	esi, dword ptr [esp + 0x8]
   10378: 89 d5                        	mov	ebp, edx
   1037a: 0f 86 d0 fe ff ff            	jbe	0x10250 <gz_encode+0xc0>
   10380: 81 ff 02 01 00 00            	cmp	edi, 0x102
   10386: 75 42                        	jne	0x103ca <gz_encode+0x23a>
   10388: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   1038c: 89 c8                        	mov	eax, ecx
   1038e: c1 e8 05                     	shr	eax, 0x5
   10391: 83 e1 1f                     	and	ecx, 0x1f
   10394: 89 d5                        	mov	ebp, edx
   10396: 75 07                        	jne	0x1039f <gz_encode+0x20f>
   10398: c7 04 83 00 00 00 00         	mov	dword ptr [ebx + 4*eax], 0x0
   1039f: ba a3 00 00 00               	mov	edx, 0xa3
   103a4: d3 e2                        	shl	edx, cl
   103a6: 09 14 83                     	or	dword ptr [ebx + 4*eax], edx
   103a9: 8d 51 08                     	lea	edx, [ecx + 0x8]
   103ac: 83 fa 21                     	cmp	edx, 0x21
   103af: 72 0d                        	jb	0x103be <gz_encode+0x22e>
   103b1: f6 d9                        	neg	cl
   103b3: ba a3 00 00 00               	mov	edx, 0xa3
   103b8: d3 ea                        	shr	edx, cl
   103ba: 89 54 83 04                  	mov	dword ptr [ebx + 4*eax + 0x4], edx
   103be: 8b 44 24 04                  	mov	eax, dword ptr [esp + 0x4]
   103c2: 83 c0 08                     	add	eax, 0x8
   103c5: e9 d6 00 00 00               	jmp	0x104a0 <gz_encode+0x310>
   103ca: 8d 4f fd                     	lea	ecx, [edi - 0x3]
   103cd: 83 f9 08                     	cmp	ecx, 0x8
   103d0: 8b 44 24 04                  	mov	eax, dword ptr [esp + 0x4]
   103d4: 89 d5                        	mov	ebp, edx
   103d6: 73 16                        	jae	0x103ee <gz_encode+0x25e>
   103d8: 8d 8f fe 00 00 00            	lea	ecx, [edi + 0xfe]
   103de: 51                           	push	ecx
   103df: 50                           	push	eax
   103e0: 53                           	push	ebx
   103e1: e8 1a fc ff ff               	call	0x10000 <gz_symbol>
   103e6: 83 c4 0c                     	add	esp, 0xc
   103e9: e9 b2 00 00 00               	jmp	0x104a0 <gz_encode+0x310>
   103ee: 89 c2                        	mov	edx, eax
   103f0: 89 c8                        	mov	eax, ecx
   103f2: d1 e8                        	shr	eax
   103f4: 83 f8 08                     	cmp	eax, 0x8
   103f7: 89 ce                        	mov	esi, ecx
   103f9: bb 01 00 00 00               	mov	ebx, 0x1
   103fe: 72 0c                        	jb	0x1040c <gz_encode+0x27c>
   10400: 43                           	inc	ebx
   10401: 89 f0                        	mov	eax, esi
   10403: 89 d9                        	mov	ecx, ebx
   10405: d3 e8                        	shr	eax, cl
   10407: 83 f8 07                     	cmp	eax, 0x7
   1040a: 77 f4                        	ja	0x10400 <gz_encode+0x270>
   1040c: 89 f0                        	mov	eax, esi
   1040e: 89 d9                        	mov	ecx, ebx
   10410: d3 e8                        	shr	eax, cl
   10412: 8d 84 98 01 01 00 00         	lea	eax, [eax + 4*ebx + 0x101]
   10419: 50                           	push	eax
   1041a: 52                           	push	edx
   1041b: 8b 44 24 38                  	mov	eax, dword ptr [esp + 0x38]
   1041f: 50                           	push	eax
   10420: e8 db fb ff ff               	call	0x10000 <gz_symbol>
   10425: 83 c4 0c                     	add	esp, 0xc
   10428: ba 01 00 00 00               	mov	edx, 0x1
   1042d: 89 d9                        	mov	ecx, ebx
   1042f: d3 e2                        	shl	edx, cl
   10431: 4a                           	dec	edx
   10432: 21 f2                        	and	edx, esi
   10434: 89 c1                        	mov	ecx, eax
   10436: c1 e9 05                     	shr	ecx, 0x5
   10439: 89 0c 24                     	mov	dword ptr [esp], ecx
   1043c: 89 44 24 04                  	mov	dword ptr [esp + 0x4], eax
   10440: 89 c1                        	mov	ecx, eax
   10442: 83 e1 1f                     	and	ecx, 0x1f
   10445: 75 0e                        	jne	0x10455 <gz_encode+0x2c5>
   10447: 8b 34 24                     	mov	esi, dword ptr [esp]
   1044a: 8b 44 24 30                  	mov	eax, dword ptr [esp + 0x30]
   1044e: c7 04 b0 00 00 00 00         	mov	dword ptr [eax + 4*esi], 0x0
   10455: 89 d0                        	mov	eax, edx
   10457: d3 e0                        	shl	eax, cl
   10459: 89 44 24 10                  	mov	dword ptr [esp + 0x10], eax
   1045d: 8b 04 24                     	mov	eax, dword ptr [esp]
   10460: 8b 74 24 30                  	mov	esi, dword ptr [esp + 0x30]
   10464: 89 54 24 0c                  	mov	dword ptr [esp + 0xc], edx
   10468: 8b 54 24 10                  	mov	edx, dword ptr [esp + 0x10]
   1046c: 09 14 86                     	or	dword ptr [esi + 4*eax], edx
   1046f: 8d 34 19                     	lea	esi, [ecx + ebx]
   10472: 83 fe 21                     	cmp	esi, 0x21
   10475: 72 13                        	jb	0x1048a <gz_encode+0x2fa>
   10477: f6 d9                        	neg	cl
   10479: 8b 54 24 0c                  	mov	edx, dword ptr [esp + 0xc]
   1047d: d3 ea                        	shr	edx, cl
   1047f: 8b 04 24                     	mov	eax, dword ptr [esp]
   10482: 8b 4c 24 30                  	mov	ecx, dword ptr [esp + 0x30]
   10486: 89 54 81 04                  	mov	dword ptr [ecx + 4*eax + 0x4], edx
   1048a: 8b 44 24 04                  	mov	eax, dword ptr [esp + 0x4]
   1048e: 01 d8                        	add	eax, ebx
   10490: 8b 74 24 08                  	mov	esi, dword ptr [esp + 0x8]
   10494: 90                           	nop
   10495: 90                           	nop
   10496: 90                           	nop
   10497: 90                           	nop
   10498: 90                           	nop
   10499: 90                           	nop
   1049a: 90                           	nop
   1049b: 90                           	nop
   1049c: 90                           	nop
   1049d: 90                           	nop
   1049e: 90                           	nop
   1049f: 90                           	nop
   104a0: 89 eb                        	mov	ebx, ebp
   104a2: 29 f3                        	sub	ebx, esi
   104a4: 83 fb 04                     	cmp	ebx, 0x4
   104a7: 89 44 24 04                  	mov	dword ptr [esp + 0x4], eax
   104ab: 73 6b                        	jae	0x10518 <gz_encode+0x388>
   104ad: 89 c1                        	mov	ecx, eax
   104af: 89 c2                        	mov	edx, eax
   104b1: c1 ea 05                     	shr	edx, 0x5
   104b4: 83 e1 1f                     	and	ecx, 0x1f
   104b7: 8b 44 24 30                  	mov	eax, dword ptr [esp + 0x30]
   104bb: 75 07                        	jne	0x104c4 <gz_encode+0x334>
   104bd: c7 04 90 00 00 00 00         	mov	dword ptr [eax + 4*edx], 0x0
   104c4: 89 d8                        	mov	eax, ebx
   104c6: 25 55 55 00 00               	and	eax, 0x5555
   104cb: d1 eb                        	shr	ebx
   104cd: 81 e3 55 55 00 00            	and	ebx, 0x5555
   104d3: 8d 34 43                     	lea	esi, [ebx + 2*eax]
   104d6: 89 f0                        	mov	eax, esi
   104d8: c1 e8 02                     	shr	eax, 0x2
   104db: 89 c3                        	mov	ebx, eax
   104dd: 83 e3 03                     	and	ebx, 0x3
   104e0: 8d 34 b3                     	lea	esi, [ebx + 4*esi]
   104e3: 83 e6 0f                     	and	esi, 0xf
   104e6: c1 e6 04                     	shl	esi, 0x4
   104e9: 83 e0 08                     	and	eax, 0x8
   104ec: 09 f0                        	or	eax, esi
   104ee: c1 e8 03                     	shr	eax, 0x3
   104f1: 89 c6                        	mov	esi, eax
   104f3: d3 e6                        	shl	esi, cl
   104f5: 8b 5c 24 30                  	mov	ebx, dword ptr [esp + 0x30]
   104f9: 09 34 93                     	or	dword ptr [ebx + 4*edx], esi
   104fc: 8d 71 05                     	lea	esi, [ecx + 0x5]
   104ff: 83 fe 21                     	cmp	esi, 0x21
   10502: 72 08                        	jb	0x1050c <gz_encode+0x37c>
   10504: f6 d9                        	neg	cl
   10506: d3 e8                        	shr	eax, cl
   10508: 89 44 93 04                  	mov	dword ptr [ebx + 4*edx + 0x4], eax
   1050c: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10510: 83 c1 05                     	add	ecx, 0x5
   10513: e9 17 01 00 00               	jmp	0x1062f <gz_encode+0x49f>
   10518: 89 d8                        	mov	eax, ebx
   1051a: d1 e8                        	shr	eax
   1051c: ba 01 00 00 00               	mov	edx, 0x1
   10521: 83 f8 04                     	cmp	eax, 0x4
   10524: 72 16                        	jb	0x1053c <gz_encode+0x3ac>
   10526: 90                           	nop
   10527: 90                           	nop
   10528: 90                           	nop
   10529: 90                           	nop
   1052a: 90                           	nop
   1052b: 90                           	nop
   1052c: 90                           	nop
   1052d: 90                           	nop
   1052e: 90                           	nop
   1052f: 90                           	nop
   10530: 42                           	inc	edx
   10531: 89 d8                        	mov	eax, ebx
   10533: 89 d1                        	mov	ecx, edx
   10535: d3 e8                        	shr	eax, cl
   10537: 83 f8 03                     	cmp	eax, 0x3
   1053a: 77 f4                        	ja	0x10530 <gz_encode+0x3a0>
   1053c: 89 6c 24 0c                  	mov	dword ptr [esp + 0xc], ebp
   10540: 89 d8                        	mov	eax, ebx
   10542: 89 d1                        	mov	ecx, edx
   10544: d3 e8                        	shr	eax, cl
   10546: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   1054a: 89 ce                        	mov	esi, ecx
   1054c: c1 ee 05                     	shr	esi, 0x5
   1054f: 89 34 24                     	mov	dword ptr [esp], esi
   10552: 83 e1 1f                     	and	ecx, 0x1f
   10555: 89 4c 24 08                  	mov	dword ptr [esp + 0x8], ecx
   10559: 8b 4c 24 30                  	mov	ecx, dword ptr [esp + 0x30]
   1055d: 75 0a                        	jne	0x10569 <gz_encode+0x3d9>
   1055f: 8b 34 24                     	mov	esi, dword ptr [esp]
   10562: c7 04 b1 00 00 00 00         	mov	dword ptr [ecx + 4*esi], 0x0
   10569: 8d 04 50                     	lea	eax, [eax + 2*edx]
   1056c: 89 c6                        	mov	esi, eax
   1056e: 81 e6 55 55 00 00            	and	esi, 0x5555
   10574: d1 e8                        	shr	eax
   10576: 25 55 55 00 00               	and	eax, 0x5555
   1057b: 8d 0c 70                     	lea	ecx, [eax + 2*esi]
   1057e: 89 cd                        	mov	ebp, ecx
   10580: c1 ed 02                     	shr	ebp, 0x2
   10583: 89 e8                        	mov	eax, ebp
   10585: 83 e0 03                     	and	eax, 0x3
   10588: 8d 04 88                     	lea	eax, [eax + 4*ecx]
   1058b: 83 e0 0f                     	and	eax, 0xf
   1058e: c1 e0 04                     	shl	eax, 0x4
   10591: 83 e5 08                     	and	ebp, 0x8
   10594: 09 c5                        	or	ebp, eax
   10596: c1 ed 03                     	shr	ebp, 0x3
   10599: 89 e8                        	mov	eax, ebp
   1059b: 8b 4c 24 08                  	mov	ecx, dword ptr [esp + 0x8]
   1059f: d3 e0                        	shl	eax, cl
   105a1: 89 44 24 10                  	mov	dword ptr [esp + 0x10], eax
   105a5: 8b 0c 24                     	mov	ecx, dword ptr [esp]
   105a8: 8b 44 24 30                  	mov	eax, dword ptr [esp + 0x30]
   105ac: 8b 74 24 10                  	mov	esi, dword ptr [esp + 0x10]
   105b0: 09 34 88                     	or	dword ptr [eax + 4*ecx], esi
   105b3: 8b 4c 24 08                  	mov	ecx, dword ptr [esp + 0x8]
   105b7: 8d 41 05                     	lea	eax, [ecx + 0x5]
   105ba: 83 f8 21                     	cmp	eax, 0x21
   105bd: 72 0f                        	jb	0x105ce <gz_encode+0x43e>
   105bf: f6 d9                        	neg	cl
   105c1: d3 ed                        	shr	ebp, cl
   105c3: 8b 44 24 30                  	mov	eax, dword ptr [esp + 0x30]
   105c7: 8b 0c 24                     	mov	ecx, dword ptr [esp]
   105ca: 89 6c 88 04                  	mov	dword ptr [eax + 4*ecx + 0x4], ebp
   105ce: 8b 74 24 04                  	mov	esi, dword ptr [esp + 0x4]
   105d2: 83 c6 05                     	add	esi, 0x5
   105d5: b8 01 00 00 00               	mov	eax, 0x1
   105da: 89 d1                        	mov	ecx, edx
   105dc: d3 e0                        	shl	eax, cl
   105de: 48                           	dec	eax
   105df: 21 c3                        	and	ebx, eax
   105e1: 89 f0                        	mov	eax, esi
   105e3: c1 e8 05                     	shr	eax, 0x5
   105e6: 89 74 24 04                  	mov	dword ptr [esp + 0x4], esi
   105ea: 89 f1                        	mov	ecx, esi
   105ec: 83 e1 1f                     	and	ecx, 0x1f
   105ef: 75 0b                        	jne	0x105fc <gz_encode+0x46c>
   105f1: 8b 74 24 30                  	mov	esi, dword ptr [esp + 0x30]
   105f5: c7 04 86 00 00 00 00         	mov	dword ptr [esi + 4*eax], 0x0
   105fc: 89 de                        	mov	esi, ebx
   105fe: d3 e6                        	shl	esi, cl
   10600: 89 04 24                     	mov	dword ptr [esp], eax
   10603: 8b 2c 24                     	mov	ebp, dword ptr [esp]
   10606: 8b 44 24 30                  	mov	eax, dword ptr [esp + 0x30]
   1060a: 09 34 a8                     	or	dword ptr [eax + 4*ebp], esi
   1060d: 89 e8                        	mov	eax, ebp
   1060f: 8d 34 11                     	lea	esi, [ecx + edx]
   10612: 83 fe 21                     	cmp	esi, 0x21
   10615: 8b 74 24 30                  	mov	esi, dword ptr [esp + 0x30]
   10619: 8b 6c 24 0c                  	mov	ebp, dword ptr [esp + 0xc]
   1061d: 72 08                        	jb	0x10627 <gz_encode+0x497>
   1061f: f6 d9                        	neg	cl
   10621: d3 eb                        	shr	ebx, cl
   10623: 89 5c 86 04                  	mov	dword ptr [esi + 4*eax + 0x4], ebx
   10627: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   1062b: 01 d1                        	add	ecx, edx
   1062d: 89 f3                        	mov	ebx, esi
   1062f: 8b 44 24 2c                  	mov	eax, dword ptr [esp + 0x2c]
   10633: 01 fd                        	add	ebp, edi
   10635: 39 c5                        	cmp	ebp, eax
   10637: 0f 82 49 fc ff ff            	jb	0x10286 <gz_encode+0xf6>
   1063d: 89 c8                        	mov	eax, ecx
   1063f: c1 e8 05                     	shr	eax, 0x5
   10642: 89 ce                        	mov	esi, ecx
   10644: 83 e1 1f                     	and	ecx, 0x1f
   10647: 75 07                        	jne	0x10650 <gz_encode+0x4c0>
   10649: c7 04 83 00 00 00 00         	mov	dword ptr [ebx + 4*eax], 0x0
   10650: 83 c1 07                     	add	ecx, 0x7
   10653: 83 f9 21                     	cmp	ecx, 0x21
   10656: 8b 54 24 28                  	mov	edx, dword ptr [esp + 0x28]
   1065a: 72 08                        	jb	0x10664 <gz_encode+0x4d4>
   1065c: c7 44 83 04 00 00 00 00      	mov	dword ptr [ebx + 4*eax + 0x4], 0x0
   10664: 83 c6 0e                     	add	esi, 0xe
   10667: 89 74 24 04                  	mov	dword ptr [esp + 0x4], esi
   1066b: 83 e6 f8                     	and	esi, -0x8
   1066e: 89 34 24                     	mov	dword ptr [esp], esi
   10671: 31 c9                        	xor	ecx, ecx
   10673: 90                           	nop
   10674: 90                           	nop
   10675: 90                           	nop
   10676: 90                           	nop
   10677: 90                           	nop
   10678: 90                           	nop
   10679: 90                           	nop
   1067a: 90                           	nop
   1067b: 90                           	nop
   1067c: 90                           	nop
   1067d: 90                           	nop
   1067e: 90                           	nop
   1067f: 90                           	nop
   10680: 89 c8                        	mov	eax, ecx
   10682: d1 e8                        	shr	eax
   10684: 89 ce                        	mov	esi, ecx
   10686: c1 ee 04                     	shr	esi, 0x4
   10689: 89 cf                        	mov	edi, ecx
   1068b: 83 e7 01                     	and	edi, 0x1
   1068e: f7 df                        	neg	edi
   10690: 81 e7 64 10 b7 1d            	and	edi, 0x1db71064
   10696: 31 f7                        	xor	edi, esi
   10698: 0f ba e1 01                  	bt	ecx, 0x1
   1069c: bb 00 00 00 00               	mov	ebx, 0x0
   106a1: 19 db                        	sbb	ebx, ebx
   106a3: 81 e3 c8 20 6e 3b            	and	ebx, 0x3b6e20c8
   106a9: 31 fb                        	xor	ebx, edi
   106ab: 0f ba e0 01                  	bt	eax, 0x1
   106af: bd 00 00 00 00               	mov	ebp, 0x0
   106b4: 19 ed                        	sbb	ebp, ebp
   106b6: 81 e5 90 41 dc 76            	and	ebp, 0x76dc4190
   106bc: 0f ba e0 02                  	bt	eax, 0x2
   106c0: b8 00 00 00 00               	mov	eax, 0x0
   106c5: 19 c0                        	sbb	eax, eax
   106c7: 25 20 83 b8 ed               	and	eax, 0xedb88320
   106cc: 31 e8                        	xor	eax, ebp
   106ce: 31 d8                        	xor	eax, ebx
   106d0: 0f ba e1 04                  	bt	ecx, 0x4
   106d4: bd 00 00 00 00               	mov	ebp, 0x0
   106d9: 19 ed                        	sbb	ebp, ebp
   106db: c1 e8 04                     	shr	eax, 0x4
   106de: 81 e5 64 10 b7 1d            	and	ebp, 0x1db71064
   106e4: 0f ba e6 01                  	bt	esi, 0x1
   106e8: be 00 00 00 00               	mov	esi, 0x0
   106ed: 19 f6                        	sbb	esi, esi
   106ef: 81 e6 c8 20 6e 3b            	and	esi, 0x3b6e20c8
   106f5: 31 ee                        	xor	esi, ebp
   106f7: 8b 6c 24 34                  	mov	ebp, dword ptr [esp + 0x34]
   106fb: 31 c6                        	xor	esi, eax
   106fd: 0f ba e7 02                  	bt	edi, 0x2
   10701: b8 00 00 00 00               	mov	eax, 0x0
   10706: 19 c0                        	sbb	eax, eax
   10708: 25 90 41 dc 76               	and	eax, 0x76dc4190
   1070d: 31 f0                        	xor	eax, esi
   1070f: 0f ba e3 03                  	bt	ebx, 0x3
   10713: be 00 00 00 00               	mov	esi, 0x0
   10718: 19 f6                        	sbb	esi, esi
   1071a: 81 e6 20 83 b8 ed            	and	esi, 0xedb88320
   10720: 31 c6                        	xor	esi, eax
   10722: 89 74 8d 00                  	mov	dword ptr [ebp + 4*ecx], esi
   10726: 41                           	inc	ecx
   10727: 81 f9 00 01 00 00            	cmp	ecx, 0x100
   1072d: 0f 82 4d ff ff ff            	jb	0x10680 <gz_encode+0x4f0>
   10733: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   10737: 85 f6                        	test	esi, esi
   10739: 74 5f                        	je	0x1079a <gz_encode+0x60a>
   1073b: 83 fe 02                     	cmp	esi, 0x2
   1073e: 72 61                        	jb	0x107a1 <gz_encode+0x611>
   10740: 4e                           	dec	esi
   10741: 31 db                        	xor	ebx, ebx
   10743: bf ff ff ff ff               	mov	edi, 0xffffffff
   10748: 90                           	nop
   10749: 90                           	nop
   1074a: 90                           	nop
   1074b: 90                           	nop
   1074c: 90                           	nop
   1074d: 90                           	nop
   1074e: 90                           	nop
   1074f: 90                           	nop
   10750: 89 d8                        	mov	eax, ebx
   10752: 83 e0 fc                     	and	eax, -0x4
   10755: 8b 04 02                     	mov	eax, dword ptr [edx + eax]
   10758: 89 d9                        	mov	ecx, ebx
   1075a: 83 e1 03                     	and	ecx, 0x3
   1075d: c1 e1 03                     	shl	ecx, 0x3
   10760: d3 e8                        	shr	eax, cl
   10762: 31 f8                        	xor	eax, edi
   10764: 0f b6 c0                     	movzx	eax, al
   10767: c1 ef 08                     	shr	edi, 0x8
   1076a: 33 7c 85 00                  	xor	edi, dword ptr [ebp + 4*eax]
   1076e: 8d 4b 01                     	lea	ecx, [ebx + 0x1]
   10771: 89 c8                        	mov	eax, ecx
   10773: 83 e0 fc                     	and	eax, -0x4
   10776: 8b 04 02                     	mov	eax, dword ptr [edx + eax]
   10779: 83 e1 03                     	and	ecx, 0x3
   1077c: c1 e1 03                     	shl	ecx, 0x3
   1077f: d3 e8                        	shr	eax, cl
   10781: 31 f8                        	xor	eax, edi
   10783: 0f b6 c0                     	movzx	eax, al
   10786: c1 ef 08                     	shr	edi, 0x8
   10789: 33 7c 85 00                  	xor	edi, dword ptr [ebp + 4*eax]
   1078d: 83 c3 02                     	add	ebx, 0x2
   10790: 39 f3                        	cmp	ebx, esi
   10792: 72 bc                        	jb	0x10750 <gz_encode+0x5c0>
   10794: 8b 74 24 2c                  	mov	esi, dword ptr [esp + 0x2c]
   10798: eb 2d                        	jmp	0x107c7 <gz_encode+0x637>
   1079a: bf ff ff ff ff               	mov	edi, 0xffffffff
   1079f: eb 2a                        	jmp	0x107cb <gz_encode+0x63b>
   107a1: 31 db                        	xor	ebx, ebx
   107a3: bf ff ff ff ff               	mov	edi, 0xffffffff
   107a8: 89 d8                        	mov	eax, ebx
   107aa: 83 e0 fc                     	and	eax, -0x4
   107ad: 8b 04 02                     	mov	eax, dword ptr [edx + eax]
   107b0: 89 d9                        	mov	ecx, ebx
   107b2: 83 e1 03                     	and	ecx, 0x3
   107b5: c1 e1 03                     	shl	ecx, 0x3
   107b8: d3 e8                        	shr	eax, cl
   107ba: 31 f8                        	xor	eax, edi
   107bc: 0f b6 c0                     	movzx	eax, al
   107bf: c1 ef 08                     	shr	edi, 0x8
   107c2: 33 7c 85 00                  	xor	edi, dword ptr [ebp + 4*eax]
   107c6: 43                           	inc	ebx
   107c7: 39 f3                        	cmp	ebx, esi
   107c9: 72 dd                        	jb	0x107a8 <gz_encode+0x618>
   107cb: f7 d7                        	not	edi
   107cd: 0f b7 c7                     	movzx	eax, di
   107d0: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   107d4: 89 ce                        	mov	esi, ecx
   107d6: c1 ee 05                     	shr	esi, 0x5
   107d9: 83 e1 18                     	and	ecx, 0x18
   107dc: 8b 6c 24 30                  	mov	ebp, dword ptr [esp + 0x30]
   107e0: 75 08                        	jne	0x107ea <gz_encode+0x65a>
   107e2: c7 44 b5 00 00 00 00 00      	mov	dword ptr [ebp + 4*esi], 0x0
   107ea: 89 c3                        	mov	ebx, eax
   107ec: d3 e3                        	shl	ebx, cl
   107ee: 09 5c b5 00                  	or	dword ptr [ebp + 4*esi], ebx
   107f2: 8d 51 10                     	lea	edx, [ecx + 0x10]
   107f5: 83 fa 21                     	cmp	edx, 0x21
   107f8: 89 eb                        	mov	ebx, ebp
   107fa: 72 08                        	jb	0x10804 <gz_encode+0x674>
   107fc: f6 d9                        	neg	cl
   107fe: d3 e8                        	shr	eax, cl
   10800: 89 44 b3 04                  	mov	dword ptr [ebx + 4*esi + 0x4], eax
   10804: 8b 04 24                     	mov	eax, dword ptr [esp]
   10807: 8d 48 10                     	lea	ecx, [eax + 0x10]
   1080a: c1 ef 10                     	shr	edi, 0x10
   1080d: 89 ca                        	mov	edx, ecx
   1080f: c1 ea 05                     	shr	edx, 0x5
   10812: 83 e1 1f                     	and	ecx, 0x1f
   10815: 75 07                        	jne	0x1081e <gz_encode+0x68e>
   10817: c7 04 93 00 00 00 00         	mov	dword ptr [ebx + 4*edx], 0x0
   1081e: 89 fe                        	mov	esi, edi
   10820: d3 e6                        	shl	esi, cl
   10822: 09 34 93                     	or	dword ptr [ebx + 4*edx], esi
   10825: 8d 71 10                     	lea	esi, [ecx + 0x10]
   10828: 83 fe 21                     	cmp	esi, 0x21
   1082b: 72 08                        	jb	0x10835 <gz_encode+0x6a5>
   1082d: f6 d9                        	neg	cl
   1082f: d3 ef                        	shr	edi, cl
   10831: 89 7c 93 04                  	mov	dword ptr [ebx + 4*edx + 0x4], edi
   10835: 8d 48 20                     	lea	ecx, [eax + 0x20]
   10838: 89 ca                        	mov	edx, ecx
   1083a: c1 ea 05                     	shr	edx, 0x5
   1083d: 83 e1 1f                     	and	ecx, 0x1f
   10840: 8b 7c 24 2c                  	mov	edi, dword ptr [esp + 0x2c]
   10844: 75 07                        	jne	0x1084d <gz_encode+0x6bd>
   10846: c7 04 93 00 00 00 00         	mov	dword ptr [ebx + 4*edx], 0x0
   1084d: 89 fe                        	mov	esi, edi
   1084f: d3 e6                        	shl	esi, cl
   10851: 09 34 93                     	or	dword ptr [ebx + 4*edx], esi
   10854: 8d 71 10                     	lea	esi, [ecx + 0x10]
   10857: 83 fe 21                     	cmp	esi, 0x21
   1085a: 72 08                        	jb	0x10864 <gz_encode+0x6d4>
   1085c: f6 d9                        	neg	cl
   1085e: d3 ef                        	shr	edi, cl
   10860: 89 7c 93 04                  	mov	dword ptr [ebx + 4*edx + 0x4], edi
   10864: 8d 48 30                     	lea	ecx, [eax + 0x30]
   10867: 89 ca                        	mov	edx, ecx
   10869: c1 ea 05                     	shr	edx, 0x5
   1086c: 83 e1 1f                     	and	ecx, 0x1f
   1086f: 75 07                        	jne	0x10878 <gz_encode+0x6e8>
   10871: c7 04 93 00 00 00 00         	mov	dword ptr [ebx + 4*edx], 0x0
   10878: 83 c1 10                     	add	ecx, 0x10
   1087b: 83 f9 21                     	cmp	ecx, 0x21
   1087e: 72 08                        	jb	0x10888 <gz_encode+0x6f8>
   10880: c7 44 93 04 00 00 00 00      	mov	dword ptr [ebx + 4*edx + 0x4], 0x0
   10888: 83 c0 40                     	add	eax, 0x40
   1088b: c1 e8 03                     	shr	eax, 0x3
   1088e: 83 c4 14                     	add	esp, 0x14
   10891: 5e                           	pop	esi
   10892: 5f                           	pop	edi
   10893: 5b                           	pop	ebx
   10894: 5d                           	pop	ebp
   10895: c3                           	ret
   10896: cc                           	int3
   10897: cc                           	int3
   10898: cc                           	int3
   10899: cc                           	int3
   1089a: cc                           	int3
   1089b: cc                           	int3
   1089c: cc                           	int3
   1089d: cc                           	int3
   1089e: cc                           	int3
   1089f: cc                           	int3

000108a0 <gz_decode>:
   108a0: 55                           	push	ebp
   108a1: 53                           	push	ebx
   108a2: 57                           	push	edi
   108a3: 56                           	push	esi
   108a4: 83 ec 18                     	sub	esp, 0x18
   108a7: 8b 4c 24 30                  	mov	ecx, dword ptr [esp + 0x30]
   108ab: 8d 41 ec                     	lea	eax, [ecx - 0x14]
   108ae: 3d ec 1f 00 00               	cmp	eax, 0x1fec
   108b3: 77 7e                        	ja	0x10933 <gz_decode+0x93>
   108b5: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   108b9: 81 7d 00 1f 8b 08 00         	cmp	dword ptr [ebp], 0x88b1f
   108c0: 75 71                        	jne	0x10933 <gz_decode+0x93>
   108c2: 0f b7 45 0a                  	movzx	eax, word ptr [ebp + 0xa]
   108c6: 83 e0 07                     	and	eax, 0x7
   108c9: 83 f8 03                     	cmp	eax, 0x3
   108cc: 75 65                        	jne	0x10933 <gz_decode+0x93>
   108ce: 8d 1c cd c0 ff ff ff         	lea	ebx, [8*ecx - 0x40]
   108d5: 89 4c 24 14                  	mov	dword ptr [esp + 0x14], ecx
   108d9: 8d 0c cd e0 ff ff ff         	lea	ecx, [8*ecx - 0x20]
   108e0: 89 ca                        	mov	edx, ecx
   108e2: c1 ea 05                     	shr	edx, 0x5
   108e5: 83 e1 18                     	and	ecx, 0x18
   108e8: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   108ec: d3 e8                        	shr	eax, cl
   108ee: 8d 71 10                     	lea	esi, [ecx + 0x10]
   108f1: 83 fe 21                     	cmp	esi, 0x21
   108f4: 72 0a                        	jb	0x10900 <gz_decode+0x60>
   108f6: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   108fa: f6 d9                        	neg	cl
   108fc: d3 e2                        	shl	edx, cl
   108fe: 09 d0                        	or	eax, edx
   10900: 0f b7 f8                     	movzx	edi, ax
   10903: 8d 4b 30                     	lea	ecx, [ebx + 0x30]
   10906: 89 ca                        	mov	edx, ecx
   10908: c1 ea 05                     	shr	edx, 0x5
   1090b: 83 e1 1f                     	and	ecx, 0x1f
   1090e: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   10912: d3 e8                        	shr	eax, cl
   10914: 8d 71 10                     	lea	esi, [ecx + 0x10]
   10917: 83 fe 21                     	cmp	esi, 0x21
   1091a: 72 0a                        	jb	0x10926 <gz_decode+0x86>
   1091c: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10920: f6 d9                        	neg	cl
   10922: d3 e2                        	shl	edx, cl
   10924: 09 d0                        	or	eax, edx
   10926: 81 ff 00 10 00 00            	cmp	edi, 0x1000
   1092c: 77 05                        	ja	0x10933 <gz_decode+0x93>
   1092e: 66 85 c0                     	test	ax, ax
   10931: 74 0a                        	je	0x1093d <gz_decode+0x9d>
   10933: 31 c0                        	xor	eax, eax
   10935: 83 c4 18                     	add	esp, 0x18
   10938: 5e                           	pop	esi
   10939: 5f                           	pop	edi
   1093a: 5b                           	pop	ebx
   1093b: 5d                           	pop	ebp
   1093c: c3                           	ret
   1093d: 83 fb 54                     	cmp	ebx, 0x54
   10940: 72 f1                        	jb	0x10933 <gz_decode+0x93>
   10942: 83 44 24 14 f8               	add	dword ptr [esp + 0x14], -0x8
   10947: ba 53 00 00 00               	mov	edx, 0x53
   1094c: 89 7c 24 10                  	mov	dword ptr [esp + 0x10], edi
   10950: 31 ff                        	xor	edi, edi
   10952: 89 5c 24 08                  	mov	dword ptr [esp + 0x8], ebx
   10956: eb 0f                        	jmp	0x10967 <gz_decode+0xc7>
   10958: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   1095c: 8b 5c 24 08                  	mov	ebx, dword ptr [esp + 0x8]
   10960: 8b 14 24                     	mov	edx, dword ptr [esp]
   10963: 39 da                        	cmp	edx, ebx
   10965: 73 cc                        	jae	0x10933 <gz_decode+0x93>
   10967: 89 7c 24 04                  	mov	dword ptr [esp + 0x4], edi
   1096b: 89 d1                        	mov	ecx, edx
   1096d: c1 ea 05                     	shr	edx, 0x5
   10970: 89 0c 24                     	mov	dword ptr [esp], ecx
   10973: 83 e1 1f                     	and	ecx, 0x1f
   10976: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   1097a: d3 e8                        	shr	eax, cl
   1097c: 8d 79 09                     	lea	edi, [ecx + 0x9]
   1097f: 83 ff 21                     	cmp	edi, 0x21
   10982: 72 0a                        	jb	0x1098e <gz_decode+0xee>
   10984: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10988: f6 d9                        	neg	cl
   1098a: d3 e2                        	shl	edx, cl
   1098c: 09 d0                        	or	eax, edx
   1098e: 89 c1                        	mov	ecx, eax
   10990: 81 e1 55 01 00 00            	and	ecx, 0x155
   10996: d1 e8                        	shr	eax
   10998: 83 e0 55                     	and	eax, 0x55
   1099b: 8d 04 48                     	lea	eax, [eax + 2*ecx]
   1099e: 89 c1                        	mov	ecx, eax
   109a0: 81 e1 33 02 00 00            	and	ecx, 0x233
   109a6: c1 e8 02                     	shr	eax, 0x2
   109a9: 83 e0 33                     	and	eax, 0x33
   109ac: 8d 04 88                     	lea	eax, [eax + 4*ecx]
   109af: 89 c1                        	mov	ecx, eax
   109b1: 81 e1 0f 08 00 00            	and	ecx, 0x80f
   109b7: c1 e1 04                     	shl	ecx, 0x4
   109ba: c1 e8 04                     	shr	eax, 0x4
   109bd: 83 e0 0f                     	and	eax, 0xf
   109c0: 09 c8                        	or	eax, ecx
   109c2: 0f b6 d8                     	movzx	ebx, al
   109c5: 89 d8                        	mov	eax, ebx
   109c7: c1 e0 08                     	shl	eax, 0x8
   109ca: 89 c2                        	mov	edx, eax
   109cc: c1 ea 07                     	shr	edx, 0x7
   109cf: c1 e9 0f                     	shr	ecx, 0xf
   109d2: 8d 2c 0a                     	lea	ebp, [edx + ecx]
   109d5: 83 ed 60                     	sub	ebp, 0x60
   109d8: 72 04                        	jb	0x109de <gz_decode+0x13e>
   109da: 31 c0                        	xor	eax, eax
   109dc: eb 0c                        	jmp	0x109ea <gz_decode+0x14a>
   109de: c1 e8 09                     	shr	eax, 0x9
   109e1: 0d 00 01 00 00               	or	eax, 0x100
   109e6: 83 04 24 07                  	add	dword ptr [esp], 0x7
   109ea: 81 fd 20 01 00 00            	cmp	ebp, 0x120
   109f0: 73 07                        	jae	0x109f9 <gz_decode+0x159>
   109f2: 8d 43 d0                     	lea	eax, [ebx - 0x30]
   109f5: 83 04 24 08                  	add	dword ptr [esp], 0x8
   109f9: 8b 6c 24 2c                  	mov	ebp, dword ptr [esp + 0x2c]
   109fd: 8d bc 0a 80 fe ff ff         	lea	edi, [edx + ecx - 0x180]
   10a04: 83 ff 10                     	cmp	edi, 0x10
   10a07: 73 09                        	jae	0x10a12 <gz_decode+0x172>
   10a09: 83 c3 58                     	add	ebx, 0x58
   10a0c: 83 04 24 08                  	add	dword ptr [esp], 0x8
   10a10: 89 d8                        	mov	eax, ebx
   10a12: 8b 74 24 08                  	mov	esi, dword ptr [esp + 0x8]
   10a16: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   10a1a: 8d 1c 0a                     	lea	ebx, [edx + ecx]
   10a1d: 81 fb 90 01 00 00            	cmp	ebx, 0x190
   10a23: 72 0b                        	jb	0x10a30 <gz_decode+0x190>
   10a25: 83 04 24 09                  	add	dword ptr [esp], 0x9
   10a29: 8d 84 0a 00 ff ff ff         	lea	eax, [edx + ecx - 0x100]
   10a30: 3d 00 01 00 00               	cmp	eax, 0x100
   10a35: 89 f3                        	mov	ebx, esi
   10a37: 0f 84 66 02 00 00            	je	0x10ca3 <gz_decode+0x403>
   10a3d: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10a42: 8b 14 24                     	mov	edx, dword ptr [esp]
   10a45: 0f 87 e8 fe ff ff            	ja	0x10933 <gz_decode+0x93>
   10a4b: 3d ff 00 00 00               	cmp	eax, 0xff
   10a50: 77 4b                        	ja	0x10a9d <gz_decode+0x1fd>
   10a52: 3b 7c 24 10                  	cmp	edi, dword ptr [esp + 0x10]
   10a56: 0f 83 d7 fe ff ff            	jae	0x10933 <gz_decode+0x93>
   10a5c: 8d 0c fd 00 00 00 00         	lea	ecx, [8*edi]
   10a63: 89 ca                        	mov	edx, ecx
   10a65: c1 ea 05                     	shr	edx, 0x5
   10a68: 83 e1 18                     	and	ecx, 0x18
   10a6b: 8b 5c 24 34                  	mov	ebx, dword ptr [esp + 0x34]
   10a6f: 75 07                        	jne	0x10a78 <gz_decode+0x1d8>
   10a71: c7 04 93 00 00 00 00         	mov	dword ptr [ebx + 4*edx], 0x0
   10a78: 89 c7                        	mov	edi, eax
   10a7a: d3 e7                        	shl	edi, cl
   10a7c: 09 3c 93                     	or	dword ptr [ebx + 4*edx], edi
   10a7f: 8d 79 08                     	lea	edi, [ecx + 0x8]
   10a82: 83 ff 21                     	cmp	edi, 0x21
   10a85: 72 0a                        	jb	0x10a91 <gz_decode+0x1f1>
   10a87: f6 d9                        	neg	cl
   10a89: 89 c7                        	mov	edi, eax
   10a8b: d3 ef                        	shr	edi, cl
   10a8d: 89 7c 93 04                  	mov	dword ptr [ebx + 4*edx + 0x4], edi
   10a91: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   10a95: 47                           	inc	edi
   10a96: 8b 5c 24 08                  	mov	ebx, dword ptr [esp + 0x8]
   10a9a: 8b 14 24                     	mov	edx, dword ptr [esp]
   10a9d: 3d 01 01 00 00               	cmp	eax, 0x101
   10aa2: 0f 82 bb fe ff ff            	jb	0x10963 <gz_decode+0xc3>
   10aa8: 3d 1d 01 00 00               	cmp	eax, 0x11d
   10aad: b9 02 01 00 00               	mov	ecx, 0x102
   10ab2: 74 6c                        	je	0x10b20 <gz_decode+0x280>
   10ab4: 3d 09 01 00 00               	cmp	eax, 0x109
   10ab9: 73 08                        	jae	0x10ac3 <gz_decode+0x223>
   10abb: 8d 88 02 ff ff ff            	lea	ecx, [eax - 0xfe]
   10ac1: eb 5d                        	jmp	0x10b20 <gz_decode+0x280>
   10ac3: 89 7c 24 04                  	mov	dword ptr [esp + 0x4], edi
   10ac7: 8d 98 ff fe ff ff            	lea	ebx, [eax - 0x101]
   10acd: 89 ee                        	mov	esi, ebp
   10acf: 89 dd                        	mov	ebp, ebx
   10ad1: c1 ed 02                     	shr	ebp, 0x2
   10ad4: 8d 4d ff                     	lea	ecx, [ebp - 0x1]
   10ad7: 83 e3 03                     	and	ebx, 0x3
   10ada: 83 cb 04                     	or	ebx, 0x4
   10add: 89 4c 24 0c                  	mov	dword ptr [esp + 0xc], ecx
   10ae1: d3 e3                        	shl	ebx, cl
   10ae3: 89 d7                        	mov	edi, edx
   10ae5: c1 ef 05                     	shr	edi, 0x5
   10ae8: 89 d1                        	mov	ecx, edx
   10aea: 83 e1 1f                     	and	ecx, 0x1f
   10aed: 8b 14 be                     	mov	edx, dword ptr [esi + 4*edi]
   10af0: d3 ea                        	shr	edx, cl
   10af2: 8d 6c 29 ff                  	lea	ebp, [ecx + ebp - 0x1]
   10af6: 83 fd 21                     	cmp	ebp, 0x21
   10af9: 72 0a                        	jb	0x10b05 <gz_decode+0x265>
   10afb: 8b 7c be 04                  	mov	edi, dword ptr [esi + 4*edi + 0x4]
   10aff: f6 d9                        	neg	cl
   10b01: d3 e7                        	shl	edi, cl
   10b03: 09 fa                        	or	edx, edi
   10b05: 89 f5                        	mov	ebp, esi
   10b07: bf 01 00 00 00               	mov	edi, 0x1
   10b0c: 8b 4c 24 0c                  	mov	ecx, dword ptr [esp + 0xc]
   10b10: d3 e7                        	shl	edi, cl
   10b12: 4f                           	dec	edi
   10b13: 21 d7                        	and	edi, edx
   10b15: 8d 4c 3b 03                  	lea	ecx, [ebx + edi + 0x3]
   10b19: 8b 7c 24 04                  	mov	edi, dword ptr [esp + 0x4]
   10b1d: 8b 14 24                     	mov	edx, dword ptr [esp]
   10b20: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   10b24: 8d 88 f7 fe ff ff            	lea	ecx, [eax - 0x109]
   10b2a: 89 fe                        	mov	esi, edi
   10b2c: 83 f9 14                     	cmp	ecx, 0x14
   10b2f: 73 0c                        	jae	0x10b3d <gz_decode+0x29d>
   10b31: 05 ff fe ff ff               	add	eax, 0xfffffeff
   10b36: c1 e8 02                     	shr	eax, 0x2
   10b39: 8d 54 10 ff                  	lea	edx, [eax + edx - 0x1]
   10b3d: 89 d7                        	mov	edi, edx
   10b3f: c1 ef 05                     	shr	edi, 0x5
   10b42: 89 d1                        	mov	ecx, edx
   10b44: 83 e1 1f                     	and	ecx, 0x1f
   10b47: 8b 44 bd 00                  	mov	eax, dword ptr [ebp + 4*edi]
   10b4b: d3 e8                        	shr	eax, cl
   10b4d: 8d 59 05                     	lea	ebx, [ecx + 0x5]
   10b50: 83 fb 21                     	cmp	ebx, 0x21
   10b53: 72 0a                        	jb	0x10b5f <gz_decode+0x2bf>
   10b55: 8b 7c bd 04                  	mov	edi, dword ptr [ebp + 4*edi + 0x4]
   10b59: f6 d9                        	neg	cl
   10b5b: d3 e7                        	shl	edi, cl
   10b5d: 09 f8                        	or	eax, edi
   10b5f: 8b 5c 24 08                  	mov	ebx, dword ptr [esp + 0x8]
   10b63: 89 c1                        	mov	ecx, eax
   10b65: 83 e1 15                     	and	ecx, 0x15
   10b68: d1 e8                        	shr	eax
   10b6a: 83 e0 05                     	and	eax, 0x5
   10b6d: 8d 04 48                     	lea	eax, [eax + 2*ecx]
   10b70: 89 c1                        	mov	ecx, eax
   10b72: c1 e9 02                     	shr	ecx, 0x2
   10b75: 89 cf                        	mov	edi, ecx
   10b77: 83 e7 03                     	and	edi, 0x3
   10b7a: 8d 04 87                     	lea	eax, [edi + 4*eax]
   10b7d: 83 e0 0f                     	and	eax, 0xf
   10b80: c1 e0 04                     	shl	eax, 0x4
   10b83: 09 c8                        	or	eax, ecx
   10b85: c1 e8 03                     	shr	eax, 0x3
   10b88: 83 f8 1d                     	cmp	eax, 0x1d
   10b8b: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10b8f: 0f 87 9e fd ff ff            	ja	0x10933 <gz_decode+0x93>
   10b95: 89 f7                        	mov	edi, esi
   10b97: 83 c2 05                     	add	edx, 0x5
   10b9a: 83 f8 04                     	cmp	eax, 0x4
   10b9d: 72 5f                        	jb	0x10bfe <gz_decode+0x35e>
   10b9f: 89 eb                        	mov	ebx, ebp
   10ba1: 89 c5                        	mov	ebp, eax
   10ba3: d1 ed                        	shr	ebp
   10ba5: 8d 4d ff                     	lea	ecx, [ebp - 0x1]
   10ba8: 83 e0 01                     	and	eax, 0x1
   10bab: 83 c8 02                     	or	eax, 0x2
   10bae: 89 0c 24                     	mov	dword ptr [esp], ecx
   10bb1: d3 e0                        	shl	eax, cl
   10bb3: 89 44 24 0c                  	mov	dword ptr [esp + 0xc], eax
   10bb7: 89 d0                        	mov	eax, edx
   10bb9: c1 e8 05                     	shr	eax, 0x5
   10bbc: 89 d1                        	mov	ecx, edx
   10bbe: 83 e1 1f                     	and	ecx, 0x1f
   10bc1: 8b 34 83                     	mov	esi, dword ptr [ebx + 4*eax]
   10bc4: d3 ee                        	shr	esi, cl
   10bc6: 8d 6c 29 ff                  	lea	ebp, [ecx + ebp - 0x1]
   10bca: 83 fd 21                     	cmp	ebp, 0x21
   10bcd: 72 0a                        	jb	0x10bd9 <gz_decode+0x339>
   10bcf: 8b 44 83 04                  	mov	eax, dword ptr [ebx + 4*eax + 0x4]
   10bd3: f6 d9                        	neg	cl
   10bd5: d3 e0                        	shl	eax, cl
   10bd7: 09 c6                        	or	esi, eax
   10bd9: 89 dd                        	mov	ebp, ebx
   10bdb: b8 01 00 00 00               	mov	eax, 0x1
   10be0: 8b 1c 24                     	mov	ebx, dword ptr [esp]
   10be3: 89 d9                        	mov	ecx, ebx
   10be5: d3 e0                        	shl	eax, cl
   10be7: 48                           	dec	eax
   10be8: 21 f0                        	and	eax, esi
   10bea: 8b 4c 24 0c                  	mov	ecx, dword ptr [esp + 0xc]
   10bee: 8d 44 01 01                  	lea	eax, [ecx + eax + 0x1]
   10bf2: 01 da                        	add	edx, ebx
   10bf4: 8b 5c 24 08                  	mov	ebx, dword ptr [esp + 0x8]
   10bf8: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10bfc: eb 01                        	jmp	0x10bff <gz_decode+0x35f>
   10bfe: 40                           	inc	eax
   10bff: 39 f8                        	cmp	eax, edi
   10c01: 0f 87 2c fd ff ff            	ja	0x10933 <gz_decode+0x93>
   10c07: 89 c6                        	mov	esi, eax
   10c09: 8b 44 24 10                  	mov	eax, dword ptr [esp + 0x10]
   10c0d: 29 f8                        	sub	eax, edi
   10c0f: 39 c1                        	cmp	ecx, eax
   10c11: 0f 87 1c fd ff ff            	ja	0x10933 <gz_decode+0x93>
   10c17: 85 c9                        	test	ecx, ecx
   10c19: 0f 84 44 fd ff ff            	je	0x10963 <gz_decode+0xc3>
   10c1f: 89 f0                        	mov	eax, esi
   10c21: 89 14 24                     	mov	dword ptr [esp], edx
   10c24: f7 d8                        	neg	eax
   10c26: 8d 2c fd 00 00 00 00         	lea	ebp, [8*edi]
   10c2d: 49                           	dec	ecx
   10c2e: 89 44 24 0c                  	mov	dword ptr [esp + 0xc], eax
   10c32: eb 23                        	jmp	0x10c57 <gz_decode+0x3b7>
   10c34: 90                           	nop
   10c35: 90                           	nop
   10c36: 90                           	nop
   10c37: 90                           	nop
   10c38: 90                           	nop
   10c39: 90                           	nop
   10c3a: 90                           	nop
   10c3b: 90                           	nop
   10c3c: 90                           	nop
   10c3d: 90                           	nop
   10c3e: 90                           	nop
   10c3f: 90                           	nop
   10c40: 89 d7                        	mov	edi, edx
   10c42: 47                           	inc	edi
   10c43: 83 c5 08                     	add	ebp, 0x8
   10c46: 8b 4c 24 04                  	mov	ecx, dword ptr [esp + 0x4]
   10c4a: 83 c1 ff                     	add	ecx, -0x1
   10c4d: 8b 44 24 0c                  	mov	eax, dword ptr [esp + 0xc]
   10c51: 0f 83 01 fd ff ff            	jae	0x10958 <gz_decode+0xb8>
   10c57: 89 4c 24 04                  	mov	dword ptr [esp + 0x4], ecx
   10c5b: 89 fa                        	mov	edx, edi
   10c5d: 8d 0c 38                     	lea	ecx, [eax + edi]
   10c60: 89 c8                        	mov	eax, ecx
   10c62: 83 e0 fc                     	and	eax, -0x4
   10c65: 8b 7c 24 34                  	mov	edi, dword ptr [esp + 0x34]
   10c69: 8b 04 07                     	mov	eax, dword ptr [edi + eax]
   10c6c: 83 e1 03                     	and	ecx, 0x3
   10c6f: c1 e1 03                     	shl	ecx, 0x3
   10c72: d3 e8                        	shr	eax, cl
   10c74: 89 eb                        	mov	ebx, ebp
   10c76: c1 eb 05                     	shr	ebx, 0x5
   10c79: 89 e9                        	mov	ecx, ebp
   10c7b: 83 e1 1f                     	and	ecx, 0x1f
   10c7e: 75 07                        	jne	0x10c87 <gz_decode+0x3e7>
   10c80: c7 04 9f 00 00 00 00         	mov	dword ptr [edi + 4*ebx], 0x0
   10c87: 0f b6 f0                     	movzx	esi, al
   10c8a: 89 f0                        	mov	eax, esi
   10c8c: d3 e0                        	shl	eax, cl
   10c8e: 09 04 9f                     	or	dword ptr [edi + 4*ebx], eax
   10c91: 8d 41 08                     	lea	eax, [ecx + 0x8]
   10c94: 83 f8 21                     	cmp	eax, 0x21
   10c97: 72 a7                        	jb	0x10c40 <gz_decode+0x3a0>
   10c99: f6 d9                        	neg	cl
   10c9b: d3 ee                        	shr	esi, cl
   10c9d: 89 74 9f 04                  	mov	dword ptr [edi + 4*ebx + 0x4], esi
   10ca1: eb 9d                        	jmp	0x10c40 <gz_decode+0x3a0>
   10ca3: 33 7c 24 10                  	xor	edi, dword ptr [esp + 0x10]
   10ca7: 8b 34 24                     	mov	esi, dword ptr [esp]
   10caa: 83 c6 07                     	add	esi, 0x7
   10cad: c1 ee 03                     	shr	esi, 0x3
   10cb0: 8b 44 24 14                  	mov	eax, dword ptr [esp + 0x14]
   10cb4: 25 ff ff ff 1f               	and	eax, 0x1fffffff
   10cb9: 31 f0                        	xor	eax, esi
   10cbb: 09 f8                        	or	eax, edi
   10cbd: 0f 85 70 fc ff ff            	jne	0x10933 <gz_decode+0x93>
   10cc3: 89 da                        	mov	edx, ebx
   10cc5: c1 ea 05                     	shr	edx, 0x5
   10cc8: 89 d9                        	mov	ecx, ebx
   10cca: 83 e1 1f                     	and	ecx, 0x1f
   10ccd: 8b 44 95 00                  	mov	eax, dword ptr [ebp + 4*edx]
   10cd1: d3 e8                        	shr	eax, cl
   10cd3: 8d 71 10                     	lea	esi, [ecx + 0x10]
   10cd6: 83 fe 21                     	cmp	esi, 0x21
   10cd9: 72 0a                        	jb	0x10ce5 <gz_decode+0x445>
   10cdb: 8b 54 95 04                  	mov	edx, dword ptr [ebp + 4*edx + 0x4]
   10cdf: f6 d9                        	neg	cl
   10ce1: d3 e2                        	shl	edx, cl
   10ce3: 09 d0                        	or	eax, edx
   10ce5: 0f b7 d0                     	movzx	edx, ax
   10ce8: 83 c3 10                     	add	ebx, 0x10
   10ceb: 89 de                        	mov	esi, ebx
   10ced: c1 ee 05                     	shr	esi, 0x5
   10cf0: 83 e3 1f                     	and	ebx, 0x1f
   10cf3: 8b 44 b5 00                  	mov	eax, dword ptr [ebp + 4*esi]
   10cf7: 89 d9                        	mov	ecx, ebx
   10cf9: d3 e8                        	shr	eax, cl
   10cfb: 8d 4b 10                     	lea	ecx, [ebx + 0x10]
   10cfe: 83 f9 21                     	cmp	ecx, 0x21
   10d01: 72 0c                        	jb	0x10d0f <gz_decode+0x46f>
   10d03: 8b 74 b5 04                  	mov	esi, dword ptr [ebp + 4*esi + 0x4]
   10d07: f6 db                        	neg	bl
   10d09: 89 d9                        	mov	ecx, ebx
   10d0b: d3 e6                        	shl	esi, cl
   10d0d: 09 f0                        	or	eax, esi
   10d0f: c1 e0 10                     	shl	eax, 0x10
   10d12: 09 c2                        	or	edx, eax
   10d14: 89 54 24 04                  	mov	dword ptr [esp + 0x4], edx
   10d18: 31 c0                        	xor	eax, eax
   10d1a: 8b 54 24 38                  	mov	edx, dword ptr [esp + 0x38]
   10d1e: 89 c3                        	mov	ebx, eax
   10d20: d1 eb                        	shr	ebx
   10d22: 89 c7                        	mov	edi, eax
   10d24: c1 ef 04                     	shr	edi, 0x4
   10d27: 89 c1                        	mov	ecx, eax
   10d29: 83 e1 01                     	and	ecx, 0x1
   10d2c: f7 d9                        	neg	ecx
   10d2e: 81 e1 64 10 b7 1d            	and	ecx, 0x1db71064
   10d34: 31 f9                        	xor	ecx, edi
   10d36: 0f ba e0 01                  	bt	eax, 0x1
   10d3a: be 00 00 00 00               	mov	esi, 0x0
   10d3f: 19 f6                        	sbb	esi, esi
   10d41: 81 e6 c8 20 6e 3b            	and	esi, 0x3b6e20c8
   10d47: 31 ce                        	xor	esi, ecx
   10d49: 0f ba e3 01                  	bt	ebx, 0x1
   10d4d: bd 00 00 00 00               	mov	ebp, 0x0
   10d52: 19 ed                        	sbb	ebp, ebp
   10d54: 81 e5 90 41 dc 76            	and	ebp, 0x76dc4190
   10d5a: 0f ba e3 02                  	bt	ebx, 0x2
   10d5e: bb 00 00 00 00               	mov	ebx, 0x0
   10d63: 19 db                        	sbb	ebx, ebx
   10d65: 81 e3 20 83 b8 ed            	and	ebx, 0xedb88320
   10d6b: 31 eb                        	xor	ebx, ebp
   10d6d: 31 f3                        	xor	ebx, esi
   10d6f: 0f ba e0 04                  	bt	eax, 0x4
   10d73: bd 00 00 00 00               	mov	ebp, 0x0
   10d78: 19 ed                        	sbb	ebp, ebp
   10d7a: c1 eb 04                     	shr	ebx, 0x4
   10d7d: 81 e5 64 10 b7 1d            	and	ebp, 0x1db71064
   10d83: 0f ba e7 01                  	bt	edi, 0x1
   10d87: bf 00 00 00 00               	mov	edi, 0x0
   10d8c: 19 ff                        	sbb	edi, edi
   10d8e: 81 e7 c8 20 6e 3b            	and	edi, 0x3b6e20c8
   10d94: 31 ef                        	xor	edi, ebp
   10d96: 31 df                        	xor	edi, ebx
   10d98: 0f ba e1 02                  	bt	ecx, 0x2
   10d9c: b9 00 00 00 00               	mov	ecx, 0x0
   10da1: 19 c9                        	sbb	ecx, ecx
   10da3: 81 e1 90 41 dc 76            	and	ecx, 0x76dc4190
   10da9: 31 f9                        	xor	ecx, edi
   10dab: 0f ba e6 03                  	bt	esi, 0x3
   10daf: be 00 00 00 00               	mov	esi, 0x0
   10db4: 19 f6                        	sbb	esi, esi
   10db6: 81 e6 20 83 b8 ed            	and	esi, 0xedb88320
   10dbc: 31 ce                        	xor	esi, ecx
   10dbe: 89 34 82                     	mov	dword ptr [edx + 4*eax], esi
   10dc1: 40                           	inc	eax
   10dc2: 3d 00 01 00 00               	cmp	eax, 0x100
   10dc7: 0f 82 51 ff ff ff            	jb	0x10d1e <gz_decode+0x47e>
   10dcd: 8b 6c 24 10                  	mov	ebp, dword ptr [esp + 0x10]
   10dd1: 85 ed                        	test	ebp, ebp
   10dd3: 74 5b                        	je	0x10e30 <gz_decode+0x590>
   10dd5: 31 c0                        	xor	eax, eax
   10dd7: be ff ff ff ff               	mov	esi, 0xffffffff
   10ddc: 8b 54 24 38                  	mov	edx, dword ptr [esp + 0x38]
   10de0: 8b 7c 24 34                  	mov	edi, dword ptr [esp + 0x34]
   10de4: 83 fd 02                     	cmp	ebp, 0x2
   10de7: 72 4e                        	jb	0x10e37 <gz_decode+0x597>
   10de9: 89 c1                        	mov	ecx, eax
   10deb: 83 e1 fc                     	and	ecx, -0x4
   10dee: 8b 1c 0f                     	mov	ebx, dword ptr [edi + ecx]
   10df1: 89 c1                        	mov	ecx, eax
   10df3: 83 e1 03                     	and	ecx, 0x3
   10df6: c1 e1 03                     	shl	ecx, 0x3
   10df9: d3 eb                        	shr	ebx, cl
   10dfb: 31 f3                        	xor	ebx, esi
   10dfd: 0f b6 cb                     	movzx	ecx, bl
   10e00: c1 ee 08                     	shr	esi, 0x8
   10e03: 33 34 8a                     	xor	esi, dword ptr [edx + 4*ecx]
   10e06: 8d 48 01                     	lea	ecx, [eax + 0x1]
   10e09: 89 cb                        	mov	ebx, ecx
   10e0b: 83 e3 fc                     	and	ebx, -0x4
   10e0e: 8b 1c 1f                     	mov	ebx, dword ptr [edi + ebx]
   10e11: 83 e1 03                     	and	ecx, 0x3
   10e14: c1 e1 03                     	shl	ecx, 0x3
   10e17: d3 eb                        	shr	ebx, cl
   10e19: 31 f3                        	xor	ebx, esi
   10e1b: 0f b6 cb                     	movzx	ecx, bl
   10e1e: c1 ee 08                     	shr	esi, 0x8
   10e21: 33 34 8a                     	xor	esi, dword ptr [edx + 4*ecx]
   10e24: 83 c0 02                     	add	eax, 0x2
   10e27: 8d 4d ff                     	lea	ecx, [ebp - 0x1]
   10e2a: 39 c8                        	cmp	eax, ecx
   10e2c: 72 bb                        	jb	0x10de9 <gz_decode+0x549>
   10e2e: eb 25                        	jmp	0x10e55 <gz_decode+0x5b5>
   10e30: be ff ff ff ff               	mov	esi, 0xffffffff
   10e35: eb 22                        	jmp	0x10e59 <gz_decode+0x5b9>
   10e37: 89 c1                        	mov	ecx, eax
   10e39: 83 e1 fc                     	and	ecx, -0x4
   10e3c: 8b 1c 0f                     	mov	ebx, dword ptr [edi + ecx]
   10e3f: 89 c1                        	mov	ecx, eax
   10e41: 83 e1 03                     	and	ecx, 0x3
   10e44: c1 e1 03                     	shl	ecx, 0x3
   10e47: d3 eb                        	shr	ebx, cl
   10e49: 31 f3                        	xor	ebx, esi
   10e4b: 0f b6 cb                     	movzx	ecx, bl
   10e4e: c1 ee 08                     	shr	esi, 0x8
   10e51: 33 34 8a                     	xor	esi, dword ptr [edx + 4*ecx]
   10e54: 40                           	inc	eax
   10e55: 39 e8                        	cmp	eax, ebp
   10e57: 72 de                        	jb	0x10e37 <gz_decode+0x597>
   10e59: f7 d6                        	not	esi
   10e5b: 31 c0                        	xor	eax, eax
   10e5d: 3b 74 24 04                  	cmp	esi, dword ptr [esp + 0x4]
   10e61: 0f 94 c0                     	sete	al
   10e64: e9 cc fa ff ff               	jmp	0x10935 <gz_decode+0x95>
