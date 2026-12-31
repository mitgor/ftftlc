
build/lx/esp32-previous.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40080000 <_start-0x8>:
40080000:	0004000f 	
40080004:	3ffef000 	

40080008 <_start>:
40080008:	fffe21        	l32r	a2, 40080000 <scratch+0xbee5c> (4000f <corpus-0x3ff6fff1>)
4008000b:	13e620        	wsr.ps	a2
4008000e:	002010        	rsync
40080011:	fffc11        	l32r	a1, 40080004 <scratch+0xbee60> (3ffef000 <scratch+0x2de5c>)
40080014:	0002a5        	call8	40080040 <run>
40080017:	007000        	waiti	0
4008001a:	ffff06        	j	4008001a <_start+0x12>
4008001d:	00          	.byte	00
4008001e:	00          	.byte	00
4008001f:	00          	.byte	00
40080020:	3ffb0000 	
40080024:	3ffb5184 	
40080028:	3ffc11a4 	
4008002c:	00001000 	
40080030:	00002008 	
40080034:	00003008 	
40080038:	3ffb5180 	
4008003c:	00001234 	

40080040 <run>:
40080040:	004136        	entry	a1, 32
40080043:	fff761        	l32r	a6, 40080020 <_start+0x18> (3ffb0000 <corpus>)
40080046:	fff771        	l32r	a7, 40080024 <_start+0x1c> (3ffb5184 <output>)
40080049:	fff721        	l32r	a2, 40080028 <_start+0x20> (3ffc11a4 <scratch>)
4008004c:	fff931        	l32r	a3, 40080030 <_start+0x28> (2008 <corpus-0x3ffadff8>)
4008004f:	fff941        	l32r	a4, 40080034 <_start+0x2c> (3008 <corpus-0x3ffacff8>)
40080052:	578b      	addi.n	a5, a7, 8
40080054:	fff5d1        	l32r	a13, 40080028 <_start+0x20> (3ffc11a4 <scratch>)
40080057:	fff5b1        	l32r	a11, 4008002c <_start+0x24> (1000 <corpus-0x3ffaf000>)
4008005a:	05cd      	mov.n	a12, a5
4008005c:	06ad      	mov.n	a10, a6
4008005e:	016925        	call8	400816f0 <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc11a4 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	019ae5        	call8	40081a1c <gz_decode>
40080070:	17a9      	s32i.n	a10, a7, 4
40080072:	774a      	add.n	a7, a7, a4
40080074:	10d662        	addmi	a6, a6, 0x1000
40080077:	d79727        	bne	a7, a2, 40080052 <run+0x12>
4008007a:	ffef81        	l32r	a8, 40080038 <_start+0x30> (3ffb5180 <finished>)
4008007d:	ffef91        	l32r	a9, 4008003c <_start+0x34> (1234 <corpus-0x3ffaedcc>)
40080080:	0020c0        	memw
40080083:	0899      	s32i.n	a9, a8, 0
40080085:	f01d      	retw.n
	...

Disassembly of section .codec:

40081000 <gz_crc-0x40>:
40081000:	fb4100        	f64addc	a0, a1, 2, 0
40081003:	3f          	.byte	0x3f
40081004:	fb4980        	f64addc	a8, a9, 2, 0
40081007:	3f          	.byte	0x3f
40081008:	fb4580        	f64addc	a8, a5, 2, 0
4008100b:	3f          	.byte	0x3f
4008100c:	fb4180        	f64addc	a8, a1, 2, 0
4008100f:	3f          	.byte	0x3f
40081010:	fb4000        	f64addc	a0, a0, 2, 0
40081013:	3f          	.byte	0x3f
40081014:	0811a0        	lsx	f1, a1, a10
40081017:	000040        	lsi	f4, a0, 0
4008101a:	000003        	lsi	f0, a0, 0
4008101d:	000010        	lsi	f1, a0, 0
40081020:	1f          	.byte	0x1f
40081021:	088b      	addi.n	a0, a8, 8
40081023:	ff0000        	f64cmph	a0, a0, a0, 15
40081026:	480000        	ssx	f0, a0, a0
40081029:	400814        	lsi	f1, a8, 0x100
4008102c:	081040        	lsx	f1, a0, a4
4008102f:	4d8040        	lsi	f4, a0, 0x134
40081032:	3ffb      	addi.n	a3, a15, 15
40081034:	ff          	.byte	0xff
40081035:	ff          	.byte	0xff
40081036:	ff          	.byte	0xff
40081037:	1f          	.byte	0x1f
40081038:	1fec      	bnez.n	a15, 4008105d <gz_crc+0x1d>
4008103a:	e80000        	lsi	f0, a0, 0x3a0
4008103d:	400817        	bnone	a8, a1, 40081081 <gz_crc+0x41>

40081040 <gz_crc>:
40081040:	004136        	entry	a1, 32
40081043:	080c      	movi.n	a8, 0
40081045:	ffee91        	l32r	a9, 40081000 <run+0xfc0> (3ffb4100 <corpus+0x4100>)
40081048:	08ad      	mov.n	a10, a8
4008104a:	34b4a0        	extui	a11, a10, 4, 4
4008104d:	a0bb90        	addx4	a11, a11, a9
40081050:	102bb2        	l32i	a11, a11, 64
40081053:	34c0a0        	extui	a12, a10, 0, 4
40081056:	a0cc90        	addx4	a12, a12, a9
40081059:	3cd8      	l32i.n	a13, a12, 12
4008105b:	30ddb0        	xor	a13, a13, a11
4008105e:	e48a      	add.n	a14, a4, a8
40081060:	3ed9      	s32i.n	a13, a14, 12
40081062:	2cd8      	l32i.n	a13, a12, 8
40081064:	30ddb0        	xor	a13, a13, a11
40081067:	2ed9      	s32i.n	a13, a14, 8
40081069:	1cd8      	l32i.n	a13, a12, 4
4008106b:	30ddb0        	xor	a13, a13, a11
4008106e:	1ed9      	s32i.n	a13, a14, 4
40081070:	0cc8      	l32i.n	a12, a12, 0
40081072:	30bcb0        	xor	a11, a12, a11
40081075:	0eb9      	s32i.n	a11, a14, 0
40081077:	10c882        	addi	a8, a8, 16
4008107a:	aa4b      	addi.n	a10, a10, 4
4008107c:	cafab6        	bltui	a10, 0x100, 4008104a <gz_crc+0xa>
4008107f:	f87c      	movi.n	a8, -1
40081081:	08ad      	mov.n	a10, a8
40081083:	0db316        	beqz	a3, 40081162 <gz_crc+0x122>
40081086:	0223f6        	bgeui	a3, 2, 4008108c <gz_crc+0x4c>
40081089:	001ec6        	j	40081108 <gz_crc+0xc8>
4008108c:	0293f6        	bgeui	a3, 10, 40081092 <gz_crc+0x52>
4008108f:	001f06        	j	4008110f <gz_crc+0xcf>
40081092:	f7c3b2        	addi	a11, a3, -9
40081095:	090c      	movi.n	a9, 0
40081097:	fa7c      	movi.n	a10, -1
40081099:	ffdac1        	l32r	a12, 40081004 <run+0xfc4> (3ffb4980 <corpus+0x4980>)
4008109c:	ffdbd1        	l32r	a13, 40081008 <run+0xfc8> (3ffb4580 <corpus+0x4580>)
4008109f:	ffdbe1        	l32r	a14, 4008100c <run+0xfcc> (3ffb4180 <corpus+0x4180>)
400810a2:	f29a      	add.n	a15, a2, a9
400810a4:	1f78      	l32i.n	a7, a15, 4
400810a6:	0ff8      	l32i.n	a15, a15, 0
400810a8:	30aaf0        	xor	a10, a10, a15
400810ab:	74f0a0        	extui	a15, a10, 0, 8
400810ae:	a0ffc0        	addx4	a15, a15, a12
400810b1:	0ff8      	l32i.n	a15, a15, 0
400810b3:	7468a0        	extui	a6, a10, 8, 8
400810b6:	a066d0        	addx4	a6, a6, a13
400810b9:	0668      	l32i.n	a6, a6, 0
400810bb:	7550a0        	extui	a5, a10, 16, 8
400810be:	a055e0        	addx4	a5, a5, a14
400810c1:	0558      	l32i.n	a5, a5, 0
400810c3:	30ff60        	xor	a15, a15, a6
400810c6:	7568a0        	extui	a6, a10, 24, 8
400810c9:	a06640        	addx4	a6, a6, a4
400810cc:	0668      	l32i.n	a6, a6, 0
400810ce:	30ff50        	xor	a15, a15, a5
400810d1:	30ff60        	xor	a15, a15, a6
400810d4:	30ff70        	xor	a15, a15, a7
400810d7:	74a0f0        	extui	a10, a15, 0, 8
400810da:	a0aac0        	addx4	a10, a10, a12
400810dd:	0aa8      	l32i.n	a10, a10, 0
400810df:	7478f0        	extui	a7, a15, 8, 8
400810e2:	a077d0        	addx4	a7, a7, a13
400810e5:	0778      	l32i.n	a7, a7, 0
400810e7:	7560f0        	extui	a6, a15, 16, 8
400810ea:	a066e0        	addx4	a6, a6, a14
400810ed:	0668      	l32i.n	a6, a6, 0
400810ef:	30aa70        	xor	a10, a10, a7
400810f2:	7578f0        	extui	a7, a15, 24, 8
400810f5:	a07740        	addx4	a7, a7, a4
400810f8:	0778      	l32i.n	a7, a7, 0
400810fa:	30aa60        	xor	a10, a10, a6
400810fd:	30aa70        	xor	a10, a10, a7
40081100:	998b      	addi.n	a9, a9, 8
40081102:	0db9b7        	bgeu	a9, a11, 40081113 <gz_crc+0xd3>
40081105:	ffe646        	j	400810a2 <gz_crc+0x62>
40081108:	090c      	movi.n	a9, 0
4008110a:	fa7c      	movi.n	a10, -1
4008110c:	000dc6        	j	40081147 <gz_crc+0x107>
4008110f:	090c      	movi.n	a9, 0
40081111:	fa7c      	movi.n	a10, -1
40081113:	b30b      	addi.n	a11, a3, -1
40081115:	c29a      	add.n	a12, a2, a9
40081117:	000cd2        	l8ui	a13, a12, 0
4008111a:	30dad0        	xor	a13, a10, a13
4008111d:	74d0d0        	extui	a13, a13, 0, 8
40081120:	a0dd40        	addx4	a13, a13, a4
40081123:	0dd8      	l32i.n	a13, a13, 0
40081125:	41a8a0        	srli	a10, a10, 8
40081128:	30aad0        	xor	a10, a10, a13
4008112b:	010cc2        	l8ui	a12, a12, 1
4008112e:	30cac0        	xor	a12, a10, a12
40081131:	74c0c0        	extui	a12, a12, 0, 8
40081134:	a0cc40        	addx4	a12, a12, a4
40081137:	0cc8      	l32i.n	a12, a12, 0
40081139:	41a8a0        	srli	a10, a10, 8
4008113c:	30aac0        	xor	a10, a10, a12
4008113f:	992b      	addi.n	a9, a9, 2
40081141:	d039b7        	bltu	a9, a11, 40081115 <gz_crc+0xd5>
40081144:	1ab937        	bgeu	a9, a3, 40081162 <gz_crc+0x122>
40081147:	b29a      	add.n	a11, a2, a9
40081149:	000bb2        	l8ui	a11, a11, 0
4008114c:	30bab0        	xor	a11, a10, a11
4008114f:	74b0b0        	extui	a11, a11, 0, 8
40081152:	a0bb40        	addx4	a11, a11, a4
40081155:	0bb8      	l32i.n	a11, a11, 0
40081157:	41a8a0        	srli	a10, a10, 8
4008115a:	30aba0        	xor	a10, a11, a10
4008115d:	991b      	addi.n	a9, a9, 1
4008115f:	e43937        	bltu	a9, a3, 40081147 <gz_crc+0x107>
40081162:	302a80        	xor	a2, a10, a8
40081165:	f01d      	retw.n
	...

