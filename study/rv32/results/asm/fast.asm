
build/rv32/rv32imc-fast.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <gz_byte>:
   10000: 952e         	add	a0, a0, a1
   10002: 00054503     	lbu	a0, 0x0(a0)
   10006: 8082         	ret

00010008 <gz_crc>:
   10008: 000126b7     	lui	a3, 0x12
   1000c: e6068693     	addi	a3, a3, -0x1a0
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
   1005c: c1e9         	beqz	a1, 0x1011e <.Ltmp0+0xfa>
   1005e: 4689         	li	a3, 0x2
   10060: 0cd5e363     	bltu	a1, a3, 0x10126 <.Ltmp0+0x102>
   10064: 46a9         	li	a3, 0xa
   10066: 0cd5e363     	bltu	a1, a3, 0x1012c <.Ltmp0+0x108>
   1006a: 4681         	li	a3, 0x0
   1006c: ff758793     	addi	a5, a1, -0x9
   10070: 577d         	li	a4, -0x1
   10072: 00012837     	lui	a6, 0x12
   10076: 68080813     	addi	a6, a6, 0x680
   1007a: 000128b7     	lui	a7, 0x12
   1007e: 28088893     	addi	a7, a7, 0x280
   10082: 000122b7     	lui	t0, 0x12
   10086: e8028293     	addi	t0, t0, -0x180
   1008a: 00d50333     	add	t1, a0, a3
   1008e: 06a1         	addi	a3, a3, 0x8
   10090: 00032383     	lw	t2, 0x0(t1)
   10094: 00432303     	lw	t1, 0x4(t1)
   10098: 00774733     	xor	a4, a4, t2
   1009c: 0ff77393     	zext.b	t2, a4
   100a0: 00675e13     	srli	t3, a4, 0x6
   100a4: 00e75e93     	srli	t4, a4, 0xe
   100a8: 8361         	srli	a4, a4, 0x18
   100aa: 038a         	slli	t2, t2, 0x2
   100ac: 3fce7e13     	andi	t3, t3, 0x3fc
   100b0: 3fcefe93     	andi	t4, t4, 0x3fc
   100b4: 070a         	slli	a4, a4, 0x2
   100b6: 93c2         	add	t2, t2, a6
   100b8: 9e46         	add	t3, t3, a7
   100ba: 9e96         	add	t4, t4, t0
   100bc: 9732         	add	a4, a4, a2
   100be: 0003a383     	lw	t2, 0x0(t2)
   100c2: 000e2e03     	lw	t3, 0x0(t3)
   100c6: 000eae83     	lw	t4, 0x0(t4)
   100ca: 4318         	lw	a4, 0x0(a4)
   100cc: 01c3c3b3     	xor	t2, t2, t3
   100d0: 00eec733     	xor	a4, t4, a4
   100d4: 00e3c733     	xor	a4, t2, a4
   100d8: 00674733     	xor	a4, a4, t1
   100dc: 0ff77313     	zext.b	t1, a4
   100e0: 00675393     	srli	t2, a4, 0x6
   100e4: 00e75e13     	srli	t3, a4, 0xe
   100e8: 8361         	srli	a4, a4, 0x18
   100ea: 030a         	slli	t1, t1, 0x2
   100ec: 3fc3f393     	andi	t2, t2, 0x3fc
   100f0: 3fce7e13     	andi	t3, t3, 0x3fc
   100f4: 070a         	slli	a4, a4, 0x2
   100f6: 9342         	add	t1, t1, a6
   100f8: 93c6         	add	t2, t2, a7
   100fa: 9e16         	add	t3, t3, t0
   100fc: 9732         	add	a4, a4, a2
   100fe: 00032303     	lw	t1, 0x0(t1)
   10102: 0003a383     	lw	t2, 0x0(t2)
   10106: 000e2e03     	lw	t3, 0x0(t3)
   1010a: 4318         	lw	a4, 0x0(a4)
   1010c: 00734333     	xor	t1, t1, t2
   10110: 00ee4733     	xor	a4, t3, a4
   10114: 00e34733     	xor	a4, t1, a4
   10118: f6f6e9e3     	bltu	a3, a5, 0x1008a <.Ltmp0+0x66>
   1011c: a811         	j	0x10130 <.Ltmp0+0x10c>
   1011e: 577d         	li	a4, -0x1
   10120: fff74513     	not	a0, a4
   10124: 8082         	ret
   10126: 4681         	li	a3, 0x0
   10128: 577d         	li	a4, -0x1
   1012a: a0b1         	j	0x10176 <.Ltmp0+0x152>
   1012c: 4681         	li	a3, 0x0
   1012e: 577d         	li	a4, -0x1
   10130: fff58793     	addi	a5, a1, -0x1
   10134: 00d50833     	add	a6, a0, a3
   10138: 00084883     	lbu	a7, 0x0(a6)
   1013c: 00184803     	lbu	a6, 0x1(a6)
   10140: 011748b3     	xor	a7, a4, a7
   10144: 0ff8f893     	zext.b	a7, a7
   10148: 088a         	slli	a7, a7, 0x2
   1014a: 98b2         	add	a7, a7, a2
   1014c: 0008a883     	lw	a7, 0x0(a7)
   10150: 8321         	srli	a4, a4, 0x8
   10152: 01174733     	xor	a4, a4, a7
   10156: 01074833     	xor	a6, a4, a6
   1015a: 0ff87813     	zext.b	a6, a6
   1015e: 080a         	slli	a6, a6, 0x2
   10160: 9832         	add	a6, a6, a2
   10162: 00082803     	lw	a6, 0x0(a6)
   10166: 8321         	srli	a4, a4, 0x8
   10168: 0689         	addi	a3, a3, 0x2
   1016a: 01074733     	xor	a4, a4, a6
   1016e: fcf6e3e3     	bltu	a3, a5, 0x10134 <.Ltmp0+0x110>
   10172: 02b6f163     	bgeu	a3, a1, 0x10194 <.Ltmp0+0x170>
   10176: 00d507b3     	add	a5, a0, a3
   1017a: 0007c783     	lbu	a5, 0x0(a5)
   1017e: 8fb9         	xor	a5, a5, a4
   10180: 0ff7f793     	zext.b	a5, a5
   10184: 078a         	slli	a5, a5, 0x2
   10186: 97b2         	add	a5, a5, a2
   10188: 439c         	lw	a5, 0x0(a5)
   1018a: 8321         	srli	a4, a4, 0x8
   1018c: 0685         	addi	a3, a3, 0x1
   1018e: 8f3d         	xor	a4, a4, a5
   10190: feb6e3e3     	bltu	a3, a1, 0x10176 <.Ltmp0+0x152>
   10194: fff74513     	not	a0, a4
   10198: 8082         	ret

0001019a <gz_rev>:
   1019a: 0ff57613     	zext.b	a2, a0
   1019e: 000126b7     	lui	a3, 0x12
   101a2: d6068693     	addi	a3, a3, -0x2a0
   101a6: 0542         	slli	a0, a0, 0x10
   101a8: 9636         	add	a2, a2, a3
   101aa: 8161         	srli	a0, a0, 0x18
   101ac: 9536         	add	a0, a0, a3
   101ae: 00064603     	lbu	a2, 0x0(a2)
   101b2: 00054503     	lbu	a0, 0x0(a0)
   101b6: 0622         	slli	a2, a2, 0x8
   101b8: 46c1         	li	a3, 0x10
   101ba: 8d51         	or	a0, a0, a2
   101bc: 8e8d         	sub	a3, a3, a1
   101be: 00d55533     	srl	a0, a0, a3
   101c2: 8082         	ret

000101c4 <gz_put>:
   101c4: 0055d793     	srli	a5, a1, 0x5
   101c8: 01f5f713     	andi	a4, a1, 0x1f
   101cc: 078a         	slli	a5, a5, 0x2
   101ce: e709         	bnez	a4, 0x101d8 <gz_put+0x14>
   101d0: 00f50833     	add	a6, a0, a5
   101d4: 00082023     	sw	zero, 0x0(a6)
   101d8: 953e         	add	a0, a0, a5
   101da: 411c         	lw	a5, 0x0(a0)
   101dc: 00e61833     	sll	a6, a2, a4
   101e0: 0107e7b3     	or	a5, a5, a6
   101e4: 00d70833     	add	a6, a4, a3
   101e8: 02100893     	li	a7, 0x21
   101ec: c11c         	sw	a5, 0x0(a0)
   101ee: 01186763     	bltu	a6, a7, 0x101fc <gz_put+0x38>
   101f2: 40e00733     	neg	a4, a4
   101f6: 00e65633     	srl	a2, a2, a4
   101fa: c150         	sw	a2, 0x4(a0)
   101fc: 00d58533     	add	a0, a1, a3
   10200: 8082         	ret

