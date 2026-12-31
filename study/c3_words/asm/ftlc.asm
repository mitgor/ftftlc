build/suite/rv32imc/rv32imc-ftlc.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <decimal>:
   10000: c9b9         	beqz	a1, 0x10056 <decimal+0x56>
   10002: 4781         	li	a5, 0x0
   10004: 4701         	li	a4, 0x0
   10006: 02c00813     	li	a6, 0x2c
   1000a: 4881         	li	a7, 0x0
   1000c: ffc77693     	andi	a3, a4, -0x4
   10010: 96aa         	add	a3, a3, a0
   10012: 4294         	lw	a3, 0x0(a3)
   10014: 00377293     	andi	t0, a4, 0x3
   10018: 028e         	slli	t0, t0, 0x3
   1001a: 0056d6b3     	srl	a3, a3, t0
   1001e: 0ff6f693     	zext.b	a3, a3
   10022: 01068d63     	beq	a3, a6, 0x1003c <decimal+0x3c>
   10026: 00189293     	slli	t0, a7, 0x1
   1002a: 088e         	slli	a7, a7, 0x3
   1002c: 9896         	add	a7, a7, t0
   1002e: 96c6         	add	a3, a3, a7
   10030: 0705         	addi	a4, a4, 0x1
   10032: fd068893     	addi	a7, a3, -0x30
   10036: fcb76be3     	bltu	a4, a1, 0x1000c <decimal+0xc>
   1003a: a821         	j	0x10052 <decimal+0x52>
   1003c: 00178693     	addi	a3, a5, 0x1
   10040: 078a         	slli	a5, a5, 0x2
   10042: 97b2         	add	a5, a5, a2
   10044: 0705         	addi	a4, a4, 0x1
   10046: 0117a023     	sw	a7, 0x0(a5)
   1004a: 87b6         	mv	a5, a3
   1004c: fab76fe3     	bltu	a4, a1, 0x1000a <decimal+0xa>
   10050: a021         	j	0x10058 <decimal+0x58>
   10052: 853e         	mv	a0, a5
   10054: 8082         	ret
   10056: 4681         	li	a3, 0x0
   10058: 8536         	mv	a0, a3
   1005a: 8082         	ret

0001005c <histogram>:
   1005c: 4701         	li	a4, 0x0
   1005e: 4681         	li	a3, 0x0
   10060: a021         	j	0x10068 <histogram+0xc>
   10062: 01f6d793     	srli	a5, a3, 0x1f
   10066: c78d         	beqz	a5, 0x10090 <histogram+0x34>
   10068: 87ba         	mv	a5, a4
   1006a: 0711         	addi	a4, a4, 0x4
   1006c: 00279813     	slli	a6, a5, 0x2
   10070: 00f737b3     	sltu	a5, a4, a5
   10074: 96be         	add	a3, a3, a5
   10076: 9832         	add	a6, a6, a2
   10078: 00082023     	sw	zero, 0x0(a6)
   1007c: 00082223     	sw	zero, 0x4(a6)
   10080: 00082423     	sw	zero, 0x8(a6)
   10084: 00082623     	sw	zero, 0xc(a6)
   10088: fee9         	bnez	a3, 0x10062 <histogram+0x6>
   1008a: 0fd73793     	sltiu	a5, a4, 0xfd
   1008e: ffe9         	bnez	a5, 0x10068 <histogram+0xc>
   10090: c689         	beqz	a3, 0x1009a <histogram+0x3e>
   10092: 00d027b3     	sgtz	a5, a3
   10096: cb99         	beqz	a5, 0x100ac <histogram+0x50>
   10098: a03d         	j	0x100c6 <histogram+0x6a>
   1009a: 10073793     	sltiu	a5, a4, 0x100
   1009e: 0017c793     	xori	a5, a5, 0x1
   100a2: c789         	beqz	a5, 0x100ac <histogram+0x50>
   100a4: a00d         	j	0x100c6 <histogram+0x6a>
   100a6: 01f6d793     	srli	a5, a3, 0x1f
   100aa: cf91         	beqz	a5, 0x100c6 <histogram+0x6a>
   100ac: 00271793     	slli	a5, a4, 0x2
   100b0: 0705         	addi	a4, a4, 0x1
   100b2: 00173813     	seqz	a6, a4
   100b6: 96c2         	add	a3, a3, a6
   100b8: 97b2         	add	a5, a5, a2
   100ba: 0007a023     	sw	zero, 0x0(a5)
   100be: f6e5         	bnez	a3, 0x100a6 <histogram+0x4a>
   100c0: 10073793     	sltiu	a5, a4, 0x100
   100c4: f7e5         	bnez	a5, 0x100ac <histogram+0x50>
   100c6: cda1         	beqz	a1, 0x1011e <histogram+0xc2>
   100c8: 4681         	li	a3, 0x0
   100ca: 00269713     	slli	a4, a3, 0x2
   100ce: 0685         	addi	a3, a3, 0x1
   100d0: 972a         	add	a4, a4, a0
   100d2: 4318         	lw	a4, 0x0(a4)
   100d4: 0ff77793     	zext.b	a5, a4
   100d8: 078a         	slli	a5, a5, 0x2
   100da: 97b2         	add	a5, a5, a2
   100dc: 0007a803     	lw	a6, 0x0(a5)
   100e0: 00675893     	srli	a7, a4, 0x6
   100e4: 0805         	addi	a6, a6, 0x1
   100e6: 3fc8f893     	andi	a7, a7, 0x3fc
   100ea: 0107a023     	sw	a6, 0x0(a5)
   100ee: 98b2         	add	a7, a7, a2
   100f0: 0008a783     	lw	a5, 0x0(a7)
   100f4: 00e75813     	srli	a6, a4, 0xe
   100f8: 0785         	addi	a5, a5, 0x1
   100fa: 3fc87813     	andi	a6, a6, 0x3fc
   100fe: 00f8a023     	sw	a5, 0x0(a7)
   10102: 9832         	add	a6, a6, a2
   10104: 00082783     	lw	a5, 0x0(a6)
   10108: 8361         	srli	a4, a4, 0x18
   1010a: 0785         	addi	a5, a5, 0x1
   1010c: 070a         	slli	a4, a4, 0x2
   1010e: 00f82023     	sw	a5, 0x0(a6)
   10112: 9732         	add	a4, a4, a2
   10114: 431c         	lw	a5, 0x0(a4)
   10116: 0785         	addi	a5, a5, 0x1
   10118: c31c         	sw	a5, 0x0(a4)
   1011a: fab6e8e3     	bltu	a3, a1, 0x100ca <histogram+0x6e>
   1011e: 10000513     	li	a0, 0x100
   10122: 8082         	ret

