build/suite/rv32imc/rv32imc-ftftlc.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <decimal>:
   10000: c1b9         	beqz	a1, 0x10046 <decimal+0x46>
   10002: 4781         	li	a5, 0x0
   10004: 4701         	li	a4, 0x0
   10006: 02c00813     	li	a6, 0x2c
   1000a: 48a9         	li	a7, 0xa
   1000c: 4281         	li	t0, 0x0
   1000e: 00e506b3     	add	a3, a0, a4
   10012: 0006c683     	lbu	a3, 0x0(a3)
   10016: 01068b63     	beq	a3, a6, 0x1002c <decimal+0x2c>
   1001a: 031282b3     	mul	t0, t0, a7
   1001e: 9696         	add	a3, a3, t0
   10020: 0705         	addi	a4, a4, 0x1
   10022: fd068293     	addi	t0, a3, -0x30
   10026: feb764e3     	bltu	a4, a1, 0x1000e <decimal+0xe>
   1002a: a821         	j	0x10042 <decimal+0x42>
   1002c: 00178693     	addi	a3, a5, 0x1
   10030: 078a         	slli	a5, a5, 0x2
   10032: 97b2         	add	a5, a5, a2
   10034: 0705         	addi	a4, a4, 0x1
   10036: 0057a023     	sw	t0, 0x0(a5)
   1003a: 87b6         	mv	a5, a3
   1003c: fcb768e3     	bltu	a4, a1, 0x1000c <decimal+0xc>
   10040: a021         	j	0x10048 <decimal+0x48>
   10042: 853e         	mv	a0, a5
   10044: 8082         	ret
   10046: 4681         	li	a3, 0x0
   10048: 8536         	mv	a0, a3
   1004a: 8082         	ret

0001004c <histogram>:
   1004c: 40060693     	addi	a3, a2, 0x400
   10050: 8732         	mv	a4, a2
   10052: 4781         	li	a5, 0x0
   10054: 1701         	addi	a4, a4, -0x20
   10056: a809         	j	0x10068 <.Ltmp0>
   10058: c31c         	sw	a5, 0x0(a4)
   1005a: c35c         	sw	a5, 0x4(a4)
   1005c: c71c         	sw	a5, 0x8(a4)
   1005e: c75c         	sw	a5, 0xc(a4)
   10060: cb1c         	sw	a5, 0x10(a4)
   10062: cb5c         	sw	a5, 0x14(a4)
   10064: cf1c         	sw	a5, 0x18(a4)
   10066: cf5c         	sw	a5, 0x1c(a4)

00010068 <.Ltmp0>:
   10068: d31c         	sw	a5, 0x20(a4)
   1006a: d35c         	sw	a5, 0x24(a4)
   1006c: d71c         	sw	a5, 0x28(a4)
   1006e: d75c         	sw	a5, 0x2c(a4)
   10070: db1c         	sw	a5, 0x30(a4)
   10072: db5c         	sw	a5, 0x34(a4)
   10074: df1c         	sw	a5, 0x38(a4)
   10076: df5c         	sw	a5, 0x3c(a4)
   10078: c33c         	sw	a5, 0x40(a4)
   1007a: c37c         	sw	a5, 0x44(a4)
   1007c: c73c         	sw	a5, 0x48(a4)
   1007e: c77c         	sw	a5, 0x4c(a4)
   10080: cb3c         	sw	a5, 0x50(a4)
   10082: cb7c         	sw	a5, 0x54(a4)
   10084: cf3c         	sw	a5, 0x58(a4)
   10086: cf7c         	sw	a5, 0x5c(a4)
   10088: 06070713     	addi	a4, a4, 0x60
   1008c: fcd716e3     	bne	a4, a3, 0x10058 <histogram+0xc>
   10090: cdb9         	beqz	a1, 0x100ee <.Ltmp3+0x4c>
   10092: e191         	bnez	a1, 0x10096 <.Ltmp2>
   10094: 4585         	li	a1, 0x1

00010096 <.Ltmp2>:
   10096: 15fd         	addi	a1, a1, -0x1
   10098: 01e5d393     	srli	t2, a1, 0x1e
   1009c: 058a         	slli	a1, a1, 0x2
   1009e: 95aa         	add	a1, a1, a0
   100a0: 0591         	addi	a1, a1, 0x4