00010202 <gz_symbol>:
   10202: 09000693     	li	a3, 0x90
   10206: 04d67263     	bgeu	a2, a3, 0x1024a <gz_symbol+0x48>
   1020a: 000126b7     	lui	a3, 0x12
   1020e: 96b2         	add	a3, a3, a2
   10210: d906c683     	lbu	a3, -0x270(a3)
   10214: 0055d713     	srli	a4, a1, 0x5
   10218: 01f5f613     	andi	a2, a1, 0x1f
   1021c: 070a         	slli	a4, a4, 0x2
   1021e: e609         	bnez	a2, 0x10228 <gz_symbol+0x26>
   10220: 00e507b3     	add	a5, a0, a4
   10224: 0007a023     	sw	zero, 0x0(a5)
   10228: 953a         	add	a0, a0, a4
   1022a: 4118         	lw	a4, 0x0(a0)
   1022c: 00c697b3     	sll	a5, a3, a2
   10230: 8f5d         	or	a4, a4, a5
   10232: 47e5         	li	a5, 0x19
   10234: c118         	sw	a4, 0x0(a0)
   10236: 00f66763     	bltu	a2, a5, 0x10244 <gz_symbol+0x42>
   1023a: 40c00633     	neg	a2, a2
   1023e: 00c6d633     	srl	a2, a3, a2
   10242: c150         	sw	a2, 0x4(a0)
   10244: 00858513     	addi	a0, a1, 0x8
   10248: 8082         	ret
   1024a: 10000693     	li	a3, 0x100
   1024e: 04d67563     	bgeu	a2, a3, 0x10298 <gz_symbol+0x96>
   10252: 000126b7     	lui	a3, 0x12
   10256: 96b2         	add	a3, a3, a2
   10258: d606c683     	lbu	a3, -0x2a0(a3)
   1025c: 00169613     	slli	a2, a3, 0x1
   10260: 0055d713     	srli	a4, a1, 0x5
   10264: 01f5f693     	andi	a3, a1, 0x1f
   10268: 0605         	addi	a2, a2, 0x1
   1026a: 070a         	slli	a4, a4, 0x2
   1026c: e689         	bnez	a3, 0x10276 <gz_symbol+0x74>
   1026e: 00e507b3     	add	a5, a0, a4
   10272: 0007a023     	sw	zero, 0x0(a5)
   10276: 953a         	add	a0, a0, a4
   10278: 4118         	lw	a4, 0x0(a0)
   1027a: 00d617b3     	sll	a5, a2, a3
   1027e: 8f5d         	or	a4, a4, a5
   10280: 47e1         	li	a5, 0x18
   10282: c118         	sw	a4, 0x0(a0)
   10284: 00f6e763     	bltu	a3, a5, 0x10292 <gz_symbol+0x90>
   10288: 40d006b3     	neg	a3, a3
   1028c: 00d65633     	srl	a2, a2, a3
   10290: c150         	sw	a2, 0x4(a0)
   10292: 00958513     	addi	a0, a1, 0x9
   10296: 8082         	ret
   10298: 11800693     	li	a3, 0x118
   1029c: 04d67963     	bgeu	a2, a3, 0x102ee <gz_symbol+0xec>
   102a0: f0060613     	addi	a2, a2, -0x100
   102a4: 0ff67613     	zext.b	a2, a2
   102a8: 000126b7     	lui	a3, 0x12
   102ac: 96b2         	add	a3, a3, a2
   102ae: d606c683     	lbu	a3, -0x2a0(a3)
   102b2: 00869613     	slli	a2, a3, 0x8
   102b6: 0055d713     	srli	a4, a1, 0x5
   102ba: 01f5f693     	andi	a3, a1, 0x1f
   102be: 8225         	srli	a2, a2, 0x9
   102c0: 070a         	slli	a4, a4, 0x2
   102c2: e689         	bnez	a3, 0x102cc <gz_symbol+0xca>
   102c4: 00e507b3     	add	a5, a0, a4
   102c8: 0007a023     	sw	zero, 0x0(a5)
   102cc: 953a         	add	a0, a0, a4
   102ce: 4118         	lw	a4, 0x0(a0)
   102d0: 00d617b3     	sll	a5, a2, a3
   102d4: 8f5d         	or	a4, a4, a5
   102d6: 47e9         	li	a5, 0x1a
   102d8: c118         	sw	a4, 0x0(a0)
   102da: 00f6e763     	bltu	a3, a5, 0x102e8 <gz_symbol+0xe6>
   102de: 40d006b3     	neg	a3, a3
   102e2: 00d65633     	srl	a2, a2, a3
   102e6: c150         	sw	a2, 0x4(a0)
   102e8: 00758513     	addi	a0, a1, 0x7
   102ec: 8082         	ret
   102ee: fa860613     	addi	a2, a2, -0x58
   102f2: 0ff67693     	zext.b	a3, a2
   102f6: 00012637     	lui	a2, 0x12
   102fa: 9636         	add	a2, a2, a3
   102fc: d6064603     	lbu	a2, -0x2a0(a2)
   10300: 0055d713     	srli	a4, a1, 0x5
   10304: 01f5f693     	andi	a3, a1, 0x1f
   10308: 070a         	slli	a4, a4, 0x2
   1030a: e689         	bnez	a3, 0x10314 <gz_symbol+0x112>
   1030c: 00e507b3     	add	a5, a0, a4
   10310: 0007a023     	sw	zero, 0x0(a5)
   10314: 953a         	add	a0, a0, a4
   10316: 4118         	lw	a4, 0x0(a0)
   10318: 00d617b3     	sll	a5, a2, a3
   1031c: 8f5d         	or	a4, a4, a5
   1031e: 47e5         	li	a5, 0x19
   10320: c118         	sw	a4, 0x0(a0)
   10322: 00f6e763     	bltu	a3, a5, 0x10330 <gz_symbol+0x12e>
   10326: 40d006b3     	neg	a3, a3
   1032a: 00d65633     	srl	a2, a2, a3
   1032e: c150         	sw	a2, 0x4(a0)
   10330: 00858513     	addi	a0, a1, 0x8
   10334: 8082         	ret

00010336 <gz_length>:
   10336: 1101         	addi	sp, sp, -0x20
   10338: ce06         	sw	ra, 0x1c(sp)
   1033a: cc22         	sw	s0, 0x18(sp)
   1033c: ca26         	sw	s1, 0x14(sp)
   1033e: c84a         	sw	s2, 0x10(sp)
   10340: c64e         	sw	s3, 0xc(sp)
   10342: 10200693     	li	a3, 0x102
   10346: 00d61663     	bne	a2, a3, 0x10352 <gz_length+0x1c>
   1034a: 11d00613     	li	a2, 0x11d
   1034e: 3d55         	jal	0x10202 <gz_symbol>
   10350: a049         	j	0x103d2 <gz_length+0x9c>
   10352: ffd60913     	addi	s2, a2, -0x3
   10356: 46a1         	li	a3, 0x8
   10358: 00d97663     	bgeu	s2, a3, 0x10364 <gz_length+0x2e>
   1035c: 0fe60613     	addi	a2, a2, 0xfe
   10360: 354d         	jal	0x10202 <gz_symbol>
   10362: a885         	j	0x103d2 <gz_length+0x9c>
   10364: 00195613     	srli	a2, s2, 0x1
   10368: 4985         	li	s3, 0x1
   1036a: 4485         	li	s1, 0x1
   1036c: 00d66963     	bltu	a2, a3, 0x1037e <gz_length+0x48>
   10370: 4485         	li	s1, 0x1
   10372: 461d         	li	a2, 0x7
   10374: 0485         	addi	s1, s1, 0x1
   10376: 009956b3     	srl	a3, s2, s1
   1037a: fed66de3     	bltu	a2, a3, 0x10374 <gz_length+0x3e>
   1037e: 00249613     	slli	a2, s1, 0x2
   10382: 009956b3     	srl	a3, s2, s1
   10386: 9636         	add	a2, a2, a3
   10388: 10160613     	addi	a2, a2, 0x101
   1038c: 842a         	mv	s0, a0
   1038e: 3d95         	jal	0x10202 <gz_symbol>
   10390: 009995b3     	sll	a1, s3, s1
   10394: 15fd         	addi	a1, a1, -0x1
   10396: 00555693     	srli	a3, a0, 0x5
   1039a: 01f57613     	andi	a2, a0, 0x1f
   1039e: 00b975b3     	and	a1, s2, a1
   103a2: 068a         	slli	a3, a3, 0x2
   103a4: e609         	bnez	a2, 0x103ae <gz_length+0x78>
   103a6: 00d40733     	add	a4, s0, a3
   103aa: 00072023     	sw	zero, 0x0(a4)
   103ae: 9436         	add	s0, s0, a3
   103b0: 4014         	lw	a3, 0x0(s0)
   103b2: 00c59733     	sll	a4, a1, a2
   103b6: 8ed9         	or	a3, a3, a4
   103b8: 00960733     	add	a4, a2, s1
   103bc: 02100793     	li	a5, 0x21
   103c0: c014         	sw	a3, 0x0(s0)
   103c2: 00f76763     	bltu	a4, a5, 0x103d0 <gz_length+0x9a>
   103c6: 40c00633     	neg	a2, a2
   103ca: 00c5d5b3     	srl	a1, a1, a2
   103ce: c04c         	sw	a1, 0x4(s0)
   103d0: 9526         	add	a0, a0, s1
   103d2: 40f2         	lw	ra, 0x1c(sp)
   103d4: 4462         	lw	s0, 0x18(sp)
   103d6: 44d2         	lw	s1, 0x14(sp)
   103d8: 4942         	lw	s2, 0x10(sp)
   103da: 49b2         	lw	s3, 0xc(sp)
   103dc: 6105         	addi	sp, sp, 0x20
   103de: 8082         	ret

