
build/lx/esp32-gcc.elf:     file format elf32-xtensa-le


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
4008005e:	016725        	call8	400816d0 <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0024 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	01b565        	call8	40081bc4 <gz_decode>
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

40081000 <gz_crc-0x4>:
40081000:	edb88320 	

40081004 <gz_crc>:
40081004:	004136        	entry	a1, 32
40081007:	fffe91        	l32r	a9, 40081000 <run+0xfc0> (edb88320 <gz_read_length+0xadb064a0>)
4008100a:	04dd      	mov.n	a13, a4
4008100c:	02ed      	mov.n	a14, a2
4008100e:	03fd      	mov.n	a15, a3
40081010:	04cd      	mov.n	a12, a4
40081012:	0a0c      	movi.n	a10, 0
40081014:	00a1b2        	movi	a11, 0x100
40081017:	000346        	j	40081028 <gz_crc+0x24>
4008101a:	090c      	movi.n	a9, 0
4008101c:	f87c      	movi.n	a8, -1
4008101e:	0fbd      	mov.n	a11, a15
40081020:	08cf56        	bnez	a15, 400810b0 <gz_crc+0xac>
40081023:	0f8d      	mov.n	a8, a15
40081025:	002c86        	j	400810db <gz_crc+0xd7>
40081028:	0480a0        	extui	a8, a10, 0, 1
4008102b:	608080        	neg	a8, a8
4008102e:	4171a0        	srli	a7, a10, 1
40081031:	108890        	and	a8, a8, a9
40081034:	308870        	xor	a8, a8, a7
40081037:	047080        	extui	a7, a8, 0, 1
4008103a:	607070        	neg	a7, a7
4008103d:	107790        	and	a7, a7, a9
40081040:	418180        	srli	a8, a8, 1
40081043:	308870        	xor	a8, a8, a7
40081046:	047080        	extui	a7, a8, 0, 1
40081049:	607070        	neg	a7, a7
4008104c:	107790        	and	a7, a7, a9
4008104f:	418180        	srli	a8, a8, 1
40081052:	308870        	xor	a8, a8, a7
40081055:	047080        	extui	a7, a8, 0, 1
40081058:	607070        	neg	a7, a7
4008105b:	107790        	and	a7, a7, a9
4008105e:	418180        	srli	a8, a8, 1
40081061:	308870        	xor	a8, a8, a7
40081064:	047080        	extui	a7, a8, 0, 1
40081067:	607070        	neg	a7, a7
4008106a:	107790        	and	a7, a7, a9
4008106d:	418180        	srli	a8, a8, 1
40081070:	308870        	xor	a8, a8, a7
40081073:	047080        	extui	a7, a8, 0, 1
40081076:	607070        	neg	a7, a7
40081079:	107790        	and	a7, a7, a9
4008107c:	418180        	srli	a8, a8, 1
4008107f:	308870        	xor	a8, a8, a7
40081082:	047080        	extui	a7, a8, 0, 1
40081085:	607070        	neg	a7, a7
40081088:	107790        	and	a7, a7, a9
4008108b:	418180        	srli	a8, a8, 1
4008108e:	308870        	xor	a8, a8, a7
40081091:	047080        	extui	a7, a8, 0, 1
40081094:	607070        	neg	a7, a7
40081097:	418180        	srli	a8, a8, 1
4008109a:	107790        	and	a7, a7, a9
4008109d:	308870        	xor	a8, a8, a7
400810a0:	0c89      	s32i.n	a8, a12, 0
400810a2:	aa1b      	addi.n	a10, a10, 1
400810a4:	cc4b      	addi.n	a12, a12, 4
400810a6:	bb0b      	addi.n	a11, a11, -1
400810a8:	f7cb56        	bnez	a11, 40081028 <gz_crc+0x24>
400810ab:	ffdac6        	j	4008101a <gz_crc+0x16>
400810ae:	00          	.byte	00
400810af:	00          	.byte	00
400810b0:	41a290        	srli	a10, a9, 2
400810b3:	a0aae0        	addx4	a10, a10, a14
400810b6:	0aa8      	l32i.n	a10, a10, 0
400810b8:	41c880        	srli	a12, a8, 8
400810bb:	402900        	ssa8l	a9
400810be:	91a0a0        	srl	a10, a10
400810c1:	3088a0        	xor	a8, a8, a10
400810c4:	748080        	extui	a8, a8, 0, 8
400810c7:	a088d0        	addx4	a8, a8, a13
400810ca:	0888      	l32i.n	a8, a8, 0
400810cc:	991b      	addi.n	a9, a9, 1
400810ce:	3088c0        	xor	a8, a8, a12
400810d1:	bb0b      	addi.n	a11, a11, -1
400810d3:	fd9b56        	bnez	a11, 400810b0 <gz_crc+0xac>
400810d6:	f97c      	movi.n	a9, -1
400810d8:	308890        	xor	a8, a8, a9
400810db:	082d      	mov.n	a2, a8
400810dd:	f01d      	retw.n
400810df:	00          	.byte	00
400810e0:	0000aaaa 	
400810e4:	00005555 	
400810e8:	0000cccc 	
400810ec:	00003333 	
400810f0:	0000f0f0 	
400810f4:	00000f0f 	

400810f8 <gz_rev>:
400810f8:	004136        	entry	a1, 32
400810fb:	fff981        	l32r	a8, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
400810fe:	922a      	add.n	a9, a2, a2
40081100:	109980        	and	a9, a9, a8
40081103:	fff881        	l32r	a8, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
40081106:	412120        	srli	a2, a2, 1
40081109:	102280        	and	a2, a2, a8
4008110c:	fff7a1        	l32r	a10, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
4008110f:	209920        	or	a9, a9, a2
40081112:	1189e0        	slli	a8, a9, 2
40081115:	1088a0        	and	a8, a8, a10
40081118:	fff5a1        	l32r	a10, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
4008111b:	419290        	srli	a9, a9, 2
4008111e:	1099a0        	and	a9, a9, a10
40081121:	208890        	or	a8, a8, a9
40081124:	fff3a1        	l32r	a10, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
40081127:	1198c0        	slli	a9, a8, 4
4008112a:	1099a0        	and	a9, a9, a10
4008112d:	fff1a1        	l32r	a10, 400810f4 <gz_crc+0xf0> (f0f <corpus-0x3ffaf0f1>)
40081130:	418480        	srli	a8, a8, 4
40081133:	1088a0        	and	a8, a8, a10
40081136:	208980        	or	a8, a9, a8
40081139:	112880        	slli	a2, a8, 8
4008113c:	f42020        	extui	a2, a2, 0, 16
4008113f:	418880        	srli	a8, a8, 8
40081142:	f0c332        	addi	a3, a3, -16
40081145:	202280        	or	a2, a2, a8
40081148:	603030        	neg	a3, a3
4008114b:	400300        	ssr	a3
4008114e:	912020        	srl	a2, a2
40081151:	f01d      	retw.n
	...

