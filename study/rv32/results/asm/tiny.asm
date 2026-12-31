
build/rv32/rv32imc-tiny.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <gz_byte>:
   10000: 952e         	add	a0, a0, a1
   10002: 00054503     	lbu	a0, 0x0(a0)
   10006: 8082         	ret

00010008 <gz_crc>:
   10008: 000126b7     	lui	a3, 0x12
   1000c: b8068693     	addi	a3, a3, -0x480
   10010: 8732         	mv	a4, a2
   10012: 0006a803     	lw	a6, 0x0(a3)
   10016: 00072023     	sw	zero, 0x0(a4)
   1001a: 01072223     	sw	a6, 0x4(a4)
   1001e: 0691         	addi	a3, a3, 0x4
   10020: 47a1         	li	a5, 0x8
   10022: 0721         	addi	a4, a4, 0x8

00010024 <.Ltmp0>:
   10024: 0006a803     	lw	a6, 0x0(a3)
   10028: 40f708b3     	sub	a7, a4, a5
   1002c: 00f702b3     	add	t0, a4, a5
   10030: 0008a303     	lw	t1, 0x0(a7)
   10034: 08a1         	addi	a7, a7, 0x8
   10036: 01034333     	xor	t1, t1, a6
   1003a: 00672023     	sw	t1, 0x0(a4)
   1003e: ffc8a303     	lw	t1, -0x4(a7)
   10042: 0721         	addi	a4, a4, 0x8
   10044: 01034333     	xor	t1, t1, a6
   10048: fe672e23     	sw	t1, -0x4(a4)
   1004c: fe5712e3     	bne	a4, t0, 0x10030 <.Ltmp0+0xc>
   10050: 0691         	addi	a3, a3, 0x4
   10052: 0786         	slli	a5, a5, 0x1
   10054: 40000813     	li	a6, 0x400
   10058: fd0796e3     	bne	a5, a6, 0x10024 <.Ltmp0>
   1005c: c9bd         	beqz	a1, 0x100d2 <.Ltmp0+0xae>
   1005e: 4689         	li	a3, 0x2
   10060: 06d5ed63     	bltu	a1, a3, 0x100da <.Ltmp0+0xb6>
   10064: 46a9         	li	a3, 0xa
   10066: 06d5ed63     	bltu	a1, a3, 0x100e0 <.Ltmp0+0xbc>
   1006a: ff758693     	addi	a3, a1, -0x9
   1006e: 069d         	addi	a3, a3, 0x7
   10070: 9ae1         	andi	a3, a3, -0x8
   10072: 00d507b3     	add	a5, a0, a3
   10076: 577d         	li	a4, -0x1
   10078: 882a         	mv	a6, a0
   1007a: 00082883     	lw	a7, 0x0(a6)
   1007e: 0811         	addi	a6, a6, 0x4
   10080: 01174733     	xor	a4, a4, a7
   10084: 0ff77893     	zext.b	a7, a4
   10088: 088a         	slli	a7, a7, 0x2
   1008a: 98b2         	add	a7, a7, a2
   1008c: 0008a883     	lw	a7, 0x0(a7)
   10090: 8321         	srli	a4, a4, 0x8
   10092: 01174733     	xor	a4, a4, a7
   10096: 0ff77893     	zext.b	a7, a4
   1009a: 088a         	slli	a7, a7, 0x2
   1009c: 98b2         	add	a7, a7, a2
   1009e: 0008a883     	lw	a7, 0x0(a7)
   100a2: 8321         	srli	a4, a4, 0x8
   100a4: 01174733     	xor	a4, a4, a7
   100a8: 0ff77893     	zext.b	a7, a4
   100ac: 088a         	slli	a7, a7, 0x2
   100ae: 98b2         	add	a7, a7, a2
   100b0: 0008a883     	lw	a7, 0x0(a7)
   100b4: 8321         	srli	a4, a4, 0x8
   100b6: 01174733     	xor	a4, a4, a7
   100ba: 0ff77893     	zext.b	a7, a4
   100be: 088a         	slli	a7, a7, 0x2
   100c0: 98b2         	add	a7, a7, a2
   100c2: 0008a883     	lw	a7, 0x0(a7)
   100c6: 8321         	srli	a4, a4, 0x8
   100c8: 01174733     	xor	a4, a4, a7
   100cc: faf817e3     	bne	a6, a5, 0x1007a <.Ltmp0+0x56>
   100d0: a811         	j	0x100e4 <.Ltmp0+0xc0>
   100d2: 577d         	li	a4, -0x1
   100d4: fff74513     	not	a0, a4
   100d8: 8082         	ret
   100da: 4681         	li	a3, 0x0
   100dc: 577d         	li	a4, -0x1
   100de: a0b1         	j	0x1012a <.Ltmp0+0x106>
   100e0: 4681         	li	a3, 0x0
   100e2: 577d         	li	a4, -0x1
   100e4: fff58793     	addi	a5, a1, -0x1
   100e8: 00d50833     	add	a6, a0, a3
   100ec: 00084883     	lbu	a7, 0x0(a6)
   100f0: 00184803     	lbu	a6, 0x1(a6)
   100f4: 011748b3     	xor	a7, a4, a7
   100f8: 0ff8f893     	zext.b	a7, a7
   100fc: 088a         	slli	a7, a7, 0x2
   100fe: 98b2         	add	a7, a7, a2
   10100: 0008a883     	lw	a7, 0x0(a7)
   10104: 8321         	srli	a4, a4, 0x8
   10106: 01174733     	xor	a4, a4, a7
   1010a: 01074833     	xor	a6, a4, a6
   1010e: 0ff87813     	zext.b	a6, a6
   10112: 080a         	slli	a6, a6, 0x2
   10114: 9832         	add	a6, a6, a2
   10116: 00082803     	lw	a6, 0x0(a6)
   1011a: 8321         	srli	a4, a4, 0x8
   1011c: 0689         	addi	a3, a3, 0x2
   1011e: 01074733     	xor	a4, a4, a6
   10122: fcf6e3e3     	bltu	a3, a5, 0x100e8 <.Ltmp0+0xc4>
   10126: 02b6f163     	bgeu	a3, a1, 0x10148 <.Ltmp0+0x124>
   1012a: 00d507b3     	add	a5, a0, a3
   1012e: 0007c783     	lbu	a5, 0x0(a5)
   10132: 8fb9         	xor	a5, a5, a4
   10134: 0ff7f793     	zext.b	a5, a5
   10138: 078a         	slli	a5, a5, 0x2
   1013a: 97b2         	add	a5, a5, a2
   1013c: 439c         	lw	a5, 0x0(a5)
   1013e: 8321         	srli	a4, a4, 0x8
   10140: 0685         	addi	a3, a3, 0x1
   10142: 8f3d         	xor	a4, a4, a5
   10144: feb6e3e3     	bltu	a3, a1, 0x1012a <.Ltmp0+0x106>
   10148: fff74513     	not	a0, a4
   1014c: 8082         	ret