000103e0 <gz_distance>:
   103e0: fff60693     	addi	a3, a2, -0x1
   103e4: 4611         	li	a2, 0x4
   103e6: 04c6f763     	bgeu	a3, a2, 0x10434 <gz_distance+0x54>
   103ea: 0ff6f613     	zext.b	a2, a3
   103ee: 000126b7     	lui	a3, 0x12
   103f2: 96b2         	add	a3, a3, a2
   103f4: d606c683     	lbu	a3, -0x2a0(a3)
   103f8: 00869613     	slli	a2, a3, 0x8
   103fc: 0055d713     	srli	a4, a1, 0x5
   10400: 01f5f693     	andi	a3, a1, 0x1f
   10404: 822d         	srli	a2, a2, 0xb
   10406: 070a         	slli	a4, a4, 0x2
   10408: e689         	bnez	a3, 0x10412 <gz_distance+0x32>
   1040a: 00e507b3     	add	a5, a0, a4
   1040e: 0007a023     	sw	zero, 0x0(a5)
   10412: 953a         	add	a0, a0, a4
   10414: 4118         	lw	a4, 0x0(a0)
   10416: 00d617b3     	sll	a5, a2, a3
   1041a: 8f5d         	or	a4, a4, a5
   1041c: 47f1         	li	a5, 0x1c
   1041e: c118         	sw	a4, 0x0(a0)
   10420: 00f6e763     	bltu	a3, a5, 0x1042e <gz_distance+0x4e>
   10424: 40d006b3     	neg	a3, a3
   10428: 00d65633     	srl	a2, a2, a3
   1042c: c150         	sw	a2, 0x4(a0)
   1042e: 00558513     	addi	a0, a1, 0x5
   10432: 8082         	ret
   10434: 0016d713     	srli	a4, a3, 0x1
   10438: 00c76a63     	bltu	a4, a2, 0x1044c <gz_distance+0x6c>
   1043c: 4605         	li	a2, 0x1
   1043e: 470d         	li	a4, 0x3
   10440: 0605         	addi	a2, a2, 0x1
   10442: 00c6d7b3     	srl	a5, a3, a2
   10446: fef76de3     	bltu	a4, a5, 0x10440 <gz_distance+0x60>
   1044a: a011         	j	0x1044e <gz_distance+0x6e>
   1044c: 4605         	li	a2, 0x1
   1044e: 00161713     	slli	a4, a2, 0x1
   10452: 00c6d7b3     	srl	a5, a3, a2
   10456: 973e         	add	a4, a4, a5
   10458: 0ff77713     	zext.b	a4, a4
   1045c: 000127b7     	lui	a5, 0x12
   10460: 97ba         	add	a5, a5, a4
   10462: d607c783     	lbu	a5, -0x2a0(a5)
   10466: 00879713     	slli	a4, a5, 0x8
   1046a: 0055d813     	srli	a6, a1, 0x5
   1046e: 01f5f793     	andi	a5, a1, 0x1f
   10472: 832d         	srli	a4, a4, 0xb
   10474: 080a         	slli	a6, a6, 0x2
   10476: e789         	bnez	a5, 0x10480 <gz_distance+0xa0>
   10478: 010508b3     	add	a7, a0, a6
   1047c: 0008a023     	sw	zero, 0x0(a7)
   10480: 982a         	add	a6, a6, a0
   10482: 00082883     	lw	a7, 0x0(a6)
   10486: 00f712b3     	sll	t0, a4, a5
   1048a: 0058e8b3     	or	a7, a7, t0
   1048e: 42f1         	li	t0, 0x1c
   10490: 01182023     	sw	a7, 0x0(a6)
   10494: 0057e863     	bltu	a5, t0, 0x104a4 <gz_distance+0xc4>
   10498: 40f007b3     	neg	a5, a5
   1049c: 00f75733     	srl	a4, a4, a5
   104a0: 00e82223     	sw	a4, 0x4(a6)
   104a4: 4705         	li	a4, 0x1
   104a6: 00c71733     	sll	a4, a4, a2
   104aa: 0595         	addi	a1, a1, 0x5
   104ac: fff70793     	addi	a5, a4, -0x1
   104b0: 0055d813     	srli	a6, a1, 0x5
   104b4: 01f5f713     	andi	a4, a1, 0x1f
   104b8: 8efd         	and	a3, a3, a5
   104ba: 00281793     	slli	a5, a6, 0x2
   104be: e709         	bnez	a4, 0x104c8 <gz_distance+0xe8>
   104c0: 00f50833     	add	a6, a0, a5
   104c4: 00082023     	sw	zero, 0x0(a6)
   104c8: 953e         	add	a0, a0, a5
   104ca: 411c         	lw	a5, 0x0(a0)
   104cc: 00e69833     	sll	a6, a3, a4
   104d0: 0107e7b3     	or	a5, a5, a6
   104d4: 00c70833     	add	a6, a4, a2
   104d8: 02100893     	li	a7, 0x21
   104dc: c11c         	sw	a5, 0x0(a0)
   104de: 01186763     	bltu	a6, a7, 0x104ec <gz_distance+0x10c>
   104e2: 40e00733     	neg	a4, a4
   104e6: 00e6d6b3     	srl	a3, a3, a4
   104ea: c154         	sw	a3, 0x4(a0)
   104ec: 00c58533     	add	a0, a1, a2
   104f0: 8082         	ret

000104f2 <gz_match>:
   104f2: 02d5fd63     	bgeu	a1, a3, 0x1052c <gz_match+0x3a>
   104f6: 4801         	li	a6, 0x0
   104f8: 00b50733     	add	a4, a0, a1
   104fc: 962a         	add	a2, a2, a0
   104fe: 0585         	addi	a1, a1, 0x1
   10500: 10100793     	li	a5, 0x101
   10504: 8542         	mv	a0, a6
   10506: 983a         	add	a6, a6, a4
   10508: 00a608b3     	add	a7, a2, a0
   1050c: 00084803     	lbu	a6, 0x0(a6)
   10510: 0008c883     	lbu	a7, 0x0(a7)
   10514: 01181b63     	bne	a6, a7, 0x1052a <gz_match+0x38>
   10518: 00150813     	addi	a6, a0, 0x1
   1051c: 0107e663     	bltu	a5, a6, 0x10528 <gz_match+0x36>
   10520: 00a588b3     	add	a7, a1, a0
   10524: fed8e0e3     	bltu	a7, a3, 0x10504 <gz_match+0x12>
   10528: 0505         	addi	a0, a0, 0x1
   1052a: 8082         	ret
   1052c: 4501         	li	a0, 0x0
   1052e: 8082         	ret