40081168 <gz_rev>:
40081168:	004136        	entry	a1, 32
4008116b:	ffa082        	movi	a8, 255
4008116e:	109280        	and	a9, a2, a8
40081171:	ffa7a1        	l32r	a10, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081174:	9a9a      	add.n	a9, a10, a9
40081176:	000992        	l8ui	a9, a9, 0
40081179:	019980        	slli	a9, a9, 24
4008117c:	41b820        	srli	a11, a2, 8
4008117f:	108b80        	and	a8, a11, a8
40081182:	8a8a      	add.n	a8, a10, a8
40081184:	000882        	l8ui	a8, a8, 0
40081187:	118800        	slli	a8, a8, 16
4008118a:	208980        	or	a8, a9, a8
4008118d:	091c      	movi.n	a9, 16
4008118f:	400900        	ssr	a9
40081192:	918080        	srl	a8, a8
40081195:	c09930        	sub	a9, a9, a3
40081198:	400900        	ssr	a9
4008119b:	912080        	srl	a2, a8
4008119e:	f01d      	retw.n

400811a0 <gz_symbol>:
400811a0:	004136        	entry	a1, 32
400811a3:	90a082        	movi	a8, 144
400811a6:	3ab487        	bgeu	a4, a8, 400811e4 <gz_symbol+0x44>
400811a9:	ff9981        	l32r	a8, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400811ac:	848a      	add.n	a8, a4, a8
400811ae:	300882        	l8ui	a8, a8, 48
400811b1:	449030        	extui	a9, a3, 0, 5
400811b4:	41a530        	srli	a10, a3, 5
400811b7:	a0aa20        	addx4	a10, a10, a2
400811ba:	003956        	bnez	a9, 400811c1 <gz_symbol+0x21>
400811bd:	0b0c      	movi.n	a11, 0
400811bf:	0ab9      	s32i.n	a11, a10, 0
400811c1:	401900        	ssl	a9
400811c4:	a1b800        	sll	a11, a8
400811c7:	0ac8      	l32i.n	a12, a10, 0
400811c9:	20bcb0        	or	a11, a12, a11
400811cc:	0ab9      	s32i.n	a11, a10, 0
400811ce:	9b1c      	movi.n	a11, 25
400811d0:	0c39b7        	bltu	a9, a11, 400811e0 <gz_symbol+0x40>
400811d3:	0b2c      	movi.n	a11, 32
400811d5:	c09b90        	sub	a9, a11, a9
400811d8:	400900        	ssr	a9
400811db:	918080        	srl	a8, a8
400811de:	1a89      	s32i.n	a8, a10, 4
400811e0:	238b      	addi.n	a2, a3, 8
400811e2:	f01d      	retw.n
400811e4:	42f4f6        	bgeui	a4, 0x100, 4008122a <gz_symbol+0x8a>
400811e7:	ff8a81        	l32r	a8, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400811ea:	848a      	add.n	a8, a4, a8
400811ec:	000882        	l8ui	a8, a8, 0
400811ef:	1188f0        	slli	a8, a8, 1
400811f2:	190c      	movi.n	a9, 1
400811f4:	208890        	or	a8, a8, a9
400811f7:	449030        	extui	a9, a3, 0, 5
400811fa:	41a530        	srli	a10, a3, 5
400811fd:	a0aa20        	addx4	a10, a10, a2
40081200:	003956        	bnez	a9, 40081207 <gz_symbol+0x67>
40081203:	0b0c      	movi.n	a11, 0
40081205:	0ab9      	s32i.n	a11, a10, 0
40081207:	401900        	ssl	a9
4008120a:	a1b800        	sll	a11, a8
4008120d:	0ac8      	l32i.n	a12, a10, 0
4008120f:	20bcb0        	or	a11, a12, a11
40081212:	0ab9      	s32i.n	a11, a10, 0
40081214:	8b1c      	movi.n	a11, 24
40081216:	0c39b7        	bltu	a9, a11, 40081226 <gz_symbol+0x86>
40081219:	0b2c      	movi.n	a11, 32
4008121b:	c09b90        	sub	a9, a11, a9
4008121e:	400900        	ssr	a9
40081221:	918080        	srl	a8, a8
40081224:	1a89      	s32i.n	a8, a10, 4
40081226:	239b      	addi.n	a2, a3, 9
40081228:	f01d      	retw.n
4008122a:	18a182        	movi	a8, 0x118
4008122d:	46b487        	bgeu	a4, a8, 40081277 <gz_symbol+0xd7>
40081230:	ffd482        	addmi	a8, a4, 0xffffff00
40081233:	ffa092        	movi	a9, 255
40081236:	108890        	and	a8, a8, a9
40081239:	ff7591        	l32r	a9, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
4008123c:	898a      	add.n	a8, a9, a8
4008123e:	000882        	l8ui	a8, a8, 0
40081241:	418180        	srli	a8, a8, 1
40081244:	449030        	extui	a9, a3, 0, 5
40081247:	41a530        	srli	a10, a3, 5
4008124a:	a0aa20        	addx4	a10, a10, a2
4008124d:	003956        	bnez	a9, 40081254 <gz_symbol+0xb4>
40081250:	0b0c      	movi.n	a11, 0
40081252:	0ab9      	s32i.n	a11, a10, 0
40081254:	401900        	ssl	a9
40081257:	a1b800        	sll	a11, a8
4008125a:	0ac8      	l32i.n	a12, a10, 0
4008125c:	20bcb0        	or	a11, a12, a11
4008125f:	0ab9      	s32i.n	a11, a10, 0
40081261:	ab1c      	movi.n	a11, 26
40081263:	0c39b7        	bltu	a9, a11, 40081273 <gz_symbol+0xd3>
40081266:	0b2c      	movi.n	a11, 32
40081268:	c09b90        	sub	a9, a11, a9
4008126b:	400900        	ssr	a9
4008126e:	918080        	srl	a8, a8
40081271:	1a89      	s32i.n	a8, a10, 4
40081273:	237b      	addi.n	a2, a3, 7
40081275:	f01d      	retw.n
40081277:	a8c482        	addi	a8, a4, -88
4008127a:	ffa092        	movi	a9, 255
4008127d:	108890        	and	a8, a8, a9
40081280:	ff6491        	l32r	a9, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081283:	898a      	add.n	a8, a9, a8
40081285:	000882        	l8ui	a8, a8, 0
40081288:	449030        	extui	a9, a3, 0, 5
4008128b:	41a530        	srli	a10, a3, 5
4008128e:	a0aa20        	addx4	a10, a10, a2
40081291:	003956        	bnez	a9, 40081298 <gz_symbol+0xf8>
40081294:	0b0c      	movi.n	a11, 0
40081296:	0ab9      	s32i.n	a11, a10, 0
40081298:	401900        	ssl	a9
4008129b:	a1b800        	sll	a11, a8
4008129e:	0ac8      	l32i.n	a12, a10, 0
400812a0:	20bcb0        	or	a11, a12, a11
400812a3:	0ab9      	s32i.n	a11, a10, 0
400812a5:	9b1c      	movi.n	a11, 25
400812a7:	0c39b7        	bltu	a9, a11, 400812b7 <gz_symbol+0x117>
400812aa:	0b2c      	movi.n	a11, 32
400812ac:	c09b90        	sub	a9, a11, a9
400812af:	400900        	ssr	a9
400812b2:	918080        	srl	a8, a8
400812b5:	1a89      	s32i.n	a8, a10, 4
400812b7:	238b      	addi.n	a2, a3, 8
400812b9:	f01d      	retw.n
	...

