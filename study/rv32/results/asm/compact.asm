
build/rv32/rv32imc-compact.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <gz_byte>:
   10000: 952e         	add	a0, a0, a1
   10002: 00054503     	lbu	a0, 0x0(a0)
   10006: 8082         	ret

00010008 <gz_crc>:
   10008: 000126b7     	lui	a3, 0x12
   1000c: de068693     	addi	a3, a3, -0x220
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
   10156: ce068693     	addi	a3, a3, -0x320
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
   101c0: 04d67263     	bgeu	a2, a3, 0x10204 <gz_symbol+0x48>
   101c4: 000126b7     	lui	a3, 0x12
   101c8: 96b2         	add	a3, a3, a2
   101ca: d106c683     	lbu	a3, -0x2f0(a3)
   101ce: 0055d713     	srli	a4, a1, 0x5
   101d2: 01f5f613     	andi	a2, a1, 0x1f
   101d6: 070a         	slli	a4, a4, 0x2
   101d8: e609         	bnez	a2, 0x101e2 <gz_symbol+0x26>
   101da: 00e507b3     	add	a5, a0, a4
   101de: 0007a023     	sw	zero, 0x0(a5)
   101e2: 953a         	add	a0, a0, a4
   101e4: 4118         	lw	a4, 0x0(a0)
   101e6: 00c697b3     	sll	a5, a3, a2
   101ea: 8f5d         	or	a4, a4, a5
   101ec: 47e5         	li	a5, 0x19
   101ee: c118         	sw	a4, 0x0(a0)
   101f0: 00f66763     	bltu	a2, a5, 0x101fe <gz_symbol+0x42>
   101f4: 40c00633     	neg	a2, a2
   101f8: 00c6d633     	srl	a2, a3, a2
   101fc: c150         	sw	a2, 0x4(a0)
   101fe: 00858513     	addi	a0, a1, 0x8
   10202: 8082         	ret
   10204: 10000693     	li	a3, 0x100
   10208: 04d67563     	bgeu	a2, a3, 0x10252 <gz_symbol+0x96>
   1020c: 000126b7     	lui	a3, 0x12
   10210: 96b2         	add	a3, a3, a2
   10212: ce06c683     	lbu	a3, -0x320(a3)
   10216: 00169613     	slli	a2, a3, 0x1
   1021a: 0055d713     	srli	a4, a1, 0x5
   1021e: 01f5f693     	andi	a3, a1, 0x1f
   10222: 0605         	addi	a2, a2, 0x1
   10224: 070a         	slli	a4, a4, 0x2
   10226: e689         	bnez	a3, 0x10230 <gz_symbol+0x74>
   10228: 00e507b3     	add	a5, a0, a4
   1022c: 0007a023     	sw	zero, 0x0(a5)
   10230: 953a         	add	a0, a0, a4
   10232: 4118         	lw	a4, 0x0(a0)
   10234: 00d617b3     	sll	a5, a2, a3
   10238: 8f5d         	or	a4, a4, a5
   1023a: 47e1         	li	a5, 0x18
   1023c: c118         	sw	a4, 0x0(a0)
   1023e: 00f6e763     	bltu	a3, a5, 0x1024c <gz_symbol+0x90>
   10242: 40d006b3     	neg	a3, a3
   10246: 00d65633     	srl	a2, a2, a3
   1024a: c150         	sw	a2, 0x4(a0)
   1024c: 00958513     	addi	a0, a1, 0x9
   10250: 8082         	ret
   10252: 11800693     	li	a3, 0x118
   10256: 04d67963     	bgeu	a2, a3, 0x102a8 <gz_symbol+0xec>
   1025a: f0060613     	addi	a2, a2, -0x100
   1025e: 0ff67613     	zext.b	a2, a2
   10262: 000126b7     	lui	a3, 0x12
   10266: 96b2         	add	a3, a3, a2
   10268: ce06c683     	lbu	a3, -0x320(a3)
   1026c: 00869613     	slli	a2, a3, 0x8
   10270: 0055d713     	srli	a4, a1, 0x5
   10274: 01f5f693     	andi	a3, a1, 0x1f
   10278: 8225         	srli	a2, a2, 0x9
   1027a: 070a         	slli	a4, a4, 0x2
   1027c: e689         	bnez	a3, 0x10286 <gz_symbol+0xca>
   1027e: 00e507b3     	add	a5, a0, a4
   10282: 0007a023     	sw	zero, 0x0(a5)
   10286: 953a         	add	a0, a0, a4
   10288: 4118         	lw	a4, 0x0(a0)
   1028a: 00d617b3     	sll	a5, a2, a3
   1028e: 8f5d         	or	a4, a4, a5
   10290: 47e9         	li	a5, 0x1a
   10292: c118         	sw	a4, 0x0(a0)
   10294: 00f6e763     	bltu	a3, a5, 0x102a2 <gz_symbol+0xe6>
   10298: 40d006b3     	neg	a3, a3
   1029c: 00d65633     	srl	a2, a2, a3
   102a0: c150         	sw	a2, 0x4(a0)
   102a2: 00758513     	addi	a0, a1, 0x7
   102a6: 8082         	ret
   102a8: fa860613     	addi	a2, a2, -0x58
   102ac: 0ff67693     	zext.b	a3, a2
   102b0: 00012637     	lui	a2, 0x12
   102b4: 9636         	add	a2, a2, a3
   102b6: ce064603     	lbu	a2, -0x320(a2)
   102ba: 0055d713     	srli	a4, a1, 0x5
   102be: 01f5f693     	andi	a3, a1, 0x1f
   102c2: 070a         	slli	a4, a4, 0x2
   102c4: e689         	bnez	a3, 0x102ce <gz_symbol+0x112>
   102c6: 00e507b3     	add	a5, a0, a4
   102ca: 0007a023     	sw	zero, 0x0(a5)
   102ce: 953a         	add	a0, a0, a4
   102d0: 4118         	lw	a4, 0x0(a0)
   102d2: 00d617b3     	sll	a5, a2, a3
   102d6: 8f5d         	or	a4, a4, a5
   102d8: 47e5         	li	a5, 0x19
   102da: c118         	sw	a4, 0x0(a0)
   102dc: f2f6e1e3     	bltu	a3, a5, 0x101fe <gz_symbol+0x42>
   102e0: 40d006b3     	neg	a3, a3
   102e4: 00d65633     	srl	a2, a2, a3
   102e8: bf11         	j	0x101fc <gz_symbol+0x40>

