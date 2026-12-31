
build/lx/esp32-clang.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40080000 <_start-0x8>:
40080000:	0004000f 	
40080004:	3ffef000 	

40080008 <_start>:
40080008:	fffe21        	l32r	a2, 40080000 <scratch+0xbffdc> (4000f <corpus-0x3ff6fff1>)
4008000b:	13e620        	wsr.ps	a2
4008000e:	002010        	rsync
40080011:	fffc11        	l32r	a1, 40080004 <scratch+0xbffe0> (3ffef000 <scratch+0x2efdc>)
40080014:	0002a5        	call8	40080040 <run>
40080017:	007000        	waiti	0
4008001a:	ffff06        	j	4008001a <_start+0x12>
4008001d:	00          	.byte	00
4008001e:	00          	.byte	00
4008001f:	00          	.byte	00
40080020:	3ffb0000 	
40080024:	3ffb4004 	
40080028:	3ffc0024 	
4008002c:	00001000 	
40080030:	00002008 	
40080034:	00003008 	
40080038:	3ffb4000 	
4008003c:	00001234 	

40080040 <run>:
40080040:	004136        	entry	a1, 32
40080043:	fff761        	l32r	a6, 40080020 <_start+0x18> (3ffb0000 <corpus>)
40080046:	fff771        	l32r	a7, 40080024 <_start+0x1c> (3ffb4004 <output>)
40080049:	fff721        	l32r	a2, 40080028 <_start+0x20> (3ffc0024 <scratch>)
4008004c:	fff931        	l32r	a3, 40080030 <_start+0x28> (2008 <corpus-0x3ffadff8>)
4008004f:	fff941        	l32r	a4, 40080034 <_start+0x2c> (3008 <corpus-0x3ffacff8>)
40080052:	578b      	addi.n	a5, a7, 8
40080054:	fff5d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0024 <scratch>)
40080057:	fff5b1        	l32r	a11, 4008002c <_start+0x24> (1000 <corpus-0x3ffaf000>)
4008005a:	05cd      	mov.n	a12, a5
4008005c:	06ad      	mov.n	a10, a6
4008005e:	0175e5        	call8	400817bc <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0024 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	01d825        	call8	40081df0 <gz_decode>
40080070:	17a9      	s32i.n	a10, a7, 4
40080072:	774a      	add.n	a7, a7, a4
40080074:	10d662        	addmi	a6, a6, 0x1000
40080077:	d79727        	bne	a7, a2, 40080052 <run+0x12>
4008007a:	ffef81        	l32r	a8, 40080038 <_start+0x30> (3ffb4000 <finished>)
4008007d:	ffef91        	l32r	a9, 4008003c <_start+0x34> (1234 <corpus-0x3ffaedcc>)
40080080:	0020c0        	memw
40080083:	0899      	s32i.n	a9, a8, 0
40080085:	f01d      	retw.n
	...

Disassembly of section .codec:

40081000 <gz_crc-0x90>:
40081000:	b88320        	lsi	f2, a3, 0x2e0
40081003:	19ed      	lsi	f14, a9, 36
40081005:	076dc4        	lsi	f12, a13, 28
40081008:	db8832        	lsi	f3, a8, 0x36c
4008100b:	0e          	.byte	0xe
4008100c:	b71064        	lsi	f6, a0, 0x2dc
4008100f:	c81d      	lsi	f1, a8, 32
40081011:	3b6e20        	ueq.s	b6, f14, f2
40081014:	dc4190        	lsi	f9, a1, 0x370
40081017:	ff0076        	bf	b0, 4008101a <run+0xfda>
4008101a:	0f0000        	f64cmph	a0, a0, a0, 0
4008101d:	0f          	.byte	0xf
4008101e:	330000        	clamps	a0, a0, 7
40081021:	000033        	lsi	f3, a0, 0
40081024:	005555        	call4	4008157c <gz_distance+0xc4>
40081027:	fffc00        	f64cmph	a15, a12, a0, 15
4008102a:	ff          	.byte	0xff
4008102b:	1f          	.byte	0x1f
4008102c:	005500        	lsi	f0, a5, 0
4008102f:	540000        	extui	a0, a0, 0, 6
40081032:	400000        	ssr	a0
40081035:	000055        	call4	4008103c <run+0xffc>
40081038:	0811c0        	lsx	f1, a1, a12
4008103b:	500040        	lsi	f4, a0, 0x140
4008103e:	000000        	ill
40081041:	000010        	lsi	f1, a0, 0
40081044:	030000        	rsr.lbeg	a0
40081047:	13ec00        	wsr.icount	a0
4008104a:	4008      	l32i.n	a0, a0, 16
4008104c:	14b8      	l32i.n	a11, a4, 4
4008104e:	4008      	l32i.n	a0, a0, 16
40081050:	1f          	.byte	0x1f
40081051:	088b      	addi.n	a0, a8, 8
40081053:	162800        	lsi	f0, a8, 88
40081056:	4008      	l32i.n	a0, a0, 16
40081058:	ff          	.byte	0xff
40081059:	ff          	.byte	0xff
4008105a:	000000        	ill
4008105d:	0f          	.byte	0xf
4008105e:	010000        	slli	a0, a0, 32
40081061:	0f          	.byte	0xf
40081062:	000000        	ill
40081065:	000033        	lsi	f3, a0, 0
40081068:	003310        	rfi	3
4008106b:	300000        	xor	a0, a0, a0
4008106e:	800000        	add	a0, a0, a0
40081071:	0000c7        	bnone	a0, a12, 40081075 <run+0x1035>
40081074:	003100        	lsi	f0, a1, 0
40081077:	e80000        	lsi	f0, a0, 0x3a0
4008107a:	010000        	slli	a0, a0, 32
4008107d:	0018      	l32i.n	a1, a0, 0
4008107f:	dfff00        	f64cmph	a15, a15, a0, 13
40081082:	ff          	.byte	0xff
40081083:	ff          	.byte	0xff
40081084:	ffe013        	lsi	f1, a0, 0x3fc
40081087:	ff          	.byte	0xff
40081088:	070000        	lsi	f0, a0, 28
4008108b:	1a5800        	sub.s	f5, f8, f0
4008108e:	4008      	l32i.n	a0, a0, 16

40081090 <gz_crc>:
40081090:	006136        	entry	a1, 48
40081093:	047d      	mov.n	a7, a4
40081095:	0129      	s32i.n	a2, a1, 0
40081097:	080c      	movi.n	a8, 0
40081099:	ffd991        	l32r	a9, 40081000 <run+0xfc0> (edb88320 <gz_match+0xadb062cc>)
4008109c:	140c      	movi.n	a4, 1
4008109e:	ffd9b1        	l32r	a11, 40081004 <run+0xfc4> (76dc419 <corpus-0x388d3be7>)
400810a1:	ffd9c1        	l32r	a12, 40081008 <run+0xfc8> (edb8832 <corpus-0x311f77ce>)
400810a4:	ffdad1        	l32r	a13, 4008100c <run+0xfcc> (1db71064 <corpus-0x2243ef9c>)
400810a7:	ffdae1        	l32r	a14, 40081010 <run+0xfd0> (3b6e20c8 <corpus-0x48cdf38>)
400810aa:	ffdaf1        	l32r	a15, 40081014 <run+0xfd4> (76dc4190 <gz_match+0x36d4213c>)
400810ad:	1179      	s32i.n	a7, a1, 4
400810af:	016820        	slli	a6, a8, 30
400810b2:	316f60        	srai	a6, a6, 31
400810b5:	106690        	and	a6, a6, a9
400810b8:	105840        	and	a5, a8, a4
400810bb:	605050        	neg	a5, a5
400810be:	105590        	and	a5, a5, a9
400810c1:	41a180        	srli	a10, a8, 1
400810c4:	30a5a0        	xor	a10, a5, a10
400810c7:	4151a0        	srli	a5, a10, 1
400810ca:	306650        	xor	a6, a6, a5
400810cd:	015660        	slli	a5, a6, 26
400810d0:	315f50        	srai	a5, a5, 31
400810d3:	105590        	and	a5, a5, a9
400810d6:	416660        	srli	a6, a6, 6
400810d9:	012830        	slli	a2, a8, 29
400810dc:	312f20        	srai	a2, a2, 31
400810df:	1022b0        	and	a2, a2, a11
400810e2:	306260        	xor	a6, a2, a6
400810e5:	012840        	slli	a2, a8, 28
400810e8:	312f20        	srai	a2, a2, 31
400810eb:	1022c0        	and	a2, a2, a12
400810ee:	306260        	xor	a6, a2, a6
400810f1:	012850        	slli	a2, a8, 27
400810f4:	312f20        	srai	a2, a2, 31
400810f7:	1022d0        	and	a2, a2, a13
400810fa:	306260        	xor	a6, a2, a6
400810fd:	012860        	slli	a2, a8, 26
40081100:	312f20        	srai	a2, a2, 31
40081103:	1022e0        	and	a2, a2, a14
40081106:	306260        	xor	a6, a2, a6
40081109:	01aa60        	slli	a10, a10, 26
4008110c:	31afa0        	srai	a10, a10, 31
4008110f:	10aaf0        	and	a10, a10, a15
40081112:	30aa60        	xor	a10, a10, a6
40081115:	30a5a0        	xor	a10, a5, a10
40081118:	07a9      	s32i.n	a10, a7, 0
4008111a:	774b      	addi.n	a7, a7, 4
4008111c:	881b      	addi.n	a8, a8, 1
4008111e:	8df866        	bnei	a8, 0x100, 400810af <gz_crc+0x1f>
40081121:	03f316        	beqz	a3, 40081164 <gz_crc+0xd4>
40081124:	f87c      	movi.n	a8, -1
40081126:	090c      	movi.n	a9, 0
40081128:	8a1c      	movi.n	a10, 24
4008112a:	cb7c      	movi.n	a11, -4
4008112c:	ffa0c2        	movi	a12, 255
4008112f:	09dd      	mov.n	a13, a9
40081131:	1178      	l32i.n	a7, a1, 4
40081133:	0168      	l32i.n	a6, a1, 0
40081135:	10e9a0        	and	a14, a9, a10
40081138:	10fdb0        	and	a15, a13, a11
4008113b:	f6fa      	add.n	a15, a6, a15
4008113d:	0ff8      	l32i.n	a15, a15, 0
4008113f:	400e00        	ssr	a14
40081142:	91e0f0        	srl	a14, a15
40081145:	30ee80        	xor	a14, a14, a8
40081148:	10eec0        	and	a14, a14, a12
4008114b:	a0ee70        	addx4	a14, a14, a7
4008114e:	0ee8      	l32i.n	a14, a14, 0
40081150:	418880        	srli	a8, a8, 8
40081153:	308e80        	xor	a8, a14, a8
40081156:	998b      	addi.n	a9, a9, 8
40081158:	dd1b      	addi.n	a13, a13, 1
4008115a:	d793d7        	bne	a3, a13, 40081135 <gz_crc+0xa5>
4008115d:	f97c      	movi.n	a9, -1
4008115f:	302890        	xor	a2, a8, a9
40081162:	f01d      	retw.n
40081164:	020c      	movi.n	a2, 0
40081166:	f01d      	retw.n

40081168 <gz_rev>:
40081168:	004136        	entry	a1, 32
4008116b:	ffab81        	l32r	a8, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
4008116e:	108280        	and	a8, a2, a8
40081171:	418880        	srli	a8, a8, 8
40081174:	119280        	slli	a9, a2, 8
40081177:	208980        	or	a8, a9, a8
4008117a:	419480        	srli	a9, a8, 4
4008117d:	ffa7a1        	l32r	a10, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
40081180:	1099a0        	and	a9, a9, a10
40081183:	1088a0        	and	a8, a8, a10
40081186:	1188c0        	slli	a8, a8, 4
40081189:	208980        	or	a8, a9, a8
4008118c:	419280        	srli	a9, a8, 2
4008118f:	ffa4a1        	l32r	a10, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
40081192:	1099a0        	and	a9, a9, a10
40081195:	1088a0        	and	a8, a8, a10
40081198:	1188e0        	slli	a8, a8, 2
4008119b:	208980        	or	a8, a9, a8
4008119e:	419180        	srli	a9, a8, 1
400811a1:	ffa0a1        	l32r	a10, 40081024 <run+0xfe4> (5555 <corpus-0x3ffaaaab>)
400811a4:	1099a0        	and	a9, a9, a10
400811a7:	1088a0        	and	a8, a8, a10
400811aa:	1188f0        	slli	a8, a8, 1
400811ad:	208980        	or	a8, a9, a8
400811b0:	091c      	movi.n	a9, 16
400811b2:	c09930        	sub	a9, a9, a3
400811b5:	400900        	ssr	a9
400811b8:	912080        	srl	a2, a8
400811bb:	f01d      	retw.n
400811bd:	000000        	ill

