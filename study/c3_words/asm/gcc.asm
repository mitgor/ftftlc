build/suite/rv32imc/rv32imc-gcc.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <decimal>:
   10000: 832a         	mv	t1, a0
   10002: c9b1         	beqz	a1, 0x10056 <.L6>
   10004: 4801         	li	a6, 0x0
   10006: 4881         	li	a7, 0x0
   10008: 4501         	li	a0, 0x0
   1000a: 02c00e13     	li	t3, 0x2c
   1000e: a031         	j	0x1001a <.L5>

00010010 <.L3>:
   10010: 0805         	addi	a6, a6, 0x1
   10012: 00e788b3     	add	a7, a5, a4
   10016: 03058f63     	beq	a1, a6, 0x10054 <.L9>

0001001a <.L5>:
   1001a: ffc87793     	andi	a5, a6, -0x4
   1001e: 979a         	add	a5, a5, t1
   10020: 4398         	lw	a4, 0x0(a5)
   10022: 00387693     	andi	a3, a6, 0x3
   10026: 00289793     	slli	a5, a7, 0x2
   1002a: 068e         	slli	a3, a3, 0x3
   1002c: 97c6         	add	a5, a5, a7
   1002e: 00d75733     	srl	a4, a4, a3
   10032: 0786         	slli	a5, a5, 0x1
   10034: 0ff77713     	zext.b	a4, a4
   10038: fd078793     	addi	a5, a5, -0x30
   1003c: fdc71ae3     	bne	a4, t3, 0x10010 <.L3>
   10040: 00251793     	slli	a5, a0, 0x2
   10044: 97b2         	add	a5, a5, a2
   10046: 0117a023     	sw	a7, 0x0(a5)
   1004a: 0805         	addi	a6, a6, 0x1
   1004c: 0505         	addi	a0, a0, 0x1
   1004e: 4881         	li	a7, 0x0
   10050: fd0595e3     	bne	a1, a6, 0x1001a <.L5>

00010054 <.L9>:
   10054: 8082         	ret

00010056 <.L6>:
   10056: 4501         	li	a0, 0x0
   10058: 8082         	ret

0001005a <histogram>:
   1005a: 87b2         	mv	a5, a2
   1005c: 40060713     	addi	a4, a2, 0x400

00010060 <.L11>:
   10060: 0007a023     	sw	zero, 0x0(a5)
   10064: 0791         	addi	a5, a5, 0x4
   10066: fef71de3     	bne	a4, a5, 0x10060 <.L11>
   1006a: c5a9         	beqz	a1, 0x100b4 <.L12>
   1006c: 058a         	slli	a1, a1, 0x2
   1006e: 00b50833     	add	a6, a0, a1

00010072 <.L13>:
   10072: 411c         	lw	a5, 0x0(a0)
   10074: 0511         	addi	a0, a0, 0x4
   10076: 0ff7f713     	zext.b	a4, a5
   1007a: 070a         	slli	a4, a4, 0x2
   1007c: 9732         	add	a4, a4, a2
   1007e: 430c         	lw	a1, 0x0(a4)
   10080: 0067d693     	srli	a3, a5, 0x6
   10084: 3fc6f693     	andi	a3, a3, 0x3fc
   10088: 0585         	addi	a1, a1, 0x1
   1008a: c30c         	sw	a1, 0x0(a4)
   1008c: 96b2         	add	a3, a3, a2
   1008e: 428c         	lw	a1, 0x0(a3)
   10090: 00e7d713     	srli	a4, a5, 0xe
   10094: 3fc77713     	andi	a4, a4, 0x3fc
   10098: 0585         	addi	a1, a1, 0x1
   1009a: c28c         	sw	a1, 0x0(a3)
   1009c: 9732         	add	a4, a4, a2
   1009e: 4314         	lw	a3, 0x0(a4)
   100a0: 83e1         	srli	a5, a5, 0x18
   100a2: 078a         	slli	a5, a5, 0x2
   100a4: 0685         	addi	a3, a3, 0x1
   100a6: 97b2         	add	a5, a5, a2
   100a8: c314         	sw	a3, 0x0(a4)
   100aa: 4398         	lw	a4, 0x0(a5)
   100ac: 0705         	addi	a4, a4, 0x1
   100ae: c398         	sw	a4, 0x0(a5)
   100b0: fca811e3     	bne	a6, a0, 0x10072 <.L13>

000100b4 <.L12>:
   100b4: 10000513     	li	a0, 0x100
   100b8: 8082         	ret

000100ba <fir>:
   100ba: c9f5         	beqz	a1, 0x101ae <.L27>
   100bc: 1101         	addi	sp, sp, -0x20
   100be: 00259293     	slli	t0, a1, 0x2
   100c2: ce22         	sw	s0, 0x1c(sp)
   100c4: cc26         	sw	s1, 0x18(sp)
   100c6: ca4a         	sw	s2, 0x14(sp)
   100c8: c84e         	sw	s3, 0x10(sp)
   100ca: c652         	sw	s4, 0xc(sp)
   100cc: 87aa         	mv	a5, a0
   100ce: 8fb2         	mv	t6, a2
   100d0: 92aa         	add	t0, t0, a0

