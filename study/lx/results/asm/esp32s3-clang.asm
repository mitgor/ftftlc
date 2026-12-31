
build/lx/esp32s3-clang.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6cffdc> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6cffe0> (3fcd0000 <scratch+0x1ffdc>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca4004 	
40380028:	3fcb0024 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca4000 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca4004 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb0024 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0024 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	0175e5        	call8	403817bc <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0024 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	01d825        	call8	40381df0 <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca4000 <finished>)
4038007d:	ffef91        	l32r	a9, 4038003c <_start+0x34> (1234 <corpus-0x3fc9edcc>)
40380080:	0020c0        	memw
40380083:	0899      	s32i.n	a9, a8, 0
40380085:	f01d      	retw.n
	...

Disassembly of section .codec:

40381000 <gz_crc-0x90>:
40381000:	20          	.byte	0x20
40381001:	83          	.byte	0x83
40381002:	edb8      	l32i.n	a11, a13, 56
40381004:	c419      	s32i.n	a1, a4, 48
40381006:	076d      	mov.n	a6, a7
40381008:	32          	.byte	0x32
40381009:	db88      	l32i.n	a8, a11, 52
4038100b:	b710640e 	ee.vmulas.s16.qacc.ld.xp.qup	q6, a0, a4, q1, q4, q1, q0
4038100f:	1d          	.byte	0x1d
40381010:	20c8      	l32i.n	a12, a0, 8
40381012:	41903b6e 	ee.vmulas.u16.accx.ld.ip.qup	q2, a6, 176, q0, q7, q1, q0
40381016:	76dc      	bnez.n	a6, 40381031 <run+0xff1>
40381018:	00          	.byte	00
40381019:	0f0000ff 	ee.vmulas.s16.accx.ld.ip.qup	q6, a15, 0xffffff00, q4, q0, q0, q0
4038101d:	3300000f 	ee.vmulas.s8.qacc.ld.ip.qup	q6, a0, 0, q4, q0, q0, q0
40381021:	000033        	lsi	f3, a0, 0
40381024:	005555        	call4	4038157c <gz_distance+0xc4>
40381027:	00          	.byte	00
40381028:	fffc      	bnez.n	a15, 4038106b <run+0x102b>
4038102a:	55001fff 	ee.vmulas.u16.qacc.ld.ip.qup	q2, a15, 0x1f0, q4, q2, q0, q0
4038102e:	000000        	ill
40381031:	000054        	ee.ld.qacc_l.l.128.ip	a5, 0
40381034:	40          	.byte	0x40
40381035:	000055        	call4	4038103c <run+0xffc>
40381038:	c0          	.byte	0xc0
40381039:	403811        	l32r	a1, 4035111c <scratch+0x6a10f8>
4038103c:	005000        	syscall
4038103f:	100000        	and	a0, a0, a0
40381042:	000000        	ill
40381045:	00          	.byte	00
40381046:	ec0003        	lsi	f0, a0, 0x3b0
40381049:	13          	.byte	0x13
4038104a:	4038      	l32i.n	a3, a0, 16
4038104c:	14b8      	l32i.n	a11, a4, 4
4038104e:	4038      	l32i.n	a3, a0, 16
40381050:	00088b1f 	ee.vmulas.s16.accx.ld.ip.qup	q1, a1, 176, q6, q0, q0, q0
40381054:	1628      	l32i.n	a2, a6, 4
40381056:	4038      	l32i.n	a3, a0, 16
40381058:	0000ffff 	ee.vmulas.s16.accx.ld.ip.qup	q0, a15, 240, q7, q6, q0, q0
4038105c:	00          	.byte	00
4038105d:	0100000f 	ee.vmulas.s16.accx.ld.ip.qup	q2, a0, 0, q4, q0, q0, q0
40381061:	0000000f 	ee.vmulas.s16.accx.ld.ip.qup	q0, a0, 0, q4, q0, q0, q0
40381065:	000033        	lsi	f3, a0, 0
40381068:	003310        	rfi	3
4038106b:	300000        	xor	a0, a0, a0
4038106e:	800000        	add	a0, a0, a0
40381071:	0000c7        	bnone	a0, a12, 40381075 <run+0x1035>
40381074:	00          	.byte	00
40381075:	000031        	l32r	a3, 40341078 <scratch+0x691054>
40381078:	00          	.byte	00
40381079:	00e8      	l32i.n	a14, a0, 0
4038107b:	180100        	lsxp	f0, a1, a0
4038107e:	00          	.byte	00
4038107f:	00          	.byte	00
40381080:	ff          	.byte	0xff
40381081:	13ffffdf 	ee.vmulas.s16.qacc.ld.ip.qup	q7, a13, 240, q7, q7, q7, q7
40381085:	e0          	.byte	0xe0
40381086:	0000ffff 	ee.vmulas.s16.accx.ld.ip.qup	q0, a15, 240, q7, q6, q0, q0
4038108a:	580007        	bnone	a0, a0, 403810e6 <gz_crc+0x56>
4038108d:	381a      	add.n	a3, a8, a1
4038108f:	40          	.byte	0x40

40381090 <gz_crc>:
40381090:	006136        	entry	a1, 48
40381093:	047d      	mov.n	a7, a4
40381095:	0129      	s32i.n	a2, a1, 0
40381097:	080c      	movi.n	a8, 0
40381099:	ffd991        	l32r	a9, 40381000 <run+0xfc0> (edb88320 <gz_match+0xad8062cc>)
4038109c:	140c      	movi.n	a4, 1
4038109e:	ffd9b1        	l32r	a11, 40381004 <run+0xfc4> (76dc419 <corpus-0x385c3be7>)
403810a1:	ffd9c1        	l32r	a12, 40381008 <run+0xfc8> (edb8832 <corpus-0x30ee77ce>)
403810a4:	ffdad1        	l32r	a13, 4038100c <run+0xfcc> (1db71064 <corpus-0x2212ef9c>)
403810a7:	ffdae1        	l32r	a14, 40381010 <run+0xfd0> (3b6e20c8 <corpus-0x45bdf38>)
403810aa:	ffdaf1        	l32r	a15, 40381014 <run+0xfd4> (76dc4190 <gz_match+0x36a4213c>)
403810ad:	1179      	s32i.n	a7, a1, 4
403810af:	016820        	slli	a6, a8, 30
403810b2:	316f60        	srai	a6, a6, 31
403810b5:	106690        	and	a6, a6, a9
403810b8:	105840        	and	a5, a8, a4
403810bb:	605050        	neg	a5, a5
403810be:	105590        	and	a5, a5, a9
403810c1:	41a180        	srli	a10, a8, 1
403810c4:	30a5a0        	xor	a10, a5, a10
403810c7:	4151a0        	srli	a5, a10, 1
403810ca:	306650        	xor	a6, a6, a5
403810cd:	015660        	slli	a5, a6, 26
403810d0:	315f50        	srai	a5, a5, 31
403810d3:	105590        	and	a5, a5, a9
403810d6:	416660        	srli	a6, a6, 6
403810d9:	012830        	slli	a2, a8, 29
403810dc:	312f20        	srai	a2, a2, 31
403810df:	1022b0        	and	a2, a2, a11
403810e2:	306260        	xor	a6, a2, a6
403810e5:	012840        	slli	a2, a8, 28
403810e8:	312f20        	srai	a2, a2, 31
403810eb:	1022c0        	and	a2, a2, a12
403810ee:	306260        	xor	a6, a2, a6
403810f1:	012850        	slli	a2, a8, 27
403810f4:	312f20        	srai	a2, a2, 31
403810f7:	1022d0        	and	a2, a2, a13
403810fa:	306260        	xor	a6, a2, a6
403810fd:	012860        	slli	a2, a8, 26
40381100:	312f20        	srai	a2, a2, 31
40381103:	1022e0        	and	a2, a2, a14
40381106:	306260        	xor	a6, a2, a6
40381109:	01aa60        	slli	a10, a10, 26
4038110c:	31afa0        	srai	a10, a10, 31
4038110f:	10aaf0        	and	a10, a10, a15
40381112:	30aa60        	xor	a10, a10, a6
40381115:	30a5a0        	xor	a10, a5, a10
40381118:	07a9      	s32i.n	a10, a7, 0
4038111a:	774b      	addi.n	a7, a7, 4
4038111c:	881b      	addi.n	a8, a8, 1
4038111e:	8df866        	bnei	a8, 0x100, 403810af <gz_crc+0x1f>
40381121:	03f316        	beqz	a3, 40381164 <gz_crc+0xd4>
40381124:	f87c      	movi.n	a8, -1
40381126:	090c      	movi.n	a9, 0
40381128:	8a1c      	movi.n	a10, 24
4038112a:	cb7c      	movi.n	a11, -4
4038112c:	ffa0c2        	movi	a12, 255
4038112f:	09dd      	mov.n	a13, a9
40381131:	1178      	l32i.n	a7, a1, 4
40381133:	0168      	l32i.n	a6, a1, 0
40381135:	10e9a0        	and	a14, a9, a10
40381138:	10fdb0        	and	a15, a13, a11
4038113b:	f6fa      	add.n	a15, a6, a15
4038113d:	0ff8      	l32i.n	a15, a15, 0
4038113f:	400e00        	ssr	a14
40381142:	91e0f0        	srl	a14, a15
40381145:	30ee80        	xor	a14, a14, a8
40381148:	10eec0        	and	a14, a14, a12
4038114b:	a0ee70        	addx4	a14, a14, a7
4038114e:	0ee8      	l32i.n	a14, a14, 0
40381150:	418880        	srli	a8, a8, 8
40381153:	308e80        	xor	a8, a14, a8
40381156:	998b      	addi.n	a9, a9, 8
40381158:	dd1b      	addi.n	a13, a13, 1
4038115a:	d793d7        	bne	a3, a13, 40381135 <gz_crc+0xa5>
4038115d:	f97c      	movi.n	a9, -1
4038115f:	302890        	xor	a2, a8, a9
40381162:	f01d      	retw.n
40381164:	020c      	movi.n	a2, 0
40381166:	f01d      	retw.n

40381168 <gz_rev>:
40381168:	004136        	entry	a1, 32
4038116b:	ffab81        	l32r	a8, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
4038116e:	108280        	and	a8, a2, a8
40381171:	418880        	srli	a8, a8, 8
40381174:	119280        	slli	a9, a2, 8
40381177:	208980        	or	a8, a9, a8
4038117a:	419480        	srli	a9, a8, 4
4038117d:	ffa7a1        	l32r	a10, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
40381180:	1099a0        	and	a9, a9, a10
40381183:	1088a0        	and	a8, a8, a10
40381186:	1188c0        	slli	a8, a8, 4
40381189:	208980        	or	a8, a9, a8
4038118c:	419280        	srli	a9, a8, 2
4038118f:	ffa4a1        	l32r	a10, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
40381192:	1099a0        	and	a9, a9, a10
40381195:	1088a0        	and	a8, a8, a10
40381198:	1188e0        	slli	a8, a8, 2
4038119b:	208980        	or	a8, a9, a8
4038119e:	419180        	srli	a9, a8, 1
403811a1:	ffa0a1        	l32r	a10, 40381024 <run+0xfe4> (5555 <corpus-0x3fc9aaab>)
403811a4:	1099a0        	and	a9, a9, a10
403811a7:	1088a0        	and	a8, a8, a10
403811aa:	1188f0        	slli	a8, a8, 1
403811ad:	208980        	or	a8, a9, a8
403811b0:	091c      	movi.n	a9, 16
403811b2:	c09930        	sub	a9, a9, a3
403811b5:	400900        	ssr	a9
403811b8:	912080        	srl	a2, a8
403811bb:	f01d      	retw.n
403811bd:	000000        	ill

