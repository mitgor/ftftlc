
build/rv32/rv32imc-gcc.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <gz_byte>:
   10000: ffc5f793     	andi	a5, a1, -0x4
   10004: 953e         	add	a0, a0, a5
   10006: 4108         	lw	a0, 0x0(a0)
   10008: 058e         	slli	a1, a1, 0x3
   1000a: 89e1         	andi	a1, a1, 0x18
   1000c: 00b55533     	srl	a0, a0, a1
   10010: 0ff57513     	zext.b	a0, a0
   10014: 8082         	ret

00010016 <gz_crc>:
   10016: edb88737     	lui	a4, 0xedb88
   1001a: 8832         	mv	a6, a2
   1001c: 832a         	mv	t1, a0
   1001e: 88ae         	mv	a7, a1
   10020: 32070713     	addi	a4, a4, 0x320
   10024: 85b2         	mv	a1, a2
   10026: 10000513     	li	a0, 0x100
   1002a: 4601         	li	a2, 0x0

0001002c <.L4>:
   1002c: 00167793     	andi	a5, a2, 0x1
   10030: 40f007b3     	neg	a5, a5
   10034: 00165693     	srli	a3, a2, 0x1
   10038: 8ff9         	and	a5, a5, a4
   1003a: 8fb5         	xor	a5, a5, a3
   1003c: 0017f693     	andi	a3, a5, 0x1
   10040: 40d006b3     	neg	a3, a3
   10044: 8ef9         	and	a3, a3, a4
   10046: 8385         	srli	a5, a5, 0x1
   10048: 8fb5         	xor	a5, a5, a3
   1004a: 0017f693     	andi	a3, a5, 0x1
   1004e: 40d006b3     	neg	a3, a3
   10052: 8ef9         	and	a3, a3, a4
   10054: 8385         	srli	a5, a5, 0x1
   10056: 8fb5         	xor	a5, a5, a3
   10058: 0017f693     	andi	a3, a5, 0x1
   1005c: 40d006b3     	neg	a3, a3
   10060: 8ef9         	and	a3, a3, a4
   10062: 8385         	srli	a5, a5, 0x1
   10064: 8fb5         	xor	a5, a5, a3
   10066: 0017f693     	andi	a3, a5, 0x1
   1006a: 40d006b3     	neg	a3, a3
   1006e: 8ef9         	and	a3, a3, a4
   10070: 8385         	srli	a5, a5, 0x1
   10072: 8fb5         	xor	a5, a5, a3
   10074: 0017f693     	andi	a3, a5, 0x1
   10078: 40d006b3     	neg	a3, a3
   1007c: 8ef9         	and	a3, a3, a4
   1007e: 8385         	srli	a5, a5, 0x1
   10080: 8fb5         	xor	a5, a5, a3
   10082: 0017f693     	andi	a3, a5, 0x1
   10086: 40d006b3     	neg	a3, a3
   1008a: 8ef9         	and	a3, a3, a4
   1008c: 8385         	srli	a5, a5, 0x1
   1008e: 8fb5         	xor	a5, a5, a3
   10090: 0017f693     	andi	a3, a5, 0x1
   10094: 40d006b3     	neg	a3, a3
   10098: 8ef9         	and	a3, a3, a4
   1009a: 8385         	srli	a5, a5, 0x1
   1009c: 8fb5         	xor	a5, a5, a3
   1009e: c19c         	sw	a5, 0x0(a1)
   100a0: 0605         	addi	a2, a2, 0x1
   100a2: 0591         	addi	a1, a1, 0x4
   100a4: f8a614e3     	bne	a2, a0, 0x1002c <.L4>
   100a8: 4681         	li	a3, 0x0
   100aa: 577d         	li	a4, -0x1
   100ac: 02088963     	beqz	a7, 0x100de <.L13>

000100b0 <.L5>:
   100b0: ffc6f793     	andi	a5, a3, -0x4
   100b4: 979a         	add	a5, a5, t1
   100b6: 439c         	lw	a5, 0x0(a5)
   100b8: 00369613     	slli	a2, a3, 0x3
   100bc: 8a61         	andi	a2, a2, 0x18
   100be: 00c7d7b3     	srl	a5, a5, a2
   100c2: 8fb9         	xor	a5, a5, a4
   100c4: 0ff7f793     	zext.b	a5, a5
   100c8: 078a         	slli	a5, a5, 0x2
   100ca: 97c2         	add	a5, a5, a6
   100cc: 439c         	lw	a5, 0x0(a5)
   100ce: 8321         	srli	a4, a4, 0x8
   100d0: 0685         	addi	a3, a3, 0x1
   100d2: 8f3d         	xor	a4, a4, a5
   100d4: fcd89ee3     	bne	a7, a3, 0x100b0 <.L5>
   100d8: fff74513     	not	a0, a4
   100dc: 8082         	ret

000100de <.L13>:
   100de: 4501         	li	a0, 0x0
   100e0: 8082         	ret

000100e2 <gz_rev>:
   100e2: 66ad         	lui	a3, 0xb
   100e4: 6795         	lui	a5, 0x5
   100e6: 00151713     	slli	a4, a0, 0x1
   100ea: aaa68693     	addi	a3, a3, -0x556
   100ee: 55578793     	addi	a5, a5, 0x555
   100f2: 8105         	srli	a0, a0, 0x1
   100f4: 8d7d         	and	a0, a0, a5
   100f6: 8f75         	and	a4, a4, a3
   100f8: 8f49         	or	a4, a4, a0
   100fa: 6635         	lui	a2, 0xd
   100fc: 668d         	lui	a3, 0x3
   100fe: 00271793     	slli	a5, a4, 0x2
   10102: ccc60613     	addi	a2, a2, -0x334
   10106: 33368693     	addi	a3, a3, 0x333
   1010a: 8309         	srli	a4, a4, 0x2
   1010c: 8f75         	and	a4, a4, a3
   1010e: 8ff1         	and	a5, a5, a2
   10110: 8fd9         	or	a5, a5, a4
   10112: 663d         	lui	a2, 0xf
   10114: 6685         	lui	a3, 0x1
   10116: 00479713     	slli	a4, a5, 0x4
   1011a: 0f060613     	addi	a2, a2, 0xf0
   1011e: f0f68693     	addi	a3, a3, -0xf1
   10122: 8391         	srli	a5, a5, 0x4
   10124: 8f71         	and	a4, a4, a2
   10126: 8ff5         	and	a5, a5, a3
   10128: 8fd9         	or	a5, a5, a4
   1012a: 00879713     	slli	a4, a5, 0x8
   1012e: 0742         	slli	a4, a4, 0x10
   10130: 83a1         	srli	a5, a5, 0x8
   10132: 8341         	srli	a4, a4, 0x10
   10134: 4541         	li	a0, 0x10
   10136: 8d0d         	sub	a0, a0, a1
   10138: 8f5d         	or	a4, a4, a5
   1013a: 00a75533     	srl	a0, a4, a0
   1013e: 8082         	ret

00010140 <gz_put>:
   10140: 0055d793     	srli	a5, a1, 0x5
   10144: 00279713     	slli	a4, a5, 0x2
   10148: 01f5f793     	andi	a5, a1, 0x1f
   1014c: 953a         	add	a0, a0, a4
   1014e: 4801         	li	a6, 0x0
   10150: c399         	beqz	a5, 0x10156 <.L16>
   10152: 00052803     	lw	a6, 0x0(a0)

00010156 <.L16>:
   10156: 00f61733     	sll	a4, a2, a5
   1015a: 01076733     	or	a4, a4, a6
   1015e: c118         	sw	a4, 0x0(a0)
   10160: 02000813     	li	a6, 0x20
   10164: 00d78733     	add	a4, a5, a3
   10168: 00e87763     	bgeu	a6, a4, 0x10176 <.L17>
   1016c: 40f80833     	sub	a6, a6, a5
   10170: 01065633     	srl	a2, a2, a6
   10174: c150         	sw	a2, 0x4(a0)

00010176 <.L17>:
   10176: 00d58533     	add	a0, a1, a3
   1017a: 8082         	ret

0001017c <gz_symbol>:
   1017c: 0055d793     	srli	a5, a1, 0x5
   10180: 078a         	slli	a5, a5, 0x2
   10182: 08f00713     	li	a4, 0x8f
   10186: 953e         	add	a0, a0, a5
   10188: 01f5f693     	andi	a3, a1, 0x1f
   1018c: 10c77263     	bgeu	a4, a2, 0x10290 <.L37>
   10190: 0ff00793     	li	a5, 0xff
   10194: 14c7fb63     	bgeu	a5, a2, 0x102ea <.L38>
   10198: 11700793     	li	a5, 0x117
   1019c: 08c7f163     	bgeu	a5, a2, 0x1021e <.L39>
   101a0: fa860613     	addi	a2, a2, -0x58
   101a4: 682d         	lui	a6, 0xb
   101a6: 6795         	lui	a5, 0x5
   101a8: 00161713     	slli	a4, a2, 0x1
   101ac: aaa80813     	addi	a6, a6, -0x556
   101b0: 55578793     	addi	a5, a5, 0x555
   101b4: 8205         	srli	a2, a2, 0x1
   101b6: 8e7d         	and	a2, a2, a5
   101b8: 01077733     	and	a4, a4, a6
   101bc: 8f51         	or	a4, a4, a2
   101be: 6835         	lui	a6, 0xd
   101c0: 660d         	lui	a2, 0x3
   101c2: 00271793     	slli	a5, a4, 0x2
   101c6: ccc80813     	addi	a6, a6, -0x334
   101ca: 33360613     	addi	a2, a2, 0x333
   101ce: 8309         	srli	a4, a4, 0x2
   101d0: 8f71         	and	a4, a4, a2
   101d2: 0107f7b3     	and	a5, a5, a6
   101d6: 8fd9         	or	a5, a5, a4
   101d8: 683d         	lui	a6, 0xf
   101da: 6605         	lui	a2, 0x1
   101dc: 00479713     	slli	a4, a5, 0x4
   101e0: 0f080813     	addi	a6, a6, 0xf0
   101e4: 8391         	srli	a5, a5, 0x4
   101e6: f0f60613     	addi	a2, a2, -0xf1
   101ea: 01077733     	and	a4, a4, a6
   101ee: 8ff1         	and	a5, a5, a2
   101f0: 8fd9         	or	a5, a5, a4
   101f2: 0ff7f793     	zext.b	a5, a5
   101f6: c2f5         	beqz	a3, 0x102da <.L34>

000101f8 <.L22>:
   101f8: 4118         	lw	a4, 0x0(a0)
   101fa: 00d79833     	sll	a6, a5, a3
   101fe: 00868613     	addi	a2, a3, 0x8
   10202: 01076733     	or	a4, a4, a6
   10206: c118         	sw	a4, 0x0(a0)
   10208: 02000713     	li	a4, 0x20
   1020c: 00c77663     	bgeu	a4, a2, 0x10218 <.L23>
   10210: 8f15         	sub	a4, a4, a3
   10212: 00e7d7b3     	srl	a5, a5, a4
   10216: c15c         	sw	a5, 0x4(a0)

00010218 <.L23>:
   10218: 00858513     	addi	a0, a1, 0x8
   1021c: 8082         	ret