400812bc <gz_length>:
400812bc:	004136        	entry	a1, 32
400812bf:	02a182        	movi	a8, 0x102
400812c2:	059487        	bne	a4, a8, 400812cb <gz_length+0xf>
400812c5:	1da1c2        	movi	a12, 0x11d
400812c8:	000286        	j	400812d6 <gz_length+0x1a>
400812cb:	fdc462        	addi	a6, a4, -3
400812ce:	1286f6        	bgeui	a6, 8, 400812e4 <gz_length+0x28>
400812d1:	fea082        	movi	a8, 254
400812d4:	c48a      	add.n	a12, a4, a8
400812d6:	ff4f81        	l32r	a8, 40081014 <run+0xfd4> (400811a0 <gz_symbol>)
400812d9:	02ad      	mov.n	a10, a2
400812db:	03bd      	mov.n	a11, a3
400812dd:	0008e0        	callx8	a8
400812e0:	0a2d      	mov.n	a2, a10
400812e2:	f01d      	retw.n
400812e4:	418160        	srli	a8, a6, 1
400812e7:	150c      	movi.n	a5, 1
400812e9:	057d      	mov.n	a7, a5
400812eb:	0e88b6        	bltui	a8, 8, 400812fd <gz_length+0x41>
400812ee:	170c      	movi.n	a7, 1
400812f0:	780c      	movi.n	a8, 7
400812f2:	771b      	addi.n	a7, a7, 1
400812f4:	400700        	ssr	a7
400812f7:	919060        	srl	a9, a6
400812fa:	f43897        	bltu	a8, a9, 400812f2 <gz_length+0x36>
400812fd:	400700        	ssr	a7
40081300:	918060        	srl	a8, a6
40081303:	a08780        	addx4	a8, a7, a8
40081306:	01a192        	movi	a9, 0x101
40081309:	c89a      	add.n	a12, a8, a9
4008130b:	ff4281        	l32r	a8, 40081014 <run+0xfd4> (400811a0 <gz_symbol>)
4008130e:	02ad      	mov.n	a10, a2
40081310:	03bd      	mov.n	a11, a3
40081312:	0008e0        	callx8	a8
40081315:	401700        	ssl	a7
40081318:	a18500        	sll	a8, a5
4008131b:	880b      	addi.n	a8, a8, -1
4008131d:	108680        	and	a8, a6, a8
40081320:	44b0a0        	extui	a11, a10, 0, 5
40081323:	4195a0        	srli	a9, a10, 5
40081326:	a09920        	addx4	a9, a9, a2
40081329:	003b56        	bnez	a11, 40081330 <gz_length+0x74>
4008132c:	0c0c      	movi.n	a12, 0
4008132e:	09c9      	s32i.n	a12, a9, 0
40081330:	401b00        	ssl	a11
40081333:	a1c800        	sll	a12, a8
40081336:	09d8      	l32i.n	a13, a9, 0
40081338:	20cdc0        	or	a12, a13, a12
4008133b:	09c9      	s32i.n	a12, a9, 0
4008133d:	cb7a      	add.n	a12, a11, a7
4008133f:	1d2c      	movi.n	a13, 33
40081341:	0c3cd7        	bltu	a12, a13, 40081351 <gz_length+0x95>
40081344:	0c2c      	movi.n	a12, 32
40081346:	c0bcb0        	sub	a11, a12, a11
40081349:	400b00        	ssr	a11
4008134c:	918080        	srl	a8, a8
4008134f:	1989      	s32i.n	a8, a9, 4
40081351:	2a7a      	add.n	a2, a10, a7
40081353:	f01d      	retw.n
40081355:	000000        	ill

40081358 <gz_distance>:
40081358:	004136        	entry	a1, 32
4008135b:	940b      	addi.n	a9, a4, -1
4008135d:	4349f6        	bgeui	a9, 4, 400813a4 <gz_distance+0x4c>
40081360:	ffa082        	movi	a8, 255
40081363:	108980        	and	a8, a9, a8
40081366:	ff2a91        	l32r	a9, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081369:	898a      	add.n	a8, a9, a8
4008136b:	000882        	l8ui	a8, a8, 0
4008136e:	418380        	srli	a8, a8, 3
40081371:	449030        	extui	a9, a3, 0, 5
40081374:	41a530        	srli	a10, a3, 5
40081377:	a0aa20        	addx4	a10, a10, a2
4008137a:	003956        	bnez	a9, 40081381 <gz_distance+0x29>
4008137d:	0b0c      	movi.n	a11, 0
4008137f:	0ab9      	s32i.n	a11, a10, 0
40081381:	401900        	ssl	a9
40081384:	a1b800        	sll	a11, a8
40081387:	0ac8      	l32i.n	a12, a10, 0
40081389:	20bcb0        	or	a11, a12, a11
4008138c:	0ab9      	s32i.n	a11, a10, 0
4008138e:	cb1c      	movi.n	a11, 28
40081390:	0c39b7        	bltu	a9, a11, 400813a0 <gz_distance+0x48>
40081393:	0b2c      	movi.n	a11, 32
40081395:	c09b90        	sub	a9, a11, a9
40081398:	400900        	ssr	a9
4008139b:	918080        	srl	a8, a8
4008139e:	1a89      	s32i.n	a8, a10, 4
400813a0:	235b      	addi.n	a2, a3, 5
400813a2:	f01d      	retw.n
400813a4:	418190        	srli	a8, a9, 1
400813a7:	1148b6        	bltui	a8, 4, 400813bc <gz_distance+0x64>
400813aa:	180c      	movi.n	a8, 1
400813ac:	3a0c      	movi.n	a10, 3
400813ae:	881b      	addi.n	a8, a8, 1
400813b0:	400800        	ssr	a8
400813b3:	91b090        	srl	a11, a9
400813b6:	f43ab7        	bltu	a10, a11, 400813ae <gz_distance+0x56>
400813b9:	000046        	j	400813be <gz_distance+0x66>
400813bc:	180c      	movi.n	a8, 1
400813be:	400800        	ssr	a8
400813c1:	91a090        	srl	a10, a9
400813c4:	90a8a0        	addx2	a10, a8, a10
400813c7:	ffa0b2        	movi	a11, 255
400813ca:	10aab0        	and	a10, a10, a11
400813cd:	ff10b1        	l32r	a11, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400813d0:	abaa      	add.n	a10, a11, a10
400813d2:	000aa2        	l8ui	a10, a10, 0
400813d5:	41c3a0        	srli	a12, a10, 3
400813d8:	44d030        	extui	a13, a3, 0, 5
400813db:	41a530        	srli	a10, a3, 5
400813de:	a0ea20        	addx4	a14, a10, a2
400813e1:	0b0c      	movi.n	a11, 0
400813e3:	001d56        	bnez	a13, 400813e8 <gz_distance+0x90>
400813e6:	0eb9      	s32i.n	a11, a14, 0
400813e8:	401d00        	ssl	a13
400813eb:	a1ac00        	sll	a10, a12
400813ee:	0ef8      	l32i.n	a15, a14, 0
400813f0:	20afa0        	or	a10, a15, a10
400813f3:	0ea9      	s32i.n	a10, a14, 0
400813f5:	cf1c      	movi.n	a15, 28
400813f7:	0a2c      	movi.n	a10, 32
400813f9:	0a3df7        	bltu	a13, a15, 40081407 <gz_distance+0xaf>
400813fc:	c0dad0        	sub	a13, a10, a13
400813ff:	400d00        	ssr	a13
40081402:	91c0c0        	srl	a12, a12
40081405:	1ec9      	s32i.n	a12, a14, 4
40081407:	1c0c      	movi.n	a12, 1
40081409:	401800        	ssl	a8
4008140c:	a1cc00        	sll	a12, a12
4008140f:	cc0b      	addi.n	a12, a12, -1
40081411:	10c9c0        	and	a12, a9, a12
40081414:	935b      	addi.n	a9, a3, 5
40081416:	44e090        	extui	a14, a9, 0, 5
40081419:	41d590        	srli	a13, a9, 5
4008141c:	a0dd20        	addx4	a13, a13, a2
4008141f:	001e56        	bnez	a14, 40081424 <gz_distance+0xcc>
40081422:	0db9      	s32i.n	a11, a13, 0
40081424:	401e00        	ssl	a14
40081427:	a1bc00        	sll	a11, a12
4008142a:	0df8      	l32i.n	a15, a13, 0
4008142c:	20bfb0        	or	a11, a15, a11
4008142f:	0db9      	s32i.n	a11, a13, 0
40081431:	be8a      	add.n	a11, a14, a8
40081433:	1f2c      	movi.n	a15, 33
40081435:	0a3bf7        	bltu	a11, a15, 40081443 <gz_distance+0xeb>
40081438:	c0aae0        	sub	a10, a10, a14
4008143b:	400a00        	ssr	a10
4008143e:	91a0c0        	srl	a10, a12
40081441:	1da9      	s32i.n	a10, a13, 4
40081443:	298a      	add.n	a2, a9, a8
40081445:	f01d      	retw.n
	...

