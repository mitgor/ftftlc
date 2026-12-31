
build/rv32/rv32imc-oldsmall.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <gz_byte>:
   10000: 952e         	add	a0, a0, a1
   10002: 00054503     	lbu	a0, 0x0(a0)
   10006: 8082         	ret

00010008 <gz_crc>:
   10008: 4681         	li	a3, 0x0
   1000a: 4701         	li	a4, 0x0
   1000c: 000127b7     	lui	a5, 0x12
   10010: f0078793     	addi	a5, a5, -0x100
   10014: 10000813     	li	a6, 0x100
   10018: 00f77893     	andi	a7, a4, 0xf
   1001c: 00275293     	srli	t0, a4, 0x2
   10020: ffc2f293     	andi	t0, t0, -0x4
   10024: 088a         	slli	a7, a7, 0x2
   10026: 92be         	add	t0, t0, a5
   10028: 98be         	add	a7, a7, a5
   1002a: 0402a283     	lw	t0, 0x40(t0)
   1002e: 0008a303     	lw	t1, 0x0(a7)
   10032: 00d603b3     	add	t2, a2, a3
   10036: 00534333     	xor	t1, t1, t0
   1003a: 0063a023     	sw	t1, 0x0(t2)
   1003e: 0048a303     	lw	t1, 0x4(a7)
   10042: 00534333     	xor	t1, t1, t0
   10046: 0063a223     	sw	t1, 0x4(t2)
   1004a: 0088a303     	lw	t1, 0x8(a7)
   1004e: 00534333     	xor	t1, t1, t0
   10052: 0063a423     	sw	t1, 0x8(t2)
   10056: 00c8a883     	lw	a7, 0xc(a7)
   1005a: 0058c8b3     	xor	a7, a7, t0
   1005e: 0711         	addi	a4, a4, 0x4
   10060: 0113a623     	sw	a7, 0xc(t2)
   10064: 06c1         	addi	a3, a3, 0x10
   10066: fb0769e3     	bltu	a4, a6, 0x10018 <gz_crc+0x10>
   1006a: c1e9         	beqz	a1, 0x1012c <gz_crc+0x124>
   1006c: 4689         	li	a3, 0x2
   1006e: 0cd5e363     	bltu	a1, a3, 0x10134 <gz_crc+0x12c>
   10072: 46a9         	li	a3, 0xa
   10074: 0cd5e363     	bltu	a1, a3, 0x1013a <gz_crc+0x132>
   10078: 4681         	li	a3, 0x0
   1007a: ff758793     	addi	a5, a1, -0x9
   1007e: 577d         	li	a4, -0x1
   10080: 00d50833     	add	a6, a0, a3
   10084: 06a1         	addi	a3, a3, 0x8
   10086: 00082883     	lw	a7, 0x0(a6)
   1008a: 00482803     	lw	a6, 0x4(a6)
   1008e: 01174733     	xor	a4, a4, a7
   10092: 0ff77893     	zext.b	a7, a4
   10096: 088a         	slli	a7, a7, 0x2
   10098: 98b2         	add	a7, a7, a2
   1009a: 0008a883     	lw	a7, 0x0(a7)
   1009e: 8321         	srli	a4, a4, 0x8
   100a0: 01174733     	xor	a4, a4, a7
   100a4: 0ff77893     	zext.b	a7, a4
   100a8: 088a         	slli	a7, a7, 0x2
   100aa: 98b2         	add	a7, a7, a2
   100ac: 0008a883     	lw	a7, 0x0(a7)
   100b0: 8321         	srli	a4, a4, 0x8
   100b2: 01174733     	xor	a4, a4, a7
   100b6: 0ff77893     	zext.b	a7, a4
   100ba: 088a         	slli	a7, a7, 0x2
   100bc: 98b2         	add	a7, a7, a2
   100be: 0008a883     	lw	a7, 0x0(a7)
   100c2: 8321         	srli	a4, a4, 0x8
   100c4: 01174733     	xor	a4, a4, a7
   100c8: 0ff77893     	zext.b	a7, a4
   100cc: 088a         	slli	a7, a7, 0x2
   100ce: 98b2         	add	a7, a7, a2
   100d0: 0008a883     	lw	a7, 0x0(a7)
   100d4: 8321         	srli	a4, a4, 0x8
   100d6: 01074733     	xor	a4, a4, a6
   100da: 01174733     	xor	a4, a4, a7
   100de: 0ff77813     	zext.b	a6, a4
   100e2: 080a         	slli	a6, a6, 0x2
   100e4: 9832         	add	a6, a6, a2
   100e6: 00082803     	lw	a6, 0x0(a6)
   100ea: 8321         	srli	a4, a4, 0x8
   100ec: 01074733     	xor	a4, a4, a6
   100f0: 0ff77813     	zext.b	a6, a4
   100f4: 080a         	slli	a6, a6, 0x2
   100f6: 9832         	add	a6, a6, a2
   100f8: 00082803     	lw	a6, 0x0(a6)
   100fc: 8321         	srli	a4, a4, 0x8
   100fe: 01074733     	xor	a4, a4, a6
   10102: 0ff77813     	zext.b	a6, a4
   10106: 080a         	slli	a6, a6, 0x2
   10108: 9832         	add	a6, a6, a2
   1010a: 00082803     	lw	a6, 0x0(a6)
   1010e: 8321         	srli	a4, a4, 0x8
   10110: 01074733     	xor	a4, a4, a6
   10114: 0ff77813     	zext.b	a6, a4
   10118: 080a         	slli	a6, a6, 0x2
   1011a: 9832         	add	a6, a6, a2
   1011c: 00082803     	lw	a6, 0x0(a6)
   10120: 8321         	srli	a4, a4, 0x8
   10122: 01074733     	xor	a4, a4, a6
   10126: f4f6ede3     	bltu	a3, a5, 0x10080 <gz_crc+0x78>
   1012a: a811         	j	0x1013e <gz_crc+0x136>
   1012c: 577d         	li	a4, -0x1
   1012e: fff74513     	not	a0, a4
   10132: 8082         	ret
   10134: 4681         	li	a3, 0x0
   10136: 577d         	li	a4, -0x1
   10138: a0b1         	j	0x10184 <gz_crc+0x17c>
   1013a: 4681         	li	a3, 0x0
   1013c: 577d         	li	a4, -0x1
   1013e: fff58793     	addi	a5, a1, -0x1
   10142: 00d50833     	add	a6, a0, a3
   10146: 00084883     	lbu	a7, 0x0(a6)
   1014a: 00184803     	lbu	a6, 0x1(a6)
   1014e: 011748b3     	xor	a7, a4, a7
   10152: 0ff8f893     	zext.b	a7, a7
   10156: 088a         	slli	a7, a7, 0x2
   10158: 98b2         	add	a7, a7, a2
   1015a: 0008a883     	lw	a7, 0x0(a7)
   1015e: 8321         	srli	a4, a4, 0x8
   10160: 01174733     	xor	a4, a4, a7
   10164: 01074833     	xor	a6, a4, a6
   10168: 0ff87813     	zext.b	a6, a6
   1016c: 080a         	slli	a6, a6, 0x2
   1016e: 9832         	add	a6, a6, a2
   10170: 00082803     	lw	a6, 0x0(a6)
   10174: 8321         	srli	a4, a4, 0x8
   10176: 0689         	addi	a3, a3, 0x2
   10178: 01074733     	xor	a4, a4, a6
   1017c: fcf6e3e3     	bltu	a3, a5, 0x10142 <gz_crc+0x13a>
   10180: 02b6f163     	bgeu	a3, a1, 0x101a2 <gz_crc+0x19a>
   10184: 00d507b3     	add	a5, a0, a3
   10188: 0007c783     	lbu	a5, 0x0(a5)
   1018c: 8fb9         	xor	a5, a5, a4
   1018e: 0ff7f793     	zext.b	a5, a5
   10192: 078a         	slli	a5, a5, 0x2
   10194: 97b2         	add	a5, a5, a2
   10196: 439c         	lw	a5, 0x0(a5)
   10198: 8321         	srli	a4, a4, 0x8
   1019a: 0685         	addi	a3, a3, 0x1
   1019c: 8f3d         	xor	a4, a4, a5
   1019e: feb6e3e3     	bltu	a3, a1, 0x10184 <gz_crc+0x17c>
   101a2: fff74513     	not	a0, a4
   101a6: 8082         	ret

000101a8 <gz_rev>:
   101a8: 0ff57613     	zext.b	a2, a0
   101ac: 000126b7     	lui	a3, 0x12
   101b0: e0068693     	addi	a3, a3, -0x200
   101b4: 0542         	slli	a0, a0, 0x10
   101b6: 9636         	add	a2, a2, a3
   101b8: 8161         	srli	a0, a0, 0x18
   101ba: 9536         	add	a0, a0, a3
   101bc: 00064603     	lbu	a2, 0x0(a2)
   101c0: 00054503     	lbu	a0, 0x0(a0)
   101c4: 0622         	slli	a2, a2, 0x8
   101c6: 46c1         	li	a3, 0x10
   101c8: 8d51         	or	a0, a0, a2
   101ca: 8e8d         	sub	a3, a3, a1
   101cc: 00d55533     	srl	a0, a0, a3
   101d0: 8082         	ret