0001021e <.L39>:
   1021e: f0060613     	addi	a2, a2, -0x100
   10222: 682d         	lui	a6, 0xb
   10224: 6715         	lui	a4, 0x5
   10226: 00161793     	slli	a5, a2, 0x1
   1022a: aaa80813     	addi	a6, a6, -0x556
   1022e: 55570713     	addi	a4, a4, 0x555
   10232: 8205         	srli	a2, a2, 0x1
   10234: 8e79         	and	a2, a2, a4
   10236: 0107f7b3     	and	a5, a5, a6
   1023a: 8fd1         	or	a5, a5, a2
   1023c: 6835         	lui	a6, 0xd
   1023e: 660d         	lui	a2, 0x3
   10240: 00279713     	slli	a4, a5, 0x2
   10244: 33360613     	addi	a2, a2, 0x333
   10248: 8389         	srli	a5, a5, 0x2
   1024a: ccc80813     	addi	a6, a6, -0x334
   1024e: 8ff1         	and	a5, a5, a2
   10250: 01077733     	and	a4, a4, a6
   10254: 8f5d         	or	a4, a4, a5
   10256: 663d         	lui	a2, 0xf
   10258: 00471793     	slli	a5, a4, 0x4
   1025c: 0f060613     	addi	a2, a2, 0xf0
   10260: 8311         	srli	a4, a4, 0x4
   10262: 8ff1         	and	a5, a5, a2
   10264: 8fd9         	or	a5, a5, a4
   10266: 8385         	srli	a5, a5, 0x1
   10268: cead         	beqz	a3, 0x102e2 <.L40>
   1026a: 4118         	lw	a4, 0x0(a0)
   1026c: 00d79833     	sll	a6, a5, a3
   10270: 00768613     	addi	a2, a3, 0x7
   10274: 01076733     	or	a4, a4, a6
   10278: c118         	sw	a4, 0x0(a0)
   1027a: 02000713     	li	a4, 0x20
   1027e: 00c77663     	bgeu	a4, a2, 0x1028a <.L31>
   10282: 8f15         	sub	a4, a4, a3
   10284: 00e7d7b3     	srl	a5, a5, a4
   10288: c15c         	sw	a5, 0x4(a0)

0001028a <.L31>:
   1028a: 00758513     	addi	a0, a1, 0x7
   1028e: 8082         	ret

00010290 <.L37>:
   10290: 03060613     	addi	a2, a2, 0x30
   10294: 682d         	lui	a6, 0xb
   10296: 6715         	lui	a4, 0x5
   10298: 00161793     	slli	a5, a2, 0x1
   1029c: aaa80813     	addi	a6, a6, -0x556
   102a0: 55570713     	addi	a4, a4, 0x555
   102a4: 8205         	srli	a2, a2, 0x1
   102a6: 8e79         	and	a2, a2, a4
   102a8: 0107f7b3     	and	a5, a5, a6
   102ac: 8fd1         	or	a5, a5, a2
   102ae: 6835         	lui	a6, 0xd
   102b0: 660d         	lui	a2, 0x3
   102b2: 00279713     	slli	a4, a5, 0x2
   102b6: 33360613     	addi	a2, a2, 0x333
   102ba: 8389         	srli	a5, a5, 0x2
   102bc: ccc80813     	addi	a6, a6, -0x334
   102c0: 01077733     	and	a4, a4, a6
   102c4: 8ff1         	and	a5, a5, a2
   102c6: 8fd9         	or	a5, a5, a4
   102c8: 663d         	lui	a2, 0xf
   102ca: 00479713     	slli	a4, a5, 0x4
   102ce: 0f060613     	addi	a2, a2, 0xf0
   102d2: 8391         	srli	a5, a5, 0x4
   102d4: 8f71         	and	a4, a4, a2
   102d6: 8fd9         	or	a5, a5, a4
   102d8: f285         	bnez	a3, 0x101f8 <.L22>

000102da <.L34>:
   102da: c11c         	sw	a5, 0x0(a0)
   102dc: 00858513     	addi	a0, a1, 0x8
   102e0: 8082         	ret

000102e2 <.L40>:
   102e2: c11c         	sw	a5, 0x0(a0)
   102e4: 00758513     	addi	a0, a1, 0x7
   102e8: 8082         	ret

000102ea <.L38>:
   102ea: 10060613     	addi	a2, a2, 0x100
   102ee: 682d         	lui	a6, 0xb
   102f0: 6715         	lui	a4, 0x5
   102f2: 00161793     	slli	a5, a2, 0x1
   102f6: aaa80813     	addi	a6, a6, -0x556
   102fa: 55570713     	addi	a4, a4, 0x555
   102fe: 8205         	srli	a2, a2, 0x1
   10300: 8e79         	and	a2, a2, a4
   10302: 0107f7b3     	and	a5, a5, a6
   10306: 8fd1         	or	a5, a5, a2
   10308: 6835         	lui	a6, 0xd
   1030a: 660d         	lui	a2, 0x3
   1030c: 00279713     	slli	a4, a5, 0x2
   10310: ccc80813     	addi	a6, a6, -0x334
   10314: 33360613     	addi	a2, a2, 0x333
   10318: 8389         	srli	a5, a5, 0x2
   1031a: 8ff1         	and	a5, a5, a2
   1031c: 01077733     	and	a4, a4, a6
   10320: 8f5d         	or	a4, a4, a5
   10322: 683d         	lui	a6, 0xf
   10324: 6605         	lui	a2, 0x1
   10326: 00471793     	slli	a5, a4, 0x4
   1032a: 0f080813     	addi	a6, a6, 0xf0
   1032e: 8311         	srli	a4, a4, 0x4
   10330: f0f60613     	addi	a2, a2, -0xf1
   10334: 0107f7b3     	and	a5, a5, a6
   10338: 8f71         	and	a4, a4, a2
   1033a: 8fd9         	or	a5, a5, a4
   1033c: 0786         	slli	a5, a5, 0x1
   1033e: 1ff7f793     	andi	a5, a5, 0x1ff
   10342: 0017e793     	ori	a5, a5, 0x1
   10346: e689         	bnez	a3, 0x10350 <.L27>
   10348: c11c         	sw	a5, 0x0(a0)

0001034a <.L28>:
   1034a: 00958513     	addi	a0, a1, 0x9
   1034e: 8082         	ret

00010350 <.L27>:
   10350: 4118         	lw	a4, 0x0(a0)
   10352: 00d79833     	sll	a6, a5, a3
   10356: 00968613     	addi	a2, a3, 0x9
   1035a: 01076733     	or	a4, a4, a6
   1035e: c118         	sw	a4, 0x0(a0)
   10360: 02000713     	li	a4, 0x20
   10364: fec773e3     	bgeu	a4, a2, 0x1034a <.L28>
   10368: 8f15         	sub	a4, a4, a3
   1036a: 00e7d7b3     	srl	a5, a5, a4
   1036e: c15c         	sw	a5, 0x4(a0)
   10370: bfe9         	j	0x1034a <.L28>

00010372 <gz_length>:
   10372: 1101         	addi	sp, sp, -0x20
   10374: c64e         	sw	s3, 0xc(sp)
   10376: ce06         	sw	ra, 0x1c(sp)
   10378: 10200713     	li	a4, 0x102
   1037c: 89aa         	mv	s3, a0
   1037e: 0ee60663     	beq	a2, a4, 0x1046a <.L59>
   10382: ca26         	sw	s1, 0x14(sp)
   10384: 471d         	li	a4, 0x7
   10386: ffd60493     	addi	s1, a2, -0x3
   1038a: 08977a63     	bgeu	a4, s1, 0x1041e <.L46>
   1038e: cc22         	sw	s0, 0x18(sp)
   10390: c84a         	sw	s2, 0x10(sp)
   10392: 4405         	li	s0, 0x1
   10394: 0014d793     	srli	a5, s1, 0x1
   10398: 8922         	mv	s2, s0
   1039a: 4611         	li	a2, 0x4
   1039c: 00f77e63     	bgeu	a4, a5, 0x103b8 <.L48>

000103a0 <.L47>:
   103a0: 0405         	addi	s0, s0, 0x1
   103a2: 0084d7b3     	srl	a5, s1, s0
   103a6: fef76de3     	bltu	a4, a5, 0x103a0 <.L47>
   103aa: 4705         	li	a4, 0x1
   103ac: 00871733     	sll	a4, a4, s0
   103b0: fff70913     	addi	s2, a4, -0x1
   103b4: 00241613     	slli	a2, s0, 0x2

000103b8 <.L48>:
   103b8: 963e         	add	a2, a2, a5
   103ba: 10160613     	addi	a2, a2, 0x101
   103be: 854e         	mv	a0, s3
   103c0: 3b75         	jal	0x1017c <gz_symbol>
   103c2: 00555693     	srli	a3, a0, 0x5
   103c6: 068a         	slli	a3, a3, 0x2
   103c8: 01f57713     	andi	a4, a0, 0x1f
   103cc: 0124f4b3     	and	s1, s1, s2
   103d0: 00d987b3     	add	a5, s3, a3
   103d4: 4601         	li	a2, 0x0
   103d6: eb05         	bnez	a4, 0x10406 <.L60>
   103d8: 00e496b3     	sll	a3, s1, a4
   103dc: 8ed1         	or	a3, a3, a2
   103de: c394         	sw	a3, 0x0(a5)
   103e0: 02000613     	li	a2, 0x20
   103e4: 008706b3     	add	a3, a4, s0
   103e8: 00d66a63     	bltu	a2, a3, 0x103fc <.L61>

000103ec <.L52>:
   103ec: 40f2         	lw	ra, 0x1c(sp)
   103ee: 9522         	add	a0, a0, s0
   103f0: 4462         	lw	s0, 0x18(sp)
   103f2: 44d2         	lw	s1, 0x14(sp)
   103f4: 4942         	lw	s2, 0x10(sp)
   103f6: 49b2         	lw	s3, 0xc(sp)
   103f8: 6105         	addi	sp, sp, 0x20
   103fa: 8082         	ret

000103fc <.L61>:
   103fc: 8e19         	sub	a2, a2, a4
   103fe: 00c4d4b3     	srl	s1, s1, a2
   10402: c3c4         	sw	s1, 0x4(a5)
   10404: b7e5         	j	0x103ec <.L52>

00010406 <.L60>:
   10406: 4390         	lw	a2, 0x0(a5)
   10408: 00e496b3     	sll	a3, s1, a4
   1040c: 8ed1         	or	a3, a3, a2
   1040e: c394         	sw	a3, 0x0(a5)
   10410: 02000613     	li	a2, 0x20
   10414: 008706b3     	add	a3, a4, s0
   10418: fcd67ae3     	bgeu	a2, a3, 0x103ec <.L52>
   1041c: b7c5         	j	0x103fc <.L61>

