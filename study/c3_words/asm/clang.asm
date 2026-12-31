build/suite/rv32imc/rv32imc-clang.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <decimal>:
   10000: cda9         	beqz	a1, 0x1005a <decimal+0x5a>
   10002: 4701         	li	a4, 0x0
   10004: 4681         	li	a3, 0x0
   10006: 4781         	li	a5, 0x0
   10008: 4881         	li	a7, 0x0
   1000a: 02c00813     	li	a6, 0x2c
   1000e: a821         	j	0x10026 <decimal+0x26>
   10010: 00269293     	slli	t0, a3, 0x2
   10014: 92b2         	add	t0, t0, a2
   10016: 0685         	addi	a3, a3, 0x1
   10018: 0112a023     	sw	a7, 0x0(t0)
   1001c: 4881         	li	a7, 0x0
   1001e: 0785         	addi	a5, a5, 0x1
   10020: 0721         	addi	a4, a4, 0x8
   10022: 02f58a63     	beq	a1, a5, 0x10056 <decimal+0x56>
   10026: ffc7f293     	andi	t0, a5, -0x4
   1002a: 92aa         	add	t0, t0, a0
   1002c: 0002a283     	lw	t0, 0x0(t0)
   10030: 01877313     	andi	t1, a4, 0x18
   10034: 0062d2b3     	srl	t0, t0, t1
   10038: 0ff2f293     	zext.b	t0, t0
   1003c: fd028ae3     	beq	t0, a6, 0x10010 <decimal+0x10>
   10040: 00189313     	slli	t1, a7, 0x1
   10044: 088e         	slli	a7, a7, 0x3
   10046: 989a         	add	a7, a7, t1
   10048: 9896         	add	a7, a7, t0
   1004a: fd088893     	addi	a7, a7, -0x30
   1004e: 0785         	addi	a5, a5, 0x1
   10050: 0721         	addi	a4, a4, 0x8
   10052: fcf59ae3     	bne	a1, a5, 0x10026 <decimal+0x26>
   10056: 8536         	mv	a0, a3
   10058: 8082         	ret
   1005a: 4501         	li	a0, 0x0
   1005c: 8082         	ret

0001005e <histogram>:
   1005e: 40060693     	addi	a3, a2, 0x400
   10062: 8732         	mv	a4, a2
   10064: 00072023     	sw	zero, 0x0(a4)
   10068: 0711         	addi	a4, a4, 0x4
   1006a: fed71de3     	bne	a4, a3, 0x10064 <histogram+0x6>
   1006e: c5b1         	beqz	a1, 0x100ba <histogram+0x5c>
   10070: 058a         	slli	a1, a1, 0x2
   10072: 95aa         	add	a1, a1, a0
   10074: 4114         	lw	a3, 0x0(a0)
   10076: 0511         	addi	a0, a0, 0x4
   10078: 0ff6f713     	zext.b	a4, a3
   1007c: 070a         	slli	a4, a4, 0x2
   1007e: 9732         	add	a4, a4, a2
   10080: 431c         	lw	a5, 0x0(a4)
   10082: 0066d813     	srli	a6, a3, 0x6
   10086: 0785         	addi	a5, a5, 0x1
   10088: 3fc87813     	andi	a6, a6, 0x3fc
   1008c: c31c         	sw	a5, 0x0(a4)
   1008e: 9832         	add	a6, a6, a2
   10090: 00082703     	lw	a4, 0x0(a6)
   10094: 00e6d793     	srli	a5, a3, 0xe
   10098: 0705         	addi	a4, a4, 0x1
   1009a: 3fc7f793     	andi	a5, a5, 0x3fc
   1009e: 00e82023     	sw	a4, 0x0(a6)
   100a2: 97b2         	add	a5, a5, a2
   100a4: 4398         	lw	a4, 0x0(a5)
   100a6: 82e1         	srli	a3, a3, 0x18
   100a8: 0705         	addi	a4, a4, 0x1
   100aa: 068a         	slli	a3, a3, 0x2
   100ac: c398         	sw	a4, 0x0(a5)
   100ae: 96b2         	add	a3, a3, a2
   100b0: 4298         	lw	a4, 0x0(a3)
   100b2: 0705         	addi	a4, a4, 0x1
   100b4: c298         	sw	a4, 0x0(a3)
   100b6: fab51fe3     	bne	a0, a1, 0x10074 <histogram+0x16>
   100ba: 10000513     	li	a0, 0x100
   100be: 8082         	ret