40081448 <gz_block>:
40081448:	00a136        	entry	a1, 80
4008144b:	9149      	s32i.n	a4, a1, 36
4008144d:	026d      	mov.n	a6, a2
4008144f:	490c      	movi.n	a9, 4
40081451:	070c      	movi.n	a7, 0
40081453:	fda382        	movi	a8, 0x3fd
40081456:	09ad      	mov.n	a10, a9
40081458:	a09a50        	addx4	a9, a10, a5
4008145b:	fcc9b2        	addi	a11, a9, -4
4008145e:	0b79      	s32i.n	a7, a11, 0
40081460:	f8c9b2        	addi	a11, a9, -8
40081463:	0b79      	s32i.n	a7, a11, 0
40081465:	f4c9b2        	addi	a11, a9, -12
40081468:	0b79      	s32i.n	a7, a11, 0
4008146a:	f0c992        	addi	a9, a9, -16
4008146d:	0979      	s32i.n	a7, a9, 0
4008146f:	9a4b      	addi.n	a9, a10, 4
40081471:	e12a87        	blt	a10, a8, 40081456 <gz_block+0xe>
40081474:	91a8      	l32i.n	a10, a1, 36
40081476:	2a88      	l32i.n	a8, a10, 8
40081478:	fee891        	l32r	a9, 40081018 <run+0xfd8> (30000 <corpus-0x3ff80000>)
4008147b:	208890        	or	a8, a8, a9
4008147e:	2a89      	s32i.n	a8, a10, 8
40081480:	fee541        	l32r	a4, 40081014 <run+0xfd4> (400811a0 <gz_symbol>)
40081483:	3b5c      	movi.n	a11, 83
40081485:	258316        	beqz	a3, 400816e1 <gz_block+0x299>
40081488:	fba082        	movi	a8, 251
4008148b:	8189      	s32i.n	a8, a1, 32
4008148d:	f81c      	movi.n	a8, 31
4008148f:	7189      	s32i.n	a8, a1, 28
40081491:	01a182        	movi	a8, 0x101
40081494:	5189      	s32i.n	a8, a1, 20
40081496:	280c      	movi.n	a8, 2
40081498:	4189      	s32i.n	a8, a1, 16
4008149a:	2169      	s32i.n	a6, a1, 8
4008149c:	1159      	s32i.n	a5, a1, 4
4008149e:	3149      	s32i.n	a4, a1, 12
400814a0:	000446        	j	400814b5 <gz_block+0x6d>
400814a3:	771b      	addi.n	a7, a7, 1
400814a5:	0008c2        	l8ui	a12, a8, 0
400814a8:	91a8      	l32i.n	a10, a1, 36
400814aa:	0004e0        	callx8	a4
400814ad:	0abd      	mov.n	a11, a10
400814af:	023737        	bltu	a7, a3, 400814b5 <gz_block+0x6d>
400814b2:	008ac6        	j	400816e1 <gz_block+0x299>
400814b5:	972b      	addi.n	a9, a7, 2
400814b7:	867a      	add.n	a8, a6, a7
400814b9:	e6b937        	bgeu	a9, a3, 400814a3 <gz_block+0x5b>
400814bc:	000892        	l8ui	a9, a8, 0
400814bf:	81a8      	l32i.n	a10, a1, 32
400814c1:	8299a0        	mull	a9, a9, a10
400814c4:	0208a2        	l8ui	a10, a8, 2
400814c7:	99aa      	add.n	a9, a9, a10
400814c9:	0108a2        	l8ui	a10, a8, 1
400814cc:	71c8      	l32i.n	a12, a1, 28
400814ce:	82aac0        	mull	a10, a10, a12
400814d1:	99aa      	add.n	a9, a9, a10
400814d3:	949090        	extui	a9, a9, 0, 10
400814d6:	a0a950        	addx4	a10, a9, a5
400814d9:	0a28      	l32i.n	a2, a10, 0
400814db:	971b      	addi.n	a9, a7, 1
400814dd:	0a99      	s32i.n	a9, a10, 0
400814df:	fc0216        	beqz	a2, 400814a3 <gz_block+0x5b>
400814e2:	a26a      	add.n	a10, a2, a6
400814e4:	aa0b      	addi.n	a10, a10, -1
400814e6:	639930        	minu	a9, a9, a3
400814e9:	c09390        	sub	a9, a3, a9
400814ec:	51c8      	l32i.n	a12, a1, 20
400814ee:	6399c0        	minu	a9, a9, a12
400814f1:	991b      	addi.n	a9, a9, 1
400814f3:	0acd      	mov.n	a12, a10
400814f5:	ffffc6        	j	400814f8 <gz_block+0xb0>
400814f8:	08dd      	mov.n	a13, a8
400814fa:	0c8976        	loop	a9, 4008150a <gz_block+0xc2>
400814fd:	000de2        	l8ui	a14, a13, 0
40081500:	000cf2        	l8ui	a15, a12, 0
40081503:	dd1b      	addi.n	a13, a13, 1
40081505:	019ef7        	bne	a14, a15, 4008150a <gz_block+0xc2>
40081508:	cc1b      	addi.n	a12, a12, 1
4008150a:	c0aca0        	sub	a10, a12, a10
4008150d:	4198      	l32i.n	a9, a1, 16
4008150f:	0239a7        	bltu	a9, a10, 40081515 <gz_block+0xcd>
40081512:	ffe346        	j	400814a3 <gz_block+0x5b>
40081515:	02a182        	movi	a8, 0x102
40081518:	61a9      	s32i.n	a10, a1, 24
4008151a:	389a87        	bne	a10, a8, 40081556 <gz_block+0x10e>
4008151d:	4490b0        	extui	a9, a11, 0, 5
40081520:	4185b0        	srli	a8, a11, 5
40081523:	91a8      	l32i.n	a10, a1, 36
40081525:	a088a0        	addx4	a8, a8, a10
40081528:	003956        	bnez	a9, 4008152f <gz_block+0xe7>
4008152b:	0a0c      	movi.n	a10, 0
4008152d:	08a9      	s32i.n	a10, a8, 0
4008152f:	a3a0a2        	movi	a10, 163
40081532:	401900        	ssl	a9
40081535:	a1ca00        	sll	a12, a10
40081538:	08d8      	l32i.n	a13, a8, 0
4008153a:	20cdc0        	or	a12, a13, a12
4008153d:	08c9      	s32i.n	a12, a8, 0
4008153f:	9c1c      	movi.n	a12, 25
40081541:	0c39c7        	bltu	a9, a12, 40081551 <gz_block+0x109>
40081544:	0c2c      	movi.n	a12, 32
40081546:	c09c90        	sub	a9, a12, a9
40081549:	400900        	ssr	a9
4008154c:	9190a0        	srl	a9, a10
4008154f:	1899      	s32i.n	a9, a8, 4
40081551:	ab8b      	addi.n	a10, a11, 8
40081553:	0021c6        	j	400815de <gz_block+0x196>
40081556:	fdca42        	addi	a4, a10, -3
40081559:	0e84f6        	bgeui	a4, 8, 4008156b <gz_block+0x123>
4008155c:	fea082        	movi	a8, 254
4008155f:	ca8a      	add.n	a12, a10, a8
40081561:	91a8      	l32i.n	a10, a1, 36
40081563:	3148      	l32i.n	a4, a1, 12
40081565:	0004e0        	callx8	a4
40081568:	001c86        	j	400815de <gz_block+0x196>
4008156b:	418140        	srli	a8, a4, 1
4008156e:	160c      	movi.n	a6, 1
40081570:	0169      	s32i.n	a6, a1, 0
40081572:	0c88b6        	bltui	a8, 8, 40081582 <gz_block+0x13a>
40081575:	661b      	addi.n	a6, a6, 1
40081577:	400600        	ssr	a6
4008157a:	918040        	srl	a8, a4
4008157d:	790c      	movi.n	a9, 7
4008157f:	f23987        	bltu	a9, a8, 40081575 <gz_block+0x12d>
40081582:	400600        	ssr	a6
40081585:	918040        	srl	a8, a4
40081588:	a08680        	addx4	a8, a6, a8
4008158b:	5198      	l32i.n	a9, a1, 20
4008158d:	c89a      	add.n	a12, a8, a9
4008158f:	9158      	l32i.n	a5, a1, 36
40081591:	05ad      	mov.n	a10, a5
40081593:	3188      	l32i.n	a8, a1, 12
40081595:	0008e0        	callx8	a8
40081598:	401600        	ssl	a6
4008159b:	0188      	l32i.n	a8, a1, 0
4008159d:	a1b800        	sll	a11, a8
400815a0:	4490a0        	extui	a9, a10, 0, 5
400815a3:	4185a0        	srli	a8, a10, 5
400815a6:	a08850        	addx4	a8, a8, a5
400815a9:	003956        	bnez	a9, 400815b0 <gz_block+0x168>
400815ac:	0c0c      	movi.n	a12, 0
400815ae:	08c9      	s32i.n	a12, a8, 0
400815b0:	bb0b      	addi.n	a11, a11, -1
400815b2:	10b4b0        	and	a11, a4, a11
400815b5:	401900        	ssl	a9
400815b8:	a1cb00        	sll	a12, a11
400815bb:	08d8      	l32i.n	a13, a8, 0
400815bd:	20cdc0        	or	a12, a13, a12
400815c0:	08c9      	s32i.n	a12, a8, 0
400815c2:	c96a      	add.n	a12, a9, a6
400815c4:	1d2c      	movi.n	a13, 33
400815c6:	0c3cd7        	bltu	a12, a13, 400815d6 <gz_block+0x18e>
400815c9:	0c2c      	movi.n	a12, 32
400815cb:	c09c90        	sub	a9, a12, a9
400815ce:	400900        	ssr	a9
400815d1:	9190b0        	srl	a9, a11
400815d4:	1899      	s32i.n	a9, a8, 4
400815d6:	aa6a      	add.n	a10, a10, a6
400815d8:	2168      	l32i.n	a6, a1, 8
400815da:	1158      	l32i.n	a5, a1, 4
400815dc:	3148      	l32i.n	a4, a1, 12
400815de:	c09720        	sub	a9, a7, a2
400815e1:	ffa0f2        	movi	a15, 255
400815e4:	fe8be1        	l32r	a14, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400815e7:	41d5a0        	srli	a13, a10, 5
400815ea:	cc1c      	movi.n	a12, 28
400815ec:	ba5b      	addi.n	a11, a10, 5
400815ee:	4349f6        	bgeui	a9, 4, 40081635 <gz_block+0x1ed>
400815f1:	1089f0        	and	a8, a9, a15
400815f4:	8e8a      	add.n	a8, a14, a8
400815f6:	0008e2        	l8ui	a14, a8, 0
400815f9:	4490a0        	extui	a9, a10, 0, 5
400815fc:	9188      	l32i.n	a8, a1, 36
400815fe:	a08d80        	addx4	a8, a13, a8
40081601:	003956        	bnez	a9, 40081608 <gz_block+0x1c0>
40081604:	0a0c      	movi.n	a10, 0
40081606:	08a9      	s32i.n	a10, a8, 0
40081608:	41a3e0        	srli	a10, a14, 3
4008160b:	401900        	ssl	a9
4008160e:	a1da00        	sll	a13, a10
40081611:	08e8      	l32i.n	a14, a8, 0
40081613:	20ded0        	or	a13, a14, a13
40081616:	08d9      	s32i.n	a13, a8, 0
40081618:	0c39c7        	bltu	a9, a12, 40081628 <gz_block+0x1e0>
4008161b:	0c2c      	movi.n	a12, 32
4008161d:	c09c90        	sub	a9, a12, a9
40081620:	400900        	ssr	a9
40081623:	9190a0        	srl	a9, a10
40081626:	1899      	s32i.n	a9, a8, 4
40081628:	6188      	l32i.n	a8, a1, 24
4008162a:	778a      	add.n	a7, a7, a8
4008162c:	02b737        	bgeu	a7, a3, 40081632 <gz_block+0x1ea>
4008162f:	ffa086        	j	400814b5 <gz_block+0x6d>
40081632:	002ac6        	j	400816e1 <gz_block+0x299>
40081635:	418190        	srli	a8, a9, 1
40081638:	1148b6        	bltui	a8, 4, 4008164d <gz_block+0x205>
4008163b:	180c      	movi.n	a8, 1
4008163d:	881b      	addi.n	a8, a8, 1
4008163f:	400800        	ssr	a8
40081642:	916090        	srl	a6, a9
40081645:	340c      	movi.n	a4, 3
40081647:	f23467        	bltu	a4, a6, 4008163d <gz_block+0x1f5>
4008164a:	000046        	j	4008164f <gz_block+0x207>
4008164d:	180c      	movi.n	a8, 1
4008164f:	400800        	ssr	a8
40081652:	916090        	srl	a6, a9
40081655:	906860        	addx2	a6, a8, a6
40081658:	10f6f0        	and	a15, a6, a15
4008165b:	eefa      	add.n	a14, a14, a15
4008165d:	000ef2        	l8ui	a15, a14, 0
40081660:	44e0a0        	extui	a14, a10, 0, 5
40081663:	91a8      	l32i.n	a10, a1, 36
40081665:	a0ada0        	addx4	a10, a13, a10
40081668:	003e56        	bnez	a14, 4008166f <gz_block+0x227>
4008166b:	0d0c      	movi.n	a13, 0
4008166d:	0ad9      	s32i.n	a13, a10, 0
4008166f:	41d3f0        	srli	a13, a15, 3
40081672:	401e00        	ssl	a14
40081675:	a1fd00        	sll	a15, a13
40081678:	0a68      	l32i.n	a6, a10, 0
4008167a:	20f6f0        	or	a15, a6, a15
4008167d:	0af9      	s32i.n	a15, a10, 0
4008167f:	0c3ec7        	bltu	a14, a12, 4008168f <gz_block+0x247>
40081682:	0c2c      	movi.n	a12, 32
40081684:	c0cce0        	sub	a12, a12, a14
40081687:	400c00        	ssr	a12
4008168a:	91c0d0        	srl	a12, a13
4008168d:	1ac9      	s32i.n	a12, a10, 4
4008168f:	1a0c      	movi.n	a10, 1
40081691:	401800        	ssl	a8
40081694:	a1da00        	sll	a13, a10
40081697:	44c0b0        	extui	a12, a11, 0, 5
4008169a:	41a5b0        	srli	a10, a11, 5
4008169d:	91e8      	l32i.n	a14, a1, 36
4008169f:	a0aae0        	addx4	a10, a10, a14
400816a2:	2168      	l32i.n	a6, a1, 8
400816a4:	1158      	l32i.n	a5, a1, 4
400816a6:	3148      	l32i.n	a4, a1, 12
400816a8:	003c56        	bnez	a12, 400816af <gz_block+0x267>
400816ab:	0e0c      	movi.n	a14, 0
400816ad:	0ae9      	s32i.n	a14, a10, 0
400816af:	dd0b      	addi.n	a13, a13, -1
400816b1:	1099d0        	and	a9, a9, a13
400816b4:	401c00        	ssl	a12
400816b7:	a1d900        	sll	a13, a9
400816ba:	0ae8      	l32i.n	a14, a10, 0
400816bc:	20ded0        	or	a13, a14, a13
400816bf:	0ad9      	s32i.n	a13, a10, 0
400816c1:	dc8a      	add.n	a13, a12, a8
400816c3:	1e2c      	movi.n	a14, 33
400816c5:	0c3de7        	bltu	a13, a14, 400816d5 <gz_block+0x28d>
400816c8:	0d2c      	movi.n	a13, 32
400816ca:	c0cdc0        	sub	a12, a13, a12
400816cd:	400c00        	ssr	a12
400816d0:	919090        	srl	a9, a9
400816d3:	1a99      	s32i.n	a9, a10, 4
400816d5:	bb8a      	add.n	a11, a11, a8
400816d7:	6188      	l32i.n	a8, a1, 24
400816d9:	778a      	add.n	a7, a7, a8
400816db:	02b737        	bgeu	a7, a3, 400816e1 <gz_block+0x299>
400816de:	ff74c6        	j	400814b5 <gz_block+0x6d>
400816e1:	00a1c2        	movi	a12, 0x100
400816e4:	91a8      	l32i.n	a10, a1, 36
400816e6:	0004e0        	callx8	a4
400816e9:	0a2d      	mov.n	a2, a10
400816eb:	f01d      	retw.n
400816ed:	000000        	ill

