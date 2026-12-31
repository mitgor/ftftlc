
build/rv32/rv32imc-clang.elf:	file format elf32-littleriscv

Disassembly of section .text:

00010000 <gz_byte>:
   10000: ffc5f613     	andi	a2, a1, -0x4
   10004: 9532         	add	a0, a0, a2
   10006: 4108         	lw	a0, 0x0(a0)
   10008: 058e         	slli	a1, a1, 0x3
   1000a: 00b55533     	srl	a0, a0, a1
   1000e: 0ff57513     	zext.b	a0, a0
   10012: 8082         	ret

00010014 <gz_crc>:
   10014: 4681         	li	a3, 0x0
   10016: edb88737     	lui	a4, 0xedb88
   1001a: 76dc47b7     	lui	a5, 0x76dc4
   1001e: 32070713     	addi	a4, a4, 0x320
   10022: 19078793     	addi	a5, a5, 0x190
   10026: 10000813     	li	a6, 0x100
   1002a: 88b2         	mv	a7, a2
   1002c: 0016d293     	srli	t0, a3, 0x1
   10030: 01f69313     	slli	t1, a3, 0x1f
   10034: 01e69393     	slli	t2, a3, 0x1e
   10038: 41f35313     	srai	t1, t1, 0x1f
   1003c: 01d69e13     	slli	t3, a3, 0x1d
   10040: 00e37333     	and	t1, t1, a4
   10044: 41f3d393     	srai	t2, t2, 0x1f
   10048: 005342b3     	xor	t0, t1, t0
   1004c: 00e3f333     	and	t1, t2, a4
   10050: 0012d393     	srli	t2, t0, 0x1
   10054: 01c69e93     	slli	t4, a3, 0x1c
   10058: 00734333     	xor	t1, t1, t2
   1005c: 41fe5393     	srai	t2, t3, 0x1f
   10060: 41fede13     	srai	t3, t4, 0x1f
   10064: 00f3f3b3     	and	t2, t2, a5
   10068: 00ee7e33     	and	t3, t3, a4
   1006c: 00235e93     	srli	t4, t1, 0x2
   10070: 007e43b3     	xor	t2, t3, t2
   10074: 01d3c3b3     	xor	t2, t2, t4
   10078: 01b69e13     	slli	t3, a3, 0x1b
   1007c: 01a69e93     	slli	t4, a3, 0x1a
   10080: 41fe5e13     	srai	t3, t3, 0x1f
   10084: 41fede93     	srai	t4, t4, 0x1f
   10088: 00fe7e33     	and	t3, t3, a5
   1008c: 00eefeb3     	and	t4, t4, a4
   10090: 0023d393     	srli	t2, t2, 0x2
   10094: 01cece33     	xor	t3, t4, t3
   10098: 007e43b3     	xor	t2, t3, t2
   1009c: 02ea         	slli	t0, t0, 0x1a
   1009e: 036a         	slli	t1, t1, 0x1a
   100a0: 41f2d293     	srai	t0, t0, 0x1f
   100a4: 41f35313     	srai	t1, t1, 0x1f
   100a8: 00f2f2b3     	and	t0, t0, a5
   100ac: 00e37333     	and	t1, t1, a4
   100b0: 0023d393     	srli	t2, t2, 0x2
   100b4: 005342b3     	xor	t0, t1, t0
   100b8: 0072c2b3     	xor	t0, t0, t2
   100bc: 0685         	addi	a3, a3, 0x1
   100be: 0058a023     	sw	t0, 0x0(a7)
   100c2: 0891         	addi	a7, a7, 0x4
   100c4: f70694e3     	bne	a3, a6, 0x1002c <gz_crc+0x18>
   100c8: cd9d         	beqz	a1, 0x10106 <gz_crc+0xf2>
   100ca: 4681         	li	a3, 0x0
   100cc: 4701         	li	a4, 0x0
   100ce: 57fd         	li	a5, -0x1
   100d0: ffc77813     	andi	a6, a4, -0x4
   100d4: 982a         	add	a6, a6, a0
   100d6: 00082803     	lw	a6, 0x0(a6)
   100da: 0186f893     	andi	a7, a3, 0x18
   100de: 01185833     	srl	a6, a6, a7
   100e2: 00f84833     	xor	a6, a6, a5
   100e6: 0ff87813     	zext.b	a6, a6
   100ea: 080a         	slli	a6, a6, 0x2
   100ec: 9832         	add	a6, a6, a2
   100ee: 00082803     	lw	a6, 0x0(a6)
   100f2: 83a1         	srli	a5, a5, 0x8
   100f4: 0705         	addi	a4, a4, 0x1
   100f6: 00f847b3     	xor	a5, a6, a5
   100fa: 06a1         	addi	a3, a3, 0x8
   100fc: fce59ae3     	bne	a1, a4, 0x100d0 <gz_crc+0xbc>
   10100: fff7c513     	not	a0, a5
   10104: 8082         	ret
   10106: 4501         	li	a0, 0x0
   10108: 8082         	ret

0001010a <gz_rev>:
   1010a: 01051613     	slli	a2, a0, 0x10
   1010e: 0522         	slli	a0, a0, 0x8
   10110: 8261         	srli	a2, a2, 0x18
   10112: 6685         	lui	a3, 0x1
   10114: 8d51         	or	a0, a0, a2
   10116: f0f68613     	addi	a2, a3, -0xf1
   1011a: 00455693     	srli	a3, a0, 0x4
   1011e: 8d71         	and	a0, a0, a2
   10120: 8e75         	and	a2, a2, a3
   10122: 0512         	slli	a0, a0, 0x4
   10124: 668d         	lui	a3, 0x3
   10126: 8d51         	or	a0, a0, a2
   10128: 33368613     	addi	a2, a3, 0x333
   1012c: 00255693     	srli	a3, a0, 0x2
   10130: 8d71         	and	a0, a0, a2
   10132: 8e75         	and	a2, a2, a3
   10134: 050a         	slli	a0, a0, 0x2
   10136: 8d51         	or	a0, a0, a2
   10138: 6615         	lui	a2, 0x5
   1013a: 00155693     	srli	a3, a0, 0x1
   1013e: 55560613     	addi	a2, a2, 0x555
   10142: 8ef1         	and	a3, a3, a2
   10144: 8d71         	and	a0, a0, a2
   10146: 0506         	slli	a0, a0, 0x1
   10148: 4641         	li	a2, 0x10
   1014a: 8d55         	or	a0, a0, a3
   1014c: 8e0d         	sub	a2, a2, a1
   1014e: 00c55533     	srl	a0, a0, a2
   10152: 8082         	ret

00010154 <gz_put>:
   10154: 0055d793     	srli	a5, a1, 0x5
   10158: 01f5f713     	andi	a4, a1, 0x1f
   1015c: 078a         	slli	a5, a5, 0x2
   1015e: c711         	beqz	a4, 0x1016a <gz_put+0x16>
   10160: 00f50833     	add	a6, a0, a5
   10164: 00082803     	lw	a6, 0x0(a6)
   10168: a011         	j	0x1016c <gz_put+0x18>
   1016a: 4801         	li	a6, 0x0
   1016c: 00e618b3     	sll	a7, a2, a4
   10170: 953e         	add	a0, a0, a5
   10172: 011867b3     	or	a5, a6, a7
   10176: 00e68833     	add	a6, a3, a4
   1017a: 02100893     	li	a7, 0x21
   1017e: c11c         	sw	a5, 0x0(a0)
   10180: 01186763     	bltu	a6, a7, 0x1018e <gz_put+0x3a>
   10184: 40e00733     	neg	a4, a4
   10188: 00e65633     	srl	a2, a2, a4
   1018c: c150         	sw	a2, 0x4(a0)
   1018e: 00b68533     	add	a0, a3, a1
   10192: 8082         	ret