0001041e <.L46>:
   1041e: 1679         	addi	a2, a2, -0x2
   10420: 66ad         	lui	a3, 0xb
   10422: 6795         	lui	a5, 0x5
   10424: 00161713     	slli	a4, a2, 0x1
   10428: aaa68693     	addi	a3, a3, -0x556
   1042c: 55578793     	addi	a5, a5, 0x555
   10430: 8205         	srli	a2, a2, 0x1
   10432: 8e7d         	and	a2, a2, a5
   10434: 8f75         	and	a4, a4, a3
   10436: 8f51         	or	a4, a4, a2
   10438: 6635         	lui	a2, 0xd
   1043a: 00271793     	slli	a5, a4, 0x2
   1043e: ccc60613     	addi	a2, a2, -0x334
   10442: 00275693     	srli	a3, a4, 0x2
   10446: 8ff1         	and	a5, a5, a2
   10448: 0055d713     	srli	a4, a1, 0x5
   1044c: 8fd5         	or	a5, a5, a3
   1044e: 070a         	slli	a4, a4, 0x2
   10450: 01f5f693     	andi	a3, a1, 0x1f
   10454: 078e         	slli	a5, a5, 0x3
   10456: 972a         	add	a4, a4, a0
   10458: ea8d         	bnez	a3, 0x1048a <.L49>
   1045a: c31c         	sw	a5, 0x0(a4)

0001045c <.L50>:
   1045c: 40f2         	lw	ra, 0x1c(sp)
   1045e: 44d2         	lw	s1, 0x14(sp)
   10460: 49b2         	lw	s3, 0xc(sp)
   10462: 00758513     	addi	a0, a1, 0x7
   10466: 6105         	addi	sp, sp, 0x20
   10468: 8082         	ret

0001046a <.L59>:
   1046a: 0055d793     	srli	a5, a1, 0x5
   1046e: 078a         	slli	a5, a5, 0x2
   10470: 01f5f713     	andi	a4, a1, 0x1f
   10474: 97aa         	add	a5, a5, a0
   10476: eb1d         	bnez	a4, 0x104ac <.L43>
   10478: 0a300713     	li	a4, 0xa3
   1047c: c398         	sw	a4, 0x0(a5)

0001047e <.L44>:
   1047e: 00858513     	addi	a0, a1, 0x8

00010482 <.L62>:
   10482: 40f2         	lw	ra, 0x1c(sp)
   10484: 49b2         	lw	s3, 0xc(sp)
   10486: 6105         	addi	sp, sp, 0x20
   10488: 8082         	ret

0001048a <.L49>:
   1048a: 4310         	lw	a2, 0x0(a4)
   1048c: 00d79833     	sll	a6, a5, a3
   10490: 00768513     	addi	a0, a3, 0x7
   10494: 01066633     	or	a2, a2, a6
   10498: c310         	sw	a2, 0x0(a4)
   1049a: 02000613     	li	a2, 0x20
   1049e: faa67fe3     	bgeu	a2, a0, 0x1045c <.L50>
   104a2: 8e15         	sub	a2, a2, a3
   104a4: 00c7d7b3     	srl	a5, a5, a2
   104a8: c35c         	sw	a5, 0x4(a4)
   104aa: bf4d         	j	0x1045c <.L50>

000104ac <.L43>:
   104ac: 4390         	lw	a2, 0x0(a5)
   104ae: 0a300693     	li	a3, 0xa3
   104b2: 00e69533     	sll	a0, a3, a4
   104b6: 8e49         	or	a2, a2, a0
   104b8: c390         	sw	a2, 0x0(a5)
   104ba: 00870513     	addi	a0, a4, 0x8
   104be: 02000613     	li	a2, 0x20
   104c2: faa67ee3     	bgeu	a2, a0, 0x1047e <.L44>
   104c6: 8e19         	sub	a2, a2, a4
   104c8: 00c6d6b3     	srl	a3, a3, a2
   104cc: c3d4         	sw	a3, 0x4(a5)
   104ce: 00858513     	addi	a0, a1, 0x8
   104d2: bf45         	j	0x10482 <.L62>

000104d4 <gz_distance>:
   104d4: 0055d813     	srli	a6, a1, 0x5
   104d8: 167d         	addi	a2, a2, -0x1
   104da: 080a         	slli	a6, a6, 0x2
   104dc: 468d         	li	a3, 0x3
   104de: 982a         	add	a6, a6, a0
   104e0: 01f5f893     	andi	a7, a1, 0x1f
   104e4: 00165713     	srli	a4, a2, 0x1
   104e8: 0ec6f663     	bgeu	a3, a2, 0x105d4 <.L64>
   104ec: 4785         	li	a5, 0x1
   104ee: 12e6f963     	bgeu	a3, a4, 0x10620 <.L79>

000104f2 <.L65>:
   104f2: 0785         	addi	a5, a5, 0x1
   104f4: 00f65733     	srl	a4, a2, a5
   104f8: fee6ede3     	bltu	a3, a4, 0x104f2 <.L65>
   104fc: 4305         	li	t1, 0x1
   104fe: 00f31333     	sll	t1, t1, a5
   10502: 137d         	addi	t1, t1, -0x1
   10504: 00179693     	slli	a3, a5, 0x1

00010508 <.L66>:
   10508: 9736         	add	a4, a4, a3
   1050a: 6ead         	lui	t4, 0xb
   1050c: 6e15         	lui	t3, 0x5
   1050e: 00171693     	slli	a3, a4, 0x1
   10512: aaae8e93     	addi	t4, t4, -0x556
   10516: 555e0e13     	addi	t3, t3, 0x555
   1051a: 8305         	srli	a4, a4, 0x1
   1051c: 01d6f6b3     	and	a3, a3, t4
   10520: 01c77733     	and	a4, a4, t3
   10524: 8f55         	or	a4, a4, a3
   10526: 6eb5         	lui	t4, 0xd
   10528: 6e0d         	lui	t3, 0x3
   1052a: 00271693     	slli	a3, a4, 0x2
   1052e: ccce8e93     	addi	t4, t4, -0x334
   10532: 333e0e13     	addi	t3, t3, 0x333
   10536: 8309         	srli	a4, a4, 0x2
   10538: 01c77733     	and	a4, a4, t3
   1053c: 01d6f6b3     	and	a3, a3, t4
   10540: 8ed9         	or	a3, a3, a4
   10542: 6ebd         	lui	t4, 0xf
   10544: 6e05         	lui	t3, 0x1
   10546: 00469713     	slli	a4, a3, 0x4
   1054a: 0f0e8e93     	addi	t4, t4, 0xf0
   1054e: 8291         	srli	a3, a3, 0x4
   10550: f0fe0e13     	addi	t3, t3, -0xf1
   10554: 0595         	addi	a1, a1, 0x5
   10556: 01c6f6b3     	and	a3, a3, t3
   1055a: 01d77733     	and	a4, a4, t4
   1055e: 8f55         	or	a4, a4, a3
   10560: 0055d693     	srli	a3, a1, 0x5
   10564: 068a         	slli	a3, a3, 0x2
   10566: 830d         	srli	a4, a4, 0x3
   10568: 9536         	add	a0, a0, a3
   1056a: 00667633     	and	a2, a2, t1
   1056e: 8b7d         	andi	a4, a4, 0x1f
   10570: 01f5f693     	andi	a3, a1, 0x1f
   10574: 04088b63     	beqz	a7, 0x105ca <.L80>
   10578: 00082303     	lw	t1, 0x0(a6)
   1057c: 01171eb3     	sll	t4, a4, a7
   10580: 00588e13     	addi	t3, a7, 0x5
   10584: 01d36333     	or	t1, t1, t4
   10588: 00682023     	sw	t1, 0x0(a6)
   1058c: 02000313     	li	t1, 0x20
   10590: 01c37863     	bgeu	t1, t3, 0x105a0 <.L72>
   10594: 41130333     	sub	t1, t1, a7
   10598: 00675733     	srl	a4, a4, t1
   1059c: 00e82223     	sw	a4, 0x4(a6)

000105a0 <.L72>:
   105a0: 4801         	li	a6, 0x0
   105a2: e2d1         	bnez	a3, 0x10626 <.L81>

000105a4 <.L71>:
   105a4: 00d61733     	sll	a4, a2, a3
   105a8: 01076733     	or	a4, a4, a6
   105ac: c118         	sw	a4, 0x0(a0)
   105ae: 02000813     	li	a6, 0x20
   105b2: 00d78733     	add	a4, a5, a3
   105b6: 00e87763     	bgeu	a6, a4, 0x105c4 <.L73>
   105ba: 40d80833     	sub	a6, a6, a3
   105be: 01065633     	srl	a2, a2, a6
   105c2: c150         	sw	a2, 0x4(a0)

000105c4 <.L73>:
   105c4: 00b78533     	add	a0, a5, a1
   105c8: 8082         	ret

000105ca <.L80>:
   105ca: 00e82023     	sw	a4, 0x0(a6)
   105ce: 00052803     	lw	a6, 0x0(a0)
   105d2: bfc9         	j	0x105a4 <.L71>

000105d4 <.L64>:
   105d4: 66ad         	lui	a3, 0xb
   105d6: 00161793     	slli	a5, a2, 0x1
   105da: aaa68693     	addi	a3, a3, -0x556
   105de: 8ff5         	and	a5, a5, a3
   105e0: 8fd9         	or	a5, a5, a4
   105e2: 07ba         	slli	a5, a5, 0xe
   105e4: 83ad         	srli	a5, a5, 0xb
   105e6: 02088863     	beqz	a7, 0x10616 <.L82>
   105ea: 00082703     	lw	a4, 0x0(a6)
   105ee: 01179633     	sll	a2, a5, a7
   105f2: 00588693     	addi	a3, a7, 0x5
   105f6: 8f51         	or	a4, a4, a2
   105f8: 00e82023     	sw	a4, 0x0(a6)
   105fc: 02000713     	li	a4, 0x20
   10600: 00d77863     	bgeu	a4, a3, 0x10610 <.L68>
   10604: 41170733     	sub	a4, a4, a7
   10608: 00e7d7b3     	srl	a5, a5, a4
   1060c: 00f82223     	sw	a5, 0x4(a6)

00010610 <.L68>:
   10610: 00558513     	addi	a0, a1, 0x5
   10614: 8082         	ret

00010616 <.L82>:
   10616: 00f82023     	sw	a5, 0x0(a6)
   1061a: 00558513     	addi	a0, a1, 0x5
   1061e: 8082         	ret

00010620 <.L79>:
   10620: 833e         	mv	t1, a5
   10622: 4689         	li	a3, 0x2
   10624: b5d5         	j	0x10508 <.L66>

00010626 <.L81>:
   10626: 00052803     	lw	a6, 0x0(a0)
   1062a: bfad         	j	0x105a4 <.L71>

0001062c <gz_match>:
   1062c: 832a         	mv	t1, a0
   1062e: 4501         	li	a0, 0x0
   10630: 00d5eb63     	bltu	a1, a3, 0x10646 <.L85>
   10634: 8082         	ret

00010636 <.L93>:
   10636: 0505         	addi	a0, a0, 0x1
   10638: efe50793     	addi	a5, a0, -0x102
   1063c: 0585         	addi	a1, a1, 0x1
   1063e: 0605         	addi	a2, a2, 0x1
   10640: cb9d         	beqz	a5, 0x10676 <.L83>
   10642: 02d5fb63     	bgeu	a1, a3, 0x10678 <.L92>