000100c0 <fir>:
   100c0: 12058163     	beqz	a1, 0x101e2 <fir+0x122>
   100c4: 7179         	addi	sp, sp, -0x30
   100c6: d622         	sw	s0, 0x2c(sp)
   100c8: d426         	sw	s1, 0x28(sp)
   100ca: d24a         	sw	s2, 0x24(sp)
   100cc: d04e         	sw	s3, 0x20(sp)
   100ce: ce52         	sw	s4, 0x1c(sp)
   100d0: cc56         	sw	s5, 0x18(sp)
   100d2: ca5a         	sw	s6, 0x14(sp)
   100d4: c85e         	sw	s7, 0x10(sp)
   100d6: c662         	sw	s8, 0xc(sp)
   100d8: c466         	sw	s9, 0x8(sp)
   100da: c26a         	sw	s10, 0x4(sp)
   100dc: 02050713     	addi	a4, a0, 0x20
   100e0: 852e         	mv	a0, a1
   100e2: fe072783     	lw	a5, -0x20(a4)
   100e6: fe472803     	lw	a6, -0x1c(a4)
   100ea: fe872883     	lw	a7, -0x18(a4)
   100ee: fec72283     	lw	t0, -0x14(a4)
   100f2: 0006a303     	lw	t1, 0x0(a3)
   100f6: 0046a383     	lw	t2, 0x4(a3)
   100fa: 0086ae03     	lw	t3, 0x8(a3)
   100fe: 00c6ae83     	lw	t4, 0xc(a3)
   10102: 02f307b3     	mul	a5, t1, a5
   10106: 03038833     	mul	a6, t2, a6
   1010a: 031e08b3     	mul	a7, t3, a7
   1010e: 025e82b3     	mul	t0, t4, t0
   10112: 0106a303     	lw	t1, 0x10(a3)
   10116: 0146a383     	lw	t2, 0x14(a3)
   1011a: 0186ae03     	lw	t3, 0x18(a3)
   1011e: ff072e83     	lw	t4, -0x10(a4)
   10122: ff472f03     	lw	t5, -0xc(a4)
   10126: ff872f83     	lw	t6, -0x8(a4)
   1012a: ffc72403     	lw	s0, -0x4(a4)
   1012e: 4ec4         	lw	s1, 0x1c(a3)
   10130: 97c2         	add	a5, a5, a6
   10132: 9896         	add	a7, a7, t0
   10134: 03d30833     	mul	a6, t1, t4
   10138: 03e382b3     	mul	t0, t2, t5
   1013c: 03fe0333     	mul	t1, t3, t6
   10140: 00072383     	lw	t2, 0x0(a4)
   10144: 0206ae03     	lw	t3, 0x20(a3)
   10148: 02848eb3     	mul	t4, s1, s0
   1014c: 00472f03     	lw	t5, 0x4(a4)
   10150: 00872f83     	lw	t6, 0x8(a4)
   10154: 4740         	lw	s0, 0xc(a4)
   10156: 52c4         	lw	s1, 0x24(a3)
   10158: 0286a903     	lw	s2, 0x28(a3)
   1015c: 02c6a983     	lw	s3, 0x2c(a3)
   10160: 027e03b3     	mul	t2, t3, t2
   10164: 0306ae03     	lw	t3, 0x30(a3)
   10168: 01072a03     	lw	s4, 0x10(a4)
   1016c: 01472a83     	lw	s5, 0x14(a4)
   10170: 0346ab03     	lw	s6, 0x34(a3)
   10174: 0386ab83     	lw	s7, 0x38(a3)
   10178: 01872c03     	lw	s8, 0x18(a4)
   1017c: 01c72c83     	lw	s9, 0x1c(a4)
   10180: 03c6ad03     	lw	s10, 0x3c(a3)
   10184: 02898433     	mul	s0, s3, s0
   10188: 034e0e33     	mul	t3, t3, s4
   1018c: 03e48f33     	mul	t5, s1, t5
   10190: 035b04b3     	mul	s1, s6, s5
   10194: 03f90fb3     	mul	t6, s2, t6
   10198: 038b8933     	mul	s2, s7, s8
   1019c: 9816         	add	a6, a6, t0
   1019e: 039d02b3     	mul	t0, s10, s9
   101a2: 97c6         	add	a5, a5, a7
   101a4: 981a         	add	a6, a6, t1
   101a6: 97c2         	add	a5, a5, a6
   101a8: 93f6         	add	t2, t2, t4
   101aa: 9e22         	add	t3, t3, s0
   101ac: 93fa         	add	t2, t2, t5
   101ae: 9e26         	add	t3, t3, s1
   101b0: 93fe         	add	t2, t2, t6
   101b2: 9e4a         	add	t3, t3, s2
   101b4: 979e         	add	a5, a5, t2
   101b6: 92f2         	add	t0, t0, t3
   101b8: 9796         	add	a5, a5, t0
   101ba: 08078793     	addi	a5, a5, 0x80
   101be: 0711         	addi	a4, a4, 0x4
   101c0: 83a1         	srli	a5, a5, 0x8
   101c2: c21c         	sw	a5, 0x0(a2)
   101c4: 157d         	addi	a0, a0, -0x1
   101c6: 0611         	addi	a2, a2, 0x4
   101c8: fd09         	bnez	a0, 0x100e2 <fir+0x22>
   101ca: 5432         	lw	s0, 0x2c(sp)
   101cc: 54a2         	lw	s1, 0x28(sp)
   101ce: 5912         	lw	s2, 0x24(sp)
   101d0: 5982         	lw	s3, 0x20(sp)
   101d2: 4a72         	lw	s4, 0x1c(sp)
   101d4: 4ae2         	lw	s5, 0x18(sp)
   101d6: 4b52         	lw	s6, 0x14(sp)
   101d8: 4bc2         	lw	s7, 0x10(sp)
   101da: 4c32         	lw	s8, 0xc(sp)
   101dc: 4ca2         	lw	s9, 0x8(sp)
   101de: 4d12         	lw	s10, 0x4(sp)
   101e0: 6145         	addi	sp, sp, 0x30
   101e2: 852e         	mv	a0, a1
   101e4: 8082         	ret