400816f0 <gz_encode>:
400816f0:	006136        	entry	a1, 48
400816f3:	fe4a81        	l32r	a8, 4008101c <run+0xfdc> (1000 <corpus-0x3ffaf000>)
400816f6:	03b837        	bgeu	a8, a3, 400816fd <gz_encode+0xd>
400816f9:	020c      	movi.n	a2, 0
400816fb:	f01d      	retw.n
400816fd:	080c      	movi.n	a8, 0
400816ff:	2189      	s32i.n	a8, a1, 8
40081701:	1489      	s32i.n	a8, a4, 4
40081703:	fe4781        	l32r	a8, 40081020 <run+0xfe0> (88b1f <corpus-0x3ff274e1>)
40081706:	0489      	s32i.n	a8, a4, 0
40081708:	fe4781        	l32r	a8, 40081024 <run+0xfe4> (ff00 <corpus-0x3ffa0100>)
4008170b:	2489      	s32i.n	a8, a4, 8
4008170d:	fe4681        	l32r	a8, 40081028 <run+0xfe8> (40081448 <gz_block>)
40081710:	02ad      	mov.n	a10, a2
40081712:	03bd      	mov.n	a11, a3
40081714:	04cd      	mov.n	a12, a4
40081716:	05dd      	mov.n	a13, a5
40081718:	0008e0        	callx8	a8
4008171b:	7a7b      	addi.n	a7, a10, 7
4008171d:	881c      	movi.n	a8, 24
4008171f:	106780        	and	a6, a7, a8
40081722:	887c      	movi.n	a8, -8
40081724:	1189      	s32i.n	a8, a1, 4
40081726:	418570        	srli	a8, a7, 5
40081729:	0189      	s32i.n	a8, a1, 0
4008172b:	fe4081        	l32r	a8, 4008102c <run+0xfec> (40081040 <gz_crc>)
4008172e:	02ad      	mov.n	a10, a2
40081730:	03bd      	mov.n	a11, a3
40081732:	05cd      	mov.n	a12, a5
40081734:	2158      	l32i.n	a5, a1, 8
40081736:	0008e0        	callx8	a8
40081739:	f4c0a0        	extui	a12, a10, 0, 16
4008173c:	0188      	l32i.n	a8, a1, 0
4008173e:	a0d840        	addx4	a13, a8, a4
40081741:	001656        	bnez	a6, 40081746 <gz_encode+0x56>
40081744:	0d59      	s32i.n	a5, a13, 0
40081746:	1188      	l32i.n	a8, a1, 4
40081748:	108780        	and	a8, a7, a8
4008174b:	401600        	ssl	a6
4008174e:	a19c00        	sll	a9, a12
40081751:	0db8      	l32i.n	a11, a13, 0
40081753:	209b90        	or	a9, a11, a9
40081756:	0d99      	s32i.n	a9, a13, 0
40081758:	191c      	movi.n	a9, 17
4008175a:	0b2c      	movi.n	a11, 32
4008175c:	0a3697        	bltu	a6, a9, 4008176a <gz_encode+0x7a>
4008175f:	c0eb60        	sub	a14, a11, a6
40081762:	400e00        	ssr	a14
40081765:	91c0c0        	srl	a12, a12
40081768:	1dc9      	s32i.n	a12, a13, 4
4008176a:	0c1c      	movi.n	a12, 16
4008176c:	400c00        	ssr	a12
4008176f:	91a0a0        	srl	a10, a10
40081772:	10c8d2        	addi	a13, a8, 16
40081775:	44c0d0        	extui	a12, a13, 0, 5
40081778:	41d5d0        	srli	a13, a13, 5
4008177b:	a0dd40        	addx4	a13, a13, a4
4008177e:	001c56        	bnez	a12, 40081783 <gz_encode+0x93>
40081781:	0d59      	s32i.n	a5, a13, 0
40081783:	401c00        	ssl	a12
40081786:	a1ea00        	sll	a14, a10
40081789:	0df8      	l32i.n	a15, a13, 0
4008178b:	20efe0        	or	a14, a15, a14
4008178e:	0de9      	s32i.n	a14, a13, 0
40081790:	0a3c97        	bltu	a12, a9, 4008179e <gz_encode+0xae>
40081793:	c0cbc0        	sub	a12, a11, a12
40081796:	400c00        	ssr	a12
40081799:	91a0a0        	srl	a10, a10
4008179c:	1da9      	s32i.n	a10, a13, 4
4008179e:	20c8c2        	addi	a12, a8, 32
400817a1:	44a0c0        	extui	a10, a12, 0, 5
400817a4:	41c5c0        	srli	a12, a12, 5
400817a7:	a0cc40        	addx4	a12, a12, a4
400817aa:	001a56        	bnez	a10, 400817af <gz_encode+0xbf>
400817ad:	0c59      	s32i.n	a5, a12, 0
400817af:	401a00        	ssl	a10
400817b2:	a1d300        	sll	a13, a3
400817b5:	0ce8      	l32i.n	a14, a12, 0
400817b7:	20ded0        	or	a13, a14, a13
400817ba:	0cd9      	s32i.n	a13, a12, 0
400817bc:	0a3a97        	bltu	a10, a9, 400817ca <gz_encode+0xda>
400817bf:	c0aba0        	sub	a10, a11, a10
400817c2:	400a00        	ssr	a10
400817c5:	91a030        	srl	a10, a3
400817c8:	1ca9      	s32i.n	a10, a12, 4
400817ca:	30c8b2        	addi	a11, a8, 48
400817cd:	44a0b0        	extui	a10, a11, 0, 5
400817d0:	41b5b0        	srli	a11, a11, 5
400817d3:	a0bb40        	addx4	a11, a11, a4
400817d6:	001a56        	bnez	a10, 400817db <gz_encode+0xeb>
400817d9:	0b59      	s32i.n	a5, a11, 0
400817db:	013a97        	bltu	a10, a9, 400817e0 <gz_encode+0xf0>
400817de:	1b59      	s32i.n	a5, a11, 4
400817e0:	40c882        	addi	a8, a8, 64
400817e3:	412380        	srli	a2, a8, 3
400817e6:	f01d      	retw.n