00010646 <.L85>:
   10646: ffc67793     	andi	a5, a2, -0x4
   1064a: ffc5f713     	andi	a4, a1, -0x4
   1064e: 971a         	add	a4, a4, t1
   10650: 979a         	add	a5, a5, t1
   10652: 00072883     	lw	a7, 0x0(a4)
   10656: 439c         	lw	a5, 0x0(a5)
   10658: 00361813     	slli	a6, a2, 0x3
   1065c: 00359713     	slli	a4, a1, 0x3
   10660: 01887813     	andi	a6, a6, 0x18
   10664: 8b61         	andi	a4, a4, 0x18
   10666: 0107d7b3     	srl	a5, a5, a6
   1066a: 00e8d733     	srl	a4, a7, a4
   1066e: 8fb9         	xor	a5, a5, a4
   10670: 0ff7f793     	zext.b	a5, a5
   10674: d3e9         	beqz	a5, 0x10636 <.L93>

00010676 <.L83>:
   10676: 8082         	ret

00010678 <.L92>:
   10678: 8082         	ret

0001067a <gz_block>:
   1067a: 7179         	addi	sp, sp, -0x30
   1067c: 6705         	lui	a4, 0x1
   1067e: d422         	sw	s0, 0x28(sp)
   10680: d226         	sw	s1, 0x24(sp)
   10682: cc52         	sw	s4, 0x18(sp)
   10684: ca56         	sw	s5, 0x14(sp)
   10686: d606         	sw	ra, 0x2c(sp)
   10688: 84b6         	mv	s1, a3
   1068a: 8a2a         	mv	s4, a0
   1068c: 8aae         	mv	s5, a1
   1068e: 8432         	mv	s0, a2
   10690: 87b6         	mv	a5, a3
   10692: 9736         	add	a4, a4, a3

00010694 <.L95>:
   10694: 0007a023     	sw	zero, 0x0(a5)
   10698: 0791         	addi	a5, a5, 0x4
   1069a: fef71de3     	bne	a4, a5, 0x10694 <.L95>
   1069e: 441c         	lw	a5, 0x8(s0)
   106a0: 00030737     	lui	a4, 0x30
   106a4: 8fd9         	or	a5, a5, a4
   106a6: c41c         	sw	a5, 0x8(s0)
   106a8: 140a8b63     	beqz	s5, 0x107fe <.L106>
   106ac: d04a         	sw	s2, 0x20(sp)
   106ae: ce4e         	sw	s3, 0x1c(sp)
   106b0: c85a         	sw	s6, 0x10(sp)
   106b2: c65e         	sw	s7, 0xc(sp)
   106b4: c462         	sw	s8, 0x8(sp)
   106b6: 05300593     	li	a1, 0x53
   106ba: 4981         	li	s3, 0x0
   106bc: 4909         	li	s2, 0x2

000106be <.L102>:
   106be: ffc9f893     	andi	a7, s3, -0x4
   106c2: 00399813     	slli	a6, s3, 0x3
   106c6: 00298713     	addi	a4, s3, 0x2
   106ca: 98d2         	add	a7, a7, s4
   106cc: 01887813     	andi	a6, a6, 0x18
   106d0: 00198b93     	addi	s7, s3, 0x1
   106d4: 07577463     	bgeu	a4, s5, 0x1073c <.L97>
   106d8: 0008a603     	lw	a2, 0x0(a7)
   106dc: ffcbf793     	andi	a5, s7, -0x4
   106e0: ffc77693     	andi	a3, a4, -0x4
   106e4: 97d2         	add	a5, a5, s4
   106e6: 4388         	lw	a0, 0x0(a5)
   106e8: 96d2         	add	a3, a3, s4
   106ea: 01065633     	srl	a2, a2, a6
   106ee: 429c         	lw	a5, 0x0(a3)
   106f0: 0ff67613     	zext.b	a2, a2
   106f4: 003b9313     	slli	t1, s7, 0x3
   106f8: 00661693     	slli	a3, a2, 0x6
   106fc: 070e         	slli	a4, a4, 0x3
   106fe: 01837313     	andi	t1, t1, 0x18
   10702: 8b61         	andi	a4, a4, 0x18
   10704: 8e91         	sub	a3, a3, a2
   10706: 00655533     	srl	a0, a0, t1
   1070a: 068a         	slli	a3, a3, 0x2
   1070c: 00e7d7b3     	srl	a5, a5, a4
   10710: 0ff57513     	zext.b	a0, a0
   10714: 40c68733     	sub	a4, a3, a2
   10718: 0ff7f793     	zext.b	a5, a5
   1071c: 00551693     	slli	a3, a0, 0x5
   10720: 97ba         	add	a5, a5, a4
   10722: 40a68733     	sub	a4, a3, a0
   10726: 97ba         	add	a5, a5, a4
   10728: 3ff7f793     	andi	a5, a5, 0x3ff
   1072c: 078a         	slli	a5, a5, 0x2
   1072e: 97a6         	add	a5, a5, s1
   10730: 0007ac03     	lw	s8, 0x0(a5)
   10734: 0177a023     	sw	s7, 0x0(a5)
   10738: 040c1563     	bnez	s8, 0x10782 <.L118>

0001073c <.L97>:
   1073c: 0008a603     	lw	a2, 0x0(a7)
   10740: 8522         	mv	a0, s0
   10742: 89de         	mv	s3, s7
   10744: 01065633     	srl	a2, a2, a6
   10748: 0ff67613     	zext.b	a2, a2
   1074c: 3c05         	jal	0x1017c <gz_symbol>
   1074e: 85aa         	mv	a1, a0
   10750: f759e7e3     	bltu	s3, s5, 0x106be <.L102>

00010754 <.L120>:
   10754: 01f5f713     	andi	a4, a1, 0x1f
   10758: 0055d793     	srli	a5, a1, 0x5
   1075c: 00758513     	addi	a0, a1, 0x7
   10760: e749         	bnez	a4, 0x107ea <.L103>
   10762: 078a         	slli	a5, a5, 0x2
   10764: 97a2         	add	a5, a5, s0
   10766: 0007a023     	sw	zero, 0x0(a5)

0001076a <.L117>:
   1076a: 50b2         	lw	ra, 0x2c(sp)
   1076c: 5422         	lw	s0, 0x28(sp)
   1076e: 5902         	lw	s2, 0x20(sp)
   10770: 49f2         	lw	s3, 0x1c(sp)
   10772: 4b42         	lw	s6, 0x10(sp)
   10774: 4bb2         	lw	s7, 0xc(sp)
   10776: 4c22         	lw	s8, 0x8(sp)
   10778: 5492         	lw	s1, 0x24(sp)
   1077a: 4a62         	lw	s4, 0x18(sp)
   1077c: 4ad2         	lw	s5, 0x14(sp)
   1077e: 6145         	addi	sp, sp, 0x30
   10780: 8082         	ret

00010782 <.L118>:
   10782: fffc0313     	addi	t1, s8, -0x1
   10786: fb59fbe3     	bgeu	s3, s5, 0x1073c <.L97>
   1078a: 864e         	mv	a2, s3
   1078c: 4b01         	li	s6, 0x0
   1078e: a809         	j	0x107a0 <.L99>

00010790 <.L119>:
   10790: 0b05         	addi	s6, s6, 0x1
   10792: efeb0793     	addi	a5, s6, -0x102
   10796: 0605         	addi	a2, a2, 0x1
   10798: 0305         	addi	t1, t1, 0x1
   1079a: cb8d         	beqz	a5, 0x107cc <.L98>
   1079c: 03567863     	bgeu	a2, s5, 0x107cc <.L98>

000107a0 <.L99>:
   107a0: ffc67793     	andi	a5, a2, -0x4
   107a4: ffc37713     	andi	a4, t1, -0x4
   107a8: 9752         	add	a4, a4, s4
   107aa: 97d2         	add	a5, a5, s4
   107ac: 4308         	lw	a0, 0x0(a4)
   107ae: 439c         	lw	a5, 0x0(a5)
   107b0: 00361693     	slli	a3, a2, 0x3
   107b4: 00331713     	slli	a4, t1, 0x3
   107b8: 8ae1         	andi	a3, a3, 0x18
   107ba: 8b61         	andi	a4, a4, 0x18
   107bc: 00d7d7b3     	srl	a5, a5, a3
   107c0: 00e55733     	srl	a4, a0, a4
   107c4: 8fb9         	xor	a5, a5, a4
   107c6: 0ff7f793     	zext.b	a5, a5
   107ca: d3f9         	beqz	a5, 0x10790 <.L119>

000107cc <.L98>:
   107cc: f76978e3     	bgeu	s2, s6, 0x1073c <.L97>
   107d0: 865a         	mv	a2, s6
   107d2: 8522         	mv	a0, s0
   107d4: 3e79         	jal	0x10372 <gz_length>
   107d6: 85aa         	mv	a1, a0
   107d8: 418b8633     	sub	a2, s7, s8
   107dc: 8522         	mv	a0, s0
   107de: 39dd         	jal	0x104d4 <gz_distance>
   107e0: 99da         	add	s3, s3, s6
   107e2: 85aa         	mv	a1, a0
   107e4: ed59ede3     	bltu	s3, s5, 0x106be <.L102>
   107e8: b7b5         	j	0x10754 <.L120>

000107ea <.L103>:
   107ea: 071d         	addi	a4, a4, 0x7
   107ec: 02000693     	li	a3, 0x20
   107f0: f6e6fde3     	bgeu	a3, a4, 0x1076a <.L117>
   107f4: 078a         	slli	a5, a5, 0x2
   107f6: 943e         	add	s0, s0, a5
   107f8: 00042223     	sw	zero, 0x4(s0)
   107fc: b7bd         	j	0x1076a <.L117>

000107fe <.L106>:
   107fe: 50b2         	lw	ra, 0x2c(sp)
   10800: 5422         	lw	s0, 0x28(sp)
   10802: 5492         	lw	s1, 0x24(sp)
   10804: 4a62         	lw	s4, 0x18(sp)
   10806: 4ad2         	lw	s5, 0x14(sp)
   10808: 05a00513     	li	a0, 0x5a
   1080c: 6145         	addi	sp, sp, 0x30
   1080e: 8082         	ret

00010810 <gz_encode>:
   10810: 6785         	lui	a5, 0x1
   10812: 00b7f463     	bgeu	a5, a1, 0x1081a <.L147>
   10816: 4501         	li	a0, 0x0
   10818: 8082         	ret

0001081a <.L147>:
   1081a: 1101         	addi	sp, sp, -0x20
   1081c: 00089737     	lui	a4, 0x89
   10820: 67c1         	lui	a5, 0x10
   10822: cc22         	sw	s0, 0x18(sp)
   10824: ca26         	sw	s1, 0x14(sp)
   10826: c84a         	sw	s2, 0x10(sp)
   10828: c64e         	sw	s3, 0xc(sp)
   1082a: ce06         	sw	ra, 0x1c(sp)
   1082c: b1f70713     	addi	a4, a4, -0x4e1
   10830: f0078793     	addi	a5, a5, -0x100
   10834: c218         	sw	a4, 0x0(a2)
   10836: 00062223     	sw	zero, 0x4(a2)
   1083a: c61c         	sw	a5, 0x8(a2)
   1083c: 8936         	mv	s2, a3
   1083e: 842e         	mv	s0, a1
   10840: 84b2         	mv	s1, a2
   10842: 89aa         	mv	s3, a0
   10844: 3d1d         	jal	0x1067a <gz_block>
   10846: 00750813     	addi	a6, a0, 0x7
   1084a: edb88737     	lui	a4, 0xedb88
   1084e: 864a         	mv	a2, s2
   10850: ff887513     	andi	a0, a6, -0x8
   10854: 32070713     	addi	a4, a4, 0x320
   10858: 4681         	li	a3, 0x0
   1085a: 10000593     	li	a1, 0x100