000100d2 <.L21>:
   100d2: 4398         	lw	a4, 0x0(a5)
   100d4: 4290         	lw	a2, 0x0(a3)
   100d6: 0047a803     	lw	a6, 0x4(a5)
   100da: 0046a883     	lw	a7, 0x4(a3)
   100de: 4784         	lw	s1, 0x8(a5)
   100e0: 0086aa03     	lw	s4, 0x8(a3)
   100e4: 03180833     	mul	a6, a6, a7
   100e8: 00c7a983     	lw	s3, 0xc(a5)
   100ec: 46c8         	lw	a0, 0xc(a3)
   100ee: 0107a903     	lw	s2, 0x10(a5)
   100f2: 4f80         	lw	s0, 0x18(a5)
   100f4: 0186a383     	lw	t2, 0x18(a3)
   100f8: 01c7af03     	lw	t5, 0x1c(a5)
   100fc: 0247ae03     	lw	t3, 0x24(a5)
   10100: 0287a303     	lw	t1, 0x28(a5)
   10104: 02c7a883     	lw	a7, 0x2c(a5)
   10108: 02c70733     	mul	a4, a4, a2
   1010c: 4a90         	lw	a2, 0x10(a3)
   1010e: 0207ae83     	lw	t4, 0x20(a5)
   10112: 0791         	addi	a5, a5, 0x4
   10114: 0f91         	addi	t6, t6, 0x4
   10116: 034484b3     	mul	s1, s1, s4
   1011a: 9742         	add	a4, a4, a6
   1011c: 08070713     	addi	a4, a4, 0x80
   10120: 02c7a803     	lw	a6, 0x2c(a5)
   10124: 02a989b3     	mul	s3, s3, a0
   10128: 94ba         	add	s1, s1, a4
   1012a: 4b98         	lw	a4, 0x10(a5)
   1012c: 5b88         	lw	a0, 0x30(a5)
   1012e: 99a6         	add	s3, s3, s1
   10130: 4ac4         	lw	s1, 0x14(a3)
   10132: 02c90933     	mul	s2, s2, a2
   10136: 5bd0         	lw	a2, 0x34(a5)
   10138: 029704b3     	mul	s1, a4, s1
   1013c: 994e         	add	s2, s2, s3
   1013e: 5f98         	lw	a4, 0x38(a5)
   10140: 94ca         	add	s1, s1, s2
   10142: 01c6a903     	lw	s2, 0x1c(a3)
   10146: 02740433     	mul	s0, s0, t2
   1014a: 03c6a383     	lw	t2, 0x3c(a3)
   1014e: 032f0f33     	mul	t5, t5, s2
   10152: 9426         	add	s0, s0, s1
   10154: 5284         	lw	s1, 0x20(a3)
   10156: 9f22         	add	t5, t5, s0
   10158: 52c0         	lw	s0, 0x24(a3)
   1015a: 029e8eb3     	mul	t4, t4, s1
   1015e: 028e0e33     	mul	t3, t3, s0
   10162: 5680         	lw	s0, 0x28(a3)
   10164: 9efa         	add	t4, t4, t5
   10166: 02830333     	mul	t1, t1, s0
   1016a: 56c0         	lw	s0, 0x2c(a3)
   1016c: 9e76         	add	t3, t3, t4
   1016e: 028888b3     	mul	a7, a7, s0
   10172: 5a80         	lw	s0, 0x30(a3)
   10174: 9372         	add	t1, t1, t3
   10176: 02880833     	mul	a6, a6, s0
   1017a: 5ac0         	lw	s0, 0x34(a3)
   1017c: 989a         	add	a7, a7, t1
   1017e: 02850533     	mul	a0, a0, s0
   10182: 5e80         	lw	s0, 0x38(a3)
   10184: 9846         	add	a6, a6, a7
   10186: 02860633     	mul	a2, a2, s0
   1018a: 9542         	add	a0, a0, a6
   1018c: 02770733     	mul	a4, a4, t2
   10190: 962a         	add	a2, a2, a0
   10192: 9732         	add	a4, a4, a2
   10194: 8321         	srli	a4, a4, 0x8
   10196: feefae23     	sw	a4, -0x4(t6)
   1019a: f2f29ce3     	bne	t0, a5, 0x100d2 <.L21>
   1019e: 4472         	lw	s0, 0x1c(sp)
   101a0: 44e2         	lw	s1, 0x18(sp)
   101a2: 4952         	lw	s2, 0x14(sp)
   101a4: 49c2         	lw	s3, 0x10(sp)
   101a6: 4a32         	lw	s4, 0xc(sp)
   101a8: 852e         	mv	a0, a1
   101aa: 6105         	addi	sp, sp, 0x20
   101ac: 8082         	ret