000101d2 <gz_put>:
   101d2: 0055d793     	srli	a5, a1, 0x5
   101d6: 01f5f713     	andi	a4, a1, 0x1f
   101da: 078a         	slli	a5, a5, 0x2
   101dc: e709         	bnez	a4, 0x101e6 <gz_put+0x14>
   101de: 00f50833     	add	a6, a0, a5
   101e2: 00082023     	sw	zero, 0x0(a6)
   101e6: 953e         	add	a0, a0, a5
   101e8: 411c         	lw	a5, 0x0(a0)
   101ea: 00e61833     	sll	a6, a2, a4
   101ee: 0107e7b3     	or	a5, a5, a6
   101f2: 00d70833     	add	a6, a4, a3
   101f6: 02100893     	li	a7, 0x21
   101fa: c11c         	sw	a5, 0x0(a0)
   101fc: 01186763     	bltu	a6, a7, 0x1020a <gz_put+0x38>
   10200: 40e00733     	neg	a4, a4
   10204: 00e65633     	srl	a2, a2, a4
   10208: c150         	sw	a2, 0x4(a0)
   1020a: 00d58533     	add	a0, a1, a3
   1020e: 8082         	ret

00010210 <gz_symbol>:
   10210: 09000693     	li	a3, 0x90
   10214: 04d67763     	bgeu	a2, a3, 0x10262 <gz_symbol+0x52>
   10218: 000126b7     	lui	a3, 0x12
   1021c: e0068693     	addi	a3, a3, -0x200
   10220: 9636         	add	a2, a2, a3
   10222: 03064603     	lbu	a2, 0x30(a2)
   10226: 0055d713     	srli	a4, a1, 0x5
   1022a: 01f5f693     	andi	a3, a1, 0x1f
   1022e: 070a         	slli	a4, a4, 0x2
   10230: e689         	bnez	a3, 0x1023a <gz_symbol+0x2a>
   10232: 00e507b3     	add	a5, a0, a4
   10236: 0007a023     	sw	zero, 0x0(a5)
   1023a: 953a         	add	a0, a0, a4
   1023c: 4118         	lw	a4, 0x0(a0)
   1023e: 00d617b3     	sll	a5, a2, a3
   10242: 8f5d         	or	a4, a4, a5
   10244: 00868793     	addi	a5, a3, 0x8
   10248: 02100813     	li	a6, 0x21
   1024c: c118         	sw	a4, 0x0(a0)
   1024e: 0107e763     	bltu	a5, a6, 0x1025c <gz_symbol+0x4c>
   10252: 40d006b3     	neg	a3, a3
   10256: 00d65633     	srl	a2, a2, a3
   1025a: c150         	sw	a2, 0x4(a0)
   1025c: 00858513     	addi	a0, a1, 0x8
   10260: 8082         	ret
   10262: 10000693     	li	a3, 0x100
   10266: 04d67963     	bgeu	a2, a3, 0x102b8 <gz_symbol+0xa8>
   1026a: 000126b7     	lui	a3, 0x12
   1026e: e0068693     	addi	a3, a3, -0x200
   10272: 9636         	add	a2, a2, a3
   10274: 00064603     	lbu	a2, 0x0(a2)
   10278: 0606         	slli	a2, a2, 0x1
   1027a: 0055d713     	srli	a4, a1, 0x5
   1027e: 01f5f693     	andi	a3, a1, 0x1f
   10282: 0605         	addi	a2, a2, 0x1
   10284: 070a         	slli	a4, a4, 0x2
   10286: e689         	bnez	a3, 0x10290 <gz_symbol+0x80>
   10288: 00e507b3     	add	a5, a0, a4
   1028c: 0007a023     	sw	zero, 0x0(a5)
   10290: 953a         	add	a0, a0, a4
   10292: 4118         	lw	a4, 0x0(a0)
   10294: 00d617b3     	sll	a5, a2, a3
   10298: 8f5d         	or	a4, a4, a5
   1029a: 00968793     	addi	a5, a3, 0x9
   1029e: 02100813     	li	a6, 0x21
   102a2: c118         	sw	a4, 0x0(a0)
   102a4: 0107e763     	bltu	a5, a6, 0x102b2 <gz_symbol+0xa2>
   102a8: 40d006b3     	neg	a3, a3
   102ac: 00d65633     	srl	a2, a2, a3
   102b0: c150         	sw	a2, 0x4(a0)
   102b2: 00958513     	addi	a0, a1, 0x9
   102b6: 8082         	ret
   102b8: 11800693     	li	a3, 0x118
   102bc: 04d67c63     	bgeu	a2, a3, 0x10314 <gz_symbol+0x104>
   102c0: f0060613     	addi	a2, a2, -0x100
   102c4: 0ff67613     	zext.b	a2, a2
   102c8: 000126b7     	lui	a3, 0x12
   102cc: e0068693     	addi	a3, a3, -0x200
   102d0: 9636         	add	a2, a2, a3
   102d2: 00064603     	lbu	a2, 0x0(a2)
   102d6: 0055d713     	srli	a4, a1, 0x5
   102da: 01f5f693     	andi	a3, a1, 0x1f
   102de: 8205         	srli	a2, a2, 0x1
   102e0: 070a         	slli	a4, a4, 0x2
   102e2: e689         	bnez	a3, 0x102ec <gz_symbol+0xdc>
   102e4: 00e507b3     	add	a5, a0, a4
   102e8: 0007a023     	sw	zero, 0x0(a5)
   102ec: 953a         	add	a0, a0, a4
   102ee: 4118         	lw	a4, 0x0(a0)
   102f0: 00d617b3     	sll	a5, a2, a3
   102f4: 8f5d         	or	a4, a4, a5
   102f6: 00768793     	addi	a5, a3, 0x7
   102fa: 02100813     	li	a6, 0x21
   102fe: c118         	sw	a4, 0x0(a0)
   10300: 0107e763     	bltu	a5, a6, 0x1030e <gz_symbol+0xfe>
   10304: 40d006b3     	neg	a3, a3
   10308: 00d65633     	srl	a2, a2, a3
   1030c: c150         	sw	a2, 0x4(a0)
   1030e: 00758513     	addi	a0, a1, 0x7
   10312: 8082         	ret
   10314: fa860613     	addi	a2, a2, -0x58
   10318: 0ff67613     	zext.b	a2, a2
   1031c: 000126b7     	lui	a3, 0x12
   10320: e0068693     	addi	a3, a3, -0x200
   10324: 9636         	add	a2, a2, a3
   10326: 00064603     	lbu	a2, 0x0(a2)
   1032a: 0055d713     	srli	a4, a1, 0x5
   1032e: 01f5f693     	andi	a3, a1, 0x1f
   10332: 070a         	slli	a4, a4, 0x2
   10334: e689         	bnez	a3, 0x1033e <gz_symbol+0x12e>
   10336: 00e507b3     	add	a5, a0, a4
   1033a: 0007a023     	sw	zero, 0x0(a5)
   1033e: 953a         	add	a0, a0, a4
   10340: 4118         	lw	a4, 0x0(a0)
   10342: 00d617b3     	sll	a5, a2, a3
   10346: 8f5d         	or	a4, a4, a5
   10348: 00868793     	addi	a5, a3, 0x8
   1034c: 02100813     	li	a6, 0x21
   10350: c118         	sw	a4, 0x0(a0)
   10352: 0107e763     	bltu	a5, a6, 0x10360 <gz_symbol+0x150>
   10356: 40d006b3     	neg	a3, a3
   1035a: 00d65633     	srl	a2, a2, a3
   1035e: c150         	sw	a2, 0x4(a0)
   10360: 00858513     	addi	a0, a1, 0x8
   10364: 8082         	ret