00010194 <gz_symbol>:
   10194: 08f00693     	li	a3, 0x8f
   10198: 06c6eb63     	bltu	a3, a2, 0x1020e <gz_symbol+0x7a>
   1019c: 03060613     	addi	a2, a2, 0x30
   101a0: 6685         	lui	a3, 0x1
   101a2: 01061713     	slli	a4, a2, 0x10
   101a6: 0622         	slli	a2, a2, 0x8
   101a8: 8361         	srli	a4, a4, 0x18
   101aa: f0f68693     	addi	a3, a3, -0xf1
   101ae: 8e59         	or	a2, a2, a4
   101b0: 00465713     	srli	a4, a2, 0x4
   101b4: 8e75         	and	a2, a2, a3
   101b6: 8ef9         	and	a3, a3, a4
   101b8: 0612         	slli	a2, a2, 0x4
   101ba: 670d         	lui	a4, 0x3
   101bc: 8e55         	or	a2, a2, a3
   101be: 33370693     	addi	a3, a4, 0x333
   101c2: 00265713     	srli	a4, a2, 0x2
   101c6: 8e75         	and	a2, a2, a3
   101c8: 8ef9         	and	a3, a3, a4
   101ca: 060a         	slli	a2, a2, 0x2
   101cc: 6715         	lui	a4, 0x5
   101ce: 8e55         	or	a2, a2, a3
   101d0: 50070693     	addi	a3, a4, 0x500
   101d4: 00165713     	srli	a4, a2, 0x1
   101d8: 8e75         	and	a2, a2, a3
   101da: 8ef9         	and	a3, a3, a4
   101dc: 0606         	slli	a2, a2, 0x1
   101de: 8e55         	or	a2, a2, a3
   101e0: 0055d693     	srli	a3, a1, 0x5
   101e4: 01f5f713     	andi	a4, a1, 0x1f
   101e8: 00269793     	slli	a5, a3, 0x2
   101ec: 00865693     	srli	a3, a2, 0x8
   101f0: 953e         	add	a0, a0, a5
   101f2: 10070c63     	beqz	a4, 0x1030a <gz_symbol+0x176>
   101f6: 4110         	lw	a2, 0x0(a0)
   101f8: 00e697b3     	sll	a5, a3, a4
   101fc: 8e5d         	or	a2, a2, a5
   101fe: 47e5         	li	a5, 0x19
   10200: c110         	sw	a2, 0x0(a0)
   10202: 4621         	li	a2, 0x8
   10204: 08f77163     	bgeu	a4, a5, 0x10286 <gz_symbol+0xf2>
   10208: 00c58533     	add	a0, a1, a2
   1020c: 8082         	ret
   1020e: 0ff00693     	li	a3, 0xff
   10212: 08c6e263     	bltu	a3, a2, 0x10296 <gz_symbol+0x102>
   10216: 10066613     	ori	a2, a2, 0x100
   1021a: 6685         	lui	a3, 0x1
   1021c: 670d         	lui	a4, 0x3
   1021e: 01061793     	slli	a5, a2, 0x10
   10222: 0622         	slli	a2, a2, 0x8
   10224: 83e1         	srli	a5, a5, 0x18
   10226: f0f68693     	addi	a3, a3, -0xf1
   1022a: 8e5d         	or	a2, a2, a5
   1022c: 00465793     	srli	a5, a2, 0x4
   10230: 8e75         	and	a2, a2, a3
   10232: 8efd         	and	a3, a3, a5
   10234: 0612         	slli	a2, a2, 0x4
   10236: 33370713     	addi	a4, a4, 0x333
   1023a: 8e55         	or	a2, a2, a3
   1023c: 00265693     	srli	a3, a2, 0x2
   10240: 8e79         	and	a2, a2, a4
   10242: 8ef9         	and	a3, a3, a4
   10244: 060a         	slli	a2, a2, 0x2
   10246: 6715         	lui	a4, 0x5
   10248: 8e55         	or	a2, a2, a3
   1024a: 54070693     	addi	a3, a4, 0x540
   1024e: 00165793     	srli	a5, a2, 0x1
   10252: 50070713     	addi	a4, a4, 0x500
   10256: 8e75         	and	a2, a2, a3
   10258: 8f7d         	and	a4, a4, a5
   1025a: 0606         	slli	a2, a2, 0x1
   1025c: 8e59         	or	a2, a2, a4
   1025e: 0055d693     	srli	a3, a1, 0x5
   10262: 01f5f713     	andi	a4, a1, 0x1f
   10266: 00269793     	slli	a5, a3, 0x2
   1026a: 00765693     	srli	a3, a2, 0x7
   1026e: 953e         	add	a0, a0, a5
   10270: 10070863     	beqz	a4, 0x10380 <gz_symbol+0x1ec>
   10274: 4110         	lw	a2, 0x0(a0)
   10276: 00e697b3     	sll	a5, a3, a4
   1027a: 8e5d         	or	a2, a2, a5
   1027c: 47e1         	li	a5, 0x18
   1027e: c110         	sw	a2, 0x0(a0)
   10280: 4625         	li	a2, 0x9
   10282: f8f763e3     	bltu	a4, a5, 0x10208 <gz_symbol+0x74>
   10286: 40e00733     	neg	a4, a4
   1028a: 00e6d6b3     	srl	a3, a3, a4
   1028e: c154         	sw	a3, 0x4(a0)
   10290: 00c58533     	add	a0, a1, a2
   10294: 8082         	ret
   10296: 0055d693     	srli	a3, a1, 0x5
   1029a: 068a         	slli	a3, a3, 0x2
   1029c: 11700713     	li	a4, 0x117
   102a0: 9536         	add	a0, a0, a3
   102a2: 01f5f693     	andi	a3, a1, 0x1f
   102a6: 06c76763     	bltu	a4, a2, 0x10314 <gz_symbol+0x180>
   102aa: f0060613     	addi	a2, a2, -0x100
   102ae: 6705         	lui	a4, 0x1
   102b0: 01061793     	slli	a5, a2, 0x10
   102b4: 0622         	slli	a2, a2, 0x8
   102b6: 83e1         	srli	a5, a5, 0x18
   102b8: f0f70713     	addi	a4, a4, -0xf1
   102bc: 8e5d         	or	a2, a2, a5
   102be: 00465793     	srli	a5, a2, 0x4
   102c2: 8e79         	and	a2, a2, a4
   102c4: 8f7d         	and	a4, a4, a5
   102c6: 0612         	slli	a2, a2, 0x4
   102c8: 678d         	lui	a5, 0x3
   102ca: 8e59         	or	a2, a2, a4
   102cc: 33378713     	addi	a4, a5, 0x333
   102d0: 00265793     	srli	a5, a2, 0x2
   102d4: 8e79         	and	a2, a2, a4
   102d6: 8f7d         	and	a4, a4, a5
   102d8: 060a         	slli	a2, a2, 0x2
   102da: 6795         	lui	a5, 0x5
   102dc: 8e59         	or	a2, a2, a4
   102de: 50078713     	addi	a4, a5, 0x500
   102e2: 47d5         	li	a5, 0x15
   102e4: 8f71         	and	a4, a4, a2
   102e6: 8205         	srli	a2, a2, 0x1
   102e8: 07aa         	slli	a5, a5, 0xa
   102ea: 8e7d         	and	a2, a2, a5
   102ec: 0706         	slli	a4, a4, 0x1
   102ee: 8e59         	or	a2, a2, a4
   102f0: 00965713     	srli	a4, a2, 0x9
   102f4: cad9         	beqz	a3, 0x1038a <gz_symbol+0x1f6>
   102f6: 4110         	lw	a2, 0x0(a0)
   102f8: 00d717b3     	sll	a5, a4, a3
   102fc: 8e5d         	or	a2, a2, a5
   102fe: 47e9         	li	a5, 0x1a
   10300: c110         	sw	a2, 0x0(a0)
   10302: 461d         	li	a2, 0x7
   10304: f0f6e2e3     	bltu	a3, a5, 0x10208 <gz_symbol+0x74>
   10308: a0a5         	j	0x10370 <gz_symbol+0x1dc>
   1030a: c114         	sw	a3, 0x0(a0)
   1030c: 4621         	li	a2, 0x8
   1030e: 00c58533     	add	a0, a1, a2
   10312: 8082         	ret
   10314: fa860613     	addi	a2, a2, -0x58
   10318: 6705         	lui	a4, 0x1
   1031a: 01061793     	slli	a5, a2, 0x10
   1031e: 0622         	slli	a2, a2, 0x8
   10320: 83e1         	srli	a5, a5, 0x18
   10322: f0f70713     	addi	a4, a4, -0xf1
   10326: 8e5d         	or	a2, a2, a5
   10328: 00465793     	srli	a5, a2, 0x4
   1032c: 8e79         	and	a2, a2, a4
   1032e: 8f7d         	and	a4, a4, a5
   10330: 0612         	slli	a2, a2, 0x4
   10332: 678d         	lui	a5, 0x3
   10334: 8e59         	or	a2, a2, a4
   10336: 33378713     	addi	a4, a5, 0x333
   1033a: 00265793     	srli	a5, a2, 0x2
   1033e: 8e79         	and	a2, a2, a4
   10340: 8f7d         	and	a4, a4, a5
   10342: 060a         	slli	a2, a2, 0x2
   10344: 6795         	lui	a5, 0x5
   10346: 8e59         	or	a2, a2, a4
   10348: 50078713     	addi	a4, a5, 0x500
   1034c: 00165793     	srli	a5, a2, 0x1
   10350: 8e79         	and	a2, a2, a4
   10352: 8f7d         	and	a4, a4, a5
   10354: 0606         	slli	a2, a2, 0x1
   10356: 8e59         	or	a2, a2, a4
   10358: 00865713     	srli	a4, a2, 0x8
   1035c: ce85         	beqz	a3, 0x10394 <gz_symbol+0x200>
   1035e: 4110         	lw	a2, 0x0(a0)
   10360: 00d717b3     	sll	a5, a4, a3
   10364: 8e5d         	or	a2, a2, a5
   10366: 47e5         	li	a5, 0x19
   10368: c110         	sw	a2, 0x0(a0)
   1036a: 4621         	li	a2, 0x8
   1036c: e8f6eee3     	bltu	a3, a5, 0x10208 <gz_symbol+0x74>
   10370: 40d006b3     	neg	a3, a3
   10374: 00d756b3     	srl	a3, a4, a3
   10378: c154         	sw	a3, 0x4(a0)
   1037a: 00c58533     	add	a0, a1, a2
   1037e: 8082         	ret
   10380: c114         	sw	a3, 0x0(a0)
   10382: 4625         	li	a2, 0x9
   10384: 00c58533     	add	a0, a1, a2
   10388: 8082         	ret
   1038a: c118         	sw	a4, 0x0(a0)
   1038c: 461d         	li	a2, 0x7
   1038e: 00c58533     	add	a0, a1, a2
   10392: 8082         	ret
   10394: c118         	sw	a4, 0x0(a0)
   10396: 4621         	li	a2, 0x8
   10398: 00c58533     	add	a0, a1, a2
   1039c: 8082         	ret