000101ae <.L27>:
   101ae: 852e         	mv	a0, a1
   101b0: 8082         	ret

000101b2 <heapsort>:
   101b2: c1f1         	beqz	a1, 0x10276 <.L32>
   101b4: 00259693     	slli	a3, a1, 0x2
   101b8: 96aa         	add	a3, a3, a0
   101ba: 8732         	mv	a4, a2
   101bc: 80000837     	lui	a6, 0x80000

000101c0 <.L33>:
   101c0: 411c         	lw	a5, 0x0(a0)
   101c2: 0511         	addi	a0, a0, 0x4
   101c4: 0711         	addi	a4, a4, 0x4
   101c6: 0107c7b3     	xor	a5, a5, a6
   101ca: fef72e23     	sw	a5, -0x4(a4)
   101ce: fea699e3     	bne	a3, a0, 0x101c0 <.L33>
   101d2: 4f85         	li	t6, 0x1
   101d4: 0015df13     	srli	t5, a1, 0x1
   101d8: 09f58f63     	beq	a1, t6, 0x10276 <.L32>
   101dc: 832e         	mv	t1, a1

000101de <.L42>:
   101de: 060f0a63     	beqz	t5, 0x10252 <.L35>

000101e2 <.L50>:
   101e2: 1f7d         	addi	t5, t5, -0x1
   101e4: 002f1713     	slli	a4, t5, 0x2
   101e8: 001f1793     	slli	a5, t5, 0x1
   101ec: 9732         	add	a4, a4, a2
   101ee: 0785         	addi	a5, a5, 0x1
   101f0: 00072e83     	lw	t4, 0x0(a4)
   101f4: fe67f5e3     	bgeu	a5, t1, 0x101de <.L42>

000101f8 <.L36>:
   101f8: 86fa         	mv	a3, t5
   101fa: a01d         	j	0x10220 <.L41>

000101fc <.L48>:
   101fc: 00082e03     	lw	t3, 0x0(a6)
   10200: 03c8fd63     	bgeu	a7, t3, 0x1023a <.L43>
   10204: 00171793     	slli	a5, a4, 0x1
   10208: 068a         	slli	a3, a3, 0x2
   1020a: 88f2         	mv	a7, t3
   1020c: 8542         	mv	a0, a6
   1020e: 0785         	addi	a5, a5, 0x1
   10210: 96b2         	add	a3, a3, a2
   10212: 031efc63     	bgeu	t4, a7, 0x1024a <.L40>

00010216 <.L49>:
   10216: 0116a023     	sw	a7, 0x0(a3)
   1021a: 0467f863     	bgeu	a5, t1, 0x1026a <.L47>
   1021e: 86ba         	mv	a3, a4

00010220 <.L41>:
   10220: 00168713     	addi	a4, a3, 0x1
   10224: 00279513     	slli	a0, a5, 0x2
   10228: 00371813     	slli	a6, a4, 0x3
   1022c: 9532         	add	a0, a0, a2
   1022e: 0706         	slli	a4, a4, 0x1
   10230: 00052883     	lw	a7, 0x0(a0)
   10234: 9832         	add	a6, a6, a2
   10236: fc6763e3     	bltu	a4, t1, 0x101fc <.L48>

0001023a <.L43>:
   1023a: 873e         	mv	a4, a5
   1023c: 00171793     	slli	a5, a4, 0x1
   10240: 068a         	slli	a3, a3, 0x2
   10242: 0785         	addi	a5, a5, 0x1
   10244: 96b2         	add	a3, a3, a2
   10246: fd1ee8e3     	bltu	t4, a7, 0x10216 <.L49>

0001024a <.L40>:
   1024a: 01d6a023     	sw	t4, 0x0(a3)

0001024e <.L51>:
   1024e: f80f1ae3     	bnez	t5, 0x101e2 <.L50>

00010252 <.L35>:
   10252: 4218         	lw	a4, 0x0(a2)
   10254: 137d         	addi	t1, t1, -0x1
   10256: 00231793     	slli	a5, t1, 0x2
   1025a: 97b2         	add	a5, a5, a2
   1025c: 0007ae83     	lw	t4, 0x0(a5)
   10260: c398         	sw	a4, 0x0(a5)
   10262: 01f30863     	beq	t1, t6, 0x10272 <.L38>
   10266: 4785         	li	a5, 0x1
   10268: bf41         	j	0x101f8 <.L36>

0001026a <.L47>:
   1026a: 86aa         	mv	a3, a0
   1026c: 01d6a023     	sw	t4, 0x0(a3)
   10270: bff9         	j	0x1024e <.L51>

00010272 <.L38>:
   10272: 01d62023     	sw	t4, 0x0(a2)

00010276 <.L32>:
   10276: 852e         	mv	a0, a1
   10278: 8082         	ret