40081154 <gz_symbol>:
40081154:	004136        	entry	a1, 32
40081157:	41a530        	srli	a10, a3, 5
4008115a:	8fa092        	movi	a9, 143
4008115d:	448030        	extui	a8, a3, 0, 5
40081160:	a02a20        	addx4	a2, a10, a2
40081163:	663947        	bltu	a9, a4, 400811cd <gz_symbol+0x79>
40081166:	ffdea1        	l32r	a10, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
40081169:	30c442        	addi	a4, a4, 48
4008116c:	944a      	add.n	a9, a4, a4
4008116e:	1099a0        	and	a9, a9, a10
40081171:	ffdca1        	l32r	a10, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
40081174:	414140        	srli	a4, a4, 1
40081177:	1044a0        	and	a4, a4, a10
4008117a:	ffdbb1        	l32r	a11, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
4008117d:	209940        	or	a9, a9, a4
40081180:	11a9e0        	slli	a10, a9, 2
40081183:	10aab0        	and	a10, a10, a11
40081186:	ffd9b1        	l32r	a11, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
40081189:	419290        	srli	a9, a9, 2
4008118c:	1099b0        	and	a9, a9, a11
4008118f:	209a90        	or	a9, a10, a9
40081192:	ffd7b1        	l32r	a11, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
40081195:	11a9c0        	slli	a10, a9, 4
40081198:	10aab0        	and	a10, a10, a11
4008119b:	419490        	srli	a9, a9, 4
4008119e:	209a90        	or	a9, a10, a9
400811a1:	18cc      	bnez.n	a8, 400811a6 <gz_symbol+0x52>
400811a3:	005d06        	j	4008131b <gz_symbol+0x1c7>
400811a6:	02a8      	l32i.n	a10, a2, 0
400811a8:	401800        	ssl	a8
400811ab:	a1b900        	sll	a11, a9
400811ae:	20aab0        	or	a10, a10, a11
400811b1:	02a9      	s32i.n	a10, a2, 0
400811b3:	0b2c      	movi.n	a11, 32
400811b5:	a88b      	addi.n	a10, a8, 8
400811b7:	0dbba7        	bgeu	a11, a10, 400811c8 <gz_symbol+0x74>
400811ba:	e0c882        	addi	a8, a8, -32
400811bd:	608080        	neg	a8, a8
400811c0:	400800        	ssr	a8
400811c3:	919090        	srl	a9, a9
400811c6:	1299      	s32i.n	a9, a2, 4
400811c8:	238b      	addi.n	a2, a3, 8
400811ca:	005486        	j	40081320 <gz_symbol+0x1cc>
400811cd:	ffa092        	movi	a9, 255
400811d0:	7d3947        	bltu	a9, a4, 40081251 <gz_symbol+0xfd>
400811d3:	ffc3a1        	l32r	a10, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
400811d6:	01d442        	addmi	a4, a4, 0x100
400811d9:	944a      	add.n	a9, a4, a4
400811db:	1099a0        	and	a9, a9, a10
400811de:	ffc1a1        	l32r	a10, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
400811e1:	414140        	srli	a4, a4, 1
400811e4:	1044a0        	and	a4, a4, a10
400811e7:	ffc0b1        	l32r	a11, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
400811ea:	209940        	or	a9, a9, a4
400811ed:	11a9e0        	slli	a10, a9, 2
400811f0:	10aab0        	and	a10, a10, a11
400811f3:	ffbeb1        	l32r	a11, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
400811f6:	419290        	srli	a9, a9, 2
400811f9:	1099b0        	and	a9, a9, a11
400811fc:	20aa90        	or	a10, a10, a9
400811ff:	ffbcb1        	l32r	a11, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
40081202:	119ac0        	slli	a9, a10, 4
40081205:	1099b0        	and	a9, a9, a11
40081208:	ffbbb1        	l32r	a11, 400810f4 <gz_crc+0xf0> (f0f <corpus-0x3ffaf0f1>)
4008120b:	41a4a0        	srli	a10, a10, 4
4008120e:	10aab0        	and	a10, a10, a11
40081211:	2099a0        	or	a9, a9, a10
40081214:	119980        	slli	a9, a9, 8
40081217:	419790        	srli	a9, a9, 7
4008121a:	849090        	extui	a9, a9, 0, 9
4008121d:	1a0c      	movi.n	a10, 1
4008121f:	2099a0        	or	a9, a9, a10
40081222:	48cc      	bnez.n	a8, 4008122a <gz_symbol+0xd6>
40081224:	0299      	s32i.n	a9, a2, 0
40081226:	000886        	j	4008124c <gz_symbol+0xf8>
40081229:	00          	.byte	00
4008122a:	02a8      	l32i.n	a10, a2, 0
4008122c:	401800        	ssl	a8
4008122f:	a1b900        	sll	a11, a9
40081232:	20aab0        	or	a10, a10, a11
40081235:	02a9      	s32i.n	a10, a2, 0
40081237:	0b2c      	movi.n	a11, 32
40081239:	a89b      	addi.n	a10, a8, 9
4008123b:	0dbba7        	bgeu	a11, a10, 4008124c <gz_symbol+0xf8>
4008123e:	e0c882        	addi	a8, a8, -32
40081241:	608080        	neg	a8, a8
40081244:	400800        	ssr	a8
40081247:	919090        	srl	a9, a9
4008124a:	1299      	s32i.n	a9, a2, 4
4008124c:	239b      	addi.n	a2, a3, 9
4008124e:	003386        	j	40081320 <gz_symbol+0x1cc>
40081251:	17a192        	movi	a9, 0x117
40081254:	703947        	bltu	a9, a4, 400812c8 <gz_symbol+0x174>
40081257:	ffa2a1        	l32r	a10, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
4008125a:	ffd442        	addmi	a4, a4, 0xffffff00
4008125d:	944a      	add.n	a9, a4, a4
4008125f:	1099a0        	and	a9, a9, a10
40081262:	ffa0a1        	l32r	a10, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
40081265:	414140        	srli	a4, a4, 1
40081268:	1044a0        	and	a4, a4, a10
4008126b:	ff9fb1        	l32r	a11, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
4008126e:	209940        	or	a9, a9, a4
40081271:	11a9e0        	slli	a10, a9, 2
40081274:	10aab0        	and	a10, a10, a11
40081277:	ff9db1        	l32r	a11, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
4008127a:	419290        	srli	a9, a9, 2
4008127d:	1099b0        	and	a9, a9, a11
40081280:	20aa90        	or	a10, a10, a9
40081283:	ff9bb1        	l32r	a11, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
40081286:	119ac0        	slli	a9, a10, 4
40081289:	1099b0        	and	a9, a9, a11
4008128c:	41a4a0        	srli	a10, a10, 4
4008128f:	2099a0        	or	a9, a9, a10
40081292:	119980        	slli	a9, a9, 8
40081295:	419990        	srli	a9, a9, 9
40081298:	48cc      	bnez.n	a8, 400812a0 <gz_symbol+0x14c>
4008129a:	0299      	s32i.n	a9, a2, 0
4008129c:	000886        	j	400812c2 <gz_symbol+0x16e>
4008129f:	00          	.byte	00
400812a0:	02a8      	l32i.n	a10, a2, 0
400812a2:	401800        	ssl	a8
400812a5:	a1b900        	sll	a11, a9
400812a8:	20aab0        	or	a10, a10, a11
400812ab:	02a9      	s32i.n	a10, a2, 0
400812ad:	0b2c      	movi.n	a11, 32
400812af:	a87b      	addi.n	a10, a8, 7
400812b1:	0dbba7        	bgeu	a11, a10, 400812c2 <gz_symbol+0x16e>
400812b4:	e0c882        	addi	a8, a8, -32
400812b7:	608080        	neg	a8, a8
400812ba:	400800        	ssr	a8
400812bd:	919090        	srl	a9, a9
400812c0:	1299      	s32i.n	a9, a2, 4
400812c2:	237b      	addi.n	a2, a3, 7
400812c4:	001606        	j	40081320 <gz_symbol+0x1cc>
400812c7:	00          	.byte	00
400812c8:	ff8691        	l32r	a9, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
400812cb:	a8c442        	addi	a4, a4, -88
400812ce:	a44a      	add.n	a10, a4, a4
400812d0:	10aa90        	and	a10, a10, a9
400812d3:	ff8491        	l32r	a9, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
400812d6:	414140        	srli	a4, a4, 1
400812d9:	104490        	and	a4, a4, a9
400812dc:	ff83b1        	l32r	a11, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
400812df:	20aa40        	or	a10, a10, a4
400812e2:	119ae0        	slli	a9, a10, 2
400812e5:	1099b0        	and	a9, a9, a11
400812e8:	ff81b1        	l32r	a11, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
400812eb:	41a2a0        	srli	a10, a10, 2
400812ee:	10aab0        	and	a10, a10, a11
400812f1:	2099a0        	or	a9, a9, a10
400812f4:	ff7fb1        	l32r	a11, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
400812f7:	11a9c0        	slli	a10, a9, 4
400812fa:	10aab0        	and	a10, a10, a11
400812fd:	ff7db1        	l32r	a11, 400810f4 <gz_crc+0xf0> (f0f <corpus-0x3ffaf0f1>)
40081300:	419490        	srli	a9, a9, 4
40081303:	1099b0        	and	a9, a9, a11
40081306:	20aa90        	or	a10, a10, a9
40081309:	119a80        	slli	a9, a10, 8
4008130c:	f49090        	extui	a9, a9, 0, 16
4008130f:	41a8a0        	srli	a10, a10, 8
40081312:	2099a0        	or	a9, a9, a10
40081315:	419890        	srli	a9, a9, 8
40081318:	e8a856        	bnez	a8, 400811a6 <gz_symbol+0x52>
4008131b:	0299      	s32i.n	a9, a2, 0
4008131d:	ffa9c6        	j	400811c8 <gz_symbol+0x74>
40081320:	f01d      	retw.n
	...

40081324 <gz_length>:
40081324:	004136        	entry	a1, 32
40081327:	02a182        	movi	a8, 0x102
4008132a:	025d      	mov.n	a5, a2
4008132c:	03bd      	mov.n	a11, a3
4008132e:	3e9487        	bne	a4, a8, 40081370 <gz_length+0x4c>
40081331:	418530        	srli	a8, a3, 5
40081334:	449030        	extui	a9, a3, 0, 5
40081337:	a08820        	addx4	a8, a8, a2
4008133a:	69cc      	bnez.n	a9, 40081344 <gz_length+0x20>
4008133c:	a3a092        	movi	a9, 163
4008133f:	0899      	s32i.n	a9, a8, 0
40081341:	000906        	j	40081369 <gz_length+0x45>
40081344:	08c8      	l32i.n	a12, a8, 0
40081346:	a3a0a2        	movi	a10, 163
40081349:	401900        	ssl	a9
4008134c:	a1da00        	sll	a13, a10
4008134f:	20ccd0        	or	a12, a12, a13
40081352:	08c9      	s32i.n	a12, a8, 0
40081354:	0d2c      	movi.n	a13, 32
40081356:	c98b      	addi.n	a12, a9, 8
40081358:	0dbdc7        	bgeu	a13, a12, 40081369 <gz_length+0x45>
4008135b:	e0c992        	addi	a9, a9, -32
4008135e:	609090        	neg	a9, a9
40081361:	400900        	ssr	a9
40081364:	91a0a0        	srl	a10, a10
40081367:	18a9      	s32i.n	a10, a8, 4
40081369:	2b8b      	addi.n	a2, a11, 8
4008136b:	0034c6        	j	40081442 <gz_length+0x11e>
4008136e:	00          	.byte	00
4008136f:	00          	.byte	00
40081370:	fdc462        	addi	a6, a4, -3
40081373:	0e86b6        	bltui	a6, 8, 40081385 <gz_length+0x61>
40081376:	120c      	movi.n	a2, 1
40081378:	418160        	srli	a8, a6, 1
4008137b:	024d      	mov.n	a4, a2
4008137d:	4c0c      	movi.n	a12, 4
4008137f:	7e88b6        	bltui	a8, 8, 40081401 <gz_length+0xdd>
40081382:	0018c6        	j	400813e9 <gz_length+0xc5>
40081385:	ff5681        	l32r	a8, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
40081388:	fec442        	addi	a4, a4, -2
4008138b:	944a      	add.n	a9, a4, a4
4008138d:	109980        	and	a9, a9, a8
40081390:	ff5581        	l32r	a8, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
40081393:	414140        	srli	a4, a4, 1
40081396:	104480        	and	a4, a4, a8
40081399:	ff53a1        	l32r	a10, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
4008139c:	209940        	or	a9, a9, a4
4008139f:	1189e0        	slli	a8, a9, 2
400813a2:	1088a0        	and	a8, a8, a10
400813a5:	419290        	srli	a9, a9, 2
400813a8:	208890        	or	a8, a8, a9
400813ab:	118840        	slli	a8, a8, 12
400813ae:	419530        	srli	a9, a3, 5
400813b1:	44a030        	extui	a10, a3, 0, 5
400813b4:	418980        	srli	a8, a8, 9
400813b7:	a09920        	addx4	a9, a9, a2
400813ba:	4acc      	bnez.n	a10, 400813c2 <gz_length+0x9e>
400813bc:	0989      	s32i.n	a8, a9, 0
400813be:	000886        	j	400813e4 <gz_length+0xc0>
400813c1:	00          	.byte	00
400813c2:	09c8      	l32i.n	a12, a9, 0
400813c4:	401a00        	ssl	a10
400813c7:	a1d800        	sll	a13, a8
400813ca:	20ccd0        	or	a12, a12, a13
400813cd:	09c9      	s32i.n	a12, a9, 0
400813cf:	0d2c      	movi.n	a13, 32
400813d1:	ca7b      	addi.n	a12, a10, 7
400813d3:	0dbdc7        	bgeu	a13, a12, 400813e4 <gz_length+0xc0>
400813d6:	e0caa2        	addi	a10, a10, -32
400813d9:	60a0a0        	neg	a10, a10
400813dc:	400a00        	ssr	a10
400813df:	918080        	srl	a8, a8
400813e2:	1989      	s32i.n	a8, a9, 4
400813e4:	2b7b      	addi.n	a2, a11, 7
400813e6:	001606        	j	40081442 <gz_length+0x11e>
400813e9:	221b      	addi.n	a2, a2, 1
400813eb:	400200        	ssr	a2
400813ee:	918060        	srl	a8, a6
400813f1:	f488f6        	bgeui	a8, 8, 400813e9 <gz_length+0xc5>
400813f4:	140c      	movi.n	a4, 1
400813f6:	401200        	ssl	a2
400813f9:	a14400        	sll	a4, a4
400813fc:	11c2e0        	slli	a12, a2, 2
400813ff:	440b      	addi.n	a4, a4, -1
40081401:	8c8a      	add.n	a8, a12, a8
40081403:	01a1c2        	movi	a12, 0x101
40081406:	c8ca      	add.n	a12, a8, a12
40081408:	05ad      	mov.n	a10, a5
4008140a:	ffd4a5        	call8	40081154 <gz_symbol>
4008140d:	4195a0        	srli	a9, a10, 5
40081410:	4480a0        	extui	a8, a10, 0, 5
40081413:	106640        	and	a6, a6, a4
40081416:	a09950        	addx4	a9, a9, a5
40081419:	0c0c      	movi.n	a12, 0
4008141b:	188c      	beqz.n	a8, 40081420 <gz_length+0xfc>
4008141d:	0029c2        	l32i	a12, a9, 0
40081420:	401800        	ssl	a8
40081423:	a1b600        	sll	a11, a6
40081426:	20bbc0        	or	a11, a11, a12
40081429:	09b9      	s32i.n	a11, a9, 0
4008142b:	0c2c      	movi.n	a12, 32
4008142d:	b82a      	add.n	a11, a8, a2
4008142f:	0dbcb7        	bgeu	a12, a11, 40081440 <gz_length+0x11c>
40081432:	e0c882        	addi	a8, a8, -32
40081435:	608080        	neg	a8, a8
40081438:	400800        	ssr	a8
4008143b:	916060        	srl	a6, a6
4008143e:	1969      	s32i.n	a6, a9, 4
40081440:	2a2a      	add.n	a2, a10, a2
40081442:	f01d      	retw.n