403811c0 <gz_symbol>:
403811c0:	004136        	entry	a1, 32
403811c3:	8fa082        	movi	a8, 143
403811c6:	783847        	bltu	a8, a4, 40381242 <gz_symbol+0x82>
403811c9:	30c482        	addi	a8, a4, 48
403811cc:	ff9391        	l32r	a9, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
403811cf:	109890        	and	a9, a8, a9
403811d2:	419890        	srli	a9, a9, 8
403811d5:	118880        	slli	a8, a8, 8
403811d8:	208890        	or	a8, a8, a9
403811db:	419480        	srli	a9, a8, 4
403811de:	ff8fa1        	l32r	a10, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
403811e1:	1099a0        	and	a9, a9, a10
403811e4:	1088a0        	and	a8, a8, a10
403811e7:	1188c0        	slli	a8, a8, 4
403811ea:	208980        	or	a8, a9, a8
403811ed:	419280        	srli	a9, a8, 2
403811f0:	ff8ca1        	l32r	a10, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
403811f3:	1099a0        	and	a9, a9, a10
403811f6:	1088a0        	and	a8, a8, a10
403811f9:	1188e0        	slli	a8, a8, 2
403811fc:	208980        	or	a8, a9, a8
403811ff:	419180        	srli	a9, a8, 1
40381202:	ff8aa1        	l32r	a10, 4038102c <run+0xfec> (5500 <corpus-0x3fc9ab00>)
40381205:	1099a0        	and	a9, a9, a10
40381208:	1088a0        	and	a8, a8, a10
4038120b:	1188f0        	slli	a8, a8, 1
4038120e:	208980        	or	a8, a9, a8
40381211:	418880        	srli	a8, a8, 8
40381214:	f91c      	movi.n	a9, 31
40381216:	10b390        	and	a11, a3, a9
40381219:	419330        	srli	a9, a3, 3
4038121c:	ff83a1        	l32r	a10, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
4038121f:	1099a0        	and	a9, a9, a10
40381222:	929a      	add.n	a9, a2, a9
40381224:	12db16        	beqz	a11, 40381355 <gz_symbol+0x195>
40381227:	401b00        	ssl	a11
4038122a:	a1a800        	sll	a10, a8
4038122d:	09c8      	l32i.n	a12, a9, 0
4038122f:	20aca0        	or	a10, a12, a10
40381232:	09a9      	s32i.n	a10, a9, 0
40381234:	8a0c      	movi.n	a10, 8
40381236:	9c1c      	movi.n	a12, 25
40381238:	023bc7        	bltu	a11, a12, 4038123e <gz_symbol+0x7e>
4038123b:	0021c6        	j	403812c6 <gz_symbol+0x106>
4038123e:	2a3a      	add.n	a2, a10, a3
40381240:	f01d      	retw.n
40381242:	ffa082        	movi	a8, 255
40381245:	02b847        	bgeu	a8, a4, 4038124b <gz_symbol+0x8b>
40381248:	0022c6        	j	403812d7 <gz_symbol+0x117>
4038124b:	00a182        	movi	a8, 0x100
4038124e:	208480        	or	a8, a4, a8
40381251:	119880        	slli	a9, a8, 8
40381254:	ff71a1        	l32r	a10, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
40381257:	1088a0        	and	a8, a8, a10
4038125a:	418880        	srli	a8, a8, 8
4038125d:	208980        	or	a8, a9, a8
40381260:	419480        	srli	a9, a8, 4
40381263:	ff6ea1        	l32r	a10, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
40381266:	1099a0        	and	a9, a9, a10
40381269:	1088a0        	and	a8, a8, a10
4038126c:	1188c0        	slli	a8, a8, 4
4038126f:	208980        	or	a8, a9, a8
40381272:	419280        	srli	a9, a8, 2
40381275:	ff6aa1        	l32r	a10, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
40381278:	1099a0        	and	a9, a9, a10
4038127b:	1088a0        	and	a8, a8, a10
4038127e:	1188e0        	slli	a8, a8, 2
40381281:	208980        	or	a8, a9, a8
40381284:	419180        	srli	a9, a8, 1
40381287:	ff69a1        	l32r	a10, 4038102c <run+0xfec> (5500 <corpus-0x3fc9ab00>)
4038128a:	1099a0        	and	a9, a9, a10
4038128d:	ff69a1        	l32r	a10, 40381034 <run+0xff4> (5540 <corpus-0x3fc9aac0>)
40381290:	1088a0        	and	a8, a8, a10
40381293:	1188f0        	slli	a8, a8, 1
40381296:	208980        	or	a8, a9, a8
40381299:	418780        	srli	a8, a8, 7
4038129c:	f91c      	movi.n	a9, 31
4038129e:	10b390        	and	a11, a3, a9
403812a1:	419330        	srli	a9, a3, 3
403812a4:	ff61a1        	l32r	a10, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
403812a7:	1099a0        	and	a9, a9, a10
403812aa:	929a      	add.n	a9, a2, a9
403812ac:	123b16        	beqz	a11, 403813d3 <gz_symbol+0x213>
403812af:	401b00        	ssl	a11
403812b2:	a1a800        	sll	a10, a8
403812b5:	09c8      	l32i.n	a12, a9, 0
403812b7:	20aca0        	or	a10, a12, a10
403812ba:	09a9      	s32i.n	a10, a9, 0
403812bc:	9a0c      	movi.n	a10, 9
403812be:	8c1c      	movi.n	a12, 24
403812c0:	02bbc7        	bgeu	a11, a12, 403812c6 <gz_symbol+0x106>
403812c3:	ffddc6        	j	4038123e <gz_symbol+0x7e>
403812c6:	0c2c      	movi.n	a12, 32
403812c8:	c0bcb0        	sub	a11, a12, a11
403812cb:	400b00        	ssr	a11
403812ce:	918080        	srl	a8, a8
403812d1:	1989      	s32i.n	a8, a9, 4
403812d3:	2a3a      	add.n	a2, a10, a3
403812d5:	f01d      	retw.n
403812d7:	f81c      	movi.n	a8, 31
403812d9:	109380        	and	a9, a3, a8
403812dc:	418330        	srli	a8, a3, 3
403812df:	ff52a1        	l32r	a10, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
403812e2:	1088a0        	and	a8, a8, a10
403812e5:	828a      	add.n	a8, a2, a8
403812e7:	17a1a2        	movi	a10, 0x117
403812ea:	6f3a47        	bltu	a10, a4, 4038135d <gz_symbol+0x19d>
403812ed:	ffd4a2        	addmi	a10, a4, 0xffffff00
403812f0:	ff4ab1        	l32r	a11, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
403812f3:	10bab0        	and	a11, a10, a11
403812f6:	41b8b0        	srli	a11, a11, 8
403812f9:	11aa80        	slli	a10, a10, 8
403812fc:	20aab0        	or	a10, a10, a11
403812ff:	41b4a0        	srli	a11, a10, 4
40381302:	ff46c1        	l32r	a12, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
40381305:	10bbc0        	and	a11, a11, a12
40381308:	10aac0        	and	a10, a10, a12
4038130b:	11aac0        	slli	a10, a10, 4
4038130e:	20aba0        	or	a10, a11, a10
40381311:	41b2a0        	srli	a11, a10, 2
40381314:	ff43c1        	l32r	a12, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
40381317:	10bbc0        	and	a11, a11, a12
4038131a:	10aac0        	and	a10, a10, a12
4038131d:	11aae0        	slli	a10, a10, 2
40381320:	20aba0        	or	a10, a11, a10
40381323:	41b1a0        	srli	a11, a10, 1
40381326:	ff42c1        	l32r	a12, 40381030 <run+0xff0> (5400 <corpus-0x3fc9ac00>)
40381329:	10bbc0        	and	a11, a11, a12
4038132c:	ff40c1        	l32r	a12, 4038102c <run+0xfec> (5500 <corpus-0x3fc9ab00>)
4038132f:	10aac0        	and	a10, a10, a12
40381332:	11aaf0        	slli	a10, a10, 1
40381335:	20aba0        	or	a10, a11, a10
40381338:	41b9a0        	srli	a11, a10, 9
4038133b:	09c916        	beqz	a9, 403813db <gz_symbol+0x21b>
4038133e:	401900        	ssl	a9
40381341:	a1ab00        	sll	a10, a11
40381344:	08c8      	l32i.n	a12, a8, 0
40381346:	20aca0        	or	a10, a12, a10
40381349:	08a9      	s32i.n	a10, a8, 0
4038134b:	7a0c      	movi.n	a10, 7
4038134d:	ac1c      	movi.n	a12, 26
4038134f:	6fb9c7        	bgeu	a9, a12, 403813c2 <gz_symbol+0x202>
40381352:	ffba06        	j	4038123e <gz_symbol+0x7e>
40381355:	0989      	s32i.n	a8, a9, 0
40381357:	8a0c      	movi.n	a10, 8
40381359:	2a3a      	add.n	a2, a10, a3
4038135b:	f01d      	retw.n
4038135d:	a8c4a2        	addi	a10, a4, -88
40381360:	ff2eb1        	l32r	a11, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
40381363:	10bab0        	and	a11, a10, a11
40381366:	41b8b0        	srli	a11, a11, 8
40381369:	11aa80        	slli	a10, a10, 8
4038136c:	20aab0        	or	a10, a10, a11
4038136f:	41b4a0        	srli	a11, a10, 4
40381372:	ff2ac1        	l32r	a12, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
40381375:	10bbc0        	and	a11, a11, a12
40381378:	10aac0        	and	a10, a10, a12
4038137b:	11aac0        	slli	a10, a10, 4
4038137e:	20aba0        	or	a10, a11, a10
40381381:	41b2a0        	srli	a11, a10, 2
40381384:	ff27c1        	l32r	a12, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
40381387:	10bbc0        	and	a11, a11, a12
4038138a:	10aac0        	and	a10, a10, a12
4038138d:	11aae0        	slli	a10, a10, 2
40381390:	20aba0        	or	a10, a11, a10
40381393:	41b1a0        	srli	a11, a10, 1
40381396:	ff25c1        	l32r	a12, 4038102c <run+0xfec> (5500 <corpus-0x3fc9ab00>)
40381399:	10bbc0        	and	a11, a11, a12
4038139c:	10aac0        	and	a10, a10, a12
4038139f:	11aaf0        	slli	a10, a10, 1
403813a2:	20aba0        	or	a10, a11, a10
403813a5:	41b8a0        	srli	a11, a10, 8
403813a8:	037916        	beqz	a9, 403813e3 <gz_symbol+0x223>
403813ab:	401900        	ssl	a9
403813ae:	a1ab00        	sll	a10, a11
403813b1:	08c8      	l32i.n	a12, a8, 0
403813b3:	20aca0        	or	a10, a12, a10
403813b6:	08a9      	s32i.n	a10, a8, 0
403813b8:	8a0c      	movi.n	a10, 8
403813ba:	9c1c      	movi.n	a12, 25
403813bc:	02b9c7        	bgeu	a9, a12, 403813c2 <gz_symbol+0x202>
403813bf:	ff9ec6        	j	4038123e <gz_symbol+0x7e>
403813c2:	0c2c      	movi.n	a12, 32
403813c4:	c09c90        	sub	a9, a12, a9
403813c7:	400900        	ssr	a9
403813ca:	9190b0        	srl	a9, a11
403813cd:	1899      	s32i.n	a9, a8, 4
403813cf:	2a3a      	add.n	a2, a10, a3
403813d1:	f01d      	retw.n
403813d3:	0989      	s32i.n	a8, a9, 0
403813d5:	9a0c      	movi.n	a10, 9
403813d7:	2a3a      	add.n	a2, a10, a3
403813d9:	f01d      	retw.n
403813db:	08b9      	s32i.n	a11, a8, 0
403813dd:	7a0c      	movi.n	a10, 7
403813df:	2a3a      	add.n	a2, a10, a3
403813e1:	f01d      	retw.n
403813e3:	08b9      	s32i.n	a11, a8, 0
403813e5:	8a0c      	movi.n	a10, 8
403813e7:	2a3a      	add.n	a2, a10, a3
403813e9:	f01d      	retw.n
	...