00010366 <gz_length>:
   10366: 1101         	addi	sp, sp, -0x20
   10368: ce06         	sw	ra, 0x1c(sp)
   1036a: cc22         	sw	s0, 0x18(sp)
   1036c: ca26         	sw	s1, 0x14(sp)
   1036e: c84a         	sw	s2, 0x10(sp)
   10370: c64e         	sw	s3, 0xc(sp)
   10372: 10200693     	li	a3, 0x102
   10376: 00d61663     	bne	a2, a3, 0x10382 <gz_length+0x1c>
   1037a: 11d00613     	li	a2, 0x11d
   1037e: 3d49         	jal	0x10210 <gz_symbol>
   10380: a049         	j	0x10402 <gz_length+0x9c>
   10382: ffd60913     	addi	s2, a2, -0x3
   10386: 46a1         	li	a3, 0x8
   10388: 00d97663     	bgeu	s2, a3, 0x10394 <gz_length+0x2e>
   1038c: 0fe60613     	addi	a2, a2, 0xfe
   10390: 3541         	jal	0x10210 <gz_symbol>
   10392: a885         	j	0x10402 <gz_length+0x9c>
   10394: 00195613     	srli	a2, s2, 0x1
   10398: 4985         	li	s3, 0x1
   1039a: 4485         	li	s1, 0x1
   1039c: 00d66963     	bltu	a2, a3, 0x103ae <gz_length+0x48>
   103a0: 4485         	li	s1, 0x1
   103a2: 461d         	li	a2, 0x7
   103a4: 0485         	addi	s1, s1, 0x1
   103a6: 009956b3     	srl	a3, s2, s1
   103aa: fed66de3     	bltu	a2, a3, 0x103a4 <gz_length+0x3e>
   103ae: 00249613     	slli	a2, s1, 0x2
   103b2: 009956b3     	srl	a3, s2, s1
   103b6: 9636         	add	a2, a2, a3
   103b8: 10160613     	addi	a2, a2, 0x101
   103bc: 842a         	mv	s0, a0
   103be: 3d89         	jal	0x10210 <gz_symbol>
   103c0: 009995b3     	sll	a1, s3, s1
   103c4: 15fd         	addi	a1, a1, -0x1
   103c6: 00555693     	srli	a3, a0, 0x5
   103ca: 01f57613     	andi	a2, a0, 0x1f
   103ce: 00b975b3     	and	a1, s2, a1
   103d2: 068a         	slli	a3, a3, 0x2
   103d4: e609         	bnez	a2, 0x103de <gz_length+0x78>
   103d6: 00d40733     	add	a4, s0, a3
   103da: 00072023     	sw	zero, 0x0(a4)
   103de: 9436         	add	s0, s0, a3
   103e0: 4014         	lw	a3, 0x0(s0)
   103e2: 00c59733     	sll	a4, a1, a2
   103e6: 8ed9         	or	a3, a3, a4
   103e8: 00960733     	add	a4, a2, s1
   103ec: 02100793     	li	a5, 0x21
   103f0: c014         	sw	a3, 0x0(s0)
   103f2: 00f76763     	bltu	a4, a5, 0x10400 <gz_length+0x9a>
   103f6: 40c00633     	neg	a2, a2
   103fa: 00c5d5b3     	srl	a1, a1, a2
   103fe: c04c         	sw	a1, 0x4(s0)
   10400: 9526         	add	a0, a0, s1
   10402: 40f2         	lw	ra, 0x1c(sp)
   10404: 4462         	lw	s0, 0x18(sp)
   10406: 44d2         	lw	s1, 0x14(sp)
   10408: 4942         	lw	s2, 0x10(sp)
   1040a: 49b2         	lw	s3, 0xc(sp)
   1040c: 6105         	addi	sp, sp, 0x20
   1040e: 8082         	ret

00010410 <gz_distance>:
   10410: fff60693     	addi	a3, a2, -0x1
   10414: 4611         	li	a2, 0x4
   10416: 04c6fa63     	bgeu	a3, a2, 0x1046a <gz_distance+0x5a>
   1041a: 0ff6f613     	zext.b	a2, a3
   1041e: 000126b7     	lui	a3, 0x12
   10422: e0068693     	addi	a3, a3, -0x200
   10426: 9636         	add	a2, a2, a3
   10428: 00064603     	lbu	a2, 0x0(a2)
   1042c: 0055d713     	srli	a4, a1, 0x5
   10430: 01f5f693     	andi	a3, a1, 0x1f
   10434: 820d         	srli	a2, a2, 0x3
   10436: 070a         	slli	a4, a4, 0x2
   10438: e689         	bnez	a3, 0x10442 <gz_distance+0x32>
   1043a: 00e507b3     	add	a5, a0, a4
   1043e: 0007a023     	sw	zero, 0x0(a5)
   10442: 953a         	add	a0, a0, a4
   10444: 4118         	lw	a4, 0x0(a0)
   10446: 00d617b3     	sll	a5, a2, a3
   1044a: 8f5d         	or	a4, a4, a5
   1044c: 00568793     	addi	a5, a3, 0x5
   10450: 02100813     	li	a6, 0x21
   10454: c118         	sw	a4, 0x0(a0)
   10456: 0107e763     	bltu	a5, a6, 0x10464 <gz_distance+0x54>
   1045a: 40d006b3     	neg	a3, a3
   1045e: 00d65633     	srl	a2, a2, a3
   10462: c150         	sw	a2, 0x4(a0)
   10464: 00558513     	addi	a0, a1, 0x5
   10468: 8082         	ret
   1046a: 0016d713     	srli	a4, a3, 0x1
   1046e: 00c76a63     	bltu	a4, a2, 0x10482 <gz_distance+0x72>
   10472: 4605         	li	a2, 0x1
   10474: 470d         	li	a4, 0x3
   10476: 0605         	addi	a2, a2, 0x1
   10478: 00c6d7b3     	srl	a5, a3, a2
   1047c: fef76de3     	bltu	a4, a5, 0x10476 <gz_distance+0x66>
   10480: a011         	j	0x10484 <gz_distance+0x74>
   10482: 4605         	li	a2, 0x1
   10484: 00161713     	slli	a4, a2, 0x1
   10488: 00c6d7b3     	srl	a5, a3, a2
   1048c: 973e         	add	a4, a4, a5
   1048e: 0ff77713     	zext.b	a4, a4
   10492: 000127b7     	lui	a5, 0x12
   10496: e0078793     	addi	a5, a5, -0x200
   1049a: 973e         	add	a4, a4, a5
   1049c: 00074703     	lbu	a4, 0x0(a4)
   104a0: 0055d813     	srli	a6, a1, 0x5
   104a4: 01f5f793     	andi	a5, a1, 0x1f
   104a8: 830d         	srli	a4, a4, 0x3
   104aa: 080a         	slli	a6, a6, 0x2
   104ac: e789         	bnez	a5, 0x104b6 <gz_distance+0xa6>
   104ae: 010508b3     	add	a7, a0, a6
   104b2: 0008a023     	sw	zero, 0x0(a7)
   104b6: 982a         	add	a6, a6, a0
   104b8: 00082883     	lw	a7, 0x0(a6)
   104bc: 00f712b3     	sll	t0, a4, a5
   104c0: 0058e8b3     	or	a7, a7, t0
   104c4: 00578293     	addi	t0, a5, 0x5
   104c8: 02100313     	li	t1, 0x21
   104cc: 01182023     	sw	a7, 0x0(a6)
   104d0: 0062e863     	bltu	t0, t1, 0x104e0 <gz_distance+0xd0>
   104d4: 40f007b3     	neg	a5, a5
   104d8: 00f75733     	srl	a4, a4, a5
   104dc: 00e82223     	sw	a4, 0x4(a6)
   104e0: 4705         	li	a4, 0x1
   104e2: 00c71733     	sll	a4, a4, a2
   104e6: 0595         	addi	a1, a1, 0x5
   104e8: fff70793     	addi	a5, a4, -0x1
   104ec: 0055d813     	srli	a6, a1, 0x5
   104f0: 01f5f713     	andi	a4, a1, 0x1f
   104f4: 8efd         	and	a3, a3, a5
   104f6: 00281793     	slli	a5, a6, 0x2
   104fa: e709         	bnez	a4, 0x10504 <gz_distance+0xf4>
   104fc: 00f50833     	add	a6, a0, a5
   10500: 00082023     	sw	zero, 0x0(a6)
   10504: 953e         	add	a0, a0, a5
   10506: 411c         	lw	a5, 0x0(a0)
   10508: 00e69833     	sll	a6, a3, a4
   1050c: 0107e7b3     	or	a5, a5, a6
   10510: 00c70833     	add	a6, a4, a2
   10514: 02100893     	li	a7, 0x21
   10518: c11c         	sw	a5, 0x0(a0)
   1051a: 01186763     	bltu	a6, a7, 0x10528 <gz_distance+0x118>
   1051e: 40e00733     	neg	a4, a4
   10522: 00e6d6b3     	srl	a3, a3, a4
   10526: c154         	sw	a3, 0x4(a0)
   10528: 00c58533     	add	a0, a1, a2
   1052c: 8082         	ret

0001052e <gz_match>:
   1052e: 02d5fd63     	bgeu	a1, a3, 0x10568 <gz_match+0x3a>
   10532: 4801         	li	a6, 0x0
   10534: 00b50733     	add	a4, a0, a1
   10538: 962a         	add	a2, a2, a0
   1053a: 0585         	addi	a1, a1, 0x1
   1053c: 10100793     	li	a5, 0x101
   10540: 8542         	mv	a0, a6
   10542: 983a         	add	a6, a6, a4
   10544: 00a608b3     	add	a7, a2, a0
   10548: 00084803     	lbu	a6, 0x0(a6)
   1054c: 0008c883     	lbu	a7, 0x0(a7)
   10550: 01181b63     	bne	a6, a7, 0x10566 <gz_match+0x38>
   10554: 00150813     	addi	a6, a0, 0x1
   10558: 0107e663     	bltu	a5, a6, 0x10564 <gz_match+0x36>
   1055c: 00a588b3     	add	a7, a1, a0
   10560: fed8e0e3     	bltu	a7, a3, 0x10540 <gz_match+0x12>
   10564: 0505         	addi	a0, a0, 0x1
   10566: 8082         	ret
   10568: 4501         	li	a0, 0x0
   1056a: 8082         	ret