0001014e <gz_rev>:
   1014e: 0ff57613     	zext.b	a2, a0
   10152: 000126b7     	lui	a3, 0x12
   10156: a8068693     	addi	a3, a3, -0x580
   1015a: 0542         	slli	a0, a0, 0x10
   1015c: 9636         	add	a2, a2, a3
   1015e: 8161         	srli	a0, a0, 0x18
   10160: 9536         	add	a0, a0, a3
   10162: 00064603     	lbu	a2, 0x0(a2)
   10166: 00054503     	lbu	a0, 0x0(a0)
   1016a: 0622         	slli	a2, a2, 0x8
   1016c: 46c1         	li	a3, 0x10
   1016e: 8d51         	or	a0, a0, a2
   10170: 8e8d         	sub	a3, a3, a1
   10172: 00d55533     	srl	a0, a0, a3
   10176: 8082         	ret

00010178 <gz_put>:
   10178: 0055d793     	srli	a5, a1, 0x5
   1017c: 01f5f713     	andi	a4, a1, 0x1f
   10180: 00279813     	slli	a6, a5, 0x2
   10184: e709         	bnez	a4, 0x1018e <gz_put+0x16>
   10186: 010507b3     	add	a5, a0, a6
   1018a: 0007a023     	sw	zero, 0x0(a5)
   1018e: 9542         	add	a0, a0, a6
   10190: 00052803     	lw	a6, 0x0(a0)
   10194: 00e617b3     	sll	a5, a2, a4
   10198: 00f86833     	or	a6, a6, a5
   1019c: 00d707b3     	add	a5, a4, a3
   101a0: 02100893     	li	a7, 0x21
   101a4: 01052023     	sw	a6, 0x0(a0)
   101a8: 0117e763     	bltu	a5, a7, 0x101b6 <gz_put+0x3e>
   101ac: 40e00733     	neg	a4, a4
   101b0: 00e65633     	srl	a2, a2, a4
   101b4: c150         	sw	a2, 0x4(a0)
   101b6: 00d58533     	add	a0, a1, a3
   101ba: 8082         	ret

000101bc <gz_symbol>:
   101bc: 09000693     	li	a3, 0x90
   101c0: 00d67963     	bgeu	a2, a3, 0x101d2 <gz_symbol+0x16>
   101c4: 000126b7     	lui	a3, 0x12
   101c8: 96b2         	add	a3, a3, a2
   101ca: ab06c683     	lbu	a3, -0x550(a3)
   101ce: 4621         	li	a2, 0x8
   101d0: a835         	j	0x1020c <gz_symbol+0x50>
   101d2: 10000693     	li	a3, 0x100
   101d6: 00d67b63     	bgeu	a2, a3, 0x101ec <gz_symbol+0x30>
   101da: 000126b7     	lui	a3, 0x12
   101de: 96b2         	add	a3, a3, a2
   101e0: a806c683     	lbu	a3, -0x580(a3)
   101e4: 0686         	slli	a3, a3, 0x1
   101e6: 0685         	addi	a3, a3, 0x1
   101e8: 4625         	li	a2, 0x9
   101ea: a00d         	j	0x1020c <gz_symbol+0x50>
   101ec: 11800693     	li	a3, 0x118
   101f0: 04d67a63     	bgeu	a2, a3, 0x10244 <gz_symbol+0x88>
   101f4: f0060613     	addi	a2, a2, -0x100
   101f8: 0ff67613     	zext.b	a2, a2
   101fc: 000126b7     	lui	a3, 0x12
   10200: 96b2         	add	a3, a3, a2
   10202: a806c683     	lbu	a3, -0x580(a3)
   10206: 06a2         	slli	a3, a3, 0x8
   10208: 82a5         	srli	a3, a3, 0x9
   1020a: 461d         	li	a2, 0x7
   1020c: 0035d793     	srli	a5, a1, 0x3
   10210: 01f5f713     	andi	a4, a1, 0x1f
   10214: 9bf1         	andi	a5, a5, -0x4
   10216: 953e         	add	a0, a0, a5
   10218: e319         	bnez	a4, 0x1021e <gz_symbol+0x62>
   1021a: c114         	sw	a3, 0x0(a0)
   1021c: a00d         	j	0x1023e <gz_symbol+0x82>
   1021e: 00052803     	lw	a6, 0x0(a0)
   10222: 00e697b3     	sll	a5, a3, a4
   10226: 02000893     	li	a7, 0x20
   1022a: 00f867b3     	or	a5, a6, a5
   1022e: 40e88733     	sub	a4, a7, a4
   10232: c11c         	sw	a5, 0x0(a0)
   10234: 00c77563     	bgeu	a4, a2, 0x1023e <gz_symbol+0x82>
   10238: 00e6d6b3     	srl	a3, a3, a4
   1023c: c154         	sw	a3, 0x4(a0)
   1023e: 00c58533     	add	a0, a1, a2
   10242: 8082         	ret
   10244: fa860613     	addi	a2, a2, -0x58
   10248: 0ff67613     	zext.b	a2, a2
   1024c: 000126b7     	lui	a3, 0x12
   10250: 96b2         	add	a3, a3, a2
   10252: a806c683     	lbu	a3, -0x580(a3)
   10256: bfa5         	j	0x101ce <gz_symbol+0x12>

00010258 <gz_length>:
   10258: 1101         	addi	sp, sp, -0x20
   1025a: ce06         	sw	ra, 0x1c(sp)
   1025c: cc22         	sw	s0, 0x18(sp)
   1025e: ca26         	sw	s1, 0x14(sp)
   10260: c84a         	sw	s2, 0x10(sp)
   10262: c64e         	sw	s3, 0xc(sp)
   10264: efe60693     	addi	a3, a2, -0x102
   10268: 892a         	mv	s2, a0
   1026a: e681         	bnez	a3, 0x10272 <gz_length+0x1a>
   1026c: 11d00613     	li	a2, 0x11d
   10270: a801         	j	0x10280 <gz_length+0x28>
   10272: ffd60413     	addi	s0, a2, -0x3
   10276: 4521         	li	a0, 0x8
   10278: 00a47d63     	bgeu	s0, a0, 0x10292 <gz_length+0x3a>
   1027c: 0fe60613     	addi	a2, a2, 0xfe
   10280: 854a         	mv	a0, s2
   10282: 3f2d         	jal	0x101bc <gz_symbol>
   10284: 40f2         	lw	ra, 0x1c(sp)
   10286: 4462         	lw	s0, 0x18(sp)
   10288: 44d2         	lw	s1, 0x14(sp)
   1028a: 4942         	lw	s2, 0x10(sp)
   1028c: 49b2         	lw	s3, 0xc(sp)
   1028e: 6105         	addi	sp, sp, 0x20
   10290: 8082         	ret
   10292: 00145613     	srli	a2, s0, 0x1
   10296: 4985         	li	s3, 0x1
   10298: 4485         	li	s1, 0x1
   1029a: 00a66963     	bltu	a2, a0, 0x102ac <gz_length+0x54>
   1029e: 4485         	li	s1, 0x1
   102a0: 451d         	li	a0, 0x7
   102a2: 0485         	addi	s1, s1, 0x1
   102a4: 00945633     	srl	a2, s0, s1
   102a8: fec56de3     	bltu	a0, a2, 0x102a2 <gz_length+0x4a>
   102ac: 00249513     	slli	a0, s1, 0x2
   102b0: 00945633     	srl	a2, s0, s1
   102b4: 9532         	add	a0, a0, a2
   102b6: 10150613     	addi	a2, a0, 0x101
   102ba: 854a         	mv	a0, s2
   102bc: 3701         	jal	0x101bc <gz_symbol>
   102be: 009995b3     	sll	a1, s3, s1
   102c2: 15fd         	addi	a1, a1, -0x1
   102c4: 00555693     	srli	a3, a0, 0x5
   102c8: 01f57613     	andi	a2, a0, 0x1f
   102cc: 8de1         	and	a1, a1, s0
   102ce: 068a         	slli	a3, a3, 0x2
   102d0: e609         	bnez	a2, 0x102da <gz_length+0x82>
   102d2: 00d90733     	add	a4, s2, a3
   102d6: 00072023     	sw	zero, 0x0(a4)
   102da: 9936         	add	s2, s2, a3
   102dc: 844a         	mv	s0, s2
   102de: 4014         	lw	a3, 0x0(s0)
   102e0: 00c59733     	sll	a4, a1, a2
   102e4: 8ed9         	or	a3, a3, a4
   102e6: 00960733     	add	a4, a2, s1
   102ea: 02100793     	li	a5, 0x21
   102ee: c014         	sw	a3, 0x0(s0)
   102f0: 00f76863     	bltu	a4, a5, 0x10300 <gz_length+0xa8>
   102f4: 40c00633     	neg	a2, a2
   102f8: 00c5d5b3     	srl	a1, a1, a2
   102fc: 00b92223     	sw	a1, 0x4(s2)
   10300: 9526         	add	a0, a0, s1
   10302: b749         	j	0x10284 <gz_length+0x2c>