0001085e <.L123>:
   1085e: 0016f793     	andi	a5, a3, 0x1
   10862: 40f007b3     	neg	a5, a5
   10866: 0016d893     	srli	a7, a3, 0x1
   1086a: 8ff9         	and	a5, a5, a4
   1086c: 0117c7b3     	xor	a5, a5, a7
   10870: 0017f893     	andi	a7, a5, 0x1
   10874: 411008b3     	neg	a7, a7
   10878: 00e8f8b3     	and	a7, a7, a4
   1087c: 8385         	srli	a5, a5, 0x1
   1087e: 0117c7b3     	xor	a5, a5, a7
   10882: 0017f893     	andi	a7, a5, 0x1
   10886: 411008b3     	neg	a7, a7
   1088a: 00e8f8b3     	and	a7, a7, a4
   1088e: 8385         	srli	a5, a5, 0x1
   10890: 0117c7b3     	xor	a5, a5, a7
   10894: 0017f893     	andi	a7, a5, 0x1
   10898: 411008b3     	neg	a7, a7
   1089c: 00e8f8b3     	and	a7, a7, a4
   108a0: 8385         	srli	a5, a5, 0x1
   108a2: 0117c7b3     	xor	a5, a5, a7
   108a6: 0017f893     	andi	a7, a5, 0x1
   108aa: 411008b3     	neg	a7, a7
   108ae: 00e8f8b3     	and	a7, a7, a4
   108b2: 8385         	srli	a5, a5, 0x1
   108b4: 0117c7b3     	xor	a5, a5, a7
   108b8: 0017f893     	andi	a7, a5, 0x1
   108bc: 411008b3     	neg	a7, a7
   108c0: 00e8f8b3     	and	a7, a7, a4
   108c4: 8385         	srli	a5, a5, 0x1
   108c6: 0117c7b3     	xor	a5, a5, a7
   108ca: 0017f893     	andi	a7, a5, 0x1
   108ce: 411008b3     	neg	a7, a7
   108d2: 00e8f8b3     	and	a7, a7, a4
   108d6: 8385         	srli	a5, a5, 0x1
   108d8: 0117c7b3     	xor	a5, a5, a7
   108dc: 0017f893     	andi	a7, a5, 0x1
   108e0: 411008b3     	neg	a7, a7
   108e4: 00e8f8b3     	and	a7, a7, a4
   108e8: 8385         	srli	a5, a5, 0x1
   108ea: 0117c7b3     	xor	a5, a5, a7
   108ee: c21c         	sw	a5, 0x0(a2)
   108f0: 0685         	addi	a3, a3, 0x1
   108f2: 0611         	addi	a2, a2, 0x4
   108f4: f6b695e3     	bne	a3, a1, 0x1085e <.L123>
   108f8: 577d         	li	a4, -0x1
   108fa: 4681         	li	a3, 0x0
   108fc: 4781         	li	a5, 0x0
   108fe: 4581         	li	a1, 0x0
   10900: c81d         	beqz	s0, 0x10936 <.L125>

00010902 <.L124>:
   10902: ffc6f793     	andi	a5, a3, -0x4
   10906: 97ce         	add	a5, a5, s3
   10908: 439c         	lw	a5, 0x0(a5)
   1090a: 00369613     	slli	a2, a3, 0x3
   1090e: 8a61         	andi	a2, a2, 0x18
   10910: 00c7d7b3     	srl	a5, a5, a2
   10914: 8fb9         	xor	a5, a5, a4
   10916: 0ff7f793     	zext.b	a5, a5
   1091a: 078a         	slli	a5, a5, 0x2
   1091c: 97ca         	add	a5, a5, s2
   1091e: 439c         	lw	a5, 0x0(a5)
   10920: 8321         	srli	a4, a4, 0x8
   10922: 0685         	addi	a3, a3, 0x1
   10924: 8f3d         	xor	a4, a4, a5
   10926: fcd41ee3     	bne	s0, a3, 0x10902 <.L124>
   1092a: fff74793     	not	a5, a4
   1092e: 01079593     	slli	a1, a5, 0x10
   10932: 81c1         	srli	a1, a1, 0x10
   10934: 83c1         	srli	a5, a5, 0x10

00010936 <.L125>:
   10936: 00555693     	srli	a3, a0, 0x5
   1093a: 068a         	slli	a3, a3, 0x2
   1093c: 01050613     	addi	a2, a0, 0x10
   10940: 01887813     	andi	a6, a6, 0x18
   10944: 96a6         	add	a3, a3, s1
   10946: 00565713     	srli	a4, a2, 0x5
   1094a: 02081c63     	bnez	a6, 0x10982 <.L127>
   1094e: 070a         	slli	a4, a4, 0x2
   10950: c28c         	sw	a1, 0x0(a3)
   10952: 9726         	add	a4, a4, s1
   10954: 4310         	lw	a2, 0x0(a4)
   10956: 02050693     	addi	a3, a0, 0x20
   1095a: 01079593     	slli	a1, a5, 0x10
   1095e: 0056d793     	srli	a5, a3, 0x5
   10962: 078a         	slli	a5, a5, 0x2
   10964: 00b666b3     	or	a3, a2, a1
   10968: c314         	sw	a3, 0x0(a4)
   1096a: 97a6         	add	a5, a5, s1
   1096c: c380         	sw	s0, 0x0(a5)

0001096e <.L128>:
   1096e: 40f2         	lw	ra, 0x1c(sp)
   10970: 4462         	lw	s0, 0x18(sp)
   10972: 04050513     	addi	a0, a0, 0x40
   10976: 44d2         	lw	s1, 0x14(sp)
   10978: 4942         	lw	s2, 0x10(sp)
   1097a: 49b2         	lw	s3, 0xc(sp)
   1097c: 810d         	srli	a0, a0, 0x3
   1097e: 6105         	addi	sp, sp, 0x20
   10980: 8082         	ret

00010982 <.L127>:
   10982: 0006a303     	lw	t1, 0x0(a3)
   10986: 01059e33     	sll	t3, a1, a6
   1098a: 01080893     	addi	a7, a6, 0x10
   1098e: 01c36333     	or	t1, t1, t3
   10992: 0066a023     	sw	t1, 0x0(a3)
   10996: 02000313     	li	t1, 0x20
   1099a: 01137463     	bgeu	t1, a7, 0x109a2 <.L129>
   1099e: 81a1         	srli	a1, a1, 0x8
   109a0: c2cc         	sw	a1, 0x4(a3)

000109a2 <.L129>:
   109a2: 070a         	slli	a4, a4, 0x2
   109a4: 8a7d         	andi	a2, a2, 0x1f
   109a6: 00e486b3     	add	a3, s1, a4
   109aa: e231         	bnez	a2, 0x109ee <.L130>
   109ac: 02050713     	addi	a4, a0, 0x20
   109b0: 8315         	srli	a4, a4, 0x5
   109b2: 070a         	slli	a4, a4, 0x2
   109b4: c29c         	sw	a5, 0x0(a3)
   109b6: 00e487b3     	add	a5, s1, a4
   109ba: 4394         	lw	a3, 0x0(a5)
   109bc: 010415b3     	sll	a1, s0, a6
   109c0: 03050713     	addi	a4, a0, 0x30
   109c4: 8ecd         	or	a3, a3, a1
   109c6: c394         	sw	a3, 0x0(a5)
   109c8: 02000693     	li	a3, 0x20
   109cc: 8315         	srli	a4, a4, 0x5
   109ce: 0116fa63     	bgeu	a3, a7, 0x109e2 <.L132>

000109d2 <.L131>:
   109d2: 02000693     	li	a3, 0x20
   109d6: 410686b3     	sub	a3, a3, a6
   109da: 00d45433     	srl	s0, s0, a3
   109de: c3c0         	sw	s0, 0x4(a5)

000109e0 <.L135>:
   109e0: ea21         	bnez	a2, 0x10a30 <.L136>

000109e2 <.L132>:
   109e2: 00271793     	slli	a5, a4, 0x2
   109e6: 97a6         	add	a5, a5, s1
   109e8: 0007a023     	sw	zero, 0x0(a5)
   109ec: b749         	j	0x1096e <.L128>

000109ee <.L130>:
   109ee: 4298         	lw	a4, 0x0(a3)
   109f0: 00c795b3     	sll	a1, a5, a2
   109f4: 0641         	addi	a2, a2, 0x10
   109f6: 8f4d         	or	a4, a4, a1
   109f8: c298         	sw	a4, 0x0(a3)
   109fa: 02000713     	li	a4, 0x20
   109fe: 04c77563     	bgeu	a4, a2, 0x10a48 <.L148>
   10a02: 02050713     	addi	a4, a0, 0x20
   10a06: 8315         	srli	a4, a4, 0x5
   10a08: 83a1         	srli	a5, a5, 0x8
   10a0a: 070a         	slli	a4, a4, 0x2
   10a0c: 03050613     	addi	a2, a0, 0x30
   10a10: c2dc         	sw	a5, 0x4(a3)
   10a12: 00e487b3     	add	a5, s1, a4
   10a16: 00565713     	srli	a4, a2, 0x5
   10a1a: 8a7d         	andi	a2, a2, 0x1f

00010a1c <.L134>:
   10a1c: 4394         	lw	a3, 0x0(a5)
   10a1e: 010415b3     	sll	a1, s0, a6
   10a22: 02000313     	li	t1, 0x20
   10a26: 8ecd         	or	a3, a3, a1
   10a28: c394         	sw	a3, 0x0(a5)
   10a2a: fb1364e3     	bltu	t1, a7, 0x109d2 <.L131>
   10a2e: bf4d         	j	0x109e0 <.L135>

00010a30 <.L136>:
   10a30: 01060793     	addi	a5, a2, 0x10
   10a34: 02000693     	li	a3, 0x20
   10a38: f2f6fbe3     	bgeu	a3, a5, 0x1096e <.L128>
   10a3c: 00271793     	slli	a5, a4, 0x2
   10a40: 94be         	add	s1, s1, a5
   10a42: 0004a223     	sw	zero, 0x4(s1)
   10a46: b725         	j	0x1096e <.L128>

00010a48 <.L148>:
   10a48: 00e507b3     	add	a5, a0, a4
   10a4c: 8395         	srli	a5, a5, 0x5
   10a4e: 00279713     	slli	a4, a5, 0x2
   10a52: 03050613     	addi	a2, a0, 0x30
   10a56: 00e487b3     	add	a5, s1, a4
   10a5a: 00565713     	srli	a4, a2, 0x5
   10a5e: 8a7d         	andi	a2, a2, 0x1f
   10a60: bf75         	j	0x10a1c <.L134>