00010530 <gz_block>:
   10530: 7139         	addi	sp, sp, -0x40
   10532: de06         	sw	ra, 0x3c(sp)
   10534: dc22         	sw	s0, 0x38(sp)
   10536: da26         	sw	s1, 0x34(sp)
   10538: d84a         	sw	s2, 0x30(sp)
   1053a: d64e         	sw	s3, 0x2c(sp)
   1053c: d452         	sw	s4, 0x28(sp)
   1053e: d256         	sw	s5, 0x24(sp)
   10540: d05a         	sw	s6, 0x20(sp)
   10542: ce5e         	sw	s7, 0x1c(sp)
   10544: cc62         	sw	s8, 0x18(sp)
   10546: ca66         	sw	s9, 0x14(sp)
   10548: c86a         	sw	s10, 0x10(sp)
   1054a: c66e         	sw	s11, 0xc(sp)
   1054c: 8432         	mv	s0, a2
   1054e: 892e         	mv	s2, a1
   10550: 89aa         	mv	s3, a0
   10552: 6505         	lui	a0, 0x1
   10554: 9536         	add	a0, a0, a3
   10556: 85b6         	mv	a1, a3
   10558: 0005a023     	sw	zero, 0x0(a1)
   1055c: 0005a223     	sw	zero, 0x4(a1)
   10560: 0005a423     	sw	zero, 0x8(a1)
   10564: 0005a623     	sw	zero, 0xc(a1)
   10568: 0005a823     	sw	zero, 0x10(a1)
   1056c: 0005aa23     	sw	zero, 0x14(a1)
   10570: 0005ac23     	sw	zero, 0x18(a1)
   10574: 0005ae23     	sw	zero, 0x1c(a1)
   10578: 0205a023     	sw	zero, 0x20(a1)
   1057c: 0205a223     	sw	zero, 0x24(a1)
   10580: 0205a423     	sw	zero, 0x28(a1)
   10584: 0205a623     	sw	zero, 0x2c(a1)
   10588: 0205a823     	sw	zero, 0x30(a1)
   1058c: 0205aa23     	sw	zero, 0x34(a1)
   10590: 0205ac23     	sw	zero, 0x38(a1)
   10594: 0205ae23     	sw	zero, 0x3c(a1)
   10598: 04058593     	addi	a1, a1, 0x40
   1059c: faa59ee3     	bne	a1, a0, 0x10558 <gz_block+0x28>
   105a0: 4608         	lw	a0, 0x8(a2)
   105a2: 000305b7     	lui	a1, 0x30
   105a6: 8d4d         	or	a0, a0, a1
   105a8: c608         	sw	a0, 0x8(a2)
   105aa: 2e090063     	beqz	s2, 0x1088a <.Ltmp5+0x1f0>
   105ae: 84b6         	mv	s1, a3
   105b0: 4a01         	li	s4, 0x0
   105b2: 05300593     	li	a1, 0x53
   105b6: 0fb00a93     	li	s5, 0xfb
   105ba: 4b7d         	li	s6, 0x1f
   105bc: 4b89         	li	s7, 0x2
   105be: 10200c13     	li	s8, 0x102
   105c2: 4d0d         	li	s10, 0x3
   105c4: a809         	j	0x105d6 <gz_block+0xa6>
   105c6: 00054603     	lbu	a2, 0x0(a0)
   105ca: 0a05         	addi	s4, s4, 0x1
   105cc: 8522         	mv	a0, s0
   105ce: 3915         	jal	0x10202 <gz_symbol>
   105d0: 85aa         	mv	a1, a0
   105d2: 2b2a7e63     	bgeu	s4, s2, 0x1088e <.Ltmp5+0x1f4>
   105d6: 002a0613     	addi	a2, s4, 0x2
   105da: 01498533     	add	a0, s3, s4
   105de: ff2674e3     	bgeu	a2, s2, 0x105c6 <gz_block+0x96>
   105e2: 00054603     	lbu	a2, 0x0(a0)
   105e6: 00154683     	lbu	a3, 0x1(a0)
   105ea: 00254703     	lbu	a4, 0x2(a0)
   105ee: 03560633     	mul	a2, a2, s5
   105f2: 036686b3     	mul	a3, a3, s6
   105f6: 96ba         	add	a3, a3, a4
   105f8: 9636         	add	a2, a2, a3
   105fa: 3ff67613     	andi	a2, a2, 0x3ff
   105fe: 060a         	slli	a2, a2, 0x2
   10600: 00c486b3     	add	a3, s1, a2
   10604: 0006ad83     	lw	s11, 0x0(a3)
   10608: 001a0613     	addi	a2, s4, 0x1
   1060c: c290         	sw	a2, 0x0(a3)
   1060e: fa0d8ce3     	beqz	s11, 0x105c6 <gz_block+0x96>
   10612: 013d86b3     	add	a3, s11, s3
   10616: 00054703     	lbu	a4, 0x0(a0)
   1061a: fff6c783     	lbu	a5, -0x1(a3)
   1061e: faf714e3     	bne	a4, a5, 0x105c6 <gz_block+0x96>
   10622: 40c90733     	sub	a4, s2, a2
   10626: 10100793     	li	a5, 0x101
   1062a: 00f76463     	bltu	a4, a5, 0x10632 <gz_block+0x102>
   1062e: 10100713     	li	a4, 0x101
   10632: f9267ae3     	bgeu	a2, s2, 0x105c6 <gz_block+0x96>
   10636: 16fd         	addi	a3, a3, -0x1
   10638: 862a         	mv	a2, a0
   1063a: 4791         	li	a5, 0x4
   1063c: 04f76163     	bltu	a4, a5, 0x1067e <.Ltmp3>

00010640 <.Ltmp4>:
   10640: 00164783     	lbu	a5, 0x1(a2)
   10644: 0016c803     	lbu	a6, 0x1(a3)
   10648: 05079963     	bne	a5, a6, 0x1069a <.Ltmp5>
   1064c: 00264783     	lbu	a5, 0x2(a2)
   10650: 0026c803     	lbu	a6, 0x2(a3)
   10654: 05079263     	bne	a5, a6, 0x10698 <.Ltmp6>
   10658: 00364783     	lbu	a5, 0x3(a2)
   1065c: 0036c803     	lbu	a6, 0x3(a3)
   10660: 03079b63     	bne	a5, a6, 0x10696 <.Ltmp7>
   10664: 00464783     	lbu	a5, 0x4(a2)
   10668: 0046c803     	lbu	a6, 0x4(a3)
   1066c: 03079463     	bne	a5, a6, 0x10694 <.Ltmp8>
   10670: 0611         	addi	a2, a2, 0x4
   10672: 0691         	addi	a3, a3, 0x4
   10674: 1771         	addi	a4, a4, -0x4
   10676: 4791         	li	a5, 0x4
   10678: fcf774e3     	bgeu	a4, a5, 0x10640 <.Ltmp4>
   1067c: cf19         	beqz	a4, 0x1069a <.Ltmp5>

0001067e <.Ltmp3>:
   1067e: 00164783     	lbu	a5, 0x1(a2)
   10682: 0016c803     	lbu	a6, 0x1(a3)
   10686: 01079a63     	bne	a5, a6, 0x1069a <.Ltmp5>
   1068a: 0605         	addi	a2, a2, 0x1
   1068c: 0685         	addi	a3, a3, 0x1
   1068e: 177d         	addi	a4, a4, -0x1
   10690: f77d         	bnez	a4, 0x1067e <.Ltmp3>
   10692: a021         	j	0x1069a <.Ltmp5>

00010694 <.Ltmp8>:
   10694: 0605         	addi	a2, a2, 0x1

00010696 <.Ltmp7>:
   10696: 0605         	addi	a2, a2, 0x1

00010698 <.Ltmp6>:
   10698: 0605         	addi	a2, a2, 0x1