000102ea <gz_length>:
   102ea: 1101         	addi	sp, sp, -0x20
   102ec: ce06         	sw	ra, 0x1c(sp)
   102ee: cc22         	sw	s0, 0x18(sp)
   102f0: ca26         	sw	s1, 0x14(sp)
   102f2: c84a         	sw	s2, 0x10(sp)
   102f4: c64e         	sw	s3, 0xc(sp)
   102f6: efe60693     	addi	a3, a2, -0x102
   102fa: 892a         	mv	s2, a0
   102fc: e681         	bnez	a3, 0x10304 <gz_length+0x1a>
   102fe: 11d00613     	li	a2, 0x11d
   10302: a801         	j	0x10312 <gz_length+0x28>
   10304: ffd60413     	addi	s0, a2, -0x3
   10308: 4521         	li	a0, 0x8
   1030a: 00a47d63     	bgeu	s0, a0, 0x10324 <gz_length+0x3a>
   1030e: 0fe60613     	addi	a2, a2, 0xfe
   10312: 854a         	mv	a0, s2
   10314: 3565         	jal	0x101bc <gz_symbol>
   10316: 40f2         	lw	ra, 0x1c(sp)
   10318: 4462         	lw	s0, 0x18(sp)
   1031a: 44d2         	lw	s1, 0x14(sp)
   1031c: 4942         	lw	s2, 0x10(sp)
   1031e: 49b2         	lw	s3, 0xc(sp)
   10320: 6105         	addi	sp, sp, 0x20
   10322: 8082         	ret
   10324: 00145613     	srli	a2, s0, 0x1
   10328: 4985         	li	s3, 0x1
   1032a: 4485         	li	s1, 0x1
   1032c: 00a66963     	bltu	a2, a0, 0x1033e <gz_length+0x54>
   10330: 4485         	li	s1, 0x1
   10332: 451d         	li	a0, 0x7
   10334: 0485         	addi	s1, s1, 0x1
   10336: 00945633     	srl	a2, s0, s1
   1033a: fec56de3     	bltu	a0, a2, 0x10334 <gz_length+0x4a>
   1033e: 00249513     	slli	a0, s1, 0x2
   10342: 00945633     	srl	a2, s0, s1
   10346: 9532         	add	a0, a0, a2
   10348: 10150613     	addi	a2, a0, 0x101
   1034c: 854a         	mv	a0, s2
   1034e: 35bd         	jal	0x101bc <gz_symbol>
   10350: 009995b3     	sll	a1, s3, s1
   10354: 15fd         	addi	a1, a1, -0x1
   10356: 00555693     	srli	a3, a0, 0x5
   1035a: 01f57613     	andi	a2, a0, 0x1f
   1035e: 8de1         	and	a1, a1, s0
   10360: 068a         	slli	a3, a3, 0x2
   10362: e609         	bnez	a2, 0x1036c <gz_length+0x82>
   10364: 00d90733     	add	a4, s2, a3
   10368: 00072023     	sw	zero, 0x0(a4)
   1036c: 9936         	add	s2, s2, a3
   1036e: 844a         	mv	s0, s2
   10370: 4014         	lw	a3, 0x0(s0)
   10372: 00c59733     	sll	a4, a1, a2
   10376: 8ed9         	or	a3, a3, a4
   10378: 00960733     	add	a4, a2, s1
   1037c: 02100793     	li	a5, 0x21
   10380: c014         	sw	a3, 0x0(s0)
   10382: 00f76863     	bltu	a4, a5, 0x10392 <gz_length+0xa8>
   10386: 40c00633     	neg	a2, a2
   1038a: 00c5d5b3     	srl	a1, a1, a2
   1038e: 00b92223     	sw	a1, 0x4(s2)
   10392: 9526         	add	a0, a0, s1
   10394: b749         	j	0x10316 <gz_length+0x2c>

00010396 <gz_distance>:
   10396: fff60693     	addi	a3, a2, -0x1
   1039a: 4611         	li	a2, 0x4
   1039c: 04c6f763     	bgeu	a3, a2, 0x103ea <gz_distance+0x54>
   103a0: 0ff6f613     	zext.b	a2, a3
   103a4: 000126b7     	lui	a3, 0x12
   103a8: 96b2         	add	a3, a3, a2
   103aa: ce06c683     	lbu	a3, -0x320(a3)
   103ae: 00869613     	slli	a2, a3, 0x8
   103b2: 0055d713     	srli	a4, a1, 0x5
   103b6: 01f5f693     	andi	a3, a1, 0x1f
   103ba: 822d         	srli	a2, a2, 0xb
   103bc: 070a         	slli	a4, a4, 0x2
   103be: e689         	bnez	a3, 0x103c8 <gz_distance+0x32>
   103c0: 00e507b3     	add	a5, a0, a4
   103c4: 0007a023     	sw	zero, 0x0(a5)
   103c8: 953a         	add	a0, a0, a4
   103ca: 4118         	lw	a4, 0x0(a0)
   103cc: 00d617b3     	sll	a5, a2, a3
   103d0: 8f5d         	or	a4, a4, a5
   103d2: 47f1         	li	a5, 0x1c
   103d4: c118         	sw	a4, 0x0(a0)
   103d6: 00f6e763     	bltu	a3, a5, 0x103e4 <gz_distance+0x4e>
   103da: 40d006b3     	neg	a3, a3
   103de: 00d65633     	srl	a2, a2, a3
   103e2: c150         	sw	a2, 0x4(a0)
   103e4: 00558513     	addi	a0, a1, 0x5
   103e8: 8082         	ret
   103ea: 0016d713     	srli	a4, a3, 0x1
   103ee: 00c76a63     	bltu	a4, a2, 0x10402 <gz_distance+0x6c>
   103f2: 4605         	li	a2, 0x1
   103f4: 470d         	li	a4, 0x3
   103f6: 0605         	addi	a2, a2, 0x1
   103f8: 00c6d7b3     	srl	a5, a3, a2
   103fc: fef76de3     	bltu	a4, a5, 0x103f6 <gz_distance+0x60>
   10400: a011         	j	0x10404 <gz_distance+0x6e>
   10402: 4605         	li	a2, 0x1
   10404: 00161713     	slli	a4, a2, 0x1
   10408: 00c6d7b3     	srl	a5, a3, a2
   1040c: 973e         	add	a4, a4, a5
   1040e: 0ff77713     	zext.b	a4, a4
   10412: 000127b7     	lui	a5, 0x12
   10416: 97ba         	add	a5, a5, a4
   10418: ce07c783     	lbu	a5, -0x320(a5)
   1041c: 00879813     	slli	a6, a5, 0x8
   10420: 0055d713     	srli	a4, a1, 0x5
   10424: 01f5f793     	andi	a5, a1, 0x1f
   10428: 00b85813     	srli	a6, a6, 0xb
   1042c: 00271893     	slli	a7, a4, 0x2
   10430: e789         	bnez	a5, 0x1043a <gz_distance+0xa4>
   10432: 01150733     	add	a4, a0, a7
   10436: 00072023     	sw	zero, 0x0(a4)
   1043a: 011502b3     	add	t0, a0, a7
   1043e: 0002a883     	lw	a7, 0x0(t0)
   10442: 00f81733     	sll	a4, a6, a5
   10446: 00e8e733     	or	a4, a7, a4
   1044a: 48f1         	li	a7, 0x1c
   1044c: 00e2a023     	sw	a4, 0x0(t0)
   10450: 0117e863     	bltu	a5, a7, 0x10460 <gz_distance+0xca>
   10454: 40f00733     	neg	a4, a5
   10458: 00e85733     	srl	a4, a6, a4
   1045c: 00e2a223     	sw	a4, 0x4(t0)
   10460: 4705         	li	a4, 0x1
   10462: 00c71733     	sll	a4, a4, a2
   10466: 0595         	addi	a1, a1, 0x5
   10468: fff70813     	addi	a6, a4, -0x1
   1046c: 0055d793     	srli	a5, a1, 0x5
   10470: 01f5f713     	andi	a4, a1, 0x1f
   10474: 0106f833     	and	a6, a3, a6
   10478: 00279693     	slli	a3, a5, 0x2
   1047c: e709         	bnez	a4, 0x10486 <gz_distance+0xf0>
   1047e: 00d507b3     	add	a5, a0, a3
   10482: 0007a023     	sw	zero, 0x0(a5)
   10486: 9536         	add	a0, a0, a3
   10488: 4114         	lw	a3, 0x0(a0)
   1048a: 00e817b3     	sll	a5, a6, a4
   1048e: 8edd         	or	a3, a3, a5
   10490: 00c707b3     	add	a5, a4, a2
   10494: 02100893     	li	a7, 0x21
   10498: c114         	sw	a3, 0x0(a0)
   1049a: 0117e763     	bltu	a5, a7, 0x104a8 <gz_distance+0x112>
   1049e: 40e006b3     	neg	a3, a4
   104a2: 00d856b3     	srl	a3, a6, a3
   104a6: c154         	sw	a3, 0x4(a0)
   104a8: 00c58533     	add	a0, a1, a2
   104ac: 8082         	ret