400817e8 <gz_unpack>:
400817e8:	008136        	entry	a1, 64
400817eb:	485c      	movi.n	a8, 84
400817ed:	4139      	s32i.n	a3, a1, 16
400817ef:	02b387        	bgeu	a3, a8, 400817f5 <gz_unpack+0xd>
400817f2:	008086        	j	400819f8 <gz_unpack+0x210>
400817f5:	090c      	movi.n	a9, 0
400817f7:	385c      	movi.n	a8, 83
400817f9:	fe0d61        	l32r	a6, 40081030 <run+0xff0> (3ffb4d80 <corpus+0x4d80>)
400817fc:	1da132        	movi	a3, 0x11d
400817ff:	2169      	s32i.n	a6, a1, 8
40081801:	3139      	s32i.n	a3, a1, 12
40081803:	fe0cc1        	l32r	a12, 40081034 <run+0xff4> (1fffffff <corpus-0x1ffb0001>)
40081806:	0001c6        	j	40081811 <gz_unpack+0x29>
40081809:	41a8      	l32i.n	a10, a1, 16
4008180b:	0238a7        	bltu	a8, a10, 40081811 <gz_unpack+0x29>
4008180e:	007986        	j	400819f8 <gz_unpack+0x210>
40081811:	41a380        	srli	a10, a8, 3
40081814:	a2aa      	add.n	a10, a2, a10
40081816:	001aa2        	l16ui	a10, a10, 0
40081819:	24b080        	extui	a11, a8, 0, 3
4008181c:	400b00        	ssr	a11
4008181f:	91a0a0        	srl	a10, a10
40081822:	84a0a0        	extui	a10, a10, 0, 9
40081825:	90aa60        	addx2	a10, a10, a6
40081828:	001aa2        	l16ui	a10, a10, 0
4008182b:	41bca0        	srli	a11, a10, 12
4008182e:	88ba      	add.n	a8, a8, a11
40081830:	84f0a0        	extui	a15, a10, 0, 9
40081833:	02ff66        	bnei	a15, 0x100, 40081839 <gz_unpack+0x51>
40081836:	007086        	j	400819fc <gz_unpack+0x214>
40081839:	02b3f7        	bgeu	a3, a15, 4008183f <gz_unpack+0x57>
4008183c:	006e06        	j	400819f8 <gz_unpack+0x210>
4008183f:	ffa0e2        	movi	a14, 255
40081842:	193ef7        	bltu	a14, a15, 4008185f <gz_unpack+0x77>
40081845:	023957        	bltu	a9, a5, 4008184b <gz_unpack+0x63>
40081848:	006b06        	j	400819f8 <gz_unpack+0x210>
4008184b:	10a9c0        	and	a10, a9, a12
4008184e:	d4aa      	add.n	a13, a4, a10
40081850:	14a090        	extui	a10, a9, 0, 2
40081853:	003a56        	bnez	a10, 4008185a <gz_unpack+0x72>
40081856:	0a0c      	movi.n	a10, 0
40081858:	0da9      	s32i.n	a10, a13, 0
4008185a:	004df2        	s8i	a15, a13, 0
4008185d:	991b      	addi.n	a9, a9, 1
4008185f:	01a1a2        	movi	a10, 0x101
40081862:	a33fa7        	bltu	a15, a10, 40081809 <gz_unpack+0x21>
40081865:	ffae72        	movi	a7, 0xfffffeff
40081868:	021f37        	beq	a15, a3, 4008186e <gz_unpack+0x86>
4008186b:	002c86        	j	40081921 <gz_unpack+0x139>
4008186e:	02a1d2        	movi	a13, 0x102
40081871:	f7aea2        	movi	a10, 0xfffffef7
40081874:	afaa      	add.n	a10, a15, a10
40081876:	4b1c      	movi.n	a11, 20
40081878:	08bab7        	bgeu	a10, a11, 40081884 <gz_unpack+0x9c>
4008187b:	af7a      	add.n	a10, a15, a7
4008187d:	41a2a0        	srli	a10, a10, 2
40081880:	8a8a      	add.n	a8, a10, a8
40081882:	880b      	addi.n	a8, a8, -1
40081884:	44a080        	extui	a10, a8, 0, 5
40081887:	41b580        	srli	a11, a8, 5
4008188a:	a07b20        	addx4	a7, a11, a2
4008188d:	07b8      	l32i.n	a11, a7, 0
4008188f:	400a00        	ssr	a10
40081892:	91f0b0        	srl	a15, a11
40081895:	cb1c      	movi.n	a11, 28
40081897:	0f3ab7        	bltu	a10, a11, 400818aa <gz_unpack+0xc2>
4008189a:	0b2c      	movi.n	a11, 32
4008189c:	c0aba0        	sub	a10, a11, a10
4008189f:	17b8      	l32i.n	a11, a7, 4
400818a1:	401a00        	ssl	a10
400818a4:	a1ab00        	sll	a10, a11
400818a7:	20ffa0        	or	a15, a15, a10
400818aa:	44a0f0        	extui	a10, a15, 0, 5
400818ad:	10aae0        	and	a10, a10, a14
400818b0:	fdd8b1        	l32r	a11, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400818b3:	abaa      	add.n	a10, a11, a10
400818b5:	000aa2        	l8ui	a10, a10, 0
400818b8:	41f3a0        	srli	a15, a10, 3
400818bb:	da1c      	movi.n	a10, 29
400818bd:	02baf7        	bgeu	a10, a15, 400818c3 <gz_unpack+0xdb>
400818c0:	004d06        	j	400819f8 <gz_unpack+0x210>
400818c3:	885b      	addi.n	a8, a8, 5
400818c5:	734fb6        	bltui	a15, 4, 4008193c <gz_unpack+0x154>
400818c8:	053d      	mov.n	a3, a5
400818ca:	41a1f0        	srli	a10, a15, 1
400818cd:	ea0b      	addi.n	a14, a10, -1
400818cf:	04a0f0        	extui	a10, a15, 0, 1
400818d2:	aa2b      	addi.n	a10, a10, 2
400818d4:	401e00        	ssl	a14
400818d7:	a1fa00        	sll	a15, a10
400818da:	41a580        	srli	a10, a8, 5
400818dd:	a0aa20        	addx4	a10, a10, a2
400818e0:	0a78      	l32i.n	a7, a10, 0
400818e2:	44b080        	extui	a11, a8, 0, 5
400818e5:	400b00        	ssr	a11
400818e8:	917070        	srl	a7, a7
400818eb:	6bea      	add.n	a6, a11, a14
400818ed:	152c      	movi.n	a5, 33
400818ef:	0f3657        	bltu	a6, a5, 40081902 <gz_unpack+0x11a>
400818f2:	062c      	movi.n	a6, 32
400818f4:	c0b6b0        	sub	a11, a6, a11
400818f7:	1aa8      	l32i.n	a10, a10, 4
400818f9:	401b00        	ssl	a11
400818fc:	a1aa00        	sll	a10, a10
400818ff:	2077a0        	or	a7, a7, a10
40081902:	035d      	mov.n	a5, a3
40081904:	2168      	l32i.n	a6, a1, 8
40081906:	88ea      	add.n	a8, a8, a14
40081908:	1a0c      	movi.n	a10, 1
4008190a:	401e00        	ssl	a14
4008190d:	a1aa00        	sll	a10, a10
40081910:	aa0b      	addi.n	a10, a10, -1
40081912:	10a7a0        	and	a10, a7, a10
40081915:	afaa      	add.n	a10, a15, a10
40081917:	ea1b      	addi.n	a14, a10, 1
40081919:	3138      	l32i.n	a3, a1, 12
4008191b:	25b9e7        	bgeu	a9, a14, 40081944 <gz_unpack+0x15c>
4008191e:	003586        	j	400819f8 <gz_unpack+0x210>
40081921:	09a1a2        	movi	a10, 0x109
40081924:	69bfa7        	bgeu	a15, a10, 40081991 <gz_unpack+0x1a9>
40081927:	02afa2        	movi	a10, -254
4008192a:	dfaa      	add.n	a13, a15, a10
4008192c:	f7aea2        	movi	a10, 0xfffffef7
4008192f:	afaa      	add.n	a10, a15, a10
40081931:	4b1c      	movi.n	a11, 20
40081933:	023ab7        	bltu	a10, a11, 40081939 <gz_unpack+0x151>
40081936:	ffd286        	j	40081884 <gz_unpack+0x9c>
40081939:	ffcf86        	j	4008187b <gz_unpack+0x93>
4008193c:	ef1b      	addi.n	a14, a15, 1
4008193e:	02b9e7        	bgeu	a9, a14, 40081944 <gz_unpack+0x15c>
40081941:	002cc6        	j	400819f8 <gz_unpack+0x210>
40081944:	c0a590        	sub	a10, a5, a9
40081947:	02bad7        	bgeu	a10, a13, 4008194d <gz_unpack+0x165>
4008194a:	002a86        	j	400819f8 <gz_unpack+0x210>
4008194d:	00cd56        	bnez	a13, 4008195d <gz_unpack+0x175>
40081950:	ffad46        	j	40081809 <gz_unpack+0x21>
40081953:	004fa2        	s8i	a10, a15, 0
40081956:	dd0b      	addi.n	a13, a13, -1
40081958:	991b      	addi.n	a9, a9, 1
4008195a:	eabd16        	beqz	a13, 40081809 <gz_unpack+0x21>
4008195d:	10a9c0        	and	a10, a9, a12
40081960:	f4aa      	add.n	a15, a4, a10
40081962:	c0a9e0        	sub	a10, a9, a14
40081965:	74aa      	add.n	a7, a4, a10
40081967:	0007a2        	l8ui	a10, a7, 0
4008196a:	14b090        	extui	a11, a9, 0, 2
4008196d:	fe2b56        	bnez	a11, 40081953 <gz_unpack+0x16b>
40081970:	0fa9      	s32i.n	a10, a15, 0
40081972:	4b0c      	movi.n	a11, 4
40081974:	dbbbd7        	bgeu	a11, a13, 40081953 <gz_unpack+0x16b>
40081977:	0107a2        	l8ui	a10, a7, 1
4008197a:	014fa2        	s8i	a10, a15, 1
4008197d:	0207a2        	l8ui	a10, a7, 2
40081980:	024fa2        	s8i	a10, a15, 2
40081983:	0307a2        	l8ui	a10, a7, 3
40081986:	034fa2        	s8i	a10, a15, 3
40081989:	fccdd2        	addi	a13, a13, -4
4008198c:	994b      	addi.n	a9, a9, 4
4008198e:	fff2c6        	j	4008195d <gz_unpack+0x175>
40081991:	1159      	s32i.n	a5, a1, 4
40081993:	af7a      	add.n	a10, a15, a7
40081995:	41b2a0        	srli	a11, a10, 2
40081998:	db0b      	addi.n	a13, a11, -1
4008199a:	14a0a0        	extui	a10, a10, 0, 2
4008199d:	aa4b      	addi.n	a10, a10, 4
4008199f:	401d00        	ssl	a13
400819a2:	a1aa00        	sll	a10, a10
400819a5:	01a9      	s32i.n	a10, a1, 0
400819a7:	41a580        	srli	a10, a8, 5
400819aa:	a0aa20        	addx4	a10, a10, a2
400819ad:	0a68      	l32i.n	a6, a10, 0
400819af:	44b080        	extui	a11, a8, 0, 5
400819b2:	400b00        	ssr	a11
400819b5:	916060        	srl	a6, a6
400819b8:	3bda      	add.n	a3, a11, a13
400819ba:	152c      	movi.n	a5, 33
400819bc:	0f3357        	bltu	a3, a5, 400819cf <gz_unpack+0x1e7>
400819bf:	052c      	movi.n	a5, 32
400819c1:	c0b5b0        	sub	a11, a5, a11
400819c4:	1aa8      	l32i.n	a10, a10, 4
400819c6:	401b00        	ssl	a11
400819c9:	a1aa00        	sll	a10, a10
400819cc:	2066a0        	or	a6, a6, a10
400819cf:	1a0c      	movi.n	a10, 1
400819d1:	401d00        	ssl	a13
400819d4:	a1aa00        	sll	a10, a10
400819d7:	aa0b      	addi.n	a10, a10, -1
400819d9:	10a6a0        	and	a10, a6, a10
400819dc:	01b8      	l32i.n	a11, a1, 0
400819de:	abaa      	add.n	a10, a11, a10
400819e0:	da3b      	addi.n	a13, a10, 3
400819e2:	1158      	l32i.n	a5, a1, 4
400819e4:	2168      	l32i.n	a6, a1, 8
400819e6:	3138      	l32i.n	a3, a1, 12
400819e8:	f7aea2        	movi	a10, 0xfffffef7
400819eb:	afaa      	add.n	a10, a15, a10
400819ed:	4b1c      	movi.n	a11, 20
400819ef:	02bab7        	bgeu	a10, a11, 400819f5 <gz_unpack+0x20d>
400819f2:	ffa146        	j	4008187b <gz_unpack+0x93>
400819f5:	ffa2c6        	j	40081884 <gz_unpack+0x9c>
400819f8:	020c      	movi.n	a2, 0
400819fa:	f01d      	retw.n
400819fc:	0b0c      	movi.n	a11, 0
400819fe:	1a0c      	movi.n	a10, 1
40081a00:	0acd      	mov.n	a12, a10
40081a02:	011957        	beq	a9, a5, 40081a07 <gz_unpack+0x21f>
40081a05:	0bcd      	mov.n	a12, a11
40081a07:	4198      	l32i.n	a9, a1, 16
40081a09:	419390        	srli	a9, a9, 3
40081a0c:	887b      	addi.n	a8, a8, 7
40081a0e:	418380        	srli	a8, a8, 3
40081a11:	011897        	beq	a8, a9, 40081a16 <gz_unpack+0x22e>
40081a14:	0bad      	mov.n	a10, a11
40081a16:	102ca0        	and	a2, a12, a10
40081a19:	f01d      	retw.n
	...