0001056c <gz_block>:
   1056c: 7139         	addi	sp, sp, -0x40
   1056e: de06         	sw	ra, 0x3c(sp)
   10570: dc22         	sw	s0, 0x38(sp)
   10572: da26         	sw	s1, 0x34(sp)
   10574: d84a         	sw	s2, 0x30(sp)
   10576: d64e         	sw	s3, 0x2c(sp)
   10578: d452         	sw	s4, 0x28(sp)
   1057a: d256         	sw	s5, 0x24(sp)
   1057c: d05a         	sw	s6, 0x20(sp)
   1057e: ce5e         	sw	s7, 0x1c(sp)
   10580: cc62         	sw	s8, 0x18(sp)
   10582: ca66         	sw	s9, 0x14(sp)
   10584: c86a         	sw	s10, 0x10(sp)
   10586: c66e         	sw	s11, 0xc(sp)
   10588: 84b6         	mv	s1, a3
   1058a: 8432         	mv	s0, a2
   1058c: 892e         	mv	s2, a1
   1058e: 89aa         	mv	s3, a0
   10590: 4501         	li	a0, 0x0
   10592: 3fd00593     	li	a1, 0x3fd
   10596: 00251613     	slli	a2, a0, 0x2
   1059a: 0511         	addi	a0, a0, 0x4
   1059c: 9626         	add	a2, a2, s1
   1059e: 00062023     	sw	zero, 0x0(a2)
   105a2: 00062223     	sw	zero, 0x4(a2)
   105a6: 00062423     	sw	zero, 0x8(a2)
   105aa: 00062623     	sw	zero, 0xc(a2)
   105ae: feb544e3     	blt	a0, a1, 0x10596 <gz_block+0x2a>
   105b2: 4408         	lw	a0, 0x8(s0)
   105b4: 000305b7     	lui	a1, 0x30
   105b8: 8d4d         	or	a0, a0, a1
   105ba: c408         	sw	a0, 0x8(s0)
   105bc: 28090a63     	beqz	s2, 0x10850 <gz_block+0x2e4>
   105c0: 4b81         	li	s7, 0x0
   105c2: 05300593     	li	a1, 0x53
   105c6: 0fb00a93     	li	s5, 0xfb
   105ca: 4b7d         	li	s6, 0x1f
   105cc: 4c0d         	li	s8, 0x3
   105ce: 4c9d         	li	s9, 0x7
   105d0: 10100d93     	li	s11, 0x101
   105d4: a809         	j	0x105e6 <gz_block+0x7a>
   105d6: 00054603     	lbu	a2, 0x0(a0)
   105da: 0b85         	addi	s7, s7, 0x1
   105dc: 8522         	mv	a0, s0
   105de: 390d         	jal	0x10210 <gz_symbol>
   105e0: 85aa         	mv	a1, a0
   105e2: 272bf963     	bgeu	s7, s2, 0x10854 <gz_block+0x2e8>
   105e6: 002b8613     	addi	a2, s7, 0x2
   105ea: 01798533     	add	a0, s3, s7
   105ee: ff2674e3     	bgeu	a2, s2, 0x105d6 <gz_block+0x6a>
   105f2: 00054603     	lbu	a2, 0x0(a0)
   105f6: 00154683     	lbu	a3, 0x1(a0)
   105fa: 00254703     	lbu	a4, 0x2(a0)
   105fe: 03560633     	mul	a2, a2, s5
   10602: 036686b3     	mul	a3, a3, s6
   10606: 96ba         	add	a3, a3, a4
   10608: 9636         	add	a2, a2, a3
   1060a: 3ff67613     	andi	a2, a2, 0x3ff
   1060e: 060a         	slli	a2, a2, 0x2
   10610: 00c486b3     	add	a3, s1, a2
   10614: 0006ad03     	lw	s10, 0x0(a3)
   10618: 001b8613     	addi	a2, s7, 0x1
   1061c: c290         	sw	a2, 0x0(a3)
   1061e: fa0d0ce3     	beqz	s10, 0x105d6 <gz_block+0x6a>
   10622: 4701         	li	a4, 0x0
   10624: 013d06b3     	add	a3, s10, s3
   10628: 16fd         	addi	a3, a3, -0x1
   1062a: 8a3a         	mv	s4, a4
   1062c: 972a         	add	a4, a4, a0
   1062e: 014687b3     	add	a5, a3, s4
   10632: 00074703     	lbu	a4, 0x0(a4)
   10636: 0007c783     	lbu	a5, 0x0(a5)
   1063a: 00f71b63     	bne	a4, a5, 0x10650 <gz_block+0xe4>
   1063e: 001a0713     	addi	a4, s4, 0x1
   10642: 00ede663     	bltu	s11, a4, 0x1064e <gz_block+0xe2>
   10646: 014607b3     	add	a5, a2, s4
   1064a: ff27e0e3     	bltu	a5, s2, 0x1062a <gz_block+0xbe>
   1064e: 0a05         	addi	s4, s4, 0x1
   10650: 4609         	li	a2, 0x2
   10652: f94672e3     	bgeu	a2, s4, 0x105d6 <gz_block+0x6a>
   10656: 10200513     	li	a0, 0x102
   1065a: 0aaa1263     	bne	s4, a0, 0x106fe <gz_block+0x192>
   1065e: 0055d613     	srli	a2, a1, 0x5
   10662: 01f5f513     	andi	a0, a1, 0x1f
   10666: 060a         	slli	a2, a2, 0x2
   10668: e509         	bnez	a0, 0x10672 <gz_block+0x106>
   1066a: 00c406b3     	add	a3, s0, a2
   1066e: 0006a023     	sw	zero, 0x0(a3)
   10672: 9622         	add	a2, a2, s0
   10674: 4214         	lw	a3, 0x0(a2)
   10676: 0a300793     	li	a5, 0xa3
   1067a: 00a79733     	sll	a4, a5, a0
   1067e: 8ed9         	or	a3, a3, a4
   10680: 00850713     	addi	a4, a0, 0x8
   10684: c214         	sw	a3, 0x0(a2)
   10686: 02100693     	li	a3, 0x21
   1068a: 00d76763     	bltu	a4, a3, 0x10698 <gz_block+0x12c>
   1068e: 40a00533     	neg	a0, a0
   10692: 00a7d533     	srl	a0, a5, a0
   10696: c248         	sw	a0, 0x4(a2)
   10698: 00858513     	addi	a0, a1, 0x8
   1069c: 41ab8633     	sub	a2, s7, s10
   106a0: 00555713     	srli	a4, a0, 0x5
   106a4: 01f57693     	andi	a3, a0, 0x1f
   106a8: 00550593     	addi	a1, a0, 0x5
   106ac: 4791         	li	a5, 0x4
   106ae: 0ef67563     	bgeu	a2, a5, 0x10798 <gz_block+0x22c>
   106b2: 0ff67513     	zext.b	a0, a2
   106b6: 00012637     	lui	a2, 0x12
   106ba: e0060613     	addi	a2, a2, -0x200
   106be: 9532         	add	a0, a0, a2
   106c0: 00054603     	lbu	a2, 0x0(a0)
   106c4: 00271513     	slli	a0, a4, 0x2
   106c8: e689         	bnez	a3, 0x106d2 <gz_block+0x166>
   106ca: 00a40733     	add	a4, s0, a0
   106ce: 00072023     	sw	zero, 0x0(a4)
   106d2: 9522         	add	a0, a0, s0
   106d4: 4118         	lw	a4, 0x0(a0)
   106d6: 820d         	srli	a2, a2, 0x3
   106d8: 00d617b3     	sll	a5, a2, a3
   106dc: 8f5d         	or	a4, a4, a5
   106de: 00568793     	addi	a5, a3, 0x5
   106e2: c118         	sw	a4, 0x0(a0)
   106e4: 02100713     	li	a4, 0x21
   106e8: 00e7e763     	bltu	a5, a4, 0x106f6 <gz_block+0x18a>
   106ec: 40d006b3     	neg	a3, a3
   106f0: 00d65633     	srl	a2, a2, a3
   106f4: c150         	sw	a2, 0x4(a0)
   106f6: 9bd2         	add	s7, s7, s4
   106f8: ef2be7e3     	bltu	s7, s2, 0x105e6 <gz_block+0x7a>
   106fc: aaa1         	j	0x10854 <gz_block+0x2e8>
   106fe: ffda0b13     	addi	s6, s4, -0x3
   10702: 4621         	li	a2, 0x8
   10704: 00cb7763     	bgeu	s6, a2, 0x10712 <gz_block+0x1a6>
   10708: 0fea0613     	addi	a2, s4, 0xfe
   1070c: 8522         	mv	a0, s0
   1070e: 3609         	jal	0x10210 <gz_symbol>
   10710: a885         	j	0x10780 <gz_block+0x214>
   10712: 4a85         	li	s5, 0x1
   10714: 001b5513     	srli	a0, s6, 0x1
   10718: 00c56763     	bltu	a0, a2, 0x10726 <gz_block+0x1ba>
   1071c: 0a85         	addi	s5, s5, 0x1
   1071e: 015b5533     	srl	a0, s6, s5
   10722: feacede3     	bltu	s9, a0, 0x1071c <gz_block+0x1b0>
   10726: 002a9513     	slli	a0, s5, 0x2
   1072a: 015b5633     	srl	a2, s6, s5
   1072e: 9532         	add	a0, a0, a2
   10730: 10150613     	addi	a2, a0, 0x101
   10734: 8522         	mv	a0, s0
   10736: 3ce9         	jal	0x10210 <gz_symbol>
   10738: 00555613     	srli	a2, a0, 0x5
   1073c: 01f57593     	andi	a1, a0, 0x1f
   10740: 060a         	slli	a2, a2, 0x2
   10742: e589         	bnez	a1, 0x1074c <gz_block+0x1e0>
   10744: 00c406b3     	add	a3, s0, a2
   10748: 0006a023     	sw	zero, 0x0(a3)
   1074c: 9622         	add	a2, a2, s0
   1074e: 4685         	li	a3, 0x1
   10750: 015696b3     	sll	a3, a3, s5
   10754: 4218         	lw	a4, 0x0(a2)
   10756: 16fd         	addi	a3, a3, -0x1
   10758: 00db76b3     	and	a3, s6, a3
   1075c: 00b697b3     	sll	a5, a3, a1
   10760: 8f5d         	or	a4, a4, a5
   10762: 015587b3     	add	a5, a1, s5
   10766: c218         	sw	a4, 0x0(a2)
   10768: 02100713     	li	a4, 0x21
   1076c: 00e7e763     	bltu	a5, a4, 0x1077a <gz_block+0x20e>
   10770: 40b005b3     	neg	a1, a1
   10774: 00b6d5b3     	srl	a1, a3, a1
   10778: c24c         	sw	a1, 0x4(a2)
   1077a: 9556         	add	a0, a0, s5
   1077c: 0fb00a93     	li	s5, 0xfb
   10780: 4b7d         	li	s6, 0x1f
   10782: 41ab8633     	sub	a2, s7, s10
   10786: 00555713     	srli	a4, a0, 0x5
   1078a: 01f57693     	andi	a3, a0, 0x1f
   1078e: 00550593     	addi	a1, a0, 0x5
   10792: 4791         	li	a5, 0x4
   10794: f0f66fe3     	bltu	a2, a5, 0x106b2 <gz_block+0x146>
   10798: 00165513     	srli	a0, a2, 0x1
   1079c: 00f56963     	bltu	a0, a5, 0x107ae <gz_block+0x242>
   107a0: 4505         	li	a0, 0x1
   107a2: 0505         	addi	a0, a0, 0x1
   107a4: 00a657b3     	srl	a5, a2, a0
   107a8: fefc6de3     	bltu	s8, a5, 0x107a2 <gz_block+0x236>
   107ac: a011         	j	0x107b0 <gz_block+0x244>
   107ae: 4505         	li	a0, 0x1
   107b0: 00151793     	slli	a5, a0, 0x1
   107b4: 00a65833     	srl	a6, a2, a0
   107b8: 97c2         	add	a5, a5, a6
   107ba: 0ff7f793     	zext.b	a5, a5
   107be: 00012837     	lui	a6, 0x12
   107c2: e0080813     	addi	a6, a6, -0x200
   107c6: 97c2         	add	a5, a5, a6
   107c8: 0007c783     	lbu	a5, 0x0(a5)
   107cc: 070a         	slli	a4, a4, 0x2
   107ce: e689         	bnez	a3, 0x107d8 <gz_block+0x26c>
   107d0: 00e40833     	add	a6, s0, a4
   107d4: 00082023     	sw	zero, 0x0(a6)
   107d8: 9722         	add	a4, a4, s0
   107da: 00072803     	lw	a6, 0x0(a4)
   107de: 838d         	srli	a5, a5, 0x3
   107e0: 00d798b3     	sll	a7, a5, a3
   107e4: 01186833     	or	a6, a6, a7
   107e8: 00568893     	addi	a7, a3, 0x5
   107ec: 01072023     	sw	a6, 0x0(a4)
   107f0: 02100813     	li	a6, 0x21
   107f4: 0108e763     	bltu	a7, a6, 0x10802 <gz_block+0x296>
   107f8: 40d006b3     	neg	a3, a3
   107fc: 00d7d6b3     	srl	a3, a5, a3
   10800: c354         	sw	a3, 0x4(a4)
   10802: 0055d713     	srli	a4, a1, 0x5
   10806: 01f5f693     	andi	a3, a1, 0x1f
   1080a: 070a         	slli	a4, a4, 0x2
   1080c: e689         	bnez	a3, 0x10816 <gz_block+0x2aa>
   1080e: 00e407b3     	add	a5, s0, a4
   10812: 0007a023     	sw	zero, 0x0(a5)
   10816: 9722         	add	a4, a4, s0
   10818: 4785         	li	a5, 0x1
   1081a: 00a797b3     	sll	a5, a5, a0
   1081e: 00072803     	lw	a6, 0x0(a4)
   10822: 17fd         	addi	a5, a5, -0x1
   10824: 8e7d         	and	a2, a2, a5
   10826: 00d617b3     	sll	a5, a2, a3
   1082a: 00f867b3     	or	a5, a6, a5
   1082e: 00a68833     	add	a6, a3, a0
   10832: c31c         	sw	a5, 0x0(a4)
   10834: 02100793     	li	a5, 0x21
   10838: 00f86763     	bltu	a6, a5, 0x10846 <gz_block+0x2da>
   1083c: 40d006b3     	neg	a3, a3
   10840: 00d65633     	srl	a2, a2, a3
   10844: c350         	sw	a2, 0x4(a4)
   10846: 95aa         	add	a1, a1, a0
   10848: 9bd2         	add	s7, s7, s4
   1084a: d92beee3     	bltu	s7, s2, 0x105e6 <gz_block+0x7a>
   1084e: a019         	j	0x10854 <gz_block+0x2e8>
   10850: 05300593     	li	a1, 0x53
   10854: 10000613     	li	a2, 0x100
   10858: 8522         	mv	a0, s0
   1085a: 3a5d         	jal	0x10210 <gz_symbol>
   1085c: 50f2         	lw	ra, 0x3c(sp)
   1085e: 5462         	lw	s0, 0x38(sp)
   10860: 54d2         	lw	s1, 0x34(sp)
   10862: 5942         	lw	s2, 0x30(sp)
   10864: 59b2         	lw	s3, 0x2c(sp)
   10866: 5a22         	lw	s4, 0x28(sp)
   10868: 5a92         	lw	s5, 0x24(sp)
   1086a: 5b02         	lw	s6, 0x20(sp)
   1086c: 4bf2         	lw	s7, 0x1c(sp)
   1086e: 4c62         	lw	s8, 0x18(sp)
   10870: 4cd2         	lw	s9, 0x14(sp)
   10872: 4d42         	lw	s10, 0x10(sp)
   10874: 4db2         	lw	s11, 0xc(sp)
   10876: 6121         	addi	sp, sp, 0x40
   10878: 8082         	ret