00010304 <gz_distance>:
   10304: fff60693     	addi	a3, a2, -0x1
   10308: 4611         	li	a2, 0x4
   1030a: 04c6f763     	bgeu	a3, a2, 0x10358 <gz_distance+0x54>
   1030e: 0ff6f613     	zext.b	a2, a3
   10312: 000126b7     	lui	a3, 0x12
   10316: 96b2         	add	a3, a3, a2
   10318: a806c683     	lbu	a3, -0x580(a3)
   1031c: 00869613     	slli	a2, a3, 0x8
   10320: 0055d713     	srli	a4, a1, 0x5
   10324: 01f5f693     	andi	a3, a1, 0x1f
   10328: 822d         	srli	a2, a2, 0xb
   1032a: 070a         	slli	a4, a4, 0x2
   1032c: e689         	bnez	a3, 0x10336 <gz_distance+0x32>
   1032e: 00e507b3     	add	a5, a0, a4
   10332: 0007a023     	sw	zero, 0x0(a5)
   10336: 953a         	add	a0, a0, a4
   10338: 4118         	lw	a4, 0x0(a0)
   1033a: 00d617b3     	sll	a5, a2, a3
   1033e: 8f5d         	or	a4, a4, a5
   10340: 47f1         	li	a5, 0x1c
   10342: c118         	sw	a4, 0x0(a0)
   10344: 00f6e763     	bltu	a3, a5, 0x10352 <gz_distance+0x4e>
   10348: 40d006b3     	neg	a3, a3
   1034c: 00d65633     	srl	a2, a2, a3
   10350: c150         	sw	a2, 0x4(a0)
   10352: 00558513     	addi	a0, a1, 0x5
   10356: 8082         	ret
   10358: 0016d713     	srli	a4, a3, 0x1
   1035c: 00c76a63     	bltu	a4, a2, 0x10370 <gz_distance+0x6c>
   10360: 4605         	li	a2, 0x1
   10362: 470d         	li	a4, 0x3
   10364: 0605         	addi	a2, a2, 0x1
   10366: 00c6d7b3     	srl	a5, a3, a2
   1036a: fef76de3     	bltu	a4, a5, 0x10364 <gz_distance+0x60>
   1036e: a011         	j	0x10372 <gz_distance+0x6e>
   10370: 4605         	li	a2, 0x1
   10372: 00161713     	slli	a4, a2, 0x1
   10376: 00c6d7b3     	srl	a5, a3, a2
   1037a: 973e         	add	a4, a4, a5
   1037c: 0ff77713     	zext.b	a4, a4
   10380: 000127b7     	lui	a5, 0x12
   10384: 97ba         	add	a5, a5, a4
   10386: a807c783     	lbu	a5, -0x580(a5)
   1038a: 00879813     	slli	a6, a5, 0x8
   1038e: 0055d713     	srli	a4, a1, 0x5
   10392: 01f5f793     	andi	a5, a1, 0x1f
   10396: 00b85813     	srli	a6, a6, 0xb
   1039a: 00271893     	slli	a7, a4, 0x2
   1039e: e789         	bnez	a5, 0x103a8 <gz_distance+0xa4>
   103a0: 01150733     	add	a4, a0, a7
   103a4: 00072023     	sw	zero, 0x0(a4)
   103a8: 011502b3     	add	t0, a0, a7
   103ac: 0002a883     	lw	a7, 0x0(t0)
   103b0: 00f81733     	sll	a4, a6, a5
   103b4: 00e8e733     	or	a4, a7, a4
   103b8: 48f1         	li	a7, 0x1c
   103ba: 00e2a023     	sw	a4, 0x0(t0)
   103be: 0117e863     	bltu	a5, a7, 0x103ce <gz_distance+0xca>
   103c2: 40f00733     	neg	a4, a5
   103c6: 00e85733     	srl	a4, a6, a4
   103ca: 00e2a223     	sw	a4, 0x4(t0)
   103ce: 4705         	li	a4, 0x1
   103d0: 00c71733     	sll	a4, a4, a2
   103d4: 0595         	addi	a1, a1, 0x5
   103d6: fff70813     	addi	a6, a4, -0x1
   103da: 0055d793     	srli	a5, a1, 0x5
   103de: 01f5f713     	andi	a4, a1, 0x1f
   103e2: 0106f833     	and	a6, a3, a6
   103e6: 00279693     	slli	a3, a5, 0x2
   103ea: e709         	bnez	a4, 0x103f4 <gz_distance+0xf0>
   103ec: 00d507b3     	add	a5, a0, a3
   103f0: 0007a023     	sw	zero, 0x0(a5)
   103f4: 9536         	add	a0, a0, a3
   103f6: 4114         	lw	a3, 0x0(a0)
   103f8: 00e817b3     	sll	a5, a6, a4
   103fc: 8edd         	or	a3, a3, a5
   103fe: 00c707b3     	add	a5, a4, a2
   10402: 02100893     	li	a7, 0x21
   10406: c114         	sw	a3, 0x0(a0)
   10408: 0117e763     	bltu	a5, a7, 0x10416 <gz_distance+0x112>
   1040c: 40e006b3     	neg	a3, a4
   10410: 00d856b3     	srl	a3, a6, a3
   10414: c154         	sw	a3, 0x4(a0)
   10416: 00c58533     	add	a0, a1, a2
   1041a: 8082         	ret