400811c0 <gz_symbol>:
400811c0:	004136        	entry	a1, 32
400811c3:	8fa082        	movi	a8, 143
400811c6:	783847        	bltu	a8, a4, 40081242 <gz_symbol+0x82>
400811c9:	30c482        	addi	a8, a4, 48
400811cc:	ff9391        	l32r	a9, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
400811cf:	109890        	and	a9, a8, a9
400811d2:	419890        	srli	a9, a9, 8
400811d5:	118880        	slli	a8, a8, 8
400811d8:	208890        	or	a8, a8, a9
400811db:	419480        	srli	a9, a8, 4
400811de:	ff8fa1        	l32r	a10, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
400811e1:	1099a0        	and	a9, a9, a10
400811e4:	1088a0        	and	a8, a8, a10
400811e7:	1188c0        	slli	a8, a8, 4
400811ea:	208980        	or	a8, a9, a8
400811ed:	419280        	srli	a9, a8, 2
400811f0:	ff8ca1        	l32r	a10, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
400811f3:	1099a0        	and	a9, a9, a10
400811f6:	1088a0        	and	a8, a8, a10
400811f9:	1188e0        	slli	a8, a8, 2
400811fc:	208980        	or	a8, a9, a8
400811ff:	419180        	srli	a9, a8, 1
40081202:	ff8aa1        	l32r	a10, 4008102c <run+0xfec> (5500 <corpus-0x3ffaab00>)
40081205:	1099a0        	and	a9, a9, a10
40081208:	1088a0        	and	a8, a8, a10
4008120b:	1188f0        	slli	a8, a8, 1
4008120e:	208980        	or	a8, a9, a8
40081211:	418880        	srli	a8, a8, 8
40081214:	f91c      	movi.n	a9, 31
40081216:	10b390        	and	a11, a3, a9
40081219:	419330        	srli	a9, a3, 3
4008121c:	ff83a1        	l32r	a10, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
4008121f:	1099a0        	and	a9, a9, a10
40081222:	929a      	add.n	a9, a2, a9
40081224:	12db16        	beqz	a11, 40081355 <gz_symbol+0x195>
40081227:	401b00        	ssl	a11
4008122a:	a1a800        	sll	a10, a8
4008122d:	09c8      	l32i.n	a12, a9, 0
4008122f:	20aca0        	or	a10, a12, a10
40081232:	09a9      	s32i.n	a10, a9, 0
40081234:	8a0c      	movi.n	a10, 8
40081236:	9c1c      	movi.n	a12, 25
40081238:	023bc7        	bltu	a11, a12, 4008123e <gz_symbol+0x7e>
4008123b:	0021c6        	j	400812c6 <gz_symbol+0x106>
4008123e:	2a3a      	add.n	a2, a10, a3
40081240:	f01d      	retw.n
40081242:	ffa082        	movi	a8, 255
40081245:	02b847        	bgeu	a8, a4, 4008124b <gz_symbol+0x8b>
40081248:	0022c6        	j	400812d7 <gz_symbol+0x117>
4008124b:	00a182        	movi	a8, 0x100
4008124e:	208480        	or	a8, a4, a8
40081251:	119880        	slli	a9, a8, 8
40081254:	ff71a1        	l32r	a10, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
40081257:	1088a0        	and	a8, a8, a10
4008125a:	418880        	srli	a8, a8, 8
4008125d:	208980        	or	a8, a9, a8
40081260:	419480        	srli	a9, a8, 4
40081263:	ff6ea1        	l32r	a10, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
40081266:	1099a0        	and	a9, a9, a10
40081269:	1088a0        	and	a8, a8, a10
4008126c:	1188c0        	slli	a8, a8, 4
4008126f:	208980        	or	a8, a9, a8
40081272:	419280        	srli	a9, a8, 2
40081275:	ff6aa1        	l32r	a10, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
40081278:	1099a0        	and	a9, a9, a10
4008127b:	1088a0        	and	a8, a8, a10
4008127e:	1188e0        	slli	a8, a8, 2
40081281:	208980        	or	a8, a9, a8
40081284:	419180        	srli	a9, a8, 1
40081287:	ff69a1        	l32r	a10, 4008102c <run+0xfec> (5500 <corpus-0x3ffaab00>)
4008128a:	1099a0        	and	a9, a9, a10
4008128d:	ff69a1        	l32r	a10, 40081034 <run+0xff4> (5540 <corpus-0x3ffaaac0>)
40081290:	1088a0        	and	a8, a8, a10
40081293:	1188f0        	slli	a8, a8, 1
40081296:	208980        	or	a8, a9, a8
40081299:	418780        	srli	a8, a8, 7
4008129c:	f91c      	movi.n	a9, 31
4008129e:	10b390        	and	a11, a3, a9
400812a1:	419330        	srli	a9, a3, 3
400812a4:	ff61a1        	l32r	a10, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
400812a7:	1099a0        	and	a9, a9, a10
400812aa:	929a      	add.n	a9, a2, a9
400812ac:	123b16        	beqz	a11, 400813d3 <gz_symbol+0x213>
400812af:	401b00        	ssl	a11
400812b2:	a1a800        	sll	a10, a8
400812b5:	09c8      	l32i.n	a12, a9, 0
400812b7:	20aca0        	or	a10, a12, a10
400812ba:	09a9      	s32i.n	a10, a9, 0
400812bc:	9a0c      	movi.n	a10, 9
400812be:	8c1c      	movi.n	a12, 24
400812c0:	02bbc7        	bgeu	a11, a12, 400812c6 <gz_symbol+0x106>
400812c3:	ffddc6        	j	4008123e <gz_symbol+0x7e>
400812c6:	0c2c      	movi.n	a12, 32
400812c8:	c0bcb0        	sub	a11, a12, a11
400812cb:	400b00        	ssr	a11
400812ce:	918080        	srl	a8, a8
400812d1:	1989      	s32i.n	a8, a9, 4
400812d3:	2a3a      	add.n	a2, a10, a3
400812d5:	f01d      	retw.n
400812d7:	f81c      	movi.n	a8, 31
400812d9:	109380        	and	a9, a3, a8
400812dc:	418330        	srli	a8, a3, 3
400812df:	ff52a1        	l32r	a10, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
400812e2:	1088a0        	and	a8, a8, a10
400812e5:	828a      	add.n	a8, a2, a8
400812e7:	17a1a2        	movi	a10, 0x117
400812ea:	6f3a47        	bltu	a10, a4, 4008135d <gz_symbol+0x19d>
400812ed:	ffd4a2        	addmi	a10, a4, 0xffffff00
400812f0:	ff4ab1        	l32r	a11, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
400812f3:	10bab0        	and	a11, a10, a11
400812f6:	41b8b0        	srli	a11, a11, 8
400812f9:	11aa80        	slli	a10, a10, 8
400812fc:	20aab0        	or	a10, a10, a11
400812ff:	41b4a0        	srli	a11, a10, 4
40081302:	ff46c1        	l32r	a12, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
40081305:	10bbc0        	and	a11, a11, a12
40081308:	10aac0        	and	a10, a10, a12
4008130b:	11aac0        	slli	a10, a10, 4
4008130e:	20aba0        	or	a10, a11, a10
40081311:	41b2a0        	srli	a11, a10, 2
40081314:	ff43c1        	l32r	a12, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
40081317:	10bbc0        	and	a11, a11, a12
4008131a:	10aac0        	and	a10, a10, a12
4008131d:	11aae0        	slli	a10, a10, 2
40081320:	20aba0        	or	a10, a11, a10
40081323:	41b1a0        	srli	a11, a10, 1
40081326:	ff42c1        	l32r	a12, 40081030 <run+0xff0> (5400 <corpus-0x3ffaac00>)
40081329:	10bbc0        	and	a11, a11, a12
4008132c:	ff40c1        	l32r	a12, 4008102c <run+0xfec> (5500 <corpus-0x3ffaab00>)
4008132f:	10aac0        	and	a10, a10, a12
40081332:	11aaf0        	slli	a10, a10, 1
40081335:	20aba0        	or	a10, a11, a10
40081338:	41b9a0        	srli	a11, a10, 9
4008133b:	09c916        	beqz	a9, 400813db <gz_symbol+0x21b>
4008133e:	401900        	ssl	a9
40081341:	a1ab00        	sll	a10, a11
40081344:	08c8      	l32i.n	a12, a8, 0
40081346:	20aca0        	or	a10, a12, a10
40081349:	08a9      	s32i.n	a10, a8, 0
4008134b:	7a0c      	movi.n	a10, 7
4008134d:	ac1c      	movi.n	a12, 26
4008134f:	6fb9c7        	bgeu	a9, a12, 400813c2 <gz_symbol+0x202>
40081352:	ffba06        	j	4008123e <gz_symbol+0x7e>
40081355:	0989      	s32i.n	a8, a9, 0
40081357:	8a0c      	movi.n	a10, 8
40081359:	2a3a      	add.n	a2, a10, a3
4008135b:	f01d      	retw.n
4008135d:	a8c4a2        	addi	a10, a4, -88
40081360:	ff2eb1        	l32r	a11, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
40081363:	10bab0        	and	a11, a10, a11
40081366:	41b8b0        	srli	a11, a11, 8
40081369:	11aa80        	slli	a10, a10, 8
4008136c:	20aab0        	or	a10, a10, a11
4008136f:	41b4a0        	srli	a11, a10, 4
40081372:	ff2ac1        	l32r	a12, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
40081375:	10bbc0        	and	a11, a11, a12
40081378:	10aac0        	and	a10, a10, a12
4008137b:	11aac0        	slli	a10, a10, 4
4008137e:	20aba0        	or	a10, a11, a10
40081381:	41b2a0        	srli	a11, a10, 2
40081384:	ff27c1        	l32r	a12, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
40081387:	10bbc0        	and	a11, a11, a12
4008138a:	10aac0        	and	a10, a10, a12
4008138d:	11aae0        	slli	a10, a10, 2
40081390:	20aba0        	or	a10, a11, a10
40081393:	41b1a0        	srli	a11, a10, 1
40081396:	ff25c1        	l32r	a12, 4008102c <run+0xfec> (5500 <corpus-0x3ffaab00>)
40081399:	10bbc0        	and	a11, a11, a12
4008139c:	10aac0        	and	a10, a10, a12
4008139f:	11aaf0        	slli	a10, a10, 1
400813a2:	20aba0        	or	a10, a11, a10
400813a5:	41b8a0        	srli	a11, a10, 8
400813a8:	037916        	beqz	a9, 400813e3 <gz_symbol+0x223>
400813ab:	401900        	ssl	a9
400813ae:	a1ab00        	sll	a10, a11
400813b1:	08c8      	l32i.n	a12, a8, 0
400813b3:	20aca0        	or	a10, a12, a10
400813b6:	08a9      	s32i.n	a10, a8, 0
400813b8:	8a0c      	movi.n	a10, 8
400813ba:	9c1c      	movi.n	a12, 25
400813bc:	02b9c7        	bgeu	a9, a12, 400813c2 <gz_symbol+0x202>
400813bf:	ff9ec6        	j	4008123e <gz_symbol+0x7e>
400813c2:	0c2c      	movi.n	a12, 32
400813c4:	c09c90        	sub	a9, a12, a9
400813c7:	400900        	ssr	a9
400813ca:	9190b0        	srl	a9, a11
400813cd:	1899      	s32i.n	a9, a8, 4
400813cf:	2a3a      	add.n	a2, a10, a3
400813d1:	f01d      	retw.n
400813d3:	0989      	s32i.n	a8, a9, 0
400813d5:	9a0c      	movi.n	a10, 9
400813d7:	2a3a      	add.n	a2, a10, a3
400813d9:	f01d      	retw.n
400813db:	08b9      	s32i.n	a11, a8, 0
400813dd:	7a0c      	movi.n	a10, 7
400813df:	2a3a      	add.n	a2, a10, a3
400813e1:	f01d      	retw.n
400813e3:	08b9      	s32i.n	a11, a8, 0
400813e5:	8a0c      	movi.n	a10, 8
400813e7:	2a3a      	add.n	a2, a10, a3
400813e9:	f01d      	retw.n
	...