403813ec <gz_length>:
403813ec:	004136        	entry	a1, 32
403813ef:	02a182        	movi	a8, 0x102
403813f2:	389487        	bne	a4, a8, 4038142e <gz_length+0x42>
403813f5:	f81c      	movi.n	a8, 31
403813f7:	109380        	and	a9, a3, a8
403813fa:	418330        	srli	a8, a3, 3
403813fd:	ff0aa1        	l32r	a10, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
40381400:	1088a0        	and	a8, a8, a10
40381403:	828a      	add.n	a8, a2, a8
40381405:	07f916        	beqz	a9, 40381488 <gz_length+0x9c>
40381408:	a3a0a2        	movi	a10, 163
4038140b:	401900        	ssl	a9
4038140e:	a1ba00        	sll	a11, a10
40381411:	08c8      	l32i.n	a12, a8, 0
40381413:	20bcb0        	or	a11, a12, a11
40381416:	08b9      	s32i.n	a11, a8, 0
40381418:	9b1c      	movi.n	a11, 25
4038141a:	0c39b7        	bltu	a9, a11, 4038142a <gz_length+0x3e>
4038141d:	0b2c      	movi.n	a11, 32
4038141f:	c09b90        	sub	a9, a11, a9
40381422:	400900        	ssr	a9
40381425:	9190a0        	srl	a9, a10
40381428:	1899      	s32i.n	a9, a8, 4
4038142a:	238b      	addi.n	a2, a3, 8
4038142c:	f01d      	retw.n
4038142e:	fdc462        	addi	a6, a4, -3
40381431:	1286f6        	bgeui	a6, 8, 40381447 <gz_length+0x5b>
40381434:	fea082        	movi	a8, 254
40381437:	c48a      	add.n	a12, a4, a8
40381439:	feff81        	l32r	a8, 40381038 <run+0xff8> (403811c0 <gz_symbol>)
4038143c:	02ad      	mov.n	a10, a2
4038143e:	03bd      	mov.n	a11, a3
40381440:	0008e0        	callx8	a8
40381443:	0a2d      	mov.n	a2, a10
40381445:	f01d      	retw.n
40381447:	01a182        	movi	a8, 0x101
4038144a:	070c      	movi.n	a7, 0
4038144c:	790c      	movi.n	a9, 7
4038144e:	771b      	addi.n	a7, a7, 1
40381450:	400700        	ssr	a7
40381453:	91a060        	srl	a10, a6
40381456:	884b      	addi.n	a8, a8, 4
40381458:	f239a7        	bltu	a9, a10, 4038144e <gz_length+0x62>
4038145b:	ca8a      	add.n	a12, a10, a8
4038145d:	fef681        	l32r	a8, 40381038 <run+0xff8> (403811c0 <gz_symbol>)
40381460:	02ad      	mov.n	a10, a2
40381462:	03bd      	mov.n	a11, a3
40381464:	0008e0        	callx8	a8
40381467:	f81c      	movi.n	a8, 31
40381469:	108a80        	and	a8, a10, a8
4038146c:	f97c      	movi.n	a9, -1
4038146e:	401700        	ssl	a7
40381471:	a1b900        	sll	a11, a9
40381474:	309b90        	xor	a9, a11, a9
40381477:	109690        	and	a9, a6, a9
4038147a:	41b5a0        	srli	a11, a10, 5
4038147d:	a0bb20        	addx4	a11, a11, a2
40381480:	00d816        	beqz	a8, 40381491 <gz_length+0xa5>
40381483:	0bc8      	l32i.n	a12, a11, 0
40381485:	000286        	j	40381493 <gz_length+0xa7>
40381488:	a3a092        	movi	a9, 163
4038148b:	0899      	s32i.n	a9, a8, 0
4038148d:	238b      	addi.n	a2, a3, 8
4038148f:	f01d      	retw.n
40381491:	0c0c      	movi.n	a12, 0
40381493:	401800        	ssl	a8
40381496:	a1d900        	sll	a13, a9
40381499:	20ccd0        	or	a12, a12, a13
4038149c:	0bc9      	s32i.n	a12, a11, 0
4038149e:	c87a      	add.n	a12, a8, a7
403814a0:	1d2c      	movi.n	a13, 33
403814a2:	0c3cd7        	bltu	a12, a13, 403814b2 <gz_length+0xc6>
403814a5:	0c2c      	movi.n	a12, 32
403814a7:	c08c80        	sub	a8, a12, a8
403814aa:	400800        	ssr	a8
403814ad:	918090        	srl	a8, a9
403814b0:	1b89      	s32i.n	a8, a11, 4
403814b2:	2a7a      	add.n	a2, a10, a7
403814b4:	f01d      	retw.n
	...

403814b8 <gz_distance>:
403814b8:	004136        	entry	a1, 32
403814bb:	940b      	addi.n	a9, a4, -1
403814bd:	0249b6        	bltui	a9, 4, 403814c3 <gz_distance+0xb>
403814c0:	002006        	j	40381544 <gz_distance+0x8c>
403814c3:	fed581        	l32r	a8, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
403814c6:	108980        	and	a8, a9, a8
403814c9:	418880        	srli	a8, a8, 8
403814cc:	119980        	slli	a9, a9, 8
403814cf:	208980        	or	a8, a9, a8
403814d2:	419480        	srli	a9, a8, 4
403814d5:	fed1a1        	l32r	a10, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
403814d8:	1099a0        	and	a9, a9, a10
403814db:	1088a0        	and	a8, a8, a10
403814de:	1188c0        	slli	a8, a8, 4
403814e1:	208980        	or	a8, a9, a8
403814e4:	419280        	srli	a9, a8, 2
403814e7:	fecea1        	l32r	a10, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
403814ea:	1099a0        	and	a9, a9, a10
403814ed:	1088a0        	and	a8, a8, a10
403814f0:	1188e0        	slli	a8, a8, 2
403814f3:	208980        	or	a8, a9, a8
403814f6:	419180        	srli	a9, a8, 1
403814f9:	fed0a1        	l32r	a10, 4038103c <run+0xffc> (5000 <corpus-0x3fc9b000>)
403814fc:	1099a0        	and	a9, a9, a10
403814ff:	fecca1        	l32r	a10, 40381030 <run+0xff0> (5400 <corpus-0x3fc9ac00>)
40381502:	1088a0        	and	a8, a8, a10
40381505:	1188f0        	slli	a8, a8, 1
40381508:	208980        	or	a8, a9, a8
4038150b:	418b80        	srli	a8, a8, 11
4038150e:	f91c      	movi.n	a9, 31
40381510:	10a390        	and	a10, a3, a9
40381513:	419330        	srli	a9, a3, 3
40381516:	fec4b1        	l32r	a11, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
40381519:	1099b0        	and	a9, a9, a11
4038151c:	929a      	add.n	a9, a2, a9
4038151e:	0b7a16        	beqz	a10, 403815d9 <gz_distance+0x121>
40381521:	401a00        	ssl	a10
40381524:	a1b800        	sll	a11, a8
40381527:	09c8      	l32i.n	a12, a9, 0
40381529:	20bcb0        	or	a11, a12, a11
4038152c:	09b9      	s32i.n	a11, a9, 0
4038152e:	cb1c      	movi.n	a11, 28
40381530:	0c3ab7        	bltu	a10, a11, 40381540 <gz_distance+0x88>
40381533:	0b2c      	movi.n	a11, 32
40381535:	c0aba0        	sub	a10, a11, a10
40381538:	400a00        	ssr	a10
4038153b:	918080        	srl	a8, a8
4038153e:	1989      	s32i.n	a8, a9, 4
40381540:	235b      	addi.n	a2, a3, 5
40381542:	f01d      	retw.n
40381544:	080c      	movi.n	a8, 0
40381546:	3a0c      	movi.n	a10, 3
40381548:	08bd      	mov.n	a11, a8
4038154a:	881b      	addi.n	a8, a8, 1
4038154c:	400800        	ssr	a8
4038154f:	91c090        	srl	a12, a9
40381552:	bb2b      	addi.n	a11, a11, 2
40381554:	f23ac7        	bltu	a10, a12, 4038154a <gz_distance+0x92>
40381557:	acba      	add.n	a10, a12, a11
40381559:	11ba80        	slli	a11, a10, 8
4038155c:	feafc1        	l32r	a12, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
4038155f:	10aac0        	and	a10, a10, a12
40381562:	41a8a0        	srli	a10, a10, 8
40381565:	20aba0        	or	a10, a11, a10
40381568:	41b4a0        	srli	a11, a10, 4
4038156b:	feacc1        	l32r	a12, 4038101c <run+0xfdc> (f0f <corpus-0x3fc9f0f1>)
4038156e:	10bbc0        	and	a11, a11, a12
40381571:	10aac0        	and	a10, a10, a12
40381574:	11aac0        	slli	a10, a10, 4
40381577:	20aba0        	or	a10, a11, a10
4038157a:	41b2a0        	srli	a11, a10, 2
4038157d:	fea8c1        	l32r	a12, 40381020 <run+0xfe0> (3333 <corpus-0x3fc9cccd>)
40381580:	10bbc0        	and	a11, a11, a12
40381583:	10aac0        	and	a10, a10, a12
40381586:	11aae0        	slli	a10, a10, 2
40381589:	20aba0        	or	a10, a11, a10
4038158c:	41b1a0        	srli	a11, a10, 1
4038158f:	feabc1        	l32r	a12, 4038103c <run+0xffc> (5000 <corpus-0x3fc9b000>)
40381592:	10bbc0        	and	a11, a11, a12
40381595:	fea6c1        	l32r	a12, 40381030 <run+0xff0> (5400 <corpus-0x3fc9ac00>)
40381598:	10aac0        	and	a10, a10, a12
4038159b:	11aaf0        	slli	a10, a10, 1
4038159e:	20aba0        	or	a10, a11, a10
403815a1:	41aba0        	srli	a10, a10, 11
403815a4:	fb1c      	movi.n	a11, 31
403815a6:	10d3b0        	and	a13, a3, a11
403815a9:	41c330        	srli	a12, a3, 3
403815ac:	fe9fe1        	l32r	a14, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
403815af:	10cce0        	and	a12, a12, a14
403815b2:	c2ca      	add.n	a12, a2, a12
403815b4:	027d16        	beqz	a13, 403815df <gz_distance+0x127>
403815b7:	401d00        	ssl	a13
403815ba:	a1ea00        	sll	a14, a10
403815bd:	0cf8      	l32i.n	a15, a12, 0
403815bf:	20efe0        	or	a14, a15, a14
403815c2:	0ce9      	s32i.n	a14, a12, 0
403815c4:	ce1c      	movi.n	a14, 28
403815c6:	173de7        	bltu	a13, a14, 403815e1 <gz_distance+0x129>
403815c9:	0e2c      	movi.n	a14, 32
403815cb:	c0ded0        	sub	a13, a14, a13
403815ce:	400d00        	ssr	a13
403815d1:	91a0a0        	srl	a10, a10
403815d4:	1ca9      	s32i.n	a10, a12, 4
403815d6:	0001c6        	j	403815e1 <gz_distance+0x129>
403815d9:	0989      	s32i.n	a8, a9, 0
403815db:	235b      	addi.n	a2, a3, 5
403815dd:	f01d      	retw.n
403815df:	0ca9      	s32i.n	a10, a12, 0
403815e1:	a35b      	addi.n	a10, a3, 5
403815e3:	10bab0        	and	a11, a10, a11
403815e6:	fc7c      	movi.n	a12, -1
403815e8:	401800        	ssl	a8
403815eb:	a1dc00        	sll	a13, a12
403815ee:	30cdc0        	xor	a12, a13, a12
403815f1:	1099c0        	and	a9, a9, a12
403815f4:	41c5a0        	srli	a12, a10, 5
403815f7:	a0cc20        	addx4	a12, a12, a2
403815fa:	004b16        	beqz	a11, 40381602 <gz_distance+0x14a>
403815fd:	0cd8      	l32i.n	a13, a12, 0
403815ff:	000046        	j	40381604 <gz_distance+0x14c>
40381602:	0d0c      	movi.n	a13, 0
40381604:	401b00        	ssl	a11
40381607:	a1e900        	sll	a14, a9
4038160a:	20dde0        	or	a13, a13, a14
4038160d:	0cd9      	s32i.n	a13, a12, 0
4038160f:	db8a      	add.n	a13, a11, a8
40381611:	1e2c      	movi.n	a14, 33
40381613:	0c3de7        	bltu	a13, a14, 40381623 <gz_distance+0x16b>
40381616:	0d2c      	movi.n	a13, 32
40381618:	c0bdb0        	sub	a11, a13, a11
4038161b:	400b00        	ssr	a11
4038161e:	919090        	srl	a9, a9
40381621:	1c99      	s32i.n	a9, a12, 4
40381623:	2a8a      	add.n	a2, a10, a8
40381625:	f01d      	retw.n
	...