00010a62 <gz_get>:
   10a62: 0055d793     	srli	a5, a1, 0x5
   10a66: 078a         	slli	a5, a5, 0x2
   10a68: 97aa         	add	a5, a5, a0
   10a6a: 4388         	lw	a0, 0x0(a5)
   10a6c: 89fd         	andi	a1, a1, 0x1f
   10a6e: 00c586b3     	add	a3, a1, a2
   10a72: 02000713     	li	a4, 0x20
   10a76: 00b55533     	srl	a0, a0, a1
   10a7a: 00d77763     	bgeu	a4, a3, 0x10a88 <.L150>
   10a7e: 43dc         	lw	a5, 0x4(a5)
   10a80: 8f0d         	sub	a4, a4, a1
   10a82: 00e797b3     	sll	a5, a5, a4
   10a86: 8d5d         	or	a0, a0, a5

00010a88 <.L150>:
   10a88: 4785         	li	a5, 0x1
   10a8a: 00c797b3     	sll	a5, a5, a2
   10a8e: 17fd         	addi	a5, a5, -0x1
   10a90: 8d7d         	and	a0, a0, a5
   10a92: 8082         	ret

00010a94 <gz_read_length>:
   10a94: 11d00793     	li	a5, 0x11d
   10a98: 04f60d63     	beq	a2, a5, 0x10af2 <.L155>
   10a9c: 10800793     	li	a5, 0x108
   10aa0: 04c7f663     	bgeu	a5, a2, 0x10aec <.L156>
   10aa4: 0055d793     	srli	a5, a1, 0x5
   10aa8: 078a         	slli	a5, a5, 0x2
   10aaa: eff60613     	addi	a2, a2, -0x101
   10aae: 953e         	add	a0, a0, a5
   10ab0: 4118         	lw	a4, 0x0(a0)
   10ab2: 00265793     	srli	a5, a2, 0x2
   10ab6: 89fd         	andi	a1, a1, 0x1f
   10ab8: 17fd         	addi	a5, a5, -0x1
   10aba: 8a0d         	andi	a2, a2, 0x3
   10abc: 0611         	addi	a2, a2, 0x4
   10abe: 00b78833     	add	a6, a5, a1
   10ac2: 02000693     	li	a3, 0x20
   10ac6: 00b75733     	srl	a4, a4, a1
   10aca: 00f61633     	sll	a2, a2, a5
   10ace: 0106f763     	bgeu	a3, a6, 0x10adc <.L154>
   10ad2: 4148         	lw	a0, 0x4(a0)
   10ad4: 8e8d         	sub	a3, a3, a1
   10ad6: 00d516b3     	sll	a3, a0, a3
   10ada: 8f55         	or	a4, a4, a3

00010adc <.L154>:
   10adc: 4505         	li	a0, 0x1
   10ade: 00f51533     	sll	a0, a0, a5
   10ae2: 157d         	addi	a0, a0, -0x1
   10ae4: 060d         	addi	a2, a2, 0x3
   10ae6: 8d79         	and	a0, a0, a4
   10ae8: 9532         	add	a0, a0, a2
   10aea: 8082         	ret

00010aec <.L156>:
   10aec: f0260513     	addi	a0, a2, -0xfe
   10af0: 8082         	ret

00010af2 <.L155>:
   10af2: 10200513     	li	a0, 0x102
   10af6: 8082         	ret

00010af8 <gz_unpack>:
   10af8: 7179         	addi	sp, sp, -0x30
   10afa: 6fad         	lui	t6, 0xb
   10afc: 6f15         	lui	t5, 0x5
   10afe: 6eb5         	lui	t4, 0xd
   10b00: 6e0d         	lui	t3, 0x3
   10b02: 633d         	lui	t1, 0xf
   10b04: 6885         	lui	a7, 0x1
   10b06: d622         	sw	s0, 0x2c(sp)
   10b08: d426         	sw	s1, 0x28(sp)
   10b0a: d24a         	sw	s2, 0x24(sp)
   10b0c: d04e         	sw	s3, 0x20(sp)
   10b0e: ce52         	sw	s4, 0x1c(sp)
   10b10: cc56         	sw	s5, 0x18(sp)
   10b12: aaaf8f93     	addi	t6, t6, -0x556
   10b16: 555f0f13     	addi	t5, t5, 0x555
   10b1a: ccce8e93     	addi	t4, t4, -0x334
   10b1e: 333e0e13     	addi	t3, t3, 0x333
   10b22: 0f030313     	addi	t1, t1, 0xf0
   10b26: f0f88893     	addi	a7, a7, -0xf1
   10b2a: 4701         	li	a4, 0x0
   10b2c: 05300913     	li	s2, 0x53
   10b30: 02000813     	li	a6, 0x20
   10b34: 05f00293     	li	t0, 0x5f
   10b38: 11f00493     	li	s1, 0x11f
   10b3c: 11d00393     	li	t2, 0x11d
   10b40: 10000413     	li	s0, 0x100

00010b44 <.L158>:
   10b44: 22b97363     	bgeu	s2, a1, 0x10d6a <.L171>

00010b48 <.L174>:
   10b48: 00595993     	srli	s3, s2, 0x5
   10b4c: 098a         	slli	s3, s3, 0x2
   10b4e: 99aa         	add	s3, s3, a0
   10b50: 0009a783     	lw	a5, 0x0(s3)
   10b54: 01f97a13     	andi	s4, s2, 0x1f
   10b58: 009a0a93     	addi	s5, s4, 0x9
   10b5c: 0147d7b3     	srl	a5, a5, s4
   10b60: 01587a63     	bgeu	a6, s5, 0x10b74 <.L159>
   10b64: 0049a983     	lw	s3, 0x4(s3)
   10b68: 41480a33     	sub	s4, a6, s4
   10b6c: 014999b3     	sll	s3, s3, s4
   10b70: 0137e7b3     	or	a5, a5, s3

00010b74 <.L159>:
   10b74: 1ff7f793     	andi	a5, a5, 0x1ff
   10b78: 00179993     	slli	s3, a5, 0x1
   10b7c: 8385         	srli	a5, a5, 0x1
   10b7e: 01e7f7b3     	and	a5, a5, t5
   10b82: 01f9f9b3     	and	s3, s3, t6
   10b86: 00f9e9b3     	or	s3, s3, a5
   10b8a: 00299793     	slli	a5, s3, 0x2
   10b8e: 0029d993     	srli	s3, s3, 0x2
   10b92: 01c9f9b3     	and	s3, s3, t3
   10b96: 01d7f7b3     	and	a5, a5, t4
   10b9a: 0137e7b3     	or	a5, a5, s3
   10b9e: 00479993     	slli	s3, a5, 0x4
   10ba2: 8391         	srli	a5, a5, 0x4
   10ba4: 0117f7b3     	and	a5, a5, a7
   10ba8: 0069f9b3     	and	s3, s3, t1
   10bac: 00f9e9b3     	or	s3, s3, a5
   10bb0: 00899793     	slli	a5, s3, 0x8
   10bb4: 07c2         	slli	a5, a5, 0x10
   10bb6: 0089d993     	srli	s3, s3, 0x8
   10bba: 83c1         	srli	a5, a5, 0x10
   10bbc: 0137e7b3     	or	a5, a5, s3
   10bc0: 0077d993     	srli	s3, a5, 0x7
   10bc4: 1732ea63     	bltu	t0, s3, 0x10d38 <.L160>
   10bc8: 0097d993     	srli	s3, a5, 0x9
   10bcc: 10098793     	addi	a5, s3, 0x100
   10bd0: 1c878463     	beq	a5, s0, 0x10d98 <.L192>
   10bd4: ca5a         	sw	s6, 0x14(sp)
   10bd6: c85e         	sw	s7, 0x10(sp)
   10bd8: 10800a13     	li	s4, 0x108
   10bdc: 091d         	addi	s2, s2, 0x7
   10bde: 0989         	addi	s3, s3, 0x2
   10be0: 06fa7263     	bgeu	s4, a5, 0x10c44 <.L168>

00010be4 <.L169>:
   10be4: 00595993     	srli	s3, s2, 0x5
   10be8: 098a         	slli	s3, s3, 0x2
   10bea: c662         	sw	s8, 0xc(sp)
   10bec: c466         	sw	s9, 0x8(sp)
   10bee: eff78793     	addi	a5, a5, -0x101
   10bf2: 99aa         	add	s3, s3, a0
   10bf4: 0027da13     	srli	s4, a5, 0x2
   10bf8: 0009aa83     	lw	s5, 0x0(s3)
   10bfc: 01f97b93     	andi	s7, s2, 0x1f
   10c00: fffa0b13     	addi	s6, s4, -0x1
   10c04: 8b8d         	andi	a5, a5, 0x3
   10c06: 0791         	addi	a5, a5, 0x4
   10c08: 017b0cb3     	add	s9, s6, s7
   10c0c: 02000c13     	li	s8, 0x20
   10c10: 017adab3     	srl	s5, s5, s7
   10c14: 016797b3     	sll	a5, a5, s6
   10c18: 019c7a63     	bgeu	s8, s9, 0x10c2c <.L175>
   10c1c: 0049a983     	lw	s3, 0x4(s3)
   10c20: 417c0c33     	sub	s8, s8, s7
   10c24: 018999b3     	sll	s3, s3, s8
   10c28: 013aeab3     	or	s5, s5, s3

00010c2c <.L175>:
   10c2c: 4985         	li	s3, 0x1
   10c2e: 016999b3     	sll	s3, s3, s6
   10c32: 19fd         	addi	s3, s3, -0x1
   10c34: 4c32         	lw	s8, 0xc(sp)
   10c36: 4ca2         	lw	s9, 0x8(sp)
   10c38: 078d         	addi	a5, a5, 0x3
   10c3a: 197d         	addi	s2, s2, -0x1
   10c3c: 0159f9b3     	and	s3, s3, s5
   10c40: 9952         	add	s2, s2, s4
   10c42: 99be         	add	s3, s3, a5

00010c44 <.L168>:
   10c44: 00595a13     	srli	s4, s2, 0x5
   10c48: 0a0a         	slli	s4, s4, 0x2
   10c4a: 9a2a         	add	s4, s4, a0
   10c4c: 000a2783     	lw	a5, 0x0(s4)
   10c50: 01f97b13     	andi	s6, s2, 0x1f
   10c54: 005b0b93     	addi	s7, s6, 0x5
   10c58: 02000a93     	li	s5, 0x20
   10c5c: 0167d7b3     	srl	a5, a5, s6
   10c60: 157aef63     	bltu	s5, s7, 0x10dbe <.L193>