400813ec <gz_length>:
400813ec:	004136        	entry	a1, 32
400813ef:	02a182        	movi	a8, 0x102
400813f2:	389487        	bne	a4, a8, 4008142e <gz_length+0x42>
400813f5:	f81c      	movi.n	a8, 31
400813f7:	109380        	and	a9, a3, a8
400813fa:	418330        	srli	a8, a3, 3
400813fd:	ff0aa1        	l32r	a10, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
40081400:	1088a0        	and	a8, a8, a10
40081403:	828a      	add.n	a8, a2, a8
40081405:	07f916        	beqz	a9, 40081488 <gz_length+0x9c>
40081408:	a3a0a2        	movi	a10, 163
4008140b:	401900        	ssl	a9
4008140e:	a1ba00        	sll	a11, a10
40081411:	08c8      	l32i.n	a12, a8, 0
40081413:	20bcb0        	or	a11, a12, a11
40081416:	08b9      	s32i.n	a11, a8, 0
40081418:	9b1c      	movi.n	a11, 25
4008141a:	0c39b7        	bltu	a9, a11, 4008142a <gz_length+0x3e>
4008141d:	0b2c      	movi.n	a11, 32
4008141f:	c09b90        	sub	a9, a11, a9
40081422:	400900        	ssr	a9
40081425:	9190a0        	srl	a9, a10
40081428:	1899      	s32i.n	a9, a8, 4
4008142a:	238b      	addi.n	a2, a3, 8
4008142c:	f01d      	retw.n
4008142e:	fdc462        	addi	a6, a4, -3
40081431:	1286f6        	bgeui	a6, 8, 40081447 <gz_length+0x5b>
40081434:	fea082        	movi	a8, 254
40081437:	c48a      	add.n	a12, a4, a8
40081439:	feff81        	l32r	a8, 40081038 <run+0xff8> (400811c0 <gz_symbol>)
4008143c:	02ad      	mov.n	a10, a2
4008143e:	03bd      	mov.n	a11, a3
40081440:	0008e0        	callx8	a8
40081443:	0a2d      	mov.n	a2, a10
40081445:	f01d      	retw.n
40081447:	01a182        	movi	a8, 0x101
4008144a:	070c      	movi.n	a7, 0
4008144c:	790c      	movi.n	a9, 7
4008144e:	771b      	addi.n	a7, a7, 1
40081450:	400700        	ssr	a7
40081453:	91a060        	srl	a10, a6
40081456:	884b      	addi.n	a8, a8, 4
40081458:	f239a7        	bltu	a9, a10, 4008144e <gz_length+0x62>
4008145b:	ca8a      	add.n	a12, a10, a8
4008145d:	fef681        	l32r	a8, 40081038 <run+0xff8> (400811c0 <gz_symbol>)
40081460:	02ad      	mov.n	a10, a2
40081462:	03bd      	mov.n	a11, a3
40081464:	0008e0        	callx8	a8
40081467:	f81c      	movi.n	a8, 31
40081469:	108a80        	and	a8, a10, a8
4008146c:	f97c      	movi.n	a9, -1
4008146e:	401700        	ssl	a7
40081471:	a1b900        	sll	a11, a9
40081474:	309b90        	xor	a9, a11, a9
40081477:	109690        	and	a9, a6, a9
4008147a:	41b5a0        	srli	a11, a10, 5
4008147d:	a0bb20        	addx4	a11, a11, a2
40081480:	00d816        	beqz	a8, 40081491 <gz_length+0xa5>
40081483:	0bc8      	l32i.n	a12, a11, 0
40081485:	000286        	j	40081493 <gz_length+0xa7>
40081488:	a3a092        	movi	a9, 163
4008148b:	0899      	s32i.n	a9, a8, 0
4008148d:	238b      	addi.n	a2, a3, 8
4008148f:	f01d      	retw.n
40081491:	0c0c      	movi.n	a12, 0
40081493:	401800        	ssl	a8
40081496:	a1d900        	sll	a13, a9
40081499:	20ccd0        	or	a12, a12, a13
4008149c:	0bc9      	s32i.n	a12, a11, 0
4008149e:	c87a      	add.n	a12, a8, a7
400814a0:	1d2c      	movi.n	a13, 33
400814a2:	0c3cd7        	bltu	a12, a13, 400814b2 <gz_length+0xc6>
400814a5:	0c2c      	movi.n	a12, 32
400814a7:	c08c80        	sub	a8, a12, a8
400814aa:	400800        	ssr	a8
400814ad:	918090        	srl	a8, a9
400814b0:	1b89      	s32i.n	a8, a11, 4
400814b2:	2a7a      	add.n	a2, a10, a7
400814b4:	f01d      	retw.n
	...

400814b8 <gz_distance>:
400814b8:	004136        	entry	a1, 32
400814bb:	940b      	addi.n	a9, a4, -1
400814bd:	0249b6        	bltui	a9, 4, 400814c3 <gz_distance+0xb>
400814c0:	002006        	j	40081544 <gz_distance+0x8c>
400814c3:	fed581        	l32r	a8, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
400814c6:	108980        	and	a8, a9, a8
400814c9:	418880        	srli	a8, a8, 8
400814cc:	119980        	slli	a9, a9, 8
400814cf:	208980        	or	a8, a9, a8
400814d2:	419480        	srli	a9, a8, 4
400814d5:	fed1a1        	l32r	a10, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
400814d8:	1099a0        	and	a9, a9, a10
400814db:	1088a0        	and	a8, a8, a10
400814de:	1188c0        	slli	a8, a8, 4
400814e1:	208980        	or	a8, a9, a8
400814e4:	419280        	srli	a9, a8, 2
400814e7:	fecea1        	l32r	a10, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
400814ea:	1099a0        	and	a9, a9, a10
400814ed:	1088a0        	and	a8, a8, a10
400814f0:	1188e0        	slli	a8, a8, 2
400814f3:	208980        	or	a8, a9, a8
400814f6:	419180        	srli	a9, a8, 1
400814f9:	fed0a1        	l32r	a10, 4008103c <run+0xffc> (5000 <corpus-0x3ffab000>)
400814fc:	1099a0        	and	a9, a9, a10
400814ff:	fecca1        	l32r	a10, 40081030 <run+0xff0> (5400 <corpus-0x3ffaac00>)
40081502:	1088a0        	and	a8, a8, a10
40081505:	1188f0        	slli	a8, a8, 1
40081508:	208980        	or	a8, a9, a8
4008150b:	418b80        	srli	a8, a8, 11
4008150e:	f91c      	movi.n	a9, 31
40081510:	10a390        	and	a10, a3, a9
40081513:	419330        	srli	a9, a3, 3
40081516:	fec4b1        	l32r	a11, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
40081519:	1099b0        	and	a9, a9, a11
4008151c:	929a      	add.n	a9, a2, a9
4008151e:	0b7a16        	beqz	a10, 400815d9 <gz_distance+0x121>
40081521:	401a00        	ssl	a10
40081524:	a1b800        	sll	a11, a8
40081527:	09c8      	l32i.n	a12, a9, 0
40081529:	20bcb0        	or	a11, a12, a11
4008152c:	09b9      	s32i.n	a11, a9, 0
4008152e:	cb1c      	movi.n	a11, 28
40081530:	0c3ab7        	bltu	a10, a11, 40081540 <gz_distance+0x88>
40081533:	0b2c      	movi.n	a11, 32
40081535:	c0aba0        	sub	a10, a11, a10
40081538:	400a00        	ssr	a10
4008153b:	918080        	srl	a8, a8
4008153e:	1989      	s32i.n	a8, a9, 4
40081540:	235b      	addi.n	a2, a3, 5
40081542:	f01d      	retw.n
40081544:	080c      	movi.n	a8, 0
40081546:	3a0c      	movi.n	a10, 3
40081548:	08bd      	mov.n	a11, a8
4008154a:	881b      	addi.n	a8, a8, 1
4008154c:	400800        	ssr	a8
4008154f:	91c090        	srl	a12, a9
40081552:	bb2b      	addi.n	a11, a11, 2
40081554:	f23ac7        	bltu	a10, a12, 4008154a <gz_distance+0x92>
40081557:	acba      	add.n	a10, a12, a11
40081559:	11ba80        	slli	a11, a10, 8
4008155c:	feafc1        	l32r	a12, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
4008155f:	10aac0        	and	a10, a10, a12
40081562:	41a8a0        	srli	a10, a10, 8
40081565:	20aba0        	or	a10, a11, a10
40081568:	41b4a0        	srli	a11, a10, 4
4008156b:	feacc1        	l32r	a12, 4008101c <run+0xfdc> (f0f <corpus-0x3ffaf0f1>)
4008156e:	10bbc0        	and	a11, a11, a12
40081571:	10aac0        	and	a10, a10, a12
40081574:	11aac0        	slli	a10, a10, 4
40081577:	20aba0        	or	a10, a11, a10
4008157a:	41b2a0        	srli	a11, a10, 2
4008157d:	fea8c1        	l32r	a12, 40081020 <run+0xfe0> (3333 <corpus-0x3ffacccd>)
40081580:	10bbc0        	and	a11, a11, a12
40081583:	10aac0        	and	a10, a10, a12
40081586:	11aae0        	slli	a10, a10, 2
40081589:	20aba0        	or	a10, a11, a10
4008158c:	41b1a0        	srli	a11, a10, 1
4008158f:	feabc1        	l32r	a12, 4008103c <run+0xffc> (5000 <corpus-0x3ffab000>)
40081592:	10bbc0        	and	a11, a11, a12
40081595:	fea6c1        	l32r	a12, 40081030 <run+0xff0> (5400 <corpus-0x3ffaac00>)
40081598:	10aac0        	and	a10, a10, a12
4008159b:	11aaf0        	slli	a10, a10, 1
4008159e:	20aba0        	or	a10, a11, a10
400815a1:	41aba0        	srli	a10, a10, 11
400815a4:	fb1c      	movi.n	a11, 31
400815a6:	10d3b0        	and	a13, a3, a11
400815a9:	41c330        	srli	a12, a3, 3
400815ac:	fe9fe1        	l32r	a14, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
400815af:	10cce0        	and	a12, a12, a14
400815b2:	c2ca      	add.n	a12, a2, a12
400815b4:	027d16        	beqz	a13, 400815df <gz_distance+0x127>
400815b7:	401d00        	ssl	a13
400815ba:	a1ea00        	sll	a14, a10
400815bd:	0cf8      	l32i.n	a15, a12, 0
400815bf:	20efe0        	or	a14, a15, a14
400815c2:	0ce9      	s32i.n	a14, a12, 0
400815c4:	ce1c      	movi.n	a14, 28
400815c6:	173de7        	bltu	a13, a14, 400815e1 <gz_distance+0x129>
400815c9:	0e2c      	movi.n	a14, 32
400815cb:	c0ded0        	sub	a13, a14, a13
400815ce:	400d00        	ssr	a13
400815d1:	91a0a0        	srl	a10, a10
400815d4:	1ca9      	s32i.n	a10, a12, 4
400815d6:	0001c6        	j	400815e1 <gz_distance+0x129>
400815d9:	0989      	s32i.n	a8, a9, 0
400815db:	235b      	addi.n	a2, a3, 5
400815dd:	f01d      	retw.n
400815df:	0ca9      	s32i.n	a10, a12, 0
400815e1:	a35b      	addi.n	a10, a3, 5
400815e3:	10bab0        	and	a11, a10, a11
400815e6:	fc7c      	movi.n	a12, -1
400815e8:	401800        	ssl	a8
400815eb:	a1dc00        	sll	a13, a12
400815ee:	30cdc0        	xor	a12, a13, a12
400815f1:	1099c0        	and	a9, a9, a12
400815f4:	41c5a0        	srli	a12, a10, 5
400815f7:	a0cc20        	addx4	a12, a12, a2
400815fa:	004b16        	beqz	a11, 40081602 <gz_distance+0x14a>
400815fd:	0cd8      	l32i.n	a13, a12, 0
400815ff:	000046        	j	40081604 <gz_distance+0x14c>
40081602:	0d0c      	movi.n	a13, 0
40081604:	401b00        	ssl	a11
40081607:	a1e900        	sll	a14, a9
4008160a:	20dde0        	or	a13, a13, a14
4008160d:	0cd9      	s32i.n	a13, a12, 0
4008160f:	db8a      	add.n	a13, a11, a8
40081611:	1e2c      	movi.n	a14, 33
40081613:	0c3de7        	bltu	a13, a14, 40081623 <gz_distance+0x16b>
40081616:	0d2c      	movi.n	a13, 32
40081618:	c0bdb0        	sub	a11, a13, a11
4008161b:	400b00        	ssr	a11
4008161e:	919090        	srl	a9, a9
40081621:	1c99      	s32i.n	a9, a12, 4
40081623:	2a8a      	add.n	a2, a10, a8
40081625:	f01d      	retw.n
	...