0001069a <.Ltmp5>:
   1069a: 0605         	addi	a2, a2, 0x1
   1069c: 40a60cb3     	sub	s9, a2, a0
   106a0: f39bf3e3     	bgeu	s7, s9, 0x105c6 <gz_block+0x96>
   106a4: 098c9c63     	bne	s9, s8, 0x1073c <.Ltmp5+0xa2>
   106a8: 0055d613     	srli	a2, a1, 0x5
   106ac: 01f5f513     	andi	a0, a1, 0x1f
   106b0: 060a         	slli	a2, a2, 0x2
   106b2: e509         	bnez	a0, 0x106bc <.Ltmp5+0x22>
   106b4: 00c406b3     	add	a3, s0, a2
   106b8: 0006a023     	sw	zero, 0x0(a3)
   106bc: 9622         	add	a2, a2, s0
   106be: 4214         	lw	a3, 0x0(a2)
   106c0: 0a300793     	li	a5, 0xa3
   106c4: 00a79733     	sll	a4, a5, a0
   106c8: 8ed9         	or	a3, a3, a4
   106ca: c214         	sw	a3, 0x0(a2)
   106cc: 46e5         	li	a3, 0x19
   106ce: 00d56763     	bltu	a0, a3, 0x106dc <.Ltmp5+0x42>
   106d2: 40a00533     	neg	a0, a0
   106d6: 00a7d533     	srl	a0, a5, a0
   106da: c248         	sw	a0, 0x4(a2)
   106dc: 00858513     	addi	a0, a1, 0x8
   106e0: 41ba0633     	sub	a2, s4, s11
   106e4: 00555713     	srli	a4, a0, 0x5
   106e8: 01f57693     	andi	a3, a0, 0x1f
   106ec: 00550593     	addi	a1, a0, 0x5
   106f0: 4791         	li	a5, 0x4
   106f2: 0ef67363     	bgeu	a2, a5, 0x107d8 <.Ltmp5+0x13e>
   106f6: 0ff67513     	zext.b	a0, a2
   106fa: 00012637     	lui	a2, 0x12
   106fe: d6060613     	addi	a2, a2, -0x2a0
   10702: 9532         	add	a0, a0, a2
   10704: 00054503     	lbu	a0, 0x0(a0)
   10708: 00271613     	slli	a2, a4, 0x2
   1070c: e689         	bnez	a3, 0x10716 <.Ltmp5+0x7c>
   1070e: 00c40733     	add	a4, s0, a2
   10712: 00072023     	sw	zero, 0x0(a4)
   10716: 9622         	add	a2, a2, s0
   10718: 4218         	lw	a4, 0x0(a2)
   1071a: 810d         	srli	a0, a0, 0x3
   1071c: 00d517b3     	sll	a5, a0, a3
   10720: 8f5d         	or	a4, a4, a5
   10722: c218         	sw	a4, 0x0(a2)
   10724: 4771         	li	a4, 0x1c
   10726: 00e6e763     	bltu	a3, a4, 0x10734 <.Ltmp5+0x9a>
   1072a: 40d006b3     	neg	a3, a3
   1072e: 00d55533     	srl	a0, a0, a3
   10732: c248         	sw	a0, 0x4(a2)
   10734: 9a66         	add	s4, s4, s9
   10736: eb2a60e3     	bltu	s4, s2, 0x105d6 <gz_block+0xa6>
   1073a: aa91         	j	0x1088e <.Ltmp5+0x1f4>
   1073c: ffdc8c13     	addi	s8, s9, -0x3
   10740: 4621         	li	a2, 0x8
   10742: 00cc7763     	bgeu	s8, a2, 0x10750 <.Ltmp5+0xb6>
   10746: 0fec8613     	addi	a2, s9, 0xfe
   1074a: 8522         	mv	a0, s0
   1074c: 3c5d         	jal	0x10202 <gz_symbol>
   1074e: a885         	j	0x107be <.Ltmp5+0x124>
   10750: 4b85         	li	s7, 0x1
   10752: 001c5513     	srli	a0, s8, 0x1
   10756: 00c56863     	bltu	a0, a2, 0x10766 <.Ltmp5+0xcc>
   1075a: 461d         	li	a2, 0x7
   1075c: 0b85         	addi	s7, s7, 0x1
   1075e: 017c5533     	srl	a0, s8, s7
   10762: fea66de3     	bltu	a2, a0, 0x1075c <.Ltmp5+0xc2>
   10766: 002b9513     	slli	a0, s7, 0x2
   1076a: 017c5633     	srl	a2, s8, s7
   1076e: 9532         	add	a0, a0, a2
   10770: 10150613     	addi	a2, a0, 0x101
   10774: 8522         	mv	a0, s0
   10776: 3471         	jal	0x10202 <gz_symbol>
   10778: 00555613     	srli	a2, a0, 0x5
   1077c: 01f57593     	andi	a1, a0, 0x1f
   10780: 060a         	slli	a2, a2, 0x2
   10782: e589         	bnez	a1, 0x1078c <.Ltmp5+0xf2>
   10784: 00c406b3     	add	a3, s0, a2
   10788: 0006a023     	sw	zero, 0x0(a3)
   1078c: 9622         	add	a2, a2, s0
   1078e: 4685         	li	a3, 0x1
   10790: 017696b3     	sll	a3, a3, s7
   10794: 4218         	lw	a4, 0x0(a2)
   10796: 16fd         	addi	a3, a3, -0x1
   10798: 00dc76b3     	and	a3, s8, a3
   1079c: 00b697b3     	sll	a5, a3, a1
   107a0: 8f5d         	or	a4, a4, a5
   107a2: 017587b3     	add	a5, a1, s7
   107a6: c218         	sw	a4, 0x0(a2)
   107a8: 02100713     	li	a4, 0x21
   107ac: 00e7e763     	bltu	a5, a4, 0x107ba <.Ltmp5+0x120>
   107b0: 40b005b3     	neg	a1, a1
   107b4: 00b6d5b3     	srl	a1, a3, a1
   107b8: c24c         	sw	a1, 0x4(a2)
   107ba: 955e         	add	a0, a0, s7
   107bc: 4b89         	li	s7, 0x2
   107be: 10200c13     	li	s8, 0x102
   107c2: 41ba0633     	sub	a2, s4, s11
   107c6: 00555713     	srli	a4, a0, 0x5
   107ca: 01f57693     	andi	a3, a0, 0x1f
   107ce: 00550593     	addi	a1, a0, 0x5
   107d2: 4791         	li	a5, 0x4
   107d4: f2f661e3     	bltu	a2, a5, 0x106f6 <.Ltmp5+0x5c>
   107d8: 00165513     	srli	a0, a2, 0x1
   107dc: 00f56963     	bltu	a0, a5, 0x107ee <.Ltmp5+0x154>
   107e0: 4505         	li	a0, 0x1
   107e2: 0505         	addi	a0, a0, 0x1
   107e4: 00a657b3     	srl	a5, a2, a0
   107e8: fefd6de3     	bltu	s10, a5, 0x107e2 <.Ltmp5+0x148>
   107ec: a011         	j	0x107f0 <.Ltmp5+0x156>
   107ee: 4505         	li	a0, 0x1
   107f0: 00151793     	slli	a5, a0, 0x1
   107f4: 00a65833     	srl	a6, a2, a0
   107f8: 97c2         	add	a5, a5, a6
   107fa: 0ff7f793     	zext.b	a5, a5
   107fe: 00012837     	lui	a6, 0x12
   10802: d6080813     	addi	a6, a6, -0x2a0
   10806: 97c2         	add	a5, a5, a6
   10808: 0007c783     	lbu	a5, 0x0(a5)
   1080c: 070a         	slli	a4, a4, 0x2
   1080e: e689         	bnez	a3, 0x10818 <.Ltmp5+0x17e>
   10810: 00e40833     	add	a6, s0, a4
   10814: 00082023     	sw	zero, 0x0(a6)
   10818: 9722         	add	a4, a4, s0
   1081a: 00072803     	lw	a6, 0x0(a4)
   1081e: 838d         	srli	a5, a5, 0x3
   10820: 00d798b3     	sll	a7, a5, a3
   10824: 01186833     	or	a6, a6, a7
   10828: 01072023     	sw	a6, 0x0(a4)
   1082c: 4871         	li	a6, 0x1c
   1082e: 0106e763     	bltu	a3, a6, 0x1083c <.Ltmp5+0x1a2>
   10832: 40d006b3     	neg	a3, a3
   10836: 00d7d6b3     	srl	a3, a5, a3
   1083a: c354         	sw	a3, 0x4(a4)
   1083c: 0055d713     	srli	a4, a1, 0x5
   10840: 01f5f693     	andi	a3, a1, 0x1f
   10844: 070a         	slli	a4, a4, 0x2
   10846: e689         	bnez	a3, 0x10850 <.Ltmp5+0x1b6>
   10848: 00e407b3     	add	a5, s0, a4
   1084c: 0007a023     	sw	zero, 0x0(a5)
   10850: 9722         	add	a4, a4, s0
   10852: 4785         	li	a5, 0x1
   10854: 00a797b3     	sll	a5, a5, a0
   10858: 00072803     	lw	a6, 0x0(a4)
   1085c: 17fd         	addi	a5, a5, -0x1
   1085e: 8e7d         	and	a2, a2, a5
   10860: 00d617b3     	sll	a5, a2, a3
   10864: 00f867b3     	or	a5, a6, a5
   10868: 00a68833     	add	a6, a3, a0
   1086c: c31c         	sw	a5, 0x0(a4)
   1086e: 02100793     	li	a5, 0x21
   10872: 00f86763     	bltu	a6, a5, 0x10880 <.Ltmp5+0x1e6>
   10876: 40d006b3     	neg	a3, a3
   1087a: 00d65633     	srl	a2, a2, a3
   1087e: c350         	sw	a2, 0x4(a4)
   10880: 95aa         	add	a1, a1, a0
   10882: 9a66         	add	s4, s4, s9
   10884: d52a69e3     	bltu	s4, s2, 0x105d6 <gz_block+0xa6>
   10888: a019         	j	0x1088e <.Ltmp5+0x1f4>
   1088a: 05300593     	li	a1, 0x53
   1088e: 10000613     	li	a2, 0x100
   10892: 8522         	mv	a0, s0
   10894: 32bd         	jal	0x10202 <gz_symbol>
   10896: 50f2         	lw	ra, 0x3c(sp)
   10898: 5462         	lw	s0, 0x38(sp)
   1089a: 54d2         	lw	s1, 0x34(sp)
   1089c: 5942         	lw	s2, 0x30(sp)
   1089e: 59b2         	lw	s3, 0x2c(sp)
   108a0: 5a22         	lw	s4, 0x28(sp)
   108a2: 5a92         	lw	s5, 0x24(sp)
   108a4: 5b02         	lw	s6, 0x20(sp)
   108a6: 4bf2         	lw	s7, 0x1c(sp)
   108a8: 4c62         	lw	s8, 0x18(sp)
   108aa: 4cd2         	lw	s9, 0x14(sp)
   108ac: 4d42         	lw	s10, 0x10(sp)
   108ae: 4db2         	lw	s11, 0xc(sp)
   108b0: 6121         	addi	sp, sp, 0x40
   108b2: 8082         	ret