40381628 <gz_block>:
40381628:	00a136        	entry	a1, 80
4038162b:	6149      	s32i.n	a4, a1, 24
4038162d:	080c      	movi.n	a8, 0
4038162f:	fe8491        	l32r	a9, 40381040 <run+0x1000> (1000 <corpus-0x3fc9f000>)
40381632:	08ad      	mov.n	a10, a8
40381634:	b5aa      	add.n	a11, a5, a10
40381636:	0b89      	s32i.n	a8, a11, 0
40381638:	aa4b      	addi.n	a10, a10, 4
4038163a:	f69a97        	bne	a10, a9, 40381634 <gz_block+0xc>
4038163d:	61a8      	l32i.n	a10, a1, 24
4038163f:	2a88      	l32i.n	a8, a10, 8
40381641:	fe8091        	l32r	a9, 40381044 <run+0x1004> (30000 <corpus-0x3fc70000>)
40381644:	208890        	or	a8, a8, a9
40381647:	2a89      	s32i.n	a8, a10, 8
40381649:	167316        	beqz	a3, 403817b4 <gz_block+0x18c>
4038164c:	4159      	s32i.n	a5, a1, 16
4038164e:	3b5c      	movi.n	a11, 83
40381650:	060c      	movi.n	a6, 0
40381652:	841c      	movi.n	a4, 24
40381654:	ffa082        	movi	a8, 255
40381657:	8189      	s32i.n	a8, a1, 32
40381659:	fba082        	movi	a8, 251
4038165c:	3189      	s32i.n	a8, a1, 12
4038165e:	c57c      	movi.n	a5, -4
40381660:	f81c      	movi.n	a8, 31
40381662:	5189      	s32i.n	a8, a1, 20
40381664:	ffa382        	movi	a8, 0x3ff
40381667:	2189      	s32i.n	a8, a1, 8
40381669:	7139      	s32i.n	a3, a1, 28
4038166b:	000a06        	j	40381697 <gz_block+0x6f>
4038166e:	1196d0        	slli	a9, a6, 3
40381671:	109940        	and	a9, a9, a4
40381674:	0888      	l32i.n	a8, a8, 0
40381676:	400900        	ssr	a9
40381679:	918080        	srl	a8, a8
4038167c:	8198      	l32i.n	a9, a1, 32
4038167e:	10c890        	and	a12, a8, a9
40381681:	fe6d81        	l32r	a8, 40381038 <run+0xff8> (403811c0 <gz_symbol>)
40381684:	61a8      	l32i.n	a10, a1, 24
40381686:	0008e0        	callx8	a8
40381689:	0abd      	mov.n	a11, a10
4038168b:	170c      	movi.n	a7, 1
4038168d:	676a      	add.n	a6, a7, a6
4038168f:	7138      	l32i.n	a3, a1, 28
40381691:	023637        	bltu	a6, a3, 40381697 <gz_block+0x6f>
40381694:	003e06        	j	40381790 <gz_block+0x168>
40381697:	418260        	srli	a8, a6, 2
4038169a:	c62b      	addi.n	a12, a6, 2
4038169c:	a08820        	addx4	a8, a8, a2
4038169f:	cbbc37        	bgeu	a12, a3, 4038166e <gz_block+0x46>
403816a2:	0b3d      	mov.n	a3, a11
403816a4:	11a6d0        	slli	a10, a6, 3
403816a7:	109a40        	and	a9, a10, a4
403816aa:	08d8      	l32i.n	a13, a8, 0
403816ac:	400900        	ssr	a9
403816af:	91d0d0        	srl	a13, a13
403816b2:	81b8      	l32i.n	a11, a1, 32
403816b4:	10ddb0        	and	a13, a13, a11
403816b7:	31e8      	l32i.n	a14, a1, 12
403816b9:	82dde0        	mull	a13, a13, a14
403816bc:	761b      	addi.n	a7, a6, 1
403816be:	11e7d0        	slli	a14, a7, 3
403816c1:	10ee40        	and	a14, a14, a4
403816c4:	10f750        	and	a15, a7, a5
403816c7:	f2fa      	add.n	a15, a2, a15
403816c9:	0ff8      	l32i.n	a15, a15, 0
403816cb:	400e00        	ssr	a14
403816ce:	91e0f0        	srl	a14, a15
403816d1:	10eeb0        	and	a14, a14, a11
403816d4:	51f8      	l32i.n	a15, a1, 20
403816d6:	82eef0        	mull	a14, a14, a15
403816d9:	deda      	add.n	a13, a14, a13
403816db:	11ecd0        	slli	a14, a12, 3
403816de:	10ee40        	and	a14, a14, a4
403816e1:	10cc50        	and	a12, a12, a5
403816e4:	c2ca      	add.n	a12, a2, a12
403816e6:	0cc8      	l32i.n	a12, a12, 0
403816e8:	400e00        	ssr	a14
403816eb:	91c0c0        	srl	a12, a12
403816ee:	10ccb0        	and	a12, a12, a11
403816f1:	cdca      	add.n	a12, a13, a12
403816f3:	21b8      	l32i.n	a11, a1, 8
403816f5:	10ccb0        	and	a12, a12, a11
403816f8:	41b8      	l32i.n	a11, a1, 16
403816fa:	a0ccb0        	addx4	a12, a12, a11
403816fd:	0cb8      	l32i.n	a11, a12, 0
403816ff:	0c79      	s32i.n	a7, a12, 0
40381701:	053b16        	beqz	a11, 40381758 <gz_block+0x130>
40381704:	1179      	s32i.n	a7, a1, 4
40381706:	8c7c      	movi.n	a12, -8
40381708:	b0cbc0        	addx8	a12, a11, a12
4038170b:	01b9      	s32i.n	a11, a1, 0
4038170d:	db0b      	addi.n	a13, a11, -1
4038170f:	0e0c      	movi.n	a14, 0
40381711:	10fa40        	and	a15, a10, a4
40381714:	76ea      	add.n	a7, a6, a14
40381716:	107750        	and	a7, a7, a5
40381719:	727a      	add.n	a7, a2, a7
4038171b:	0778      	l32i.n	a7, a7, 0
4038171d:	400f00        	ssr	a15
40381720:	91f070        	srl	a15, a7
40381723:	107c40        	and	a7, a12, a4
40381726:	bdea      	add.n	a11, a13, a14
40381728:	10bb50        	and	a11, a11, a5
4038172b:	b2ba      	add.n	a11, a2, a11
4038172d:	0bb8      	l32i.n	a11, a11, 0
4038172f:	400700        	ssr	a7
40381732:	91b0b0        	srl	a11, a11
40381735:	30bbf0        	xor	a11, a11, a15
40381738:	81f8      	l32i.n	a15, a1, 32
4038173a:	10bbf0        	and	a11, a11, a15
4038173d:	01cb56        	bnez	a11, 4038175d <gz_block+0x135>
40381740:	7e1b      	addi.n	a7, a14, 1
40381742:	00a1b2        	movi	a11, 0x100
40381745:	163be7        	bltu	a11, a14, 4038175f <gz_block+0x137>
40381748:	b76a      	add.n	a11, a7, a6
4038174a:	cc8b      	addi.n	a12, a12, 8
4038174c:	aa8b      	addi.n	a10, a10, 8
4038174e:	07ed      	mov.n	a14, a7
40381750:	71f8      	l32i.n	a15, a1, 28
40381752:	bb3bf7        	bltu	a11, a15, 40381711 <gz_block+0xe9>
40381755:	000186        	j	4038175f <gz_block+0x137>
40381758:	03bd      	mov.n	a11, a3
4038175a:	ffc586        	j	40381674 <gz_block+0x4c>
4038175d:	0e7d      	mov.n	a7, a14
4038175f:	03bd      	mov.n	a11, a3
40381761:	0237f6        	bgeui	a7, 3, 40381767 <gz_block+0x13f>
40381764:	ffc306        	j	40381674 <gz_block+0x4c>
40381767:	fe3881        	l32r	a8, 40381048 <run+0x1008> (403813ec <gz_length>)
4038176a:	6138      	l32i.n	a3, a1, 24
4038176c:	03ad      	mov.n	a10, a3
4038176e:	07cd      	mov.n	a12, a7
40381770:	0008e0        	callx8	a8
40381773:	0abd      	mov.n	a11, a10
40381775:	1188      	l32i.n	a8, a1, 4
40381777:	0198      	l32i.n	a9, a1, 0
40381779:	c0c890        	sub	a12, a8, a9
4038177c:	fe3481        	l32r	a8, 4038104c <run+0x100c> (403814b8 <gz_distance>)
4038177f:	03ad      	mov.n	a10, a3
40381781:	0008e0        	callx8	a8
40381784:	0abd      	mov.n	a11, a10
40381786:	676a      	add.n	a6, a7, a6
40381788:	7138      	l32i.n	a3, a1, 28
4038178a:	02b637        	bgeu	a6, a3, 40381790 <gz_block+0x168>
4038178d:	ffc186        	j	40381697 <gz_block+0x6f>
40381790:	5188      	l32i.n	a8, a1, 20
40381792:	109b80        	and	a9, a11, a8
40381795:	4183b0        	srli	a8, a11, 3
40381798:	fe24a1        	l32r	a10, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
4038179b:	1088a0        	and	a8, a8, a10
4038179e:	61a8      	l32i.n	a10, a1, 24
403817a0:	8a8a      	add.n	a8, a10, a8
403817a2:	006916        	beqz	a9, 403817ac <gz_block+0x184>
403817a5:	aa1c      	movi.n	a10, 26
403817a7:	0539a7        	bltu	a9, a10, 403817b0 <gz_block+0x188>
403817aa:	884b      	addi.n	a8, a8, 4
403817ac:	090c      	movi.n	a9, 0
403817ae:	0899      	s32i.n	a9, a8, 0
403817b0:	2b7b      	addi.n	a2, a11, 7
403817b2:	f01d      	retw.n
403817b4:	3b5c      	movi.n	a11, 83
403817b6:	2b7b      	addi.n	a2, a11, 7
403817b8:	f01d      	retw.n
	...