40081a1c <gz_decode>:
40081a1c:	004136        	entry	a1, 32
40081a1f:	ecc382        	addi	a8, a3, -20
40081a22:	fd8591        	l32r	a9, 40081038 <run+0xff8> (1fec <corpus-0x3ffae014>)
40081a25:	02b987        	bgeu	a9, a8, 40081a2b <gz_decode+0xf>
40081a28:	002486        	j	40081abe <gz_decode+0xa2>
40081a2b:	2288      	l32i.n	a8, a2, 8
40081a2d:	091c      	movi.n	a9, 16
40081a2f:	400900        	ssr	a9
40081a32:	918080        	srl	a8, a8
40081a35:	0298      	l32i.n	a9, a2, 0
40081a37:	fd7aa1        	l32r	a10, 40081020 <run+0xfe0> (88b1f <corpus-0x3ff274e1>)
40081a3a:	0219a7        	beq	a9, a10, 40081a40 <gz_decode+0x24>
40081a3d:	001f46        	j	40081abe <gz_decode+0xa2>
40081a40:	248080        	extui	a8, a8, 0, 3
40081a43:	773866        	bnei	a8, 3, 40081abe <gz_decode+0xa2>
40081a46:	086c      	movi.n	a8, -32
40081a48:	b08380        	addx8	a8, a3, a8
40081a4b:	449080        	extui	a9, a8, 0, 5
40081a4e:	418580        	srli	a8, a8, 5
40081a51:	a0a820        	addx4	a10, a8, a2
40081a54:	0a88      	l32i.n	a8, a10, 0
40081a56:	400900        	ssr	a9
40081a59:	918080        	srl	a8, a8
40081a5c:	c0afb2        	movi	a11, -64
40081a5f:	b063b0        	addx8	a6, a3, a11
40081a62:	131c      	movi.n	a3, 17
40081a64:	0f3937        	bltu	a9, a3, 40081a77 <gz_decode+0x5b>
40081a67:	0b2c      	movi.n	a11, 32
40081a69:	c09b90        	sub	a9, a11, a9
40081a6c:	1aa8      	l32i.n	a10, a10, 4
40081a6e:	401900        	ssl	a9
40081a71:	a19a00        	sll	a9, a10
40081a74:	208890        	or	a8, a8, a9
40081a77:	30c692        	addi	a9, a6, 48
40081a7a:	41a590        	srli	a10, a9, 5
40081a7d:	a0aa20        	addx4	a10, a10, a2
40081a80:	0ac8      	l32i.n	a12, a10, 0
40081a82:	44b090        	extui	a11, a9, 0, 5
40081a85:	400b00        	ssr	a11
40081a88:	9190c0        	srl	a9, a12
40081a8b:	f47080        	extui	a7, a8, 0, 16
40081a8e:	0f3b37        	bltu	a11, a3, 40081aa1 <gz_decode+0x85>
40081a91:	082c      	movi.n	a8, 32
40081a93:	c088b0        	sub	a8, a8, a11
40081a96:	1aa8      	l32i.n	a10, a10, 4
40081a98:	401800        	ssl	a8
40081a9b:	a18a00        	sll	a8, a10
40081a9e:	209980        	or	a9, a9, a8
40081aa1:	fd5e81        	l32r	a8, 4008101c <run+0xfdc> (1000 <corpus-0x3ffaf000>)
40081aa4:	163877        	bltu	a8, a7, 40081abe <gz_decode+0xa2>
40081aa7:	f48090        	extui	a8, a9, 0, 16
40081aaa:	010856        	bnez	a8, 40081abe <gz_decode+0xa2>
40081aad:	fd6381        	l32r	a8, 4008103c <run+0xffc> (400817e8 <gz_unpack>)
40081ab0:	02ad      	mov.n	a10, a2
40081ab2:	06bd      	mov.n	a11, a6
40081ab4:	04cd      	mov.n	a12, a4
40081ab6:	07dd      	mov.n	a13, a7
40081ab8:	0008e0        	callx8	a8
40081abb:	003a56        	bnez	a10, 40081ac2 <gz_decode+0xa6>
40081abe:	020c      	movi.n	a2, 0
40081ac0:	f01d      	retw.n
40081ac2:	418560        	srli	a8, a6, 5
40081ac5:	a0a820        	addx4	a10, a8, a2
40081ac8:	0a88      	l32i.n	a8, a10, 0
40081aca:	44b060        	extui	a11, a6, 0, 5
40081acd:	400b00        	ssr	a11
40081ad0:	919080        	srl	a9, a8
40081ad3:	082c      	movi.n	a8, 32
40081ad5:	0d3b37        	bltu	a11, a3, 40081ae6 <gz_decode+0xca>
40081ad8:	c0b8b0        	sub	a11, a8, a11
40081adb:	1aa8      	l32i.n	a10, a10, 4
40081add:	401b00        	ssl	a11
40081ae0:	a1aa00        	sll	a10, a10
40081ae3:	2099a0        	or	a9, a9, a10
40081ae6:	10c6b2        	addi	a11, a6, 16
40081ae9:	41a5b0        	srli	a10, a11, 5
40081aec:	a0aa20        	addx4	a10, a10, a2
40081aef:	0ac8      	l32i.n	a12, a10, 0
40081af1:	44b0b0        	extui	a11, a11, 0, 5
40081af4:	400b00        	ssr	a11
40081af7:	9120c0        	srl	a2, a12
40081afa:	f46090        	extui	a6, a9, 0, 16
40081afd:	0d3b37        	bltu	a11, a3, 40081b0e <gz_decode+0xf2>
40081b00:	c088b0        	sub	a8, a8, a11
40081b03:	1a98      	l32i.n	a9, a10, 4
40081b05:	401800        	ssl	a8
40081b08:	a18900        	sll	a8, a9
40081b0b:	202280        	or	a2, a2, a8
40081b0e:	fd4781        	l32r	a8, 4008102c <run+0xfec> (40081040 <gz_crc>)
40081b11:	04ad      	mov.n	a10, a4
40081b13:	07bd      	mov.n	a11, a7
40081b15:	05cd      	mov.n	a12, a5
40081b17:	0008e0        	callx8	a8
40081b1a:	f48020        	extui	a8, a2, 0, 16
40081b1d:	118800        	slli	a8, a8, 16
40081b20:	208680        	or	a8, a6, a8
40081b23:	031a87        	beq	a10, a8, 40081b2a <gz_decode+0x10e>
40081b26:	020c      	movi.n	a2, 0
40081b28:	f01d      	retw.n
40081b2a:	120c      	movi.n	a2, 1
40081b2c:	f01d      	retw.n
	...