40081444 <gz_distance>:
40081444:	004136        	entry	a1, 32
40081447:	440b      	addi.n	a4, a4, -1
40081449:	41c530        	srli	a12, a3, 5
4008144c:	44b030        	extui	a11, a3, 0, 5
4008144f:	a0cc20        	addx4	a12, a12, a2
40081452:	419140        	srli	a9, a4, 1
40081455:	0b44b6        	bltui	a4, 4, 40081464 <gz_distance+0x20>
40081458:	180c      	movi.n	a8, 1
4008145a:	08ad      	mov.n	a10, a8
4008145c:	2d0c      	movi.n	a13, 2
4008145e:	5a49b6        	bltui	a9, 4, 400814bc <gz_distance+0x78>
40081461:	001006        	j	400814a5 <gz_distance+0x61>
40081464:	ff1fa1        	l32r	a10, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
40081467:	844a      	add.n	a8, a4, a4
40081469:	1088a0        	and	a8, a8, a10
4008146c:	208890        	or	a8, a8, a9
4008146f:	118820        	slli	a8, a8, 14
40081472:	418b80        	srli	a8, a8, 11
40081475:	3bcc      	bnez.n	a11, 4008147c <gz_distance+0x38>
40081477:	0c89      	s32i.n	a8, a12, 0
40081479:	000846        	j	4008149e <gz_distance+0x5a>
4008147c:	0c98      	l32i.n	a9, a12, 0
4008147e:	401b00        	ssl	a11
40081481:	a1a800        	sll	a10, a8
40081484:	2099a0        	or	a9, a9, a10
40081487:	0c99      	s32i.n	a9, a12, 0
40081489:	0a2c      	movi.n	a10, 32
4008148b:	9b5b      	addi.n	a9, a11, 5
4008148d:	0dba97        	bgeu	a10, a9, 4008149e <gz_distance+0x5a>
40081490:	e0cbb2        	addi	a11, a11, -32
40081493:	60b0b0        	neg	a11, a11
40081496:	400b00        	ssr	a11
40081499:	918080        	srl	a8, a8
4008149c:	1c89      	s32i.n	a8, a12, 4
4008149e:	235b      	addi.n	a2, a3, 5
400814a0:	003286        	j	4008156e <gz_distance+0x12a>
400814a3:	00          	.byte	00
400814a4:	00          	.byte	00
400814a5:	881b      	addi.n	a8, a8, 1
400814a7:	400800        	ssr	a8
400814aa:	919040        	srl	a9, a4
400814ad:	f449f6        	bgeui	a9, 4, 400814a5 <gz_distance+0x61>
400814b0:	1a0c      	movi.n	a10, 1
400814b2:	401800        	ssl	a8
400814b5:	a1aa00        	sll	a10, a10
400814b8:	d88a      	add.n	a13, a8, a8
400814ba:	aa0b      	addi.n	a10, a10, -1
400814bc:	ff09e1        	l32r	a14, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
400814bf:	99da      	add.n	a9, a9, a13
400814c1:	d99a      	add.n	a13, a9, a9
400814c3:	10dde0        	and	a13, a13, a14
400814c6:	ff07e1        	l32r	a14, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
400814c9:	419190        	srli	a9, a9, 1
400814cc:	1099e0        	and	a9, a9, a14
400814cf:	20dd90        	or	a13, a13, a9
400814d2:	ff05e1        	l32r	a14, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
400814d5:	119de0        	slli	a9, a13, 2
400814d8:	1099e0        	and	a9, a9, a14
400814db:	ff04e1        	l32r	a14, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
400814de:	41d2d0        	srli	a13, a13, 2
400814e1:	10dde0        	and	a13, a13, a14
400814e4:	2099d0        	or	a9, a9, a13
400814e7:	ff02e1        	l32r	a14, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
400814ea:	11d9c0        	slli	a13, a9, 4
400814ed:	10dde0        	and	a13, a13, a14
400814f0:	ff01e1        	l32r	a14, 400810f4 <gz_crc+0xf0> (f0f <corpus-0x3ffaf0f1>)
400814f3:	419490        	srli	a9, a9, 4
400814f6:	1099e0        	and	a9, a9, a14
400814f9:	20dd90        	or	a13, a13, a9
400814fc:	119d80        	slli	a9, a13, 8
400814ff:	335b      	addi.n	a3, a3, 5
40081501:	41d8d0        	srli	a13, a13, 8
40081504:	f49090        	extui	a9, a9, 0, 16
40081507:	2099d0        	or	a9, a9, a13
4008150a:	41e530        	srli	a14, a3, 5
4008150d:	419b90        	srli	a9, a9, 11
40081510:	10a4a0        	and	a10, a4, a10
40081513:	44d030        	extui	a13, a3, 0, 5
40081516:	a0ee20        	addx4	a14, a14, a2
40081519:	5bcc      	bnez.n	a11, 40081522 <gz_distance+0xde>
4008151b:	0c99      	s32i.n	a9, a12, 0
4008151d:	0eb8      	l32i.n	a11, a14, 0
4008151f:	000a46        	j	4008154c <gz_distance+0x108>
40081522:	0cf8      	l32i.n	a15, a12, 0
40081524:	401b00        	ssl	a11
40081527:	a14900        	sll	a4, a9
4008152a:	20ff40        	or	a15, a15, a4
4008152d:	0cf9      	s32i.n	a15, a12, 0
4008152f:	042c      	movi.n	a4, 32
40081531:	05cbf2        	addi	a15, a11, 5
40081534:	0eb4f7        	bgeu	a4, a15, 40081546 <gz_distance+0x102>
40081537:	e0cbb2        	addi	a11, a11, -32
4008153a:	60b0b0        	neg	a11, a11
4008153d:	400b00        	ssr	a11
40081540:	919090        	srl	a9, a9
40081543:	016c92        	s32i	a9, a12, 4
40081546:	0b0c      	movi.n	a11, 0
40081548:	0d8c      	beqz.n	a13, 4008154c <gz_distance+0x108>
4008154a:	0eb8      	l32i.n	a11, a14, 0
4008154c:	401d00        	ssl	a13
4008154f:	a19a00        	sll	a9, a10
40081552:	2099b0        	or	a9, a9, a11
40081555:	0e99      	s32i.n	a9, a14, 0
40081557:	0b2c      	movi.n	a11, 32
40081559:	98da      	add.n	a9, a8, a13
4008155b:	0dbb97        	bgeu	a11, a9, 4008156c <gz_distance+0x128>
4008155e:	e0cd92        	addi	a9, a13, -32
40081561:	609090        	neg	a9, a9
40081564:	400900        	ssr	a9
40081567:	91a0a0        	srl	a10, a10
4008156a:	1ea9      	s32i.n	a10, a14, 4
4008156c:	283a      	add.n	a2, a8, a3
4008156e:	f01d      	retw.n
40081570:	00030000 	