000104ae <gz_match>:
   104ae: 02d5fe63     	bgeu	a1, a3, 0x104ea <gz_match+0x3c>
   104b2: 4781         	li	a5, 0x0
   104b4: 00b508b3     	add	a7, a0, a1
   104b8: 00c50733     	add	a4, a0, a2
   104bc: 0585         	addi	a1, a1, 0x1
   104be: 10100813     	li	a6, 0x101
   104c2: 853e         	mv	a0, a5
   104c4: 97c6         	add	a5, a5, a7
   104c6: 00a70633     	add	a2, a4, a0
   104ca: 0007c783     	lbu	a5, 0x0(a5)
   104ce: 00064603     	lbu	a2, 0x0(a2)
   104d2: 00c79b63     	bne	a5, a2, 0x104e8 <gz_match+0x3a>
   104d6: 00150793     	addi	a5, a0, 0x1
   104da: 00f86663     	bltu	a6, a5, 0x104e6 <gz_match+0x38>
   104de: 00a58633     	add	a2, a1, a0
   104e2: fed660e3     	bltu	a2, a3, 0x104c2 <gz_match+0x14>
   104e6: 0505         	addi	a0, a0, 0x1
   104e8: 8082         	ret
   104ea: 4501         	li	a0, 0x0
   104ec: 8082         	ret

000104ee <gz_block>:
   104ee: 7139         	addi	sp, sp, -0x40
   104f0: de06         	sw	ra, 0x3c(sp)
   104f2: dc22         	sw	s0, 0x38(sp)
   104f4: da26         	sw	s1, 0x34(sp)
   104f6: d84a         	sw	s2, 0x30(sp)
   104f8: d64e         	sw	s3, 0x2c(sp)
   104fa: d452         	sw	s4, 0x28(sp)
   104fc: d256         	sw	s5, 0x24(sp)
   104fe: d05a         	sw	s6, 0x20(sp)
   10500: ce5e         	sw	s7, 0x1c(sp)
   10502: cc62         	sw	s8, 0x18(sp)
   10504: ca66         	sw	s9, 0x14(sp)
   10506: c86a         	sw	s10, 0x10(sp)
   10508: c66e         	sw	s11, 0xc(sp)
   1050a: 89b2         	mv	s3, a2
   1050c: 8dae         	mv	s11, a1
   1050e: 8a2a         	mv	s4, a0
   10510: 6505         	lui	a0, 0x1
   10512: 9536         	add	a0, a0, a3
   10514: 85b6         	mv	a1, a3
   10516: 0005a023     	sw	zero, 0x0(a1)
   1051a: 0005a223     	sw	zero, 0x4(a1)
   1051e: 0005a423     	sw	zero, 0x8(a1)
   10522: 0005a623     	sw	zero, 0xc(a1)
   10526: 05c1         	addi	a1, a1, 0x10
   10528: fea597e3     	bne	a1, a0, 0x10516 <gz_block+0x28>
   1052c: 4608         	lw	a0, 0x8(a2)
   1052e: 000305b7     	lui	a1, 0x30
   10532: 8d4d         	or	a0, a0, a1
   10534: c608         	sw	a0, 0x8(a2)
   10536: 2c0d8263     	beqz	s11, 0x107fa <.Ltmp6+0x1e8>
   1053a: 8936         	mv	s2, a3
   1053c: 4401         	li	s0, 0x0
   1053e: 05300593     	li	a1, 0x53
   10542: 0fb00a93     	li	s5, 0xfb
   10546: 4b7d         	li	s6, 0x1f
   10548: 4b89         	li	s7, 0x2
   1054a: 0a300c93     	li	s9, 0xa3
   1054e: 00240613     	addi	a2, s0, 0x2
   10552: 008a0533     	add	a0, s4, s0
   10556: 11b67263     	bgeu	a2, s11, 0x1065a <.Ltmp6+0x48>
   1055a: 00054603     	lbu	a2, 0x0(a0)
   1055e: 00154683     	lbu	a3, 0x1(a0)
   10562: 00254703     	lbu	a4, 0x2(a0)
   10566: 03560633     	mul	a2, a2, s5
   1056a: 036686b3     	mul	a3, a3, s6
   1056e: 96ba         	add	a3, a3, a4
   10570: 9636         	add	a2, a2, a3
   10572: 3ff67613     	andi	a2, a2, 0x3ff
   10576: 060a         	slli	a2, a2, 0x2
   10578: 00c906b3     	add	a3, s2, a2
   1057c: 0006ad03     	lw	s10, 0x0(a3)
   10580: 00140613     	addi	a2, s0, 0x1
   10584: c290         	sw	a2, 0x0(a3)
   10586: 0c0d0a63     	beqz	s10, 0x1065a <.Ltmp6+0x48>
   1058a: 014d06b3     	add	a3, s10, s4
   1058e: 00054703     	lbu	a4, 0x0(a0)
   10592: fff6c783     	lbu	a5, -0x1(a3)
   10596: 0cf71263     	bne	a4, a5, 0x1065a <.Ltmp6+0x48>
   1059a: 40cd8733     	sub	a4, s11, a2
   1059e: 10100793     	li	a5, 0x101
   105a2: 00f76463     	bltu	a4, a5, 0x105aa <gz_block+0xbc>
   105a6: 10100713     	li	a4, 0x101
   105aa: 0bb67863     	bgeu	a2, s11, 0x1065a <.Ltmp6+0x48>
   105ae: 16fd         	addi	a3, a3, -0x1
   105b0: 862a         	mv	a2, a0
   105b2: 4791         	li	a5, 0x4
   105b4: 04f76163     	bltu	a4, a5, 0x105f6 <.Ltmp4>

000105b8 <.Ltmp5>:
   105b8: 00164783     	lbu	a5, 0x1(a2)
   105bc: 0016c483     	lbu	s1, 0x1(a3)
   105c0: 04979963     	bne	a5, s1, 0x10612 <.Ltmp6>
   105c4: 00264783     	lbu	a5, 0x2(a2)
   105c8: 0026c483     	lbu	s1, 0x2(a3)
   105cc: 04979263     	bne	a5, s1, 0x10610 <.Ltmp7>
   105d0: 00364783     	lbu	a5, 0x3(a2)
   105d4: 0036c483     	lbu	s1, 0x3(a3)
   105d8: 02979b63     	bne	a5, s1, 0x1060e <.Ltmp8>
   105dc: 00464783     	lbu	a5, 0x4(a2)
   105e0: 0046c483     	lbu	s1, 0x4(a3)
   105e4: 02979463     	bne	a5, s1, 0x1060c <.Ltmp9>
   105e8: 0611         	addi	a2, a2, 0x4
   105ea: 0691         	addi	a3, a3, 0x4
   105ec: 1771         	addi	a4, a4, -0x4
   105ee: 4791         	li	a5, 0x4
   105f0: fcf774e3     	bgeu	a4, a5, 0x105b8 <.Ltmp5>
   105f4: cf19         	beqz	a4, 0x10612 <.Ltmp6>

000105f6 <.Ltmp4>:
   105f6: 00164783     	lbu	a5, 0x1(a2)
   105fa: 0016c483     	lbu	s1, 0x1(a3)
   105fe: 00979a63     	bne	a5, s1, 0x10612 <.Ltmp6>
   10602: 0605         	addi	a2, a2, 0x1
   10604: 0685         	addi	a3, a3, 0x1
   10606: 177d         	addi	a4, a4, -0x1
   10608: f77d         	bnez	a4, 0x105f6 <.Ltmp4>
   1060a: a021         	j	0x10612 <.Ltmp6>

0001060c <.Ltmp9>:
   1060c: 0605         	addi	a2, a2, 0x1