00010c64 <.L176>:
   10c64: 8bfd         	andi	a5, a5, 0x1f
   10c66: 00179a13     	slli	s4, a5, 0x1
   10c6a: 8385         	srli	a5, a5, 0x1
   10c6c: 02aa7a13     	andi	s4, s4, 0x2a
   10c70: 8b95         	andi	a5, a5, 0x5
   10c72: 00fa67b3     	or	a5, s4, a5
   10c76: 00279a13     	slli	s4, a5, 0x2
   10c7a: 8389         	srli	a5, a5, 0x2
   10c7c: 08ca7a13     	andi	s4, s4, 0x8c
   10c80: 8b8d         	andi	a5, a5, 0x3
   10c82: 00fa67b3     	or	a5, s4, a5
   10c86: 00479a13     	slli	s4, a5, 0x4
   10c8a: 0f0a7a13     	andi	s4, s4, 0xf0
   10c8e: 8391         	srli	a5, a5, 0x4
   10c90: 00fa6a33     	or	s4, s4, a5
   10c94: 003a5793     	srli	a5, s4, 0x3
   10c98: 4af5         	li	s5, 0x1d
   10c9a: 0a22         	slli	s4, s4, 0x8
   10c9c: 18fae463     	bltu	s5, a5, 0x10e24 <.L189>
   10ca0: c662         	sw	s8, 0xc(sp)
   10ca2: c466         	sw	s9, 0x8(sp)
   10ca4: c26a         	sw	s10, 0x4(sp)
   10ca6: 4a8d         	li	s5, 0x3
   10ca8: 0915         	addi	s2, s2, 0x5
   10caa: 00178b13     	addi	s6, a5, 0x1
   10cae: 12fae163     	bltu	s5, a5, 0x10dd0 <.L194>

00010cb2 <.L178>:
   10cb2: 40e687b3     	sub	a5, a3, a4
   10cb6: 1737ea63     	bltu	a5, s3, 0x10e2a <.L191>
   10cba: 17676863     	bltu	a4, s6, 0x10e2a <.L191>
   10cbe: 41670a33     	sub	s4, a4, s6
   10cc2: 00371a93     	slli	s5, a4, 0x3
   10cc6: 974e         	add	a4, a4, s3
   10cc8: 41670b33     	sub	s6, a4, s6
   10ccc: 02000b93     	li	s7, 0x20
   10cd0: a039         	j	0x10cde <.L182>

00010cd2 <.L196>:
   10cd2: 0137a023     	sw	s3, 0x0(a5)

00010cd6 <.L181>:
   10cd6: 0a05         	addi	s4, s4, 0x1
   10cd8: 0aa1         	addi	s5, s5, 0x8
   10cda: 056a0963     	beq	s4, s6, 0x10d2c <.L195>

00010cde <.L182>:
   10cde: ffca7793     	andi	a5, s4, -0x4
   10ce2: 97b2         	add	a5, a5, a2
   10ce4: 0007a983     	lw	s3, 0x0(a5)
   10ce8: 003a1c13     	slli	s8, s4, 0x3
   10cec: 018c7c13     	andi	s8, s8, 0x18
   10cf0: 0189d9b3     	srl	s3, s3, s8
   10cf4: 005ad793     	srli	a5, s5, 0x5
   10cf8: 01fafc13     	andi	s8, s5, 0x1f
   10cfc: 078a         	slli	a5, a5, 0x2
   10cfe: 0ff9f993     	zext.b	s3, s3
   10d02: 008c0c93     	addi	s9, s8, 0x8
   10d06: 01899d33     	sll	s10, s3, s8
   10d0a: 97b2         	add	a5, a5, a2
   10d0c: fc0c03e3     	beqz	s8, 0x10cd2 <.L196>
   10d10: 0007a983     	lw	s3, 0x0(a5)
   10d14: 01a9e9b3     	or	s3, s3, s10
   10d18: 0137a023     	sw	s3, 0x0(a5)
   10d1c: fb9bfde3     	bgeu	s7, s9, 0x10cd6 <.L181>
   10d20: 0007a223     	sw	zero, 0x4(a5)
   10d24: 0a05         	addi	s4, s4, 0x1
   10d26: 0aa1         	addi	s5, s5, 0x8
   10d28: fb6a1be3     	bne	s4, s6, 0x10cde <.L182>

00010d2c <.L195>:
   10d2c: 4b52         	lw	s6, 0x14(sp)
   10d2e: 4bc2         	lw	s7, 0x10(sp)
   10d30: 4c32         	lw	s8, 0xc(sp)
   10d32: 4ca2         	lw	s9, 0x8(sp)
   10d34: 4d12         	lw	s10, 0x4(sp)
   10d36: b539         	j	0x10b44 <.L158>

00010d38 <.L160>:
   10d38: fa098a13     	addi	s4, s3, -0x60
   10d3c: 0f44ed63     	bltu	s1, s4, 0x10e36 <.L163>
   10d40: 83a1         	srli	a5, a5, 0x8
   10d42: fd078993     	addi	s3, a5, -0x30
   10d46: 0921         	addi	s2, s2, 0x8

00010d48 <.L164>:
   10d48: 02d77163     	bgeu	a4, a3, 0x10d6a <.L171>
   10d4c: 00371a13     	slli	s4, a4, 0x3
   10d50: 005a5793     	srli	a5, s4, 0x5
   10d54: 078a         	slli	a5, a5, 0x2
   10d56: 01fa7a13     	andi	s4, s4, 0x1f
   10d5a: 97b2         	add	a5, a5, a2
   10d5c: 020a1063     	bnez	s4, 0x10d7c <.L172>
   10d60: 0137a023     	sw	s3, 0x0(a5)

00010d64 <.L173>:
   10d64: 0705         	addi	a4, a4, 0x1
   10d66: deb961e3     	bltu	s2, a1, 0x10b48 <.L174>

00010d6a <.L171>:
   10d6a: 5432         	lw	s0, 0x2c(sp)
   10d6c: 54a2         	lw	s1, 0x28(sp)
   10d6e: 5912         	lw	s2, 0x24(sp)
   10d70: 5982         	lw	s3, 0x20(sp)
   10d72: 4a72         	lw	s4, 0x1c(sp)
   10d74: 4ae2         	lw	s5, 0x18(sp)
   10d76: 4501         	li	a0, 0x0
   10d78: 6145         	addi	sp, sp, 0x30
   10d7a: 8082         	ret

00010d7c <.L172>:
   10d7c: 0007aa83     	lw	s5, 0x0(a5)
   10d80: 014999b3     	sll	s3, s3, s4
   10d84: 0a21         	addi	s4, s4, 0x8
   10d86: 013ae9b3     	or	s3, s5, s3
   10d8a: 0137a023     	sw	s3, 0x0(a5)
   10d8e: fd487be3     	bgeu	a6, s4, 0x10d64 <.L173>
   10d92: 0007a223     	sw	zero, 0x4(a5)
   10d96: b7f9         	j	0x10d64 <.L173>

00010d98 <.L192>:
   10d98: 00e90513     	addi	a0, s2, 0xe
   10d9c: 5432         	lw	s0, 0x2c(sp)
   10d9e: 810d         	srli	a0, a0, 0x3
   10da0: 818d         	srli	a1, a1, 0x3
   10da2: 8d0d         	sub	a0, a0, a1
   10da4: 8f15         	sub	a4, a4, a3
   10da6: 00153513     	seqz	a0, a0
   10daa: 00173713     	seqz	a4, a4
   10dae: 54a2         	lw	s1, 0x28(sp)
   10db0: 5912         	lw	s2, 0x24(sp)
   10db2: 5982         	lw	s3, 0x20(sp)
   10db4: 4a72         	lw	s4, 0x1c(sp)
   10db6: 4ae2         	lw	s5, 0x18(sp)
   10db8: 8d79         	and	a0, a0, a4
   10dba: 6145         	addi	sp, sp, 0x30
   10dbc: 8082         	ret

00010dbe <.L193>:
   10dbe: 004a2a03     	lw	s4, 0x4(s4)
   10dc2: 416a8ab3     	sub	s5, s5, s6
   10dc6: 015a1a33     	sll	s4, s4, s5
   10dca: 0147e7b3     	or	a5, a5, s4
   10dce: bd59         	j	0x10c64 <.L176>

00010dd0 <.L194>:
   10dd0: 00595a93     	srli	s5, s2, 0x5
   10dd4: 0a8a         	slli	s5, s5, 0x2
   10dd6: 9aaa         	add	s5, s5, a0
   10dd8: 000aac03     	lw	s8, 0x0(s5)
   10ddc: 00ca5a13     	srli	s4, s4, 0xc
   10de0: 1a7d         	addi	s4, s4, -0x1
   10de2: 01f97c93     	andi	s9, s2, 0x1f
   10de6: 8b85         	andi	a5, a5, 0x1
   10de8: 0789         	addi	a5, a5, 0x2
   10dea: 019a0d33     	add	s10, s4, s9
   10dee: 02000b13     	li	s6, 0x20
   10df2: 01479bb3     	sll	s7, a5, s4
   10df6: 019c57b3     	srl	a5, s8, s9
   10dfa: 01ab7a63     	bgeu	s6, s10, 0x10e0e <.L179>
   10dfe: 004aaa83     	lw	s5, 0x4(s5)
   10e02: 419b0b33     	sub	s6, s6, s9
   10e06: 016a9ab3     	sll	s5, s5, s6
   10e0a: 0157e7b3     	or	a5, a5, s5

00010e0e <.L179>:
   10e0e: 4b05         	li	s6, 0x1
   10e10: 014b1b33     	sll	s6, s6, s4
   10e14: 1b7d         	addi	s6, s6, -0x1
   10e16: 001b8a93     	addi	s5, s7, 0x1
   10e1a: 00fb7b33     	and	s6, s6, a5
   10e1e: 9952         	add	s2, s2, s4
   10e20: 9b56         	add	s6, s6, s5
   10e22: bd41         	j	0x10cb2 <.L178>

00010e24 <.L189>:
   10e24: 4b52         	lw	s6, 0x14(sp)
   10e26: 4bc2         	lw	s7, 0x10(sp)
   10e28: b789         	j	0x10d6a <.L171>

00010e2a <.L191>:
   10e2a: 4b52         	lw	s6, 0x14(sp)
   10e2c: 4bc2         	lw	s7, 0x10(sp)
   10e2e: 4c32         	lw	s8, 0xc(sp)
   10e30: 4ca2         	lw	s9, 0x8(sp)
   10e32: 4d12         	lw	s10, 0x4(sp)
   10e34: bf1d         	j	0x10d6a <.L171>

00010e36 <.L163>:
   10e36: e8098a13     	addi	s4, s3, -0x180
   10e3a: 4abd         	li	s5, 0xf
   10e3c: 014aef63     	bltu	s5, s4, 0x10e5a <.L197>
   10e40: 83a1         	srli	a5, a5, 0x8
   10e42: 05878793     	addi	a5, a5, 0x58
   10e46: 0921         	addi	s2, s2, 0x8
   10e48: f2f3e1e3     	bltu	t2, a5, 0x10d6a <.L171>
   10e4c: ca5a         	sw	s6, 0x14(sp)
   10e4e: c85e         	sw	s7, 0x10(sp)
   10e50: d8779ae3     	bne	a5, t2, 0x10be4 <.L169>
   10e54: 10200993     	li	s3, 0x102
   10e58: b3f5         	j	0x10c44 <.L168>

00010e5a <.L197>:
   10e5a: f0098993     	addi	s3, s3, -0x100
   10e5e: 0925         	addi	s2, s2, 0x9
   10e60: b5e5         	j	0x10d48 <.L164>