0001087a <gz_encode>:
   1087a: 1101         	addi	sp, sp, -0x20
   1087c: ce06         	sw	ra, 0x1c(sp)
   1087e: cc22         	sw	s0, 0x18(sp)
   10880: ca26         	sw	s1, 0x14(sp)
   10882: c84a         	sw	s2, 0x10(sp)
   10884: c64e         	sw	s3, 0xc(sp)
   10886: c452         	sw	s4, 0x8(sp)
   10888: c256         	sw	s5, 0x4(sp)
   1088a: 84ae         	mv	s1, a1
   1088c: 6585         	lui	a1, 0x1
   1088e: 0095f463     	bgeu	a1, s1, 0x10896 <gz_encode+0x1c>
   10892: 4501         	li	a0, 0x0
   10894: aa09         	j	0x109a6 <gz_encode+0x12c>
   10896: 8432         	mv	s0, a2
   10898: 000895b7     	lui	a1, 0x89
   1089c: 6641         	lui	a2, 0x10
   1089e: b1f58593     	addi	a1, a1, -0x4e1
   108a2: f0060a93     	addi	s5, a2, -0x100
   108a6: c00c         	sw	a1, 0x0(s0)
   108a8: 00042223     	sw	zero, 0x4(s0)
   108ac: 01542423     	sw	s5, 0x8(s0)
   108b0: 892a         	mv	s2, a0
   108b2: 85a6         	mv	a1, s1
   108b4: 8622         	mv	a2, s0
   108b6: 89b6         	mv	s3, a3
   108b8: 3955         	jal	0x1056c <gz_block>
   108ba: 00750a13     	addi	s4, a0, 0x7
   108be: 854a         	mv	a0, s2
   108c0: 85a6         	mv	a1, s1
   108c2: 864e         	mv	a2, s3
   108c4: f44ff0ef     	jal	0x10008 <gz_crc>
   108c8: 0ffa8613     	addi	a2, s5, 0xff
   108cc: 005a5713     	srli	a4, s4, 0x5
   108d0: 018a7693     	andi	a3, s4, 0x18
   108d4: 8e69         	and	a2, a2, a0
   108d6: 070a         	slli	a4, a4, 0x2
   108d8: e689         	bnez	a3, 0x108e2 <gz_encode+0x68>
   108da: 00e405b3     	add	a1, s0, a4
   108de: 0005a023     	sw	zero, 0x0(a1)
   108e2: 9722         	add	a4, a4, s0
   108e4: 430c         	lw	a1, 0x0(a4)
   108e6: 00d617b3     	sll	a5, a2, a3
   108ea: 8ddd         	or	a1, a1, a5
   108ec: 01068793     	addi	a5, a3, 0x10
   108f0: 02100813     	li	a6, 0x21
   108f4: c30c         	sw	a1, 0x0(a4)
   108f6: ff8a7593     	andi	a1, s4, -0x8
   108fa: 0107e763     	bltu	a5, a6, 0x10908 <gz_encode+0x8e>
   108fe: 40d006b3     	neg	a3, a3
   10902: 00d65633     	srl	a2, a2, a3
   10906: c350         	sw	a2, 0x4(a4)
   10908: 01058613     	addi	a2, a1, 0x10
   1090c: 00565693     	srli	a3, a2, 0x5
   10910: 8a7d         	andi	a2, a2, 0x1f
   10912: 8141         	srli	a0, a0, 0x10
   10914: 068a         	slli	a3, a3, 0x2
   10916: e609         	bnez	a2, 0x10920 <gz_encode+0xa6>
   10918: 00d40733     	add	a4, s0, a3
   1091c: 00072023     	sw	zero, 0x0(a4)
   10920: 96a2         	add	a3, a3, s0
   10922: 4298         	lw	a4, 0x0(a3)
   10924: 00c517b3     	sll	a5, a0, a2
   10928: 8f5d         	or	a4, a4, a5
   1092a: 01060793     	addi	a5, a2, 0x10
   1092e: 02100813     	li	a6, 0x21
   10932: c298         	sw	a4, 0x0(a3)
   10934: 0107e763     	bltu	a5, a6, 0x10942 <gz_encode+0xc8>
   10938: 40c00633     	neg	a2, a2
   1093c: 00c55533     	srl	a0, a0, a2
   10940: c2c8         	sw	a0, 0x4(a3)
   10942: 02058513     	addi	a0, a1, 0x20
   10946: 00555613     	srli	a2, a0, 0x5
   1094a: 897d         	andi	a0, a0, 0x1f
   1094c: 060a         	slli	a2, a2, 0x2
   1094e: e509         	bnez	a0, 0x10958 <gz_encode+0xde>
   10950: 00c406b3     	add	a3, s0, a2
   10954: 0006a023     	sw	zero, 0x0(a3)
   10958: 9622         	add	a2, a2, s0
   1095a: 4214         	lw	a3, 0x0(a2)
   1095c: 00a49733     	sll	a4, s1, a0
   10960: 8ed9         	or	a3, a3, a4
   10962: 01050713     	addi	a4, a0, 0x10
   10966: 02100793     	li	a5, 0x21
   1096a: c214         	sw	a3, 0x0(a2)
   1096c: 00f76763     	bltu	a4, a5, 0x1097a <gz_encode+0x100>
   10970: 40a00533     	neg	a0, a0
   10974: 00a4d533     	srl	a0, s1, a0
   10978: c248         	sw	a0, 0x4(a2)
   1097a: 03058613     	addi	a2, a1, 0x30
   1097e: 00565513     	srli	a0, a2, 0x5
   10982: 8a7d         	andi	a2, a2, 0x1f
   10984: 050a         	slli	a0, a0, 0x2
   10986: e609         	bnez	a2, 0x10990 <gz_encode+0x116>
   10988: 00a406b3     	add	a3, s0, a0
   1098c: 0006a023     	sw	zero, 0x0(a3)
   10990: 0641         	addi	a2, a2, 0x10
   10992: 02100693     	li	a3, 0x21
   10996: 00d66563     	bltu	a2, a3, 0x109a0 <gz_encode+0x126>
   1099a: 9522         	add	a0, a0, s0
   1099c: 00052223     	sw	zero, 0x4(a0)
   109a0: 04058513     	addi	a0, a1, 0x40
   109a4: 810d         	srli	a0, a0, 0x3
   109a6: 40f2         	lw	ra, 0x1c(sp)
   109a8: 4462         	lw	s0, 0x18(sp)
   109aa: 44d2         	lw	s1, 0x14(sp)
   109ac: 4942         	lw	s2, 0x10(sp)
   109ae: 49b2         	lw	s3, 0xc(sp)
   109b0: 4a22         	lw	s4, 0x8(sp)
   109b2: 4a92         	lw	s5, 0x4(sp)
   109b4: 6105         	addi	sp, sp, 0x20
   109b6: 8082         	ret