0001060e <.Ltmp8>:
   1060e: 0605         	addi	a2, a2, 0x1

00010610 <.Ltmp7>:
   10610: 0605         	addi	a2, a2, 0x1

00010612 <.Ltmp6>:
   10612: 0605         	addi	a2, a2, 0x1
   10614: 40a60c33     	sub	s8, a2, a0
   10618: 058bf163     	bgeu	s7, s8, 0x1065a <.Ltmp6+0x48>
   1061c: efec0513     	addi	a0, s8, -0x102
   10620: e531         	bnez	a0, 0x1066c <.Ltmp6+0x5a>
   10622: 0055d613     	srli	a2, a1, 0x5
   10626: 01f5f513     	andi	a0, a1, 0x1f
   1062a: 060a         	slli	a2, a2, 0x2
   1062c: e509         	bnez	a0, 0x10636 <.Ltmp6+0x24>
   1062e: 00c986b3     	add	a3, s3, a2
   10632: 0006a023     	sw	zero, 0x0(a3)
   10636: 964e         	add	a2, a2, s3
   10638: 4214         	lw	a3, 0x0(a2)
   1063a: 00ac9733     	sll	a4, s9, a0
   1063e: 8ed9         	or	a3, a3, a4
   10640: c214         	sw	a3, 0x0(a2)
   10642: 46e5         	li	a3, 0x19
   10644: 4791         	li	a5, 0x4
   10646: 00d56763     	bltu	a0, a3, 0x10654 <.Ltmp6+0x42>
   1064a: 40a00533     	neg	a0, a0
   1064e: 00acd533     	srl	a0, s9, a0
   10652: c248         	sw	a0, 0x4(a2)
   10654: 00858513     	addi	a0, a1, 0x8
   10658: a871         	j	0x106f4 <.Ltmp6+0xe2>
   1065a: 00054603     	lbu	a2, 0x0(a0)
   1065e: 0405         	addi	s0, s0, 0x1
   10660: 854e         	mv	a0, s3
   10662: 3ea9         	jal	0x101bc <gz_symbol>
   10664: 85aa         	mv	a1, a0
   10666: efb464e3     	bltu	s0, s11, 0x1054e <gz_block+0x60>
   1066a: aa51         	j	0x107fe <.Ltmp6+0x1ec>
   1066c: ffdc0c93     	addi	s9, s8, -0x3
   10670: 4621         	li	a2, 0x8
   10672: 00ccf763     	bgeu	s9, a2, 0x10680 <.Ltmp6+0x6e>
   10676: 0fec0613     	addi	a2, s8, 0xfe
   1067a: 854e         	mv	a0, s3
   1067c: 3681         	jal	0x101bc <gz_symbol>
   1067e: a885         	j	0x106ee <.Ltmp6+0xdc>
   10680: 4b85         	li	s7, 0x1
   10682: 001cd513     	srli	a0, s9, 0x1
   10686: 00c56863     	bltu	a0, a2, 0x10696 <.Ltmp6+0x84>
   1068a: 461d         	li	a2, 0x7
   1068c: 0b85         	addi	s7, s7, 0x1
   1068e: 017cd533     	srl	a0, s9, s7
   10692: fea66de3     	bltu	a2, a0, 0x1068c <.Ltmp6+0x7a>
   10696: 002b9513     	slli	a0, s7, 0x2
   1069a: 017cd633     	srl	a2, s9, s7
   1069e: 9532         	add	a0, a0, a2
   106a0: 10150613     	addi	a2, a0, 0x101
   106a4: 854e         	mv	a0, s3
   106a6: 3e19         	jal	0x101bc <gz_symbol>
   106a8: 00555613     	srli	a2, a0, 0x5
   106ac: 01f57593     	andi	a1, a0, 0x1f
   106b0: 060a         	slli	a2, a2, 0x2
   106b2: e589         	bnez	a1, 0x106bc <.Ltmp6+0xaa>
   106b4: 00c986b3     	add	a3, s3, a2
   106b8: 0006a023     	sw	zero, 0x0(a3)
   106bc: 964e         	add	a2, a2, s3
   106be: 4685         	li	a3, 0x1
   106c0: 017696b3     	sll	a3, a3, s7
   106c4: 4218         	lw	a4, 0x0(a2)
   106c6: 16fd         	addi	a3, a3, -0x1
   106c8: 00dcf6b3     	and	a3, s9, a3
   106cc: 00b697b3     	sll	a5, a3, a1
   106d0: 8f5d         	or	a4, a4, a5
   106d2: 017587b3     	add	a5, a1, s7
   106d6: c218         	sw	a4, 0x0(a2)
   106d8: 02100713     	li	a4, 0x21
   106dc: 00e7e763     	bltu	a5, a4, 0x106ea <.Ltmp6+0xd8>
   106e0: 40b005b3     	neg	a1, a1
   106e4: 00b6d5b3     	srl	a1, a3, a1
   106e8: c24c         	sw	a1, 0x4(a2)
   106ea: 955e         	add	a0, a0, s7
   106ec: 4b89         	li	s7, 0x2
   106ee: 0a300c93     	li	s9, 0xa3
   106f2: 4791         	li	a5, 0x4
   106f4: 41a40633     	sub	a2, s0, s10
   106f8: 00555713     	srli	a4, a0, 0x5
   106fc: 01f57693     	andi	a3, a0, 0x1f
   10700: 00550593     	addi	a1, a0, 0x5
   10704: 04f67263     	bgeu	a2, a5, 0x10748 <.Ltmp6+0x136>
   10708: 0ff67513     	zext.b	a0, a2
   1070c: 00012637     	lui	a2, 0x12
   10710: ce060613     	addi	a2, a2, -0x320
   10714: 9532         	add	a0, a0, a2
   10716: 00054503     	lbu	a0, 0x0(a0)
   1071a: 00271613     	slli	a2, a4, 0x2
   1071e: e689         	bnez	a3, 0x10728 <.Ltmp6+0x116>
   10720: 00c98733     	add	a4, s3, a2
   10724: 00072023     	sw	zero, 0x0(a4)
   10728: 964e         	add	a2, a2, s3
   1072a: 4218         	lw	a4, 0x0(a2)
   1072c: 810d         	srli	a0, a0, 0x3
   1072e: 00d517b3     	sll	a5, a0, a3
   10732: 8f5d         	or	a4, a4, a5
   10734: c218         	sw	a4, 0x0(a2)
   10736: 4771         	li	a4, 0x1c
   10738: 0ae6ed63     	bltu	a3, a4, 0x107f2 <.Ltmp6+0x1e0>
   1073c: 40d006b3     	neg	a3, a3
   10740: 00d55533     	srl	a0, a0, a3
   10744: c248         	sw	a0, 0x4(a2)
   10746: a075         	j	0x107f2 <.Ltmp6+0x1e0>
   10748: 00165513     	srli	a0, a2, 0x1
   1074c: 00f56a63     	bltu	a0, a5, 0x10760 <.Ltmp6+0x14e>
   10750: 4505         	li	a0, 0x1
   10752: 448d         	li	s1, 0x3
   10754: 0505         	addi	a0, a0, 0x1
   10756: 00a657b3     	srl	a5, a2, a0
   1075a: fef4ede3     	bltu	s1, a5, 0x10754 <.Ltmp6+0x142>
   1075e: a011         	j	0x10762 <.Ltmp6+0x150>
   10760: 4505         	li	a0, 0x1
   10762: 00151793     	slli	a5, a0, 0x1
   10766: 00a654b3     	srl	s1, a2, a0
   1076a: 97a6         	add	a5, a5, s1
   1076c: 0ff7f793     	zext.b	a5, a5
   10770: 000124b7     	lui	s1, 0x12
   10774: ce048493     	addi	s1, s1, -0x320
   10778: 97a6         	add	a5, a5, s1
   1077a: 0007c783     	lbu	a5, 0x0(a5)
   1077e: 00271493     	slli	s1, a4, 0x2
   10782: e689         	bnez	a3, 0x1078c <.Ltmp6+0x17a>
   10784: 00998733     	add	a4, s3, s1
   10788: 00072023     	sw	zero, 0x0(a4)
   1078c: 00998733     	add	a4, s3, s1
   10790: 00072803     	lw	a6, 0x0(a4)
   10794: 838d         	srli	a5, a5, 0x3
   10796: 00d794b3     	sll	s1, a5, a3
   1079a: 009864b3     	or	s1, a6, s1
   1079e: c304         	sw	s1, 0x0(a4)
   107a0: 44f1         	li	s1, 0x1c
   107a2: 0096e763     	bltu	a3, s1, 0x107b0 <.Ltmp6+0x19e>
   107a6: 40d006b3     	neg	a3, a3
   107aa: 00d7d6b3     	srl	a3, a5, a3
   107ae: c354         	sw	a3, 0x4(a4)
   107b0: 0055d713     	srli	a4, a1, 0x5
   107b4: 01f5f693     	andi	a3, a1, 0x1f
   107b8: 070a         	slli	a4, a4, 0x2
   107ba: e689         	bnez	a3, 0x107c4 <.Ltmp6+0x1b2>
   107bc: 00e987b3     	add	a5, s3, a4
   107c0: 0007a023     	sw	zero, 0x0(a5)
   107c4: 974e         	add	a4, a4, s3
   107c6: 4785         	li	a5, 0x1
   107c8: 00a797b3     	sll	a5, a5, a0
   107cc: 4304         	lw	s1, 0x0(a4)
   107ce: 17fd         	addi	a5, a5, -0x1
   107d0: 8e7d         	and	a2, a2, a5
   107d2: 00d617b3     	sll	a5, a2, a3
   107d6: 8fc5         	or	a5, a5, s1
   107d8: 00a684b3     	add	s1, a3, a0
   107dc: c31c         	sw	a5, 0x0(a4)
   107de: 02100793     	li	a5, 0x21
   107e2: 00f4e763     	bltu	s1, a5, 0x107f0 <.Ltmp6+0x1de>
   107e6: 40d006b3     	neg	a3, a3
   107ea: 00d65633     	srl	a2, a2, a3
   107ee: c350         	sw	a2, 0x4(a4)
   107f0: 95aa         	add	a1, a1, a0
   107f2: 9462         	add	s0, s0, s8
   107f4: d5b46de3     	bltu	s0, s11, 0x1054e <gz_block+0x60>
   107f8: a019         	j	0x107fe <.Ltmp6+0x1ec>
   107fa: 05300593     	li	a1, 0x53
   107fe: 10000613     	li	a2, 0x100
   10802: 854e         	mv	a0, s3
   10804: 3a65         	jal	0x101bc <gz_symbol>
   10806: 50f2         	lw	ra, 0x3c(sp)
   10808: 5462         	lw	s0, 0x38(sp)
   1080a: 54d2         	lw	s1, 0x34(sp)
   1080c: 5942         	lw	s2, 0x30(sp)
   1080e: 59b2         	lw	s3, 0x2c(sp)
   10810: 5a22         	lw	s4, 0x28(sp)
   10812: 5a92         	lw	s5, 0x24(sp)
   10814: 5b02         	lw	s6, 0x20(sp)
   10816: 4bf2         	lw	s7, 0x1c(sp)
   10818: 4c62         	lw	s8, 0x18(sp)
   1081a: 4cd2         	lw	s9, 0x14(sp)
   1081c: 4d42         	lw	s10, 0x10(sp)
   1081e: 4db2         	lw	s11, 0xc(sp)
   10820: 6121         	addi	sp, sp, 0x40
   10822: 8082         	ret