000108b4 <gz_encode>:
   108b4: 1101         	addi	sp, sp, -0x20
   108b6: ce06         	sw	ra, 0x1c(sp)
   108b8: cc22         	sw	s0, 0x18(sp)
   108ba: ca26         	sw	s1, 0x14(sp)
   108bc: c84a         	sw	s2, 0x10(sp)
   108be: c64e         	sw	s3, 0xc(sp)
   108c0: c452         	sw	s4, 0x8(sp)
   108c2: c256         	sw	s5, 0x4(sp)
   108c4: 8432         	mv	s0, a2
   108c6: 6605         	lui	a2, 0x1
   108c8: 00b67463     	bgeu	a2, a1, 0x108d0 <gz_encode+0x1c>
   108cc: 4501         	li	a0, 0x0
   108ce: a09d         	j	0x10934 <gz_encode+0x80>
   108d0: 00089637     	lui	a2, 0x89
   108d4: 6741         	lui	a4, 0x10
   108d6: b1f60613     	addi	a2, a2, -0x4e1
   108da: f0070a93     	addi	s5, a4, -0x100
   108de: c010         	sw	a2, 0x0(s0)
   108e0: 00042223     	sw	zero, 0x4(s0)
   108e4: 01542423     	sw	s5, 0x8(s0)
   108e8: 84aa         	mv	s1, a0
   108ea: 892e         	mv	s2, a1
   108ec: 8622         	mv	a2, s0
   108ee: 89b6         	mv	s3, a3
   108f0: 3181         	jal	0x10530 <gz_block>
   108f2: 8a2a         	mv	s4, a0
   108f4: 8526         	mv	a0, s1
   108f6: 85ca         	mv	a1, s2
   108f8: 864e         	mv	a2, s3
   108fa: f0eff0ef     	jal	0x10008 <gz_crc>
   108fe: 84aa         	mv	s1, a0
   10900: 007a0593     	addi	a1, s4, 0x7
   10904: 0ffa8613     	addi	a2, s5, 0xff
   10908: 99e1         	andi	a1, a1, -0x8
   1090a: 8e69         	and	a2, a2, a0
   1090c: 46c1         	li	a3, 0x10
   1090e: 8522         	mv	a0, s0
   10910: 3855         	jal	0x101c4 <gz_put>
   10912: 85aa         	mv	a1, a0
   10914: 0104d613     	srli	a2, s1, 0x10
   10918: 46c1         	li	a3, 0x10
   1091a: 8522         	mv	a0, s0
   1091c: 3065         	jal	0x101c4 <gz_put>
   1091e: 85aa         	mv	a1, a0
   10920: 46c1         	li	a3, 0x10
   10922: 8522         	mv	a0, s0
   10924: 864a         	mv	a2, s2
   10926: 3879         	jal	0x101c4 <gz_put>
   10928: 85aa         	mv	a1, a0
   1092a: 46c1         	li	a3, 0x10
   1092c: 8522         	mv	a0, s0
   1092e: 4601         	li	a2, 0x0
   10930: 3851         	jal	0x101c4 <gz_put>
   10932: 810d         	srli	a0, a0, 0x3
   10934: 40f2         	lw	ra, 0x1c(sp)
   10936: 4462         	lw	s0, 0x18(sp)
   10938: 44d2         	lw	s1, 0x14(sp)
   1093a: 4942         	lw	s2, 0x10(sp)
   1093c: 49b2         	lw	s3, 0xc(sp)
   1093e: 4a22         	lw	s4, 0x8(sp)
   10940: 4a92         	lw	s5, 0x4(sp)
   10942: 6105         	addi	sp, sp, 0x20
   10944: 8082         	ret

00010946 <gz_get>:
   10946: 0055d693     	srli	a3, a1, 0x5
   1094a: 068a         	slli	a3, a3, 0x2
   1094c: 96aa         	add	a3, a3, a0
   1094e: 4288         	lw	a0, 0x0(a3)
   10950: 01f5f713     	andi	a4, a1, 0x1f
   10954: 00c707b3     	add	a5, a4, a2
   10958: 02100813     	li	a6, 0x21
   1095c: 00b55533     	srl	a0, a0, a1
   10960: 0107e863     	bltu	a5, a6, 0x10970 <gz_get+0x2a>
   10964: 42cc         	lw	a1, 0x4(a3)
   10966: 40e006b3     	neg	a3, a4
   1096a: 00d595b3     	sll	a1, a1, a3
   1096e: 8d4d         	or	a0, a0, a1
   10970: 4585         	li	a1, 0x1
   10972: 00c595b3     	sll	a1, a1, a2
   10976: 15fd         	addi	a1, a1, -0x1
   10978: 8d6d         	and	a0, a0, a1
   1097a: 8082         	ret

0001097c <gz_read_length>:
   1097c: 11d00693     	li	a3, 0x11d
   10980: 00d61563     	bne	a2, a3, 0x1098a <gz_read_length+0xe>
   10984: 10200513     	li	a0, 0x102
   10988: 8082         	ret
   1098a: 10900693     	li	a3, 0x109
   1098e: 00d67563     	bgeu	a2, a3, 0x10998 <gz_read_length+0x1c>
   10992: f0260513     	addi	a0, a2, -0xfe
   10996: 8082         	ret
   10998: 0055d693     	srli	a3, a1, 0x5
   1099c: 068a         	slli	a3, a3, 0x2
   1099e: eff60613     	addi	a2, a2, -0x101
   109a2: 96aa         	add	a3, a3, a0
   109a4: 00265513     	srli	a0, a2, 0x2
   109a8: 429c         	lw	a5, 0x0(a3)
   109aa: 157d         	addi	a0, a0, -0x1
   109ac: 8a0d         	andi	a2, a2, 0x3
   109ae: 00460813     	addi	a6, a2, 0x4
   109b2: 01f5f713     	andi	a4, a1, 0x1f
   109b6: 00a708b3     	add	a7, a4, a0
   109ba: 02100293     	li	t0, 0x21
   109be: 00b7d633     	srl	a2, a5, a1
   109c2: 00a815b3     	sll	a1, a6, a0
   109c6: 0058e863     	bltu	a7, t0, 0x109d6 <gz_read_length+0x5a>
   109ca: 42d4         	lw	a3, 0x4(a3)
   109cc: 40e00733     	neg	a4, a4
   109d0: 00e696b3     	sll	a3, a3, a4
   109d4: 8e55         	or	a2, a2, a3
   109d6: 4685         	li	a3, 0x1
   109d8: 00a69533     	sll	a0, a3, a0
   109dc: 157d         	addi	a0, a0, -0x1
   109de: 8d71         	and	a0, a0, a2
   109e0: 952e         	add	a0, a0, a1
   109e2: 050d         	addi	a0, a0, 0x3
   109e4: 8082         	ret