40081574 <gz_block>:
40081574:	006136        	entry	a1, 48
40081577:	059d      	mov.n	a9, a5
40081579:	2159      	s32i.n	a5, a1, 8
4008157b:	1149      	s32i.n	a4, a1, 4
4008157d:	0a0c      	movi.n	a10, 0
4008157f:	00a482        	movi	a8, 0x400
40081582:	038876        	loop	a8, 40081589 <gz_block+0x15>
40081585:	09a9      	s32i.n	a10, a9, 0
40081587:	994b      	addi.n	a9, a9, 4
40081589:	11a8      	l32i.n	a10, a1, 4
4008158b:	fff991        	l32r	a9, 40081570 <gz_distance+0x12c> (30000 <corpus-0x3ff80000>)
4008158e:	2a88      	l32i.n	a8, a10, 8
40081590:	208890        	or	a8, a8, a9
40081593:	2a89      	s32i.n	a8, a10, 8
40081595:	125316        	beqz	a3, 400816be <gz_block+0x14a>
40081598:	3b5c      	movi.n	a11, 83
4008159a:	070c      	movi.n	a7, 0
4008159c:	41c270        	srli	a12, a7, 2
4008159f:	11e7d0        	slli	a14, a7, 3
400815a2:	891c      	movi.n	a9, 24
400815a4:	872b      	addi.n	a8, a7, 2
400815a6:	571b      	addi.n	a5, a7, 1
400815a8:	a0cc20        	addx4	a12, a12, a2
400815ab:	10ee90        	and	a14, a14, a9
400815ae:	023837        	bltu	a8, a3, 400815b4 <gz_block+0x40>
400815b1:	0031c6        	j	4008167c <gz_block+0x108>
400815b4:	0c98      	l32i.n	a9, a12, 0
400815b6:	41a250        	srli	a10, a5, 2
400815b9:	41d280        	srli	a13, a8, 2
400815bc:	a0aa20        	addx4	a10, a10, a2
400815bf:	0aa8      	l32i.n	a10, a10, 0
400815c1:	a0dd20        	addx4	a13, a13, a2
400815c4:	400e00        	ssr	a14
400815c7:	919090        	srl	a9, a9
400815ca:	0df8      	l32i.n	a15, a13, 0
400815cc:	749090        	extui	a9, a9, 0, 8
400815cf:	11d9a0        	slli	a13, a9, 6
400815d2:	402500        	ssa8l	a5
400815d5:	91a0a0        	srl	a10, a10
400815d8:	74a0a0        	extui	a10, a10, 0, 8
400815db:	402800        	ssa8l	a8
400815de:	9180f0        	srl	a8, a15
400815e1:	c0dd90        	sub	a13, a13, a9
400815e4:	e0dd90        	subx4	a13, a13, a9
400815e7:	748080        	extui	a8, a8, 0, 8
400815ea:	119ab0        	slli	a9, a10, 5
400815ed:	c099a0        	sub	a9, a9, a10
400815f0:	88da      	add.n	a8, a8, a13
400815f2:	889a      	add.n	a8, a8, a9
400815f4:	2198      	l32i.n	a9, a1, 8
400815f6:	948080        	extui	a8, a8, 0, 10
400815f9:	a08890        	addx4	a8, a8, a9
400815fc:	08f8      	l32i.n	a15, a8, 0
400815fe:	0859      	s32i.n	a5, a8, 0
40081600:	078f16        	beqz	a15, 4008167c <gz_block+0x108>
40081603:	df0b      	addi.n	a13, a15, -1
40081605:	73b737        	bgeu	a7, a3, 4008167c <gz_block+0x108>
40081608:	07ad      	mov.n	a10, a7
4008160a:	060c      	movi.n	a6, 0
4008160c:	c08370        	sub	a8, a3, a7
4008160f:	06b357        	bgeu	a3, a5, 40081619 <gz_block+0xa5>
40081612:	180c      	movi.n	a8, 1
40081614:	01b9      	s32i.n	a11, a1, 0
40081616:	000046        	j	4008161b <gz_block+0xa7>
40081619:	01b9      	s32i.n	a11, a1, 0
4008161b:	f03d      	nop.n
4008161d:	368876        	loop	a8, 40081657 <gz_block+0xe3>
40081620:	4192a0        	srli	a9, a10, 2
40081623:	4142d0        	srli	a4, a13, 2
40081626:	a09920        	addx4	a9, a9, a2
40081629:	a04420        	addx4	a4, a4, a2
4008162c:	0998      	l32i.n	a9, a9, 0
4008162e:	0448      	l32i.n	a4, a4, 0
40081630:	402a00        	ssa8l	a10
40081633:	919090        	srl	a9, a9
40081636:	402d00        	ssa8l	a13
40081639:	914040        	srl	a4, a4
4008163c:	309940        	xor	a9, a9, a4
4008163f:	749090        	extui	a9, a9, 0, 8
40081642:	19dc      	bnez.n	a9, 40081657 <gz_block+0xe3>
40081644:	661b      	addi.n	a6, a6, 1
40081646:	feae42        	movi	a4, 0xfffffefe
40081649:	1b0c      	movi.n	a11, 1
4008164b:	464a      	add.n	a4, a6, a4
4008164d:	939b40        	movnez	a9, a11, a4
40081650:	aaba      	add.n	a10, a10, a11
40081652:	ddba      	add.n	a13, a13, a11
40081654:	fff916        	beqz	a9, 40081657 <gz_block+0xe3>
40081657:	01b8      	l32i.n	a11, a1, 0
40081659:	1f36b6        	bltui	a6, 3, 4008167c <gz_block+0x108>
4008165c:	1148      	l32i.n	a4, a1, 4
4008165e:	06cd      	mov.n	a12, a6
40081660:	04ad      	mov.n	a10, a4
40081662:	0061f2        	s32i	a15, a1, 0
40081665:	ffcbe5        	call8	40081324 <gz_length>
40081668:	01f8      	l32i.n	a15, a1, 0
4008166a:	0abd      	mov.n	a11, a10
4008166c:	c0c5f0        	sub	a12, a5, a15
4008166f:	04ad      	mov.n	a10, a4
40081671:	ffdd25        	call8	40081444 <gz_distance>
40081674:	0abd      	mov.n	a11, a10
40081676:	776a      	add.n	a7, a7, a6
40081678:	000506        	j	40081690 <gz_block+0x11c>
4008167b:	00          	.byte	00
4008167c:	0cc8      	l32i.n	a12, a12, 0
4008167e:	11a8      	l32i.n	a10, a1, 4
40081680:	400e00        	ssr	a14
40081683:	91c0c0        	srl	a12, a12
40081686:	74c0c0        	extui	a12, a12, 0, 8
40081689:	ffaca5        	call8	40081154 <gz_symbol>
4008168c:	0abd      	mov.n	a11, a10
4008168e:	057d      	mov.n	a7, a5
40081690:	02b737        	bgeu	a7, a3, 40081696 <gz_block+0x122>
40081693:	ffc146        	j	4008159c <gz_block+0x28>
40081696:	4490b0        	extui	a9, a11, 0, 5
40081699:	4185b0        	srli	a8, a11, 5
4008169c:	2b7b      	addi.n	a2, a11, 7
4008169e:	89cc      	bnez.n	a9, 400816aa <gz_block+0x136>
400816a0:	11a8      	l32i.n	a10, a1, 4
400816a2:	a088a0        	addx4	a8, a8, a10
400816a5:	0899      	s32i.n	a9, a8, 0
400816a7:	000546        	j	400816c0 <gz_block+0x14c>
400816aa:	997b      	addi.n	a9, a9, 7
400816ac:	0a2c      	movi.n	a10, 32
400816ae:	0eba97        	bgeu	a10, a9, 400816c0 <gz_block+0x14c>
400816b1:	1198      	l32i.n	a9, a1, 4
400816b3:	a08890        	addx4	a8, a8, a9
400816b6:	090c      	movi.n	a9, 0
400816b8:	1899      	s32i.n	a9, a8, 4
400816ba:	000086        	j	400816c0 <gz_block+0x14c>
400816bd:	00          	.byte	00
400816be:	a25c      	movi.n	a2, 90
400816c0:	f01d      	retw.n
400816c2:	00          	.byte	00
400816c3:	00          	.byte	00
400816c4:	00001000 	
400816c8:	00088b1f 	
400816cc:	0000ff00 	