00010824 <gz_encode>:
   10824: 1101         	addi	sp, sp, -0x20
   10826: ce06         	sw	ra, 0x1c(sp)
   10828: cc22         	sw	s0, 0x18(sp)
   1082a: ca26         	sw	s1, 0x14(sp)
   1082c: c84a         	sw	s2, 0x10(sp)
   1082e: c64e         	sw	s3, 0xc(sp)
   10830: c452         	sw	s4, 0x8(sp)
   10832: c256         	sw	s5, 0x4(sp)
   10834: 89ae         	mv	s3, a1
   10836: 6585         	lui	a1, 0x1
   10838: 0135f463     	bgeu	a1, s3, 0x10840 <gz_encode+0x1c>
   1083c: 4501         	li	a0, 0x0
   1083e: a0a5         	j	0x108a6 <gz_encode+0x82>
   10840: 8936         	mv	s2, a3
   10842: 8432         	mv	s0, a2
   10844: 84aa         	mv	s1, a0
   10846: 00089537     	lui	a0, 0x89
   1084a: 65c1         	lui	a1, 0x10
   1084c: b1f50513     	addi	a0, a0, -0x4e1
   10850: f0058a93     	addi	s5, a1, -0x100
   10854: c208         	sw	a0, 0x0(a2)
   10856: 00062223     	sw	zero, 0x4(a2)
   1085a: 01562423     	sw	s5, 0x8(a2)
   1085e: 8526         	mv	a0, s1
   10860: 85ce         	mv	a1, s3
   10862: 3171         	jal	0x104ee <gz_block>
   10864: 8a2a         	mv	s4, a0
   10866: 8526         	mv	a0, s1
   10868: 85ce         	mv	a1, s3
   1086a: 864a         	mv	a2, s2
   1086c: f9cff0ef     	jal	0x10008 <gz_crc>
   10870: 84aa         	mv	s1, a0
   10872: 007a0593     	addi	a1, s4, 0x7
   10876: 0ffa8613     	addi	a2, s5, 0xff
   1087a: 99e1         	andi	a1, a1, -0x8
   1087c: 8e69         	and	a2, a2, a0
   1087e: 46c1         	li	a3, 0x10
   10880: 8522         	mv	a0, s0
   10882: 38dd         	jal	0x10178 <gz_put>
   10884: 85aa         	mv	a1, a0
   10886: 0104d613     	srli	a2, s1, 0x10
   1088a: 46c1         	li	a3, 0x10
   1088c: 8522         	mv	a0, s0
   1088e: 30ed         	jal	0x10178 <gz_put>
   10890: 85aa         	mv	a1, a0
   10892: 46c1         	li	a3, 0x10
   10894: 8522         	mv	a0, s0
   10896: 864e         	mv	a2, s3
   10898: 30c5         	jal	0x10178 <gz_put>
   1089a: 85aa         	mv	a1, a0
   1089c: 46c1         	li	a3, 0x10
   1089e: 8522         	mv	a0, s0
   108a0: 4601         	li	a2, 0x0
   108a2: 38d9         	jal	0x10178 <gz_put>
   108a4: 810d         	srli	a0, a0, 0x3
   108a6: 40f2         	lw	ra, 0x1c(sp)
   108a8: 4462         	lw	s0, 0x18(sp)
   108aa: 44d2         	lw	s1, 0x14(sp)
   108ac: 4942         	lw	s2, 0x10(sp)
   108ae: 49b2         	lw	s3, 0xc(sp)
   108b0: 4a22         	lw	s4, 0x8(sp)
   108b2: 4a92         	lw	s5, 0x4(sp)
   108b4: 6105         	addi	sp, sp, 0x20
   108b6: 8082         	ret