000109e6 <gz_unpack>:
   109e6: 7179         	addi	sp, sp, -0x30
   109e8: d622         	sw	s0, 0x2c(sp)
   109ea: d426         	sw	s1, 0x28(sp)
   109ec: d24a         	sw	s2, 0x24(sp)
   109ee: d04e         	sw	s3, 0x20(sp)
   109f0: ce52         	sw	s4, 0x1c(sp)
   109f2: cc56         	sw	s5, 0x18(sp)
   109f4: ca5a         	sw	s6, 0x14(sp)
   109f6: c85e         	sw	s7, 0x10(sp)
   109f8: c662         	sw	s8, 0xc(sp)
   109fa: 05400713     	li	a4, 0x54
   109fe: 28e5e063     	bltu	a1, a4, 0x10c7e <.Ltmp12+0x3e>
   10a02: 4701         	li	a4, 0x0
   10a04: 200007b7     	lui	a5, 0x20000
   10a08: 05300493     	li	s1, 0x53
   10a0c: 17fd         	addi	a5, a5, -0x1
   10a0e: 00013837     	lui	a6, 0x13
   10a12: a8080813     	addi	a6, a6, -0x580
   10a16: 10000893     	li	a7, 0x100
   10a1a: 11d00293     	li	t0, 0x11d
   10a1e: 4371         	li	t1, 0x1c
   10a20: 000123b7     	lui	t2, 0x12
   10a24: d6038393     	addi	t2, t2, -0x2a0
   10a28: 4e75         	li	t3, 0x1d
   10a2a: 4e91         	li	t4, 0x4
   10a2c: 02100f13     	li	t5, 0x21
   10a30: 4f85         	li	t6, 0x1
   10a32: 10900413     	li	s0, 0x109
   10a36: a031         	j	0x10a42 <gz_unpack+0x5c>
   10a38: 01390023     	sb	s3, 0x0(s2)
   10a3c: 0705         	addi	a4, a4, 0x1
   10a3e: 24b4f063     	bgeu	s1, a1, 0x10c7e <.Ltmp12+0x3e>
   10a42: 0034d913     	srli	s2, s1, 0x3
   10a46: 992a         	add	s2, s2, a0
   10a48: 00194983     	lbu	s3, 0x1(s2)
   10a4c: 00094903     	lbu	s2, 0x0(s2)
   10a50: 09a2         	slli	s3, s3, 0x8
   10a52: 0129e933     	or	s2, s3, s2
   10a56: 0074f993     	andi	s3, s1, 0x7
   10a5a: 01395933     	srl	s2, s2, s3
   10a5e: 1ff97913     	andi	s2, s2, 0x1ff
   10a62: 0906         	slli	s2, s2, 0x1
   10a64: 9942         	add	s2, s2, a6
   10a66: 00095903     	lhu	s2, 0x0(s2)
   10a6a: 00c95a13     	srli	s4, s2, 0xc
   10a6e: 1ff97993     	andi	s3, s2, 0x1ff
   10a72: 94d2         	add	s1, s1, s4
   10a74: 0119fe63     	bgeu	s3, a7, 0x10a90 <gz_unpack+0xaa>
   10a78: 20d77363     	bgeu	a4, a3, 0x10c7e <.Ltmp12+0x3e>
   10a7c: 00377a13     	andi	s4, a4, 0x3
   10a80: 00f77933     	and	s2, a4, a5
   10a84: 9932         	add	s2, s2, a2
   10a86: fa0a19e3     	bnez	s4, 0x10a38 <gz_unpack+0x52>
   10a8a: 00092023     	sw	zero, 0x0(s2)
   10a8e: b76d         	j	0x10a38 <gz_unpack+0x52>
   10a90: 1f32e763     	bltu	t0, s3, 0x10c7e <.Ltmp12+0x3e>
   10a94: 21198163     	beq	s3, a7, 0x10c96 <.Ltmp12+0x56>
   10a98: eff98a13     	addi	s4, s3, -0x101
   10a9c: 00599563     	bne	s3, t0, 0x10aa6 <gz_unpack+0xc0>
   10aa0: 10200913     	li	s2, 0x102
   10aa4: a8a1         	j	0x10afc <gz_unpack+0x116>
   10aa6: 0089f563     	bgeu	s3, s0, 0x10ab0 <gz_unpack+0xca>
   10aaa: f0298913     	addi	s2, s3, -0xfe
   10aae: a0b9         	j	0x10afc <gz_unpack+0x116>
   10ab0: 0054d913     	srli	s2, s1, 0x5
   10ab4: 090a         	slli	s2, s2, 0x2
   10ab6: 01250b33     	add	s6, a0, s2
   10aba: 000b2a83     	lw	s5, 0x0(s6)
   10abe: 002a5913     	srli	s2, s4, 0x2
   10ac2: 197d         	addi	s2, s2, -0x1
   10ac4: 01f4fb93     	andi	s7, s1, 0x1f
   10ac8: 012b8c33     	add	s8, s7, s2
   10acc: 009adab3     	srl	s5, s5, s1
   10ad0: 01ec6a63     	bltu	s8, t5, 0x10ae4 <gz_unpack+0xfe>
   10ad4: 004b2b03     	lw	s6, 0x4(s6)
   10ad8: 41700bb3     	neg	s7, s7
   10adc: 017b1b33     	sll	s6, s6, s7
   10ae0: 016aeab3     	or	s5, s5, s6
   10ae4: 003a7b13     	andi	s6, s4, 0x3
   10ae8: 012f9bb3     	sll	s7, t6, s2
   10aec: 0b11         	addi	s6, s6, 0x4
   10aee: 1bfd         	addi	s7, s7, -0x1
   10af0: 012b1933     	sll	s2, s6, s2
   10af4: 017afab3     	and	s5, s5, s7
   10af8: 9956         	add	s2, s2, s5
   10afa: 090d         	addi	s2, s2, 0x3
   10afc: ef798993     	addi	s3, s3, -0x109
   10b00: 0149b993     	sltiu	s3, s3, 0x14
   10b04: 002a5a13     	srli	s4, s4, 0x2
   10b08: 1a7d         	addi	s4, s4, -0x1
   10b0a: 413009b3     	neg	s3, s3
   10b0e: 0149f9b3     	and	s3, s3, s4
   10b12: 94ce         	add	s1, s1, s3
   10b14: 0054d993     	srli	s3, s1, 0x5
   10b18: 098a         	slli	s3, s3, 0x2
   10b1a: 01350a33     	add	s4, a0, s3
   10b1e: 000a2983     	lw	s3, 0x0(s4)
   10b22: 01f4fa93     	andi	s5, s1, 0x1f
   10b26: 0099d9b3     	srl	s3, s3, s1
   10b2a: 006aea63     	bltu	s5, t1, 0x10b3e <gz_unpack+0x158>
   10b2e: 004a2a03     	lw	s4, 0x4(s4)
   10b32: 41500ab3     	neg	s5, s5
   10b36: 015a1a33     	sll	s4, s4, s5
   10b3a: 0149e9b3     	or	s3, s3, s4
   10b3e: 01f9f993     	andi	s3, s3, 0x1f
   10b42: 999e         	add	s3, s3, t2
   10b44: 0009c983     	lbu	s3, 0x0(s3)
   10b48: 0039d993     	srli	s3, s3, 0x3
   10b4c: 133e6963     	bltu	t3, s3, 0x10c7e <.Ltmp12+0x3e>
   10b50: 0495         	addi	s1, s1, 0x5
   10b52: 05d9ec63     	bltu	s3, t4, 0x10baa <gz_unpack+0x1c4>
   10b56: 0054da13     	srli	s4, s1, 0x5
   10b5a: 0a0a         	slli	s4, s4, 0x2
   10b5c: 01450b33     	add	s6, a0, s4
   10b60: 000b2a83     	lw	s5, 0x0(s6)
   10b64: 0019da13     	srli	s4, s3, 0x1
   10b68: 1a7d         	addi	s4, s4, -0x1
   10b6a: 01f4fb93     	andi	s7, s1, 0x1f
   10b6e: 014b8c33     	add	s8, s7, s4
   10b72: 009adab3     	srl	s5, s5, s1
   10b76: 01ec6a63     	bltu	s8, t5, 0x10b8a <gz_unpack+0x1a4>
   10b7a: 004b2b03     	lw	s6, 0x4(s6)
   10b7e: 41700bb3     	neg	s7, s7
   10b82: 017b1b33     	sll	s6, s6, s7
   10b86: 016aeab3     	or	s5, s5, s6
   10b8a: 0019f993     	andi	s3, s3, 0x1
   10b8e: 014f9b33     	sll	s6, t6, s4
   10b92: 0989         	addi	s3, s3, 0x2
   10b94: 1b7d         	addi	s6, s6, -0x1
   10b96: 014999b3     	sll	s3, s3, s4
   10b9a: 016afab3     	and	s5, s5, s6
   10b9e: 99d6         	add	s3, s3, s5
   10ba0: 0985         	addi	s3, s3, 0x1
   10ba2: 94d2         	add	s1, s1, s4
   10ba4: 01377663     	bgeu	a4, s3, 0x10bb0 <gz_unpack+0x1ca>
   10ba8: a8d9         	j	0x10c7e <.Ltmp12+0x3e>
   10baa: 0985         	addi	s3, s3, 0x1
   10bac: 0d376963     	bltu	a4, s3, 0x10c7e <.Ltmp12+0x3e>
   10bb0: 40e68a33     	sub	s4, a3, a4
   10bb4: 0d2a6563     	bltu	s4, s2, 0x10c7e <.Ltmp12+0x3e>
   10bb8: e80903e3     	beqz	s2, 0x10a3e <gz_unpack+0x58>
   10bbc: 01276a33     	or	s4, a4, s2
   10bc0: 01ca5a13     	srli	s4, s4, 0x1c
   10bc4: 080a1163     	bnez	s4, 0x10c46 <.Ltmp12+0x6>
   10bc8: fff98a13     	addi	s4, s3, -0x1
   10bcc: 06ea7d63     	bgeu	s4, a4, 0x10c46 <.Ltmp12+0x6>
   10bd0: 06090b63     	beqz	s2, 0x10c46 <.Ltmp12+0x6>
   10bd4: 00e60a33     	add	s4, a2, a4
   10bd8: 974a         	add	a4, a4, s2
   10bda: 40e00ab3     	neg	s5, a4
   10bde: 413a09b3     	sub	s3, s4, s3
   10be2: 003afa93     	andi	s5, s5, 0x3
   10be6: 4b11         	li	s6, 0x4
   10be8: 03696a63     	bltu	s2, s6, 0x10c1c <.Ltmp9>
   10bec: 0009cb03     	lbu	s6, 0x0(s3)
   10bf0: 1971         	addi	s2, s2, -0x4
   10bf2: 016a0023     	sb	s6, 0x0(s4)
   10bf6: 0019cb03     	lbu	s6, 0x1(s3)
   10bfa: 0a11         	addi	s4, s4, 0x4
   10bfc: ff6a0ea3     	sb	s6, -0x3(s4)
   10c00: 0029cb03     	lbu	s6, 0x2(s3)
   10c04: 0991         	addi	s3, s3, 0x4
   10c06: ff6a0f23     	sb	s6, -0x2(s4)
   10c0a: fff9cb03     	lbu	s6, -0x1(s3)
   10c0e: ff6a0fa3     	sb	s6, -0x1(s4)
   10c12: 4b11         	li	s6, 0x4
   10c14: fd697ce3     	bgeu	s2, s6, 0x10bec <gz_unpack+0x206>
   10c18: 00090b63     	beqz	s2, 0x10c2e <.Ltmp11>