0001041c <gz_match>:
   1041c: 02d5fe63     	bgeu	a1, a3, 0x10458 <gz_match+0x3c>
   10420: 4781         	li	a5, 0x0
   10422: 00b508b3     	add	a7, a0, a1
   10426: 00c50733     	add	a4, a0, a2
   1042a: 0585         	addi	a1, a1, 0x1
   1042c: 10100813     	li	a6, 0x101
   10430: 853e         	mv	a0, a5
   10432: 97c6         	add	a5, a5, a7
   10434: 00a70633     	add	a2, a4, a0
   10438: 0007c783     	lbu	a5, 0x0(a5)
   1043c: 00064603     	lbu	a2, 0x0(a2)
   10440: 00c79b63     	bne	a5, a2, 0x10456 <gz_match+0x3a>
   10444: 00150793     	addi	a5, a0, 0x1
   10448: 00f86663     	bltu	a6, a5, 0x10454 <gz_match+0x38>
   1044c: 00a58633     	add	a2, a1, a0
   10450: fed660e3     	bltu	a2, a3, 0x10430 <gz_match+0x14>
   10454: 0505         	addi	a0, a0, 0x1
   10456: 8082         	ret
   10458: 4501         	li	a0, 0x0
   1045a: 8082         	ret

0001045c <gz_block>:
   1045c: 7179         	addi	sp, sp, -0x30
   1045e: d606         	sw	ra, 0x2c(sp)
   10460: d422         	sw	s0, 0x28(sp)
   10462: d226         	sw	s1, 0x24(sp)
   10464: d04a         	sw	s2, 0x20(sp)
   10466: ce4e         	sw	s3, 0x1c(sp)
   10468: cc52         	sw	s4, 0x18(sp)
   1046a: ca56         	sw	s5, 0x14(sp)
   1046c: c85a         	sw	s6, 0x10(sp)
   1046e: c65e         	sw	s7, 0xc(sp)
   10470: c462         	sw	s8, 0x8(sp)
   10472: c266         	sw	s9, 0x4(sp)
   10474: 89b2         	mv	s3, a2
   10476: 8cae         	mv	s9, a1
   10478: 8aaa         	mv	s5, a0
   1047a: 6505         	lui	a0, 0x1
   1047c: 9536         	add	a0, a0, a3
   1047e: 85b6         	mv	a1, a3
   10480: 0005a023     	sw	zero, 0x0(a1)
   10484: 0005a223     	sw	zero, 0x4(a1)
   10488: 0005a423     	sw	zero, 0x8(a1)
   1048c: 0005a623     	sw	zero, 0xc(a1)
   10490: 05c1         	addi	a1, a1, 0x10
   10492: fea597e3     	bne	a1, a0, 0x10480 <gz_block+0x24>
   10496: 4608         	lw	a0, 0x8(a2)
   10498: 000305b7     	lui	a1, 0x30
   1049c: 8d4d         	or	a0, a0, a1
   1049e: c608         	sw	a0, 0x8(a2)
   104a0: 100c8463     	beqz	s9, 0x105a8 <.Ltmp6+0x32>
   104a4: 8936         	mv	s2, a3
   104a6: 4401         	li	s0, 0x0
   104a8: 05300593     	li	a1, 0x53
   104ac: 0fb00b13     	li	s6, 0xfb
   104b0: 4bfd         	li	s7, 0x1f
   104b2: 4c09         	li	s8, 0x2
   104b4: 00240613     	addi	a2, s0, 0x2
   104b8: 008a8533     	add	a0, s5, s0
   104bc: 0d967d63     	bgeu	a2, s9, 0x10596 <.Ltmp6+0x20>
   104c0: 00054603     	lbu	a2, 0x0(a0)
   104c4: 00154683     	lbu	a3, 0x1(a0)
   104c8: 00254703     	lbu	a4, 0x2(a0)
   104cc: 03660633     	mul	a2, a2, s6
   104d0: 037686b3     	mul	a3, a3, s7
   104d4: 96ba         	add	a3, a3, a4
   104d6: 9636         	add	a2, a2, a3
   104d8: 3ff67613     	andi	a2, a2, 0x3ff
   104dc: 060a         	slli	a2, a2, 0x2
   104de: 00c906b3     	add	a3, s2, a2
   104e2: 4284         	lw	s1, 0x0(a3)
   104e4: 00140613     	addi	a2, s0, 0x1
   104e8: c290         	sw	a2, 0x0(a3)
   104ea: c4d5         	beqz	s1, 0x10596 <.Ltmp6+0x20>
   104ec: 015486b3     	add	a3, s1, s5
   104f0: 00054703     	lbu	a4, 0x0(a0)
   104f4: fff6c783     	lbu	a5, -0x1(a3)
   104f8: 08f71f63     	bne	a4, a5, 0x10596 <.Ltmp6+0x20>
   104fc: 40cc8733     	sub	a4, s9, a2
   10500: 10100793     	li	a5, 0x101
   10504: 00f76463     	bltu	a4, a5, 0x1050c <gz_block+0xb0>
   10508: 10100713     	li	a4, 0x101
   1050c: 09967563     	bgeu	a2, s9, 0x10596 <.Ltmp6+0x20>
   10510: fff68813     	addi	a6, a3, -0x1
   10514: 862a         	mv	a2, a0
   10516: 4791         	li	a5, 0x4
   10518: 04f76163     	bltu	a4, a5, 0x1055a <.Ltmp4>

0001051c <.Ltmp5>:
   1051c: 00164783     	lbu	a5, 0x1(a2)
   10520: 00184683     	lbu	a3, 0x1(a6)
   10524: 04d79963     	bne	a5, a3, 0x10576 <.Ltmp6>
   10528: 00264783     	lbu	a5, 0x2(a2)
   1052c: 00284683     	lbu	a3, 0x2(a6)
   10530: 04d79263     	bne	a5, a3, 0x10574 <.Ltmp7>
   10534: 00364783     	lbu	a5, 0x3(a2)
   10538: 00384683     	lbu	a3, 0x3(a6)
   1053c: 02d79b63     	bne	a5, a3, 0x10572 <.Ltmp8>
   10540: 00464783     	lbu	a5, 0x4(a2)
   10544: 00484683     	lbu	a3, 0x4(a6)
   10548: 02d79463     	bne	a5, a3, 0x10570 <.Ltmp9>
   1054c: 0611         	addi	a2, a2, 0x4
   1054e: 0811         	addi	a6, a6, 0x4
   10550: 1771         	addi	a4, a4, -0x4
   10552: 4791         	li	a5, 0x4
   10554: fcf774e3     	bgeu	a4, a5, 0x1051c <.Ltmp5>
   10558: cf19         	beqz	a4, 0x10576 <.Ltmp6>

0001055a <.Ltmp4>:
   1055a: 00164783     	lbu	a5, 0x1(a2)
   1055e: 00184683     	lbu	a3, 0x1(a6)
   10562: 00d79a63     	bne	a5, a3, 0x10576 <.Ltmp6>
   10566: 0605         	addi	a2, a2, 0x1
   10568: 0805         	addi	a6, a6, 0x1
   1056a: 177d         	addi	a4, a4, -0x1
   1056c: f77d         	bnez	a4, 0x1055a <.Ltmp4>
   1056e: a021         	j	0x10576 <.Ltmp6>

00010570 <.Ltmp9>:
   10570: 0605         	addi	a2, a2, 0x1

00010572 <.Ltmp8>:
   10572: 0605         	addi	a2, a2, 0x1