000101e6 <heapsort>:
   101e6: c585         	beqz	a1, 0x1020e <heapsort+0x28>
   101e8: 00259693     	slli	a3, a1, 0x2
   101ec: 96b2         	add	a3, a3, a2
   101ee: 80000737     	lui	a4, 0x80000
   101f2: 87b2         	mv	a5, a2
   101f4: 00052803     	lw	a6, 0x0(a0)
   101f8: 00e84833     	xor	a6, a6, a4
   101fc: 0107a023     	sw	a6, 0x0(a5)
   10200: 0791         	addi	a5, a5, 0x4
   10202: 0511         	addi	a0, a0, 0x4
   10204: fed798e3     	bne	a5, a3, 0x101f4 <heapsort+0xe>
   10208: 4505         	li	a0, 0x1
   1020a: 00a59463     	bne	a1, a0, 0x10212 <heapsort+0x2c>
   1020e: 852e         	mv	a0, a1
   10210: 8082         	ret
   10212: 0015d693     	srli	a3, a1, 0x1
   10216: 872e         	mv	a4, a1
   10218: a801         	j	0x10228 <heapsort+0x42>
   1021a: 8846         	mv	a6, a7
   1021c: 080a         	slli	a6, a6, 0x2
   1021e: 9832         	add	a6, a6, a2
   10220: 00f82023     	sw	a5, 0x0(a6)
   10224: fee575e3     	bgeu	a0, a4, 0x1020e <heapsort+0x28>
   10228: ce91         	beqz	a3, 0x10244 <heapsort+0x5e>
   1022a: 16fd         	addi	a3, a3, -0x1
   1022c: 00269793     	slli	a5, a3, 0x2
   10230: 97b2         	add	a5, a5, a2
   10232: 439c         	lw	a5, 0x0(a5)
   10234: 00169393     	slli	t2, a3, 0x1
   10238: 00138293     	addi	t0, t2, 0x1
   1023c: 8836         	mv	a6, a3
   1023e: fce2ffe3     	bgeu	t0, a4, 0x1021c <heapsort+0x36>
   10242: a01d         	j	0x10268 <heapsort+0x82>
   10244: 177d         	addi	a4, a4, -0x1
   10246: 00271793     	slli	a5, a4, 0x2
   1024a: 00f60833     	add	a6, a2, a5
   1024e: 00062883     	lw	a7, 0x0(a2)
   10252: 00082783     	lw	a5, 0x0(a6)
   10256: 01182023     	sw	a7, 0x0(a6)
   1025a: 00169393     	slli	t2, a3, 0x1
   1025e: 00138293     	addi	t0, t2, 0x1
   10262: 8836         	mv	a6, a3
   10264: fae2fce3     	bgeu	t0, a4, 0x1021c <heapsort+0x36>
   10268: 88b6         	mv	a7, a3
   1026a: 00229813     	slli	a6, t0, 0x2
   1026e: 9832         	add	a6, a6, a2
   10270: 00082303     	lw	t1, 0x0(a6)
   10274: 00238813     	addi	a6, t2, 0x2
   10278: 00e87e63     	bgeu	a6, a4, 0x10294 <heapsort+0xae>
   1027c: 00281393     	slli	t2, a6, 0x2
   10280: 93b2         	add	t2, t2, a2
   10282: 0003a383     	lw	t2, 0x0(t2)
   10286: 00737b63     	bgeu	t1, t2, 0x1029c <heapsort+0xb6>
   1028a: 0063fc63     	bgeu	t2, t1, 0x102a2 <heapsort+0xbc>
   1028e: 0067ed63     	bltu	a5, t1, 0x102a8 <heapsort+0xc2>
   10292: b761         	j	0x1021a <heapsort+0x34>
   10294: 8816         	mv	a6, t0
   10296: 0067e963     	bltu	a5, t1, 0x102a8 <heapsort+0xc2>
   1029a: b741         	j	0x1021a <heapsort+0x34>
   1029c: 8816         	mv	a6, t0
   1029e: fe63e8e3     	bltu	t2, t1, 0x1028e <heapsort+0xa8>
   102a2: 831e         	mv	t1, t2
   102a4: f677fbe3     	bgeu	a5, t2, 0x1021a <heapsort+0x34>
   102a8: 088a         	slli	a7, a7, 0x2
   102aa: 00181393     	slli	t2, a6, 0x1
   102ae: 98b2         	add	a7, a7, a2
   102b0: 00138293     	addi	t0, t2, 0x1
   102b4: 0068a023     	sw	t1, 0x0(a7)
   102b8: 88c2         	mv	a7, a6
   102ba: fae2e8e3     	bltu	t0, a4, 0x1026a <heapsort+0x84>
   102be: bfb9         	j	0x1021c <heapsort+0x36>