40081628 <gz_block>:
40081628:	00a136        	entry	a1, 80
4008162b:	6149      	s32i.n	a4, a1, 24
4008162d:	080c      	movi.n	a8, 0
4008162f:	fe8491        	l32r	a9, 40081040 <run+0x1000> (1000 <corpus-0x3ffaf000>)
40081632:	08ad      	mov.n	a10, a8
40081634:	b5aa      	add.n	a11, a5, a10
40081636:	0b89      	s32i.n	a8, a11, 0
40081638:	aa4b      	addi.n	a10, a10, 4
4008163a:	f69a97        	bne	a10, a9, 40081634 <gz_block+0xc>
4008163d:	61a8      	l32i.n	a10, a1, 24
4008163f:	2a88      	l32i.n	a8, a10, 8
40081641:	fe8091        	l32r	a9, 40081044 <run+0x1004> (30000 <corpus-0x3ff80000>)
40081644:	208890        	or	a8, a8, a9
40081647:	2a89      	s32i.n	a8, a10, 8
40081649:	167316        	beqz	a3, 400817b4 <gz_block+0x18c>
4008164c:	4159      	s32i.n	a5, a1, 16
4008164e:	3b5c      	movi.n	a11, 83
40081650:	060c      	movi.n	a6, 0
40081652:	841c      	movi.n	a4, 24
40081654:	ffa082        	movi	a8, 255
40081657:	8189      	s32i.n	a8, a1, 32
40081659:	fba082        	movi	a8, 251
4008165c:	3189      	s32i.n	a8, a1, 12
4008165e:	c57c      	movi.n	a5, -4
40081660:	f81c      	movi.n	a8, 31
40081662:	5189      	s32i.n	a8, a1, 20
40081664:	ffa382        	movi	a8, 0x3ff
40081667:	2189      	s32i.n	a8, a1, 8
40081669:	7139      	s32i.n	a3, a1, 28
4008166b:	000a06        	j	40081697 <gz_block+0x6f>
4008166e:	1196d0        	slli	a9, a6, 3
40081671:	109940        	and	a9, a9, a4
40081674:	0888      	l32i.n	a8, a8, 0
40081676:	400900        	ssr	a9
40081679:	918080        	srl	a8, a8
4008167c:	8198      	l32i.n	a9, a1, 32
4008167e:	10c890        	and	a12, a8, a9
40081681:	fe6d81        	l32r	a8, 40081038 <run+0xff8> (400811c0 <gz_symbol>)
40081684:	61a8      	l32i.n	a10, a1, 24
40081686:	0008e0        	callx8	a8
40081689:	0abd      	mov.n	a11, a10
4008168b:	170c      	movi.n	a7, 1
4008168d:	676a      	add.n	a6, a7, a6
4008168f:	7138      	l32i.n	a3, a1, 28
40081691:	023637        	bltu	a6, a3, 40081697 <gz_block+0x6f>
40081694:	003e06        	j	40081790 <gz_block+0x168>
40081697:	418260        	srli	a8, a6, 2
4008169a:	c62b      	addi.n	a12, a6, 2
4008169c:	a08820        	addx4	a8, a8, a2
4008169f:	cbbc37        	bgeu	a12, a3, 4008166e <gz_block+0x46>
400816a2:	0b3d      	mov.n	a3, a11
400816a4:	11a6d0        	slli	a10, a6, 3
400816a7:	109a40        	and	a9, a10, a4
400816aa:	08d8      	l32i.n	a13, a8, 0
400816ac:	400900        	ssr	a9
400816af:	91d0d0        	srl	a13, a13
400816b2:	81b8      	l32i.n	a11, a1, 32
400816b4:	10ddb0        	and	a13, a13, a11
400816b7:	31e8      	l32i.n	a14, a1, 12
400816b9:	82dde0        	mull	a13, a13, a14
400816bc:	761b      	addi.n	a7, a6, 1
400816be:	11e7d0        	slli	a14, a7, 3
400816c1:	10ee40        	and	a14, a14, a4
400816c4:	10f750        	and	a15, a7, a5
400816c7:	f2fa      	add.n	a15, a2, a15
400816c9:	0ff8      	l32i.n	a15, a15, 0
400816cb:	400e00        	ssr	a14
400816ce:	91e0f0        	srl	a14, a15
400816d1:	10eeb0        	and	a14, a14, a11
400816d4:	51f8      	l32i.n	a15, a1, 20
400816d6:	82eef0        	mull	a14, a14, a15
400816d9:	deda      	add.n	a13, a14, a13
400816db:	11ecd0        	slli	a14, a12, 3
400816de:	10ee40        	and	a14, a14, a4
400816e1:	10cc50        	and	a12, a12, a5
400816e4:	c2ca      	add.n	a12, a2, a12
400816e6:	0cc8      	l32i.n	a12, a12, 0
400816e8:	400e00        	ssr	a14
400816eb:	91c0c0        	srl	a12, a12
400816ee:	10ccb0        	and	a12, a12, a11
400816f1:	cdca      	add.n	a12, a13, a12
400816f3:	21b8      	l32i.n	a11, a1, 8
400816f5:	10ccb0        	and	a12, a12, a11
400816f8:	41b8      	l32i.n	a11, a1, 16
400816fa:	a0ccb0        	addx4	a12, a12, a11
400816fd:	0cb8      	l32i.n	a11, a12, 0
400816ff:	0c79      	s32i.n	a7, a12, 0
40081701:	053b16        	beqz	a11, 40081758 <gz_block+0x130>
40081704:	1179      	s32i.n	a7, a1, 4
40081706:	8c7c      	movi.n	a12, -8
40081708:	b0cbc0        	addx8	a12, a11, a12
4008170b:	01b9      	s32i.n	a11, a1, 0
4008170d:	db0b      	addi.n	a13, a11, -1
4008170f:	0e0c      	movi.n	a14, 0
40081711:	10fa40        	and	a15, a10, a4
40081714:	76ea      	add.n	a7, a6, a14
40081716:	107750        	and	a7, a7, a5
40081719:	727a      	add.n	a7, a2, a7
4008171b:	0778      	l32i.n	a7, a7, 0
4008171d:	400f00        	ssr	a15
40081720:	91f070        	srl	a15, a7
40081723:	107c40        	and	a7, a12, a4
40081726:	bdea      	add.n	a11, a13, a14
40081728:	10bb50        	and	a11, a11, a5
4008172b:	b2ba      	add.n	a11, a2, a11
4008172d:	0bb8      	l32i.n	a11, a11, 0
4008172f:	400700        	ssr	a7
40081732:	91b0b0        	srl	a11, a11
40081735:	30bbf0        	xor	a11, a11, a15
40081738:	81f8      	l32i.n	a15, a1, 32
4008173a:	10bbf0        	and	a11, a11, a15
4008173d:	01cb56        	bnez	a11, 4008175d <gz_block+0x135>
40081740:	7e1b      	addi.n	a7, a14, 1
40081742:	00a1b2        	movi	a11, 0x100
40081745:	163be7        	bltu	a11, a14, 4008175f <gz_block+0x137>
40081748:	b76a      	add.n	a11, a7, a6
4008174a:	cc8b      	addi.n	a12, a12, 8
4008174c:	aa8b      	addi.n	a10, a10, 8
4008174e:	07ed      	mov.n	a14, a7
40081750:	71f8      	l32i.n	a15, a1, 28
40081752:	bb3bf7        	bltu	a11, a15, 40081711 <gz_block+0xe9>
40081755:	000186        	j	4008175f <gz_block+0x137>
40081758:	03bd      	mov.n	a11, a3
4008175a:	ffc586        	j	40081674 <gz_block+0x4c>
4008175d:	0e7d      	mov.n	a7, a14
4008175f:	03bd      	mov.n	a11, a3
40081761:	0237f6        	bgeui	a7, 3, 40081767 <gz_block+0x13f>
40081764:	ffc306        	j	40081674 <gz_block+0x4c>
40081767:	fe3881        	l32r	a8, 40081048 <run+0x1008> (400813ec <gz_length>)
4008176a:	6138      	l32i.n	a3, a1, 24
4008176c:	03ad      	mov.n	a10, a3
4008176e:	07cd      	mov.n	a12, a7
40081770:	0008e0        	callx8	a8
40081773:	0abd      	mov.n	a11, a10
40081775:	1188      	l32i.n	a8, a1, 4
40081777:	0198      	l32i.n	a9, a1, 0
40081779:	c0c890        	sub	a12, a8, a9
4008177c:	fe3481        	l32r	a8, 4008104c <run+0x100c> (400814b8 <gz_distance>)
4008177f:	03ad      	mov.n	a10, a3
40081781:	0008e0        	callx8	a8
40081784:	0abd      	mov.n	a11, a10
40081786:	676a      	add.n	a6, a7, a6
40081788:	7138      	l32i.n	a3, a1, 28
4008178a:	02b637        	bgeu	a6, a3, 40081790 <gz_block+0x168>
4008178d:	ffc186        	j	40081697 <gz_block+0x6f>
40081790:	5188      	l32i.n	a8, a1, 20
40081792:	109b80        	and	a9, a11, a8
40081795:	4183b0        	srli	a8, a11, 3
40081798:	fe24a1        	l32r	a10, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
4008179b:	1088a0        	and	a8, a8, a10
4008179e:	61a8      	l32i.n	a10, a1, 24
400817a0:	8a8a      	add.n	a8, a10, a8
400817a2:	006916        	beqz	a9, 400817ac <gz_block+0x184>
400817a5:	aa1c      	movi.n	a10, 26
400817a7:	0539a7        	bltu	a9, a10, 400817b0 <gz_block+0x188>
400817aa:	884b      	addi.n	a8, a8, 4
400817ac:	090c      	movi.n	a9, 0
400817ae:	0899      	s32i.n	a9, a8, 0
400817b0:	2b7b      	addi.n	a2, a11, 7
400817b2:	f01d      	retw.n
400817b4:	3b5c      	movi.n	a11, 83
400817b6:	2b7b      	addi.n	a2, a11, 7
400817b8:	f01d      	retw.n
	...