40081b30 <gz_byte>:
40081b30:	004136        	entry	a1, 32
40081b33:	823a      	add.n	a8, a2, a3
40081b35:	000822        	l8ui	a2, a8, 0
40081b38:	f01d      	retw.n
	...

40081b3c <gz_put>:
40081b3c:	004136        	entry	a1, 32
40081b3f:	449030        	extui	a9, a3, 0, 5
40081b42:	418530        	srli	a8, a3, 5
40081b45:	a08820        	addx4	a8, a8, a2
40081b48:	003956        	bnez	a9, 40081b4f <gz_put+0x13>
40081b4b:	0a0c      	movi.n	a10, 0
40081b4d:	08a9      	s32i.n	a10, a8, 0
40081b4f:	401900        	ssl	a9
40081b52:	a1a400        	sll	a10, a4
40081b55:	08b8      	l32i.n	a11, a8, 0
40081b57:	20aba0        	or	a10, a11, a10
40081b5a:	08a9      	s32i.n	a10, a8, 0
40081b5c:	a95a      	add.n	a10, a9, a5
40081b5e:	1b2c      	movi.n	a11, 33
40081b60:	0c3ab7        	bltu	a10, a11, 40081b70 <gz_put+0x34>
40081b63:	0a2c      	movi.n	a10, 32
40081b65:	c09a90        	sub	a9, a10, a9
40081b68:	400900        	ssr	a9
40081b6b:	919040        	srl	a9, a4
40081b6e:	1899      	s32i.n	a9, a8, 4
40081b70:	235a      	add.n	a2, a3, a5
40081b72:	f01d      	retw.n

40081b74 <gz_match>:
40081b74:	004136        	entry	a1, 32
40081b77:	25b357        	bgeu	a3, a5, 40081ba0 <gz_match+0x2c>
40081b7a:	924a      	add.n	a9, a2, a4
40081b7c:	a23a      	add.n	a10, a2, a3
40081b7e:	180c      	movi.n	a8, 1
40081b80:	01a1b2        	movi	a11, 0x101
40081b83:	082d      	mov.n	a2, a8
40081b85:	820b      	addi.n	a8, a2, -1
40081b87:	c98a      	add.n	a12, a9, a8
40081b89:	000cc2        	l8ui	a12, a12, 0
40081b8c:	da8a      	add.n	a13, a10, a8
40081b8e:	000dd2        	l8ui	a13, a13, 0
40081b91:	0f9dc7        	bne	a13, a12, 40081ba4 <gz_match+0x30>
40081b94:	063b27        	bltu	a11, a2, 40081b9e <gz_match+0x2a>
40081b97:	c32a      	add.n	a12, a3, a2
40081b99:	821b      	addi.n	a8, a2, 1
40081b9b:	e43c57        	bltu	a12, a5, 40081b83 <gz_match+0xf>
40081b9e:	f01d      	retw.n
40081ba0:	020c      	movi.n	a2, 0
40081ba2:	f01d      	retw.n
40081ba4:	082d      	mov.n	a2, a8
40081ba6:	f01d      	retw.n

40081ba8 <gz_get>:
40081ba8:	004136        	entry	a1, 32
40081bab:	418530        	srli	a8, a3, 5
40081bae:	a09820        	addx4	a9, a8, a2
40081bb1:	0988      	l32i.n	a8, a9, 0
40081bb3:	44a030        	extui	a10, a3, 0, 5
40081bb6:	400a00        	ssr	a10
40081bb9:	918080        	srl	a8, a8
40081bbc:	ba4a      	add.n	a11, a10, a4
40081bbe:	1c2c      	movi.n	a12, 33
40081bc0:	0f3bc7        	bltu	a11, a12, 40081bd3 <gz_get+0x2b>
40081bc3:	0b2c      	movi.n	a11, 32
40081bc5:	c0aba0        	sub	a10, a11, a10
40081bc8:	1998      	l32i.n	a9, a9, 4
40081bca:	401a00        	ssl	a10
40081bcd:	a19900        	sll	a9, a9
40081bd0:	208890        	or	a8, a8, a9
40081bd3:	190c      	movi.n	a9, 1
40081bd5:	401400        	ssl	a4
40081bd8:	a19900        	sll	a9, a9
40081bdb:	990b      	addi.n	a9, a9, -1
40081bdd:	102890        	and	a2, a8, a9
40081be0:	f01d      	retw.n
	...

40081be4 <gz_read_length>:
40081be4:	004136        	entry	a1, 32
40081be7:	1da182        	movi	a8, 0x11d
40081bea:	049487        	bne	a4, a8, 40081bf2 <gz_read_length+0xe>
40081bed:	02a122        	movi	a2, 0x102
40081bf0:	f01d      	retw.n
40081bf2:	09a182        	movi	a8, 0x109
40081bf5:	06b487        	bgeu	a4, a8, 40081bff <gz_read_length+0x1b>
40081bf8:	02af82        	movi	a8, -254
40081bfb:	248a      	add.n	a2, a4, a8
40081bfd:	f01d      	retw.n
40081bff:	ffae82        	movi	a8, 0xfffffeff
40081c02:	948a      	add.n	a9, a4, a8
40081c04:	418290        	srli	a8, a9, 2
40081c07:	880b      	addi.n	a8, a8, -1
40081c09:	149090        	extui	a9, a9, 0, 2
40081c0c:	994b      	addi.n	a9, a9, 4
40081c0e:	401800        	ssl	a8
40081c11:	a19900        	sll	a9, a9
40081c14:	41a530        	srli	a10, a3, 5
40081c17:	a0ba20        	addx4	a11, a10, a2
40081c1a:	0ba8      	l32i.n	a10, a11, 0
40081c1c:	44c030        	extui	a12, a3, 0, 5
40081c1f:	400c00        	ssr	a12
40081c22:	91a0a0        	srl	a10, a10
40081c25:	dc8a      	add.n	a13, a12, a8
40081c27:	1e2c      	movi.n	a14, 33
40081c29:	0f3de7        	bltu	a13, a14, 40081c3c <gz_read_length+0x58>
40081c2c:	0d2c      	movi.n	a13, 32
40081c2e:	c0cdc0        	sub	a12, a13, a12
40081c31:	1bb8      	l32i.n	a11, a11, 4
40081c33:	401c00        	ssl	a12
40081c36:	a1bb00        	sll	a11, a11
40081c39:	20aab0        	or	a10, a10, a11
40081c3c:	1b0c      	movi.n	a11, 1
40081c3e:	401800        	ssl	a8
40081c41:	a18b00        	sll	a8, a11
40081c44:	880b      	addi.n	a8, a8, -1
40081c46:	108a80        	and	a8, a10, a8
40081c49:	898a      	add.n	a8, a9, a8
40081c4b:	283b      	addi.n	a2, a8, 3
40081c4d:	f01d      	retw.n