0001039e <gz_length>:
   1039e: 1141         	addi	sp, sp, -0x10
   103a0: c606         	sw	ra, 0xc(sp)
   103a2: c422         	sw	s0, 0x8(sp)
   103a4: c226         	sw	s1, 0x4(sp)
   103a6: c04a         	sw	s2, 0x0(sp)
   103a8: 10200693     	li	a3, 0x102
   103ac: 02d61963     	bne	a2, a3, 0x103de <gz_length+0x40>
   103b0: 0035d693     	srli	a3, a1, 0x3
   103b4: 01f5f613     	andi	a2, a1, 0x1f
   103b8: 9af1         	andi	a3, a3, -0x4
   103ba: 9536         	add	a0, a0, a3
   103bc: ca3d         	beqz	a2, 0x10432 <gz_length+0x94>
   103be: 4118         	lw	a4, 0x0(a0)
   103c0: 0a300693     	li	a3, 0xa3
   103c4: 00c697b3     	sll	a5, a3, a2
   103c8: 8f5d         	or	a4, a4, a5
   103ca: 47e5         	li	a5, 0x19
   103cc: c118         	sw	a4, 0x0(a0)
   103ce: 06f66563     	bltu	a2, a5, 0x10438 <gz_length+0x9a>
   103d2: 40c00633     	neg	a2, a2
   103d6: 00c6d633     	srl	a2, a3, a2
   103da: c150         	sw	a2, 0x4(a0)
   103dc: a8b1         	j	0x10438 <gz_length+0x9a>
   103de: ffd60493     	addi	s1, a2, -0x3
   103e2: 46a1         	li	a3, 0x8
   103e4: 00d4fa63     	bgeu	s1, a3, 0x103f8 <gz_length+0x5a>
   103e8: 0fe60613     	addi	a2, a2, 0xfe
   103ec: 40b2         	lw	ra, 0xc(sp)
   103ee: 4422         	lw	s0, 0x8(sp)
   103f0: 4492         	lw	s1, 0x4(sp)
   103f2: 4902         	lw	s2, 0x0(sp)
   103f4: 0141         	addi	sp, sp, 0x10
   103f6: bb79         	j	0x10194 <gz_symbol>
   103f8: 4401         	li	s0, 0x0
   103fa: 10100613     	li	a2, 0x101
   103fe: 469d         	li	a3, 0x7
   10400: 0405         	addi	s0, s0, 0x1
   10402: 0084d733     	srl	a4, s1, s0
   10406: 0611         	addi	a2, a2, 0x4
   10408: fee6ece3     	bltu	a3, a4, 0x10400 <gz_length+0x62>
   1040c: 963a         	add	a2, a2, a4
   1040e: 892a         	mv	s2, a0
   10410: 3351         	jal	0x10194 <gz_symbol>
   10412: 55fd         	li	a1, -0x1
   10414: 008595b3     	sll	a1, a1, s0
   10418: fff5c593     	not	a1, a1
   1041c: 00555693     	srli	a3, a0, 0x5
   10420: 01f57613     	andi	a2, a0, 0x1f
   10424: 8de5         	and	a1, a1, s1
   10426: 068a         	slli	a3, a3, 0x2
   10428: c205         	beqz	a2, 0x10448 <gz_length+0xaa>
   1042a: 00d90733     	add	a4, s2, a3
   1042e: 4318         	lw	a4, 0x0(a4)
   10430: a829         	j	0x1044a <gz_length+0xac>
   10432: 0a300613     	li	a2, 0xa3
   10436: c110         	sw	a2, 0x0(a0)
   10438: 00858513     	addi	a0, a1, 0x8
   1043c: 40b2         	lw	ra, 0xc(sp)
   1043e: 4422         	lw	s0, 0x8(sp)
   10440: 4492         	lw	s1, 0x4(sp)
   10442: 4902         	lw	s2, 0x0(sp)
   10444: 0141         	addi	sp, sp, 0x10
   10446: 8082         	ret
   10448: 4701         	li	a4, 0x0
   1044a: 00c597b3     	sll	a5, a1, a2
   1044e: 96ca         	add	a3, a3, s2
   10450: 8f5d         	or	a4, a4, a5
   10452: 008607b3     	add	a5, a2, s0
   10456: 02100813     	li	a6, 0x21
   1045a: c298         	sw	a4, 0x0(a3)
   1045c: 0107e763     	bltu	a5, a6, 0x1046a <gz_length+0xcc>
   10460: 40c00633     	neg	a2, a2
   10464: 00c5d5b3     	srl	a1, a1, a2
   10468: c2cc         	sw	a1, 0x4(a3)
   1046a: 9522         	add	a0, a0, s0
   1046c: 40b2         	lw	ra, 0xc(sp)
   1046e: 4422         	lw	s0, 0x8(sp)
   10470: 4492         	lw	s1, 0x4(sp)
   10472: 4902         	lw	s2, 0x0(sp)
   10474: 0141         	addi	sp, sp, 0x10
   10476: 8082         	ret

00010478 <gz_distance>:
   10478: fff60693     	addi	a3, a2, -0x1
   1047c: 4611         	li	a2, 0x4
   1047e: 06c6fa63     	bgeu	a3, a2, 0x104f2 <gz_distance+0x7a>
   10482: 01069613     	slli	a2, a3, 0x10
   10486: 06a2         	slli	a3, a3, 0x8
   10488: 8261         	srli	a2, a2, 0x18
   1048a: 6705         	lui	a4, 0x1
   1048c: 8e55         	or	a2, a2, a3
   1048e: f0f70693     	addi	a3, a4, -0xf1
   10492: 00465713     	srli	a4, a2, 0x4
   10496: 8e75         	and	a2, a2, a3
   10498: 8ef9         	and	a3, a3, a4
   1049a: 0612         	slli	a2, a2, 0x4
   1049c: 670d         	lui	a4, 0x3
   1049e: 8e55         	or	a2, a2, a3
   104a0: 33370693     	addi	a3, a4, 0x333
   104a4: 00265713     	srli	a4, a2, 0x2
   104a8: 8e75         	and	a2, a2, a3
   104aa: 8ef9         	and	a3, a3, a4
   104ac: 060a         	slli	a2, a2, 0x2
   104ae: 8e55         	or	a2, a2, a3
   104b0: 46d5         	li	a3, 0x15
   104b2: 00165713     	srli	a4, a2, 0x1
   104b6: 06aa         	slli	a3, a3, 0xa
   104b8: 8e75         	and	a2, a2, a3
   104ba: 6695         	lui	a3, 0x5
   104bc: 8ef9         	and	a3, a3, a4
   104be: 0606         	slli	a2, a2, 0x1
   104c0: 8e55         	or	a2, a2, a3
   104c2: 0055d713     	srli	a4, a1, 0x5
   104c6: 01f5f693     	andi	a3, a1, 0x1f
   104ca: 070a         	slli	a4, a4, 0x2
   104cc: 822d         	srli	a2, a2, 0xb
   104ce: 953a         	add	a0, a0, a4
   104d0: cad5         	beqz	a3, 0x10584 <gz_distance+0x10c>
   104d2: 4118         	lw	a4, 0x0(a0)
   104d4: 00d617b3     	sll	a5, a2, a3
   104d8: 8f5d         	or	a4, a4, a5
   104da: 47f1         	li	a5, 0x1c
   104dc: c118         	sw	a4, 0x0(a0)
   104de: 00f6e763     	bltu	a3, a5, 0x104ec <gz_distance+0x74>
   104e2: 40d006b3     	neg	a3, a3
   104e6: 00d65633     	srl	a2, a2, a3
   104ea: c150         	sw	a2, 0x4(a0)
   104ec: 00558513     	addi	a0, a1, 0x5
   104f0: 8082         	ret
   104f2: 4601         	li	a2, 0x0
   104f4: 4701         	li	a4, 0x0
   104f6: 478d         	li	a5, 0x3
   104f8: 0605         	addi	a2, a2, 0x1
   104fa: 00c6d833     	srl	a6, a3, a2
   104fe: 0709         	addi	a4, a4, 0x2
   10500: ff07ece3     	bltu	a5, a6, 0x104f8 <gz_distance+0x80>
   10504: 9742         	add	a4, a4, a6
   10506: 01071793     	slli	a5, a4, 0x10
   1050a: 0722         	slli	a4, a4, 0x8
   1050c: 83e1         	srli	a5, a5, 0x18
   1050e: 6805         	lui	a6, 0x1
   10510: 8f5d         	or	a4, a4, a5
   10512: f0f80793     	addi	a5, a6, -0xf1
   10516: 00475813     	srli	a6, a4, 0x4
   1051a: 8f7d         	and	a4, a4, a5
   1051c: 00f877b3     	and	a5, a6, a5
   10520: 680d         	lui	a6, 0x3
   10522: 0712         	slli	a4, a4, 0x4
   10524: 33380813     	addi	a6, a6, 0x333
   10528: 8f5d         	or	a4, a4, a5
   1052a: 00275793     	srli	a5, a4, 0x2
   1052e: 01077733     	and	a4, a4, a6
   10532: 0107f7b3     	and	a5, a5, a6
   10536: 070a         	slli	a4, a4, 0x2
   10538: 4855         	li	a6, 0x15
   1053a: 8f5d         	or	a4, a4, a5
   1053c: 082a         	slli	a6, a6, 0xa
   1053e: 00175793     	srli	a5, a4, 0x1
   10542: 01077733     	and	a4, a4, a6
   10546: 6815         	lui	a6, 0x5
   10548: 0107f7b3     	and	a5, a5, a6
   1054c: 0706         	slli	a4, a4, 0x1
   1054e: 8f5d         	or	a4, a4, a5
   10550: 0055d793     	srli	a5, a1, 0x5
   10554: 01f5f813     	andi	a6, a1, 0x1f
   10558: 078a         	slli	a5, a5, 0x2
   1055a: 832d         	srli	a4, a4, 0xb
   1055c: 97aa         	add	a5, a5, a0
   1055e: 02080763     	beqz	a6, 0x1058c <gz_distance+0x114>
   10562: 0007a883     	lw	a7, 0x0(a5)
   10566: 010712b3     	sll	t0, a4, a6
   1056a: 0058e8b3     	or	a7, a7, t0
   1056e: 42f1         	li	t0, 0x1c
   10570: 0117a023     	sw	a7, 0x0(a5)
   10574: 00586d63     	bltu	a6, t0, 0x1058e <gz_distance+0x116>
   10578: 41000833     	neg	a6, a6
   1057c: 01075733     	srl	a4, a4, a6
   10580: c3d8         	sw	a4, 0x4(a5)
   10582: a031         	j	0x1058e <gz_distance+0x116>
   10584: c110         	sw	a2, 0x0(a0)
   10586: 00558513     	addi	a0, a1, 0x5
   1058a: 8082         	ret
   1058c: c398         	sw	a4, 0x0(a5)
   1058e: 577d         	li	a4, -0x1
   10590: 00c71733     	sll	a4, a4, a2
   10594: 0595         	addi	a1, a1, 0x5
   10596: fff74793     	not	a5, a4
   1059a: 0055d813     	srli	a6, a1, 0x5
   1059e: 01f5f713     	andi	a4, a1, 0x1f
   105a2: 8efd         	and	a3, a3, a5
   105a4: 00281793     	slli	a5, a6, 0x2
   105a8: c711         	beqz	a4, 0x105b4 <gz_distance+0x13c>
   105aa: 00f50833     	add	a6, a0, a5
   105ae: 00082803     	lw	a6, 0x0(a6)
   105b2: a011         	j	0x105b6 <gz_distance+0x13e>
   105b4: 4801         	li	a6, 0x0
   105b6: 00e698b3     	sll	a7, a3, a4
   105ba: 953e         	add	a0, a0, a5
   105bc: 011867b3     	or	a5, a6, a7
   105c0: 00c70833     	add	a6, a4, a2
   105c4: 02100893     	li	a7, 0x21
   105c8: c11c         	sw	a5, 0x0(a0)
   105ca: 01186763     	bltu	a6, a7, 0x105d8 <gz_distance+0x160>
   105ce: 40e00733     	neg	a4, a4
   105d2: 00e6d6b3     	srl	a3, a3, a4
   105d6: c154         	sw	a3, 0x4(a0)
   105d8: 00c58533     	add	a0, a1, a2
   105dc: 8082         	ret