400817bc <gz_encode>:
400817bc:	006136        	entry	a1, 48
400817bf:	fe2081        	l32r	a8, 40081040 <run+0x1000> (1000 <corpus-0x3ffaf000>)
400817c2:	03b837        	bgeu	a8, a3, 400817c9 <gz_encode+0xd>
400817c5:	020c      	movi.n	a2, 0
400817c7:	f01d      	retw.n
400817c9:	fe1381        	l32r	a8, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
400817cc:	2489      	s32i.n	a8, a4, 8
400817ce:	070c      	movi.n	a7, 0
400817d0:	1479      	s32i.n	a7, a4, 4
400817d2:	fe1f81        	l32r	a8, 40081050 <run+0x1010> (88b1f <corpus-0x3ff274e1>)
400817d5:	0489      	s32i.n	a8, a4, 0
400817d7:	fe1f81        	l32r	a8, 40081054 <run+0x1014> (40081628 <gz_block>)
400817da:	02ad      	mov.n	a10, a2
400817dc:	03bd      	mov.n	a11, a3
400817de:	2149      	s32i.n	a4, a1, 8
400817e0:	04cd      	mov.n	a12, a4
400817e2:	05dd      	mov.n	a13, a5
400817e4:	0008e0        	callx8	a8
400817e7:	11a9      	s32i.n	a10, a1, 4
400817e9:	8a7b      	addi.n	a8, a10, 7
400817eb:	0189      	s32i.n	a8, a1, 0
400817ed:	fe0541        	l32r	a4, 40081004 <run+0xfc4> (76dc419 <corpus-0x388d3be7>)
400817f0:	fe06b1        	l32r	a11, 40081008 <run+0xfc8> (edb8832 <corpus-0x311f77ce>)
400817f3:	fe06c1        	l32r	a12, 4008100c <run+0xfcc> (1db71064 <corpus-0x2243ef9c>)
400817f6:	fe06d1        	l32r	a13, 40081010 <run+0xfd0> (3b6e20c8 <corpus-0x48cdf38>)
400817f9:	fe01e1        	l32r	a14, 40081000 <run+0xfc0> (edb88320 <gz_match+0xadb062cc>)
400817fc:	05fd      	mov.n	a15, a5
400817fe:	016730        	slli	a6, a7, 29
40081801:	316f60        	srai	a6, a6, 31
40081804:	106640        	and	a6, a6, a4
40081807:	019740        	slli	a9, a7, 28
4008180a:	319f90        	srai	a9, a9, 31
4008180d:	1099b0        	and	a9, a9, a11
40081810:	309960        	xor	a9, a9, a6
40081813:	016750        	slli	a6, a7, 27
40081816:	316f60        	srai	a6, a6, 31
40081819:	1066c0        	and	a6, a6, a12
4008181c:	309960        	xor	a9, a9, a6
4008181f:	016760        	slli	a6, a7, 26
40081822:	316f60        	srai	a6, a6, 31
40081825:	1066d0        	and	a6, a6, a13
40081828:	309960        	xor	a9, a9, a6
4008182b:	016720        	slli	a6, a7, 30
4008182e:	316f60        	srai	a6, a6, 31
40081831:	1066e0        	and	a6, a6, a14
40081834:	1a0c      	movi.n	a10, 1
40081836:	10a7a0        	and	a10, a7, a10
40081839:	60a0a0        	neg	a10, a10
4008183c:	10aae0        	and	a10, a10, a14
4008183f:	418170        	srli	a8, a7, 1
40081842:	308a80        	xor	a8, a10, a8
40081845:	41a180        	srli	a10, a8, 1
40081848:	30aa60        	xor	a10, a10, a6
4008184b:	4166a0        	srli	a6, a10, 6
4008184e:	309960        	xor	a9, a9, a6
40081851:	018860        	slli	a8, a8, 26
40081854:	318f80        	srai	a8, a8, 31
40081857:	fdef61        	l32r	a6, 40081014 <run+0xfd4> (76dc4190 <gz_match+0x36d4213c>)
4008185a:	108860        	and	a8, a8, a6
4008185d:	308980        	xor	a8, a9, a8
40081860:	019a60        	slli	a9, a10, 26
40081863:	319f90        	srai	a9, a9, 31
40081866:	1099e0        	and	a9, a9, a14
40081869:	308890        	xor	a8, a8, a9
4008186c:	0f89      	s32i.n	a8, a15, 0
4008186e:	ff4b      	addi.n	a15, a15, 4
40081870:	771b      	addi.n	a7, a7, 1
40081872:	88f766        	bnei	a7, 0x100, 400817fe <gz_encode+0x42>
40081875:	8b7c      	movi.n	a11, -8
40081877:	881c      	movi.n	a8, 24
40081879:	03c316        	beqz	a3, 400818b9 <gz_encode+0xfd>
4008187c:	fc7c      	movi.n	a12, -1
4008187e:	0d0c      	movi.n	a13, 0
40081880:	ce7c      	movi.n	a14, -4
40081882:	ffa0f2        	movi	a15, 255
40081885:	0d7d      	mov.n	a7, a13
40081887:	2148      	l32i.n	a4, a1, 8
40081889:	109d80        	and	a9, a13, a8
4008188c:	10a7e0        	and	a10, a7, a14
4008188f:	a2aa      	add.n	a10, a2, a10
40081891:	0aa8      	l32i.n	a10, a10, 0
40081893:	400900        	ssr	a9
40081896:	9190a0        	srl	a9, a10
40081899:	3099c0        	xor	a9, a9, a12
4008189c:	1099f0        	and	a9, a9, a15
4008189f:	a09950        	addx4	a9, a9, a5
400818a2:	0998      	l32i.n	a9, a9, 0
400818a4:	41a8c0        	srli	a10, a12, 8
400818a7:	30c9a0        	xor	a12, a9, a10
400818aa:	dd8b      	addi.n	a13, a13, 8
400818ac:	771b      	addi.n	a7, a7, 1
400818ae:	d79377        	bne	a3, a7, 40081889 <gz_encode+0xcd>
400818b1:	f97c      	movi.n	a9, -1
400818b3:	30ec90        	xor	a14, a12, a9
400818b6:	0000c6        	j	400818bd <gz_encode+0x101>
400818b9:	0e0c      	movi.n	a14, 0
400818bb:	2148      	l32i.n	a4, a1, 8
400818bd:	01a8      	l32i.n	a10, a1, 0
400818bf:	10bab0        	and	a11, a10, a11
400818c2:	10ca80        	and	a12, a10, a8
400818c5:	fde491        	l32r	a9, 40081058 <run+0x1018> (ffff <corpus-0x3ffa0001>)
400818c8:	10fe90        	and	a15, a14, a9
400818cb:	4193a0        	srli	a9, a10, 3
400818ce:	fdd6d1        	l32r	a13, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
400818d1:	1099d0        	and	a9, a9, a13
400818d4:	749a      	add.n	a7, a4, a9
400818d6:	191c      	movi.n	a9, 17
400818d8:	01fc16        	beqz	a12, 400818fb <gz_encode+0x13f>
400818db:	401c00        	ssl	a12
400818de:	a1af00        	sll	a10, a15
400818e1:	0768      	l32i.n	a6, a7, 0
400818e3:	20a6a0        	or	a10, a6, a10
400818e6:	07a9      	s32i.n	a10, a7, 0
400818e8:	113c97        	bltu	a12, a9, 400818fd <gz_encode+0x141>
400818eb:	0a2c      	movi.n	a10, 32
400818ed:	c0aac0        	sub	a10, a10, a12
400818f0:	400a00        	ssr	a10
400818f3:	91a0f0        	srl	a10, a15
400818f6:	17a9      	s32i.n	a10, a7, 4
400818f8:	000046        	j	400818fd <gz_encode+0x141>
400818fb:	07f9      	s32i.n	a15, a7, 0
400818fd:	0a1c      	movi.n	a10, 16
400818ff:	400a00        	ssr	a10
40081902:	91e0e0        	srl	a14, a14
40081905:	10cba2        	addi	a10, a11, 16
40081908:	107a80        	and	a7, a10, a8
4008190b:	41a3a0        	srli	a10, a10, 3
4008190e:	10aad0        	and	a10, a10, a13
40081911:	f4aa      	add.n	a15, a4, a10
40081913:	01f716        	beqz	a7, 40081936 <gz_encode+0x17a>
40081916:	401700        	ssl	a7
40081919:	a1ae00        	sll	a10, a14
4008191c:	0f68      	l32i.n	a6, a15, 0
4008191e:	20a6a0        	or	a10, a6, a10
40081921:	0fa9      	s32i.n	a10, a15, 0
40081923:	113797        	bltu	a7, a9, 40081938 <gz_encode+0x17c>
40081926:	0a2c      	movi.n	a10, 32
40081928:	c0aa70        	sub	a10, a10, a7
4008192b:	400a00        	ssr	a10
4008192e:	91a0e0        	srl	a10, a14
40081931:	1fa9      	s32i.n	a10, a15, 4
40081933:	000046        	j	40081938 <gz_encode+0x17c>
40081936:	0fe9      	s32i.n	a14, a15, 0
40081938:	11f8      	l32i.n	a15, a1, 4
4008193a:	27cfa2        	addi	a10, a15, 39
4008193d:	41a3a0        	srli	a10, a10, 3
40081940:	10aad0        	and	a10, a10, a13
40081943:	d4aa      	add.n	a13, a4, a10
40081945:	033c16        	beqz	a12, 4008197c <gz_encode+0x1c0>
40081948:	401c00        	ssl	a12
4008194b:	a1a300        	sll	a10, a3
4008194e:	0de8      	l32i.n	a14, a13, 0
40081950:	20aea0        	or	a10, a14, a10
40081953:	0da9      	s32i.n	a10, a13, 0
40081955:	0c3c97        	bltu	a12, a9, 40081965 <gz_encode+0x1a9>
40081958:	0a2c      	movi.n	a10, 32
4008195a:	c0aac0        	sub	a10, a10, a12
4008195d:	400a00        	ssr	a10
40081960:	91a030        	srl	a10, a3
40081963:	1da9      	s32i.n	a10, a13, 4
40081965:	30cba2        	addi	a10, a11, 48
40081968:	10ba80        	and	a11, a10, a8
4008196b:	4185a0        	srli	a8, a10, 5
4008196e:	018b16        	beqz	a11, 4008198a <gz_encode+0x1ce>
40081971:	1c3b97        	bltu	a11, a9, 40081991 <gz_encode+0x1d5>
40081974:	a08840        	addx4	a8, a8, a4
40081977:	884b      	addi.n	a8, a8, 4
40081979:	000406        	j	4008198d <gz_encode+0x1d1>
4008197c:	0d39      	s32i.n	a3, a13, 0
4008197e:	30cba2        	addi	a10, a11, 48
40081981:	10ba80        	and	a11, a10, a8
40081984:	4185a0        	srli	a8, a10, 5
40081987:	fe6b56        	bnez	a11, 40081971 <gz_encode+0x1b5>
4008198a:	a08840        	addx4	a8, a8, a4
4008198d:	090c      	movi.n	a9, 0
4008198f:	0899      	s32i.n	a9, a8, 0
40081991:	47cf82        	addi	a8, a15, 71
40081994:	412380        	srli	a2, a8, 3
40081997:	f01d      	retw.n
40081999:	000000        	ill

4008199c <gz_get>:
4008199c:	004136        	entry	a1, 32
4008199f:	f81c      	movi.n	a8, 31
400819a1:	109380        	and	a9, a3, a8
400819a4:	418330        	srli	a8, a3, 3
400819a7:	fda0a1        	l32r	a10, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
400819aa:	1088a0        	and	a8, a8, a10
400819ad:	a28a      	add.n	a10, a2, a8
400819af:	0a88      	l32i.n	a8, a10, 0
400819b1:	400900        	ssr	a9
400819b4:	918080        	srl	a8, a8
400819b7:	b94a      	add.n	a11, a9, a4
400819b9:	1c2c      	movi.n	a12, 33
400819bb:	0f3bc7        	bltu	a11, a12, 400819ce <gz_get+0x32>
400819be:	0b2c      	movi.n	a11, 32
400819c0:	c09b90        	sub	a9, a11, a9
400819c3:	1aa8      	l32i.n	a10, a10, 4
400819c5:	401900        	ssl	a9
400819c8:	a19a00        	sll	a9, a10
400819cb:	208980        	or	a8, a9, a8
400819ce:	f97c      	movi.n	a9, -1
400819d0:	401400        	ssl	a4
400819d3:	a1a900        	sll	a10, a9
400819d6:	309a90        	xor	a9, a10, a9
400819d9:	102890        	and	a2, a8, a9
400819dc:	f01d      	retw.n
	...

400819e0 <gz_read_length>:
400819e0:	004136        	entry	a1, 32
400819e3:	1da182        	movi	a8, 0x11d
400819e6:	049487        	bne	a4, a8, 400819ee <gz_read_length+0xe>
400819e9:	02a122        	movi	a2, 0x102
400819ec:	f01d      	retw.n
400819ee:	08a182        	movi	a8, 0x108
400819f1:	063847        	bltu	a8, a4, 400819fb <gz_read_length+0x1b>
400819f4:	02af82        	movi	a8, -254
400819f7:	248a      	add.n	a2, a4, a8
400819f9:	f01d      	retw.n
400819fb:	ffae82        	movi	a8, 0xfffffeff
400819fe:	848a      	add.n	a8, a4, a8
40081a00:	390c      	movi.n	a9, 3
40081a02:	109890        	and	a9, a8, a9
40081a05:	4a0c      	movi.n	a10, 4
40081a07:	20a9a0        	or	a10, a9, a10
40081a0a:	418280        	srli	a8, a8, 2
40081a0d:	980b      	addi.n	a9, a8, -1
40081a0f:	401900        	ssl	a9
40081a12:	a18a00        	sll	a8, a10
40081a15:	fa1c      	movi.n	a10, 31
40081a17:	10b3a0        	and	a11, a3, a10
40081a1a:	41a330        	srli	a10, a3, 3
40081a1d:	fd82c1        	l32r	a12, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
40081a20:	10aac0        	and	a10, a10, a12
40081a23:	c2aa      	add.n	a12, a2, a10
40081a25:	0ca8      	l32i.n	a10, a12, 0
40081a27:	400b00        	ssr	a11
40081a2a:	91a0a0        	srl	a10, a10
40081a2d:	d9ba      	add.n	a13, a9, a11
40081a2f:	1e2c      	movi.n	a14, 33
40081a31:	0f3de7        	bltu	a13, a14, 40081a44 <gz_read_length+0x64>
40081a34:	0d2c      	movi.n	a13, 32
40081a36:	c0bdb0        	sub	a11, a13, a11
40081a39:	1cc8      	l32i.n	a12, a12, 4
40081a3b:	401b00        	ssl	a11
40081a3e:	a1bc00        	sll	a11, a12
40081a41:	20aba0        	or	a10, a11, a10
40081a44:	fb7c      	movi.n	a11, -1
40081a46:	401900        	ssl	a9
40081a49:	a19b00        	sll	a9, a11
40081a4c:	3099b0        	xor	a9, a9, a11
40081a4f:	109a90        	and	a9, a10, a9
40081a52:	889a      	add.n	a8, a8, a9
40081a54:	283b      	addi.n	a2, a8, 3
40081a56:	f01d      	retw.n