000109b8 <gz_get>:
   109b8: 0055d693     	srli	a3, a1, 0x5
   109bc: 068a         	slli	a3, a3, 0x2
   109be: 96aa         	add	a3, a3, a0
   109c0: 4288         	lw	a0, 0x0(a3)
   109c2: 01f5f713     	andi	a4, a1, 0x1f
   109c6: 00c707b3     	add	a5, a4, a2
   109ca: 02100813     	li	a6, 0x21
   109ce: 00b55533     	srl	a0, a0, a1
   109d2: 0107e863     	bltu	a5, a6, 0x109e2 <gz_get+0x2a>
   109d6: 42cc         	lw	a1, 0x4(a3)
   109d8: 40e006b3     	neg	a3, a4
   109dc: 00d595b3     	sll	a1, a1, a3
   109e0: 8d4d         	or	a0, a0, a1
   109e2: 4585         	li	a1, 0x1
   109e4: 00c595b3     	sll	a1, a1, a2
   109e8: 15fd         	addi	a1, a1, -0x1
   109ea: 8d6d         	and	a0, a0, a1
   109ec: 8082         	ret

000109ee <gz_read_length>:
   109ee: 11d00693     	li	a3, 0x11d
   109f2: 00d61563     	bne	a2, a3, 0x109fc <gz_read_length+0xe>
   109f6: 10200513     	li	a0, 0x102
   109fa: 8082         	ret
   109fc: 10900693     	li	a3, 0x109
   10a00: 00d67563     	bgeu	a2, a3, 0x10a0a <gz_read_length+0x1c>
   10a04: f0260513     	addi	a0, a2, -0xfe
   10a08: 8082         	ret
   10a0a: 0055d693     	srli	a3, a1, 0x5
   10a0e: 068a         	slli	a3, a3, 0x2
   10a10: eff60613     	addi	a2, a2, -0x101
   10a14: 96aa         	add	a3, a3, a0
   10a16: 00265513     	srli	a0, a2, 0x2
   10a1a: 429c         	lw	a5, 0x0(a3)
   10a1c: 157d         	addi	a0, a0, -0x1
   10a1e: 8a0d         	andi	a2, a2, 0x3
   10a20: 00460813     	addi	a6, a2, 0x4
   10a24: 01f5f713     	andi	a4, a1, 0x1f
   10a28: 00a708b3     	add	a7, a4, a0
   10a2c: 02100293     	li	t0, 0x21
   10a30: 00b7d633     	srl	a2, a5, a1
   10a34: 00a815b3     	sll	a1, a6, a0
   10a38: 0058e863     	bltu	a7, t0, 0x10a48 <gz_read_length+0x5a>
   10a3c: 42d4         	lw	a3, 0x4(a3)
   10a3e: 40e00733     	neg	a4, a4
   10a42: 00e696b3     	sll	a3, a3, a4
   10a46: 8e55         	or	a2, a2, a3
   10a48: 4685         	li	a3, 0x1
   10a4a: 00a69533     	sll	a0, a3, a0
   10a4e: 157d         	addi	a0, a0, -0x1
   10a50: 8d71         	and	a0, a0, a2
   10a52: 952e         	add	a0, a0, a1
   10a54: 050d         	addi	a0, a0, 0x3
   10a56: 8082         	ret