00010c1c <.Ltmp9>:
   10c1c: 0009cb03     	lbu	s6, 0x0(s3)
   10c20: 0985         	addi	s3, s3, 0x1
   10c22: 016a0023     	sb	s6, 0x0(s4)
   10c26: 0a05         	addi	s4, s4, 0x1
   10c28: 197d         	addi	s2, s2, -0x1
   10c2a: fe0919e3     	bnez	s2, 0x10c1c <.Ltmp9>

00010c2e <.Ltmp11>:
   10c2e: 000a8963     	beqz	s5, 0x10c40 <.Ltmp12>
   10c32: 015a0933     	add	s2, s4, s5
   10c36: 000a0023     	sb	zero, 0x0(s4)
   10c3a: 0a05         	addi	s4, s4, 0x1
   10c3c: ff2a1de3     	bne	s4, s2, 0x10c36 <.Ltmp11+0x8>

00010c40 <.Ltmp12>:
   10c40: e0b4e1e3     	bltu	s1, a1, 0x10a42 <gz_unpack+0x5c>
   10c44: a82d         	j	0x10c7e <.Ltmp12+0x3e>
   10c46: 413009b3     	neg	s3, s3
   10c4a: 197d         	addi	s2, s2, -0x1
   10c4c: a801         	j	0x10c5c <.Ltmp12+0x1c>
   10c4e: 01590023     	sb	s5, 0x0(s2)
   10c52: 0705         	addi	a4, a4, 0x1
   10c54: fffa0913     	addi	s2, s4, -0x1
   10c58: de0a03e3     	beqz	s4, 0x10a3e <gz_unpack+0x58>
   10c5c: 00e98a33     	add	s4, s3, a4
   10c60: 9a32         	add	s4, s4, a2
   10c62: 000a4a83     	lbu	s5, 0x0(s4)
   10c66: 00377b13     	andi	s6, a4, 0x3
   10c6a: 00f77bb3     	and	s7, a4, a5
   10c6e: 8a4a         	mv	s4, s2
   10c70: 01760933     	add	s2, a2, s7
   10c74: fc0b1de3     	bnez	s6, 0x10c4e <.Ltmp12+0xe>
   10c78: 00092023     	sw	zero, 0x0(s2)
   10c7c: bfc9         	j	0x10c4e <.Ltmp12+0xe>
   10c7e: 4501         	li	a0, 0x0
   10c80: 5432         	lw	s0, 0x2c(sp)
   10c82: 54a2         	lw	s1, 0x28(sp)
   10c84: 5912         	lw	s2, 0x24(sp)
   10c86: 5982         	lw	s3, 0x20(sp)
   10c88: 4a72         	lw	s4, 0x1c(sp)
   10c8a: 4ae2         	lw	s5, 0x18(sp)
   10c8c: 4b52         	lw	s6, 0x14(sp)
   10c8e: 4bc2         	lw	s7, 0x10(sp)
   10c90: 4c32         	lw	s8, 0xc(sp)
   10c92: 6145         	addi	sp, sp, 0x30
   10c94: 8082         	ret
   10c96: 049d         	addi	s1, s1, 0x7
   10c98: 8da5         	xor	a1, a1, s1
   10c9a: 8eb9         	xor	a3, a3, a4
   10c9c: 818d         	srli	a1, a1, 0x3
   10c9e: 8dd5         	or	a1, a1, a3
   10ca0: 0015b513     	seqz	a0, a1
   10ca4: bff1         	j	0x10c80 <.Ltmp12+0x40>

00010ca6 <gz_decode>:
   10ca6: 1101         	addi	sp, sp, -0x20
   10ca8: ce06         	sw	ra, 0x1c(sp)
   10caa: cc22         	sw	s0, 0x18(sp)
   10cac: ca26         	sw	s1, 0x14(sp)
   10cae: c84a         	sw	s2, 0x10(sp)
   10cb0: c64e         	sw	s3, 0xc(sp)
   10cb2: c452         	sw	s4, 0x8(sp)
   10cb4: c256         	sw	s5, 0x4(sp)
   10cb6: 6709         	lui	a4, 0x2
   10cb8: fec58793     	addi	a5, a1, -0x14
   10cbc: 1731         	addi	a4, a4, -0x14
   10cbe: 04f76563     	bltu	a4, a5, 0x10d08 <gz_decode+0x62>
   10cc2: 8aae         	mv	s5, a1
   10cc4: 84b2         	mv	s1, a2
   10cc6: 8436         	mv	s0, a3
   10cc8: 00052a03     	lw	s4, 0x0(a0)
   10ccc: 05000593     	li	a1, 0x50
   10cd0: 460d         	li	a2, 0x3
   10cd2: 892a         	mv	s2, a0
   10cd4: 498d         	li	s3, 0x3
   10cd6: 3985         	jal	0x10946 <gz_get>
   10cd8: 000895b7     	lui	a1, 0x89
   10cdc: b1f58593     	addi	a1, a1, -0x4e1
   10ce0: 02ba1463     	bne	s4, a1, 0x10d08 <gz_decode+0x62>
   10ce4: 03351263     	bne	a0, s3, 0x10d08 <gz_decode+0x62>
   10ce8: 0a8e         	slli	s5, s5, 0x3
   10cea: fe0a8593     	addi	a1, s5, -0x20
   10cee: 4641         	li	a2, 0x10
   10cf0: 854a         	mv	a0, s2
   10cf2: 3991         	jal	0x10946 <gz_get>
   10cf4: 89aa         	mv	s3, a0
   10cf6: ff0a8593     	addi	a1, s5, -0x10
   10cfa: 4641         	li	a2, 0x10
   10cfc: 854a         	mv	a0, s2
   10cfe: 31a1         	jal	0x10946 <gz_get>
   10d00: 6585         	lui	a1, 0x1
   10d02: 0135e363     	bltu	a1, s3, 0x10d08 <gz_decode+0x62>
   10d06: c919         	beqz	a0, 0x10d1c <gz_decode+0x76>
   10d08: 4501         	li	a0, 0x0
   10d0a: 40f2         	lw	ra, 0x1c(sp)
   10d0c: 4462         	lw	s0, 0x18(sp)
   10d0e: 44d2         	lw	s1, 0x14(sp)
   10d10: 4942         	lw	s2, 0x10(sp)
   10d12: 49b2         	lw	s3, 0xc(sp)
   10d14: 4a22         	lw	s4, 0x8(sp)
   10d16: 4a92         	lw	s5, 0x4(sp)
   10d18: 6105         	addi	sp, sp, 0x20
   10d1a: 8082         	ret
   10d1c: fc0a8a13     	addi	s4, s5, -0x40
   10d20: 854a         	mv	a0, s2
   10d22: 85d2         	mv	a1, s4
   10d24: 8626         	mv	a2, s1
   10d26: 86ce         	mv	a3, s3
   10d28: 397d         	jal	0x109e6 <gz_unpack>
   10d2a: d165         	beqz	a0, 0x10d0a <gz_decode+0x64>
   10d2c: 4641         	li	a2, 0x10
   10d2e: 854a         	mv	a0, s2
   10d30: 85d2         	mv	a1, s4
   10d32: 3911         	jal	0x10946 <gz_get>
   10d34: 8aaa         	mv	s5, a0
   10d36: 010a0593     	addi	a1, s4, 0x10
   10d3a: 4641         	li	a2, 0x10
   10d3c: 854a         	mv	a0, s2
   10d3e: 3121         	jal	0x10946 <gz_get>
   10d40: 0542         	slli	a0, a0, 0x10
   10d42: 00aae933     	or	s2, s5, a0
   10d46: 8526         	mv	a0, s1
   10d48: 85ce         	mv	a1, s3
   10d4a: 8622         	mv	a2, s0
   10d4c: abcff0ef     	jal	0x10008 <gz_crc>
   10d50: 01254533     	xor	a0, a0, s2
   10d54: 00153513     	seqz	a0, a0
   10d58: bf4d         	j	0x10d0a <gz_decode+0x64>