40081a58 <gz_unpack>:
40081a58:	00c136        	entry	a1, 96
40081a5b:	7159      	s32i.n	a5, a1, 28
40081a5d:	b129      	s32i.n	a2, a1, 44
40081a5f:	485c      	movi.n	a8, 84
40081a61:	6139      	s32i.n	a3, a1, 24
40081a63:	02b387        	bgeu	a3, a8, 40081a69 <gz_unpack+0x11>
40081a66:	00d546        	j	40081dbf <gz_unpack+0x367>
40081a69:	090c      	movi.n	a9, 0
40081a6b:	375c      	movi.n	a7, 83
40081a6d:	f81c      	movi.n	a8, 31
40081a6f:	a189      	s32i.n	a8, a1, 40
40081a71:	fd6d81        	l32r	a8, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
40081a74:	9189      	s32i.n	a8, a1, 36
40081a76:	8c1c      	movi.n	a12, 24
40081a78:	082c      	movi.n	a8, 32
40081a7a:	4189      	s32i.n	a8, a1, 16
40081a7c:	fd7881        	l32r	a8, 4008105c <run+0x101c> (f00 <corpus-0x3ffaf100>)
40081a7f:	5189      	s32i.n	a8, a1, 20
40081a81:	00a182        	movi	a8, 0x100
40081a84:	c189      	s32i.n	a8, a1, 48
40081a86:	000346        	j	40081a97 <gz_unpack+0x3f>
40081a89:	0859      	s32i.n	a5, a8, 0
40081a8b:	991b      	addi.n	a9, a9, 1
40081a8d:	068d      	mov.n	a8, a6
40081a8f:	61a8      	l32i.n	a10, a1, 24
40081a91:	0237a7        	bltu	a7, a10, 40081a97 <gz_unpack+0x3f>
40081a94:	00ca46        	j	40081dc1 <gz_unpack+0x369>
40081a97:	a188      	l32i.n	a8, a1, 40
40081a99:	10a780        	and	a10, a7, a8
40081a9c:	418370        	srli	a8, a7, 3
40081a9f:	91b8      	l32i.n	a11, a1, 36
40081aa1:	1088b0        	and	a8, a8, a11
40081aa4:	b1b8      	l32i.n	a11, a1, 44
40081aa6:	bb8a      	add.n	a11, a11, a8
40081aa8:	0b88      	l32i.n	a8, a11, 0
40081aaa:	400a00        	ssr	a10
40081aad:	918080        	srl	a8, a8
40081ab0:	0f3ac7        	bltu	a10, a12, 40081ac3 <gz_unpack+0x6b>
40081ab3:	41d8      	l32i.n	a13, a1, 16
40081ab5:	c0ada0        	sub	a10, a13, a10
40081ab8:	1bb8      	l32i.n	a11, a11, 4
40081aba:	401a00        	ssl	a10
40081abd:	a1ab00        	sll	a10, a11
40081ac0:	208a80        	or	a8, a10, a8
40081ac3:	11a8c0        	slli	a10, a8, 4
40081ac6:	51b8      	l32i.n	a11, a1, 20
40081ac8:	10aab0        	and	a10, a10, a11
40081acb:	c1b8      	l32i.n	a11, a1, 48
40081acd:	10b8b0        	and	a11, a8, a11
40081ad0:	41b8b0        	srli	a11, a11, 8
40081ad3:	118880        	slli	a8, a8, 8
40081ad6:	2088b0        	or	a8, a8, a11
40081ad9:	fd61b1        	l32r	a11, 40081060 <run+0x1020> (f01 <corpus-0x3ffaf0ff>)
40081adc:	1088b0        	and	a8, a8, a11
40081adf:	1188c0        	slli	a8, a8, 4
40081ae2:	208a80        	or	a8, a10, a8
40081ae5:	41a280        	srli	a10, a8, 2
40081ae8:	fd5fb1        	l32r	a11, 40081064 <run+0x1024> (3300 <corpus-0x3ffacd00>)
40081aeb:	10aab0        	and	a10, a10, a11
40081aee:	fd5eb1        	l32r	a11, 40081068 <run+0x1028> (3310 <corpus-0x3ffaccf0>)
40081af1:	1088b0        	and	a8, a8, a11
40081af4:	1188e0        	slli	a8, a8, 2
40081af7:	208a80        	or	a8, a10, a8
40081afa:	41a180        	srli	a10, a8, 1
40081afd:	fd4bb1        	l32r	a11, 4008102c <run+0xfec> (5500 <corpus-0x3ffaab00>)
40081b00:	10aab0        	and	a10, a10, a11
40081b03:	fd4cb1        	l32r	a11, 40081034 <run+0xff4> (5540 <corpus-0x3ffaaac0>)
40081b06:	1088b0        	and	a8, a8, a11
40081b09:	1188f0        	slli	a8, a8, 1
40081b0c:	20aa80        	or	a10, a10, a8
40081b0f:	fd5781        	l32r	a8, 4008106c <run+0x102c> (3000 <corpus-0x3ffad000>)
40081b12:	2b3a87        	bltu	a10, a8, 40081b41 <gz_unpack+0xe9>
40081b15:	41d7a0        	srli	a13, a10, 7
40081b18:	a0cdb2        	addi	a11, a13, -96
40081b1b:	20a1e2        	movi	a14, 0x120
40081b1e:	2d3be7        	bltu	a11, a14, 40081b4f <gz_unpack+0xf7>
40081b21:	f0a1f2        	movi	a15, 0x1f0
40081b24:	10fdf0        	and	a15, a13, a15
40081b27:	80a162        	movi	a6, 0x180
40081b2a:	2f1f67        	beq	a15, a6, 40081b5d <gz_unpack+0x105>
40081b2d:	fd5031        	l32r	a3, 40081070 <run+0x1030> (c780 <corpus-0x3ffa3880>)
40081b30:	3133a7        	bltu	a3, a10, 40081b65 <gz_unpack+0x10d>
40081b33:	333a87        	bltu	a10, a8, 40081b6a <gz_unpack+0x112>
40081b36:	050c      	movi.n	a5, 0
40081b38:	4128a0        	srli	a2, a10, 8
40081b3b:	393be7        	bltu	a11, a14, 40081b78 <gz_unpack+0x120>
40081b3e:	000e46        	j	40081b7b <gz_unpack+0x123>
40081b41:	777b      	addi.n	a7, a7, 7
40081b43:	41d7a0        	srli	a13, a10, 7
40081b46:	a0cdb2        	addi	a11, a13, -96
40081b49:	20a1e2        	movi	a14, 0x120
40081b4c:	d1bbe7        	bgeu	a11, a14, 40081b21 <gz_unpack+0xc9>
40081b4f:	778b      	addi.n	a7, a7, 8
40081b51:	f0a1f2        	movi	a15, 0x1f0
40081b54:	10fdf0        	and	a15, a13, a15
40081b57:	80a162        	movi	a6, 0x180
40081b5a:	cf9f67        	bne	a15, a6, 40081b2d <gz_unpack+0xd5>
40081b5d:	778b      	addi.n	a7, a7, 8
40081b5f:	fd4431        	l32r	a3, 40081070 <run+0x1030> (c780 <corpus-0x3ffa3880>)
40081b62:	cdb3a7        	bgeu	a3, a10, 40081b33 <gz_unpack+0xdb>
40081b65:	779b      	addi.n	a7, a7, 9
40081b67:	cbba87        	bgeu	a10, a8, 40081b36 <gz_unpack+0xde>
40081b6a:	4159a0        	srli	a5, a10, 9
40081b6d:	c128      	l32i.n	a2, a1, 48
40081b6f:	205520        	or	a5, a5, a2
40081b72:	4128a0        	srli	a2, a10, 8
40081b75:	02bbe7        	bgeu	a11, a14, 40081b7b <gz_unpack+0x123>
40081b78:	d0c252        	addi	a5, a2, -48
40081b7b:	081f67        	beq	a15, a6, 40081b87 <gz_unpack+0x12f>
40081b7e:	0b33a7        	bltu	a3, a10, 40081b8d <gz_unpack+0x135>
40081b81:	11f566        	bnei	a5, 0x100, 40081b96 <gz_unpack+0x13e>
40081b84:	0090c6        	j	40081dcb <gz_unpack+0x373>
40081b87:	58c252        	addi	a5, a2, 88
40081b8a:	f3b3a7        	bgeu	a3, a10, 40081b81 <gz_unpack+0x129>
40081b8d:	ffdd52        	addmi	a5, a13, 0xffffff00
40081b90:	02f566        	bnei	a5, 0x100, 40081b96 <gz_unpack+0x13e>
40081b93:	008d06        	j	40081dcb <gz_unpack+0x373>
40081b96:	060c      	movi.n	a6, 0
40081b98:	1da1b2        	movi	a11, 0x11d
40081b9b:	02bb57        	bgeu	a11, a5, 40081ba1 <gz_unpack+0x149>
40081b9e:	0088c6        	j	40081dc5 <gz_unpack+0x36d>
40081ba1:	ffa0d2        	movi	a13, 255
40081ba4:	243d57        	bltu	a13, a5, 40081bcc <gz_unpack+0x174>
40081ba7:	7188      	l32i.n	a8, a1, 28
40081ba9:	023987        	bltu	a9, a8, 40081baf <gz_unpack+0x157>
40081bac:	008546        	j	40081dc5 <gz_unpack+0x36d>
40081baf:	1189d0        	slli	a8, a9, 3
40081bb2:	10a8c0        	and	a10, a8, a12
40081bb5:	418580        	srli	a8, a8, 5
40081bb8:	a08840        	addx4	a8, a8, a4
40081bbb:	ecaa16        	beqz	a10, 40081a89 <gz_unpack+0x31>
40081bbe:	401a00        	ssl	a10
40081bc1:	a1a500        	sll	a10, a5
40081bc4:	08b8      	l32i.n	a11, a8, 0
40081bc6:	205ba0        	or	a5, a11, a10
40081bc9:	ffaf06        	j	40081a89 <gz_unpack+0x31>
40081bcc:	ffaee2        	movi	a14, 0xfffffeff
40081bcf:	08a132        	movi	a3, 0x108
40081bd2:	fa7c      	movi.n	a10, -1
40081bd4:	81a9      	s32i.n	a10, a1, 32
40081bd6:	0215b7        	beq	a5, a11, 40081bdc <gz_unpack+0x184>
40081bd9:	005286        	j	40081d27 <gz_unpack+0x2cf>
40081bdc:	02a1a2        	movi	a10, 0x102
40081bdf:	020c      	movi.n	a2, 0
40081be1:	0215b7        	beq	a5, a11, 40081be7 <gz_unpack+0x18f>
40081be4:	0071c6        	j	40081daf <gz_unpack+0x357>
40081be7:	02bd      	mov.n	a11, a2
40081be9:	013357        	bltu	a3, a5, 40081bee <gz_unpack+0x196>
40081bec:	02bd      	mov.n	a11, a2
40081bee:	bb7a      	add.n	a11, a11, a7
40081bf0:	a1e8      	l32i.n	a14, a1, 40
40081bf2:	10ebe0        	and	a14, a11, a14
40081bf5:	41f3b0        	srli	a15, a11, 3
40081bf8:	9178      	l32i.n	a7, a1, 36
40081bfa:	10ff70        	and	a15, a15, a7
40081bfd:	b178      	l32i.n	a7, a1, 44
40081bff:	77fa      	add.n	a7, a7, a15
40081c01:	07f8      	l32i.n	a15, a7, 0
40081c03:	400e00        	ssr	a14
40081c06:	91f0f0        	srl	a15, a15
40081c09:	c51c      	movi.n	a5, 28
40081c0b:	0f3e57        	bltu	a14, a5, 40081c1e <gz_unpack+0x1c6>
40081c0e:	4158      	l32i.n	a5, a1, 16
40081c10:	c0e5e0        	sub	a14, a5, a14
40081c13:	1778      	l32i.n	a7, a7, 4
40081c15:	401e00        	ssl	a14
40081c18:	a1e700        	sll	a14, a7
40081c1b:	20fef0        	or	a15, a14, a15
40081c1e:	11ef60        	slli	a14, a15, 10
40081c21:	108e80        	and	a8, a14, a8
40081c24:	11efc0        	slli	a14, a15, 4
40081c27:	c178      	l32i.n	a7, a1, 48
40081c29:	10ee70        	and	a14, a14, a7
40081c2c:	11ff40        	slli	a15, a15, 12
40081c2f:	20eef0        	or	a14, a14, a15
40081c32:	fd10f1        	l32r	a15, 40081074 <run+0x1034> (3100 <corpus-0x3ffacf00>)
40081c35:	10eef0        	and	a14, a14, a15
40081c38:	11eee0        	slli	a14, a14, 2
40081c3b:	2088e0        	or	a8, a8, a14
40081c3e:	41e180        	srli	a14, a8, 1
40081c41:	fcfef1        	l32r	a15, 4008103c <run+0xffc> (5000 <corpus-0x3ffab000>)
40081c44:	10eef0        	and	a14, a14, a15
40081c47:	fcfaf1        	l32r	a15, 40081030 <run+0xff0> (5400 <corpus-0x3ffaac00>)
40081c4a:	1088f0        	and	a8, a8, a15
40081c4d:	1188f0        	slli	a8, a8, 1
40081c50:	20ee80        	or	a14, a14, a8
40081c53:	080c      	movi.n	a8, 0
40081c55:	fd08f1        	l32r	a15, 40081078 <run+0x1038> (e800 <corpus-0x3ffa1800>)
40081c58:	02bfe7        	bgeu	a15, a14, 40081c5e <gz_unpack+0x206>
40081c5b:	005886        	j	40081dc1 <gz_unpack+0x369>
40081c5e:	41fbe0        	srli	a15, a14, 11
40081c61:	fcfd71        	l32r	a7, 40081058 <run+0x1018> (ffff <corpus-0x3ffa0001>)
40081c64:	10ee70        	and	a14, a14, a7
40081c67:	7b5b      	addi.n	a7, a11, 5
40081c69:	fd04b1        	l32r	a11, 4008107c <run+0x103c> (1801 <corpus-0x3ffae7ff>)
40081c6c:	5a3eb7        	bltu	a14, a11, 40081cca <gz_unpack+0x272>
40081c6f:	a1b8      	l32i.n	a11, a1, 40
40081c71:	1037b0        	and	a3, a7, a11
40081c74:	41b370        	srli	a11, a7, 3
40081c77:	91e8      	l32i.n	a14, a1, 36
40081c79:	10bbe0        	and	a11, a11, a14
40081c7c:	b1e8      	l32i.n	a14, a1, 44
40081c7e:	2eba      	add.n	a2, a14, a11
40081c80:	02b8      	l32i.n	a11, a2, 0
40081c82:	400300        	ssr	a3
40081c85:	91b0b0        	srl	a11, a11
40081c88:	1e0c      	movi.n	a14, 1
40081c8a:	10efe0        	and	a14, a15, a14
40081c8d:	250c      	movi.n	a5, 2
40081c8f:	20ee50        	or	a14, a14, a5
40081c92:	41f1f0        	srli	a15, a15, 1
40081c95:	5f0b      	addi.n	a5, a15, -1
40081c97:	401500        	ssl	a5
40081c9a:	a1ee00        	sll	a14, a14
40081c9d:	31e9      	s32i.n	a14, a1, 12
40081c9f:	e53a      	add.n	a14, a5, a3
40081ca1:	1f2c      	movi.n	a15, 33
40081ca3:	0f3ef7        	bltu	a14, a15, 40081cb6 <gz_unpack+0x25e>
40081ca6:	41e8      	l32i.n	a14, a1, 16
40081ca8:	c0ee30        	sub	a14, a14, a3
40081cab:	12f8      	l32i.n	a15, a2, 4
40081cad:	401e00        	ssl	a14
40081cb0:	a1ef00        	sll	a14, a15
40081cb3:	20beb0        	or	a11, a14, a11
40081cb6:	757a      	add.n	a7, a5, a7
40081cb8:	401500        	ssl	a5
40081cbb:	81f8      	l32i.n	a15, a1, 32
40081cbd:	a1ef00        	sll	a14, a15
40081cc0:	30eef0        	xor	a14, a14, a15
40081cc3:	10bbe0        	and	a11, a11, a14
40081cc6:	31e8      	l32i.n	a14, a1, 12
40081cc8:	fbea      	add.n	a15, a11, a14
40081cca:	71b8      	l32i.n	a11, a1, 28
40081ccc:	c0bb90        	sub	a11, a11, a9
40081ccf:	02bba7        	bgeu	a11, a10, 40081cd5 <gz_unpack+0x27d>
40081cd2:	003ac6        	j	40081dc1 <gz_unpack+0x369>
40081cd5:	023f97        	bltu	a15, a9, 40081cdb <gz_unpack+0x283>
40081cd8:	003946        	j	40081dc1 <gz_unpack+0x369>
40081cdb:	8188      	l32i.n	a8, a1, 32
40081cdd:	308f80        	xor	a8, a15, a8
40081ce0:	11b8d0        	slli	a11, a8, 3
40081ce3:	11e9d0        	slli	a14, a9, 3
40081ce6:	000286        	j	40081cf4 <gz_unpack+0x29c>
40081ce9:	05f9      	s32i.n	a15, a5, 0
40081ceb:	ee8b      	addi.n	a14, a14, 8
40081ced:	aa0b      	addi.n	a10, a10, -1
40081cef:	991b      	addi.n	a9, a9, 1
40081cf1:	d98a16        	beqz	a10, 40081a8d <gz_unpack+0x35>
40081cf4:	fbea      	add.n	a15, a11, a14
40081cf6:	10ffc0        	and	a15, a15, a12
40081cf9:	589a      	add.n	a5, a8, a9
40081cfb:	c37c      	movi.n	a3, -4
40081cfd:	105530        	and	a5, a5, a3
40081d00:	545a      	add.n	a5, a4, a5
40081d02:	0558      	l32i.n	a5, a5, 0
40081d04:	400f00        	ssr	a15
40081d07:	91f050        	srl	a15, a5
40081d0a:	10ffd0        	and	a15, a15, a13
40081d0d:	103ec0        	and	a3, a14, a12
40081d10:	4155e0        	srli	a5, a14, 5
40081d13:	a05540        	addx4	a5, a5, a4
40081d16:	fcf316        	beqz	a3, 40081ce9 <gz_unpack+0x291>
40081d19:	401300        	ssl	a3
40081d1c:	a1ff00        	sll	a15, a15
40081d1f:	0538      	l32i.n	a3, a5, 0
40081d21:	20f3f0        	or	a15, a3, a15
40081d24:	fff046        	j	40081ce9 <gz_unpack+0x291>
40081d27:	0c3357        	bltu	a3, a5, 40081d37 <gz_unpack+0x2df>
40081d2a:	02afa2        	movi	a10, -254
40081d2d:	a5aa      	add.n	a10, a5, a10
40081d2f:	020c      	movi.n	a2, 0
40081d31:	7a95b7        	bne	a5, a11, 40081daf <gz_unpack+0x357>
40081d34:	ffabc6        	j	40081be7 <gz_unpack+0x18f>
40081d37:	11e9      	s32i.n	a14, a1, 4
40081d39:	a5ea      	add.n	a10, a5, a14
40081d3b:	3e0c      	movi.n	a14, 3
40081d3d:	10eae0        	and	a14, a10, a14
40081d40:	420c      	movi.n	a2, 4
40081d42:	20ee20        	or	a14, a14, a2
40081d45:	41a2a0        	srli	a10, a10, 2
40081d48:	fa0b      	addi.n	a15, a10, -1
40081d4a:	401f00        	ssl	a15
40081d4d:	a1ae00        	sll	a10, a14
40081d50:	31a9      	s32i.n	a10, a1, 12
40081d52:	a1a8      	l32i.n	a10, a1, 40
40081d54:	10e7a0        	and	a14, a7, a10
40081d57:	412370        	srli	a2, a7, 3
40081d5a:	91a8      	l32i.n	a10, a1, 36
40081d5c:	1022a0        	and	a2, a2, a10
40081d5f:	b1a8      	l32i.n	a10, a1, 44
40081d61:	aa2a      	add.n	a10, a10, a2
40081d63:	01a9      	s32i.n	a10, a1, 0
40081d65:	0a28      	l32i.n	a2, a10, 0
40081d67:	400e00        	ssr	a14
40081d6a:	91a020        	srl	a10, a2
40081d6d:	21f9      	s32i.n	a15, a1, 8
40081d6f:	ffea      	add.n	a15, a15, a14
40081d71:	122c      	movi.n	a2, 33
40081d73:	163f27        	bltu	a15, a2, 40081d8d <gz_unpack+0x335>
40081d76:	0afd      	mov.n	a15, a10
40081d78:	41a8      	l32i.n	a10, a1, 16
40081d7a:	c0eae0        	sub	a14, a10, a14
40081d7d:	01a8      	l32i.n	a10, a1, 0
40081d7f:	1a28      	l32i.n	a2, a10, 4
40081d81:	401e00        	ssl	a14
40081d84:	a1e200        	sll	a14, a2
40081d87:	20fef0        	or	a15, a14, a15
40081d8a:	000046        	j	40081d8f <gz_unpack+0x337>
40081d8d:	0afd      	mov.n	a15, a10
40081d8f:	21a8      	l32i.n	a10, a1, 8
40081d91:	401a00        	ssl	a10
40081d94:	81e8      	l32i.n	a14, a1, 32
40081d96:	a1ae00        	sll	a10, a14
40081d99:	30aae0        	xor	a10, a10, a14
40081d9c:	10afa0        	and	a10, a15, a10
40081d9f:	31e8      	l32i.n	a14, a1, 12
40081da1:	aeaa      	add.n	a10, a14, a10
40081da3:	aa3b      	addi.n	a10, a10, 3
40081da5:	11e8      	l32i.n	a14, a1, 4
40081da7:	020c      	movi.n	a2, 0
40081da9:	0295b7        	bne	a5, a11, 40081daf <gz_unpack+0x357>
40081dac:	ff8dc6        	j	40081be7 <gz_unpack+0x18f>
40081daf:	b5ea      	add.n	a11, a5, a14
40081db1:	41b2b0        	srli	a11, a11, 2
40081db4:	bb0b      	addi.n	a11, a11, -1
40081db6:	023357        	bltu	a3, a5, 40081dbc <gz_unpack+0x364>
40081db9:	ff8bc6        	j	40081bec <gz_unpack+0x194>
40081dbc:	ff8b86        	j	40081bee <gz_unpack+0x196>
40081dbf:	080c      	movi.n	a8, 0
40081dc1:	082d      	mov.n	a2, a8
40081dc3:	f01d      	retw.n
40081dc5:	068d      	mov.n	a8, a6
40081dc7:	082d      	mov.n	a2, a8
40081dc9:	f01d      	retw.n
40081dcb:	0a0c      	movi.n	a10, 0
40081dcd:	180c      	movi.n	a8, 1
40081dcf:	08bd      	mov.n	a11, a8
40081dd1:	71c8      	l32i.n	a12, a1, 28
40081dd3:	011c97        	beq	a12, a9, 40081dd8 <gz_unpack+0x380>
40081dd6:	0abd      	mov.n	a11, a10
40081dd8:	977b      	addi.n	a9, a7, 7
40081dda:	61c8      	l32i.n	a12, a1, 24
40081ddc:	3099c0        	xor	a9, a9, a12
40081ddf:	8c0c      	movi.n	a12, 8
40081de1:	0139c7        	bltu	a9, a12, 40081de6 <gz_unpack+0x38e>
40081de4:	0a8d      	mov.n	a8, a10
40081de6:	108b80        	and	a8, a11, a8
40081de9:	082d      	mov.n	a2, a8
40081deb:	f01d      	retw.n
40081ded:	000000        	ill