403817bc <gz_encode>:
403817bc:	006136        	entry	a1, 48
403817bf:	fe2081        	l32r	a8, 40381040 <run+0x1000> (1000 <corpus-0x3fc9f000>)
403817c2:	03b837        	bgeu	a8, a3, 403817c9 <gz_encode+0xd>
403817c5:	020c      	movi.n	a2, 0
403817c7:	f01d      	retw.n
403817c9:	fe1381        	l32r	a8, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
403817cc:	2489      	s32i.n	a8, a4, 8
403817ce:	070c      	movi.n	a7, 0
403817d0:	1479      	s32i.n	a7, a4, 4
403817d2:	fe1f81        	l32r	a8, 40381050 <run+0x1010> (88b1f <corpus-0x3fc174e1>)
403817d5:	0489      	s32i.n	a8, a4, 0
403817d7:	fe1f81        	l32r	a8, 40381054 <run+0x1014> (40381628 <gz_block>)
403817da:	02ad      	mov.n	a10, a2
403817dc:	03bd      	mov.n	a11, a3
403817de:	2149      	s32i.n	a4, a1, 8
403817e0:	04cd      	mov.n	a12, a4
403817e2:	05dd      	mov.n	a13, a5
403817e4:	0008e0        	callx8	a8
403817e7:	11a9      	s32i.n	a10, a1, 4
403817e9:	8a7b      	addi.n	a8, a10, 7
403817eb:	0189      	s32i.n	a8, a1, 0
403817ed:	fe0541        	l32r	a4, 40381004 <run+0xfc4> (76dc419 <corpus-0x385c3be7>)
403817f0:	fe06b1        	l32r	a11, 40381008 <run+0xfc8> (edb8832 <corpus-0x30ee77ce>)
403817f3:	fe06c1        	l32r	a12, 4038100c <run+0xfcc> (1db71064 <corpus-0x2212ef9c>)
403817f6:	fe06d1        	l32r	a13, 40381010 <run+0xfd0> (3b6e20c8 <corpus-0x45bdf38>)
403817f9:	fe01e1        	l32r	a14, 40381000 <run+0xfc0> (edb88320 <gz_match+0xad8062cc>)
403817fc:	05fd      	mov.n	a15, a5
403817fe:	016730        	slli	a6, a7, 29
40381801:	316f60        	srai	a6, a6, 31
40381804:	106640        	and	a6, a6, a4
40381807:	019740        	slli	a9, a7, 28
4038180a:	319f90        	srai	a9, a9, 31
4038180d:	1099b0        	and	a9, a9, a11
40381810:	309960        	xor	a9, a9, a6
40381813:	016750        	slli	a6, a7, 27
40381816:	316f60        	srai	a6, a6, 31
40381819:	1066c0        	and	a6, a6, a12
4038181c:	309960        	xor	a9, a9, a6
4038181f:	016760        	slli	a6, a7, 26
40381822:	316f60        	srai	a6, a6, 31
40381825:	1066d0        	and	a6, a6, a13
40381828:	309960        	xor	a9, a9, a6
4038182b:	016720        	slli	a6, a7, 30
4038182e:	316f60        	srai	a6, a6, 31
40381831:	1066e0        	and	a6, a6, a14
40381834:	1a0c      	movi.n	a10, 1
40381836:	10a7a0        	and	a10, a7, a10
40381839:	60a0a0        	neg	a10, a10
4038183c:	10aae0        	and	a10, a10, a14
4038183f:	418170        	srli	a8, a7, 1
40381842:	308a80        	xor	a8, a10, a8
40381845:	41a180        	srli	a10, a8, 1
40381848:	30aa60        	xor	a10, a10, a6
4038184b:	4166a0        	srli	a6, a10, 6
4038184e:	309960        	xor	a9, a9, a6
40381851:	018860        	slli	a8, a8, 26
40381854:	318f80        	srai	a8, a8, 31
40381857:	fdef61        	l32r	a6, 40381014 <run+0xfd4> (76dc4190 <gz_match+0x36a4213c>)
4038185a:	108860        	and	a8, a8, a6
4038185d:	308980        	xor	a8, a9, a8
40381860:	019a60        	slli	a9, a10, 26
40381863:	319f90        	srai	a9, a9, 31
40381866:	1099e0        	and	a9, a9, a14
40381869:	308890        	xor	a8, a8, a9
4038186c:	0f89      	s32i.n	a8, a15, 0
4038186e:	ff4b      	addi.n	a15, a15, 4
40381870:	771b      	addi.n	a7, a7, 1
40381872:	88f766        	bnei	a7, 0x100, 403817fe <gz_encode+0x42>
40381875:	8b7c      	movi.n	a11, -8
40381877:	881c      	movi.n	a8, 24
40381879:	03c316        	beqz	a3, 403818b9 <gz_encode+0xfd>
4038187c:	fc7c      	movi.n	a12, -1
4038187e:	0d0c      	movi.n	a13, 0
40381880:	ce7c      	movi.n	a14, -4
40381882:	ffa0f2        	movi	a15, 255
40381885:	0d7d      	mov.n	a7, a13
40381887:	2148      	l32i.n	a4, a1, 8
40381889:	109d80        	and	a9, a13, a8
4038188c:	10a7e0        	and	a10, a7, a14
4038188f:	a2aa      	add.n	a10, a2, a10
40381891:	0aa8      	l32i.n	a10, a10, 0
40381893:	400900        	ssr	a9
40381896:	9190a0        	srl	a9, a10
40381899:	3099c0        	xor	a9, a9, a12
4038189c:	1099f0        	and	a9, a9, a15
4038189f:	a09950        	addx4	a9, a9, a5
403818a2:	0998      	l32i.n	a9, a9, 0
403818a4:	41a8c0        	srli	a10, a12, 8
403818a7:	30c9a0        	xor	a12, a9, a10
403818aa:	dd8b      	addi.n	a13, a13, 8
403818ac:	771b      	addi.n	a7, a7, 1
403818ae:	d79377        	bne	a3, a7, 40381889 <gz_encode+0xcd>
403818b1:	f97c      	movi.n	a9, -1
403818b3:	30ec90        	xor	a14, a12, a9
403818b6:	0000c6        	j	403818bd <gz_encode+0x101>
403818b9:	0e0c      	movi.n	a14, 0
403818bb:	2148      	l32i.n	a4, a1, 8
403818bd:	01a8      	l32i.n	a10, a1, 0
403818bf:	10bab0        	and	a11, a10, a11
403818c2:	10ca80        	and	a12, a10, a8
403818c5:	fde491        	l32r	a9, 40381058 <run+0x1018> (ffff <corpus-0x3fc90001>)
403818c8:	10fe90        	and	a15, a14, a9
403818cb:	4193a0        	srli	a9, a10, 3
403818ce:	fdd6d1        	l32r	a13, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
403818d1:	1099d0        	and	a9, a9, a13
403818d4:	749a      	add.n	a7, a4, a9
403818d6:	191c      	movi.n	a9, 17
403818d8:	01fc16        	beqz	a12, 403818fb <gz_encode+0x13f>
403818db:	401c00        	ssl	a12
403818de:	a1af00        	sll	a10, a15
403818e1:	0768      	l32i.n	a6, a7, 0
403818e3:	20a6a0        	or	a10, a6, a10
403818e6:	07a9      	s32i.n	a10, a7, 0
403818e8:	113c97        	bltu	a12, a9, 403818fd <gz_encode+0x141>
403818eb:	0a2c      	movi.n	a10, 32
403818ed:	c0aac0        	sub	a10, a10, a12
403818f0:	400a00        	ssr	a10
403818f3:	91a0f0        	srl	a10, a15
403818f6:	17a9      	s32i.n	a10, a7, 4
403818f8:	000046        	j	403818fd <gz_encode+0x141>
403818fb:	07f9      	s32i.n	a15, a7, 0
403818fd:	0a1c      	movi.n	a10, 16
403818ff:	400a00        	ssr	a10
40381902:	91e0e0        	srl	a14, a14
40381905:	10cba2        	addi	a10, a11, 16
40381908:	107a80        	and	a7, a10, a8
4038190b:	41a3a0        	srli	a10, a10, 3
4038190e:	10aad0        	and	a10, a10, a13
40381911:	f4aa      	add.n	a15, a4, a10
40381913:	01f716        	beqz	a7, 40381936 <gz_encode+0x17a>
40381916:	401700        	ssl	a7
40381919:	a1ae00        	sll	a10, a14
4038191c:	0f68      	l32i.n	a6, a15, 0
4038191e:	20a6a0        	or	a10, a6, a10
40381921:	0fa9      	s32i.n	a10, a15, 0
40381923:	113797        	bltu	a7, a9, 40381938 <gz_encode+0x17c>
40381926:	0a2c      	movi.n	a10, 32
40381928:	c0aa70        	sub	a10, a10, a7
4038192b:	400a00        	ssr	a10
4038192e:	91a0e0        	srl	a10, a14
40381931:	1fa9      	s32i.n	a10, a15, 4
40381933:	000046        	j	40381938 <gz_encode+0x17c>
40381936:	0fe9      	s32i.n	a14, a15, 0
40381938:	11f8      	l32i.n	a15, a1, 4
4038193a:	27cfa2        	addi	a10, a15, 39
4038193d:	41a3a0        	srli	a10, a10, 3
40381940:	10aad0        	and	a10, a10, a13
40381943:	d4aa      	add.n	a13, a4, a10
40381945:	033c16        	beqz	a12, 4038197c <gz_encode+0x1c0>
40381948:	401c00        	ssl	a12
4038194b:	a1a300        	sll	a10, a3
4038194e:	0de8      	l32i.n	a14, a13, 0
40381950:	20aea0        	or	a10, a14, a10
40381953:	0da9      	s32i.n	a10, a13, 0
40381955:	0c3c97        	bltu	a12, a9, 40381965 <gz_encode+0x1a9>
40381958:	0a2c      	movi.n	a10, 32
4038195a:	c0aac0        	sub	a10, a10, a12
4038195d:	400a00        	ssr	a10
40381960:	91a030        	srl	a10, a3
40381963:	1da9      	s32i.n	a10, a13, 4
40381965:	30cba2        	addi	a10, a11, 48
40381968:	10ba80        	and	a11, a10, a8
4038196b:	4185a0        	srli	a8, a10, 5
4038196e:	018b16        	beqz	a11, 4038198a <gz_encode+0x1ce>
40381971:	1c3b97        	bltu	a11, a9, 40381991 <gz_encode+0x1d5>
40381974:	a08840        	addx4	a8, a8, a4
40381977:	884b      	addi.n	a8, a8, 4
40381979:	000406        	j	4038198d <gz_encode+0x1d1>
4038197c:	0d39      	s32i.n	a3, a13, 0
4038197e:	30cba2        	addi	a10, a11, 48
40381981:	10ba80        	and	a11, a10, a8
40381984:	4185a0        	srli	a8, a10, 5
40381987:	fe6b56        	bnez	a11, 40381971 <gz_encode+0x1b5>
4038198a:	a08840        	addx4	a8, a8, a4
4038198d:	090c      	movi.n	a9, 0
4038198f:	0899      	s32i.n	a9, a8, 0
40381991:	47cf82        	addi	a8, a15, 71
40381994:	412380        	srli	a2, a8, 3
40381997:	f01d      	retw.n
40381999:	000000        	ill

4038199c <gz_get>:
4038199c:	004136        	entry	a1, 32
4038199f:	f81c      	movi.n	a8, 31
403819a1:	109380        	and	a9, a3, a8
403819a4:	418330        	srli	a8, a3, 3
403819a7:	fda0a1        	l32r	a10, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
403819aa:	1088a0        	and	a8, a8, a10
403819ad:	a28a      	add.n	a10, a2, a8
403819af:	0a88      	l32i.n	a8, a10, 0
403819b1:	400900        	ssr	a9
403819b4:	918080        	srl	a8, a8
403819b7:	b94a      	add.n	a11, a9, a4
403819b9:	1c2c      	movi.n	a12, 33
403819bb:	0f3bc7        	bltu	a11, a12, 403819ce <gz_get+0x32>
403819be:	0b2c      	movi.n	a11, 32
403819c0:	c09b90        	sub	a9, a11, a9
403819c3:	1aa8      	l32i.n	a10, a10, 4
403819c5:	401900        	ssl	a9
403819c8:	a19a00        	sll	a9, a10
403819cb:	208980        	or	a8, a9, a8
403819ce:	f97c      	movi.n	a9, -1
403819d0:	401400        	ssl	a4
403819d3:	a1a900        	sll	a10, a9
403819d6:	309a90        	xor	a9, a10, a9
403819d9:	102890        	and	a2, a8, a9
403819dc:	f01d      	retw.n
	...

403819e0 <gz_read_length>:
403819e0:	004136        	entry	a1, 32
403819e3:	1da182        	movi	a8, 0x11d
403819e6:	049487        	bne	a4, a8, 403819ee <gz_read_length+0xe>
403819e9:	02a122        	movi	a2, 0x102
403819ec:	f01d      	retw.n
403819ee:	08a182        	movi	a8, 0x108
403819f1:	063847        	bltu	a8, a4, 403819fb <gz_read_length+0x1b>
403819f4:	02af82        	movi	a8, -254
403819f7:	248a      	add.n	a2, a4, a8
403819f9:	f01d      	retw.n
403819fb:	ffae82        	movi	a8, 0xfffffeff
403819fe:	848a      	add.n	a8, a4, a8
40381a00:	390c      	movi.n	a9, 3
40381a02:	109890        	and	a9, a8, a9
40381a05:	4a0c      	movi.n	a10, 4
40381a07:	20a9a0        	or	a10, a9, a10
40381a0a:	418280        	srli	a8, a8, 2
40381a0d:	980b      	addi.n	a9, a8, -1
40381a0f:	401900        	ssl	a9
40381a12:	a18a00        	sll	a8, a10
40381a15:	fa1c      	movi.n	a10, 31
40381a17:	10b3a0        	and	a11, a3, a10
40381a1a:	41a330        	srli	a10, a3, 3
40381a1d:	fd82c1        	l32r	a12, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
40381a20:	10aac0        	and	a10, a10, a12
40381a23:	c2aa      	add.n	a12, a2, a10
40381a25:	0ca8      	l32i.n	a10, a12, 0
40381a27:	400b00        	ssr	a11
40381a2a:	91a0a0        	srl	a10, a10
40381a2d:	d9ba      	add.n	a13, a9, a11
40381a2f:	1e2c      	movi.n	a14, 33
40381a31:	0f3de7        	bltu	a13, a14, 40381a44 <gz_read_length+0x64>
40381a34:	0d2c      	movi.n	a13, 32
40381a36:	c0bdb0        	sub	a11, a13, a11
40381a39:	1cc8      	l32i.n	a12, a12, 4
40381a3b:	401b00        	ssl	a11
40381a3e:	a1bc00        	sll	a11, a12
40381a41:	20aba0        	or	a10, a11, a10
40381a44:	fb7c      	movi.n	a11, -1
40381a46:	401900        	ssl	a9
40381a49:	a19b00        	sll	a9, a11
40381a4c:	3099b0        	xor	a9, a9, a11
40381a4f:	109a90        	and	a9, a10, a9
40381a52:	889a      	add.n	a8, a8, a9
40381a54:	283b      	addi.n	a2, a8, 3
40381a56:	f01d      	retw.n

