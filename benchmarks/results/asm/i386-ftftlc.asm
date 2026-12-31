00010000 <decimal>:
   10000: 55                           	push	ebp
   10001: 53                           	push	ebx
   10002: 57                           	push	edi
   10003: 56                           	push	esi
   10004: 8b 4c 24 18                  	mov	ecx, dword ptr [esp + 0x18]
   10008: 85 c9                        	test	ecx, ecx
   1000a: 74 30                        	je	0x1003c <decimal+0x3c>
   1000c: 8b 54 24 1c                  	mov	edx, dword ptr [esp + 0x1c]
   10010: 8b 74 24 14                  	mov	esi, dword ptr [esp + 0x14]
   10014: 31 c0                        	xor	eax, eax
   10016: 31 ff                        	xor	edi, edi
   10018: 31 db                        	xor	ebx, ebx
   1001a: 0f b6 2c 3e                  	movzx	ebp, byte ptr [esi + edi]
   1001e: 83 fd 2c                     	cmp	ebp, 0x2c
   10021: 74 0e                        	je	0x10031 <decimal+0x31>
   10023: 8d 1c 9b                     	lea	ebx, [ebx + 4*ebx]
   10026: 8d 5c 5d d0                  	lea	ebx, [ebp + 2*ebx - 0x30]
   1002a: 47                           	inc	edi
   1002b: 39 cf                        	cmp	edi, ecx
   1002d: 72 eb                        	jb	0x1001a <decimal+0x1a>
   1002f: eb 0d                        	jmp	0x1003e <decimal+0x3e>
   10031: 89 1c 82                     	mov	dword ptr [edx + 4*eax], ebx
   10034: 40                           	inc	eax
   10035: 47                           	inc	edi
   10036: 39 cf                        	cmp	edi, ecx
   10038: 72 de                        	jb	0x10018 <decimal+0x18>
   1003a: eb 02                        	jmp	0x1003e <decimal+0x3e>
   1003c: 31 c0                        	xor	eax, eax
   1003e: 5e                           	pop	esi
   1003f: 5f                           	pop	edi
   10040: 5b                           	pop	ebx
   10041: 5d                           	pop	ebp
   10042: c3                           	ret

00010043 <histogram>:
   10043: 55                           	push	ebp
   10044: 53                           	push	ebx
   10045: 57                           	push	edi
   10046: 56                           	push	esi
   10047: 8b 54 24 1c                  	mov	edx, dword ptr [esp + 0x1c]
   1004b: 8b 74 24 18                  	mov	esi, dword ptr [esp + 0x18]
   1004f: 31 db                        	xor	ebx, ebx
   10051: 31 c0                        	xor	eax, eax
   10053: 89 d7                        	mov	edi, edx
   10055: b9 00 01 00 00               	mov	ecx, 0x100
   1005a: f3 ab                        	rep		stosd	dword ptr es:[edi], eax
   1005c: 85 f6                        	test	esi, esi
   1005e: 74 36                        	je	0x10096 <histogram+0x53>
   10060: 8b 44 24 14                  	mov	eax, dword ptr [esp + 0x14]
   10064: b9 ff 00 00 00               	mov	ecx, 0xff
   10069: 8b 3c 98                     	mov	edi, dword ptr [eax + 4*ebx]
   1006c: 89 fd                        	mov	ebp, edi
   1006e: 21 cd                        	and	ebp, ecx
   10070: ff 04 aa                     	inc	dword ptr [edx + 4*ebp]
   10073: 89 fd                        	mov	ebp, edi
   10075: c1 ed 08                     	shr	ebp, 0x8
   10078: 21 cd                        	and	ebp, ecx
   1007a: ff 04 aa                     	inc	dword ptr [edx + 4*ebp]
   1007d: 89 fd                        	mov	ebp, edi
   1007f: c1 ed 0e                     	shr	ebp, 0xe
   10082: 81 e5 fc 03 00 00            	and	ebp, 0x3fc
   10088: ff 04 2a                     	inc	dword ptr [edx + ebp]
   1008b: c1 ef 18                     	shr	edi, 0x18
   1008e: ff 04 ba                     	inc	dword ptr [edx + 4*edi]
   10091: 43                           	inc	ebx
   10092: 39 f3                        	cmp	ebx, esi
   10094: 72 d3                        	jb	0x10069 <histogram+0x26>
   10096: b8 00 01 00 00               	mov	eax, 0x100
   1009b: 5e                           	pop	esi
   1009c: 5f                           	pop	edi
   1009d: 5b                           	pop	ebx
   1009e: 5d                           	pop	ebp
   1009f: c3                           	ret