40081df0 <gz_decode>:
40081df0:	008136        	entry	a1, 64
40081df3:	5149      	s32i.n	a4, a1, 20
40081df5:	026d      	mov.n	a6, a2
40081df7:	fca281        	l32r	a8, 40081080 <run+0x1040> (ffffdfff <gz_match+0xbff7bfab>)
40081dfa:	838a      	add.n	a8, a3, a8
40081dfc:	020c      	movi.n	a2, 0
40081dfe:	fca191        	l32r	a9, 40081084 <run+0x1044> (ffffe013 <gz_match+0xbff7bfbf>)
40081e01:	01b897        	bgeu	a8, a9, 40081e06 <gz_decode+0x16>
40081e04:	f01d      	retw.n
40081e06:	0688      	l32i.n	a8, a6, 0
40081e08:	fc9291        	l32r	a9, 40081050 <run+0x1010> (88b1f <corpus-0x3ff274e1>)
40081e0b:	f59897        	bne	a8, a9, 40081e04 <gz_decode+0x14>
40081e0e:	2688      	l32i.n	a8, a6, 8
40081e10:	fc9e91        	l32r	a9, 40081088 <run+0x1048> (70000 <corpus-0x3ff40000>)
40081e13:	108890        	and	a8, a8, a9
40081e16:	fc8b91        	l32r	a9, 40081044 <run+0x1004> (30000 <corpus-0x3ff80000>)
40081e19:	e79897        	bne	a8, a9, 40081e04 <gz_decode+0x14>
40081e1c:	1173d0        	slli	a7, a3, 3
40081e1f:	881c      	movi.n	a8, 24
40081e21:	4189      	s32i.n	a8, a1, 16
40081e23:	10e780        	and	a14, a7, a8
40081e26:	086c      	movi.n	a8, -32
40081e28:	b08380        	addx8	a8, a3, a8
40081e2b:	418380        	srli	a8, a8, 3
40081e2e:	fc7ec1        	l32r	a12, 40081028 <run+0xfe8> (1ffffffc <corpus-0x1ffb0004>)
40081e31:	1088c0        	and	a8, a8, a12
40081e34:	968a      	add.n	a9, a6, a8
40081e36:	0988      	l32i.n	a8, a9, 0
40081e38:	400e00        	ssr	a14
40081e3b:	918080        	srl	a8, a8
40081e3e:	1d1c      	movi.n	a13, 17
40081e40:	0f3ed7        	bltu	a14, a13, 40081e53 <gz_decode+0x63>
40081e43:	0a2c      	movi.n	a10, 32
40081e45:	c0aae0        	sub	a10, a10, a14
40081e48:	1998      	l32i.n	a9, a9, 4
40081e4a:	401a00        	ssl	a10
40081e4d:	a19900        	sll	a9, a9
40081e50:	208980        	or	a8, a9, a8
40081e53:	f0c792        	addi	a9, a7, -16
40081e56:	41a8      	l32i.n	a10, a1, 16
40081e58:	10a9a0        	and	a10, a9, a10
40081e5b:	419390        	srli	a9, a9, 3
40081e5e:	1099c0        	and	a9, a9, a12
40081e61:	b69a      	add.n	a11, a6, a9
40081e63:	0b98      	l32i.n	a9, a11, 0
40081e65:	400a00        	ssr	a10
40081e68:	919090        	srl	a9, a9
40081e6b:	fc7bf1        	l32r	a15, 40081058 <run+0x1018> (ffff <corpus-0x3ffa0001>)
40081e6e:	1048f0        	and	a4, a8, a15
40081e71:	0f3ad7        	bltu	a10, a13, 40081e84 <gz_decode+0x94>
40081e74:	082c      	movi.n	a8, 32
40081e76:	c088a0        	sub	a8, a8, a10
40081e79:	1ba8      	l32i.n	a10, a11, 4
40081e7b:	401800        	ssl	a8
40081e7e:	a18a00        	sll	a8, a10
40081e81:	209890        	or	a9, a8, a9
40081e84:	fc6f81        	l32r	a8, 40081040 <run+0x1000> (1000 <corpus-0x3ffaf000>)
40081e87:	02b847        	bgeu	a8, a4, 40081e8d <gz_decode+0x9d>
40081e8a:	ffdd86        	j	40081e04 <gz_decode+0x14>
40081e8d:	1089f0        	and	a8, a9, a15
40081e90:	f70856        	bnez	a8, 40081e04 <gz_decode+0x14>
40081e93:	01f9      	s32i.n	a15, a1, 0
40081e95:	11e9      	s32i.n	a14, a1, 4
40081e97:	21d9      	s32i.n	a13, a1, 8
40081e99:	31c9      	s32i.n	a12, a1, 12
40081e9b:	c0af82        	movi	a8, -64
40081e9e:	b03380        	addx8	a3, a3, a8
40081ea1:	fc7a81        	l32r	a8, 4008108c <run+0x104c> (40081a58 <gz_unpack>)
40081ea4:	06ad      	mov.n	a10, a6
40081ea6:	03bd      	mov.n	a11, a3
40081ea8:	51c8      	l32i.n	a12, a1, 20
40081eaa:	04dd      	mov.n	a13, a4
40081eac:	0008e0        	callx8	a8
40081eaf:	f51a16        	beqz	a10, 40081e04 <gz_decode+0x14>
40081eb2:	418330        	srli	a8, a3, 3
40081eb5:	31c8      	l32i.n	a12, a1, 12
40081eb7:	1088c0        	and	a8, a8, a12
40081eba:	a68a      	add.n	a10, a6, a8
40081ebc:	0a88      	l32i.n	a8, a10, 0
40081ebe:	11b8      	l32i.n	a11, a1, 4
40081ec0:	400b00        	ssr	a11
40081ec3:	918080        	srl	a8, a8
40081ec6:	092c      	movi.n	a9, 32
40081ec8:	21d8      	l32i.n	a13, a1, 8
40081eca:	0d3bd7        	bltu	a11, a13, 40081edb <gz_decode+0xeb>
40081ecd:	c0b9b0        	sub	a11, a9, a11
40081ed0:	1aa8      	l32i.n	a10, a10, 4
40081ed2:	401b00        	ssl	a11
40081ed5:	a1aa00        	sll	a10, a10
40081ed8:	208a80        	or	a8, a10, a8
40081edb:	41b8      	l32i.n	a11, a1, 16
40081edd:	01e8      	l32i.n	a14, a1, 0
40081edf:	d0c7a2        	addi	a10, a7, -48
40081ee2:	10bab0        	and	a11, a10, a11
40081ee5:	41a3a0        	srli	a10, a10, 3
40081ee8:	10aac0        	and	a10, a10, a12
40081eeb:	c6aa      	add.n	a12, a6, a10
40081eed:	0ca8      	l32i.n	a10, a12, 0
40081eef:	400b00        	ssr	a11
40081ef2:	91a0a0        	srl	a10, a10
40081ef5:	0d3bd7        	bltu	a11, a13, 40081f06 <gz_decode+0x116>
40081ef8:	c099b0        	sub	a9, a9, a11
40081efb:	1cb8      	l32i.n	a11, a12, 4
40081efd:	401900        	ssl	a9
40081f00:	a19b00        	sll	a9, a11
40081f03:	20a9a0        	or	a10, a9, a10
40081f06:	1088e0        	and	a8, a8, a14
40081f09:	3189      	s32i.n	a8, a1, 12
40081f0b:	118a00        	slli	a8, a10, 16
40081f0e:	2189      	s32i.n	a8, a1, 8
40081f10:	0a0c      	movi.n	a10, 0
40081f12:	fc3cb1        	l32r	a11, 40081004 <run+0xfc4> (76dc419 <corpus-0x388d3be7>)
40081f15:	fc3cc1        	l32r	a12, 40081008 <run+0xfc8> (edb8832 <corpus-0x311f77ce>)
40081f18:	fc3dd1        	l32r	a13, 4008100c <run+0xfcc> (1db71064 <corpus-0x2243ef9c>)
40081f1b:	fc3de1        	l32r	a14, 40081010 <run+0xfd0> (3b6e20c8 <corpus-0x48cdf38>)
40081f1e:	fc38f1        	l32r	a15, 40081000 <run+0xfc0> (edb88320 <gz_match+0xadb062cc>)
40081f21:	120c      	movi.n	a2, 1
40081f23:	fc3c61        	l32r	a6, 40081014 <run+0xfd4> (76dc4190 <gz_match+0x36d4213c>)
40081f26:	1159      	s32i.n	a5, a1, 4
40081f28:	053d      	mov.n	a3, a5
40081f2a:	018a30        	slli	a8, a10, 29
40081f2d:	318f80        	srai	a8, a8, 31
40081f30:	1088b0        	and	a8, a8, a11
40081f33:	019a40        	slli	a9, a10, 28
40081f36:	319f90        	srai	a9, a9, 31
40081f39:	1099c0        	and	a9, a9, a12
40081f3c:	308980        	xor	a8, a9, a8
40081f3f:	019a50        	slli	a9, a10, 27
40081f42:	319f90        	srai	a9, a9, 31
40081f45:	1099d0        	and	a9, a9, a13
40081f48:	308890        	xor	a8, a8, a9
40081f4b:	019a60        	slli	a9, a10, 26
40081f4e:	319f90        	srai	a9, a9, 31
40081f51:	1099e0        	and	a9, a9, a14
40081f54:	308890        	xor	a8, a8, a9
40081f57:	019a20        	slli	a9, a10, 30
40081f5a:	319f90        	srai	a9, a9, 31
40081f5d:	1099f0        	and	a9, a9, a15
40081f60:	107a20        	and	a7, a10, a2
40081f63:	607070        	neg	a7, a7
40081f66:	1077f0        	and	a7, a7, a15
40081f69:	4151a0        	srli	a5, a10, 1
40081f6c:	307750        	xor	a7, a7, a5
40081f6f:	415170        	srli	a5, a7, 1
40081f72:	309590        	xor	a9, a5, a9
40081f75:	415690        	srli	a5, a9, 6
40081f78:	308850        	xor	a8, a8, a5
40081f7b:	017760        	slli	a7, a7, 26
40081f7e:	317f70        	srai	a7, a7, 31
40081f81:	107760        	and	a7, a7, a6
40081f84:	308870        	xor	a8, a8, a7
40081f87:	019960        	slli	a9, a9, 26
40081f8a:	319f90        	srai	a9, a9, 31
40081f8d:	1099f0        	and	a9, a9, a15
40081f90:	308890        	xor	a8, a8, a9
40081f93:	0389      	s32i.n	a8, a3, 0
40081f95:	334b      	addi.n	a3, a3, 4
40081f97:	aa1b      	addi.n	a10, a10, 1
40081f99:	8dfa66        	bnei	a10, 0x100, 40081f2a <gz_decode+0x13a>
40081f9c:	3188      	l32i.n	a8, a1, 12
40081f9e:	2198      	l32i.n	a9, a1, 8
40081fa0:	209980        	or	a9, a9, a8
40081fa3:	080c      	movi.n	a8, 0
40081fa5:	08ad      	mov.n	a10, a8
40081fa7:	4138      	l32i.n	a3, a1, 16
40081fa9:	03b416        	beqz	a4, 40081fe8 <gz_decode+0x1f8>
40081fac:	fa7c      	movi.n	a10, -1
40081fae:	0b0c      	movi.n	a11, 0
40081fb0:	cc7c      	movi.n	a12, -4
40081fb2:	ffa0d2        	movi	a13, 255
40081fb5:	0bed      	mov.n	a14, a11
40081fb7:	1168      	l32i.n	a6, a1, 4
40081fb9:	5158      	l32i.n	a5, a1, 20
40081fbb:	10fb30        	and	a15, a11, a3
40081fbe:	107ec0        	and	a7, a14, a12
40081fc1:	757a      	add.n	a7, a5, a7
40081fc3:	0778      	l32i.n	a7, a7, 0
40081fc5:	400f00        	ssr	a15
40081fc8:	91f070        	srl	a15, a7
40081fcb:	30ffa0        	xor	a15, a15, a10
40081fce:	10ffd0        	and	a15, a15, a13
40081fd1:	a0ff60        	addx4	a15, a15, a6
40081fd4:	0ff8      	l32i.n	a15, a15, 0
40081fd6:	41a8a0        	srli	a10, a10, 8
40081fd9:	30afa0        	xor	a10, a15, a10
40081fdc:	bb8b      	addi.n	a11, a11, 8
40081fde:	ee1b      	addi.n	a14, a14, 1
40081fe0:	d794e7        	bne	a4, a14, 40081fbb <gz_decode+0x1cb>
40081fe3:	fb7c      	movi.n	a11, -1
40081fe5:	30aab0        	xor	a10, a10, a11
40081fe8:	029a97        	bne	a10, a9, 40081fee <gz_decode+0x1fe>
40081feb:	ff8546        	j	40081e04 <gz_decode+0x14>
40081fee:	082d      	mov.n	a2, a8
40081ff0:	f01d      	retw.n
	...