400816d0 <gz_encode>:
400816d0:	006136        	entry	a1, 48
400816d3:	fffc81        	l32r	a8, 400816c4 <gz_block+0x150> (1000 <corpus-0x3ffaf000>)
400816d6:	027d      	mov.n	a7, a2
400816d8:	03bd      	mov.n	a11, a3
400816da:	04cd      	mov.n	a12, a4
400816dc:	05dd      	mov.n	a13, a5
400816de:	020c      	movi.n	a2, 0
400816e0:	02b837        	bgeu	a8, a3, 400816e6 <gz_encode+0x16>
400816e3:	007fc6        	j	400818e6 <gz_encode+0x216>
400816e6:	fff881        	l32r	a8, 400816c8 <gz_block+0x154> (88b1f <corpus-0x3ff274e1>)
400816e9:	1429      	s32i.n	a2, a4, 4
400816eb:	0489      	s32i.n	a8, a4, 0
400816ed:	fff781        	l32r	a8, 400816cc <gz_block+0x158> (ff00 <corpus-0x3ffa0100>)
400816f0:	07ad      	mov.n	a10, a7
400816f2:	2489      	s32i.n	a8, a4, 8
400816f4:	2159      	s32i.n	a5, a1, 8
400816f6:	1149      	s32i.n	a4, a1, 4
400816f8:	0139      	s32i.n	a3, a1, 0
400816fa:	ffe7a5        	call8	40081574 <gz_block>
400816fd:	21d8      	l32i.n	a13, a1, 8
400816ff:	5a7b      	addi.n	a5, a10, 7
40081701:	867c      	movi.n	a6, -8
40081703:	fe3f91        	l32r	a9, 40081000 <run+0xfc0> (edb88320 <gz_read_length+0xadb064a0>)
40081706:	01b8      	l32i.n	a11, a1, 0
40081708:	11c8      	l32i.n	a12, a1, 4
4008170a:	106560        	and	a6, a5, a6
4008170d:	0dfd      	mov.n	a15, a13
4008170f:	02ad      	mov.n	a10, a2
40081711:	00a1e2        	movi	a14, 0x100
40081714:	000446        	j	40081729 <gz_encode+0x59>
40081717:	f97c      	movi.n	a9, -1
40081719:	0a0c      	movi.n	a10, 0
4008171b:	8f1c      	movi.n	a15, 24
4008171d:	0bed      	mov.n	a14, a11
4008171f:	08db56        	bnez	a11, 400817b0 <gz_encode+0xe0>
40081722:	0b8d      	mov.n	a8, a11
40081724:	0bdd      	mov.n	a13, a11
40081726:	002fc6        	j	400817e9 <gz_encode+0x119>
40081729:	0480a0        	extui	a8, a10, 0, 1
4008172c:	608080        	neg	a8, a8
4008172f:	4141a0        	srli	a4, a10, 1
40081732:	108890        	and	a8, a8, a9
40081735:	308840        	xor	a8, a8, a4
40081738:	044080        	extui	a4, a8, 0, 1
4008173b:	604040        	neg	a4, a4
4008173e:	104490        	and	a4, a4, a9
40081741:	418180        	srli	a8, a8, 1
40081744:	308840        	xor	a8, a8, a4
40081747:	044080        	extui	a4, a8, 0, 1
4008174a:	604040        	neg	a4, a4
4008174d:	104490        	and	a4, a4, a9
40081750:	418180        	srli	a8, a8, 1
40081753:	308840        	xor	a8, a8, a4
40081756:	044080        	extui	a4, a8, 0, 1
40081759:	604040        	neg	a4, a4
4008175c:	104490        	and	a4, a4, a9
4008175f:	418180        	srli	a8, a8, 1
40081762:	308840        	xor	a8, a8, a4
40081765:	044080        	extui	a4, a8, 0, 1
40081768:	604040        	neg	a4, a4
4008176b:	104490        	and	a4, a4, a9
4008176e:	418180        	srli	a8, a8, 1
40081771:	308840        	xor	a8, a8, a4
40081774:	044080        	extui	a4, a8, 0, 1
40081777:	604040        	neg	a4, a4
4008177a:	104490        	and	a4, a4, a9
4008177d:	418180        	srli	a8, a8, 1
40081780:	308840        	xor	a8, a8, a4
40081783:	044080        	extui	a4, a8, 0, 1
40081786:	604040        	neg	a4, a4
40081789:	104490        	and	a4, a4, a9
4008178c:	418180        	srli	a8, a8, 1
4008178f:	308840        	xor	a8, a8, a4
40081792:	044080        	extui	a4, a8, 0, 1
40081795:	604040        	neg	a4, a4
40081798:	418180        	srli	a8, a8, 1
4008179b:	104490        	and	a4, a4, a9
4008179e:	308840        	xor	a8, a8, a4
400817a1:	0f89      	s32i.n	a8, a15, 0
400817a3:	aa1b      	addi.n	a10, a10, 1
400817a5:	ff4b      	addi.n	a15, a15, 4
400817a7:	ee0b      	addi.n	a14, a14, -1
400817a9:	f7ce56        	bnez	a14, 40081729 <gz_encode+0x59>
400817ac:	ffd9c6        	j	40081717 <gz_encode+0x47>
400817af:	00          	.byte	00
400817b0:	f482a0        	extui	a8, a10, 2, 16
400817b3:	1188e0        	slli	a8, a8, 2
400817b6:	878a      	add.n	a8, a7, a8
400817b8:	114ad0        	slli	a4, a10, 3
400817bb:	0888      	l32i.n	a8, a8, 0
400817bd:	1044f0        	and	a4, a4, a15
400817c0:	400400        	ssr	a4
400817c3:	918080        	srl	a8, a8
400817c6:	308980        	xor	a8, a9, a8
400817c9:	748080        	extui	a8, a8, 0, 8
400817cc:	a088d0        	addx4	a8, a8, a13
400817cf:	0888      	l32i.n	a8, a8, 0
400817d1:	419890        	srli	a9, a9, 8
400817d4:	309890        	xor	a9, a8, a9
400817d7:	aa1b      	addi.n	a10, a10, 1
400817d9:	ee0b      	addi.n	a14, a14, -1
400817db:	fd1e56        	bnez	a14, 400817b0 <gz_encode+0xe0>
400817de:	f87c      	movi.n	a8, -1
400817e0:	308980        	xor	a8, a9, a8
400817e3:	f4d080        	extui	a13, a8, 0, 16
400817e6:	f58080        	extui	a8, a8, 16, 16
400817e9:	8e1c      	movi.n	a14, 24
400817eb:	10c672        	addi	a7, a6, 16
400817ee:	41a560        	srli	a10, a6, 5
400817f1:	1095e0        	and	a9, a5, a14
400817f4:	41f570        	srli	a15, a7, 5
400817f7:	a0aac0        	addx4	a10, a10, a12
400817fa:	1c85e7        	bany	a5, a14, 4008181a <gz_encode+0x14a>
400817fd:	0ad9      	s32i.n	a13, a10, 0
400817ff:	a0ffc0        	addx4	a15, a15, a12
40081802:	0f98      	l32i.n	a9, a15, 0
40081804:	11a800        	slli	a10, a8, 16
40081807:	20c682        	addi	a8, a6, 32
4008180a:	2099a0        	or	a9, a9, a10
4008180d:	418580        	srli	a8, a8, 5
40081810:	0f99      	s32i.n	a9, a15, 0
40081812:	a088c0        	addx4	a8, a8, a12
40081815:	08b9      	s32i.n	a11, a8, 0
40081817:	003146        	j	400818e0 <gz_encode+0x210>
4008181a:	0ae8      	l32i.n	a14, a10, 0
4008181c:	401900        	ssl	a9
4008181f:	a15d00        	sll	a5, a13
40081822:	20ee50        	or	a14, a14, a5
40081825:	0ae9      	s32i.n	a14, a10, 0
40081827:	052c      	movi.n	a5, 32
40081829:	10c9e2        	addi	a14, a9, 16
4008182c:	04b5e7        	bgeu	a5, a14, 40081834 <gz_encode+0x164>
4008182f:	41d8d0        	srli	a13, a13, 8
40081832:	1ad9      	s32i.n	a13, a10, 4
40081834:	44a070        	extui	a10, a7, 0, 5
40081837:	a0ffc0        	addx4	a15, a15, a12
4008183a:	4aec      	bnez.n	a10, 40081862 <gz_encode+0x192>
4008183c:	20c6d2        	addi	a13, a6, 32
4008183f:	41d5d0        	srli	a13, a13, 5
40081842:	0f89      	s32i.n	a8, a15, 0
40081844:	a08dc0        	addx4	a8, a13, a12
40081847:	08d8      	l32i.n	a13, a8, 0
40081849:	401900        	ssl	a9
4008184c:	a1fb00        	sll	a15, a11
4008184f:	20ddf0        	or	a13, a13, a15
40081852:	08d9      	s32i.n	a13, a8, 0
40081854:	30c6f2        	addi	a15, a6, 48
40081857:	0d2c      	movi.n	a13, 32
40081859:	41f5f0        	srli	a15, a15, 5
4008185c:	553de7        	bltu	a13, a14, 400818b5 <gz_encode+0x1e5>
4008185f:	0018c6        	j	400818c6 <gz_encode+0x1f6>
40081862:	0fd8      	l32i.n	a13, a15, 0
40081864:	401a00        	ssl	a10
40081867:	a17800        	sll	a7, a8
4008186a:	20dd70        	or	a13, a13, a7
4008186d:	0fd9      	s32i.n	a13, a15, 0
4008186f:	10caa2        	addi	a10, a10, 16
40081872:	0d2c      	movi.n	a13, 32
40081874:	143da7        	bltu	a13, a10, 4008188c <gz_encode+0x1bc>
40081877:	20c682        	addi	a8, a6, 32
4008187a:	30c6a2        	addi	a10, a6, 48
4008187d:	41d580        	srli	a13, a8, 5
40081880:	41f5a0        	srli	a15, a10, 5
40081883:	a08dc0        	addx4	a8, a13, a12
40081886:	44a0a0        	extui	a10, a10, 0, 5
40081889:	000586        	j	400818a3 <gz_encode+0x1d3>
4008188c:	20c6d2        	addi	a13, a6, 32
4008188f:	30c6a2        	addi	a10, a6, 48
40081892:	418880        	srli	a8, a8, 8
40081895:	41d5d0        	srli	a13, a13, 5
40081898:	1f89      	s32i.n	a8, a15, 4
4008189a:	41f5a0        	srli	a15, a10, 5
4008189d:	a08dc0        	addx4	a8, a13, a12
400818a0:	44a0a0        	extui	a10, a10, 0, 5
400818a3:	08d8      	l32i.n	a13, a8, 0
400818a5:	401900        	ssl	a9
400818a8:	a17b00        	sll	a7, a11
400818ab:	20dd70        	or	a13, a13, a7
400818ae:	08d9      	s32i.n	a13, a8, 0
400818b0:	0d2c      	movi.n	a13, 32
400818b2:	0ebde7        	bgeu	a13, a14, 400818c4 <gz_encode+0x1f4>
400818b5:	e0c992        	addi	a9, a9, -32
400818b8:	609090        	neg	a9, a9
400818bb:	400900        	ssr	a9
400818be:	91b0b0        	srl	a11, a11
400818c1:	0168b2        	s32i	a11, a8, 4
400818c4:	9acc      	bnez.n	a10, 400818d1 <gz_encode+0x201>
400818c6:	a08fc0        	addx4	a8, a15, a12
400818c9:	090c      	movi.n	a9, 0
400818cb:	0899      	s32i.n	a9, a8, 0
400818cd:	0003c6        	j	400818e0 <gz_encode+0x210>
400818d0:	00          	.byte	00
400818d1:	10ca82        	addi	a8, a10, 16
400818d4:	092c      	movi.n	a9, 32
400818d6:	06b987        	bgeu	a9, a8, 400818e0 <gz_encode+0x210>
400818d9:	a08fc0        	addx4	a8, a15, a12
400818dc:	090c      	movi.n	a9, 0
400818de:	1899      	s32i.n	a9, a8, 4
400818e0:	40c662        	addi	a6, a6, 64
400818e3:	412360        	srli	a2, a6, 3
400818e6:	f01d      	retw.n