00010574 <.Ltmp7>:
   10574: 0605         	addi	a2, a2, 0x1

00010576 <.Ltmp6>:
   10576: 0605         	addi	a2, a2, 0x1
   10578: 40a60a33     	sub	s4, a2, a0
   1057c: 014c7d63     	bgeu	s8, s4, 0x10596 <.Ltmp6+0x20>
   10580: 854e         	mv	a0, s3
   10582: 8652         	mv	a2, s4
   10584: 39d1         	jal	0x10258 <gz_length>
   10586: 85aa         	mv	a1, a0
   10588: 40940633     	sub	a2, s0, s1
   1058c: 0605         	addi	a2, a2, 0x1
   1058e: 854e         	mv	a0, s3
   10590: 3b95         	jal	0x10304 <gz_distance>
   10592: 9452         	add	s0, s0, s4
   10594: a031         	j	0x105a0 <.Ltmp6+0x2a>
   10596: 00054603     	lbu	a2, 0x0(a0)
   1059a: 0405         	addi	s0, s0, 0x1
   1059c: 854e         	mv	a0, s3
   1059e: 3939         	jal	0x101bc <gz_symbol>
   105a0: 85aa         	mv	a1, a0
   105a2: f19469e3     	bltu	s0, s9, 0x104b4 <gz_block+0x58>
   105a6: a019         	j	0x105ac <.Ltmp6+0x36>
   105a8: 05300593     	li	a1, 0x53
   105ac: 10000613     	li	a2, 0x100
   105b0: 854e         	mv	a0, s3
   105b2: 3129         	jal	0x101bc <gz_symbol>
   105b4: 50b2         	lw	ra, 0x2c(sp)
   105b6: 5422         	lw	s0, 0x28(sp)
   105b8: 5492         	lw	s1, 0x24(sp)
   105ba: 5902         	lw	s2, 0x20(sp)
   105bc: 49f2         	lw	s3, 0x1c(sp)
   105be: 4a62         	lw	s4, 0x18(sp)
   105c0: 4ad2         	lw	s5, 0x14(sp)
   105c2: 4b42         	lw	s6, 0x10(sp)
   105c4: 4bb2         	lw	s7, 0xc(sp)
   105c6: 4c22         	lw	s8, 0x8(sp)
   105c8: 4c92         	lw	s9, 0x4(sp)
   105ca: 6145         	addi	sp, sp, 0x30
   105cc: 8082         	ret

000105ce <gz_encode>:
   105ce: 1101         	addi	sp, sp, -0x20
   105d0: ce06         	sw	ra, 0x1c(sp)
   105d2: cc22         	sw	s0, 0x18(sp)
   105d4: ca26         	sw	s1, 0x14(sp)
   105d6: c84a         	sw	s2, 0x10(sp)
   105d8: c64e         	sw	s3, 0xc(sp)
   105da: c452         	sw	s4, 0x8(sp)
   105dc: c256         	sw	s5, 0x4(sp)
   105de: 89ae         	mv	s3, a1
   105e0: 6585         	lui	a1, 0x1
   105e2: 0135f463     	bgeu	a1, s3, 0x105ea <gz_encode+0x1c>
   105e6: 4501         	li	a0, 0x0
   105e8: a09d         	j	0x1064e <gz_encode+0x80>
   105ea: 8936         	mv	s2, a3
   105ec: 8432         	mv	s0, a2
   105ee: 84aa         	mv	s1, a0
   105f0: 00089537     	lui	a0, 0x89
   105f4: 65c1         	lui	a1, 0x10
   105f6: b1f50513     	addi	a0, a0, -0x4e1
   105fa: f0058a93     	addi	s5, a1, -0x100
   105fe: c208         	sw	a0, 0x0(a2)
   10600: 00062223     	sw	zero, 0x4(a2)
   10604: 01562423     	sw	s5, 0x8(a2)
   10608: 8526         	mv	a0, s1
   1060a: 85ce         	mv	a1, s3
   1060c: 3d81         	jal	0x1045c <gz_block>
   1060e: 8a2a         	mv	s4, a0
   10610: 8526         	mv	a0, s1
   10612: 85ce         	mv	a1, s3
   10614: 864a         	mv	a2, s2
   10616: 3acd         	jal	0x10008 <gz_crc>
   10618: 84aa         	mv	s1, a0
   1061a: 007a0593     	addi	a1, s4, 0x7
   1061e: 0ffa8613     	addi	a2, s5, 0xff
   10622: 99e1         	andi	a1, a1, -0x8
   10624: 8e69         	and	a2, a2, a0
   10626: 46c1         	li	a3, 0x10
   10628: 8522         	mv	a0, s0
   1062a: 36b9         	jal	0x10178 <gz_put>
   1062c: 85aa         	mv	a1, a0
   1062e: 0104d613     	srli	a2, s1, 0x10
   10632: 46c1         	li	a3, 0x10
   10634: 8522         	mv	a0, s0
   10636: 3689         	jal	0x10178 <gz_put>
   10638: 85aa         	mv	a1, a0
   1063a: 46c1         	li	a3, 0x10
   1063c: 8522         	mv	a0, s0
   1063e: 864e         	mv	a2, s3
   10640: 3e25         	jal	0x10178 <gz_put>
   10642: 85aa         	mv	a1, a0
   10644: 46c1         	li	a3, 0x10
   10646: 8522         	mv	a0, s0
   10648: 4601         	li	a2, 0x0
   1064a: 363d         	jal	0x10178 <gz_put>
   1064c: 810d         	srli	a0, a0, 0x3
   1064e: 40f2         	lw	ra, 0x1c(sp)
   10650: 4462         	lw	s0, 0x18(sp)
   10652: 44d2         	lw	s1, 0x14(sp)
   10654: 4942         	lw	s2, 0x10(sp)
   10656: 49b2         	lw	s3, 0xc(sp)
   10658: 4a22         	lw	s4, 0x8(sp)
   1065a: 4a92         	lw	s5, 0x4(sp)
   1065c: 6105         	addi	sp, sp, 0x20
   1065e: 8082         	ret

00010660 <gz_get>:
   10660: 0055d693     	srli	a3, a1, 0x5
   10664: 068a         	slli	a3, a3, 0x2
   10666: 96aa         	add	a3, a3, a0
   10668: 4288         	lw	a0, 0x0(a3)
   1066a: 01f5f713     	andi	a4, a1, 0x1f
   1066e: 00c707b3     	add	a5, a4, a2
   10672: 02100813     	li	a6, 0x21
   10676: 00b55533     	srl	a0, a0, a1
   1067a: 0107e863     	bltu	a5, a6, 0x1068a <gz_get+0x2a>
   1067e: 42cc         	lw	a1, 0x4(a3)
   10680: 40e006b3     	neg	a3, a4
   10684: 00d595b3     	sll	a1, a1, a3
   10688: 8d4d         	or	a0, a0, a1
   1068a: 4585         	li	a1, 0x1
   1068c: 00c595b3     	sll	a1, a1, a2
   10690: 15fd         	addi	a1, a1, -0x1
   10692: 8d6d         	and	a0, a0, a1
   10694: 8082         	ret