000108b8 <gz_get>:
   108b8: 0055d693     	srli	a3, a1, 0x5
   108bc: 068a         	slli	a3, a3, 0x2
   108be: 96aa         	add	a3, a3, a0
   108c0: 4288         	lw	a0, 0x0(a3)
   108c2: 01f5f713     	andi	a4, a1, 0x1f
   108c6: 00c707b3     	add	a5, a4, a2
   108ca: 02100813     	li	a6, 0x21
   108ce: 00b55533     	srl	a0, a0, a1
   108d2: 0107e863     	bltu	a5, a6, 0x108e2 <gz_get+0x2a>
   108d6: 42cc         	lw	a1, 0x4(a3)
   108d8: 40e006b3     	neg	a3, a4
   108dc: 00d595b3     	sll	a1, a1, a3
   108e0: 8d4d         	or	a0, a0, a1
   108e2: 4585         	li	a1, 0x1
   108e4: 00c595b3     	sll	a1, a1, a2
   108e8: 15fd         	addi	a1, a1, -0x1
   108ea: 8d6d         	and	a0, a0, a1
   108ec: 8082         	ret

000108ee <gz_read_length>:
   108ee: ee360693     	addi	a3, a2, -0x11d
   108f2: e681         	bnez	a3, 0x108fa <gz_read_length+0xc>
   108f4: 10200513     	li	a0, 0x102
   108f8: 8082         	ret
   108fa: 10900693     	li	a3, 0x109
   108fe: 00d67563     	bgeu	a2, a3, 0x10908 <gz_read_length+0x1a>
   10902: f0260513     	addi	a0, a2, -0xfe
   10906: 8082         	ret
   10908: 0055d693     	srli	a3, a1, 0x5
   1090c: 068a         	slli	a3, a3, 0x2
   1090e: eff60613     	addi	a2, a2, -0x101
   10912: 96aa         	add	a3, a3, a0
   10914: 00265513     	srli	a0, a2, 0x2
   10918: 0006a803     	lw	a6, 0x0(a3)
   1091c: 157d         	addi	a0, a0, -0x1
   1091e: 8a0d         	andi	a2, a2, 0x3
   10920: 00460893     	addi	a7, a2, 0x4
   10924: 01f5f713     	andi	a4, a1, 0x1f
   10928: 00a707b3     	add	a5, a4, a0
   1092c: 02100293     	li	t0, 0x21
   10930: 00b85633     	srl	a2, a6, a1
   10934: 00a895b3     	sll	a1, a7, a0
   10938: 0057e863     	bltu	a5, t0, 0x10948 <gz_read_length+0x5a>
   1093c: 42d4         	lw	a3, 0x4(a3)
   1093e: 40e00733     	neg	a4, a4
   10942: 00e696b3     	sll	a3, a3, a4
   10946: 8e55         	or	a2, a2, a3
   10948: 4685         	li	a3, 0x1
   1094a: 00a69533     	sll	a0, a3, a0
   1094e: 157d         	addi	a0, a0, -0x1
   10950: 8d71         	and	a0, a0, a2
   10952: 952e         	add	a0, a0, a1
   10954: 050d         	addi	a0, a0, 0x3
   10956: 8082         	ret