400818e8 <gz_unpack>:
400818e8:	006136        	entry	a1, 48
400818eb:	0e0c      	movi.n	a14, 0
400818ed:	0159      	s32i.n	a5, a1, 0
400818ef:	385c      	movi.n	a8, 83
400818f1:	0f2c      	movi.n	a15, 32
400818f3:	00ac86        	j	40081ba9 <gz_unpack+0x2c1>
400818f6:	00          	.byte	00
400818f7:	00          	.byte	00
400818f8:	00          	.byte	00
400818f9:	416580        	srli	a6, a8, 5
400818fc:	a06620        	addx4	a6, a6, a2
400818ff:	06b8      	l32i.n	a11, a6, 0
40081901:	44c080        	extui	a12, a8, 0, 5
40081904:	5c9b      	addi.n	a5, a12, 9
40081906:	400800        	ssr	a8
40081909:	91b0b0        	srl	a11, a11
4008190c:	10bf57        	bgeu	a15, a5, 40081920 <gz_unpack+0x38>
4008190f:	1668      	l32i.n	a6, a6, 4
40081911:	e0ccc2        	addi	a12, a12, -32
40081914:	60c0c0        	neg	a12, a12
40081917:	401c00        	ssl	a12
4008191a:	a1c600        	sll	a12, a6
4008191d:	20bbc0        	or	a11, a11, a12
40081920:	fdf061        	l32r	a6, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
40081923:	84b0b0        	extui	a11, a11, 0, 9
40081926:	cbba      	add.n	a12, a11, a11
40081928:	10cc60        	and	a12, a12, a6
4008192b:	fdee61        	l32r	a6, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
4008192e:	41b1b0        	srli	a11, a11, 1
40081931:	10bb60        	and	a11, a11, a6
40081934:	20ccb0        	or	a12, a12, a11
40081937:	fdec61        	l32r	a6, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
4008193a:	11bce0        	slli	a11, a12, 2
4008193d:	41c2c0        	srli	a12, a12, 2
40081940:	10cca0        	and	a12, a12, a10
40081943:	10bb60        	and	a11, a11, a6
40081946:	20bbc0        	or	a11, a11, a12
40081949:	11cbc0        	slli	a12, a11, 4
4008194c:	41b4b0        	srli	a11, a11, 4
4008194f:	10bb70        	and	a11, a11, a7
40081952:	10cc90        	and	a12, a12, a9
40081955:	20ccb0        	or	a12, a12, a11
40081958:	11bc80        	slli	a11, a12, 8
4008195b:	f4b0b0        	extui	a11, a11, 0, 16
4008195e:	41c8c0        	srli	a12, a12, 8
40081961:	20bbc0        	or	a11, a11, a12
40081964:	41c7b0        	srli	a12, a11, 7
40081967:	0d3dc7        	bltu	a13, a12, 40081978 <gz_unpack+0x90>
4008196a:	41b9b0        	srli	a11, a11, 9
4008196d:	01dbc2        	addmi	a12, a11, 0x100
40081970:	068b56        	bnez	a11, 400819dc <gz_unpack+0xf4>
40081973:	0010c6        	j	400819ba <gz_unpack+0xd2>
40081976:	00          	.byte	00
40081977:	00          	.byte	00
40081978:	a0cc62        	addi	a6, a12, -96
4008197b:	1fa152        	movi	a5, 0x11f
4008197e:	0a3567        	bltu	a5, a6, 4008198c <gz_unpack+0xa4>
40081981:	41b8b0        	srli	a11, a11, 8
40081984:	d0cbb2        	addi	a11, a11, -48
40081987:	888b      	addi.n	a8, a8, 8
40081989:	001746        	j	400819ea <gz_unpack+0x102>
4008198c:	80ae62        	movi	a6, 0xfffffe80
4008198f:	6c6a      	add.n	a6, a12, a6
40081991:	f50c      	movi.n	a5, 15
40081993:	09b567        	bgeu	a5, a6, 400819a0 <gz_unpack+0xb8>
40081996:	ffdcb2        	addmi	a11, a12, 0xffffff00
40081999:	889b      	addi.n	a8, a8, 9
4008199b:	0012c6        	j	400819ea <gz_unpack+0x102>
4008199e:	00          	.byte	00
4008199f:	00          	.byte	00
400819a0:	41b8b0        	srli	a11, a11, 8
400819a3:	58cbc2        	addi	a12, a11, 88
400819a6:	1da1b2        	movi	a11, 0x11d
400819a9:	888b      	addi.n	a8, a8, 8
400819ab:	05bbc7        	bgeu	a11, a12, 400819b4 <gz_unpack+0xcc>
400819ae:	020c      	movi.n	a2, 0
400819b0:	008246        	j	40081bbd <gz_unpack+0x2d5>
400819b3:	00          	.byte	00
400819b4:	6b9cb7        	bne	a12, a11, 40081a23 <gz_unpack+0x13b>
400819b7:	003246        	j	40081a84 <gz_unpack+0x19c>
400819ba:	88eb      	addi.n	a8, a8, 14
400819bc:	01a8      	l32i.n	a10, a1, 0
400819be:	418380        	srli	a8, a8, 3
400819c1:	413330        	srli	a3, a3, 3
400819c4:	090c      	movi.n	a9, 0
400819c6:	c08830        	sub	a8, a8, a3
400819c9:	120c      	movi.n	a2, 1
400819cb:	932980        	movnez	a2, a9, a8
400819ce:	c0eea0        	sub	a14, a14, a10
400819d1:	180c      	movi.n	a8, 1
400819d3:	9389e0        	movnez	a8, a9, a14
400819d6:	102280        	and	a2, a2, a8
400819d9:	007806        	j	40081bbd <gz_unpack+0x2d5>
400819dc:	08a1d2        	movi	a13, 0x108
400819df:	887b      	addi.n	a8, a8, 7
400819e1:	5b2b      	addi.n	a5, a11, 2
400819e3:	3c3dc7        	bltu	a13, a12, 40081a23 <gz_unpack+0x13b>
400819e6:	002746        	j	40081a87 <gz_unpack+0x19f>
400819e9:	00          	.byte	00
400819ea:	01c8      	l32i.n	a12, a1, 0
400819ec:	bebec7        	bgeu	a14, a12, 400819ae <gz_unpack+0xc6>
400819ef:	11ced0        	slli	a12, a14, 3
400819f2:	4165c0        	srli	a6, a12, 5
400819f5:	44c0c0        	extui	a12, a12, 0, 5
400819f8:	a06640        	addx4	a6, a6, a4
400819fb:	3ccc      	bnez.n	a12, 40081a02 <gz_unpack+0x11a>
400819fd:	06b9      	s32i.n	a11, a6, 0
400819ff:	000546        	j	40081a18 <gz_unpack+0x130>
40081a02:	0658      	l32i.n	a5, a6, 0
40081a04:	401c00        	ssl	a12
40081a07:	a1bb00        	sll	a11, a11
40081a0a:	2055b0        	or	a5, a5, a11
40081a0d:	0659      	s32i.n	a5, a6, 0
40081a0f:	cc8b      	addi.n	a12, a12, 8
40081a11:	03bfc7        	bgeu	a15, a12, 40081a18 <gz_unpack+0x130>
40081a14:	0b0c      	movi.n	a11, 0
40081a16:	16b9      	s32i.n	a11, a6, 4
40081a18:	ee1b      	addi.n	a14, a14, 1
40081a1a:	02b837        	bgeu	a8, a3, 40081a20 <gz_unpack+0x138>
40081a1d:	ffb606        	j	400818f9 <gz_unpack+0x11>
40081a20:	ffe286        	j	400819ae <gz_unpack+0xc6>
40081a23:	ffaeb2        	movi	a11, 0xfffffeff
40081a26:	ccba      	add.n	a12, a12, a11
40081a28:	4162c0        	srli	a6, a12, 2
40081a2b:	41b580        	srli	a11, a8, 5
40081a2e:	14c0c0        	extui	a12, a12, 0, 2
40081a31:	a0bb20        	addx4	a11, a11, a2
40081a34:	760b      	addi.n	a7, a6, -1
40081a36:	cc4b      	addi.n	a12, a12, 4
40081a38:	11b9      	s32i.n	a11, a1, 4
40081a3a:	401700        	ssl	a7
40081a3d:	a1cc00        	sll	a12, a12
40081a40:	21c9      	s32i.n	a12, a1, 8
40081a42:	11c8      	l32i.n	a12, a1, 4
40081a44:	44d080        	extui	a13, a8, 0, 5
40081a47:	0cc8      	l32i.n	a12, a12, 0
40081a49:	b7da      	add.n	a11, a7, a13
40081a4b:	052c      	movi.n	a5, 32
40081a4d:	400800        	ssr	a8
40081a50:	91c0c0        	srl	a12, a12
40081a53:	13b5b7        	bgeu	a5, a11, 40081a6a <gz_unpack+0x182>
40081a56:	11b8      	l32i.n	a11, a1, 4
40081a58:	e0cdd2        	addi	a13, a13, -32
40081a5b:	012bb2        	l32i	a11, a11, 4
40081a5e:	60d0d0        	neg	a13, a13
40081a61:	401d00        	ssl	a13
40081a64:	a1bb00        	sll	a11, a11
40081a67:	20ccb0        	or	a12, a12, a11
40081a6a:	1b0c      	movi.n	a11, 1
40081a6c:	401700        	ssl	a7
40081a6f:	a1bb00        	sll	a11, a11
40081a72:	bb0b      	addi.n	a11, a11, -1
40081a74:	10bbc0        	and	a11, a11, a12
40081a77:	21c8      	l32i.n	a12, a1, 8
40081a79:	880b      	addi.n	a8, a8, -1
40081a7b:	cc3b      	addi.n	a12, a12, 3
40081a7d:	5bca      	add.n	a5, a11, a12
40081a7f:	868a      	add.n	a8, a6, a8
40081a81:	000086        	j	40081a87 <gz_unpack+0x19f>
40081a84:	02a152        	movi	a5, 0x102
40081a87:	41d580        	srli	a13, a8, 5
40081a8a:	a0dd20        	addx4	a13, a13, a2
40081a8d:	0db8      	l32i.n	a11, a13, 0
40081a8f:	44c080        	extui	a12, a8, 0, 5
40081a92:	7c5b      	addi.n	a7, a12, 5
40081a94:	062c      	movi.n	a6, 32
40081a96:	400800        	ssr	a8
40081a99:	91b0b0        	srl	a11, a11
40081a9c:	10b677        	bgeu	a6, a7, 40081ab0 <gz_unpack+0x1c8>
40081a9f:	1dd8      	l32i.n	a13, a13, 4
40081aa1:	e0ccc2        	addi	a12, a12, -32
40081aa4:	60c0c0        	neg	a12, a12
40081aa7:	401c00        	ssl	a12
40081aaa:	a1cd00        	sll	a12, a13
40081aad:	20bbc0        	or	a11, a11, a12
40081ab0:	fd8cd1        	l32r	a13, 400810e0 <gz_crc+0xdc> (aaaa <corpus-0x3ffa5556>)
40081ab3:	44c0b0        	extui	a12, a11, 0, 5
40081ab6:	bcca      	add.n	a11, a12, a12
40081ab8:	10bbd0        	and	a11, a11, a13
40081abb:	fd8ad1        	l32r	a13, 400810e4 <gz_crc+0xe0> (5555 <corpus-0x3ffaaaab>)
40081abe:	41c1c0        	srli	a12, a12, 1
40081ac1:	10ccd0        	and	a12, a12, a13
40081ac4:	20bbc0        	or	a11, a11, a12
40081ac7:	fd88d1        	l32r	a13, 400810e8 <gz_crc+0xe4> (cccc <corpus-0x3ffa3334>)
40081aca:	11cbe0        	slli	a12, a11, 2
40081acd:	41b2b0        	srli	a11, a11, 2
40081ad0:	10bba0        	and	a11, a11, a10
40081ad3:	10ccd0        	and	a12, a12, a13
40081ad6:	20bcb0        	or	a11, a12, a11
40081ad9:	11abc0        	slli	a10, a11, 4
40081adc:	109a90        	and	a9, a10, a9
40081adf:	41b4b0        	srli	a11, a11, 4
40081ae2:	2099b0        	or	a9, a9, a11
40081ae5:	41b390        	srli	a11, a9, 3
40081ae8:	da1c      	movi.n	a10, 29
40081aea:	119980        	slli	a9, a9, 8
40081aed:	02bab7        	bgeu	a10, a11, 40081af3 <gz_unpack+0x20b>
40081af0:	ffae86        	j	400819ae <gz_unpack+0xc6>
40081af3:	885b      	addi.n	a8, a8, 5
40081af5:	044bf6        	bgeui	a11, 4, 40081afd <gz_unpack+0x215>
40081af8:	bb1b      	addi.n	a11, a11, 1
40081afa:	0012c6        	j	40081b49 <gz_unpack+0x261>
40081afd:	41a580        	srli	a10, a8, 5
40081b00:	419c90        	srli	a9, a9, 12
40081b03:	04b0b0        	extui	a11, a11, 0, 1
40081b06:	990b      	addi.n	a9, a9, -1
40081b08:	bb2b      	addi.n	a11, a11, 2
40081b0a:	a0aa20        	addx4	a10, a10, a2
40081b0d:	44c080        	extui	a12, a8, 0, 5
40081b10:	401900        	ssl	a9
40081b13:	a16b00        	sll	a6, a11
40081b16:	0ab8      	l32i.n	a11, a10, 0
40081b18:	d9ca      	add.n	a13, a9, a12
40081b1a:	072c      	movi.n	a7, 32
40081b1c:	400800        	ssr	a8
40081b1f:	91b0b0        	srl	a11, a11
40081b22:	10b7d7        	bgeu	a7, a13, 40081b36 <gz_unpack+0x24e>
40081b25:	1aa8      	l32i.n	a10, a10, 4
40081b27:	e0ccc2        	addi	a12, a12, -32
40081b2a:	60c0c0        	neg	a12, a12
40081b2d:	401c00        	ssl	a12
40081b30:	a1aa00        	sll	a10, a10
40081b33:	20bba0        	or	a11, a11, a10
40081b36:	1a0c      	movi.n	a10, 1
40081b38:	401900        	ssl	a9
40081b3b:	a1aa00        	sll	a10, a10
40081b3e:	aa0b      	addi.n	a10, a10, -1
40081b40:	10bab0        	and	a11, a10, a11
40081b43:	661b      	addi.n	a6, a6, 1
40081b45:	bb6a      	add.n	a11, a11, a6
40081b47:	889a      	add.n	a8, a8, a9
40081b49:	0198      	l32i.n	a9, a1, 0
40081b4b:	c099e0        	sub	a9, a9, a14
40081b4e:	02b957        	bgeu	a9, a5, 40081b54 <gz_unpack+0x26c>
40081b51:	ff9646        	j	400819ae <gz_unpack+0xc6>
40081b54:	02beb7        	bgeu	a14, a11, 40081b5a <gz_unpack+0x272>
40081b57:	ff94c6        	j	400819ae <gz_unpack+0xc6>
40081b5a:	c0deb0        	sub	a13, a14, a11
40081b5d:	117ed0        	slli	a7, a14, 3
40081b60:	80ee50        	add	a14, a14, a5
40081b63:	c0beb0        	sub	a11, a14, a11
40081b66:	c0cbd0        	sub	a12, a11, a13
40081b69:	3c8c76        	loop	a12, 40081ba9 <gz_unpack+0x2c1>
40081b6c:	4192d0        	srli	a9, a13, 2
40081b6f:	a09940        	addx4	a9, a9, a4
40081b72:	09a8      	l32i.n	a10, a9, 0
40081b74:	44b070        	extui	a11, a7, 0, 5
40081b77:	402d00        	ssa8l	a13
40081b7a:	91a0a0        	srl	a10, a10
40081b7d:	419570        	srli	a9, a7, 5
40081b80:	74a0a0        	extui	a10, a10, 0, 8
40081b83:	6b8b      	addi.n	a6, a11, 8
40081b85:	a09940        	addx4	a9, a9, a4
40081b88:	401b00        	ssl	a11
40081b8b:	a15a00        	sll	a5, a10
40081b8e:	3bcc      	bnez.n	a11, 40081b95 <gz_unpack+0x2ad>
40081b90:	09a9      	s32i.n	a10, a9, 0
40081b92:	0003c6        	j	40081ba5 <gz_unpack+0x2bd>
40081b95:	09a8      	l32i.n	a10, a9, 0
40081b97:	20aa50        	or	a10, a10, a5
40081b9a:	09a9      	s32i.n	a10, a9, 0
40081b9c:	0a2c      	movi.n	a10, 32
40081b9e:	03ba67        	bgeu	a10, a6, 40081ba5 <gz_unpack+0x2bd>
40081ba1:	0a0c      	movi.n	a10, 0
40081ba3:	19a9      	s32i.n	a10, a9, 4
40081ba5:	dd1b      	addi.n	a13, a13, 1
40081ba7:	778b      	addi.n	a7, a7, 8
40081ba9:	023837        	bltu	a8, a3, 40081baf <gz_unpack+0x2c7>
40081bac:	ff7f86        	j	400819ae <gz_unpack+0xc6>
40081baf:	fd4fa1        	l32r	a10, 400810ec <gz_crc+0xe8> (3333 <corpus-0x3ffacccd>)
40081bb2:	fd4f91        	l32r	a9, 400810f0 <gz_crc+0xec> (f0f0 <corpus-0x3ffa0f10>)
40081bb5:	fd4f71        	l32r	a7, 400810f4 <gz_crc+0xf0> (f0f <corpus-0x3ffaf0f1>)
40081bb8:	fd5c      	movi.n	a13, 95
40081bba:	ff4ec6        	j	400818f9 <gz_unpack+0x11>
40081bbd:	f01d      	retw.n
40081bbf:	00          	.byte	00
40081bc0:	00001fec 	