40381a58 <gz_unpack>:
40381a58:	00c136        	entry	a1, 96
40381a5b:	7159      	s32i.n	a5, a1, 28
40381a5d:	b129      	s32i.n	a2, a1, 44
40381a5f:	485c      	movi.n	a8, 84
40381a61:	6139      	s32i.n	a3, a1, 24
40381a63:	02b387        	bgeu	a3, a8, 40381a69 <gz_unpack+0x11>
40381a66:	00d546        	j	40381dbf <gz_unpack+0x367>
40381a69:	090c      	movi.n	a9, 0
40381a6b:	375c      	movi.n	a7, 83
40381a6d:	f81c      	movi.n	a8, 31
40381a6f:	a189      	s32i.n	a8, a1, 40
40381a71:	fd6d81        	l32r	a8, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
40381a74:	9189      	s32i.n	a8, a1, 36
40381a76:	8c1c      	movi.n	a12, 24
40381a78:	082c      	movi.n	a8, 32
40381a7a:	4189      	s32i.n	a8, a1, 16
40381a7c:	fd7881        	l32r	a8, 4038105c <run+0x101c> (f00 <corpus-0x3fc9f100>)
40381a7f:	5189      	s32i.n	a8, a1, 20
40381a81:	00a182        	movi	a8, 0x100
40381a84:	c189      	s32i.n	a8, a1, 48
40381a86:	000346        	j	40381a97 <gz_unpack+0x3f>
40381a89:	0859      	s32i.n	a5, a8, 0
40381a8b:	991b      	addi.n	a9, a9, 1
40381a8d:	068d      	mov.n	a8, a6
40381a8f:	61a8      	l32i.n	a10, a1, 24
40381a91:	0237a7        	bltu	a7, a10, 40381a97 <gz_unpack+0x3f>
40381a94:	00ca46        	j	40381dc1 <gz_unpack+0x369>
40381a97:	a188      	l32i.n	a8, a1, 40
40381a99:	10a780        	and	a10, a7, a8
40381a9c:	418370        	srli	a8, a7, 3
40381a9f:	91b8      	l32i.n	a11, a1, 36
40381aa1:	1088b0        	and	a8, a8, a11
40381aa4:	b1b8      	l32i.n	a11, a1, 44
40381aa6:	bb8a      	add.n	a11, a11, a8
40381aa8:	0b88      	l32i.n	a8, a11, 0
40381aaa:	400a00        	ssr	a10
40381aad:	918080        	srl	a8, a8
40381ab0:	0f3ac7        	bltu	a10, a12, 40381ac3 <gz_unpack+0x6b>
40381ab3:	41d8      	l32i.n	a13, a1, 16
40381ab5:	c0ada0        	sub	a10, a13, a10
40381ab8:	1bb8      	l32i.n	a11, a11, 4
40381aba:	401a00        	ssl	a10
40381abd:	a1ab00        	sll	a10, a11
40381ac0:	208a80        	or	a8, a10, a8
40381ac3:	11a8c0        	slli	a10, a8, 4
40381ac6:	51b8      	l32i.n	a11, a1, 20
40381ac8:	10aab0        	and	a10, a10, a11
40381acb:	c1b8      	l32i.n	a11, a1, 48
40381acd:	10b8b0        	and	a11, a8, a11
40381ad0:	41b8b0        	srli	a11, a11, 8
40381ad3:	118880        	slli	a8, a8, 8
40381ad6:	2088b0        	or	a8, a8, a11
40381ad9:	fd61b1        	l32r	a11, 40381060 <run+0x1020> (f01 <corpus-0x3fc9f0ff>)
40381adc:	1088b0        	and	a8, a8, a11
40381adf:	1188c0        	slli	a8, a8, 4
40381ae2:	208a80        	or	a8, a10, a8
40381ae5:	41a280        	srli	a10, a8, 2
40381ae8:	fd5fb1        	l32r	a11, 40381064 <run+0x1024> (3300 <corpus-0x3fc9cd00>)
40381aeb:	10aab0        	and	a10, a10, a11
40381aee:	fd5eb1        	l32r	a11, 40381068 <run+0x1028> (3310 <corpus-0x3fc9ccf0>)
40381af1:	1088b0        	and	a8, a8, a11
40381af4:	1188e0        	slli	a8, a8, 2
40381af7:	208a80        	or	a8, a10, a8
40381afa:	41a180        	srli	a10, a8, 1
40381afd:	fd4bb1        	l32r	a11, 4038102c <run+0xfec> (5500 <corpus-0x3fc9ab00>)
40381b00:	10aab0        	and	a10, a10, a11
40381b03:	fd4cb1        	l32r	a11, 40381034 <run+0xff4> (5540 <corpus-0x3fc9aac0>)
40381b06:	1088b0        	and	a8, a8, a11
40381b09:	1188f0        	slli	a8, a8, 1
40381b0c:	20aa80        	or	a10, a10, a8
40381b0f:	fd5781        	l32r	a8, 4038106c <run+0x102c> (3000 <corpus-0x3fc9d000>)
40381b12:	2b3a87        	bltu	a10, a8, 40381b41 <gz_unpack+0xe9>
40381b15:	41d7a0        	srli	a13, a10, 7
40381b18:	a0cdb2        	addi	a11, a13, -96
40381b1b:	20a1e2        	movi	a14, 0x120
40381b1e:	2d3be7        	bltu	a11, a14, 40381b4f <gz_unpack+0xf7>
40381b21:	f0a1f2        	movi	a15, 0x1f0
40381b24:	10fdf0        	and	a15, a13, a15
40381b27:	80a162        	movi	a6, 0x180
40381b2a:	2f1f67        	beq	a15, a6, 40381b5d <gz_unpack+0x105>
40381b2d:	fd5031        	l32r	a3, 40381070 <run+0x1030> (c780 <corpus-0x3fc93880>)
40381b30:	3133a7        	bltu	a3, a10, 40381b65 <gz_unpack+0x10d>
40381b33:	333a87        	bltu	a10, a8, 40381b6a <gz_unpack+0x112>
40381b36:	050c      	movi.n	a5, 0
40381b38:	4128a0        	srli	a2, a10, 8
40381b3b:	393be7        	bltu	a11, a14, 40381b78 <gz_unpack+0x120>
40381b3e:	000e46        	j	40381b7b <gz_unpack+0x123>
40381b41:	777b      	addi.n	a7, a7, 7
40381b43:	41d7a0        	srli	a13, a10, 7
40381b46:	a0cdb2        	addi	a11, a13, -96
40381b49:	20a1e2        	movi	a14, 0x120
40381b4c:	d1bbe7        	bgeu	a11, a14, 40381b21 <gz_unpack+0xc9>
40381b4f:	778b      	addi.n	a7, a7, 8
40381b51:	f0a1f2        	movi	a15, 0x1f0
40381b54:	10fdf0        	and	a15, a13, a15
40381b57:	80a162        	movi	a6, 0x180
40381b5a:	cf9f67        	bne	a15, a6, 40381b2d <gz_unpack+0xd5>
40381b5d:	778b      	addi.n	a7, a7, 8
40381b5f:	fd4431        	l32r	a3, 40381070 <run+0x1030> (c780 <corpus-0x3fc93880>)
40381b62:	cdb3a7        	bgeu	a3, a10, 40381b33 <gz_unpack+0xdb>
40381b65:	779b      	addi.n	a7, a7, 9
40381b67:	cbba87        	bgeu	a10, a8, 40381b36 <gz_unpack+0xde>
40381b6a:	4159a0        	srli	a5, a10, 9
40381b6d:	c128      	l32i.n	a2, a1, 48
40381b6f:	205520        	or	a5, a5, a2
40381b72:	4128a0        	srli	a2, a10, 8
40381b75:	02bbe7        	bgeu	a11, a14, 40381b7b <gz_unpack+0x123>
40381b78:	d0c252        	addi	a5, a2, -48
40381b7b:	081f67        	beq	a15, a6, 40381b87 <gz_unpack+0x12f>
40381b7e:	0b33a7        	bltu	a3, a10, 40381b8d <gz_unpack+0x135>
40381b81:	11f566        	bnei	a5, 0x100, 40381b96 <gz_unpack+0x13e>
40381b84:	0090c6        	j	40381dcb <gz_unpack+0x373>
40381b87:	58c252        	addi	a5, a2, 88
40381b8a:	f3b3a7        	bgeu	a3, a10, 40381b81 <gz_unpack+0x129>
40381b8d:	ffdd52        	addmi	a5, a13, 0xffffff00
40381b90:	02f566        	bnei	a5, 0x100, 40381b96 <gz_unpack+0x13e>
40381b93:	008d06        	j	40381dcb <gz_unpack+0x373>
40381b96:	060c      	movi.n	a6, 0
40381b98:	1da1b2        	movi	a11, 0x11d
40381b9b:	02bb57        	bgeu	a11, a5, 40381ba1 <gz_unpack+0x149>
40381b9e:	0088c6        	j	40381dc5 <gz_unpack+0x36d>
40381ba1:	ffa0d2        	movi	a13, 255
40381ba4:	243d57        	bltu	a13, a5, 40381bcc <gz_unpack+0x174>
40381ba7:	7188      	l32i.n	a8, a1, 28
40381ba9:	023987        	bltu	a9, a8, 40381baf <gz_unpack+0x157>
40381bac:	008546        	j	40381dc5 <gz_unpack+0x36d>
40381baf:	1189d0        	slli	a8, a9, 3
40381bb2:	10a8c0        	and	a10, a8, a12
40381bb5:	418580        	srli	a8, a8, 5
40381bb8:	a08840        	addx4	a8, a8, a4
40381bbb:	ecaa16        	beqz	a10, 40381a89 <gz_unpack+0x31>
40381bbe:	401a00        	ssl	a10
40381bc1:	a1a500        	sll	a10, a5
40381bc4:	08b8      	l32i.n	a11, a8, 0
40381bc6:	205ba0        	or	a5, a11, a10
40381bc9:	ffaf06        	j	40381a89 <gz_unpack+0x31>
40381bcc:	ffaee2        	movi	a14, 0xfffffeff
40381bcf:	08a132        	movi	a3, 0x108
40381bd2:	fa7c      	movi.n	a10, -1
40381bd4:	81a9      	s32i.n	a10, a1, 32
40381bd6:	0215b7        	beq	a5, a11, 40381bdc <gz_unpack+0x184>
40381bd9:	005286        	j	40381d27 <gz_unpack+0x2cf>
40381bdc:	02a1a2        	movi	a10, 0x102
40381bdf:	020c      	movi.n	a2, 0
40381be1:	0215b7        	beq	a5, a11, 40381be7 <gz_unpack+0x18f>
40381be4:	0071c6        	j	40381daf <gz_unpack+0x357>
40381be7:	02bd      	mov.n	a11, a2
40381be9:	013357        	bltu	a3, a5, 40381bee <gz_unpack+0x196>
40381bec:	02bd      	mov.n	a11, a2
40381bee:	bb7a      	add.n	a11, a11, a7
40381bf0:	a1e8      	l32i.n	a14, a1, 40
40381bf2:	10ebe0        	and	a14, a11, a14
40381bf5:	41f3b0        	srli	a15, a11, 3
40381bf8:	9178      	l32i.n	a7, a1, 36
40381bfa:	10ff70        	and	a15, a15, a7
40381bfd:	b178      	l32i.n	a7, a1, 44
40381bff:	77fa      	add.n	a7, a7, a15
40381c01:	07f8      	l32i.n	a15, a7, 0
40381c03:	400e00        	ssr	a14
40381c06:	91f0f0        	srl	a15, a15
40381c09:	c51c      	movi.n	a5, 28
40381c0b:	0f3e57        	bltu	a14, a5, 40381c1e <gz_unpack+0x1c6>
40381c0e:	4158      	l32i.n	a5, a1, 16
40381c10:	c0e5e0        	sub	a14, a5, a14
40381c13:	1778      	l32i.n	a7, a7, 4
40381c15:	401e00        	ssl	a14
40381c18:	a1e700        	sll	a14, a7
40381c1b:	20fef0        	or	a15, a14, a15
40381c1e:	11ef60        	slli	a14, a15, 10
40381c21:	108e80        	and	a8, a14, a8
40381c24:	11efc0        	slli	a14, a15, 4
40381c27:	c178      	l32i.n	a7, a1, 48
40381c29:	10ee70        	and	a14, a14, a7
40381c2c:	11ff40        	slli	a15, a15, 12
40381c2f:	20eef0        	or	a14, a14, a15
40381c32:	fd10f1        	l32r	a15, 40381074 <run+0x1034> (3100 <corpus-0x3fc9cf00>)
40381c35:	10eef0        	and	a14, a14, a15
40381c38:	11eee0        	slli	a14, a14, 2
40381c3b:	2088e0        	or	a8, a8, a14
40381c3e:	41e180        	srli	a14, a8, 1
40381c41:	fcfef1        	l32r	a15, 4038103c <run+0xffc> (5000 <corpus-0x3fc9b000>)
40381c44:	10eef0        	and	a14, a14, a15
40381c47:	fcfaf1        	l32r	a15, 40381030 <run+0xff0> (5400 <corpus-0x3fc9ac00>)
40381c4a:	1088f0        	and	a8, a8, a15
40381c4d:	1188f0        	slli	a8, a8, 1
40381c50:	20ee80        	or	a14, a14, a8
40381c53:	080c      	movi.n	a8, 0
40381c55:	fd08f1        	l32r	a15, 40381078 <run+0x1038> (e800 <corpus-0x3fc91800>)
40381c58:	02bfe7        	bgeu	a15, a14, 40381c5e <gz_unpack+0x206>
40381c5b:	005886        	j	40381dc1 <gz_unpack+0x369>
40381c5e:	41fbe0        	srli	a15, a14, 11
40381c61:	fcfd71        	l32r	a7, 40381058 <run+0x1018> (ffff <corpus-0x3fc90001>)
40381c64:	10ee70        	and	a14, a14, a7
40381c67:	7b5b      	addi.n	a7, a11, 5
40381c69:	fd04b1        	l32r	a11, 4038107c <run+0x103c> (1801 <corpus-0x3fc9e7ff>)
40381c6c:	5a3eb7        	bltu	a14, a11, 40381cca <gz_unpack+0x272>
40381c6f:	a1b8      	l32i.n	a11, a1, 40
40381c71:	1037b0        	and	a3, a7, a11
40381c74:	41b370        	srli	a11, a7, 3
40381c77:	91e8      	l32i.n	a14, a1, 36
40381c79:	10bbe0        	and	a11, a11, a14
40381c7c:	b1e8      	l32i.n	a14, a1, 44
40381c7e:	2eba      	add.n	a2, a14, a11
40381c80:	02b8      	l32i.n	a11, a2, 0
40381c82:	400300        	ssr	a3
40381c85:	91b0b0        	srl	a11, a11
40381c88:	1e0c      	movi.n	a14, 1
40381c8a:	10efe0        	and	a14, a15, a14
40381c8d:	250c      	movi.n	a5, 2
40381c8f:	20ee50        	or	a14, a14, a5
40381c92:	41f1f0        	srli	a15, a15, 1
40381c95:	5f0b      	addi.n	a5, a15, -1
40381c97:	401500        	ssl	a5
40381c9a:	a1ee00        	sll	a14, a14
40381c9d:	31e9      	s32i.n	a14, a1, 12
40381c9f:	e53a      	add.n	a14, a5, a3
40381ca1:	1f2c      	movi.n	a15, 33
40381ca3:	0f3ef7        	bltu	a14, a15, 40381cb6 <gz_unpack+0x25e>
40381ca6:	41e8      	l32i.n	a14, a1, 16
40381ca8:	c0ee30        	sub	a14, a14, a3
40381cab:	12f8      	l32i.n	a15, a2, 4
40381cad:	401e00        	ssl	a14
40381cb0:	a1ef00        	sll	a14, a15
40381cb3:	20beb0        	or	a11, a14, a11
40381cb6:	757a      	add.n	a7, a5, a7
40381cb8:	401500        	ssl	a5
40381cbb:	81f8      	l32i.n	a15, a1, 32
40381cbd:	a1ef00        	sll	a14, a15
40381cc0:	30eef0        	xor	a14, a14, a15
40381cc3:	10bbe0        	and	a11, a11, a14
40381cc6:	31e8      	l32i.n	a14, a1, 12
40381cc8:	fbea      	add.n	a15, a11, a14
40381cca:	71b8      	l32i.n	a11, a1, 28
40381ccc:	c0bb90        	sub	a11, a11, a9
40381ccf:	02bba7        	bgeu	a11, a10, 40381cd5 <gz_unpack+0x27d>
40381cd2:	003ac6        	j	40381dc1 <gz_unpack+0x369>
40381cd5:	023f97        	bltu	a15, a9, 40381cdb <gz_unpack+0x283>
40381cd8:	003946        	j	40381dc1 <gz_unpack+0x369>
40381cdb:	8188      	l32i.n	a8, a1, 32
40381cdd:	308f80        	xor	a8, a15, a8
40381ce0:	11b8d0        	slli	a11, a8, 3
40381ce3:	11e9d0        	slli	a14, a9, 3
40381ce6:	000286        	j	40381cf4 <gz_unpack+0x29c>
40381ce9:	05f9      	s32i.n	a15, a5, 0
40381ceb:	ee8b      	addi.n	a14, a14, 8
40381ced:	aa0b      	addi.n	a10, a10, -1
40381cef:	991b      	addi.n	a9, a9, 1
40381cf1:	d98a16        	beqz	a10, 40381a8d <gz_unpack+0x35>
40381cf4:	fbea      	add.n	a15, a11, a14
40381cf6:	10ffc0        	and	a15, a15, a12
40381cf9:	589a      	add.n	a5, a8, a9
40381cfb:	c37c      	movi.n	a3, -4
40381cfd:	105530        	and	a5, a5, a3
40381d00:	545a      	add.n	a5, a4, a5
40381d02:	0558      	l32i.n	a5, a5, 0
40381d04:	400f00        	ssr	a15
40381d07:	91f050        	srl	a15, a5
40381d0a:	10ffd0        	and	a15, a15, a13
40381d0d:	103ec0        	and	a3, a14, a12
40381d10:	4155e0        	srli	a5, a14, 5
40381d13:	a05540        	addx4	a5, a5, a4
40381d16:	fcf316        	beqz	a3, 40381ce9 <gz_unpack+0x291>
40381d19:	401300        	ssl	a3
40381d1c:	a1ff00        	sll	a15, a15
40381d1f:	0538      	l32i.n	a3, a5, 0
40381d21:	20f3f0        	or	a15, a3, a15
40381d24:	fff046        	j	40381ce9 <gz_unpack+0x291>
40381d27:	0c3357        	bltu	a3, a5, 40381d37 <gz_unpack+0x2df>
40381d2a:	02afa2        	movi	a10, -254
40381d2d:	a5aa      	add.n	a10, a5, a10
40381d2f:	020c      	movi.n	a2, 0
40381d31:	7a95b7        	bne	a5, a11, 40381daf <gz_unpack+0x357>
40381d34:	ffabc6        	j	40381be7 <gz_unpack+0x18f>
40381d37:	11e9      	s32i.n	a14, a1, 4
40381d39:	a5ea      	add.n	a10, a5, a14
40381d3b:	3e0c      	movi.n	a14, 3
40381d3d:	10eae0        	and	a14, a10, a14
40381d40:	420c      	movi.n	a2, 4
40381d42:	20ee20        	or	a14, a14, a2
40381d45:	41a2a0        	srli	a10, a10, 2
40381d48:	fa0b      	addi.n	a15, a10, -1
40381d4a:	401f00        	ssl	a15
40381d4d:	a1ae00        	sll	a10, a14
40381d50:	31a9      	s32i.n	a10, a1, 12
40381d52:	a1a8      	l32i.n	a10, a1, 40
40381d54:	10e7a0        	and	a14, a7, a10
40381d57:	412370        	srli	a2, a7, 3
40381d5a:	91a8      	l32i.n	a10, a1, 36
40381d5c:	1022a0        	and	a2, a2, a10
40381d5f:	b1a8      	l32i.n	a10, a1, 44
40381d61:	aa2a      	add.n	a10, a10, a2
40381d63:	01a9      	s32i.n	a10, a1, 0
40381d65:	0a28      	l32i.n	a2, a10, 0
40381d67:	400e00        	ssr	a14
40381d6a:	91a020        	srl	a10, a2
40381d6d:	21f9      	s32i.n	a15, a1, 8
40381d6f:	ffea      	add.n	a15, a15, a14
40381d71:	122c      	movi.n	a2, 33
40381d73:	163f27        	bltu	a15, a2, 40381d8d <gz_unpack+0x335>
40381d76:	0afd      	mov.n	a15, a10
40381d78:	41a8      	l32i.n	a10, a1, 16
40381d7a:	c0eae0        	sub	a14, a10, a14
40381d7d:	01a8      	l32i.n	a10, a1, 0
40381d7f:	1a28      	l32i.n	a2, a10, 4
40381d81:	401e00        	ssl	a14
40381d84:	a1e200        	sll	a14, a2
40381d87:	20fef0        	or	a15, a14, a15
40381d8a:	000046        	j	40381d8f <gz_unpack+0x337>
40381d8d:	0afd      	mov.n	a15, a10
40381d8f:	21a8      	l32i.n	a10, a1, 8
40381d91:	401a00        	ssl	a10
40381d94:	81e8      	l32i.n	a14, a1, 32
40381d96:	a1ae00        	sll	a10, a14
40381d99:	30aae0        	xor	a10, a10, a14
40381d9c:	10afa0        	and	a10, a15, a10
40381d9f:	31e8      	l32i.n	a14, a1, 12
40381da1:	aeaa      	add.n	a10, a14, a10
40381da3:	aa3b      	addi.n	a10, a10, 3
40381da5:	11e8      	l32i.n	a14, a1, 4
40381da7:	020c      	movi.n	a2, 0
40381da9:	0295b7        	bne	a5, a11, 40381daf <gz_unpack+0x357>
40381dac:	ff8dc6        	j	40381be7 <gz_unpack+0x18f>
40381daf:	b5ea      	add.n	a11, a5, a14
40381db1:	41b2b0        	srli	a11, a11, 2
40381db4:	bb0b      	addi.n	a11, a11, -1
40381db6:	023357        	bltu	a3, a5, 40381dbc <gz_unpack+0x364>
40381db9:	ff8bc6        	j	40381bec <gz_unpack+0x194>
40381dbc:	ff8b86        	j	40381bee <gz_unpack+0x196>
40381dbf:	080c      	movi.n	a8, 0
40381dc1:	082d      	mov.n	a2, a8
40381dc3:	f01d      	retw.n
40381dc5:	068d      	mov.n	a8, a6
40381dc7:	082d      	mov.n	a2, a8
40381dc9:	f01d      	retw.n
40381dcb:	0a0c      	movi.n	a10, 0
40381dcd:	180c      	movi.n	a8, 1
40381dcf:	08bd      	mov.n	a11, a8
40381dd1:	71c8      	l32i.n	a12, a1, 28
40381dd3:	011c97        	beq	a12, a9, 40381dd8 <gz_unpack+0x380>
40381dd6:	0abd      	mov.n	a11, a10
40381dd8:	977b      	addi.n	a9, a7, 7
40381dda:	61c8      	l32i.n	a12, a1, 24
40381ddc:	3099c0        	xor	a9, a9, a12
40381ddf:	8c0c      	movi.n	a12, 8
40381de1:	0139c7        	bltu	a9, a12, 40381de6 <gz_unpack+0x38e>
40381de4:	0a8d      	mov.n	a8, a10
40381de6:	108b80        	and	a8, a11, a8
40381de9:	082d      	mov.n	a2, a8
40381deb:	f01d      	retw.n
40381ded:	000000        	ill