000105de <gz_match>:
   105de: 04d5ff63     	bgeu	a1, a3, 0x1063c <gz_match+0x5e>
   105e2: 4281         	li	t0, 0x0
   105e4: 00359793     	slli	a5, a1, 0x3
   105e8: 00361813     	slli	a6, a2, 0x3
   105ec: 10000893     	li	a7, 0x100
   105f0: 00558733     	add	a4, a1, t0
   105f4: 00560333     	add	t1, a2, t0
   105f8: 9b71         	andi	a4, a4, -0x4
   105fa: ffc37313     	andi	t1, t1, -0x4
   105fe: 972a         	add	a4, a4, a0
   10600: 932a         	add	t1, t1, a0
   10602: 4318         	lw	a4, 0x0(a4)
   10604: 00032303     	lw	t1, 0x0(t1)
   10608: 0187f393     	andi	t2, a5, 0x18
   1060c: 01887e13     	andi	t3, a6, 0x18
   10610: 00775733     	srl	a4, a4, t2
   10614: 01c35333     	srl	t1, t1, t3
   10618: 00e34733     	xor	a4, t1, a4
   1061c: 0ff77713     	zext.b	a4, a4
   10620: e305         	bnez	a4, 0x10640 <gz_match+0x62>
   10622: 00128713     	addi	a4, t0, 0x1
   10626: 0058e963     	bltu	a7, t0, 0x10638 <gz_match+0x5a>
   1062a: 00b70333     	add	t1, a4, a1
   1062e: 07a1         	addi	a5, a5, 0x8
   10630: 0821         	addi	a6, a6, 0x8
   10632: 82ba         	mv	t0, a4
   10634: fad36ee3     	bltu	t1, a3, 0x105f0 <gz_match+0x12>
   10638: 853a         	mv	a0, a4
   1063a: 8082         	ret
   1063c: 4501         	li	a0, 0x0
   1063e: 8082         	ret
   10640: 8516         	mv	a0, t0
   10642: 8082         	ret

00010644 <gz_block>:
   10644: 7179         	addi	sp, sp, -0x30
   10646: d606         	sw	ra, 0x2c(sp)
   10648: d422         	sw	s0, 0x28(sp)
   1064a: d226         	sw	s1, 0x24(sp)
   1064c: d04a         	sw	s2, 0x20(sp)
   1064e: ce4e         	sw	s3, 0x1c(sp)
   10650: cc52         	sw	s4, 0x18(sp)
   10652: ca56         	sw	s5, 0x14(sp)
   10654: c85a         	sw	s6, 0x10(sp)
   10656: c65e         	sw	s7, 0xc(sp)
   10658: c462         	sw	s8, 0x8(sp)
   1065a: c266         	sw	s9, 0x4(sp)
   1065c: c06a         	sw	s10, 0x0(sp)
   1065e: 84b6         	mv	s1, a3
   10660: 8432         	mv	s0, a2
   10662: 892e         	mv	s2, a1
   10664: 89aa         	mv	s3, a0
   10666: 6505         	lui	a0, 0x1
   10668: 9536         	add	a0, a0, a3
   1066a: 85b6         	mv	a1, a3
   1066c: 0005a023     	sw	zero, 0x0(a1)
   10670: 0591         	addi	a1, a1, 0x4
   10672: fea59de3     	bne	a1, a0, 0x1066c <gz_block+0x28>
   10676: 4408         	lw	a0, 0x8(s0)
   10678: 000305b7     	lui	a1, 0x30
   1067c: 8d4d         	or	a0, a0, a1
   1067e: c408         	sw	a0, 0x8(s0)
   10680: 12090f63     	beqz	s2, 0x107be <gz_block+0x17a>
   10684: 4a81         	li	s5, 0x0
   10686: 05300593     	li	a1, 0x53
   1068a: 0fb00b13     	li	s6, 0xfb
   1068e: 10000b93     	li	s7, 0x100
   10692: 4c0d         	li	s8, 0x3
   10694: a00d         	j	0x106b6 <gz_block+0x72>
   10696: 003a9693     	slli	a3, s5, 0x3
   1069a: 8ae1         	andi	a3, a3, 0x18
   1069c: 954e         	add	a0, a0, s3
   1069e: 4108         	lw	a0, 0x0(a0)
   106a0: 00d55533     	srl	a0, a0, a3
   106a4: 0ff57613     	zext.b	a2, a0
   106a8: 8522         	mv	a0, s0
   106aa: 34ed         	jal	0x10194 <gz_symbol>
   106ac: 85aa         	mv	a1, a0
   106ae: 4a05         	li	s4, 0x1
   106b0: 9ad2         	add	s5, s5, s4
   106b2: 0f2af963     	bgeu	s5, s2, 0x107a4 <gz_block+0x160>
   106b6: 002a8693     	addi	a3, s5, 0x2
   106ba: 002ad513     	srli	a0, s5, 0x2
   106be: 050a         	slli	a0, a0, 0x2
   106c0: fd26fbe3     	bgeu	a3, s2, 0x10696 <gz_block+0x52>
   106c4: 00a98633     	add	a2, s3, a0
   106c8: 4218         	lw	a4, 0x0(a2)
   106ca: 001a8c93     	addi	s9, s5, 0x1
   106ce: 003a9613     	slli	a2, s5, 0x3
   106d2: ffccf793     	andi	a5, s9, -0x4
   106d6: 97ce         	add	a5, a5, s3
   106d8: ffc6f813     	andi	a6, a3, -0x4
   106dc: 984e         	add	a6, a6, s3
   106de: 439c         	lw	a5, 0x0(a5)
   106e0: 00082803     	lw	a6, 0x0(a6)
   106e4: 00c75733     	srl	a4, a4, a2
   106e8: 0ff77713     	zext.b	a4, a4
   106ec: 03670733     	mul	a4, a4, s6
   106f0: 003c9893     	slli	a7, s9, 0x3
   106f4: 0117d7b3     	srl	a5, a5, a7
   106f8: 0ff7f893     	zext.b	a7, a5
   106fc: 068e         	slli	a3, a3, 0x3
   106fe: 0796         	slli	a5, a5, 0x5
   10700: 00d856b3     	srl	a3, a6, a3
   10704: 411787b3     	sub	a5, a5, a7
   10708: 0ff6f693     	zext.b	a3, a3
   1070c: 96be         	add	a3, a3, a5
   1070e: 96ba         	add	a3, a3, a4
   10710: 3ff6f693     	andi	a3, a3, 0x3ff
   10714: 068a         	slli	a3, a3, 0x2
   10716: 00d48733     	add	a4, s1, a3
   1071a: 00072d03     	lw	s10, 0x0(a4)
   1071e: 01867693     	andi	a3, a2, 0x18
   10722: 01972023     	sw	s9, 0x0(a4)
   10726: f60d0be3     	beqz	s10, 0x1069c <gz_block+0x58>
   1072a: 4781         	li	a5, 0x0
   1072c: 003d1813     	slli	a6, s10, 0x3
   10730: fffd0713     	addi	a4, s10, -0x1
   10734: 1861         	addi	a6, a6, -0x8
   10736: 00fa88b3     	add	a7, s5, a5
   1073a: 00f702b3     	add	t0, a4, a5
   1073e: ffc8f893     	andi	a7, a7, -0x4
   10742: ffc2f293     	andi	t0, t0, -0x4
   10746: 98ce         	add	a7, a7, s3
   10748: 92ce         	add	t0, t0, s3
   1074a: 0008a883     	lw	a7, 0x0(a7)
   1074e: 0002a283     	lw	t0, 0x0(t0)
   10752: 01867313     	andi	t1, a2, 0x18
   10756: 01887393     	andi	t2, a6, 0x18
   1075a: 0068d8b3     	srl	a7, a7, t1
   1075e: 0072d2b3     	srl	t0, t0, t2
   10762: 0112c8b3     	xor	a7, t0, a7
   10766: 0ff8f893     	zext.b	a7, a7
   1076a: 00089e63     	bnez	a7, 0x10786 <gz_block+0x142>
   1076e: 00178a13     	addi	s4, a5, 0x1
   10772: 00fbeb63     	bltu	s7, a5, 0x10788 <gz_block+0x144>
   10776: 00fc88b3     	add	a7, s9, a5
   1077a: 0821         	addi	a6, a6, 0x8
   1077c: 0621         	addi	a2, a2, 0x8
   1077e: 87d2         	mv	a5, s4
   10780: fb28ebe3     	bltu	a7, s2, 0x10736 <gz_block+0xf2>
   10784: a011         	j	0x10788 <gz_block+0x144>
   10786: 8a3e         	mv	s4, a5
   10788: f18a6ae3     	bltu	s4, s8, 0x1069c <gz_block+0x58>
   1078c: 8522         	mv	a0, s0
   1078e: 8652         	mv	a2, s4
   10790: 3139         	jal	0x1039e <gz_length>
   10792: 85aa         	mv	a1, a0
   10794: 41ac8633     	sub	a2, s9, s10
   10798: 8522         	mv	a0, s0
   1079a: 39f9         	jal	0x10478 <gz_distance>
   1079c: 85aa         	mv	a1, a0
   1079e: 9ad2         	add	s5, s5, s4
   107a0: f12aebe3     	bltu	s5, s2, 0x106b6 <gz_block+0x72>
   107a4: 0035d613     	srli	a2, a1, 0x3
   107a8: 01f5f513     	andi	a0, a1, 0x1f
   107ac: 9a71         	andi	a2, a2, -0x4
   107ae: 9432         	add	s0, s0, a2
   107b0: c911         	beqz	a0, 0x107c4 <gz_block+0x180>
   107b2: 4669         	li	a2, 0x1a
   107b4: 00c56a63     	bltu	a0, a2, 0x107c8 <gz_block+0x184>
   107b8: 00042223     	sw	zero, 0x4(s0)
   107bc: a031         	j	0x107c8 <gz_block+0x184>
   107be: 05300593     	li	a1, 0x53
   107c2: a019         	j	0x107c8 <gz_block+0x184>
   107c4: 00042023     	sw	zero, 0x0(s0)
   107c8: 00758513     	addi	a0, a1, 0x7
   107cc: 50b2         	lw	ra, 0x2c(sp)
   107ce: 5422         	lw	s0, 0x28(sp)
   107d0: 5492         	lw	s1, 0x24(sp)
   107d2: 5902         	lw	s2, 0x20(sp)
   107d4: 49f2         	lw	s3, 0x1c(sp)
   107d6: 4a62         	lw	s4, 0x18(sp)
   107d8: 4ad2         	lw	s5, 0x14(sp)
   107da: 4b42         	lw	s6, 0x10(sp)
   107dc: 4bb2         	lw	s7, 0xc(sp)
   107de: 4c22         	lw	s8, 0x8(sp)
   107e0: 4c92         	lw	s9, 0x4(sp)
   107e2: 4d02         	lw	s10, 0x0(sp)
   107e4: 6145         	addi	sp, sp, 0x30
   107e6: 8082         	ret