00010696 <gz_read_length>:
   10696: ee360693     	addi	a3, a2, -0x11d
   1069a: e681         	bnez	a3, 0x106a2 <gz_read_length+0xc>
   1069c: 10200513     	li	a0, 0x102
   106a0: 8082         	ret
   106a2: 10900693     	li	a3, 0x109
   106a6: 00d67563     	bgeu	a2, a3, 0x106b0 <gz_read_length+0x1a>
   106aa: f0260513     	addi	a0, a2, -0xfe
   106ae: 8082         	ret
   106b0: 0055d693     	srli	a3, a1, 0x5
   106b4: 068a         	slli	a3, a3, 0x2
   106b6: eff60613     	addi	a2, a2, -0x101
   106ba: 96aa         	add	a3, a3, a0
   106bc: 00265513     	srli	a0, a2, 0x2
   106c0: 0006a803     	lw	a6, 0x0(a3)
   106c4: 157d         	addi	a0, a0, -0x1
   106c6: 8a0d         	andi	a2, a2, 0x3
   106c8: 00460893     	addi	a7, a2, 0x4
   106cc: 01f5f713     	andi	a4, a1, 0x1f
   106d0: 00a707b3     	add	a5, a4, a0
   106d4: 02100293     	li	t0, 0x21
   106d8: 00b85633     	srl	a2, a6, a1
   106dc: 00a895b3     	sll	a1, a7, a0
   106e0: 0057e863     	bltu	a5, t0, 0x106f0 <gz_read_length+0x5a>
   106e4: 42d4         	lw	a3, 0x4(a3)
   106e6: 40e00733     	neg	a4, a4
   106ea: 00e696b3     	sll	a3, a3, a4
   106ee: 8e55         	or	a2, a2, a3
   106f0: 4685         	li	a3, 0x1
   106f2: 00a69533     	sll	a0, a3, a0
   106f6: 157d         	addi	a0, a0, -0x1
   106f8: 8d71         	and	a0, a0, a2
   106fa: 952e         	add	a0, a0, a1
   106fc: 050d         	addi	a0, a0, 0x3
   106fe: 8082         	ret