00010a58 <gz_unpack>:
   10a58: 7179         	addi	sp, sp, -0x30
   10a5a: d622         	sw	s0, 0x2c(sp)
   10a5c: d426         	sw	s1, 0x28(sp)
   10a5e: d24a         	sw	s2, 0x24(sp)
   10a60: d04e         	sw	s3, 0x20(sp)
   10a62: ce52         	sw	s4, 0x1c(sp)
   10a64: cc56         	sw	s5, 0x18(sp)
   10a66: ca5a         	sw	s6, 0x14(sp)
   10a68: c85e         	sw	s7, 0x10(sp)
   10a6a: c662         	sw	s8, 0xc(sp)
   10a6c: c466         	sw	s9, 0x8(sp)
   10a6e: 05400713     	li	a4, 0x54
   10a72: 20e5eb63     	bltu	a1, a4, 0x10c88 <gz_unpack+0x230>
   10a76: 4701         	li	a4, 0x0
   10a78: 05300913     	li	s2, 0x53
   10a7c: 200007b7     	lui	a5, 0x20000
   10a80: 17fd         	addi	a5, a5, -0x1
   10a82: 00012837     	lui	a6, 0x12
   10a86: f8080813     	addi	a6, a6, -0x80
   10a8a: 10000893     	li	a7, 0x100
   10a8e: 11d00293     	li	t0, 0x11d
   10a92: 0ff00313     	li	t1, 0xff
   10a96: 10100393     	li	t2, 0x101
   10a9a: 02100e13     	li	t3, 0x21
   10a9e: 00012eb7     	lui	t4, 0x12
   10aa2: e00e8e93     	addi	t4, t4, -0x200
   10aa6: 4f75         	li	t5, 0x1d
   10aa8: 4f91         	li	t6, 0x4
   10aaa: 4405         	li	s0, 0x1
   10aac: 10900493     	li	s1, 0x109
   10ab0: a019         	j	0x10ab6 <gz_unpack+0x5e>
   10ab2: 1cb97b63     	bgeu	s2, a1, 0x10c88 <gz_unpack+0x230>
   10ab6: 00395993     	srli	s3, s2, 0x3
   10aba: 99aa         	add	s3, s3, a0
   10abc: 0019ca03     	lbu	s4, 0x1(s3)
   10ac0: 0009c983     	lbu	s3, 0x0(s3)
   10ac4: 0a22         	slli	s4, s4, 0x8
   10ac6: 013a69b3     	or	s3, s4, s3
   10aca: 00797a13     	andi	s4, s2, 0x7
   10ace: 0149d9b3     	srl	s3, s3, s4
   10ad2: 1ff9f993     	andi	s3, s3, 0x1ff
   10ad6: 0986         	slli	s3, s3, 0x1
   10ad8: 99c2         	add	s3, s3, a6
   10ada: 0009d983     	lhu	s3, 0x0(s3)
   10ade: 00c9da93     	srli	s5, s3, 0xc
   10ae2: 1ff9fa13     	andi	s4, s3, 0x1ff
   10ae6: 9956         	add	s2, s2, s5
   10ae8: 1b1a0d63     	beq	s4, a7, 0x10ca2 <gz_unpack+0x24a>
   10aec: 1942ee63     	bltu	t0, s4, 0x10c88 <gz_unpack+0x230>
   10af0: 03436063     	bltu	t1, s4, 0x10b10 <gz_unpack+0xb8>
   10af4: 18d77a63     	bgeu	a4, a3, 0x10c88 <gz_unpack+0x230>
   10af8: 00377a93     	andi	s5, a4, 0x3
   10afc: 00f779b3     	and	s3, a4, a5
   10b00: 99b2         	add	s3, s3, a2
   10b02: 000a9463     	bnez	s5, 0x10b0a <gz_unpack+0xb2>
   10b06: 0009a023     	sw	zero, 0x0(s3)
   10b0a: 01498023     	sb	s4, 0x0(s3)
   10b0e: 0705         	addi	a4, a4, 0x1
   10b10: fa7a61e3     	bltu	s4, t2, 0x10ab2 <gz_unpack+0x5a>
   10b14: effa0a93     	addi	s5, s4, -0x101
   10b18: 005a1563     	bne	s4, t0, 0x10b22 <gz_unpack+0xca>
   10b1c: 10200993     	li	s3, 0x102
   10b20: a8a1         	j	0x10b78 <gz_unpack+0x120>
   10b22: 009a7563     	bgeu	s4, s1, 0x10b2c <gz_unpack+0xd4>
   10b26: f02a0993     	addi	s3, s4, -0xfe
   10b2a: a0b9         	j	0x10b78 <gz_unpack+0x120>
   10b2c: 00595993     	srli	s3, s2, 0x5
   10b30: 098a         	slli	s3, s3, 0x2
   10b32: 01350bb3     	add	s7, a0, s3
   10b36: 000bab03     	lw	s6, 0x0(s7)
   10b3a: 002ad993     	srli	s3, s5, 0x2
   10b3e: 19fd         	addi	s3, s3, -0x1
   10b40: 01f97c13     	andi	s8, s2, 0x1f
   10b44: 013c0cb3     	add	s9, s8, s3
   10b48: 012b5b33     	srl	s6, s6, s2
   10b4c: 01ccea63     	bltu	s9, t3, 0x10b60 <gz_unpack+0x108>
   10b50: 004bab83     	lw	s7, 0x4(s7)
   10b54: 41800c33     	neg	s8, s8
   10b58: 018b9bb3     	sll	s7, s7, s8
   10b5c: 017b6b33     	or	s6, s6, s7
   10b60: 003afb93     	andi	s7, s5, 0x3
   10b64: 01341c33     	sll	s8, s0, s3
   10b68: 0b91         	addi	s7, s7, 0x4
   10b6a: 1c7d         	addi	s8, s8, -0x1
   10b6c: 013b99b3     	sll	s3, s7, s3
   10b70: 018b7b33     	and	s6, s6, s8
   10b74: 99da         	add	s3, s3, s6
   10b76: 098d         	addi	s3, s3, 0x3
   10b78: ef7a0a13     	addi	s4, s4, -0x109
   10b7c: 014a3a13     	sltiu	s4, s4, 0x14
   10b80: 002ada93     	srli	s5, s5, 0x2
   10b84: 1afd         	addi	s5, s5, -0x1
   10b86: 41400a33     	neg	s4, s4
   10b8a: 015a7a33     	and	s4, s4, s5
   10b8e: 9952         	add	s2, s2, s4
   10b90: 00595a13     	srli	s4, s2, 0x5
   10b94: 0a0a         	slli	s4, s4, 0x2
   10b96: 01450ab3     	add	s5, a0, s4
   10b9a: 000aaa03     	lw	s4, 0x0(s5)
   10b9e: 01f97b13     	andi	s6, s2, 0x1f
   10ba2: 005b0b93     	addi	s7, s6, 0x5
   10ba6: 012a5a33     	srl	s4, s4, s2
   10baa: 01cbea63     	bltu	s7, t3, 0x10bbe <gz_unpack+0x166>
   10bae: 004aaa83     	lw	s5, 0x4(s5)
   10bb2: 41600b33     	neg	s6, s6
   10bb6: 016a9ab3     	sll	s5, s5, s6
   10bba: 015a6a33     	or	s4, s4, s5
   10bbe: 01fa7a13     	andi	s4, s4, 0x1f
   10bc2: 9a76         	add	s4, s4, t4
   10bc4: 000a4a03     	lbu	s4, 0x0(s4)
   10bc8: 003a5a13     	srli	s4, s4, 0x3
   10bcc: 0b4f6e63     	bltu	t5, s4, 0x10c88 <gz_unpack+0x230>
   10bd0: 0915         	addi	s2, s2, 0x5
   10bd2: 05fa6c63     	bltu	s4, t6, 0x10c2a <gz_unpack+0x1d2>
   10bd6: 00595a93     	srli	s5, s2, 0x5
   10bda: 0a8a         	slli	s5, s5, 0x2
   10bdc: 01550bb3     	add	s7, a0, s5
   10be0: 000bab03     	lw	s6, 0x0(s7)
   10be4: 001a5a93     	srli	s5, s4, 0x1
   10be8: 1afd         	addi	s5, s5, -0x1
   10bea: 01f97c13     	andi	s8, s2, 0x1f
   10bee: 015c0cb3     	add	s9, s8, s5
   10bf2: 012b5b33     	srl	s6, s6, s2
   10bf6: 01ccea63     	bltu	s9, t3, 0x10c0a <gz_unpack+0x1b2>
   10bfa: 004bab83     	lw	s7, 0x4(s7)
   10bfe: 41800c33     	neg	s8, s8
   10c02: 018b9bb3     	sll	s7, s7, s8
   10c06: 017b6b33     	or	s6, s6, s7
   10c0a: 001a7a13     	andi	s4, s4, 0x1
   10c0e: 01541bb3     	sll	s7, s0, s5
   10c12: 0a09         	addi	s4, s4, 0x2
   10c14: 1bfd         	addi	s7, s7, -0x1
   10c16: 015a1a33     	sll	s4, s4, s5
   10c1a: 017b7b33     	and	s6, s6, s7
   10c1e: 9a5a         	add	s4, s4, s6
   10c20: 0a05         	addi	s4, s4, 0x1
   10c22: 9956         	add	s2, s2, s5
   10c24: 01477663     	bgeu	a4, s4, 0x10c30 <gz_unpack+0x1d8>
   10c28: a085         	j	0x10c88 <gz_unpack+0x230>
   10c2a: 0a05         	addi	s4, s4, 0x1
   10c2c: 05476e63     	bltu	a4, s4, 0x10c88 <gz_unpack+0x230>
   10c30: 40e68ab3     	sub	s5, a3, a4
   10c34: 053aea63     	bltu	s5, s3, 0x10c88 <gz_unpack+0x230>
   10c38: 00099963     	bnez	s3, 0x10c4a <gz_unpack+0x1f2>
   10c3c: bd9d         	j	0x10ab2 <gz_unpack+0x5a>
   10c3e: 19fd         	addi	s3, s3, -0x1
   10c40: 017a8023     	sb	s7, 0x0(s5)
   10c44: 0705         	addi	a4, a4, 0x1
   10c46: e60986e3     	beqz	s3, 0x10ab2 <gz_unpack+0x5a>
   10c4a: 41470b33     	sub	s6, a4, s4
   10c4e: 9b32         	add	s6, s6, a2
   10c50: 000b4b83     	lbu	s7, 0x0(s6)
   10c54: 00377c13     	andi	s8, a4, 0x3
   10c58: 00f77ab3     	and	s5, a4, a5
   10c5c: 9ab2         	add	s5, s5, a2
   10c5e: fe0c10e3     	bnez	s8, 0x10c3e <gz_unpack+0x1e6>
   10c62: 017aa023     	sw	s7, 0x0(s5)
   10c66: fd3ffce3     	bgeu	t6, s3, 0x10c3e <gz_unpack+0x1e6>
   10c6a: 001b4b83     	lbu	s7, 0x1(s6)
   10c6e: 017a80a3     	sb	s7, 0x1(s5)
   10c72: 002b4b83     	lbu	s7, 0x2(s6)
   10c76: 017a8123     	sb	s7, 0x2(s5)
   10c7a: 003b4b03     	lbu	s6, 0x3(s6)
   10c7e: 016a81a3     	sb	s6, 0x3(s5)
   10c82: 0711         	addi	a4, a4, 0x4
   10c84: 19f1         	addi	s3, s3, -0x4
   10c86: b7d1         	j	0x10c4a <gz_unpack+0x1f2>
   10c88: 4501         	li	a0, 0x0
   10c8a: 5432         	lw	s0, 0x2c(sp)
   10c8c: 54a2         	lw	s1, 0x28(sp)
   10c8e: 5912         	lw	s2, 0x24(sp)
   10c90: 5982         	lw	s3, 0x20(sp)
   10c92: 4a72         	lw	s4, 0x1c(sp)
   10c94: 4ae2         	lw	s5, 0x18(sp)
   10c96: 4b52         	lw	s6, 0x14(sp)
   10c98: 4bc2         	lw	s7, 0x10(sp)
   10c9a: 4c32         	lw	s8, 0xc(sp)
   10c9c: 4ca2         	lw	s9, 0x8(sp)
   10c9e: 6145         	addi	sp, sp, 0x30
   10ca0: 8082         	ret
   10ca2: 091d         	addi	s2, s2, 0x7
   10ca4: 00b94533     	xor	a0, s2, a1
   10ca8: 8eb9         	xor	a3, a3, a4
   10caa: 810d         	srli	a0, a0, 0x3
   10cac: 8d55         	or	a0, a0, a3
   10cae: 00153513     	seqz	a0, a0
   10cb2: bfe1         	j	0x10c8a <gz_unpack+0x232>