40081ff4 <gz_byte>:
40081ff4:	004136        	entry	a1, 32
40081ff7:	1183d0        	slli	a8, a3, 3
40081ffa:	891c      	movi.n	a9, 24
40081ffc:	108890        	and	a8, a8, a9
40081fff:	c97c      	movi.n	a9, -4
40082001:	109390        	and	a9, a3, a9
40082004:	929a      	add.n	a9, a2, a9
40082006:	0998      	l32i.n	a9, a9, 0
40082008:	400800        	ssr	a8
4008200b:	918090        	srl	a8, a9
4008200e:	ffa092        	movi	a9, 255
40082011:	102890        	and	a2, a8, a9
40082014:	f01d      	retw.n
	...

40082018 <gz_put>:
40082018:	004136        	entry	a1, 32
4008201b:	f81c      	movi.n	a8, 31
4008201d:	109380        	and	a9, a3, a8
40082020:	418530        	srli	a8, a3, 5
40082023:	a08820        	addx4	a8, a8, a2
40082026:	004916        	beqz	a9, 4008202e <gz_put+0x16>
40082029:	08a8      	l32i.n	a10, a8, 0
4008202b:	000046        	j	40082030 <gz_put+0x18>
4008202e:	0a0c      	movi.n	a10, 0
40082030:	401900        	ssl	a9
40082033:	a1b400        	sll	a11, a4
40082036:	20aab0        	or	a10, a10, a11
40082039:	08a9      	s32i.n	a10, a8, 0
4008203b:	a95a      	add.n	a10, a9, a5
4008203d:	1b2c      	movi.n	a11, 33
4008203f:	0c3ab7        	bltu	a10, a11, 4008204f <gz_put+0x37>
40082042:	0a2c      	movi.n	a10, 32
40082044:	c09a90        	sub	a9, a10, a9
40082047:	400900        	ssr	a9
4008204a:	919040        	srl	a9, a4
4008204d:	1899      	s32i.n	a9, a8, 4
4008204f:	253a      	add.n	a2, a5, a3
40082051:	f01d      	retw.n
	...

40082054 <gz_match>:
40082054:	004136        	entry	a1, 32
40082057:	52b357        	bgeu	a3, a5, 400820ad <gz_match+0x59>
4008205a:	1194d0        	slli	a9, a4, 3
4008205d:	11a3d0        	slli	a10, a3, 3
40082060:	0f0c      	movi.n	a15, 0
40082062:	8b1c      	movi.n	a11, 24
40082064:	cc7c      	movi.n	a12, -4
40082066:	ffa0d2        	movi	a13, 255
40082069:	00a1e2        	movi	a14, 0x100
4008206c:	108ab0        	and	a8, a10, a11
4008206f:	73fa      	add.n	a7, a3, a15
40082071:	1077c0        	and	a7, a7, a12
40082074:	727a      	add.n	a7, a2, a7
40082076:	0778      	l32i.n	a7, a7, 0
40082078:	400800        	ssr	a8
4008207b:	918070        	srl	a8, a7
4008207e:	1079b0        	and	a7, a9, a11
40082081:	64fa      	add.n	a6, a4, a15
40082083:	1066c0        	and	a6, a6, a12
40082086:	626a      	add.n	a6, a2, a6
40082088:	0668      	l32i.n	a6, a6, 0
4008208a:	400700        	ssr	a7
4008208d:	917060        	srl	a7, a6
40082090:	308780        	xor	a8, a7, a8
40082093:	1088d0        	and	a8, a8, a13
40082096:	019856        	bnez	a8, 400820b3 <gz_match+0x5f>
40082099:	8f1b      	addi.n	a8, a15, 1
4008209b:	0a3ef7        	bltu	a14, a15, 400820a9 <gz_match+0x55>
4008209e:	783a      	add.n	a7, a8, a3
400820a0:	998b      	addi.n	a9, a9, 8
400820a2:	aa8b      	addi.n	a10, a10, 8
400820a4:	08fd      	mov.n	a15, a8
400820a6:	c23757        	bltu	a7, a5, 4008206c <gz_match+0x18>
400820a9:	082d      	mov.n	a2, a8
400820ab:	f01d      	retw.n
400820ad:	080c      	movi.n	a8, 0
400820af:	082d      	mov.n	a2, a8
400820b1:	f01d      	retw.n
400820b3:	0f8d      	mov.n	a8, a15
400820b5:	082d      	mov.n	a2, a8
400820b7:	f01d      	retw.n