00010700 <gz_unpack>:
   10700: 7179         	addi	sp, sp, -0x30
   10702: d622         	sw	s0, 0x2c(sp)
   10704: d426         	sw	s1, 0x28(sp)
   10706: d24a         	sw	s2, 0x24(sp)
   10708: d04e         	sw	s3, 0x20(sp)
   1070a: ce52         	sw	s4, 0x1c(sp)
   1070c: cc56         	sw	s5, 0x18(sp)
   1070e: ca5a         	sw	s6, 0x14(sp)
   10710: c85e         	sw	s7, 0x10(sp)
   10712: c662         	sw	s8, 0xc(sp)
   10714: c466         	sw	s9, 0x8(sp)
   10716: c26a         	sw	s10, 0x4(sp)
   10718: 05400713     	li	a4, 0x54
   1071c: 26e5ef63     	bltu	a1, a4, 0x1099a <.Ltmp13+0x32>
   10720: 4d01         	li	s10, 0x0
   10722: 05300b93     	li	s7, 0x53
   10726: 20000b37     	lui	s6, 0x20000
   1072a: 1b7d         	addi	s6, s6, -0x1
   1072c: 00012837     	lui	a6, 0x12
   10730: ba080813     	addi	a6, a6, -0x460
   10734: 000128b7     	lui	a7, 0x12
   10738: a8088893     	addi	a7, a7, -0x580
   1073c: 42b5         	li	t0, 0xd
   1073e: 10000313     	li	t1, 0x100
   10742: 11d00393     	li	t2, 0x11d
   10746: 4e71         	li	t3, 0x1c
   10748: 4ef5         	li	t4, 0x1d
   1074a: 4f11         	li	t5, 0x4
   1074c: 02100f93     	li	t6, 0x21
   10750: 4985         	li	s3, 0x1
   10752: 10900913     	li	s2, 0x109
   10756: 003bd793     	srli	a5, s7, 0x3
   1075a: 97aa         	add	a5, a5, a0
   1075c: 0017c403     	lbu	s0, 0x1(a5)
   10760: 0007c783     	lbu	a5, 0x0(a5)
   10764: 0422         	slli	s0, s0, 0x8
   10766: 8fc1         	or	a5, a5, s0
   10768: 007bf413     	andi	s0, s7, 0x7
   1076c: 0087d7b3     	srl	a5, a5, s0
   10770: 01f7f413     	andi	s0, a5, 0x1f
   10774: 0406         	slli	s0, s0, 0x1
   10776: 9442         	add	s0, s0, a6
   10778: 07de         	slli	a5, a5, 0x17
   1077a: 00045403     	lhu	s0, 0x0(s0)
   1077e: 83f1         	srli	a5, a5, 0x1c
   10780: 97c6         	add	a5, a5, a7
   10782: 0007ca03     	lbu	s4, 0x0(a5)
   10786: 00c45493     	srli	s1, s0, 0xc
   1078a: 409287b3     	sub	a5, t0, s1
   1078e: 00fa57b3     	srl	a5, s4, a5
   10792: 97a2         	add	a5, a5, s0
   10794: 1ff7f413     	andi	s0, a5, 0x1ff
   10798: 9ba6         	add	s7, s7, s1
   1079a: 02647263     	bgeu	s0, t1, 0x107be <gz_unpack+0xbe>
   1079e: 1edd7e63     	bgeu	s10, a3, 0x1099a <.Ltmp13+0x32>
   107a2: 003d7713     	andi	a4, s10, 0x3
   107a6: 016d77b3     	and	a5, s10, s6
   107aa: 97b2         	add	a5, a5, a2
   107ac: e319         	bnez	a4, 0x107b2 <gz_unpack+0xb2>
   107ae: 0007a023     	sw	zero, 0x0(a5)
   107b2: 00878023     	sb	s0, 0x0(a5)
   107b6: 0d05         	addi	s10, s10, 0x1
   107b8: f8bbefe3     	bltu	s7, a1, 0x10756 <gz_unpack+0x56>
   107bc: aaf9         	j	0x1099a <.Ltmp13+0x32>
   107be: 1c83ee63     	bltu	t2, s0, 0x1099a <.Ltmp13+0x32>
   107c2: f0040793     	addi	a5, s0, -0x100
   107c6: 1e078863     	beqz	a5, 0x109b6 <.Ltmp13+0x4e>
   107ca: ee340793     	addi	a5, s0, -0x11d
   107ce: eff40a93     	addi	s5, s0, -0x101
   107d2: e781         	bnez	a5, 0x107da <gz_unpack+0xda>
   107d4: 10200a13     	li	s4, 0x102
   107d8: a8a9         	j	0x10832 <gz_unpack+0x132>
   107da: 01247563     	bgeu	s0, s2, 0x107e4 <gz_unpack+0xe4>
   107de: f0240a13     	addi	s4, s0, -0xfe
   107e2: a881         	j	0x10832 <gz_unpack+0x132>
   107e4: 005bd793     	srli	a5, s7, 0x5
   107e8: 078a         	slli	a5, a5, 0x2
   107ea: 00f50c33     	add	s8, a0, a5
   107ee: 000c2a03     	lw	s4, 0x0(s8)
   107f2: 002ad793     	srli	a5, s5, 0x2
   107f6: 17fd         	addi	a5, a5, -0x1
   107f8: 01fbf493     	andi	s1, s7, 0x1f
   107fc: 00f48cb3     	add	s9, s1, a5
   10800: 017a5a33     	srl	s4, s4, s7
   10804: 01fcea63     	bltu	s9, t6, 0x10818 <gz_unpack+0x118>
   10808: 004c2c03     	lw	s8, 0x4(s8)
   1080c: 409004b3     	neg	s1, s1
   10810: 009c14b3     	sll	s1, s8, s1
   10814: 009a6a33     	or	s4, s4, s1
   10818: 003afc13     	andi	s8, s5, 0x3
   1081c: 00f994b3     	sll	s1, s3, a5
   10820: 0c11         	addi	s8, s8, 0x4
   10822: 14fd         	addi	s1, s1, -0x1
   10824: 00fc17b3     	sll	a5, s8, a5
   10828: 009a74b3     	and	s1, s4, s1
   1082c: 97a6         	add	a5, a5, s1
   1082e: 00378a13     	addi	s4, a5, 0x3
   10832: ef740793     	addi	a5, s0, -0x109
   10836: 0147b793     	sltiu	a5, a5, 0x14
   1083a: 002ad413     	srli	s0, s5, 0x2
   1083e: 147d         	addi	s0, s0, -0x1
   10840: 40f007b3     	neg	a5, a5
   10844: 8fe1         	and	a5, a5, s0
   10846: 00fb84b3     	add	s1, s7, a5
   1084a: 0054d793     	srli	a5, s1, 0x5
   1084e: 078a         	slli	a5, a5, 0x2
   10850: 00f50ab3     	add	s5, a0, a5
   10854: 000aa783     	lw	a5, 0x0(s5)
   10858: 01f4f413     	andi	s0, s1, 0x1f
   1085c: 0097d7b3     	srl	a5, a5, s1
   10860: 01c46963     	bltu	s0, t3, 0x10872 <gz_unpack+0x172>
   10864: 004aaa83     	lw	s5, 0x4(s5)
   10868: 40800433     	neg	s0, s0
   1086c: 008a9433     	sll	s0, s5, s0
   10870: 8fc1         	or	a5, a5, s0
   10872: 8bfd         	andi	a5, a5, 0x1f
   10874: 97c6         	add	a5, a5, a7
   10876: 0007c403     	lbu	s0, 0x0(a5)
   1087a: 800d         	srli	s0, s0, 0x3
   1087c: 108eef63     	bltu	t4, s0, 0x1099a <.Ltmp13+0x32>
   10880: 00548b93     	addi	s7, s1, 0x5
   10884: 05e46b63     	bltu	s0, t5, 0x108da <gz_unpack+0x1da>
   10888: 005bd793     	srli	a5, s7, 0x5
   1088c: 078a         	slli	a5, a5, 0x2
   1088e: 00f50c33     	add	s8, a0, a5
   10892: 000c2a83     	lw	s5, 0x0(s8)
   10896: 00145793     	srli	a5, s0, 0x1
   1089a: 17fd         	addi	a5, a5, -0x1
   1089c: 01fbf493     	andi	s1, s7, 0x1f
   108a0: 00f48cb3     	add	s9, s1, a5
   108a4: 017adab3     	srl	s5, s5, s7
   108a8: 01fcea63     	bltu	s9, t6, 0x108bc <gz_unpack+0x1bc>
   108ac: 004c2c03     	lw	s8, 0x4(s8)
   108b0: 409004b3     	neg	s1, s1
   108b4: 009c14b3     	sll	s1, s8, s1
   108b8: 009aeab3     	or	s5, s5, s1
   108bc: 8805         	andi	s0, s0, 0x1
   108be: 00f994b3     	sll	s1, s3, a5
   108c2: 0409         	addi	s0, s0, 0x2
   108c4: 14fd         	addi	s1, s1, -0x1
   108c6: 00f41433     	sll	s0, s0, a5
   108ca: 009af4b3     	and	s1, s5, s1
   108ce: 9426         	add	s0, s0, s1
   108d0: 0405         	addi	s0, s0, 0x1
   108d2: 9bbe         	add	s7, s7, a5
   108d4: 0c8d6363     	bltu	s10, s0, 0x1099a <.Ltmp13+0x32>
   108d8: a021         	j	0x108e0 <gz_unpack+0x1e0>
   108da: 0405         	addi	s0, s0, 0x1
   108dc: 0a8d6f63     	bltu	s10, s0, 0x1099a <.Ltmp13+0x32>
   108e0: 41a687b3     	sub	a5, a3, s10
   108e4: 0b47eb63     	bltu	a5, s4, 0x1099a <.Ltmp13+0x32>
   108e8: ec0a08e3     	beqz	s4, 0x107b8 <gz_unpack+0xb8>
   108ec: 014d67b3     	or	a5, s10, s4
   108f0: 83f1         	srli	a5, a5, 0x1c
   108f2: efa5         	bnez	a5, 0x1096a <.Ltmp13+0x2>
   108f4: fff40793     	addi	a5, s0, -0x1
   108f8: 07a7f963     	bgeu	a5, s10, 0x1096a <.Ltmp13+0x2>
   108fc: 060a0763     	beqz	s4, 0x1096a <.Ltmp13+0x2>
   10900: 01a607b3     	add	a5, a2, s10
   10904: 9d52         	add	s10, s10, s4
   10906: 41a004b3     	neg	s1, s10
   1090a: 40878ab3     	sub	s5, a5, s0
   1090e: 888d         	andi	s1, s1, 0x3
   10910: 4411         	li	s0, 0x4
   10912: 028a6a63     	bltu	s4, s0, 0x10946 <.Ltmp10>
   10916: 000ac403     	lbu	s0, 0x0(s5)
   1091a: 1a71         	addi	s4, s4, -0x4
   1091c: 00878023     	sb	s0, 0x0(a5)
   10920: 001ac403     	lbu	s0, 0x1(s5)
   10924: 0791         	addi	a5, a5, 0x4
   10926: fe878ea3     	sb	s0, -0x3(a5)
   1092a: 002ac403     	lbu	s0, 0x2(s5)
   1092e: 0a91         	addi	s5, s5, 0x4
   10930: fe878f23     	sb	s0, -0x2(a5)
   10934: fffac403     	lbu	s0, -0x1(s5)
   10938: fe878fa3     	sb	s0, -0x1(a5)
   1093c: 4411         	li	s0, 0x4
   1093e: fc8a7ce3     	bgeu	s4, s0, 0x10916 <gz_unpack+0x216>
   10942: 000a0b63     	beqz	s4, 0x10958 <.Ltmp12>

00010946 <.Ltmp10>:
   10946: 000ac403     	lbu	s0, 0x0(s5)
   1094a: 0a85         	addi	s5, s5, 0x1
   1094c: 00878023     	sb	s0, 0x0(a5)
   10950: 0785         	addi	a5, a5, 0x1
   10952: 1a7d         	addi	s4, s4, -0x1
   10954: fe0a19e3     	bnez	s4, 0x10946 <.Ltmp10>