000107e8 <gz_encode>:
   107e8: 7179         	addi	sp, sp, -0x30
   107ea: d606         	sw	ra, 0x2c(sp)
   107ec: d422         	sw	s0, 0x28(sp)
   107ee: d226         	sw	s1, 0x24(sp)
   107f0: d04a         	sw	s2, 0x20(sp)
   107f2: ce4e         	sw	s3, 0x1c(sp)
   107f4: cc52         	sw	s4, 0x18(sp)
   107f6: ca56         	sw	s5, 0x14(sp)
   107f8: c85a         	sw	s6, 0x10(sp)
   107fa: c65e         	sw	s7, 0xc(sp)
   107fc: 892e         	mv	s2, a1
   107fe: 6585         	lui	a1, 0x1
   10800: 0125f463     	bgeu	a1, s2, 0x10808 <gz_encode+0x20>
   10804: 4501         	li	a0, 0x0
   10806: a231         	j	0x10912 <gz_encode+0x12a>
   10808: 8432         	mv	s0, a2
   1080a: 000895b7     	lui	a1, 0x89
   1080e: 6641         	lui	a2, 0x10
   10810: b1f58593     	addi	a1, a1, -0x4e1
   10814: f0060b13     	addi	s6, a2, -0x100
   10818: c00c         	sw	a1, 0x0(s0)
   1081a: 00042223     	sw	zero, 0x4(s0)
   1081e: 01642423     	sw	s6, 0x8(s0)
   10822: 89aa         	mv	s3, a0
   10824: 85ca         	mv	a1, s2
   10826: 8622         	mv	a2, s0
   10828: 8a36         	mv	s4, a3
   1082a: 3d29         	jal	0x10644 <gz_block>
   1082c: 84aa         	mv	s1, a0
   1082e: 00750b93     	addi	s7, a0, 0x7
   10832: ff8bfa93     	andi	s5, s7, -0x8
   10836: 854e         	mv	a0, s3
   10838: 85ca         	mv	a1, s2
   1083a: 8652         	mv	a2, s4
   1083c: fd8ff0ef     	jal	0x10014 <gz_crc>
   10840: 0ffb0693     	addi	a3, s6, 0xff
   10844: 005bd613     	srli	a2, s7, 0x5
   10848: 018bf593     	andi	a1, s7, 0x18
   1084c: 060a         	slli	a2, a2, 0x2
   1084e: 8ee9         	and	a3, a3, a0
   10850: 00c40733     	add	a4, s0, a2
   10854: c185         	beqz	a1, 0x10874 <gz_encode+0x8c>
   10856: 4310         	lw	a2, 0x0(a4)
   10858: 00b697b3     	sll	a5, a3, a1
   1085c: 8e5d         	or	a2, a2, a5
   1085e: 47c5         	li	a5, 0x11
   10860: c310         	sw	a2, 0x0(a4)
   10862: 00f5ec63     	bltu	a1, a5, 0x1087a <gz_encode+0x92>
   10866: 40b00633     	neg	a2, a1
   1086a: 00c6d633     	srl	a2, a3, a2
   1086e: c350         	sw	a2, 0x4(a4)
   10870: 4605         	li	a2, 0x1
   10872: a029         	j	0x1087c <gz_encode+0x94>
   10874: 4601         	li	a2, 0x0
   10876: c314         	sw	a3, 0x0(a4)
   10878: a011         	j	0x1087c <gz_encode+0x94>
   1087a: 4601         	li	a2, 0x0
   1087c: 010a8713     	addi	a4, s5, 0x10
   10880: 00575693     	srli	a3, a4, 0x5
   10884: 8b61         	andi	a4, a4, 0x18
   10886: 068a         	slli	a3, a3, 0x2
   10888: 8141         	srli	a0, a0, 0x10
   1088a: 96a2         	add	a3, a3, s0
   1088c: c325         	beqz	a4, 0x108ec <gz_encode+0x104>
   1088e: 429c         	lw	a5, 0x0(a3)
   10890: 00e51833     	sll	a6, a0, a4
   10894: 0107e7b3     	or	a5, a5, a6
   10898: 4845         	li	a6, 0x11
   1089a: c29c         	sw	a5, 0x0(a3)
   1089c: 01076763     	bltu	a4, a6, 0x108aa <gz_encode+0xc2>
   108a0: 40e00733     	neg	a4, a4
   108a4: 00e55533     	srl	a0, a0, a4
   108a8: c2c8         	sw	a0, 0x4(a3)
   108aa: 02748513     	addi	a0, s1, 0x27
   108ae: 8115         	srli	a0, a0, 0x5
   108b0: 050a         	slli	a0, a0, 0x2
   108b2: c1b9         	beqz	a1, 0x108f8 <gz_encode+0x110>
   108b4: 00a406b3     	add	a3, s0, a0
   108b8: 4294         	lw	a3, 0x0(a3)
   108ba: 00b91733     	sll	a4, s2, a1
   108be: 9522         	add	a0, a0, s0
   108c0: 8ed9         	or	a3, a3, a4
   108c2: c114         	sw	a3, 0x0(a0)
   108c4: c611         	beqz	a2, 0x108d0 <gz_encode+0xe8>
   108c6: 40b005b3     	neg	a1, a1
   108ca: 00b955b3     	srl	a1, s2, a1
   108ce: c14c         	sw	a1, 0x4(a0)
   108d0: 030a8513     	addi	a0, s5, 0x30
   108d4: 01857593     	andi	a1, a0, 0x18
   108d8: 8115         	srli	a0, a0, 0x5
   108da: c58d         	beqz	a1, 0x10904 <gz_encode+0x11c>
   108dc: 4645         	li	a2, 0x11
   108de: 02c5e763     	bltu	a1, a2, 0x1090c <gz_encode+0x124>
   108e2: 050a         	slli	a0, a0, 0x2
   108e4: 9522         	add	a0, a0, s0
   108e6: 00052223     	sw	zero, 0x4(a0)
   108ea: a00d         	j	0x1090c <gz_encode+0x124>
   108ec: c288         	sw	a0, 0x0(a3)
   108ee: 02748513     	addi	a0, s1, 0x27
   108f2: 8115         	srli	a0, a0, 0x5
   108f4: 050a         	slli	a0, a0, 0x2
   108f6: fddd         	bnez	a1, 0x108b4 <gz_encode+0xcc>
   108f8: 00b91733     	sll	a4, s2, a1
   108fc: 9522         	add	a0, a0, s0
   108fe: c118         	sw	a4, 0x0(a0)
   10900: f279         	bnez	a2, 0x108c6 <gz_encode+0xde>
   10902: b7f9         	j	0x108d0 <gz_encode+0xe8>
   10904: 050a         	slli	a0, a0, 0x2
   10906: 9522         	add	a0, a0, s0
   10908: 00052023     	sw	zero, 0x0(a0)
   1090c: 04748513     	addi	a0, s1, 0x47
   10910: 810d         	srli	a0, a0, 0x3
   10912: 50b2         	lw	ra, 0x2c(sp)
   10914: 5422         	lw	s0, 0x28(sp)
   10916: 5492         	lw	s1, 0x24(sp)
   10918: 5902         	lw	s2, 0x20(sp)
   1091a: 49f2         	lw	s3, 0x1c(sp)
   1091c: 4a62         	lw	s4, 0x18(sp)
   1091e: 4ad2         	lw	s5, 0x14(sp)
   10920: 4b42         	lw	s6, 0x10(sp)
   10922: 4bb2         	lw	s7, 0xc(sp)
   10924: 6145         	addi	sp, sp, 0x30
   10926: 8082         	ret