000100a2 <.Ltmp3>:
   100a2: 00054683     	lbu	a3, 0x0(a0)
   100a6: 00154703     	lbu	a4, 0x1(a0)
   100aa: 00254303     	lbu	t1, 0x2(a0)
   100ae: 00354283     	lbu	t0, 0x3(a0)
   100b2: 068a         	slli	a3, a3, 0x2
   100b4: 96b2         	add	a3, a3, a2
   100b6: 429c         	lw	a5, 0x0(a3)
   100b8: 070a         	slli	a4, a4, 0x2
   100ba: 0785         	addi	a5, a5, 0x1
   100bc: c29c         	sw	a5, 0x0(a3)
   100be: 9732         	add	a4, a4, a2
   100c0: 431c         	lw	a5, 0x0(a4)
   100c2: 030a         	slli	t1, t1, 0x2
   100c4: 0785         	addi	a5, a5, 0x1
   100c6: c31c         	sw	a5, 0x0(a4)
   100c8: 9332         	add	t1, t1, a2
   100ca: 00032783     	lw	a5, 0x0(t1)
   100ce: 028a         	slli	t0, t0, 0x2
   100d0: 0785         	addi	a5, a5, 0x1
   100d2: 00f32023     	sw	a5, 0x0(t1)
   100d6: 92b2         	add	t0, t0, a2
   100d8: 0002a783     	lw	a5, 0x0(t0)
   100dc: 0511         	addi	a0, a0, 0x4
   100de: 0785         	addi	a5, a5, 0x1
   100e0: 00f2a023     	sw	a5, 0x0(t0)
   100e4: fab51fe3     	bne	a0, a1, 0x100a2 <.Ltmp3>
   100e8: 13fd         	addi	t2, t2, -0x1
   100ea: fa03dce3     	bgez	t2, 0x100a2 <.Ltmp3>
   100ee: 10000513     	li	a0, 0x100
   100f2: 8082         	ret

000100f4 <fir>:
   100f4: 12058a63     	beqz	a1, 0x10228 <.Ltmp7+0x6>
   100f8: 1141         	addi	sp, sp, -0x10
   100fa: c622         	sw	s0, 0xc(sp)
   100fc: c426         	sw	s1, 0x8(sp)
   100fe: 8f36         	mv	t5, a3
   10100: 842e         	mv	s0, a1
   10102: 040f0e93     	addi	t4, t5, 0x40
   10106: ffc40293     	addi	t0, s0, -0x4
   1010a: 01c2d293     	srli	t0, t0, 0x1c
   1010e: 0e029463     	bnez	t0, 0x101f6 <.Ltmp4>
   10112: 00241293     	slli	t0, s0, 0x2
   10116: 00560333     	add	t1, a2, t0
   1011a: 137d         	addi	t1, t1, -0x1
   1011c: 41e303b3     	sub	t2, t1, t5
   10120: 03f28e13     	addi	t3, t0, 0x3f
   10124: 0dc3e963     	bltu	t2, t3, 0x101f6 <.Ltmp4>
   10128: 40a303b3     	sub	t2, t1, a0
   1012c: 9e16         	add	t3, t3, t0
   1012e: 1e71         	addi	t3, t3, -0x4
   10130: 0dc3e363     	bltu	t2, t3, 0x101f6 <.Ltmp4>
   10134: 1471         	addi	s0, s0, -0x4