00010cb4 <gz_decode>:
   10cb4: 1101         	addi	sp, sp, -0x20
   10cb6: ce06         	sw	ra, 0x1c(sp)
   10cb8: cc22         	sw	s0, 0x18(sp)
   10cba: ca26         	sw	s1, 0x14(sp)
   10cbc: c84a         	sw	s2, 0x10(sp)
   10cbe: c64e         	sw	s3, 0xc(sp)
   10cc0: c452         	sw	s4, 0x8(sp)
   10cc2: c256         	sw	s5, 0x4(sp)
   10cc4: 6709         	lui	a4, 0x2
   10cc6: fec58793     	addi	a5, a1, -0x14
   10cca: 1731         	addi	a4, a4, -0x14
   10ccc: 08f76c63     	bltu	a4, a5, 0x10d64 <gz_decode+0xb0>
   10cd0: 4118         	lw	a4, 0x0(a0)
   10cd2: 000897b7     	lui	a5, 0x89
   10cd6: b1f78793     	addi	a5, a5, -0x4e1
   10cda: 08f71563     	bne	a4, a5, 0x10d64 <gz_decode+0xb0>
   10cde: 00a55703     	lhu	a4, 0xa(a0)
   10ce2: 8b1d         	andi	a4, a4, 0x7
   10ce4: 478d         	li	a5, 0x3
   10ce6: 06f71f63     	bne	a4, a5, 0x10d64 <gz_decode+0xb0>
   10cea: 00359893     	slli	a7, a1, 0x3
   10cee: fe088593     	addi	a1, a7, -0x20
   10cf2: 0055d713     	srli	a4, a1, 0x5
   10cf6: 070a         	slli	a4, a4, 0x2
   10cf8: 00e507b3     	add	a5, a0, a4
   10cfc: 4398         	lw	a4, 0x0(a5)
   10cfe: 0185f813     	andi	a6, a1, 0x18
   10d02: 01080293     	addi	t0, a6, 0x10
   10d06: 02100593     	li	a1, 0x21
   10d0a: 01175733     	srl	a4, a4, a7
   10d0e: fc088413     	addi	s0, a7, -0x40
   10d12: 00b2e863     	bltu	t0, a1, 0x10d22 <gz_decode+0x6e>
   10d16: 43dc         	lw	a5, 0x4(a5)
   10d18: 41000833     	neg	a6, a6
   10d1c: 010797b3     	sll	a5, a5, a6
   10d20: 8f5d         	or	a4, a4, a5
   10d22: 03040793     	addi	a5, s0, 0x30
   10d26: 0057d813     	srli	a6, a5, 0x5
   10d2a: 080a         	slli	a6, a6, 0x2
   10d2c: 982a         	add	a6, a6, a0
   10d2e: 00082283     	lw	t0, 0x0(a6)
   10d32: 6941         	lui	s2, 0x10
   10d34: 01f7f893     	andi	a7, a5, 0x1f
   10d38: 197d         	addi	s2, s2, -0x1
   10d3a: 01088313     	addi	t1, a7, 0x10
   10d3e: 00f2d7b3     	srl	a5, t0, a5
   10d42: 012774b3     	and	s1, a4, s2
   10d46: 00b36963     	bltu	t1, a1, 0x10d58 <gz_decode+0xa4>
   10d4a: 00482583     	lw	a1, 0x4(a6)
   10d4e: 41100733     	neg	a4, a7
   10d52: 00e595b3     	sll	a1, a1, a4
   10d56: 8fcd         	or	a5, a5, a1
   10d58: 6585         	lui	a1, 0x1
   10d5a: 0095e563     	bltu	a1, s1, 0x10d64 <gz_decode+0xb0>
   10d5e: 0127f5b3     	and	a1, a5, s2
   10d62: c999         	beqz	a1, 0x10d78 <gz_decode+0xc4>
   10d64: 4501         	li	a0, 0x0
   10d66: 40f2         	lw	ra, 0x1c(sp)
   10d68: 4462         	lw	s0, 0x18(sp)
   10d6a: 44d2         	lw	s1, 0x14(sp)
   10d6c: 4942         	lw	s2, 0x10(sp)
   10d6e: 49b2         	lw	s3, 0xc(sp)
   10d70: 4a22         	lw	s4, 0x8(sp)
   10d72: 4a92         	lw	s5, 0x4(sp)
   10d74: 6105         	addi	sp, sp, 0x20
   10d76: 8082         	ret
   10d78: 89b6         	mv	s3, a3
   10d7a: 8aaa         	mv	s5, a0
   10d7c: 85a2         	mv	a1, s0
   10d7e: 8a32         	mv	s4, a2
   10d80: 86a6         	mv	a3, s1
   10d82: 39d9         	jal	0x10a58 <gz_unpack>
   10d84: d16d         	beqz	a0, 0x10d66 <gz_decode+0xb2>
   10d86: 00545513     	srli	a0, s0, 0x5
   10d8a: 050a         	slli	a0, a0, 0x2
   10d8c: 86d6         	mv	a3, s5
   10d8e: 9556         	add	a0, a0, s5
   10d90: 4118         	lw	a4, 0x0(a0)
   10d92: 01f47613     	andi	a2, s0, 0x1f
   10d96: 01060793     	addi	a5, a2, 0x10
   10d9a: 02100593     	li	a1, 0x21
   10d9e: 00875733     	srl	a4, a4, s0
   10da2: 00b7e863     	bltu	a5, a1, 0x10db2 <gz_decode+0xfe>
   10da6: 4148         	lw	a0, 0x4(a0)
   10da8: 40c00633     	neg	a2, a2
   10dac: 00c51533     	sll	a0, a0, a2
   10db0: 8f49         	or	a4, a4, a0
   10db2: 864e         	mv	a2, s3
   10db4: 8552         	mv	a0, s4
   10db6: 0441         	addi	s0, s0, 0x10
   10db8: 00545793     	srli	a5, s0, 0x5
   10dbc: 078a         	slli	a5, a5, 0x2
   10dbe: 00f68833     	add	a6, a3, a5
   10dc2: 00082683     	lw	a3, 0x0(a6)
   10dc6: 01f47893     	andi	a7, s0, 0x1f
   10dca: 01088293     	addi	t0, a7, 0x10
   10dce: 0086d7b3     	srl	a5, a3, s0
   10dd2: 012776b3     	and	a3, a4, s2
   10dd6: 00b2e963     	bltu	t0, a1, 0x10de8 <gz_decode+0x134>
   10dda: 00482583     	lw	a1, 0x4(a6)
   10dde: 41100733     	neg	a4, a7
   10de2: 00e595b3     	sll	a1, a1, a4
   10de6: 8fcd         	or	a5, a5, a1
   10de8: 0127f5b3     	and	a1, a5, s2
   10dec: 05c2         	slli	a1, a1, 0x10
   10dee: 00b6e433     	or	s0, a3, a1
   10df2: 85a6         	mv	a1, s1
   10df4: a14ff0ef     	jal	0x10008 <gz_crc>
   10df8: 8d21         	xor	a0, a0, s0
   10dfa: 00153513     	seqz	a0, a0
   10dfe: b7a5         	j	0x10d66 <gz_decode+0xb2>