00010124 <fir>:
   10124: 12058f63     	beqz	a1, 0x10262 <fir+0x13e>
   10128: 7179         	addi	sp, sp, -0x30
   1012a: d622         	sw	s0, 0x2c(sp)
   1012c: d426         	sw	s1, 0x28(sp)
   1012e: d24a         	sw	s2, 0x24(sp)
   10130: d04e         	sw	s3, 0x20(sp)
   10132: ce52         	sw	s4, 0x1c(sp)
   10134: cc56         	sw	s5, 0x18(sp)
   10136: ca5a         	sw	s6, 0x14(sp)
   10138: c85e         	sw	s7, 0x10(sp)
   1013a: c662         	sw	s8, 0xc(sp)
   1013c: c466         	sw	s9, 0x8(sp)
   1013e: c26a         	sw	s10, 0x4(sp)
   10140: c06e         	sw	s11, 0x0(sp)
   10142: 473d         	li	a4, 0xf
   10144: 00271793     	slli	a5, a4, 0x2
   10148: ff270813     	addi	a6, a4, -0xe
   1014c: 00f508b3     	add	a7, a0, a5
   10150: 00281293     	slli	t0, a6, 0x2
   10154: fc48a303     	lw	t1, -0x3c(a7)
   10158: fcc8a383     	lw	t2, -0x34(a7)
   1015c: 0006ae03     	lw	t3, 0x0(a3)
   10160: 0086ae83     	lw	t4, 0x8(a3)
   10164: 92aa         	add	t0, t0, a0
   10166: 0046af03     	lw	t5, 0x4(a3)
   1016a: 00c6af83     	lw	t6, 0xc(a3)
   1016e: fd08a403     	lw	s0, -0x30(a7)
   10172: fd48a483     	lw	s1, -0x2c(a7)
   10176: 03c30333     	mul	t1, t1, t3
   1017a: 03d383b3     	mul	t2, t2, t4
   1017e: 0002a283     	lw	t0, 0x0(t0)
   10182: 0106ae03     	lw	t3, 0x10(a3)
   10186: 0146ae83     	lw	t4, 0x14(a3)
   1018a: 0186a903     	lw	s2, 0x18(a3)
   1018e: 01c6a983     	lw	s3, 0x1c(a3)
   10192: fd88aa03     	lw	s4, -0x28(a7)
   10196: fdc8aa83     	lw	s5, -0x24(a7)
   1019a: fe08ab03     	lw	s6, -0x20(a7)
   1019e: 03f40fb3     	mul	t6, s0, t6
   101a2: 03e282b3     	mul	t0, t0, t5
   101a6: 931e         	add	t1, t1, t2
   101a8: 03c483b3     	mul	t2, s1, t3
   101ac: fe48ae03     	lw	t3, -0x1c(a7)
   101b0: 03da0eb3     	mul	t4, s4, t4
   101b4: 0206af03     	lw	t5, 0x20(a3)
   101b8: 032a8433     	mul	s0, s5, s2
   101bc: 033b04b3     	mul	s1, s6, s3
   101c0: fec8a903     	lw	s2, -0x14(a7)
   101c4: 0286a983     	lw	s3, 0x28(a3)
   101c8: 0246aa03     	lw	s4, 0x24(a3)
   101cc: 02c6aa83     	lw	s5, 0x2c(a3)
   101d0: 03ee0e33     	mul	t3, t3, t5
   101d4: fe88af03     	lw	t5, -0x18(a7)
   101d8: ff08ab03     	lw	s6, -0x10(a7)
   101dc: ff48ab83     	lw	s7, -0xc(a7)
   101e0: 03390933     	mul	s2, s2, s3
   101e4: 0306a983     	lw	s3, 0x30(a3)
   101e8: 0346ac03     	lw	s8, 0x34(a3)
   101ec: ff88ac83     	lw	s9, -0x8(a7)
   101f0: ffc8ad03     	lw	s10, -0x4(a7)
   101f4: 0386ad83     	lw	s11, 0x38(a3)
   101f8: 035b0ab3     	mul	s5, s6, s5
   101fc: 03c6ab03     	lw	s6, 0x3c(a3)
   10200: 033b89b3     	mul	s3, s7, s3
   10204: 0008a883     	lw	a7, 0x0(a7)
   10208: 034f0f33     	mul	t5, t5, s4
   1020c: 038c8a33     	mul	s4, s9, s8
   10210: 93fe         	add	t2, t2, t6
   10212: 03bd0fb3     	mul	t6, s10, s11
   10216: 929a         	add	t0, t0, t1
   10218: 93f6         	add	t2, t2, t4
   1021a: 929e         	add	t0, t0, t2
   1021c: 036888b3     	mul	a7, a7, s6
   10220: 9426         	add	s0, s0, s1
   10222: 9956         	add	s2, s2, s5
   10224: 9e22         	add	t3, t3, s0
   10226: 994e         	add	s2, s2, s3
   10228: 9e7a         	add	t3, t3, t5
   1022a: 9952         	add	s2, s2, s4
   1022c: 92f2         	add	t0, t0, t3
   1022e: 9fca         	add	t6, t6, s2
   10230: 92fe         	add	t0, t0, t6
   10232: 9896         	add	a7, a7, t0
   10234: 08088893     	addi	a7, a7, 0x80
   10238: 0088d893     	srli	a7, a7, 0x8
   1023c: 97b2         	add	a5, a5, a2
   1023e: fd17a223     	sw	a7, -0x3c(a5)
   10242: 0705         	addi	a4, a4, 0x1
   10244: f0b860e3     	bltu	a6, a1, 0x10144 <fir+0x20>
   10248: 5432         	lw	s0, 0x2c(sp)
   1024a: 54a2         	lw	s1, 0x28(sp)
   1024c: 5912         	lw	s2, 0x24(sp)
   1024e: 5982         	lw	s3, 0x20(sp)
   10250: 4a72         	lw	s4, 0x1c(sp)
   10252: 4ae2         	lw	s5, 0x18(sp)
   10254: 4b52         	lw	s6, 0x14(sp)
   10256: 4bc2         	lw	s7, 0x10(sp)
   10258: 4c32         	lw	s8, 0xc(sp)
   1025a: 4ca2         	lw	s9, 0x8(sp)
   1025c: 4d12         	lw	s10, 0x4(sp)
   1025e: 4d82         	lw	s11, 0x0(sp)
   10260: 6145         	addi	sp, sp, 0x30
   10262: 852e         	mv	a0, a1
   10264: 8082         	ret