00010136 <.Ltmp5>:
   10136: 00052283     	lw	t0, 0x0(a0)
   1013a: 00452303     	lw	t1, 0x4(a0)
   1013e: 00852383     	lw	t2, 0x8(a0)
   10142: 84fa         	mv	s1, t5
   10144: 08000713     	li	a4, 0x80
   10148: 87ba         	mv	a5, a4
   1014a: 883a         	mv	a6, a4
   1014c: 88ba         	mv	a7, a4
   1014e: 4094         	lw	a3, 0x0(s1)
   10150: 00c52e03     	lw	t3, 0xc(a0)
   10154: 02d28fb3     	mul	t6, t0, a3
   10158: 977e         	add	a4, a4, t6
   1015a: 02d30fb3     	mul	t6, t1, a3
   1015e: 97fe         	add	a5, a5, t6
   10160: 02d38fb3     	mul	t6, t2, a3
   10164: 987e         	add	a6, a6, t6
   10166: 02de0fb3     	mul	t6, t3, a3
   1016a: 98fe         	add	a7, a7, t6
   1016c: 40d4         	lw	a3, 0x4(s1)
   1016e: 01052283     	lw	t0, 0x10(a0)
   10172: 02d30fb3     	mul	t6, t1, a3
   10176: 977e         	add	a4, a4, t6
   10178: 02d38fb3     	mul	t6, t2, a3
   1017c: 97fe         	add	a5, a5, t6
   1017e: 02de0fb3     	mul	t6, t3, a3
   10182: 987e         	add	a6, a6, t6
   10184: 02d28fb3     	mul	t6, t0, a3
   10188: 98fe         	add	a7, a7, t6
   1018a: 4494         	lw	a3, 0x8(s1)
   1018c: 01452303     	lw	t1, 0x14(a0)
   10190: 02d38fb3     	mul	t6, t2, a3
   10194: 977e         	add	a4, a4, t6
   10196: 02de0fb3     	mul	t6, t3, a3
   1019a: 97fe         	add	a5, a5, t6
   1019c: 02d28fb3     	mul	t6, t0, a3
   101a0: 987e         	add	a6, a6, t6
   101a2: 02d30fb3     	mul	t6, t1, a3
   101a6: 98fe         	add	a7, a7, t6
   101a8: 44d4         	lw	a3, 0xc(s1)
   101aa: 01852383     	lw	t2, 0x18(a0)
   101ae: 02de0fb3     	mul	t6, t3, a3
   101b2: 977e         	add	a4, a4, t6
   101b4: 02d28fb3     	mul	t6, t0, a3
   101b8: 97fe         	add	a5, a5, t6
   101ba: 02d30fb3     	mul	t6, t1, a3
   101be: 987e         	add	a6, a6, t6
   101c0: 02d38fb3     	mul	t6, t2, a3
   101c4: 98fe         	add	a7, a7, t6
   101c6: 04c1         	addi	s1, s1, 0x10
   101c8: 0541         	addi	a0, a0, 0x10
   101ca: f9d492e3     	bne	s1, t4, 0x1014e <.Ltmp5+0x18>
   101ce: 8321         	srli	a4, a4, 0x8
   101d0: c218         	sw	a4, 0x0(a2)
   101d2: 83a1         	srli	a5, a5, 0x8
   101d4: c25c         	sw	a5, 0x4(a2)
   101d6: 00885813     	srli	a6, a6, 0x8
   101da: 01062423     	sw	a6, 0x8(a2)
   101de: 0088d893     	srli	a7, a7, 0x8
   101e2: 01162623     	sw	a7, 0xc(a2)
   101e6: fd050513     	addi	a0, a0, -0x30
   101ea: 0641         	addi	a2, a2, 0x10
   101ec: 1471         	addi	s0, s0, -0x4
   101ee: f40454e3     	bgez	s0, 0x10136 <.Ltmp5>
   101f2: 0411         	addi	s0, s0, 0x4
   101f4: c41d         	beqz	s0, 0x10222 <.Ltmp7>

000101f6 <.Ltmp4>:
   101f6: e011         	bnez	s0, 0x101fa <.Ltmp8>
   101f8: 4405         	li	s0, 0x1

000101fa <.Ltmp8>:
   101fa: 84fa         	mv	s1, t5
   101fc: 08000713     	li	a4, 0x80
   10200: 00052283     	lw	t0, 0x0(a0)
   10204: 4094         	lw	a3, 0x0(s1)
   10206: 0511         	addi	a0, a0, 0x4
   10208: 02d28fb3     	mul	t6, t0, a3
   1020c: 0491         	addi	s1, s1, 0x4
   1020e: 977e         	add	a4, a4, t6
   10210: ffd498e3     	bne	s1, t4, 0x10200 <.Ltmp8+0x6>
   10214: 8321         	srli	a4, a4, 0x8
   10216: c218         	sw	a4, 0x0(a2)
   10218: fc450513     	addi	a0, a0, -0x3c
   1021c: 0611         	addi	a2, a2, 0x4
   1021e: 147d         	addi	s0, s0, -0x1
   10220: fc69         	bnez	s0, 0x101fa <.Ltmp8>

00010222 <.Ltmp7>:
   10222: 4432         	lw	s0, 0xc(sp)
   10224: 44a2         	lw	s1, 0x8(sp)
   10226: 0141         	addi	sp, sp, 0x10
   10228: 852e         	mv	a0, a1
   1022a: 8082         	ret