40381df0 <gz_decode>:
40381df0:	008136        	entry	a1, 64
40381df3:	5149      	s32i.n	a4, a1, 20
40381df5:	026d      	mov.n	a6, a2
40381df7:	fca281        	l32r	a8, 40381080 <run+0x1040> (ffffdfff <gz_match+0xbfc7bfab>)
40381dfa:	838a      	add.n	a8, a3, a8
40381dfc:	020c      	movi.n	a2, 0
40381dfe:	fca191        	l32r	a9, 40381084 <run+0x1044> (ffffe013 <gz_match+0xbfc7bfbf>)
40381e01:	01b897        	bgeu	a8, a9, 40381e06 <gz_decode+0x16>
40381e04:	f01d      	retw.n
40381e06:	0688      	l32i.n	a8, a6, 0
40381e08:	fc9291        	l32r	a9, 40381050 <run+0x1010> (88b1f <corpus-0x3fc174e1>)
40381e0b:	f59897        	bne	a8, a9, 40381e04 <gz_decode+0x14>
40381e0e:	2688      	l32i.n	a8, a6, 8
40381e10:	fc9e91        	l32r	a9, 40381088 <run+0x1048> (70000 <corpus-0x3fc30000>)
40381e13:	108890        	and	a8, a8, a9
40381e16:	fc8b91        	l32r	a9, 40381044 <run+0x1004> (30000 <corpus-0x3fc70000>)
40381e19:	e79897        	bne	a8, a9, 40381e04 <gz_decode+0x14>
40381e1c:	1173d0        	slli	a7, a3, 3
40381e1f:	881c      	movi.n	a8, 24
40381e21:	4189      	s32i.n	a8, a1, 16
40381e23:	10e780        	and	a14, a7, a8
40381e26:	086c      	movi.n	a8, -32
40381e28:	b08380        	addx8	a8, a3, a8
40381e2b:	418380        	srli	a8, a8, 3
40381e2e:	fc7ec1        	l32r	a12, 40381028 <run+0xfe8> (1ffffffc <corpus-0x1fca0004>)
40381e31:	1088c0        	and	a8, a8, a12
40381e34:	968a      	add.n	a9, a6, a8
40381e36:	0988      	l32i.n	a8, a9, 0
40381e38:	400e00        	ssr	a14
40381e3b:	918080        	srl	a8, a8
40381e3e:	1d1c      	movi.n	a13, 17
40381e40:	0f3ed7        	bltu	a14, a13, 40381e53 <gz_decode+0x63>
40381e43:	0a2c      	movi.n	a10, 32
40381e45:	c0aae0        	sub	a10, a10, a14
40381e48:	1998      	l32i.n	a9, a9, 4
40381e4a:	401a00        	ssl	a10
40381e4d:	a19900        	sll	a9, a9
40381e50:	208980        	or	a8, a9, a8
40381e53:	f0c792        	addi	a9, a7, -16
40381e56:	41a8      	l32i.n	a10, a1, 16
40381e58:	10a9a0        	and	a10, a9, a10
40381e5b:	419390        	srli	a9, a9, 3
40381e5e:	1099c0        	and	a9, a9, a12
40381e61:	b69a      	add.n	a11, a6, a9
40381e63:	0b98      	l32i.n	a9, a11, 0
40381e65:	400a00        	ssr	a10
40381e68:	919090        	srl	a9, a9
40381e6b:	fc7bf1        	l32r	a15, 40381058 <run+0x1018> (ffff <corpus-0x3fc90001>)
40381e6e:	1048f0        	and	a4, a8, a15
40381e71:	0f3ad7        	bltu	a10, a13, 40381e84 <gz_decode+0x94>
40381e74:	082c      	movi.n	a8, 32
40381e76:	c088a0        	sub	a8, a8, a10
40381e79:	1ba8      	l32i.n	a10, a11, 4
40381e7b:	401800        	ssl	a8
40381e7e:	a18a00        	sll	a8, a10
40381e81:	209890        	or	a9, a8, a9
40381e84:	fc6f81        	l32r	a8, 40381040 <run+0x1000> (1000 <corpus-0x3fc9f000>)
40381e87:	02b847        	bgeu	a8, a4, 40381e8d <gz_decode+0x9d>
40381e8a:	ffdd86        	j	40381e04 <gz_decode+0x14>
40381e8d:	1089f0        	and	a8, a9, a15
40381e90:	f70856        	bnez	a8, 40381e04 <gz_decode+0x14>
40381e93:	01f9      	s32i.n	a15, a1, 0
40381e95:	11e9      	s32i.n	a14, a1, 4
40381e97:	21d9      	s32i.n	a13, a1, 8
40381e99:	31c9      	s32i.n	a12, a1, 12
40381e9b:	c0af82        	movi	a8, -64
40381e9e:	b03380        	addx8	a3, a3, a8
40381ea1:	fc7a81        	l32r	a8, 4038108c <run+0x104c> (40381a58 <gz_unpack>)
40381ea4:	06ad      	mov.n	a10, a6
40381ea6:	03bd      	mov.n	a11, a3
40381ea8:	51c8      	l32i.n	a12, a1, 20
40381eaa:	04dd      	mov.n	a13, a4
40381eac:	0008e0        	callx8	a8
40381eaf:	f51a16        	beqz	a10, 40381e04 <gz_decode+0x14>
40381eb2:	418330        	srli	a8, a3, 3
40381eb5:	31c8      	l32i.n	a12, a1, 12
40381eb7:	1088c0        	and	a8, a8, a12
40381eba:	a68a      	add.n	a10, a6, a8
40381ebc:	0a88      	l32i.n	a8, a10, 0
40381ebe:	11b8      	l32i.n	a11, a1, 4
40381ec0:	400b00        	ssr	a11
40381ec3:	918080        	srl	a8, a8
40381ec6:	092c      	movi.n	a9, 32
40381ec8:	21d8      	l32i.n	a13, a1, 8
40381eca:	0d3bd7        	bltu	a11, a13, 40381edb <gz_decode+0xeb>
40381ecd:	c0b9b0        	sub	a11, a9, a11
40381ed0:	1aa8      	l32i.n	a10, a10, 4
40381ed2:	401b00        	ssl	a11
40381ed5:	a1aa00        	sll	a10, a10
40381ed8:	208a80        	or	a8, a10, a8
40381edb:	41b8      	l32i.n	a11, a1, 16
40381edd:	01e8      	l32i.n	a14, a1, 0
40381edf:	d0c7a2        	addi	a10, a7, -48
40381ee2:	10bab0        	and	a11, a10, a11
40381ee5:	41a3a0        	srli	a10, a10, 3
40381ee8:	10aac0        	and	a10, a10, a12
40381eeb:	c6aa      	add.n	a12, a6, a10
40381eed:	0ca8      	l32i.n	a10, a12, 0
40381eef:	400b00        	ssr	a11
40381ef2:	91a0a0        	srl	a10, a10
40381ef5:	0d3bd7        	bltu	a11, a13, 40381f06 <gz_decode+0x116>
40381ef8:	c099b0        	sub	a9, a9, a11
40381efb:	1cb8      	l32i.n	a11, a12, 4
40381efd:	401900        	ssl	a9
40381f00:	a19b00        	sll	a9, a11
40381f03:	20a9a0        	or	a10, a9, a10
40381f06:	1088e0        	and	a8, a8, a14
40381f09:	3189      	s32i.n	a8, a1, 12
40381f0b:	118a00        	slli	a8, a10, 16
40381f0e:	2189      	s32i.n	a8, a1, 8
40381f10:	0a0c      	movi.n	a10, 0
40381f12:	fc3cb1        	l32r	a11, 40381004 <run+0xfc4> (76dc419 <corpus-0x385c3be7>)
40381f15:	fc3cc1        	l32r	a12, 40381008 <run+0xfc8> (edb8832 <corpus-0x30ee77ce>)
40381f18:	fc3dd1        	l32r	a13, 4038100c <run+0xfcc> (1db71064 <corpus-0x2212ef9c>)
40381f1b:	fc3de1        	l32r	a14, 40381010 <run+0xfd0> (3b6e20c8 <corpus-0x45bdf38>)
40381f1e:	fc38f1        	l32r	a15, 40381000 <run+0xfc0> (edb88320 <gz_match+0xad8062cc>)
40381f21:	120c      	movi.n	a2, 1
40381f23:	fc3c61        	l32r	a6, 40381014 <run+0xfd4> (76dc4190 <gz_match+0x36a4213c>)
40381f26:	1159      	s32i.n	a5, a1, 4
40381f28:	053d      	mov.n	a3, a5
40381f2a:	018a30        	slli	a8, a10, 29
40381f2d:	318f80        	srai	a8, a8, 31
40381f30:	1088b0        	and	a8, a8, a11
40381f33:	019a40        	slli	a9, a10, 28
40381f36:	319f90        	srai	a9, a9, 31
40381f39:	1099c0        	and	a9, a9, a12
40381f3c:	308980        	xor	a8, a9, a8
40381f3f:	019a50        	slli	a9, a10, 27
40381f42:	319f90        	srai	a9, a9, 31
40381f45:	1099d0        	and	a9, a9, a13
40381f48:	308890        	xor	a8, a8, a9
40381f4b:	019a60        	slli	a9, a10, 26
40381f4e:	319f90        	srai	a9, a9, 31
40381f51:	1099e0        	and	a9, a9, a14
40381f54:	308890        	xor	a8, a8, a9
40381f57:	019a20        	slli	a9, a10, 30
40381f5a:	319f90        	srai	a9, a9, 31
40381f5d:	1099f0        	and	a9, a9, a15
40381f60:	107a20        	and	a7, a10, a2
40381f63:	607070        	neg	a7, a7
40381f66:	1077f0        	and	a7, a7, a15
40381f69:	4151a0        	srli	a5, a10, 1
40381f6c:	307750        	xor	a7, a7, a5
40381f6f:	415170        	srli	a5, a7, 1
40381f72:	309590        	xor	a9, a5, a9
40381f75:	415690        	srli	a5, a9, 6
40381f78:	308850        	xor	a8, a8, a5
40381f7b:	017760        	slli	a7, a7, 26
40381f7e:	317f70        	srai	a7, a7, 31
40381f81:	107760        	and	a7, a7, a6
40381f84:	308870        	xor	a8, a8, a7
40381f87:	019960        	slli	a9, a9, 26
40381f8a:	319f90        	srai	a9, a9, 31
40381f8d:	1099f0        	and	a9, a9, a15
40381f90:	308890        	xor	a8, a8, a9
40381f93:	0389      	s32i.n	a8, a3, 0
40381f95:	334b      	addi.n	a3, a3, 4
40381f97:	aa1b      	addi.n	a10, a10, 1
40381f99:	8dfa66        	bnei	a10, 0x100, 40381f2a <gz_decode+0x13a>
40381f9c:	3188      	l32i.n	a8, a1, 12
40381f9e:	2198      	l32i.n	a9, a1, 8
40381fa0:	209980        	or	a9, a9, a8
40381fa3:	080c      	movi.n	a8, 0
40381fa5:	08ad      	mov.n	a10, a8
40381fa7:	4138      	l32i.n	a3, a1, 16
40381fa9:	03b416        	beqz	a4, 40381fe8 <gz_decode+0x1f8>
40381fac:	fa7c      	movi.n	a10, -1
40381fae:	0b0c      	movi.n	a11, 0
40381fb0:	cc7c      	movi.n	a12, -4
40381fb2:	ffa0d2        	movi	a13, 255
40381fb5:	0bed      	mov.n	a14, a11
40381fb7:	1168      	l32i.n	a6, a1, 4
40381fb9:	5158      	l32i.n	a5, a1, 20
40381fbb:	10fb30        	and	a15, a11, a3
40381fbe:	107ec0        	and	a7, a14, a12
40381fc1:	757a      	add.n	a7, a5, a7
40381fc3:	0778      	l32i.n	a7, a7, 0
40381fc5:	400f00        	ssr	a15
40381fc8:	91f070        	srl	a15, a7
40381fcb:	30ffa0        	xor	a15, a15, a10
40381fce:	10ffd0        	and	a15, a15, a13
40381fd1:	a0ff60        	addx4	a15, a15, a6
40381fd4:	0ff8      	l32i.n	a15, a15, 0
40381fd6:	41a8a0        	srli	a10, a10, 8
40381fd9:	30afa0        	xor	a10, a15, a10
40381fdc:	bb8b      	addi.n	a11, a11, 8
40381fde:	ee1b      	addi.n	a14, a14, 1
40381fe0:	d794e7        	bne	a4, a14, 40381fbb <gz_decode+0x1cb>
40381fe3:	fb7c      	movi.n	a11, -1
40381fe5:	30aab0        	xor	a10, a10, a11
40381fe8:	029a97        	bne	a10, a9, 40381fee <gz_decode+0x1fe>
40381feb:	ff8546        	j	40381e04 <gz_decode+0x14>
40381fee:	082d      	mov.n	a2, a8
40381ff0:	f01d      	retw.n
	...