00010958 <gz_unpack>:
   10958: 7179         	addi	sp, sp, -0x30
   1095a: d622         	sw	s0, 0x2c(sp)
   1095c: d426         	sw	s1, 0x28(sp)
   1095e: d24a         	sw	s2, 0x24(sp)
   10960: d04e         	sw	s3, 0x20(sp)
   10962: ce52         	sw	s4, 0x1c(sp)
   10964: cc56         	sw	s5, 0x18(sp)
   10966: ca5a         	sw	s6, 0x14(sp)
   10968: c85e         	sw	s7, 0x10(sp)
   1096a: c662         	sw	s8, 0xc(sp)
   1096c: c466         	sw	s9, 0x8(sp)
   1096e: c26a         	sw	s10, 0x4(sp)
   10970: 05400713     	li	a4, 0x54
   10974: 26e5ef63     	bltu	a1, a4, 0x10bf2 <.Ltmp13+0x32>
   10978: 4d01         	li	s10, 0x0
   1097a: 05300b93     	li	s7, 0x53
   1097e: 20000b37     	lui	s6, 0x20000
   10982: 1b7d         	addi	s6, s6, -0x1
   10984: 00012837     	lui	a6, 0x12
   10988: e0080813     	addi	a6, a6, -0x200
   1098c: 000128b7     	lui	a7, 0x12
   10990: ce088893     	addi	a7, a7, -0x320
   10994: 42b5         	li	t0, 0xd
   10996: 10000313     	li	t1, 0x100
   1099a: 11d00393     	li	t2, 0x11d
   1099e: 4e71         	li	t3, 0x1c
   109a0: 4ef5         	li	t4, 0x1d
   109a2: 4f11         	li	t5, 0x4
   109a4: 02100f93     	li	t6, 0x21
   109a8: 4985         	li	s3, 0x1
   109aa: 10900913     	li	s2, 0x109
   109ae: 003bd793     	srli	a5, s7, 0x3
   109b2: 97aa         	add	a5, a5, a0
   109b4: 0017c403     	lbu	s0, 0x1(a5)
   109b8: 0007c783     	lbu	a5, 0x0(a5)
   109bc: 0422         	slli	s0, s0, 0x8
   109be: 8fc1         	or	a5, a5, s0
   109c0: 007bf413     	andi	s0, s7, 0x7
   109c4: 0087d7b3     	srl	a5, a5, s0
   109c8: 01f7f413     	andi	s0, a5, 0x1f
   109cc: 0406         	slli	s0, s0, 0x1
   109ce: 9442         	add	s0, s0, a6
   109d0: 07de         	slli	a5, a5, 0x17
   109d2: 00045403     	lhu	s0, 0x0(s0)
   109d6: 83f1         	srli	a5, a5, 0x1c
   109d8: 97c6         	add	a5, a5, a7
   109da: 0007ca03     	lbu	s4, 0x0(a5)
   109de: 00c45493     	srli	s1, s0, 0xc
   109e2: 409287b3     	sub	a5, t0, s1
   109e6: 00fa57b3     	srl	a5, s4, a5
   109ea: 97a2         	add	a5, a5, s0
   109ec: 1ff7f413     	andi	s0, a5, 0x1ff
   109f0: 9ba6         	add	s7, s7, s1
   109f2: 02647263     	bgeu	s0, t1, 0x10a16 <gz_unpack+0xbe>
   109f6: 1edd7e63     	bgeu	s10, a3, 0x10bf2 <.Ltmp13+0x32>
   109fa: 003d7713     	andi	a4, s10, 0x3
   109fe: 016d77b3     	and	a5, s10, s6
   10a02: 97b2         	add	a5, a5, a2
   10a04: e319         	bnez	a4, 0x10a0a <gz_unpack+0xb2>
   10a06: 0007a023     	sw	zero, 0x0(a5)
   10a0a: 00878023     	sb	s0, 0x0(a5)
   10a0e: 0d05         	addi	s10, s10, 0x1
   10a10: f8bbefe3     	bltu	s7, a1, 0x109ae <gz_unpack+0x56>
   10a14: aaf9         	j	0x10bf2 <.Ltmp13+0x32>
   10a16: 1c83ee63     	bltu	t2, s0, 0x10bf2 <.Ltmp13+0x32>
   10a1a: f0040793     	addi	a5, s0, -0x100
   10a1e: 1e078863     	beqz	a5, 0x10c0e <.Ltmp13+0x4e>
   10a22: ee340793     	addi	a5, s0, -0x11d
   10a26: eff40a93     	addi	s5, s0, -0x101
   10a2a: e781         	bnez	a5, 0x10a32 <gz_unpack+0xda>
   10a2c: 10200a13     	li	s4, 0x102
   10a30: a8a9         	j	0x10a8a <gz_unpack+0x132>
   10a32: 01247563     	bgeu	s0, s2, 0x10a3c <gz_unpack+0xe4>
   10a36: f0240a13     	addi	s4, s0, -0xfe
   10a3a: a881         	j	0x10a8a <gz_unpack+0x132>
   10a3c: 005bd793     	srli	a5, s7, 0x5
   10a40: 078a         	slli	a5, a5, 0x2
   10a42: 00f50c33     	add	s8, a0, a5
   10a46: 000c2a03     	lw	s4, 0x0(s8)
   10a4a: 002ad793     	srli	a5, s5, 0x2
   10a4e: 17fd         	addi	a5, a5, -0x1
   10a50: 01fbf493     	andi	s1, s7, 0x1f
   10a54: 00f48cb3     	add	s9, s1, a5
   10a58: 017a5a33     	srl	s4, s4, s7
   10a5c: 01fcea63     	bltu	s9, t6, 0x10a70 <gz_unpack+0x118>
   10a60: 004c2c03     	lw	s8, 0x4(s8)
   10a64: 409004b3     	neg	s1, s1
   10a68: 009c14b3     	sll	s1, s8, s1
   10a6c: 009a6a33     	or	s4, s4, s1
   10a70: 003afc13     	andi	s8, s5, 0x3
   10a74: 00f994b3     	sll	s1, s3, a5
   10a78: 0c11         	addi	s8, s8, 0x4
   10a7a: 14fd         	addi	s1, s1, -0x1
   10a7c: 00fc17b3     	sll	a5, s8, a5
   10a80: 009a74b3     	and	s1, s4, s1
   10a84: 97a6         	add	a5, a5, s1
   10a86: 00378a13     	addi	s4, a5, 0x3
   10a8a: ef740793     	addi	a5, s0, -0x109
   10a8e: 0147b793     	sltiu	a5, a5, 0x14
   10a92: 002ad413     	srli	s0, s5, 0x2
   10a96: 147d         	addi	s0, s0, -0x1
   10a98: 40f007b3     	neg	a5, a5
   10a9c: 8fe1         	and	a5, a5, s0
   10a9e: 00fb84b3     	add	s1, s7, a5
   10aa2: 0054d793     	srli	a5, s1, 0x5
   10aa6: 078a         	slli	a5, a5, 0x2
   10aa8: 00f50ab3     	add	s5, a0, a5
   10aac: 000aa783     	lw	a5, 0x0(s5)
   10ab0: 01f4f413     	andi	s0, s1, 0x1f
   10ab4: 0097d7b3     	srl	a5, a5, s1
   10ab8: 01c46963     	bltu	s0, t3, 0x10aca <gz_unpack+0x172>
   10abc: 004aaa83     	lw	s5, 0x4(s5)
   10ac0: 40800433     	neg	s0, s0
   10ac4: 008a9433     	sll	s0, s5, s0
   10ac8: 8fc1         	or	a5, a5, s0
   10aca: 8bfd         	andi	a5, a5, 0x1f
   10acc: 97c6         	add	a5, a5, a7
   10ace: 0007c403     	lbu	s0, 0x0(a5)
   10ad2: 800d         	srli	s0, s0, 0x3
   10ad4: 108eef63     	bltu	t4, s0, 0x10bf2 <.Ltmp13+0x32>
   10ad8: 00548b93     	addi	s7, s1, 0x5
   10adc: 05e46b63     	bltu	s0, t5, 0x10b32 <gz_unpack+0x1da>
   10ae0: 005bd793     	srli	a5, s7, 0x5
   10ae4: 078a         	slli	a5, a5, 0x2
   10ae6: 00f50c33     	add	s8, a0, a5
   10aea: 000c2a83     	lw	s5, 0x0(s8)
   10aee: 00145793     	srli	a5, s0, 0x1
   10af2: 17fd         	addi	a5, a5, -0x1
   10af4: 01fbf493     	andi	s1, s7, 0x1f
   10af8: 00f48cb3     	add	s9, s1, a5
   10afc: 017adab3     	srl	s5, s5, s7
   10b00: 01fcea63     	bltu	s9, t6, 0x10b14 <gz_unpack+0x1bc>
   10b04: 004c2c03     	lw	s8, 0x4(s8)
   10b08: 409004b3     	neg	s1, s1
   10b0c: 009c14b3     	sll	s1, s8, s1
   10b10: 009aeab3     	or	s5, s5, s1
   10b14: 8805         	andi	s0, s0, 0x1
   10b16: 00f994b3     	sll	s1, s3, a5
   10b1a: 0409         	addi	s0, s0, 0x2
   10b1c: 14fd         	addi	s1, s1, -0x1
   10b1e: 00f41433     	sll	s0, s0, a5
   10b22: 009af4b3     	and	s1, s5, s1
   10b26: 9426         	add	s0, s0, s1
   10b28: 0405         	addi	s0, s0, 0x1
   10b2a: 9bbe         	add	s7, s7, a5
   10b2c: 0c8d6363     	bltu	s10, s0, 0x10bf2 <.Ltmp13+0x32>
   10b30: a021         	j	0x10b38 <gz_unpack+0x1e0>
   10b32: 0405         	addi	s0, s0, 0x1
   10b34: 0a8d6f63     	bltu	s10, s0, 0x10bf2 <.Ltmp13+0x32>
   10b38: 41a687b3     	sub	a5, a3, s10
   10b3c: 0b47eb63     	bltu	a5, s4, 0x10bf2 <.Ltmp13+0x32>
   10b40: ec0a08e3     	beqz	s4, 0x10a10 <gz_unpack+0xb8>
   10b44: 014d67b3     	or	a5, s10, s4
   10b48: 83f1         	srli	a5, a5, 0x1c
   10b4a: efa5         	bnez	a5, 0x10bc2 <.Ltmp13+0x2>
   10b4c: fff40793     	addi	a5, s0, -0x1
   10b50: 07a7f963     	bgeu	a5, s10, 0x10bc2 <.Ltmp13+0x2>
   10b54: 060a0763     	beqz	s4, 0x10bc2 <.Ltmp13+0x2>
   10b58: 01a607b3     	add	a5, a2, s10
   10b5c: 9d52         	add	s10, s10, s4
   10b5e: 41a004b3     	neg	s1, s10
   10b62: 40878ab3     	sub	s5, a5, s0
   10b66: 888d         	andi	s1, s1, 0x3
   10b68: 4411         	li	s0, 0x4
   10b6a: 028a6a63     	bltu	s4, s0, 0x10b9e <.Ltmp10>
   10b6e: 000ac403     	lbu	s0, 0x0(s5)
   10b72: 1a71         	addi	s4, s4, -0x4
   10b74: 00878023     	sb	s0, 0x0(a5)
   10b78: 001ac403     	lbu	s0, 0x1(s5)
   10b7c: 0791         	addi	a5, a5, 0x4
   10b7e: fe878ea3     	sb	s0, -0x3(a5)
   10b82: 002ac403     	lbu	s0, 0x2(s5)
   10b86: 0a91         	addi	s5, s5, 0x4
   10b88: fe878f23     	sb	s0, -0x2(a5)
   10b8c: fffac403     	lbu	s0, -0x1(s5)
   10b90: fe878fa3     	sb	s0, -0x1(a5)
   10b94: 4411         	li	s0, 0x4
   10b96: fc8a7ce3     	bgeu	s4, s0, 0x10b6e <gz_unpack+0x216>
   10b9a: 000a0b63     	beqz	s4, 0x10bb0 <.Ltmp12>

00010b9e <.Ltmp10>:
   10b9e: 000ac403     	lbu	s0, 0x0(s5)
   10ba2: 0a85         	addi	s5, s5, 0x1
   10ba4: 00878023     	sb	s0, 0x0(a5)
   10ba8: 0785         	addi	a5, a5, 0x1
   10baa: 1a7d         	addi	s4, s4, -0x1
   10bac: fe0a19e3     	bnez	s4, 0x10b9e <.Ltmp10>