00010e62 <gz_decode>:
   10e62: 6789         	lui	a5, 0x2
   10e64: fec58713     	addi	a4, a1, -0x14
   10e68: 17b1         	addi	a5, a5, -0x14
   10e6a: 1ee7e263     	bltu	a5, a4, 0x1104e <.L224>
   10e6e: 7179         	addi	sp, sp, -0x30
   10e70: d422         	sw	s0, 0x28(sp)
   10e72: d04a         	sw	s2, 0x20(sp)
   10e74: d606         	sw	ra, 0x2c(sp)
   10e76: 451c         	lw	a5, 0x8(a0)
   10e78: 8436         	mv	s0, a3
   10e7a: 000706b7     	lui	a3, 0x70
   10e7e: fffd0737     	lui	a4, 0xfffd0
   10e82: 8ff5         	and	a5, a5, a3
   10e84: 97ba         	add	a5, a5, a4
   10e86: 892a         	mv	s2, a0
   10e88: 1a079d63     	bnez	a5, 0x11042 <.L201>
   10e8c: 411c         	lw	a5, 0x0(a0)
   10e8e: fff77737     	lui	a4, 0xfff77
   10e92: 4e170713     	addi	a4, a4, 0x4e1
   10e96: 97ba         	add	a5, a5, a4
   10e98: 1a079563     	bnez	a5, 0x11042 <.L201>
   10e9c: 15e1         	addi	a1, a1, -0x8
   10e9e: 058e         	slli	a1, a1, 0x3
   10ea0: d226         	sw	s1, 0x24(sp)
   10ea2: 0055d493     	srli	s1, a1, 0x5
   10ea6: 0485         	addi	s1, s1, 0x1
   10ea8: 048a         	slli	s1, s1, 0x2
   10eaa: ce4e         	sw	s3, 0x1c(sp)
   10eac: cc52         	sw	s4, 0x18(sp)
   10eae: 94aa         	add	s1, s1, a0
   10eb0: 4094         	lw	a3, 0x0(s1)
   10eb2: 01f5f993     	andi	s3, a1, 0x1f
   10eb6: 01098a13     	addi	s4, s3, 0x10
   10eba: 02000793     	li	a5, 0x20
   10ebe: 0136d6b3     	srl	a3, a3, s3
   10ec2: 0147f563     	bgeu	a5, s4, 0x10ecc <.L202>
   10ec6: 40dc         	lw	a5, 0x4(s1)
   10ec8: 07a2         	slli	a5, a5, 0x8
   10eca: 8edd         	or	a3, a3, a5

00010ecc <.L202>:
   10ecc: 03058513     	addi	a0, a1, 0x30
   10ed0: 00555713     	srli	a4, a0, 0x5
   10ed4: 070a         	slli	a4, a4, 0x2
   10ed6: 974a         	add	a4, a4, s2
   10ed8: 431c         	lw	a5, 0x0(a4)
   10eda: 897d         	andi	a0, a0, 0x1f
   10edc: 06c2         	slli	a3, a3, 0x10
   10ede: 82c1         	srli	a3, a3, 0x10
   10ee0: 6805         	lui	a6, 0x1
   10ee2: 01050313     	addi	t1, a0, 0x10
   10ee6: 02000893     	li	a7, 0x20
   10eea: 00a7d7b3     	srl	a5, a5, a0
   10eee: 00d83833     	sltu	a6, a6, a3
   10ef2: 0068f563     	bgeu	a7, t1, 0x10efc <.L203>
   10ef6: 4358         	lw	a4, 0x4(a4)
   10ef8: 0722         	slli	a4, a4, 0x8
   10efa: 8fd9         	or	a5, a5, a4

00010efc <.L203>:
   10efc: 07c2         	slli	a5, a5, 0x10
   10efe: 83c1         	srli	a5, a5, 0x10
   10f00: 12079e63     	bnez	a5, 0x1103c <.L223>
   10f04: 12081c63     	bnez	a6, 0x1103c <.L223>
   10f08: 854a         	mv	a0, s2
   10f0a: c636         	sw	a3, 0xc(sp)
   10f0c: c432         	sw	a2, 0x8(sp)
   10f0e: c22e         	sw	a1, 0x4(sp)
   10f10: 36e5         	jal	0x10af8 <gz_unpack>
   10f12: 12050563     	beqz	a0, 0x1103c <.L223>
   10f16: ffc4a503     	lw	a0, -0x4(s1)
   10f1a: 02000793     	li	a5, 0x20
   10f1e: 4592         	lw	a1, 0x4(sp)
   10f20: 4622         	lw	a2, 0x8(sp)
   10f22: 46b2         	lw	a3, 0xc(sp)
   10f24: 01355533     	srl	a0, a0, s3
   10f28: 0147f563     	bgeu	a5, s4, 0x10f32 <.L204>
   10f2c: 409c         	lw	a5, 0x0(s1)
   10f2e: 07a2         	slli	a5, a5, 0x8
   10f30: 8d5d         	or	a0, a0, a5

00010f32 <.L204>:
   10f32: 01058713     	addi	a4, a1, 0x10
   10f36: 00575793     	srli	a5, a4, 0x5
   10f3a: 078a         	slli	a5, a5, 0x2
   10f3c: 97ca         	add	a5, a5, s2
   10f3e: 438c         	lw	a1, 0x0(a5)
   10f40: 8b7d         	andi	a4, a4, 0x1f
   10f42: 01070893     	addi	a7, a4, 0x10
   10f46: 0542         	slli	a0, a0, 0x10
   10f48: 02000813     	li	a6, 0x20
   10f4c: 8141         	srli	a0, a0, 0x10
   10f4e: 00e5d733     	srl	a4, a1, a4
   10f52: 01187563     	bgeu	a6, a7, 0x10f5c <.L205>
   10f56: 43dc         	lw	a5, 0x4(a5)
   10f58: 07a2         	slli	a5, a5, 0x8
   10f5a: 8f5d         	or	a4, a4, a5

00010f5c <.L205>:
   10f5c: 01071313     	slli	t1, a4, 0x10
   10f60: edb88737     	lui	a4, 0xedb88
   10f64: 00a36333     	or	t1, t1, a0
   10f68: 32070713     	addi	a4, a4, 0x320
   10f6c: 8822         	mv	a6, s0
   10f6e: 4501         	li	a0, 0x0
   10f70: 10000893     	li	a7, 0x100

00010f74 <.L206>:
   10f74: 00157793     	andi	a5, a0, 0x1
   10f78: 40f007b3     	neg	a5, a5
   10f7c: 00155593     	srli	a1, a0, 0x1
   10f80: 8ff9         	and	a5, a5, a4
   10f82: 8fad         	xor	a5, a5, a1
   10f84: 0017f593     	andi	a1, a5, 0x1
   10f88: 40b005b3     	neg	a1, a1
   10f8c: 8df9         	and	a1, a1, a4
   10f8e: 8385         	srli	a5, a5, 0x1
   10f90: 8fad         	xor	a5, a5, a1
   10f92: 0017f593     	andi	a1, a5, 0x1
   10f96: 40b005b3     	neg	a1, a1
   10f9a: 8df9         	and	a1, a1, a4
   10f9c: 8385         	srli	a5, a5, 0x1
   10f9e: 8fad         	xor	a5, a5, a1
   10fa0: 0017f593     	andi	a1, a5, 0x1
   10fa4: 40b005b3     	neg	a1, a1
   10fa8: 8df9         	and	a1, a1, a4
   10faa: 8385         	srli	a5, a5, 0x1
   10fac: 8fad         	xor	a5, a5, a1
   10fae: 0017f593     	andi	a1, a5, 0x1
   10fb2: 40b005b3     	neg	a1, a1
   10fb6: 8df9         	and	a1, a1, a4
   10fb8: 8385         	srli	a5, a5, 0x1
   10fba: 8fad         	xor	a5, a5, a1
   10fbc: 0017f593     	andi	a1, a5, 0x1
   10fc0: 40b005b3     	neg	a1, a1
   10fc4: 8df9         	and	a1, a1, a4
   10fc6: 8385         	srli	a5, a5, 0x1
   10fc8: 8fad         	xor	a5, a5, a1
   10fca: 0017f593     	andi	a1, a5, 0x1
   10fce: 40b005b3     	neg	a1, a1
   10fd2: 8df9         	and	a1, a1, a4
   10fd4: 8385         	srli	a5, a5, 0x1
   10fd6: 8fad         	xor	a5, a5, a1
   10fd8: 0017f593     	andi	a1, a5, 0x1
   10fdc: 40b005b3     	neg	a1, a1
   10fe0: 8df9         	and	a1, a1, a4
   10fe2: 8385         	srli	a5, a5, 0x1
   10fe4: 8fad         	xor	a5, a5, a1
   10fe6: 00f82023     	sw	a5, 0x0(a6)
   10fea: 0505         	addi	a0, a0, 0x1
   10fec: 0811         	addi	a6, a6, 0x4
   10fee: f91513e3     	bne	a0, a7, 0x10f74 <.L206>
   10ff2: 577d         	li	a4, -0x1
   10ff4: 4581         	li	a1, 0x0
   10ff6: c69d         	beqz	a3, 0x11024 <.L208>

00010ff8 <.L207>:
   10ff8: ffc5f793     	andi	a5, a1, -0x4
   10ffc: 97b2         	add	a5, a5, a2
   10ffe: 439c         	lw	a5, 0x0(a5)
   11000: 00359513     	slli	a0, a1, 0x3
   11004: 8961         	andi	a0, a0, 0x18
   11006: 00a7d7b3     	srl	a5, a5, a0
   1100a: 8fb9         	xor	a5, a5, a4
   1100c: 0ff7f793     	zext.b	a5, a5
   11010: 078a         	slli	a5, a5, 0x2
   11012: 97a2         	add	a5, a5, s0
   11014: 439c         	lw	a5, 0x0(a5)
   11016: 8321         	srli	a4, a4, 0x8
   11018: 0585         	addi	a1, a1, 0x1
   1101a: 8f3d         	xor	a4, a4, a5
   1101c: fcb69ee3     	bne	a3, a1, 0x10ff8 <.L207>
   11020: fff74693     	not	a3, a4

00011024 <.L208>:
   11024: 50b2         	lw	ra, 0x2c(sp)
   11026: 5422         	lw	s0, 0x28(sp)
   11028: 40d30533     	sub	a0, t1, a3
   1102c: 5492         	lw	s1, 0x24(sp)
   1102e: 49f2         	lw	s3, 0x1c(sp)
   11030: 4a62         	lw	s4, 0x18(sp)
   11032: 5902         	lw	s2, 0x20(sp)
   11034: 00153513     	seqz	a0, a0
   11038: 6145         	addi	sp, sp, 0x30
   1103a: 8082         	ret

0001103c <.L223>:
   1103c: 5492         	lw	s1, 0x24(sp)
   1103e: 49f2         	lw	s3, 0x1c(sp)
   11040: 4a62         	lw	s4, 0x18(sp)

00011042 <.L201>:
   11042: 50b2         	lw	ra, 0x2c(sp)
   11044: 5422         	lw	s0, 0x28(sp)
   11046: 5902         	lw	s2, 0x20(sp)
   11048: 4501         	li	a0, 0x0
   1104a: 6145         	addi	sp, sp, 0x30
   1104c: 8082         	ret

0001104e <.L224>:
   1104e: 4501         	li	a0, 0x0
   11050: 8082         	ret