00010928 <gz_get>:
   10928: 0035d693     	srli	a3, a1, 0x3
   1092c: 9af1         	andi	a3, a3, -0x4
   1092e: 96aa         	add	a3, a3, a0
   10930: 4288         	lw	a0, 0x0(a3)
   10932: 01f5f713     	andi	a4, a1, 0x1f
   10936: 00c707b3     	add	a5, a4, a2
   1093a: 02100813     	li	a6, 0x21
   1093e: 00b55533     	srl	a0, a0, a1
   10942: 0107e863     	bltu	a5, a6, 0x10952 <gz_get+0x2a>
   10946: 42cc         	lw	a1, 0x4(a3)
   10948: 40e006b3     	neg	a3, a4
   1094c: 00d595b3     	sll	a1, a1, a3
   10950: 8d4d         	or	a0, a0, a1
   10952: 55fd         	li	a1, -0x1
   10954: 00c595b3     	sll	a1, a1, a2
   10958: fff5c593     	not	a1, a1
   1095c: 8d6d         	and	a0, a0, a1
   1095e: 8082         	ret

00010960 <gz_read_length>:
   10960: 11d00693     	li	a3, 0x11d
   10964: 00d61563     	bne	a2, a3, 0x1096e <gz_read_length+0xe>
   10968: 10200513     	li	a0, 0x102
   1096c: 8082         	ret
   1096e: 10800693     	li	a3, 0x108
   10972: 00c6e563     	bltu	a3, a2, 0x1097c <gz_read_length+0x1c>
   10976: f0260513     	addi	a0, a2, -0xfe
   1097a: 8082         	ret
   1097c: 0035d693     	srli	a3, a1, 0x3
   10980: 9af1         	andi	a3, a3, -0x4
   10982: eff60613     	addi	a2, a2, -0x101
   10986: 96aa         	add	a3, a3, a0
   10988: 00265513     	srli	a0, a2, 0x2
   1098c: 429c         	lw	a5, 0x0(a3)
   1098e: 157d         	addi	a0, a0, -0x1
   10990: 8a0d         	andi	a2, a2, 0x3
   10992: 00460813     	addi	a6, a2, 0x4
   10996: 01f5f713     	andi	a4, a1, 0x1f
   1099a: 00e508b3     	add	a7, a0, a4
   1099e: 02100293     	li	t0, 0x21
   109a2: 00b7d633     	srl	a2, a5, a1
   109a6: 00a815b3     	sll	a1, a6, a0
   109aa: 0058e863     	bltu	a7, t0, 0x109ba <gz_read_length+0x5a>
   109ae: 42d4         	lw	a3, 0x4(a3)
   109b0: 40e00733     	neg	a4, a4
   109b4: 00e696b3     	sll	a3, a3, a4
   109b8: 8e55         	or	a2, a2, a3
   109ba: 56fd         	li	a3, -0x1
   109bc: 00a69533     	sll	a0, a3, a0
   109c0: fff54513     	not	a0, a0
   109c4: 8d71         	and	a0, a0, a2
   109c6: 952e         	add	a0, a0, a1
   109c8: 050d         	addi	a0, a0, 0x3
   109ca: 8082         	ret