40081bc4 <gz_decode>:
40081bc4:	006136        	entry	a1, 48
40081bc7:	fffea1        	l32r	a10, 40081bc0 <gz_unpack+0x2d8> (1fec <corpus-0x3ffae014>)
40081bca:	ecc392        	addi	a9, a3, -20
40081bcd:	05ba97        	bgeu	a10, a9, 40081bd6 <gz_decode+0x12>
40081bd0:	020c      	movi.n	a2, 0
40081bd2:	007186        	j	40081d9c <gz_decode+0x1d8>
40081bd5:	00          	.byte	00
40081bd6:	2298      	l32i.n	a9, a2, 8
40081bd8:	fe66a1        	l32r	a10, 40081570 <gz_distance+0x12c> (30000 <corpus-0x3ff80000>)
40081bdb:	259090        	extui	a9, a9, 16, 3
40081bde:	119900        	slli	a9, a9, 16
40081be1:	c099a0        	sub	a9, a9, a10
40081be4:	1b0c      	movi.n	a11, 1
40081be6:	83b990        	moveqz	a11, a9, a9
40081be9:	fe3956        	bnez	a9, 40081bd0 <gz_decode+0xc>
40081bec:	feb791        	l32r	a9, 400816c8 <gz_block+0x154> (88b1f <corpus-0x3ff274e1>)
40081bef:	02a8      	l32i.n	a10, a2, 0
40081bf1:	c0aa90        	sub	a10, a10, a9
40081bf4:	190c      	movi.n	a9, 1
40081bf6:	839ba0        	moveqz	a9, a11, a10
40081bf9:	fd3956        	bnez	a9, 40081bd0 <gz_decode+0xc>
40081bfc:	f8c382        	addi	a8, a3, -8
40081bff:	11b8d0        	slli	a11, a8, 3
40081c02:	4175b0        	srli	a7, a11, 5
40081c05:	771b      	addi.n	a7, a7, 1
40081c07:	f47070        	extui	a7, a7, 0, 16
40081c0a:	a07720        	addx4	a7, a7, a2
40081c0d:	07d8      	l32i.n	a13, a7, 0
40081c0f:	4460b0        	extui	a6, a11, 0, 5
40081c12:	10c632        	addi	a3, a6, 16
40081c15:	082c      	movi.n	a8, 32
40081c17:	400b00        	ssr	a11
40081c1a:	91d0d0        	srl	a13, a13
40081c1d:	07b837        	bgeu	a8, a3, 40081c28 <gz_decode+0x64>
40081c20:	1788      	l32i.n	a8, a7, 4
40081c22:	118880        	slli	a8, a8, 8
40081c25:	20dd80        	or	a13, a13, a8
40081c28:	fea781        	l32r	a8, 400816c4 <gz_block+0x150> (1000 <corpus-0x3ffaf000>)
40081c2b:	f4d0d0        	extui	a13, a13, 0, 16
40081c2e:	1a0c      	movi.n	a10, 1
40081c30:	0138d7        	bltu	a8, a13, 40081c35 <gz_decode+0x71>
40081c33:	0a0c      	movi.n	a10, 0
40081c35:	30cbf2        	addi	a15, a11, 48
40081c38:	f495f0        	extui	a9, a15, 5, 16
40081c3b:	a09920        	addx4	a9, a9, a2
40081c3e:	0988      	l32i.n	a8, a9, 0
40081c40:	44c0f0        	extui	a12, a15, 0, 5
40081c43:	10ccc2        	addi	a12, a12, 16
40081c46:	0e2c      	movi.n	a14, 32
40081c48:	74a0a0        	extui	a10, a10, 0, 8
40081c4b:	400f00        	ssr	a15
40081c4e:	918080        	srl	a8, a8
40081c51:	08bec7        	bgeu	a14, a12, 40081c5d <gz_decode+0x99>
40081c54:	012992        	l32i	a9, a9, 4
40081c57:	119980        	slli	a9, a9, 8
40081c5a:	208890        	or	a8, a8, a9
40081c5d:	f48080        	extui	a8, a8, 0, 16
40081c60:	f6c856        	bnez	a8, 40081bd0 <gz_decode+0xc>
40081c63:	f69a56        	bnez	a10, 40081bd0 <gz_decode+0xc>
40081c66:	04cd      	mov.n	a12, a4
40081c68:	02ad      	mov.n	a10, a2
40081c6a:	11d9      	s32i.n	a13, a1, 4
40081c6c:	01b9      	s32i.n	a11, a1, 0
40081c6e:	ffc7a5        	call8	400818e8 <gz_unpack>
40081c71:	f5ba16        	beqz	a10, 40081bd0 <gz_decode+0xc>
40081c74:	fcc782        	addi	a8, a7, -4
40081c77:	0888      	l32i.n	a8, a8, 0
40081c79:	092c      	movi.n	a9, 32
40081c7b:	01b8      	l32i.n	a11, a1, 0
40081c7d:	11d8      	l32i.n	a13, a1, 4
40081c7f:	400600        	ssr	a6
40081c82:	918080        	srl	a8, a8
40081c85:	08b937        	bgeu	a9, a3, 40081c91 <gz_decode+0xcd>
40081c88:	002792        	l32i	a9, a7, 0
40081c8b:	119980        	slli	a9, a9, 8
40081c8e:	208890        	or	a8, a8, a9
40081c91:	10cbb2        	addi	a11, a11, 16
40081c94:	f4a5b0        	extui	a10, a11, 5, 16
40081c97:	a0aa20        	addx4	a10, a10, a2
40081c9a:	0a98      	l32i.n	a9, a10, 0
40081c9c:	44c0b0        	extui	a12, a11, 0, 5
40081c9f:	10ccc2        	addi	a12, a12, 16
40081ca2:	0e2c      	movi.n	a14, 32
40081ca4:	f48080        	extui	a8, a8, 0, 16
40081ca7:	400b00        	ssr	a11
40081caa:	919090        	srl	a9, a9
40081cad:	07bec7        	bgeu	a14, a12, 40081cb8 <gz_decode+0xf4>
40081cb0:	1aa8      	l32i.n	a10, a10, 4
40081cb2:	11aa80        	slli	a10, a10, 8
40081cb5:	2099a0        	or	a9, a9, a10
40081cb8:	11e900        	slli	a14, a9, 16
40081cbb:	20ee80        	or	a14, a14, a8
40081cbe:	fcd091        	l32r	a9, 40081000 <run+0xfc0> (edb88320 <gz_read_length+0xadb064a0>)
40081cc1:	05cd      	mov.n	a12, a5
40081cc3:	0a0c      	movi.n	a10, 0
40081cc5:	00a1b2        	movi	a11, 0x100
40081cc8:	000346        	j	40081cd9 <gz_decode+0x115>
40081ccb:	f97c      	movi.n	a9, -1
40081ccd:	0a0c      	movi.n	a10, 0
40081ccf:	8c1c      	movi.n	a12, 24
40081cd1:	0dbd      	mov.n	a11, a13
40081cd3:	089d56        	bnez	a13, 40081d60 <gz_decode+0x19c>
40081cd6:	002e46        	j	40081d93 <gz_decode+0x1cf>
40081cd9:	0480a0        	extui	a8, a10, 0, 1
40081cdc:	608080        	neg	a8, a8
40081cdf:	41f1a0        	srli	a15, a10, 1
40081ce2:	108890        	and	a8, a8, a9
40081ce5:	3088f0        	xor	a8, a8, a15
40081ce8:	04f080        	extui	a15, a8, 0, 1
40081ceb:	60f0f0        	neg	a15, a15
40081cee:	10ff90        	and	a15, a15, a9
40081cf1:	418180        	srli	a8, a8, 1
40081cf4:	3088f0        	xor	a8, a8, a15
40081cf7:	04f080        	extui	a15, a8, 0, 1
40081cfa:	60f0f0        	neg	a15, a15
40081cfd:	10ff90        	and	a15, a15, a9
40081d00:	418180        	srli	a8, a8, 1
40081d03:	3088f0        	xor	a8, a8, a15
40081d06:	04f080        	extui	a15, a8, 0, 1
40081d09:	60f0f0        	neg	a15, a15
40081d0c:	10ff90        	and	a15, a15, a9
40081d0f:	418180        	srli	a8, a8, 1
40081d12:	3088f0        	xor	a8, a8, a15
40081d15:	04f080        	extui	a15, a8, 0, 1
40081d18:	60f0f0        	neg	a15, a15
40081d1b:	10ff90        	and	a15, a15, a9
40081d1e:	418180        	srli	a8, a8, 1
40081d21:	3088f0        	xor	a8, a8, a15
40081d24:	04f080        	extui	a15, a8, 0, 1
40081d27:	60f0f0        	neg	a15, a15
40081d2a:	10ff90        	and	a15, a15, a9
40081d2d:	418180        	srli	a8, a8, 1
40081d30:	3088f0        	xor	a8, a8, a15
40081d33:	04f080        	extui	a15, a8, 0, 1
40081d36:	60f0f0        	neg	a15, a15
40081d39:	10ff90        	and	a15, a15, a9
40081d3c:	418180        	srli	a8, a8, 1
40081d3f:	3088f0        	xor	a8, a8, a15
40081d42:	04f080        	extui	a15, a8, 0, 1
40081d45:	60f0f0        	neg	a15, a15
40081d48:	418180        	srli	a8, a8, 1
40081d4b:	10ff90        	and	a15, a15, a9
40081d4e:	3088f0        	xor	a8, a8, a15
40081d51:	0c89      	s32i.n	a8, a12, 0
40081d53:	aa1b      	addi.n	a10, a10, 1
40081d55:	cc4b      	addi.n	a12, a12, 4
40081d57:	bb0b      	addi.n	a11, a11, -1
40081d59:	f7cb56        	bnez	a11, 40081cd9 <gz_decode+0x115>
40081d5c:	ffdac6        	j	40081ccb <gz_decode+0x107>
40081d5f:	00          	.byte	00
40081d60:	f482a0        	extui	a8, a10, 2, 16
40081d63:	1188e0        	slli	a8, a8, 2
40081d66:	848a      	add.n	a8, a4, a8
40081d68:	11dad0        	slli	a13, a10, 3
40081d6b:	0888      	l32i.n	a8, a8, 0
40081d6d:	10ddc0        	and	a13, a13, a12
40081d70:	400d00        	ssr	a13
40081d73:	918080        	srl	a8, a8
40081d76:	308980        	xor	a8, a9, a8
40081d79:	748080        	extui	a8, a8, 0, 8
40081d7c:	a08850        	addx4	a8, a8, a5
40081d7f:	0888      	l32i.n	a8, a8, 0
40081d81:	419890        	srli	a9, a9, 8
40081d84:	309890        	xor	a9, a8, a9
40081d87:	aa1b      	addi.n	a10, a10, 1
40081d89:	bb0b      	addi.n	a11, a11, -1
40081d8b:	fd1b56        	bnez	a11, 40081d60 <gz_decode+0x19c>
40081d8e:	fd7c      	movi.n	a13, -1
40081d90:	30d9d0        	xor	a13, a9, a13
40081d93:	c0eed0        	sub	a14, a14, a13
40081d96:	40fe20        	nsau	a2, a14
40081d99:	412520        	srli	a2, a2, 5
40081d9c:	f01d      	retw.n
	...