0001022c <heapsort>:
   1022c: c9fd         	beqz	a1, 0x10322 <heapsort+0xf6>
   1022e: 4689         	li	a3, 0x2
   10230: 02d5ee63     	bltu	a1, a3, 0x1026c <heapsort+0x40>
   10234: 4681         	li	a3, 0x0
   10236: fff58713     	addi	a4, a1, -0x1
   1023a: 800007b7     	lui	a5, 0x80000
   1023e: 00269813     	slli	a6, a3, 0x2
   10242: 0689         	addi	a3, a3, 0x2
   10244: 010508b3     	add	a7, a0, a6
   10248: 0008a283     	lw	t0, 0x0(a7)
   1024c: 00f2c2b3     	xor	t0, t0, a5
   10250: 9832         	add	a6, a6, a2
   10252: 00582023     	sw	t0, 0x0(a6)
   10256: 0048a883     	lw	a7, 0x4(a7)
   1025a: 00f8c8b3     	xor	a7, a7, a5
   1025e: 01182223     	sw	a7, 0x4(a6)
   10262: fce6eee3     	bltu	a3, a4, 0x1023e <heapsort+0x12>
   10266: 00b6e463     	bltu	a3, a1, 0x1026e <heapsort+0x42>
   1026a: a015         	j	0x1028e <heapsort+0x62>
   1026c: 4681         	li	a3, 0x0
   1026e: 80000737     	lui	a4, 0x80000
   10272: 00269793     	slli	a5, a3, 0x2
   10276: 0685         	addi	a3, a3, 0x1
   10278: 00f50833     	add	a6, a0, a5
   1027c: 00082803     	lw	a6, 0x0(a6)
   10280: 00e84833     	xor	a6, a6, a4
   10284: 97b2         	add	a5, a5, a2
   10286: 0107a023     	sw	a6, 0x0(a5)
   1028a: feb6e4e3     	bltu	a3, a1, 0x10272 <heapsort+0x46>
   1028e: 4509         	li	a0, 0x2
   10290: 08a5e963     	bltu	a1, a0, 0x10322 <heapsort+0xf6>
   10294: 0015d513     	srli	a0, a1, 0x1
   10298: 4685         	li	a3, 0x1
   1029a: 872e         	mv	a4, a1
   1029c: a801         	j	0x102ac <heapsort+0x80>
   1029e: 88c2         	mv	a7, a6
   102a0: 088a         	slli	a7, a7, 0x2
   102a2: 98b2         	add	a7, a7, a2
   102a4: 00f8a023     	sw	a5, 0x0(a7)
   102a8: 06e6fd63     	bgeu	a3, a4, 0x10322 <heapsort+0xf6>
   102ac: cd09         	beqz	a0, 0x102c6 <heapsort+0x9a>
   102ae: 157d         	addi	a0, a0, -0x1
   102b0: 00251793     	slli	a5, a0, 0x2
   102b4: 97b2         	add	a5, a5, a2
   102b6: 439c         	lw	a5, 0x0(a5)
   102b8: 882a         	mv	a6, a0
   102ba: 00151893     	slli	a7, a0, 0x1
   102be: 0885         	addi	a7, a7, 0x1
   102c0: 02e8e263     	bltu	a7, a4, 0x102e4 <heapsort+0xb8>
   102c4: bfe9         	j	0x1029e <heapsort+0x72>
   102c6: 4801         	li	a6, 0x0
   102c8: 177d         	addi	a4, a4, -0x1
   102ca: 00271793     	slli	a5, a4, 0x2
   102ce: 00f608b3     	add	a7, a2, a5
   102d2: 00062283     	lw	t0, 0x0(a2)
   102d6: 0008a783     	lw	a5, 0x0(a7)
   102da: 0058a023     	sw	t0, 0x0(a7)
   102de: 4885         	li	a7, 0x1
   102e0: fae8ffe3     	bgeu	a7, a4, 0x1029e <heapsort+0x72>
   102e4: 00381293     	slli	t0, a6, 0x3
   102e8: 92b2         	add	t0, t0, a2
   102ea: 0042a303     	lw	t1, 0x4(t0)
   102ee: 00181393     	slli	t2, a6, 0x1
   102f2: 00238893     	addi	a7, t2, 0x2
   102f6: 00e8f663     	bgeu	a7, a4, 0x10302 <heapsort+0xd6>
   102fa: 0082a283     	lw	t0, 0x8(t0)
   102fe: 00536563     	bltu	t1, t0, 0x10308 <heapsort+0xdc>
   10302: 00138893     	addi	a7, t2, 0x1
   10306: 829a         	mv	t0, t1
   10308: f857fbe3     	bgeu	a5, t0, 0x1029e <heapsort+0x72>
   1030c: 080a         	slli	a6, a6, 0x2
   1030e: 00189313     	slli	t1, a7, 0x1
   10312: 9832         	add	a6, a6, a2
   10314: 0305         	addi	t1, t1, 0x1
   10316: 00582023     	sw	t0, 0x0(a6)
   1031a: 8846         	mv	a6, a7
   1031c: fce364e3     	bltu	t1, a4, 0x102e4 <heapsort+0xb8>
   10320: b741         	j	0x102a0 <heapsort+0x74>
   10322: 852e         	mv	a0, a1
   10324: 8082         	ret