00010958 <.Ltmp12>:
   10958: c881         	beqz	s1, 0x10968 <.Ltmp13>
   1095a: 00978a33     	add	s4, a5, s1
   1095e: 00078023     	sb	zero, 0x0(a5)
   10962: 0785         	addi	a5, a5, 0x1
   10964: ff479de3     	bne	a5, s4, 0x1095e <.Ltmp12+0x6>

00010968 <.Ltmp13>:
   10968: bd81         	j	0x107b8 <gz_unpack+0xb8>
   1096a: 40800ab3     	neg	s5, s0
   1096e: 1a7d         	addi	s4, s4, -0x1
   10970: 01aa87b3     	add	a5, s5, s10
   10974: 97b2         	add	a5, a5, a2
   10976: 0007c483     	lbu	s1, 0x0(a5)
   1097a: 003d7713     	andi	a4, s10, 0x3
   1097e: 016d77b3     	and	a5, s10, s6
   10982: 8452         	mv	s0, s4
   10984: 97b2         	add	a5, a5, a2
   10986: e319         	bnez	a4, 0x1098c <.Ltmp13+0x24>
   10988: 0007a023     	sw	zero, 0x0(a5)
   1098c: 00978023     	sb	s1, 0x0(a5)
   10990: 0d05         	addi	s10, s10, 0x1
   10992: fff40a13     	addi	s4, s0, -0x1
   10996: fc69         	bnez	s0, 0x10970 <.Ltmp13+0x8>
   10998: b505         	j	0x107b8 <gz_unpack+0xb8>
   1099a: 4501         	li	a0, 0x0
   1099c: 5432         	lw	s0, 0x2c(sp)
   1099e: 54a2         	lw	s1, 0x28(sp)
   109a0: 5912         	lw	s2, 0x24(sp)
   109a2: 5982         	lw	s3, 0x20(sp)
   109a4: 4a72         	lw	s4, 0x1c(sp)
   109a6: 4ae2         	lw	s5, 0x18(sp)
   109a8: 4b52         	lw	s6, 0x14(sp)
   109aa: 4bc2         	lw	s7, 0x10(sp)
   109ac: 4c32         	lw	s8, 0xc(sp)
   109ae: 4ca2         	lw	s9, 0x8(sp)
   109b0: 4d12         	lw	s10, 0x4(sp)
   109b2: 6145         	addi	sp, sp, 0x30
   109b4: 8082         	ret
   109b6: 0b9d         	addi	s7, s7, 0x7
   109b8: 00bbc533     	xor	a0, s7, a1
   109bc: 01a6c5b3     	xor	a1, a3, s10
   109c0: 810d         	srli	a0, a0, 0x3
   109c2: 8d4d         	or	a0, a0, a1
   109c4: 00153513     	seqz	a0, a0
   109c8: bfd1         	j	0x1099c <.Ltmp13+0x34>

000109ca <gz_decode>:
   109ca: 1101         	addi	sp, sp, -0x20
   109cc: ce06         	sw	ra, 0x1c(sp)
   109ce: cc22         	sw	s0, 0x18(sp)
   109d0: ca26         	sw	s1, 0x14(sp)
   109d2: c84a         	sw	s2, 0x10(sp)
   109d4: c64e         	sw	s3, 0xc(sp)
   109d6: c452         	sw	s4, 0x8(sp)
   109d8: c256         	sw	s5, 0x4(sp)
   109da: c05a         	sw	s6, 0x0(sp)
   109dc: 8a32         	mv	s4, a2
   109de: 84ae         	mv	s1, a1
   109e0: 6589         	lui	a1, 0x2
   109e2: fec48613     	addi	a2, s1, -0x14
   109e6: 15b1         	addi	a1, a1, -0x14
   109e8: 04c5e263     	bltu	a1, a2, 0x10a2c <gz_decode+0x62>
   109ec: 8936         	mv	s2, a3
   109ee: 8b2a         	mv	s6, a0
   109f0: 4100         	lw	s0, 0x0(a0)
   109f2: 05000593     	li	a1, 0x50
   109f6: 460d         	li	a2, 0x3
   109f8: 498d         	li	s3, 0x3
   109fa: 319d         	jal	0x10660 <gz_get>
   109fc: 000895b7     	lui	a1, 0x89
   10a00: b1f58593     	addi	a1, a1, -0x4e1
   10a04: 02b41463     	bne	s0, a1, 0x10a2c <gz_decode+0x62>
   10a08: 03351263     	bne	a0, s3, 0x10a2c <gz_decode+0x62>
   10a0c: 048e         	slli	s1, s1, 0x3
   10a0e: fe048593     	addi	a1, s1, -0x20
   10a12: 4641         	li	a2, 0x10
   10a14: 855a         	mv	a0, s6
   10a16: 31a9         	jal	0x10660 <gz_get>
   10a18: 89aa         	mv	s3, a0
   10a1a: ff048593     	addi	a1, s1, -0x10
   10a1e: 4641         	li	a2, 0x10
   10a20: 855a         	mv	a0, s6
   10a22: 393d         	jal	0x10660 <gz_get>
   10a24: 6585         	lui	a1, 0x1
   10a26: 0135e363     	bltu	a1, s3, 0x10a2c <gz_decode+0x62>
   10a2a: cd01         	beqz	a0, 0x10a42 <gz_decode+0x78>
   10a2c: 4501         	li	a0, 0x0
   10a2e: 40f2         	lw	ra, 0x1c(sp)
   10a30: 4462         	lw	s0, 0x18(sp)
   10a32: 44d2         	lw	s1, 0x14(sp)
   10a34: 4942         	lw	s2, 0x10(sp)
   10a36: 49b2         	lw	s3, 0xc(sp)
   10a38: 4a22         	lw	s4, 0x8(sp)
   10a3a: 4a92         	lw	s5, 0x4(sp)
   10a3c: 4b02         	lw	s6, 0x0(sp)
   10a3e: 6105         	addi	sp, sp, 0x20
   10a40: 8082         	ret
   10a42: fc048493     	addi	s1, s1, -0x40
   10a46: 855a         	mv	a0, s6
   10a48: 85a6         	mv	a1, s1
   10a4a: 8652         	mv	a2, s4
   10a4c: 86ce         	mv	a3, s3
   10a4e: 394d         	jal	0x10700 <gz_unpack>
   10a50: dd79         	beqz	a0, 0x10a2e <gz_decode+0x64>
   10a52: 4641         	li	a2, 0x10
   10a54: 855a         	mv	a0, s6
   10a56: 85a6         	mv	a1, s1
   10a58: 3121         	jal	0x10660 <gz_get>
   10a5a: 8aaa         	mv	s5, a0
   10a5c: 01048593     	addi	a1, s1, 0x10
   10a60: 4641         	li	a2, 0x10
   10a62: 855a         	mv	a0, s6
   10a64: 3ef5         	jal	0x10660 <gz_get>
   10a66: 0542         	slli	a0, a0, 0x10
   10a68: 00aae433     	or	s0, s5, a0
   10a6c: 8552         	mv	a0, s4
   10a6e: 85ce         	mv	a1, s3
   10a70: 864a         	mv	a2, s2
   10a72: d96ff0ef     	jal	0x10008 <gz_crc>
   10a76: 8d21         	xor	a0, a0, s0
   10a78: 00153513     	seqz	a0, a0
   10a7c: bf4d         	j	0x10a2e <gz_decode+0x64>