000109cc <gz_unpack>:
   109cc: 05400713     	li	a4, 0x54
   109d0: 34e5ef63     	bltu	a1, a4, 0x10d2e <gz_unpack+0x362>
   109d4: 7139         	addi	sp, sp, -0x40
   109d6: de06         	sw	ra, 0x3c(sp)
   109d8: dc22         	sw	s0, 0x38(sp)
   109da: da26         	sw	s1, 0x34(sp)
   109dc: d84a         	sw	s2, 0x30(sp)
   109de: d64e         	sw	s3, 0x2c(sp)
   109e0: d452         	sw	s4, 0x28(sp)
   109e2: d256         	sw	s5, 0x24(sp)
   109e4: d05a         	sw	s6, 0x20(sp)
   109e6: ce5e         	sw	s7, 0x1c(sp)
   109e8: cc62         	sw	s8, 0x18(sp)
   109ea: ca66         	sw	s9, 0x14(sp)
   109ec: c86a         	sw	s10, 0x10(sp)
   109ee: c66e         	sw	s11, 0xc(sp)
   109f0: 8a36         	mv	s4, a3
   109f2: 4681         	li	a3, 0x0
   109f4: 05300093     	li	ra, 0x53
   109f8: 47e1         	li	a5, 0x18
   109fa: 6885         	lui	a7, 0x1
   109fc: f0188893     	addi	a7, a7, -0xff
   10a00: 670d         	lui	a4, 0x3
   10a02: 30070313     	addi	t1, a4, 0x300
   10a06: 6815         	lui	a6, 0x5
   10a08: 31070e13     	addi	t3, a4, 0x310
   10a0c: 50080e93     	addi	t4, a6, 0x500
   10a10: 54080f13     	addi	t5, a6, 0x540
   10a14: 12000f93     	li	t6, 0x120
   10a18: 18000413     	li	s0, 0x180
   10a1c: 64b1         	lui	s1, 0xc
   10a1e: 78048493     	addi	s1, s1, 0x780
   10a22: 10000913     	li	s2, 0x100
   10a26: 11d00993     	li	s3, 0x11d
   10a2a: 0ff00813     	li	a6, 0xff
   10a2e: 4b55         	li	s6, 0x15
   10a30: 0b2a         	slli	s6, s6, 0xa
   10a32: 4bf5         	li	s7, 0x1d
   10a34: 0bae         	slli	s7, s7, 0xb
   10a36: 6c09         	lui	s8, 0x2
   10a38: 801c0c13     	addi	s8, s8, -0x7ff
   10a3c: a031         	j	0x10a48 <gz_unpack+0x7c>
   10a3e: 47e1         	li	a5, 0x18
   10a40: 0ff00813     	li	a6, 0xff
   10a44: 2eb0f763     	bgeu	ra, a1, 0x10d32 <gz_unpack+0x366>
   10a48: 0030d713     	srli	a4, ra, 0x3
   10a4c: 9b71         	andi	a4, a4, -0x4
   10a4e: 00e502b3     	add	t0, a0, a4
   10a52: 0002a703     	lw	a4, 0x0(t0)
   10a56: 01f0f393     	andi	t2, ra, 0x1f
   10a5a: 00175733     	srl	a4, a4, ra
   10a5e: 00f3ea63     	bltu	t2, a5, 0x10a72 <gz_unpack+0xa6>
   10a62: 0042a283     	lw	t0, 0x4(t0)
   10a66: 407003b3     	neg	t2, t2
   10a6a: 007292b3     	sll	t0, t0, t2
   10a6e: 00e2e733     	or	a4, t0, a4
   10a72: 01771293     	slli	t0, a4, 0x17
   10a76: 00871393     	slli	t2, a4, 0x8
   10a7a: 01f2d293     	srli	t0, t0, 0x1f
   10a7e: 0053e2b3     	or	t0, t2, t0
   10a82: 0112f2b3     	and	t0, t0, a7
   10a86: 0f077713     	andi	a4, a4, 0xf0
   10a8a: 0292         	slli	t0, t0, 0x4
   10a8c: 0712         	slli	a4, a4, 0x4
   10a8e: 00576733     	or	a4, a4, t0
   10a92: 00275293     	srli	t0, a4, 0x2
   10a96: 01c77733     	and	a4, a4, t3
   10a9a: 0062f2b3     	and	t0, t0, t1
   10a9e: 070a         	slli	a4, a4, 0x2
   10aa0: 00e2e733     	or	a4, t0, a4
   10aa4: 00175293     	srli	t0, a4, 0x1
   10aa8: 01e77733     	and	a4, a4, t5
   10aac: 01d2f2b3     	and	t0, t0, t4
   10ab0: 0706         	slli	a4, a4, 0x1
   10ab2: 00e2ecb3     	or	s9, t0, a4
   10ab6: 007cda93     	srli	s5, s9, 0x7
   10aba: 00ccd713     	srli	a4, s9, 0xc
   10abe: 00373713     	sltiu	a4, a4, 0x3
   10ac2: fa0a8d13     	addi	s10, s5, -0x60
   10ac6: 40e00db3     	neg	s11, a4
   10aca: 008cd393     	srli	t2, s9, 0x8
   10ace: 01fd6d63     	bltu	s10, t6, 0x10ae8 <gz_unpack+0x11c>
   10ad2: 009cd713     	srli	a4, s9, 0x9
   10ad6: 10076713     	ori	a4, a4, 0x100
   10ada: 00edf733     	and	a4, s11, a4
   10ade: 1f0af293     	andi	t0, s5, 0x1f0
   10ae2: 00828963     	beq	t0, s0, 0x10af4 <gz_unpack+0x128>
   10ae6: a809         	j	0x10af8 <gz_unpack+0x12c>
   10ae8: fd038713     	addi	a4, t2, -0x30
   10aec: 1f0af293     	andi	t0, s5, 0x1f0
   10af0: 00829463     	bne	t0, s0, 0x10af8 <gz_unpack+0x12c>
   10af4: 05838713     	addi	a4, t2, 0x58
   10af8: 0194f463     	bgeu	s1, s9, 0x10b00 <gz_unpack+0x134>
   10afc: f00a8713     	addi	a4, s5, -0x100
   10b00: 007df393     	andi	t2, s11, 0x7
   10b04: 120d3a93     	sltiu	s5, s10, 0x120
   10b08: 9386         	add	t2, t2, ra
   10b0a: 0a8e         	slli	s5, s5, 0x3
   10b0c: e8028293     	addi	t0, t0, -0x180
   10b10: 93d6         	add	t2, t2, s5
   10b12: 0012b293     	seqz	t0, t0
   10b16: 0194bab3     	sltu	s5, s1, s9
   10b1a: 028e         	slli	t0, t0, 0x3
   10b1c: 41500ab3     	neg	s5, s5
   10b20: 929e         	add	t0, t0, t2
   10b22: 009af093     	andi	ra, s5, 0x9
   10b26: 9096         	add	ra, ra, t0
   10b28: 21270763     	beq	a4, s2, 0x10d36 <gz_unpack+0x36a>
   10b2c: 20e9e363     	bltu	s3, a4, 0x10d32 <gz_unpack+0x366>
   10b30: 02e86263     	bltu	a6, a4, 0x10b54 <gz_unpack+0x188>
   10b34: 1f46ff63     	bgeu	a3, s4, 0x10d32 <gz_unpack+0x366>
   10b38: 00369293     	slli	t0, a3, 0x3
   10b3c: 0052d393     	srli	t2, t0, 0x5
   10b40: 0182f293     	andi	t0, t0, 0x18
   10b44: 038a         	slli	t2, t2, 0x2
   10b46: 02028563     	beqz	t0, 0x10b70 <gz_unpack+0x1a4>
   10b4a: 00760ab3     	add	s5, a2, t2
   10b4e: 000aaa83     	lw	s5, 0x0(s5)
   10b52: a005         	j	0x10b72 <gz_unpack+0x1a6>
   10b54: eff70c93     	addi	s9, a4, -0x101
   10b58: 01371563     	bne	a4, s3, 0x10b62 <gz_unpack+0x196>
   10b5c: 10200d93     	li	s11, 0x102
   10b60: a8bd         	j	0x10bde <gz_unpack+0x212>
   10b62: 10800793     	li	a5, 0x108
   10b66: 02e7e163     	bltu	a5, a4, 0x10b88 <gz_unpack+0x1bc>
   10b6a: f0270d93     	addi	s11, a4, -0xfe
   10b6e: a885         	j	0x10bde <gz_unpack+0x212>
   10b70: 4a81         	li	s5, 0x0
   10b72: 00571733     	sll	a4, a4, t0
   10b76: 93b2         	add	t2, t2, a2
   10b78: 00eae733     	or	a4, s5, a4
   10b7c: 00e3a023     	sw	a4, 0x0(t2)
   10b80: 0685         	addi	a3, a3, 0x1
   10b82: ecb0e3e3     	bltu	ra, a1, 0x10a48 <gz_unpack+0x7c>
   10b86: a275         	j	0x10d32 <gz_unpack+0x366>
   10b88: 0030d293     	srli	t0, ra, 0x3
   10b8c: ffc2f393     	andi	t2, t0, -0x4
   10b90: 93aa         	add	t2, t2, a0
   10b92: 0003aa83     	lw	s5, 0x0(t2)
   10b96: 002cd293     	srli	t0, s9, 0x2
   10b9a: 12fd         	addi	t0, t0, -0x1
   10b9c: 01f0fd13     	andi	s10, ra, 0x1f
   10ba0: 01a28db3     	add	s11, t0, s10
   10ba4: 001adab3     	srl	s5, s5, ra
   10ba8: 02100793     	li	a5, 0x21
   10bac: 00fdea63     	bltu	s11, a5, 0x10bc0 <gz_unpack+0x1f4>
   10bb0: 0043a383     	lw	t2, 0x4(t2)
   10bb4: 41a00d33     	neg	s10, s10
   10bb8: 01a393b3     	sll	t2, t2, s10
   10bbc: 0153eab3     	or	s5, t2, s5
   10bc0: 003cf393     	andi	t2, s9, 0x3
   10bc4: 57fd         	li	a5, -0x1
   10bc6: 00579d33     	sll	s10, a5, t0
   10bca: 0391         	addi	t2, t2, 0x4
   10bcc: fffd4d13     	not	s10, s10
   10bd0: 005392b3     	sll	t0, t2, t0
   10bd4: 01aaf3b3     	and	t2, s5, s10
   10bd8: 929e         	add	t0, t0, t2
   10bda: 00328d93     	addi	s11, t0, 0x3
   10bde: 10973293     	sltiu	t0, a4, 0x109
   10be2: ee370713     	addi	a4, a4, -0x11d
   10be6: fff2c293     	not	t0, t0
   10bea: 00e03733     	snez	a4, a4
   10bee: 00e2f733     	and	a4, t0, a4
   10bf2: 002cd293     	srli	t0, s9, 0x2
   10bf6: 12fd         	addi	t0, t0, -0x1
   10bf8: 40e00733     	neg	a4, a4
   10bfc: 00577733     	and	a4, a4, t0
   10c00: 90ba         	add	ra, ra, a4
   10c02: 0030d713     	srli	a4, ra, 0x3
   10c06: 9b71         	andi	a4, a4, -0x4
   10c08: 00e502b3     	add	t0, a0, a4
   10c0c: 0002a703     	lw	a4, 0x0(t0)
   10c10: 01f0f393     	andi	t2, ra, 0x1f
   10c14: 00175733     	srl	a4, a4, ra
   10c18: 47f1         	li	a5, 0x1c
   10c1a: 00f3ea63     	bltu	t2, a5, 0x10c2e <gz_unpack+0x262>
   10c1e: 0042a283     	lw	t0, 0x4(t0)
   10c22: 407003b3     	neg	t2, t2
   10c26: 007292b3     	sll	t0, t0, t2
   10c2a: 00e2e733     	or	a4, t0, a4
   10c2e: 00471293     	slli	t0, a4, 0x4
   10c32: 00c71393     	slli	t2, a4, 0xc
   10c36: 1002f293     	andi	t0, t0, 0x100
   10c3a: 0072e2b3     	or	t0, t0, t2
   10c3e: 638d         	lui	t2, 0x3
   10c40: 10038393     	addi	t2, t2, 0x100
   10c44: 0072f2b3     	and	t0, t0, t2
   10c48: 8b31         	andi	a4, a4, 0xc
   10c4a: 028a         	slli	t0, t0, 0x2
   10c4c: 072a         	slli	a4, a4, 0xa
   10c4e: 00576733     	or	a4, a4, t0
   10c52: 00175293     	srli	t0, a4, 0x1
   10c56: 01677733     	and	a4, a4, s6
   10c5a: 6795         	lui	a5, 0x5
   10c5c: 00f2f2b3     	and	t0, t0, a5
   10c60: 0706         	slli	a4, a4, 0x1
   10c62: 00e2e733     	or	a4, t0, a4
   10c66: 0cebe663     	bltu	s7, a4, 0x10d32 <gz_unpack+0x366>
   10c6a: 00b75c93     	srli	s9, a4, 0xb
   10c6e: 0095         	addi	ra, ra, 0x5
   10c70: 05876c63     	bltu	a4, s8, 0x10cc8 <gz_unpack+0x2fc>
   10c74: 0030d713     	srli	a4, ra, 0x3
   10c78: 9b71         	andi	a4, a4, -0x4
   10c7a: 00e503b3     	add	t2, a0, a4
   10c7e: 0003a283     	lw	t0, 0x0(t2)
   10c82: 001cd713     	srli	a4, s9, 0x1
   10c86: 177d         	addi	a4, a4, -0x1
   10c88: 01f0fa93     	andi	s5, ra, 0x1f
   10c8c: 01570d33     	add	s10, a4, s5
   10c90: 0012d2b3     	srl	t0, t0, ra
   10c94: 02100793     	li	a5, 0x21
   10c98: 00fd6a63     	bltu	s10, a5, 0x10cac <gz_unpack+0x2e0>
   10c9c: 0043a383     	lw	t2, 0x4(t2)
   10ca0: 41500ab3     	neg	s5, s5
   10ca4: 015393b3     	sll	t2, t2, s5
   10ca8: 0053e2b3     	or	t0, t2, t0
   10cac: 001cf393     	andi	t2, s9, 0x1
   10cb0: 57fd         	li	a5, -0x1
   10cb2: 00e79ab3     	sll	s5, a5, a4
   10cb6: 0389         	addi	t2, t2, 0x2
   10cb8: fffaca93     	not	s5, s5
   10cbc: 00e39cb3     	sll	s9, t2, a4
   10cc0: 0152f2b3     	and	t0, t0, s5
   10cc4: 9c96         	add	s9, s9, t0
   10cc6: 90ba         	add	ra, ra, a4
   10cc8: 40da02b3     	sub	t0, s4, a3
   10ccc: 4701         	li	a4, 0x0
   10cce: 07b2ee63     	bltu	t0, s11, 0x10d4a <gz_unpack+0x37e>
   10cd2: 06dcfc63     	bgeu	s9, a3, 0x10d4a <gz_unpack+0x37e>
   10cd6: fffcc813     	not	a6, s9
   10cda: 00369c93     	slli	s9, a3, 0x3
   10cde: 00381d13     	slli	s10, a6, 0x3
   10ce2: 9db6         	add	s11, s11, a3
   10ce4: a80d         	j	0x10d16 <gz_unpack+0x34a>
   10ce6: 4381         	li	t2, 0x0
   10ce8: 00d807b3     	add	a5, a6, a3
   10cec: 9bf1         	andi	a5, a5, -0x4
   10cee: 97b2         	add	a5, a5, a2
   10cf0: 439c         	lw	a5, 0x0(a5)
   10cf2: 019d0733     	add	a4, s10, s9
   10cf6: 8b61         	andi	a4, a4, 0x18
   10cf8: 00e7d733     	srl	a4, a5, a4
   10cfc: 0ff77713     	zext.b	a4, a4
   10d00: 9ab2         	add	s5, s5, a2
   10d02: 00571733     	sll	a4, a4, t0
   10d06: 00e3e733     	or	a4, t2, a4
   10d0a: 0685         	addi	a3, a3, 0x1
   10d0c: 00eaa023     	sw	a4, 0x0(s5)
   10d10: 0ca1         	addi	s9, s9, 0x8
   10d12: d3b686e3     	beq	a3, s11, 0x10a3e <gz_unpack+0x72>
   10d16: 005cda93     	srli	s5, s9, 0x5
   10d1a: 018cf293     	andi	t0, s9, 0x18
   10d1e: 0a8a         	slli	s5, s5, 0x2
   10d20: fc0283e3     	beqz	t0, 0x10ce6 <gz_unpack+0x31a>
   10d24: 015603b3     	add	t2, a2, s5
   10d28: 0003a383     	lw	t2, 0x0(t2)
   10d2c: bf75         	j	0x10ce8 <gz_unpack+0x31c>
   10d2e: 4501         	li	a0, 0x0
   10d30: 8082         	ret
   10d32: 4701         	li	a4, 0x0
   10d34: a819         	j	0x10d4a <gz_unpack+0x37e>
   10d36: 009d         	addi	ra, ra, 0x7
   10d38: 00da46b3     	xor	a3, s4, a3
   10d3c: 00b0c533     	xor	a0, ra, a1
   10d40: 0016b593     	seqz	a1, a3
   10d44: 00853713     	sltiu	a4, a0, 0x8
   10d48: 8f6d         	and	a4, a4, a1
   10d4a: 50f2         	lw	ra, 0x3c(sp)
   10d4c: 5462         	lw	s0, 0x38(sp)
   10d4e: 54d2         	lw	s1, 0x34(sp)
   10d50: 5942         	lw	s2, 0x30(sp)
   10d52: 59b2         	lw	s3, 0x2c(sp)
   10d54: 5a22         	lw	s4, 0x28(sp)
   10d56: 5a92         	lw	s5, 0x24(sp)
   10d58: 5b02         	lw	s6, 0x20(sp)
   10d5a: 4bf2         	lw	s7, 0x1c(sp)
   10d5c: 4c62         	lw	s8, 0x18(sp)
   10d5e: 4cd2         	lw	s9, 0x14(sp)
   10d60: 4d42         	lw	s10, 0x10(sp)
   10d62: 4db2         	lw	s11, 0xc(sp)
   10d64: 6121         	addi	sp, sp, 0x40
   10d66: 853a         	mv	a0, a4
   10d68: 8082         	ret