40081da0 <gz_byte>:
40081da0:	004136        	entry	a1, 32
40081da3:	418230        	srli	a8, a3, 2
40081da6:	a08820        	addx4	a8, a8, a2
40081da9:	0828      	l32i.n	a2, a8, 0
40081dab:	402300        	ssa8l	a3
40081dae:	912020        	srl	a2, a2
40081db1:	742020        	extui	a2, a2, 0, 8
40081db4:	f01d      	retw.n
	...

40081db8 <gz_put>:
40081db8:	004136        	entry	a1, 32
40081dbb:	419530        	srli	a9, a3, 5
40081dbe:	448030        	extui	a8, a3, 0, 5
40081dc1:	a09920        	addx4	a9, a9, a2
40081dc4:	0b0c      	movi.n	a11, 0
40081dc6:	002816        	beqz	a8, 40081dcc <gz_put+0x14>
40081dc9:	0029b2        	l32i	a11, a9, 0
40081dcc:	401800        	ssl	a8
40081dcf:	a1a400        	sll	a10, a4
40081dd2:	20aab0        	or	a10, a10, a11
40081dd5:	09a9      	s32i.n	a10, a9, 0
40081dd7:	0b2c      	movi.n	a11, 32
40081dd9:	a85a      	add.n	a10, a8, a5
40081ddb:	0dbba7        	bgeu	a11, a10, 40081dec <gz_put+0x34>
40081dde:	e0c882        	addi	a8, a8, -32
40081de1:	608080        	neg	a8, a8
40081de4:	400800        	ssr	a8
40081de7:	914040        	srl	a4, a4
40081dea:	1949      	s32i.n	a4, a9, 4
40081dec:	235a      	add.n	a2, a3, a5
40081dee:	f01d      	retw.n

40081df0 <gz_match>:
40081df0:	004136        	entry	a1, 32
40081df3:	02bd      	mov.n	a11, a2
40081df5:	47b357        	bgeu	a3, a5, 40081e40 <gz_match+0x50>
40081df8:	831b      	addi.n	a8, a3, 1
40081dfa:	020c      	movi.n	a2, 0
40081dfc:	feaed2        	movi	a13, 0xfffffefe
40081dff:	1c0c      	movi.n	a12, 1
40081e01:	c0a530        	sub	a10, a5, a3
40081e04:	01b587        	bgeu	a5, a8, 40081e09 <gz_match+0x19>
40081e07:	0cad      	mov.n	a10, a12
40081e09:	308a76        	loop	a10, 40081e3d <gz_match+0x4d>
40081e0c:	418240        	srli	a8, a4, 2
40081e0f:	419230        	srli	a9, a3, 2
40081e12:	a088b0        	addx4	a8, a8, a11
40081e15:	a099b0        	addx4	a9, a9, a11
40081e18:	0888      	l32i.n	a8, a8, 0
40081e1a:	0998      	l32i.n	a9, a9, 0
40081e1c:	402400        	ssa8l	a4
40081e1f:	918080        	srl	a8, a8
40081e22:	402300        	ssa8l	a3
40081e25:	919090        	srl	a9, a9
40081e28:	308890        	xor	a8, a8, a9
40081e2b:	748080        	extui	a8, a8, 0, 8
40081e2e:	08dc      	bnez.n	a8, 40081e42 <gz_match+0x52>
40081e30:	221b      	addi.n	a2, a2, 1
40081e32:	92da      	add.n	a9, a2, a13
40081e34:	938c90        	movnez	a8, a12, a9
40081e37:	331b      	addi.n	a3, a3, 1
40081e39:	441b      	addi.n	a4, a4, 1
40081e3b:	388c      	beqz.n	a8, 40081e42 <gz_match+0x52>
40081e3d:	000046        	j	40081e42 <gz_match+0x52>
40081e40:	020c      	movi.n	a2, 0
40081e42:	f01d      	retw.n

40081e44 <gz_get>:
40081e44:	004136        	entry	a1, 32
40081e47:	419530        	srli	a9, a3, 5
40081e4a:	a09920        	addx4	a9, a9, a2
40081e4d:	0928      	l32i.n	a2, a9, 0
40081e4f:	448030        	extui	a8, a3, 0, 5
40081e52:	a84a      	add.n	a10, a8, a4
40081e54:	0b2c      	movi.n	a11, 32
40081e56:	400300        	ssr	a3
40081e59:	912020        	srl	a2, a2
40081e5c:	10bba7        	bgeu	a11, a10, 40081e70 <gz_get+0x2c>
40081e5f:	1998      	l32i.n	a9, a9, 4
40081e61:	e0c882        	addi	a8, a8, -32
40081e64:	608080        	neg	a8, a8
40081e67:	401800        	ssl	a8
40081e6a:	a18900        	sll	a8, a9
40081e6d:	202280        	or	a2, a2, a8
40081e70:	180c      	movi.n	a8, 1
40081e72:	401400        	ssl	a4
40081e75:	a18800        	sll	a8, a8
40081e78:	880b      	addi.n	a8, a8, -1
40081e7a:	102820        	and	a2, a8, a2
40081e7d:	f01d      	retw.n
	...

40081e80 <gz_read_length>:
40081e80:	004136        	entry	a1, 32
40081e83:	1da182        	movi	a8, 0x11d
40081e86:	601487        	beq	a4, a8, 40081eea <gz_read_length+0x6a>
40081e89:	08a182        	movi	a8, 0x108
40081e8c:	083847        	bltu	a8, a4, 40081e98 <gz_read_length+0x18>
40081e8f:	02af82        	movi	a8, -254
40081e92:	248a      	add.n	a2, a4, a8
40081e94:	001546        	j	40081eed <gz_read_length+0x6d>
40081e97:	00          	.byte	00
40081e98:	ffae82        	movi	a8, 0xfffffeff
40081e9b:	448a      	add.n	a4, a4, a8
40081e9d:	41a530        	srli	a10, a3, 5
40081ea0:	418240        	srli	a8, a4, 2
40081ea3:	a0aa20        	addx4	a10, a10, a2
40081ea6:	880b      	addi.n	a8, a8, -1
40081ea8:	0a98      	l32i.n	a9, a10, 0
40081eaa:	144040        	extui	a4, a4, 0, 2
40081ead:	44b030        	extui	a11, a3, 0, 5
40081eb0:	444b      	addi.n	a4, a4, 4
40081eb2:	d8ba      	add.n	a13, a8, a11
40081eb4:	0e2c      	movi.n	a14, 32
40081eb6:	401800        	ssl	a8
40081eb9:	a1c400        	sll	a12, a4
40081ebc:	400300        	ssr	a3
40081ebf:	919090        	srl	a9, a9
40081ec2:	10bed7        	bgeu	a14, a13, 40081ed6 <gz_read_length+0x56>
40081ec5:	1aa8      	l32i.n	a10, a10, 4
40081ec7:	e0cbb2        	addi	a11, a11, -32
40081eca:	60b0b0        	neg	a11, a11
40081ecd:	401b00        	ssl	a11
40081ed0:	a1aa00        	sll	a10, a10
40081ed3:	2099a0        	or	a9, a9, a10
40081ed6:	120c      	movi.n	a2, 1
40081ed8:	401800        	ssl	a8
40081edb:	a12200        	sll	a2, a2
40081ede:	220b      	addi.n	a2, a2, -1
40081ee0:	104290        	and	a4, a2, a9
40081ee3:	8c3b      	addi.n	a8, a12, 3
40081ee5:	248a      	add.n	a2, a4, a8
40081ee7:	000086        	j	40081eed <gz_read_length+0x6d>
40081eea:	02a122        	movi	a2, 0x102
40081eed:	f01d      	retw.n