40381ff4 <gz_byte>:
40381ff4:	004136        	entry	a1, 32
40381ff7:	1183d0        	slli	a8, a3, 3
40381ffa:	891c      	movi.n	a9, 24
40381ffc:	108890        	and	a8, a8, a9
40381fff:	c97c      	movi.n	a9, -4
40382001:	109390        	and	a9, a3, a9
40382004:	929a      	add.n	a9, a2, a9
40382006:	0998      	l32i.n	a9, a9, 0
40382008:	400800        	ssr	a8
4038200b:	918090        	srl	a8, a9
4038200e:	ffa092        	movi	a9, 255
40382011:	102890        	and	a2, a8, a9
40382014:	f01d      	retw.n
	...

40382018 <gz_put>:
40382018:	004136        	entry	a1, 32
4038201b:	f81c      	movi.n	a8, 31
4038201d:	109380        	and	a9, a3, a8
40382020:	418530        	srli	a8, a3, 5
40382023:	a08820        	addx4	a8, a8, a2
40382026:	004916        	beqz	a9, 4038202e <gz_put+0x16>
40382029:	08a8      	l32i.n	a10, a8, 0
4038202b:	000046        	j	40382030 <gz_put+0x18>
4038202e:	0a0c      	movi.n	a10, 0
40382030:	401900        	ssl	a9
40382033:	a1b400        	sll	a11, a4
40382036:	20aab0        	or	a10, a10, a11
40382039:	08a9      	s32i.n	a10, a8, 0
4038203b:	a95a      	add.n	a10, a9, a5
4038203d:	1b2c      	movi.n	a11, 33
4038203f:	0c3ab7        	bltu	a10, a11, 4038204f <gz_put+0x37>
40382042:	0a2c      	movi.n	a10, 32
40382044:	c09a90        	sub	a9, a10, a9
40382047:	400900        	ssr	a9
4038204a:	919040        	srl	a9, a4
4038204d:	1899      	s32i.n	a9, a8, 4
4038204f:	253a      	add.n	a2, a5, a3
40382051:	f01d      	retw.n
	...

40382054 <gz_match>:
40382054:	004136        	entry	a1, 32
40382057:	52b357        	bgeu	a3, a5, 403820ad <gz_match+0x59>
4038205a:	1194d0        	slli	a9, a4, 3
4038205d:	11a3d0        	slli	a10, a3, 3
40382060:	0f0c      	movi.n	a15, 0
40382062:	8b1c      	movi.n	a11, 24
40382064:	cc7c      	movi.n	a12, -4
40382066:	ffa0d2        	movi	a13, 255
40382069:	00a1e2        	movi	a14, 0x100
4038206c:	108ab0        	and	a8, a10, a11
4038206f:	73fa      	add.n	a7, a3, a15
40382071:	1077c0        	and	a7, a7, a12
40382074:	727a      	add.n	a7, a2, a7
40382076:	0778      	l32i.n	a7, a7, 0
40382078:	400800        	ssr	a8
4038207b:	918070        	srl	a8, a7
4038207e:	1079b0        	and	a7, a9, a11
40382081:	64fa      	add.n	a6, a4, a15
40382083:	1066c0        	and	a6, a6, a12
40382086:	626a      	add.n	a6, a2, a6
40382088:	0668      	l32i.n	a6, a6, 0
4038208a:	400700        	ssr	a7
4038208d:	917060        	srl	a7, a6
40382090:	308780        	xor	a8, a7, a8
40382093:	1088d0        	and	a8, a8, a13
40382096:	019856        	bnez	a8, 403820b3 <gz_match+0x5f>
40382099:	8f1b      	addi.n	a8, a15, 1
4038209b:	0a3ef7        	bltu	a14, a15, 403820a9 <gz_match+0x55>
4038209e:	783a      	add.n	a7, a8, a3
403820a0:	998b      	addi.n	a9, a9, 8
403820a2:	aa8b      	addi.n	a10, a10, 8
403820a4:	08fd      	mov.n	a15, a8
403820a6:	c23757        	bltu	a7, a5, 4038206c <gz_match+0x18>
403820a9:	082d      	mov.n	a2, a8
403820ab:	f01d      	retw.n
403820ad:	080c      	movi.n	a8, 0
403820af:	082d      	mov.n	a2, a8
403820b1:	f01d      	retw.n
403820b3:	0f8d      	mov.n	a8, a15
403820b5:	082d      	mov.n	a2, a8
403820b7:	f01d      	retw.n