00010d6a <gz_decode>:
   10d6a: 7779         	lui	a4, 0xffffe
   10d6c: fff70793     	addi	a5, a4, -0x1
   10d70: 97ae         	add	a5, a5, a1
   10d72: 074d         	addi	a4, a4, 0x13
   10d74: 00e7f563     	bgeu	a5, a4, 0x10d7e <gz_decode+0x14>
   10d78: 4701         	li	a4, 0x0
   10d7a: 853a         	mv	a0, a4
   10d7c: 8082         	ret
   10d7e: 411c         	lw	a5, 0x0(a0)
   10d80: 00089737     	lui	a4, 0x89
   10d84: b1f70813     	addi	a6, a4, -0x4e1
   10d88: 4701         	li	a4, 0x0
   10d8a: ff0798e3     	bne	a5, a6, 0x10d7a <gz_decode+0x10>
   10d8e: 451c         	lw	a5, 0x8(a0)
   10d90: 00070837     	lui	a6, 0x70
   10d94: 0107f7b3     	and	a5, a5, a6
   10d98: 00030837     	lui	a6, 0x30
   10d9c: fd079fe3     	bne	a5, a6, 0x10d7a <gz_decode+0x10>
   10da0: 7179         	addi	sp, sp, -0x30
   10da2: d606         	sw	ra, 0x2c(sp)
   10da4: d422         	sw	s0, 0x28(sp)
   10da6: d226         	sw	s1, 0x24(sp)
   10da8: d04a         	sw	s2, 0x20(sp)
   10daa: ce4e         	sw	s3, 0x1c(sp)
   10dac: cc52         	sw	s4, 0x18(sp)
   10dae: ca56         	sw	s5, 0x14(sp)
   10db0: c85a         	sw	s6, 0x10(sp)
   10db2: c65e         	sw	s7, 0xc(sp)
   10db4: 00359913     	slli	s2, a1, 0x3
   10db8: fe090593     	addi	a1, s2, -0x20
   10dbc: 818d         	srli	a1, a1, 0x3
   10dbe: 99f1         	andi	a1, a1, -0x4
   10dc0: 00b507b3     	add	a5, a0, a1
   10dc4: 4398         	lw	a4, 0x0(a5)
   10dc6: 01897993     	andi	s3, s2, 0x18
   10dca: 45c5         	li	a1, 0x11
   10dcc: 01275733     	srl	a4, a4, s2
   10dd0: 00b9e863     	bltu	s3, a1, 0x10de0 <gz_decode+0x76>
   10dd4: 43dc         	lw	a5, 0x4(a5)
   10dd6: 41300833     	neg	a6, s3
   10dda: 010797b3     	sll	a5, a5, a6
   10dde: 8f5d         	or	a4, a4, a5
   10de0: ff090793     	addi	a5, s2, -0x10
   10de4: 0037d813     	srli	a6, a5, 0x3
   10de8: ffc87813     	andi	a6, a6, -0x4
   10dec: 982a         	add	a6, a6, a0
   10dee: 00082283     	lw	t0, 0x0(a6)
   10df2: 6a41         	lui	s4, 0x10
   10df4: 1a7d         	addi	s4, s4, -0x1
   10df6: 0187f893     	andi	a7, a5, 0x18
   10dfa: 01477433     	and	s0, a4, s4
   10dfe: 0112d7b3     	srl	a5, t0, a7
   10e02: 00b8e963     	bltu	a7, a1, 0x10e14 <gz_decode+0xaa>
   10e06: 00482583     	lw	a1, 0x4(a6)
   10e0a: 41100733     	neg	a4, a7
   10e0e: 00e595b3     	sll	a1, a1, a4
   10e12: 8fcd         	or	a5, a5, a1
   10e14: 6585         	lui	a1, 0x1
   10e16: 4701         	li	a4, 0x0
   10e18: 0885e263     	bltu	a1, s0, 0x10e9c <gz_decode+0x132>
   10e1c: 0147f5b3     	and	a1, a5, s4
   10e20: edb5         	bnez	a1, 0x10e9c <gz_decode+0x132>
   10e22: 8ab6         	mv	s5, a3
   10e24: fc090493     	addi	s1, s2, -0x40
   10e28: 8baa         	mv	s7, a0
   10e2a: 85a6         	mv	a1, s1
   10e2c: 8b32         	mv	s6, a2
   10e2e: 86a2         	mv	a3, s0
   10e30: 3e71         	jal	0x109cc <gz_unpack>
   10e32: c525         	beqz	a0, 0x10e9a <gz_decode+0x130>
   10e34: 808d         	srli	s1, s1, 0x3
   10e36: ffc4f513     	andi	a0, s1, -0x4
   10e3a: 86de         	mv	a3, s7
   10e3c: 955e         	add	a0, a0, s7
   10e3e: 4110         	lw	a2, 0x0(a0)
   10e40: 45c5         	li	a1, 0x11
   10e42: 01365733     	srl	a4, a2, s3
   10e46: 00b9e863     	bltu	s3, a1, 0x10e56 <gz_decode+0xec>
   10e4a: 4148         	lw	a0, 0x4(a0)
   10e4c: 41300633     	neg	a2, s3
   10e50: 00c51533     	sll	a0, a0, a2
   10e54: 8f49         	or	a4, a4, a0
   10e56: 8656         	mv	a2, s5
   10e58: 855a         	mv	a0, s6
   10e5a: fd090813     	addi	a6, s2, -0x30
   10e5e: 00385793     	srli	a5, a6, 0x3
   10e62: 9bf1         	andi	a5, a5, -0x4
   10e64: 97b6         	add	a5, a5, a3
   10e66: 0007a883     	lw	a7, 0x0(a5)
   10e6a: 01887813     	andi	a6, a6, 0x18
   10e6e: 014776b3     	and	a3, a4, s4
   10e72: 0108d733     	srl	a4, a7, a6
   10e76: 00b86863     	bltu	a6, a1, 0x10e86 <gz_decode+0x11c>
   10e7a: 43cc         	lw	a1, 0x4(a5)
   10e7c: 410007b3     	neg	a5, a6
   10e80: 00f595b3     	sll	a1, a1, a5
   10e84: 8f4d         	or	a4, a4, a1
   10e86: 0742         	slli	a4, a4, 0x10
   10e88: 00d764b3     	or	s1, a4, a3
   10e8c: 85a2         	mv	a1, s0
   10e8e: 986ff0ef     	jal	0x10014 <gz_crc>
   10e92: 8d25         	xor	a0, a0, s1
   10e94: 00153713     	seqz	a4, a0
   10e98: a011         	j	0x10e9c <gz_decode+0x132>
   10e9a: 4701         	li	a4, 0x0
   10e9c: 50b2         	lw	ra, 0x2c(sp)
   10e9e: 5422         	lw	s0, 0x28(sp)
   10ea0: 5492         	lw	s1, 0x24(sp)
   10ea2: 5902         	lw	s2, 0x20(sp)
   10ea4: 49f2         	lw	s3, 0x1c(sp)
   10ea6: 4a62         	lw	s4, 0x18(sp)
   10ea8: 4ad2         	lw	s5, 0x14(sp)
   10eaa: 4b42         	lw	s6, 0x10(sp)
   10eac: 4bb2         	lw	s7, 0xc(sp)
   10eae: 6145         	addi	sp, sp, 0x30
   10eb0: 853a         	mv	a0, a4
   10eb2: 8082         	ret