00010266 <heapsort>:
   10266: 10058363     	beqz	a1, 0x1036c <heapsort+0x106>
   1026a: 4689         	li	a3, 0x2
   1026c: 02d5ee63     	bltu	a1, a3, 0x102a8 <heapsort+0x42>
   10270: 4681         	li	a3, 0x0
   10272: fff58713     	addi	a4, a1, -0x1
   10276: 800007b7     	lui	a5, 0x80000
   1027a: 00269813     	slli	a6, a3, 0x2
   1027e: 0689         	addi	a3, a3, 0x2
   10280: 010508b3     	add	a7, a0, a6
   10284: 0008a283     	lw	t0, 0x0(a7)
   10288: 00f2c2b3     	xor	t0, t0, a5
   1028c: 9832         	add	a6, a6, a2
   1028e: 00582023     	sw	t0, 0x0(a6)
   10292: 0048a883     	lw	a7, 0x4(a7)
   10296: 00f8c8b3     	xor	a7, a7, a5
   1029a: 01182223     	sw	a7, 0x4(a6)
   1029e: fce6eee3     	bltu	a3, a4, 0x1027a <heapsort+0x14>
   102a2: 00b6e463     	bltu	a3, a1, 0x102aa <heapsort+0x44>
   102a6: a015         	j	0x102ca <heapsort+0x64>
   102a8: 4681         	li	a3, 0x0
   102aa: 80000737     	lui	a4, 0x80000
   102ae: 00269793     	slli	a5, a3, 0x2
   102b2: 0685         	addi	a3, a3, 0x1
   102b4: 00f50833     	add	a6, a0, a5
   102b8: 00082803     	lw	a6, 0x0(a6)
   102bc: 00e84833     	xor	a6, a6, a4
   102c0: 97b2         	add	a5, a5, a2
   102c2: 0107a023     	sw	a6, 0x0(a5)
   102c6: feb6e4e3     	bltu	a3, a1, 0x102ae <heapsort+0x48>
   102ca: 4509         	li	a0, 0x2
   102cc: 0aa5e063     	bltu	a1, a0, 0x1036c <heapsort+0x106>
   102d0: 0015d513     	srli	a0, a1, 0x1
   102d4: 4685         	li	a3, 0x1
   102d6: 872e         	mv	a4, a1
   102d8: a801         	j	0x102e8 <heapsort+0x82>
   102da: 88c2         	mv	a7, a6
   102dc: 088a         	slli	a7, a7, 0x2
   102de: 98b2         	add	a7, a7, a2
   102e0: 00f8a023     	sw	a5, 0x0(a7)
   102e4: 08e6f463     	bgeu	a3, a4, 0x1036c <heapsort+0x106>
   102e8: cd09         	beqz	a0, 0x10302 <heapsort+0x9c>
   102ea: 157d         	addi	a0, a0, -0x1
   102ec: 00251793     	slli	a5, a0, 0x2
   102f0: 97b2         	add	a5, a5, a2
   102f2: 439c         	lw	a5, 0x0(a5)
   102f4: 882a         	mv	a6, a0
   102f6: 00151893     	slli	a7, a0, 0x1
   102fa: 0885         	addi	a7, a7, 0x1
   102fc: 02e8e263     	bltu	a7, a4, 0x10320 <heapsort+0xba>
   10300: bfe9         	j	0x102da <heapsort+0x74>
   10302: 4801         	li	a6, 0x0
   10304: 177d         	addi	a4, a4, -0x1
   10306: 00271793     	slli	a5, a4, 0x2
   1030a: 00f608b3     	add	a7, a2, a5
   1030e: 00062283     	lw	t0, 0x0(a2)
   10312: 0008a783     	lw	a5, 0x0(a7)
   10316: 0058a023     	sw	t0, 0x0(a7)
   1031a: 4885         	li	a7, 0x1
   1031c: fae8ffe3     	bgeu	a7, a4, 0x102da <heapsort+0x74>
   10320: 00181293     	slli	t0, a6, 0x1
   10324: 00228893     	addi	a7, t0, 0x2
   10328: 0285         	addi	t0, t0, 0x1
   1032a: 00e8fe63     	bgeu	a7, a4, 0x10346 <heapsort+0xe0>
   1032e: 00229313     	slli	t1, t0, 0x2
   10332: 00289393     	slli	t2, a7, 0x2
   10336: 9332         	add	t1, t1, a2
   10338: 93b2         	add	t2, t2, a2
   1033a: 00032303     	lw	t1, 0x0(t1)
   1033e: 0003a383     	lw	t2, 0x0(t2)
   10342: 00736363     	bltu	t1, t2, 0x10348 <heapsort+0xe2>
   10346: 8896         	mv	a7, t0
   10348: 00289293     	slli	t0, a7, 0x2
   1034c: 92b2         	add	t0, t0, a2
   1034e: 0002a283     	lw	t0, 0x0(t0)
   10352: f857f4e3     	bgeu	a5, t0, 0x102da <heapsort+0x74>
   10356: 080a         	slli	a6, a6, 0x2
   10358: 00189313     	slli	t1, a7, 0x1
   1035c: 9832         	add	a6, a6, a2
   1035e: 0305         	addi	t1, t1, 0x1
   10360: 00582023     	sw	t0, 0x0(a6)
   10364: 8846         	mv	a6, a7
   10366: fae36de3     	bltu	t1, a4, 0x10320 <heapsort+0xba>
   1036a: bf8d         	j	0x102dc <heapsort+0x76>
   1036c: 852e         	mv	a0, a1
   1036e: 8082         	ret