00010bb0 <.Ltmp12>:
   10bb0: c881         	beqz	s1, 0x10bc0 <.Ltmp13>
   10bb2: 00978a33     	add	s4, a5, s1
   10bb6: 00078023     	sb	zero, 0x0(a5)
   10bba: 0785         	addi	a5, a5, 0x1
   10bbc: ff479de3     	bne	a5, s4, 0x10bb6 <.Ltmp12+0x6>

00010bc0 <.Ltmp13>:
   10bc0: bd81         	j	0x10a10 <gz_unpack+0xb8>
   10bc2: 40800ab3     	neg	s5, s0
   10bc6: 1a7d         	addi	s4, s4, -0x1
   10bc8: 01aa87b3     	add	a5, s5, s10
   10bcc: 97b2         	add	a5, a5, a2
   10bce: 0007c483     	lbu	s1, 0x0(a5)
   10bd2: 003d7713     	andi	a4, s10, 0x3
   10bd6: 016d77b3     	and	a5, s10, s6
   10bda: 8452         	mv	s0, s4
   10bdc: 97b2         	add	a5, a5, a2
   10bde: e319         	bnez	a4, 0x10be4 <.Ltmp13+0x24>
   10be0: 0007a023     	sw	zero, 0x0(a5)
   10be4: 00978023     	sb	s1, 0x0(a5)
   10be8: 0d05         	addi	s10, s10, 0x1
   10bea: fff40a13     	addi	s4, s0, -0x1
   10bee: fc69         	bnez	s0, 0x10bc8 <.Ltmp13+0x8>
   10bf0: b505         	j	0x10a10 <gz_unpack+0xb8>
   10bf2: 4501         	li	a0, 0x0
   10bf4: 5432         	lw	s0, 0x2c(sp)
   10bf6: 54a2         	lw	s1, 0x28(sp)
   10bf8: 5912         	lw	s2, 0x24(sp)
   10bfa: 5982         	lw	s3, 0x20(sp)
   10bfc: 4a72         	lw	s4, 0x1c(sp)
   10bfe: 4ae2         	lw	s5, 0x18(sp)
   10c00: 4b52         	lw	s6, 0x14(sp)
   10c02: 4bc2         	lw	s7, 0x10(sp)
   10c04: 4c32         	lw	s8, 0xc(sp)
   10c06: 4ca2         	lw	s9, 0x8(sp)
   10c08: 4d12         	lw	s10, 0x4(sp)
   10c0a: 6145         	addi	sp, sp, 0x30
   10c0c: 8082         	ret
   10c0e: 0b9d         	addi	s7, s7, 0x7
   10c10: 00bbc533     	xor	a0, s7, a1
   10c14: 01a6c5b3     	xor	a1, a3, s10
   10c18: 810d         	srli	a0, a0, 0x3
   10c1a: 8d4d         	or	a0, a0, a1
   10c1c: 00153513     	seqz	a0, a0
   10c20: bfd1         	j	0x10bf4 <.Ltmp13+0x34>

00010c22 <gz_decode>:
   10c22: 1101         	addi	sp, sp, -0x20
   10c24: ce06         	sw	ra, 0x1c(sp)
   10c26: cc22         	sw	s0, 0x18(sp)
   10c28: ca26         	sw	s1, 0x14(sp)
   10c2a: c84a         	sw	s2, 0x10(sp)
   10c2c: c64e         	sw	s3, 0xc(sp)
   10c2e: c452         	sw	s4, 0x8(sp)
   10c30: c256         	sw	s5, 0x4(sp)
   10c32: c05a         	sw	s6, 0x0(sp)
   10c34: 8a32         	mv	s4, a2
   10c36: 84ae         	mv	s1, a1
   10c38: 6589         	lui	a1, 0x2
   10c3a: fec48613     	addi	a2, s1, -0x14
   10c3e: 15b1         	addi	a1, a1, -0x14
   10c40: 04c5e263     	bltu	a1, a2, 0x10c84 <gz_decode+0x62>
   10c44: 8936         	mv	s2, a3
   10c46: 8b2a         	mv	s6, a0
   10c48: 4100         	lw	s0, 0x0(a0)
   10c4a: 05000593     	li	a1, 0x50
   10c4e: 460d         	li	a2, 0x3
   10c50: 498d         	li	s3, 0x3
   10c52: 319d         	jal	0x108b8 <gz_get>
   10c54: 000895b7     	lui	a1, 0x89
   10c58: b1f58593     	addi	a1, a1, -0x4e1
   10c5c: 02b41463     	bne	s0, a1, 0x10c84 <gz_decode+0x62>
   10c60: 03351263     	bne	a0, s3, 0x10c84 <gz_decode+0x62>
   10c64: 048e         	slli	s1, s1, 0x3
   10c66: fe048593     	addi	a1, s1, -0x20
   10c6a: 4641         	li	a2, 0x10
   10c6c: 855a         	mv	a0, s6
   10c6e: 31a9         	jal	0x108b8 <gz_get>
   10c70: 89aa         	mv	s3, a0
   10c72: ff048593     	addi	a1, s1, -0x10
   10c76: 4641         	li	a2, 0x10
   10c78: 855a         	mv	a0, s6
   10c7a: 393d         	jal	0x108b8 <gz_get>
   10c7c: 6585         	lui	a1, 0x1
   10c7e: 0135e363     	bltu	a1, s3, 0x10c84 <gz_decode+0x62>
   10c82: cd01         	beqz	a0, 0x10c9a <gz_decode+0x78>
   10c84: 4501         	li	a0, 0x0
   10c86: 40f2         	lw	ra, 0x1c(sp)
   10c88: 4462         	lw	s0, 0x18(sp)
   10c8a: 44d2         	lw	s1, 0x14(sp)
   10c8c: 4942         	lw	s2, 0x10(sp)
   10c8e: 49b2         	lw	s3, 0xc(sp)
   10c90: 4a22         	lw	s4, 0x8(sp)
   10c92: 4a92         	lw	s5, 0x4(sp)
   10c94: 4b02         	lw	s6, 0x0(sp)
   10c96: 6105         	addi	sp, sp, 0x20
   10c98: 8082         	ret
   10c9a: fc048493     	addi	s1, s1, -0x40
   10c9e: 855a         	mv	a0, s6
   10ca0: 85a6         	mv	a1, s1
   10ca2: 8652         	mv	a2, s4
   10ca4: 86ce         	mv	a3, s3
   10ca6: 394d         	jal	0x10958 <gz_unpack>
   10ca8: dd79         	beqz	a0, 0x10c86 <gz_decode+0x64>
   10caa: 4641         	li	a2, 0x10
   10cac: 855a         	mv	a0, s6
   10cae: 85a6         	mv	a1, s1
   10cb0: 3121         	jal	0x108b8 <gz_get>
   10cb2: 8aaa         	mv	s5, a0
   10cb4: 01048593     	addi	a1, s1, 0x10
   10cb8: 4641         	li	a2, 0x10
   10cba: 855a         	mv	a0, s6
   10cbc: 3ef5         	jal	0x108b8 <gz_get>
   10cbe: 0542         	slli	a0, a0, 0x10
   10cc0: 00aae433     	or	s0, s5, a0
   10cc4: 8552         	mv	a0, s4
   10cc6: 85ce         	mv	a1, s3
   10cc8: 864a         	mv	a2, s2
   10cca: b3eff0ef     	jal	0x10008 <gz_crc>
   10cce: 8d21         	xor	a0, a0, s0
   10cd0: 00153513     	seqz	a0, a0
   10cd4: bf4d         	j	0x10c86 <gz_decode+0x64>
