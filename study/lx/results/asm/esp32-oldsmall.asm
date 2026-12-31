
build/lx/esp32-oldsmall.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40080000 <_start-0x8>:
40080000:	0004000f 	
40080004:	3ffef000 	

40080008 <_start>:
40080008:	fffe21        	l32r	a2, 40080000 <scratch+0xbfa5c> (4000f <corpus-0x3ff6fff1>)
4008000b:	13e620        	wsr.ps	a2
4008000e:	002010        	rsync
40080011:	fffc11        	l32r	a1, 40080004 <scratch+0xbfa60> (3ffef000 <scratch+0x2ea5c>)
40080014:	0002a5        	call8	40080040 <run>
40080017:	007000        	waiti	0
4008001a:	ffff06        	j	4008001a <_start+0x12>
4008001d:	00          	.byte	00
4008001e:	00          	.byte	00
4008001f:	00          	.byte	00
40080020:	3ffb0000 	
40080024:	3ffb4584 	
40080028:	3ffc05a4 	
4008002c:	00001000 	
40080030:	00002008 	
40080034:	00003008 	
40080038:	3ffb4580 	
4008003c:	00001234 	

40080040 <run>:
40080040:	004136        	entry	a1, 32
40080043:	fff761        	l32r	a6, 40080020 <_start+0x18> (3ffb0000 <corpus>)
40080046:	fff771        	l32r	a7, 40080024 <_start+0x1c> (3ffb4584 <output>)
40080049:	fff721        	l32r	a2, 40080028 <_start+0x20> (3ffc05a4 <scratch>)
4008004c:	fff931        	l32r	a3, 40080030 <_start+0x28> (2008 <corpus-0x3ffadff8>)
4008004f:	fff941        	l32r	a4, 40080034 <_start+0x2c> (3008 <corpus-0x3ffacff8>)
40080052:	578b      	addi.n	a5, a7, 8
40080054:	fff5d1        	l32r	a13, 40080028 <_start+0x20> (3ffc05a4 <scratch>)
40080057:	fff5b1        	l32r	a11, 4008002c <_start+0x24> (1000 <corpus-0x3ffaf000>)
4008005a:	05cd      	mov.n	a12, a5
4008005c:	06ad      	mov.n	a10, a6
4008005e:	0169a5        	call8	400816f8 <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc05a4 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	019b65        	call8	40081a24 <gz_decode>
40080070:	17a9      	s32i.n	a10, a7, 4
40080072:	774a      	add.n	a7, a7, a4
40080074:	10d662        	addmi	a6, a6, 0x1000
40080077:	d79727        	bne	a7, a2, 40080052 <run+0x12>
4008007a:	ffef81        	l32r	a8, 40080038 <_start+0x30> (3ffb4580 <finished>)
4008007d:	ffef91        	l32r	a9, 4008003c <_start+0x34> (1234 <corpus-0x3ffaedcc>)
40080080:	0020c0        	memw
40080083:	0899      	s32i.n	a9, a8, 0
40080085:	f01d      	retw.n
	...

Disassembly of section .codec:

40081000 <gz_crc-0x34>:
40081000:	fb4100        	f64addc	a0, a1, 2, 0
40081003:	3f          	.byte	0x3f
40081004:	fb4000        	f64addc	a0, a0, 2, 0
40081007:	3f          	.byte	0x3f
40081008:	11a8      	l32i.n	a10, a1, 4
4008100a:	4008      	l32i.n	a0, a0, 16
4008100c:	030000        	rsr.lbeg	a0
4008100f:	100000        	and	a0, a0, a0
40081012:	1f0000        	f64cmph	a0, a0, a0, 1
40081015:	088b      	addi.n	a0, a8, 8
40081017:	ff0000        	f64cmph	a0, a0, a0, 15
4008101a:	500000        	lsi	f0, a0, 0x140
4008101d:	400814        	lsi	f1, a8, 0x100
40081020:	081034        	lsi	f3, a0, 32
40081023:	418040        	srli	a8, a4, 0
40081026:	3ffb      	addi.n	a3, a15, 15
40081028:	ff          	.byte	0xff
40081029:	ff          	.byte	0xff
4008102a:	ff          	.byte	0xff
4008102b:	1f          	.byte	0x1f
4008102c:	1fec      	bnez.n	a15, 40081051 <gz_crc+0x1d>
4008102e:	f00000        	subx8	a0, a0, a0
40081031:	400817        	bnone	a8, a1, 40081075 <gz_crc+0x41>

40081034 <gz_crc>:
40081034:	004136        	entry	a1, 32
40081037:	080c      	movi.n	a8, 0
40081039:	fff191        	l32r	a9, 40081000 <run+0xfc0> (3ffb4100 <corpus+0x4100>)
4008103c:	08ad      	mov.n	a10, a8
4008103e:	34b4a0        	extui	a11, a10, 4, 4
40081041:	a0bb90        	addx4	a11, a11, a9
40081044:	102bb2        	l32i	a11, a11, 64
40081047:	34c0a0        	extui	a12, a10, 0, 4
4008104a:	a0cc90        	addx4	a12, a12, a9
4008104d:	3cd8      	l32i.n	a13, a12, 12
4008104f:	30ddb0        	xor	a13, a13, a11
40081052:	e48a      	add.n	a14, a4, a8
40081054:	3ed9      	s32i.n	a13, a14, 12
40081056:	2cd8      	l32i.n	a13, a12, 8
40081058:	30ddb0        	xor	a13, a13, a11
4008105b:	2ed9      	s32i.n	a13, a14, 8
4008105d:	1cd8      	l32i.n	a13, a12, 4
4008105f:	30ddb0        	xor	a13, a13, a11
40081062:	1ed9      	s32i.n	a13, a14, 4
40081064:	0cc8      	l32i.n	a12, a12, 0
40081066:	30bcb0        	xor	a11, a12, a11
40081069:	0eb9      	s32i.n	a11, a14, 0
4008106b:	10c882        	addi	a8, a8, 16
4008106e:	aa4b      	addi.n	a10, a10, 4
40081070:	cafab6        	bltui	a10, 0x100, 4008103e <gz_crc+0xa>
40081073:	f87c      	movi.n	a8, -1
40081075:	08ad      	mov.n	a10, a8
40081077:	0f0316        	beqz	a3, 4008116b <gz_crc+0x137>
4008107a:	0223f6        	bgeui	a3, 2, 40081080 <gz_crc+0x4c>
4008107d:	002406        	j	40081111 <gz_crc+0xdd>
40081080:	0293f6        	bgeui	a3, 10, 40081086 <gz_crc+0x52>
40081083:	002446        	j	40081118 <gz_crc+0xe4>
40081086:	f7c3b2        	addi	a11, a3, -9
40081089:	090c      	movi.n	a9, 0
4008108b:	fa7c      	movi.n	a10, -1
4008108d:	c29a      	add.n	a12, a2, a9
4008108f:	0cd8      	l32i.n	a13, a12, 0
40081091:	30aad0        	xor	a10, a10, a13
40081094:	41d8a0        	srli	a13, a10, 8
40081097:	74a0a0        	extui	a10, a10, 0, 8
4008109a:	a0aa40        	addx4	a10, a10, a4
4008109d:	0aa8      	l32i.n	a10, a10, 0
4008109f:	30ada0        	xor	a10, a13, a10
400810a2:	41d8a0        	srli	a13, a10, 8
400810a5:	74a0a0        	extui	a10, a10, 0, 8
400810a8:	a0aa40        	addx4	a10, a10, a4
400810ab:	0aa8      	l32i.n	a10, a10, 0
400810ad:	30ada0        	xor	a10, a13, a10
400810b0:	41d8a0        	srli	a13, a10, 8
400810b3:	74a0a0        	extui	a10, a10, 0, 8
400810b6:	a0aa40        	addx4	a10, a10, a4
400810b9:	0aa8      	l32i.n	a10, a10, 0
400810bb:	30ada0        	xor	a10, a13, a10
400810be:	41d8a0        	srli	a13, a10, 8
400810c1:	74a0a0        	extui	a10, a10, 0, 8
400810c4:	a0aa40        	addx4	a10, a10, a4
400810c7:	0aa8      	l32i.n	a10, a10, 0
400810c9:	30ada0        	xor	a10, a13, a10
400810cc:	1cc8      	l32i.n	a12, a12, 4
400810ce:	30aac0        	xor	a10, a10, a12
400810d1:	41c8a0        	srli	a12, a10, 8
400810d4:	74a0a0        	extui	a10, a10, 0, 8
400810d7:	a0aa40        	addx4	a10, a10, a4
400810da:	0aa8      	l32i.n	a10, a10, 0
400810dc:	30aca0        	xor	a10, a12, a10
400810df:	41c8a0        	srli	a12, a10, 8
400810e2:	74a0a0        	extui	a10, a10, 0, 8
400810e5:	a0aa40        	addx4	a10, a10, a4
400810e8:	0aa8      	l32i.n	a10, a10, 0
400810ea:	30aca0        	xor	a10, a12, a10
400810ed:	41c8a0        	srli	a12, a10, 8
400810f0:	74a0a0        	extui	a10, a10, 0, 8
400810f3:	a0aa40        	addx4	a10, a10, a4
400810f6:	0aa8      	l32i.n	a10, a10, 0
400810f8:	30aca0        	xor	a10, a12, a10
400810fb:	41c8a0        	srli	a12, a10, 8
400810fe:	74a0a0        	extui	a10, a10, 0, 8
40081101:	a0aa40        	addx4	a10, a10, a4
40081104:	0aa8      	l32i.n	a10, a10, 0
40081106:	30aca0        	xor	a10, a12, a10
40081109:	998b      	addi.n	a9, a9, 8
4008110b:	0db9b7        	bgeu	a9, a11, 4008111c <gz_crc+0xe8>
4008110e:	ffdec6        	j	4008108d <gz_crc+0x59>
40081111:	090c      	movi.n	a9, 0
40081113:	fa7c      	movi.n	a10, -1
40081115:	000dc6        	j	40081150 <gz_crc+0x11c>
40081118:	090c      	movi.n	a9, 0
4008111a:	fa7c      	movi.n	a10, -1
4008111c:	b30b      	addi.n	a11, a3, -1
4008111e:	c29a      	add.n	a12, a2, a9
40081120:	000cd2        	l8ui	a13, a12, 0
40081123:	30dad0        	xor	a13, a10, a13
40081126:	74d0d0        	extui	a13, a13, 0, 8
40081129:	a0dd40        	addx4	a13, a13, a4
4008112c:	0dd8      	l32i.n	a13, a13, 0
4008112e:	41a8a0        	srli	a10, a10, 8
40081131:	30aad0        	xor	a10, a10, a13
40081134:	010cc2        	l8ui	a12, a12, 1
40081137:	30cac0        	xor	a12, a10, a12
4008113a:	74c0c0        	extui	a12, a12, 0, 8
4008113d:	a0cc40        	addx4	a12, a12, a4
40081140:	0cc8      	l32i.n	a12, a12, 0
40081142:	41a8a0        	srli	a10, a10, 8
40081145:	30aac0        	xor	a10, a10, a12
40081148:	992b      	addi.n	a9, a9, 2
4008114a:	d039b7        	bltu	a9, a11, 4008111e <gz_crc+0xea>
4008114d:	1ab937        	bgeu	a9, a3, 4008116b <gz_crc+0x137>
40081150:	b29a      	add.n	a11, a2, a9
40081152:	000bb2        	l8ui	a11, a11, 0
40081155:	30bab0        	xor	a11, a10, a11
40081158:	74b0b0        	extui	a11, a11, 0, 8
4008115b:	a0bb40        	addx4	a11, a11, a4
4008115e:	0bb8      	l32i.n	a11, a11, 0
40081160:	41a8a0        	srli	a10, a10, 8
40081163:	30aba0        	xor	a10, a11, a10
40081166:	991b      	addi.n	a9, a9, 1
40081168:	e43937        	bltu	a9, a3, 40081150 <gz_crc+0x11c>
4008116b:	302a80        	xor	a2, a10, a8
4008116e:	f01d      	retw.n

40081170 <gz_rev>:
40081170:	004136        	entry	a1, 32
40081173:	ffa082        	movi	a8, 255
40081176:	109280        	and	a9, a2, a8
40081179:	ffa2a1        	l32r	a10, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
4008117c:	9a9a      	add.n	a9, a10, a9
4008117e:	000992        	l8ui	a9, a9, 0
40081181:	019980        	slli	a9, a9, 24
40081184:	41b820        	srli	a11, a2, 8
40081187:	108b80        	and	a8, a11, a8
4008118a:	8a8a      	add.n	a8, a10, a8
4008118c:	000882        	l8ui	a8, a8, 0
4008118f:	118800        	slli	a8, a8, 16
40081192:	208980        	or	a8, a9, a8
40081195:	091c      	movi.n	a9, 16
40081197:	400900        	ssr	a9
4008119a:	918080        	srl	a8, a8
4008119d:	c09930        	sub	a9, a9, a3
400811a0:	400900        	ssr	a9
400811a3:	912080        	srl	a2, a8
400811a6:	f01d      	retw.n

400811a8 <gz_symbol>:
400811a8:	004136        	entry	a1, 32
400811ab:	90a082        	movi	a8, 144
400811ae:	3ab487        	bgeu	a4, a8, 400811ec <gz_symbol+0x44>
400811b1:	ff9481        	l32r	a8, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400811b4:	848a      	add.n	a8, a4, a8
400811b6:	300882        	l8ui	a8, a8, 48
400811b9:	449030        	extui	a9, a3, 0, 5
400811bc:	41a530        	srli	a10, a3, 5
400811bf:	a0aa20        	addx4	a10, a10, a2
400811c2:	003956        	bnez	a9, 400811c9 <gz_symbol+0x21>
400811c5:	0b0c      	movi.n	a11, 0
400811c7:	0ab9      	s32i.n	a11, a10, 0
400811c9:	401900        	ssl	a9
400811cc:	a1b800        	sll	a11, a8
400811cf:	0ac8      	l32i.n	a12, a10, 0
400811d1:	20bcb0        	or	a11, a12, a11
400811d4:	0ab9      	s32i.n	a11, a10, 0
400811d6:	9b1c      	movi.n	a11, 25
400811d8:	0c39b7        	bltu	a9, a11, 400811e8 <gz_symbol+0x40>
400811db:	0b2c      	movi.n	a11, 32
400811dd:	c09b90        	sub	a9, a11, a9
400811e0:	400900        	ssr	a9
400811e3:	918080        	srl	a8, a8
400811e6:	1a89      	s32i.n	a8, a10, 4
400811e8:	238b      	addi.n	a2, a3, 8
400811ea:	f01d      	retw.n
400811ec:	42f4f6        	bgeui	a4, 0x100, 40081232 <gz_symbol+0x8a>
400811ef:	ff8581        	l32r	a8, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400811f2:	848a      	add.n	a8, a4, a8
400811f4:	000882        	l8ui	a8, a8, 0
400811f7:	1188f0        	slli	a8, a8, 1
400811fa:	190c      	movi.n	a9, 1
400811fc:	208890        	or	a8, a8, a9
400811ff:	449030        	extui	a9, a3, 0, 5
40081202:	41a530        	srli	a10, a3, 5
40081205:	a0aa20        	addx4	a10, a10, a2
40081208:	003956        	bnez	a9, 4008120f <gz_symbol+0x67>
4008120b:	0b0c      	movi.n	a11, 0
4008120d:	0ab9      	s32i.n	a11, a10, 0
4008120f:	401900        	ssl	a9
40081212:	a1b800        	sll	a11, a8
40081215:	0ac8      	l32i.n	a12, a10, 0
40081217:	20bcb0        	or	a11, a12, a11
4008121a:	0ab9      	s32i.n	a11, a10, 0
4008121c:	8b1c      	movi.n	a11, 24
4008121e:	0c39b7        	bltu	a9, a11, 4008122e <gz_symbol+0x86>
40081221:	0b2c      	movi.n	a11, 32
40081223:	c09b90        	sub	a9, a11, a9
40081226:	400900        	ssr	a9
40081229:	918080        	srl	a8, a8
4008122c:	1a89      	s32i.n	a8, a10, 4
4008122e:	239b      	addi.n	a2, a3, 9
40081230:	f01d      	retw.n
40081232:	18a182        	movi	a8, 0x118
40081235:	46b487        	bgeu	a4, a8, 4008127f <gz_symbol+0xd7>
40081238:	ffd482        	addmi	a8, a4, 0xffffff00
4008123b:	ffa092        	movi	a9, 255
4008123e:	108890        	and	a8, a8, a9
40081241:	ff7091        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081244:	898a      	add.n	a8, a9, a8
40081246:	000882        	l8ui	a8, a8, 0
40081249:	418180        	srli	a8, a8, 1
4008124c:	449030        	extui	a9, a3, 0, 5
4008124f:	41a530        	srli	a10, a3, 5
40081252:	a0aa20        	addx4	a10, a10, a2
40081255:	003956        	bnez	a9, 4008125c <gz_symbol+0xb4>
40081258:	0b0c      	movi.n	a11, 0
4008125a:	0ab9      	s32i.n	a11, a10, 0
4008125c:	401900        	ssl	a9
4008125f:	a1b800        	sll	a11, a8
40081262:	0ac8      	l32i.n	a12, a10, 0
40081264:	20bcb0        	or	a11, a12, a11
40081267:	0ab9      	s32i.n	a11, a10, 0
40081269:	ab1c      	movi.n	a11, 26
4008126b:	0c39b7        	bltu	a9, a11, 4008127b <gz_symbol+0xd3>
4008126e:	0b2c      	movi.n	a11, 32
40081270:	c09b90        	sub	a9, a11, a9
40081273:	400900        	ssr	a9
40081276:	918080        	srl	a8, a8
40081279:	1a89      	s32i.n	a8, a10, 4
4008127b:	237b      	addi.n	a2, a3, 7
4008127d:	f01d      	retw.n
4008127f:	a8c482        	addi	a8, a4, -88
40081282:	ffa092        	movi	a9, 255
40081285:	108890        	and	a8, a8, a9
40081288:	ff5f91        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
4008128b:	898a      	add.n	a8, a9, a8
4008128d:	000882        	l8ui	a8, a8, 0
40081290:	449030        	extui	a9, a3, 0, 5
40081293:	41a530        	srli	a10, a3, 5
40081296:	a0aa20        	addx4	a10, a10, a2
40081299:	003956        	bnez	a9, 400812a0 <gz_symbol+0xf8>
4008129c:	0b0c      	movi.n	a11, 0
4008129e:	0ab9      	s32i.n	a11, a10, 0
400812a0:	401900        	ssl	a9
400812a3:	a1b800        	sll	a11, a8
400812a6:	0ac8      	l32i.n	a12, a10, 0
400812a8:	20bcb0        	or	a11, a12, a11
400812ab:	0ab9      	s32i.n	a11, a10, 0
400812ad:	9b1c      	movi.n	a11, 25
400812af:	0c39b7        	bltu	a9, a11, 400812bf <gz_symbol+0x117>
400812b2:	0b2c      	movi.n	a11, 32
400812b4:	c09b90        	sub	a9, a11, a9
400812b7:	400900        	ssr	a9
400812ba:	918080        	srl	a8, a8
400812bd:	1a89      	s32i.n	a8, a10, 4
400812bf:	238b      	addi.n	a2, a3, 8
400812c1:	f01d      	retw.n
	...

400812c4 <gz_length>:
400812c4:	004136        	entry	a1, 32
400812c7:	02a182        	movi	a8, 0x102
400812ca:	059487        	bne	a4, a8, 400812d3 <gz_length+0xf>
400812cd:	1da1c2        	movi	a12, 0x11d
400812d0:	000286        	j	400812de <gz_length+0x1a>
400812d3:	fdc462        	addi	a6, a4, -3
400812d6:	1286f6        	bgeui	a6, 8, 400812ec <gz_length+0x28>
400812d9:	fea082        	movi	a8, 254
400812dc:	c48a      	add.n	a12, a4, a8
400812de:	ff4a81        	l32r	a8, 40081008 <run+0xfc8> (400811a8 <gz_symbol>)
400812e1:	02ad      	mov.n	a10, a2
400812e3:	03bd      	mov.n	a11, a3
400812e5:	0008e0        	callx8	a8
400812e8:	0a2d      	mov.n	a2, a10
400812ea:	f01d      	retw.n
400812ec:	418160        	srli	a8, a6, 1
400812ef:	150c      	movi.n	a5, 1
400812f1:	057d      	mov.n	a7, a5
400812f3:	0e88b6        	bltui	a8, 8, 40081305 <gz_length+0x41>
400812f6:	170c      	movi.n	a7, 1
400812f8:	780c      	movi.n	a8, 7
400812fa:	771b      	addi.n	a7, a7, 1
400812fc:	400700        	ssr	a7
400812ff:	919060        	srl	a9, a6
40081302:	f43897        	bltu	a8, a9, 400812fa <gz_length+0x36>
40081305:	400700        	ssr	a7
40081308:	918060        	srl	a8, a6
4008130b:	a08780        	addx4	a8, a7, a8
4008130e:	01a192        	movi	a9, 0x101
40081311:	c89a      	add.n	a12, a8, a9
40081313:	ff3d81        	l32r	a8, 40081008 <run+0xfc8> (400811a8 <gz_symbol>)
40081316:	02ad      	mov.n	a10, a2
40081318:	03bd      	mov.n	a11, a3
4008131a:	0008e0        	callx8	a8
4008131d:	401700        	ssl	a7
40081320:	a18500        	sll	a8, a5
40081323:	880b      	addi.n	a8, a8, -1
40081325:	108680        	and	a8, a6, a8
40081328:	44b0a0        	extui	a11, a10, 0, 5
4008132b:	4195a0        	srli	a9, a10, 5
4008132e:	a09920        	addx4	a9, a9, a2
40081331:	003b56        	bnez	a11, 40081338 <gz_length+0x74>
40081334:	0c0c      	movi.n	a12, 0
40081336:	09c9      	s32i.n	a12, a9, 0
40081338:	401b00        	ssl	a11
4008133b:	a1c800        	sll	a12, a8
4008133e:	09d8      	l32i.n	a13, a9, 0
40081340:	20cdc0        	or	a12, a13, a12
40081343:	09c9      	s32i.n	a12, a9, 0
40081345:	cb7a      	add.n	a12, a11, a7
40081347:	1d2c      	movi.n	a13, 33
40081349:	0c3cd7        	bltu	a12, a13, 40081359 <gz_length+0x95>
4008134c:	0c2c      	movi.n	a12, 32
4008134e:	c0bcb0        	sub	a11, a12, a11
40081351:	400b00        	ssr	a11
40081354:	918080        	srl	a8, a8
40081357:	1989      	s32i.n	a8, a9, 4
40081359:	2a7a      	add.n	a2, a10, a7
4008135b:	f01d      	retw.n
4008135d:	000000        	ill

40081360 <gz_distance>:
40081360:	004136        	entry	a1, 32
40081363:	940b      	addi.n	a9, a4, -1
40081365:	4349f6        	bgeui	a9, 4, 400813ac <gz_distance+0x4c>
40081368:	ffa082        	movi	a8, 255
4008136b:	108980        	and	a8, a9, a8
4008136e:	ff2591        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081371:	898a      	add.n	a8, a9, a8
40081373:	000882        	l8ui	a8, a8, 0
40081376:	418380        	srli	a8, a8, 3
40081379:	449030        	extui	a9, a3, 0, 5
4008137c:	41a530        	srli	a10, a3, 5
4008137f:	a0aa20        	addx4	a10, a10, a2
40081382:	003956        	bnez	a9, 40081389 <gz_distance+0x29>
40081385:	0b0c      	movi.n	a11, 0
40081387:	0ab9      	s32i.n	a11, a10, 0
40081389:	401900        	ssl	a9
4008138c:	a1b800        	sll	a11, a8
4008138f:	0ac8      	l32i.n	a12, a10, 0
40081391:	20bcb0        	or	a11, a12, a11
40081394:	0ab9      	s32i.n	a11, a10, 0
40081396:	cb1c      	movi.n	a11, 28
40081398:	0c39b7        	bltu	a9, a11, 400813a8 <gz_distance+0x48>
4008139b:	0b2c      	movi.n	a11, 32
4008139d:	c09b90        	sub	a9, a11, a9
400813a0:	400900        	ssr	a9
400813a3:	918080        	srl	a8, a8
400813a6:	1a89      	s32i.n	a8, a10, 4
400813a8:	235b      	addi.n	a2, a3, 5
400813aa:	f01d      	retw.n
400813ac:	418190        	srli	a8, a9, 1
400813af:	1148b6        	bltui	a8, 4, 400813c4 <gz_distance+0x64>
400813b2:	180c      	movi.n	a8, 1
400813b4:	3a0c      	movi.n	a10, 3
400813b6:	881b      	addi.n	a8, a8, 1
400813b8:	400800        	ssr	a8
400813bb:	91b090        	srl	a11, a9
400813be:	f43ab7        	bltu	a10, a11, 400813b6 <gz_distance+0x56>
400813c1:	000046        	j	400813c6 <gz_distance+0x66>
400813c4:	180c      	movi.n	a8, 1
400813c6:	400800        	ssr	a8
400813c9:	91a090        	srl	a10, a9
400813cc:	90a8a0        	addx2	a10, a8, a10
400813cf:	ffa0b2        	movi	a11, 255
400813d2:	10aab0        	and	a10, a10, a11
400813d5:	ff0bb1        	l32r	a11, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400813d8:	abaa      	add.n	a10, a11, a10
400813da:	000aa2        	l8ui	a10, a10, 0
400813dd:	41c3a0        	srli	a12, a10, 3
400813e0:	44d030        	extui	a13, a3, 0, 5
400813e3:	41a530        	srli	a10, a3, 5
400813e6:	a0ea20        	addx4	a14, a10, a2
400813e9:	0b0c      	movi.n	a11, 0
400813eb:	001d56        	bnez	a13, 400813f0 <gz_distance+0x90>
400813ee:	0eb9      	s32i.n	a11, a14, 0
400813f0:	401d00        	ssl	a13
400813f3:	a1ac00        	sll	a10, a12
400813f6:	0ef8      	l32i.n	a15, a14, 0
400813f8:	20afa0        	or	a10, a15, a10
400813fb:	0ea9      	s32i.n	a10, a14, 0
400813fd:	cf1c      	movi.n	a15, 28
400813ff:	0a2c      	movi.n	a10, 32
40081401:	0a3df7        	bltu	a13, a15, 4008140f <gz_distance+0xaf>
40081404:	c0dad0        	sub	a13, a10, a13
40081407:	400d00        	ssr	a13
4008140a:	91c0c0        	srl	a12, a12
4008140d:	1ec9      	s32i.n	a12, a14, 4
4008140f:	1c0c      	movi.n	a12, 1
40081411:	401800        	ssl	a8
40081414:	a1cc00        	sll	a12, a12
40081417:	cc0b      	addi.n	a12, a12, -1
40081419:	10c9c0        	and	a12, a9, a12
4008141c:	935b      	addi.n	a9, a3, 5
4008141e:	44e090        	extui	a14, a9, 0, 5
40081421:	41d590        	srli	a13, a9, 5
40081424:	a0dd20        	addx4	a13, a13, a2
40081427:	001e56        	bnez	a14, 4008142c <gz_distance+0xcc>
4008142a:	0db9      	s32i.n	a11, a13, 0
4008142c:	401e00        	ssl	a14
4008142f:	a1bc00        	sll	a11, a12
40081432:	0df8      	l32i.n	a15, a13, 0
40081434:	20bfb0        	or	a11, a15, a11
40081437:	0db9      	s32i.n	a11, a13, 0
40081439:	be8a      	add.n	a11, a14, a8
4008143b:	1f2c      	movi.n	a15, 33
4008143d:	0a3bf7        	bltu	a11, a15, 4008144b <gz_distance+0xeb>
40081440:	c0aae0        	sub	a10, a10, a14
40081443:	400a00        	ssr	a10
40081446:	91a0c0        	srl	a10, a12
40081449:	1da9      	s32i.n	a10, a13, 4
4008144b:	298a      	add.n	a2, a9, a8
4008144d:	f01d      	retw.n
	...

40081450 <gz_block>:
40081450:	00a136        	entry	a1, 80
40081453:	9149      	s32i.n	a4, a1, 36
40081455:	026d      	mov.n	a6, a2
40081457:	490c      	movi.n	a9, 4
40081459:	070c      	movi.n	a7, 0
4008145b:	fda382        	movi	a8, 0x3fd
4008145e:	09ad      	mov.n	a10, a9
40081460:	a09a50        	addx4	a9, a10, a5
40081463:	fcc9b2        	addi	a11, a9, -4
40081466:	0b79      	s32i.n	a7, a11, 0
40081468:	f8c9b2        	addi	a11, a9, -8
4008146b:	0b79      	s32i.n	a7, a11, 0
4008146d:	f4c9b2        	addi	a11, a9, -12
40081470:	0b79      	s32i.n	a7, a11, 0
40081472:	f0c992        	addi	a9, a9, -16
40081475:	0979      	s32i.n	a7, a9, 0
40081477:	9a4b      	addi.n	a9, a10, 4
40081479:	e12a87        	blt	a10, a8, 4008145e <gz_block+0xe>
4008147c:	91a8      	l32i.n	a10, a1, 36
4008147e:	2a88      	l32i.n	a8, a10, 8
40081480:	fee391        	l32r	a9, 4008100c <run+0xfcc> (30000 <corpus-0x3ff80000>)
40081483:	208890        	or	a8, a8, a9
40081486:	2a89      	s32i.n	a8, a10, 8
40081488:	fee041        	l32r	a4, 40081008 <run+0xfc8> (400811a8 <gz_symbol>)
4008148b:	3b5c      	movi.n	a11, 83
4008148d:	258316        	beqz	a3, 400816e9 <gz_block+0x299>
40081490:	fba082        	movi	a8, 251
40081493:	8189      	s32i.n	a8, a1, 32
40081495:	f81c      	movi.n	a8, 31
40081497:	7189      	s32i.n	a8, a1, 28
40081499:	01a182        	movi	a8, 0x101
4008149c:	5189      	s32i.n	a8, a1, 20
4008149e:	280c      	movi.n	a8, 2
400814a0:	4189      	s32i.n	a8, a1, 16
400814a2:	2169      	s32i.n	a6, a1, 8
400814a4:	1159      	s32i.n	a5, a1, 4
400814a6:	3149      	s32i.n	a4, a1, 12
400814a8:	000446        	j	400814bd <gz_block+0x6d>
400814ab:	771b      	addi.n	a7, a7, 1
400814ad:	0008c2        	l8ui	a12, a8, 0
400814b0:	91a8      	l32i.n	a10, a1, 36
400814b2:	0004e0        	callx8	a4
400814b5:	0abd      	mov.n	a11, a10
400814b7:	023737        	bltu	a7, a3, 400814bd <gz_block+0x6d>
400814ba:	008ac6        	j	400816e9 <gz_block+0x299>
400814bd:	972b      	addi.n	a9, a7, 2
400814bf:	867a      	add.n	a8, a6, a7
400814c1:	e6b937        	bgeu	a9, a3, 400814ab <gz_block+0x5b>
400814c4:	000892        	l8ui	a9, a8, 0
400814c7:	81a8      	l32i.n	a10, a1, 32
400814c9:	8299a0        	mull	a9, a9, a10
400814cc:	0208a2        	l8ui	a10, a8, 2
400814cf:	99aa      	add.n	a9, a9, a10
400814d1:	0108a2        	l8ui	a10, a8, 1
400814d4:	71c8      	l32i.n	a12, a1, 28
400814d6:	82aac0        	mull	a10, a10, a12
400814d9:	99aa      	add.n	a9, a9, a10
400814db:	949090        	extui	a9, a9, 0, 10
400814de:	a0a950        	addx4	a10, a9, a5
400814e1:	0a28      	l32i.n	a2, a10, 0
400814e3:	971b      	addi.n	a9, a7, 1
400814e5:	0a99      	s32i.n	a9, a10, 0
400814e7:	fc0216        	beqz	a2, 400814ab <gz_block+0x5b>
400814ea:	a26a      	add.n	a10, a2, a6
400814ec:	aa0b      	addi.n	a10, a10, -1
400814ee:	639930        	minu	a9, a9, a3
400814f1:	c09390        	sub	a9, a3, a9
400814f4:	51c8      	l32i.n	a12, a1, 20
400814f6:	6399c0        	minu	a9, a9, a12
400814f9:	991b      	addi.n	a9, a9, 1
400814fb:	0acd      	mov.n	a12, a10
400814fd:	ffffc6        	j	40081500 <gz_block+0xb0>
40081500:	08dd      	mov.n	a13, a8
40081502:	0c8976        	loop	a9, 40081512 <gz_block+0xc2>
40081505:	000de2        	l8ui	a14, a13, 0
40081508:	000cf2        	l8ui	a15, a12, 0
4008150b:	dd1b      	addi.n	a13, a13, 1
4008150d:	019ef7        	bne	a14, a15, 40081512 <gz_block+0xc2>
40081510:	cc1b      	addi.n	a12, a12, 1
40081512:	c0aca0        	sub	a10, a12, a10
40081515:	4198      	l32i.n	a9, a1, 16
40081517:	0239a7        	bltu	a9, a10, 4008151d <gz_block+0xcd>
4008151a:	ffe346        	j	400814ab <gz_block+0x5b>
4008151d:	02a182        	movi	a8, 0x102
40081520:	61a9      	s32i.n	a10, a1, 24
40081522:	389a87        	bne	a10, a8, 4008155e <gz_block+0x10e>
40081525:	4490b0        	extui	a9, a11, 0, 5
40081528:	4185b0        	srli	a8, a11, 5
4008152b:	91a8      	l32i.n	a10, a1, 36
4008152d:	a088a0        	addx4	a8, a8, a10
40081530:	003956        	bnez	a9, 40081537 <gz_block+0xe7>
40081533:	0a0c      	movi.n	a10, 0
40081535:	08a9      	s32i.n	a10, a8, 0
40081537:	a3a0a2        	movi	a10, 163
4008153a:	401900        	ssl	a9
4008153d:	a1ca00        	sll	a12, a10
40081540:	08d8      	l32i.n	a13, a8, 0
40081542:	20cdc0        	or	a12, a13, a12
40081545:	08c9      	s32i.n	a12, a8, 0
40081547:	9c1c      	movi.n	a12, 25
40081549:	0c39c7        	bltu	a9, a12, 40081559 <gz_block+0x109>
4008154c:	0c2c      	movi.n	a12, 32
4008154e:	c09c90        	sub	a9, a12, a9
40081551:	400900        	ssr	a9
40081554:	9190a0        	srl	a9, a10
40081557:	1899      	s32i.n	a9, a8, 4
40081559:	ab8b      	addi.n	a10, a11, 8
4008155b:	0021c6        	j	400815e6 <gz_block+0x196>
4008155e:	fdca42        	addi	a4, a10, -3
40081561:	0e84f6        	bgeui	a4, 8, 40081573 <gz_block+0x123>
40081564:	fea082        	movi	a8, 254
40081567:	ca8a      	add.n	a12, a10, a8
40081569:	91a8      	l32i.n	a10, a1, 36
4008156b:	3148      	l32i.n	a4, a1, 12
4008156d:	0004e0        	callx8	a4
40081570:	001c86        	j	400815e6 <gz_block+0x196>
40081573:	418140        	srli	a8, a4, 1
40081576:	160c      	movi.n	a6, 1
40081578:	0169      	s32i.n	a6, a1, 0
4008157a:	0c88b6        	bltui	a8, 8, 4008158a <gz_block+0x13a>
4008157d:	661b      	addi.n	a6, a6, 1
4008157f:	400600        	ssr	a6
40081582:	918040        	srl	a8, a4
40081585:	790c      	movi.n	a9, 7
40081587:	f23987        	bltu	a9, a8, 4008157d <gz_block+0x12d>
4008158a:	400600        	ssr	a6
4008158d:	918040        	srl	a8, a4
40081590:	a08680        	addx4	a8, a6, a8
40081593:	5198      	l32i.n	a9, a1, 20
40081595:	c89a      	add.n	a12, a8, a9
40081597:	9158      	l32i.n	a5, a1, 36
40081599:	05ad      	mov.n	a10, a5
4008159b:	3188      	l32i.n	a8, a1, 12
4008159d:	0008e0        	callx8	a8
400815a0:	401600        	ssl	a6
400815a3:	0188      	l32i.n	a8, a1, 0
400815a5:	a1b800        	sll	a11, a8
400815a8:	4490a0        	extui	a9, a10, 0, 5
400815ab:	4185a0        	srli	a8, a10, 5
400815ae:	a08850        	addx4	a8, a8, a5
400815b1:	003956        	bnez	a9, 400815b8 <gz_block+0x168>
400815b4:	0c0c      	movi.n	a12, 0
400815b6:	08c9      	s32i.n	a12, a8, 0
400815b8:	bb0b      	addi.n	a11, a11, -1
400815ba:	10b4b0        	and	a11, a4, a11
400815bd:	401900        	ssl	a9
400815c0:	a1cb00        	sll	a12, a11
400815c3:	08d8      	l32i.n	a13, a8, 0
400815c5:	20cdc0        	or	a12, a13, a12
400815c8:	08c9      	s32i.n	a12, a8, 0
400815ca:	c96a      	add.n	a12, a9, a6
400815cc:	1d2c      	movi.n	a13, 33
400815ce:	0c3cd7        	bltu	a12, a13, 400815de <gz_block+0x18e>
400815d1:	0c2c      	movi.n	a12, 32
400815d3:	c09c90        	sub	a9, a12, a9
400815d6:	400900        	ssr	a9
400815d9:	9190b0        	srl	a9, a11
400815dc:	1899      	s32i.n	a9, a8, 4
400815de:	aa6a      	add.n	a10, a10, a6
400815e0:	2168      	l32i.n	a6, a1, 8
400815e2:	1158      	l32i.n	a5, a1, 4
400815e4:	3148      	l32i.n	a4, a1, 12
400815e6:	c09720        	sub	a9, a7, a2
400815e9:	ffa0f2        	movi	a15, 255
400815ec:	fe86e1        	l32r	a14, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400815ef:	41d5a0        	srli	a13, a10, 5
400815f2:	cc1c      	movi.n	a12, 28
400815f4:	ba5b      	addi.n	a11, a10, 5
400815f6:	4349f6        	bgeui	a9, 4, 4008163d <gz_block+0x1ed>
400815f9:	1089f0        	and	a8, a9, a15
400815fc:	8e8a      	add.n	a8, a14, a8
400815fe:	0008e2        	l8ui	a14, a8, 0
40081601:	4490a0        	extui	a9, a10, 0, 5
40081604:	9188      	l32i.n	a8, a1, 36
40081606:	a08d80        	addx4	a8, a13, a8
40081609:	003956        	bnez	a9, 40081610 <gz_block+0x1c0>
4008160c:	0a0c      	movi.n	a10, 0
4008160e:	08a9      	s32i.n	a10, a8, 0
40081610:	41a3e0        	srli	a10, a14, 3
40081613:	401900        	ssl	a9
40081616:	a1da00        	sll	a13, a10
40081619:	08e8      	l32i.n	a14, a8, 0
4008161b:	20ded0        	or	a13, a14, a13
4008161e:	08d9      	s32i.n	a13, a8, 0
40081620:	0c39c7        	bltu	a9, a12, 40081630 <gz_block+0x1e0>
40081623:	0c2c      	movi.n	a12, 32
40081625:	c09c90        	sub	a9, a12, a9
40081628:	400900        	ssr	a9
4008162b:	9190a0        	srl	a9, a10
4008162e:	1899      	s32i.n	a9, a8, 4
40081630:	6188      	l32i.n	a8, a1, 24
40081632:	778a      	add.n	a7, a7, a8
40081634:	02b737        	bgeu	a7, a3, 4008163a <gz_block+0x1ea>
40081637:	ffa086        	j	400814bd <gz_block+0x6d>
4008163a:	002ac6        	j	400816e9 <gz_block+0x299>
4008163d:	418190        	srli	a8, a9, 1
40081640:	1148b6        	bltui	a8, 4, 40081655 <gz_block+0x205>
40081643:	180c      	movi.n	a8, 1
40081645:	881b      	addi.n	a8, a8, 1
40081647:	400800        	ssr	a8
4008164a:	916090        	srl	a6, a9
4008164d:	340c      	movi.n	a4, 3
4008164f:	f23467        	bltu	a4, a6, 40081645 <gz_block+0x1f5>
40081652:	000046        	j	40081657 <gz_block+0x207>
40081655:	180c      	movi.n	a8, 1
40081657:	400800        	ssr	a8
4008165a:	916090        	srl	a6, a9
4008165d:	906860        	addx2	a6, a8, a6
40081660:	10f6f0        	and	a15, a6, a15
40081663:	eefa      	add.n	a14, a14, a15
40081665:	000ef2        	l8ui	a15, a14, 0
40081668:	44e0a0        	extui	a14, a10, 0, 5
4008166b:	91a8      	l32i.n	a10, a1, 36
4008166d:	a0ada0        	addx4	a10, a13, a10
40081670:	003e56        	bnez	a14, 40081677 <gz_block+0x227>
40081673:	0d0c      	movi.n	a13, 0
40081675:	0ad9      	s32i.n	a13, a10, 0
40081677:	41d3f0        	srli	a13, a15, 3
4008167a:	401e00        	ssl	a14
4008167d:	a1fd00        	sll	a15, a13
40081680:	0a68      	l32i.n	a6, a10, 0
40081682:	20f6f0        	or	a15, a6, a15
40081685:	0af9      	s32i.n	a15, a10, 0
40081687:	0c3ec7        	bltu	a14, a12, 40081697 <gz_block+0x247>
4008168a:	0c2c      	movi.n	a12, 32
4008168c:	c0cce0        	sub	a12, a12, a14
4008168f:	400c00        	ssr	a12
40081692:	91c0d0        	srl	a12, a13
40081695:	1ac9      	s32i.n	a12, a10, 4
40081697:	1a0c      	movi.n	a10, 1
40081699:	401800        	ssl	a8
4008169c:	a1da00        	sll	a13, a10
4008169f:	44c0b0        	extui	a12, a11, 0, 5
400816a2:	41a5b0        	srli	a10, a11, 5
400816a5:	91e8      	l32i.n	a14, a1, 36
400816a7:	a0aae0        	addx4	a10, a10, a14
400816aa:	2168      	l32i.n	a6, a1, 8
400816ac:	1158      	l32i.n	a5, a1, 4
400816ae:	3148      	l32i.n	a4, a1, 12
400816b0:	003c56        	bnez	a12, 400816b7 <gz_block+0x267>
400816b3:	0e0c      	movi.n	a14, 0
400816b5:	0ae9      	s32i.n	a14, a10, 0
400816b7:	dd0b      	addi.n	a13, a13, -1
400816b9:	1099d0        	and	a9, a9, a13
400816bc:	401c00        	ssl	a12
400816bf:	a1d900        	sll	a13, a9
400816c2:	0ae8      	l32i.n	a14, a10, 0
400816c4:	20ded0        	or	a13, a14, a13
400816c7:	0ad9      	s32i.n	a13, a10, 0
400816c9:	dc8a      	add.n	a13, a12, a8
400816cb:	1e2c      	movi.n	a14, 33
400816cd:	0c3de7        	bltu	a13, a14, 400816dd <gz_block+0x28d>
400816d0:	0d2c      	movi.n	a13, 32
400816d2:	c0cdc0        	sub	a12, a13, a12
400816d5:	400c00        	ssr	a12
400816d8:	919090        	srl	a9, a9
400816db:	1a99      	s32i.n	a9, a10, 4
400816dd:	bb8a      	add.n	a11, a11, a8
400816df:	6188      	l32i.n	a8, a1, 24
400816e1:	778a      	add.n	a7, a7, a8
400816e3:	02b737        	bgeu	a7, a3, 400816e9 <gz_block+0x299>
400816e6:	ff74c6        	j	400814bd <gz_block+0x6d>
400816e9:	00a1c2        	movi	a12, 0x100
400816ec:	91a8      	l32i.n	a10, a1, 36
400816ee:	0004e0        	callx8	a4
400816f1:	0a2d      	mov.n	a2, a10
400816f3:	f01d      	retw.n
400816f5:	000000        	ill

400816f8 <gz_encode>:
400816f8:	006136        	entry	a1, 48
400816fb:	fe4581        	l32r	a8, 40081010 <run+0xfd0> (1000 <corpus-0x3ffaf000>)
400816fe:	03b837        	bgeu	a8, a3, 40081705 <gz_encode+0xd>
40081701:	020c      	movi.n	a2, 0
40081703:	f01d      	retw.n
40081705:	080c      	movi.n	a8, 0
40081707:	2189      	s32i.n	a8, a1, 8
40081709:	1489      	s32i.n	a8, a4, 4
4008170b:	fe4281        	l32r	a8, 40081014 <run+0xfd4> (88b1f <corpus-0x3ff274e1>)
4008170e:	0489      	s32i.n	a8, a4, 0
40081710:	fe4281        	l32r	a8, 40081018 <run+0xfd8> (ff00 <corpus-0x3ffa0100>)
40081713:	2489      	s32i.n	a8, a4, 8
40081715:	fe4181        	l32r	a8, 4008101c <run+0xfdc> (40081450 <gz_block>)
40081718:	02ad      	mov.n	a10, a2
4008171a:	03bd      	mov.n	a11, a3
4008171c:	04cd      	mov.n	a12, a4
4008171e:	05dd      	mov.n	a13, a5
40081720:	0008e0        	callx8	a8
40081723:	7a7b      	addi.n	a7, a10, 7
40081725:	881c      	movi.n	a8, 24
40081727:	106780        	and	a6, a7, a8
4008172a:	887c      	movi.n	a8, -8
4008172c:	1189      	s32i.n	a8, a1, 4
4008172e:	418570        	srli	a8, a7, 5
40081731:	0189      	s32i.n	a8, a1, 0
40081733:	fe3b81        	l32r	a8, 40081020 <run+0xfe0> (40081034 <gz_crc>)
40081736:	02ad      	mov.n	a10, a2
40081738:	03bd      	mov.n	a11, a3
4008173a:	05cd      	mov.n	a12, a5
4008173c:	2158      	l32i.n	a5, a1, 8
4008173e:	0008e0        	callx8	a8
40081741:	f4c0a0        	extui	a12, a10, 0, 16
40081744:	0188      	l32i.n	a8, a1, 0
40081746:	a0d840        	addx4	a13, a8, a4
40081749:	001656        	bnez	a6, 4008174e <gz_encode+0x56>
4008174c:	0d59      	s32i.n	a5, a13, 0
4008174e:	1188      	l32i.n	a8, a1, 4
40081750:	108780        	and	a8, a7, a8
40081753:	401600        	ssl	a6
40081756:	a19c00        	sll	a9, a12
40081759:	0db8      	l32i.n	a11, a13, 0
4008175b:	209b90        	or	a9, a11, a9
4008175e:	0d99      	s32i.n	a9, a13, 0
40081760:	191c      	movi.n	a9, 17
40081762:	0b2c      	movi.n	a11, 32
40081764:	0a3697        	bltu	a6, a9, 40081772 <gz_encode+0x7a>
40081767:	c0eb60        	sub	a14, a11, a6
4008176a:	400e00        	ssr	a14
4008176d:	91c0c0        	srl	a12, a12
40081770:	1dc9      	s32i.n	a12, a13, 4
40081772:	0c1c      	movi.n	a12, 16
40081774:	400c00        	ssr	a12
40081777:	91a0a0        	srl	a10, a10
4008177a:	10c8d2        	addi	a13, a8, 16
4008177d:	44c0d0        	extui	a12, a13, 0, 5
40081780:	41d5d0        	srli	a13, a13, 5
40081783:	a0dd40        	addx4	a13, a13, a4
40081786:	001c56        	bnez	a12, 4008178b <gz_encode+0x93>
40081789:	0d59      	s32i.n	a5, a13, 0
4008178b:	401c00        	ssl	a12
4008178e:	a1ea00        	sll	a14, a10
40081791:	0df8      	l32i.n	a15, a13, 0
40081793:	20efe0        	or	a14, a15, a14
40081796:	0de9      	s32i.n	a14, a13, 0
40081798:	0a3c97        	bltu	a12, a9, 400817a6 <gz_encode+0xae>
4008179b:	c0cbc0        	sub	a12, a11, a12
4008179e:	400c00        	ssr	a12
400817a1:	91a0a0        	srl	a10, a10
400817a4:	1da9      	s32i.n	a10, a13, 4
400817a6:	20c8c2        	addi	a12, a8, 32
400817a9:	44a0c0        	extui	a10, a12, 0, 5
400817ac:	41c5c0        	srli	a12, a12, 5
400817af:	a0cc40        	addx4	a12, a12, a4
400817b2:	001a56        	bnez	a10, 400817b7 <gz_encode+0xbf>
400817b5:	0c59      	s32i.n	a5, a12, 0
400817b7:	401a00        	ssl	a10
400817ba:	a1d300        	sll	a13, a3
400817bd:	0ce8      	l32i.n	a14, a12, 0
400817bf:	20ded0        	or	a13, a14, a13
400817c2:	0cd9      	s32i.n	a13, a12, 0
400817c4:	0a3a97        	bltu	a10, a9, 400817d2 <gz_encode+0xda>
400817c7:	c0aba0        	sub	a10, a11, a10
400817ca:	400a00        	ssr	a10
400817cd:	91a030        	srl	a10, a3
400817d0:	1ca9      	s32i.n	a10, a12, 4
400817d2:	30c8b2        	addi	a11, a8, 48
400817d5:	44a0b0        	extui	a10, a11, 0, 5
400817d8:	41b5b0        	srli	a11, a11, 5
400817db:	a0bb40        	addx4	a11, a11, a4
400817de:	001a56        	bnez	a10, 400817e3 <gz_encode+0xeb>
400817e1:	0b59      	s32i.n	a5, a11, 0
400817e3:	013a97        	bltu	a10, a9, 400817e8 <gz_encode+0xf0>
400817e6:	1b59      	s32i.n	a5, a11, 4
400817e8:	40c882        	addi	a8, a8, 64
400817eb:	412380        	srli	a2, a8, 3
400817ee:	f01d      	retw.n

400817f0 <gz_unpack>:
400817f0:	008136        	entry	a1, 64
400817f3:	485c      	movi.n	a8, 84
400817f5:	4139      	s32i.n	a3, a1, 16
400817f7:	02b387        	bgeu	a3, a8, 400817fd <gz_unpack+0xd>
400817fa:	008086        	j	40081a00 <gz_unpack+0x210>
400817fd:	090c      	movi.n	a9, 0
400817ff:	385c      	movi.n	a8, 83
40081801:	fe0861        	l32r	a6, 40081024 <run+0xfe4> (3ffb4180 <corpus+0x4180>)
40081804:	1da132        	movi	a3, 0x11d
40081807:	2169      	s32i.n	a6, a1, 8
40081809:	3139      	s32i.n	a3, a1, 12
4008180b:	fe07c1        	l32r	a12, 40081028 <run+0xfe8> (1fffffff <corpus-0x1ffb0001>)
4008180e:	0001c6        	j	40081819 <gz_unpack+0x29>
40081811:	41a8      	l32i.n	a10, a1, 16
40081813:	0238a7        	bltu	a8, a10, 40081819 <gz_unpack+0x29>
40081816:	007986        	j	40081a00 <gz_unpack+0x210>
40081819:	41a380        	srli	a10, a8, 3
4008181c:	a2aa      	add.n	a10, a2, a10
4008181e:	001aa2        	l16ui	a10, a10, 0
40081821:	24b080        	extui	a11, a8, 0, 3
40081824:	400b00        	ssr	a11
40081827:	91a0a0        	srl	a10, a10
4008182a:	84a0a0        	extui	a10, a10, 0, 9
4008182d:	90aa60        	addx2	a10, a10, a6
40081830:	001aa2        	l16ui	a10, a10, 0
40081833:	41bca0        	srli	a11, a10, 12
40081836:	88ba      	add.n	a8, a8, a11
40081838:	84f0a0        	extui	a15, a10, 0, 9
4008183b:	02ff66        	bnei	a15, 0x100, 40081841 <gz_unpack+0x51>
4008183e:	007086        	j	40081a04 <gz_unpack+0x214>
40081841:	02b3f7        	bgeu	a3, a15, 40081847 <gz_unpack+0x57>
40081844:	006e06        	j	40081a00 <gz_unpack+0x210>
40081847:	ffa0e2        	movi	a14, 255
4008184a:	193ef7        	bltu	a14, a15, 40081867 <gz_unpack+0x77>
4008184d:	023957        	bltu	a9, a5, 40081853 <gz_unpack+0x63>
40081850:	006b06        	j	40081a00 <gz_unpack+0x210>
40081853:	10a9c0        	and	a10, a9, a12
40081856:	d4aa      	add.n	a13, a4, a10
40081858:	14a090        	extui	a10, a9, 0, 2
4008185b:	003a56        	bnez	a10, 40081862 <gz_unpack+0x72>
4008185e:	0a0c      	movi.n	a10, 0
40081860:	0da9      	s32i.n	a10, a13, 0
40081862:	004df2        	s8i	a15, a13, 0
40081865:	991b      	addi.n	a9, a9, 1
40081867:	01a1a2        	movi	a10, 0x101
4008186a:	a33fa7        	bltu	a15, a10, 40081811 <gz_unpack+0x21>
4008186d:	ffae72        	movi	a7, 0xfffffeff
40081870:	021f37        	beq	a15, a3, 40081876 <gz_unpack+0x86>
40081873:	002c86        	j	40081929 <gz_unpack+0x139>
40081876:	02a1d2        	movi	a13, 0x102
40081879:	f7aea2        	movi	a10, 0xfffffef7
4008187c:	afaa      	add.n	a10, a15, a10
4008187e:	4b1c      	movi.n	a11, 20
40081880:	08bab7        	bgeu	a10, a11, 4008188c <gz_unpack+0x9c>
40081883:	af7a      	add.n	a10, a15, a7
40081885:	41a2a0        	srli	a10, a10, 2
40081888:	8a8a      	add.n	a8, a10, a8
4008188a:	880b      	addi.n	a8, a8, -1
4008188c:	44a080        	extui	a10, a8, 0, 5
4008188f:	41b580        	srli	a11, a8, 5
40081892:	a07b20        	addx4	a7, a11, a2
40081895:	07b8      	l32i.n	a11, a7, 0
40081897:	400a00        	ssr	a10
4008189a:	91f0b0        	srl	a15, a11
4008189d:	cb1c      	movi.n	a11, 28
4008189f:	0f3ab7        	bltu	a10, a11, 400818b2 <gz_unpack+0xc2>
400818a2:	0b2c      	movi.n	a11, 32
400818a4:	c0aba0        	sub	a10, a11, a10
400818a7:	17b8      	l32i.n	a11, a7, 4
400818a9:	401a00        	ssl	a10
400818ac:	a1ab00        	sll	a10, a11
400818af:	20ffa0        	or	a15, a15, a10
400818b2:	44a0f0        	extui	a10, a15, 0, 5
400818b5:	10aae0        	and	a10, a10, a14
400818b8:	fdd3b1        	l32r	a11, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400818bb:	abaa      	add.n	a10, a11, a10
400818bd:	000aa2        	l8ui	a10, a10, 0
400818c0:	41f3a0        	srli	a15, a10, 3
400818c3:	da1c      	movi.n	a10, 29
400818c5:	02baf7        	bgeu	a10, a15, 400818cb <gz_unpack+0xdb>
400818c8:	004d06        	j	40081a00 <gz_unpack+0x210>
400818cb:	885b      	addi.n	a8, a8, 5
400818cd:	734fb6        	bltui	a15, 4, 40081944 <gz_unpack+0x154>
400818d0:	053d      	mov.n	a3, a5
400818d2:	41a1f0        	srli	a10, a15, 1
400818d5:	ea0b      	addi.n	a14, a10, -1
400818d7:	04a0f0        	extui	a10, a15, 0, 1
400818da:	aa2b      	addi.n	a10, a10, 2
400818dc:	401e00        	ssl	a14
400818df:	a1fa00        	sll	a15, a10
400818e2:	41a580        	srli	a10, a8, 5
400818e5:	a0aa20        	addx4	a10, a10, a2
400818e8:	0a78      	l32i.n	a7, a10, 0
400818ea:	44b080        	extui	a11, a8, 0, 5
400818ed:	400b00        	ssr	a11
400818f0:	917070        	srl	a7, a7
400818f3:	6bea      	add.n	a6, a11, a14
400818f5:	152c      	movi.n	a5, 33
400818f7:	0f3657        	bltu	a6, a5, 4008190a <gz_unpack+0x11a>
400818fa:	062c      	movi.n	a6, 32
400818fc:	c0b6b0        	sub	a11, a6, a11
400818ff:	1aa8      	l32i.n	a10, a10, 4
40081901:	401b00        	ssl	a11
40081904:	a1aa00        	sll	a10, a10
40081907:	2077a0        	or	a7, a7, a10
4008190a:	035d      	mov.n	a5, a3
4008190c:	2168      	l32i.n	a6, a1, 8
4008190e:	88ea      	add.n	a8, a8, a14
40081910:	1a0c      	movi.n	a10, 1
40081912:	401e00        	ssl	a14
40081915:	a1aa00        	sll	a10, a10
40081918:	aa0b      	addi.n	a10, a10, -1
4008191a:	10a7a0        	and	a10, a7, a10
4008191d:	afaa      	add.n	a10, a15, a10
4008191f:	ea1b      	addi.n	a14, a10, 1
40081921:	3138      	l32i.n	a3, a1, 12
40081923:	25b9e7        	bgeu	a9, a14, 4008194c <gz_unpack+0x15c>
40081926:	003586        	j	40081a00 <gz_unpack+0x210>
40081929:	09a1a2        	movi	a10, 0x109
4008192c:	69bfa7        	bgeu	a15, a10, 40081999 <gz_unpack+0x1a9>
4008192f:	02afa2        	movi	a10, -254
40081932:	dfaa      	add.n	a13, a15, a10
40081934:	f7aea2        	movi	a10, 0xfffffef7
40081937:	afaa      	add.n	a10, a15, a10
40081939:	4b1c      	movi.n	a11, 20
4008193b:	023ab7        	bltu	a10, a11, 40081941 <gz_unpack+0x151>
4008193e:	ffd286        	j	4008188c <gz_unpack+0x9c>
40081941:	ffcf86        	j	40081883 <gz_unpack+0x93>
40081944:	ef1b      	addi.n	a14, a15, 1
40081946:	02b9e7        	bgeu	a9, a14, 4008194c <gz_unpack+0x15c>
40081949:	002cc6        	j	40081a00 <gz_unpack+0x210>
4008194c:	c0a590        	sub	a10, a5, a9
4008194f:	02bad7        	bgeu	a10, a13, 40081955 <gz_unpack+0x165>
40081952:	002a86        	j	40081a00 <gz_unpack+0x210>
40081955:	00cd56        	bnez	a13, 40081965 <gz_unpack+0x175>
40081958:	ffad46        	j	40081811 <gz_unpack+0x21>
4008195b:	004fa2        	s8i	a10, a15, 0
4008195e:	dd0b      	addi.n	a13, a13, -1
40081960:	991b      	addi.n	a9, a9, 1
40081962:	eabd16        	beqz	a13, 40081811 <gz_unpack+0x21>
40081965:	10a9c0        	and	a10, a9, a12
40081968:	f4aa      	add.n	a15, a4, a10
4008196a:	c0a9e0        	sub	a10, a9, a14
4008196d:	74aa      	add.n	a7, a4, a10
4008196f:	0007a2        	l8ui	a10, a7, 0
40081972:	14b090        	extui	a11, a9, 0, 2
40081975:	fe2b56        	bnez	a11, 4008195b <gz_unpack+0x16b>
40081978:	0fa9      	s32i.n	a10, a15, 0
4008197a:	4b0c      	movi.n	a11, 4
4008197c:	dbbbd7        	bgeu	a11, a13, 4008195b <gz_unpack+0x16b>
4008197f:	0107a2        	l8ui	a10, a7, 1
40081982:	014fa2        	s8i	a10, a15, 1
40081985:	0207a2        	l8ui	a10, a7, 2
40081988:	024fa2        	s8i	a10, a15, 2
4008198b:	0307a2        	l8ui	a10, a7, 3
4008198e:	034fa2        	s8i	a10, a15, 3
40081991:	fccdd2        	addi	a13, a13, -4
40081994:	994b      	addi.n	a9, a9, 4
40081996:	fff2c6        	j	40081965 <gz_unpack+0x175>
40081999:	1159      	s32i.n	a5, a1, 4
4008199b:	af7a      	add.n	a10, a15, a7
4008199d:	41b2a0        	srli	a11, a10, 2
400819a0:	db0b      	addi.n	a13, a11, -1
400819a2:	14a0a0        	extui	a10, a10, 0, 2
400819a5:	aa4b      	addi.n	a10, a10, 4
400819a7:	401d00        	ssl	a13
400819aa:	a1aa00        	sll	a10, a10
400819ad:	01a9      	s32i.n	a10, a1, 0
400819af:	41a580        	srli	a10, a8, 5
400819b2:	a0aa20        	addx4	a10, a10, a2
400819b5:	0a68      	l32i.n	a6, a10, 0
400819b7:	44b080        	extui	a11, a8, 0, 5
400819ba:	400b00        	ssr	a11
400819bd:	916060        	srl	a6, a6
400819c0:	3bda      	add.n	a3, a11, a13
400819c2:	152c      	movi.n	a5, 33
400819c4:	0f3357        	bltu	a3, a5, 400819d7 <gz_unpack+0x1e7>
400819c7:	052c      	movi.n	a5, 32
400819c9:	c0b5b0        	sub	a11, a5, a11
400819cc:	1aa8      	l32i.n	a10, a10, 4
400819ce:	401b00        	ssl	a11
400819d1:	a1aa00        	sll	a10, a10
400819d4:	2066a0        	or	a6, a6, a10
400819d7:	1a0c      	movi.n	a10, 1
400819d9:	401d00        	ssl	a13
400819dc:	a1aa00        	sll	a10, a10
400819df:	aa0b      	addi.n	a10, a10, -1
400819e1:	10a6a0        	and	a10, a6, a10
400819e4:	01b8      	l32i.n	a11, a1, 0
400819e6:	abaa      	add.n	a10, a11, a10
400819e8:	da3b      	addi.n	a13, a10, 3
400819ea:	1158      	l32i.n	a5, a1, 4
400819ec:	2168      	l32i.n	a6, a1, 8
400819ee:	3138      	l32i.n	a3, a1, 12
400819f0:	f7aea2        	movi	a10, 0xfffffef7
400819f3:	afaa      	add.n	a10, a15, a10
400819f5:	4b1c      	movi.n	a11, 20
400819f7:	02bab7        	bgeu	a10, a11, 400819fd <gz_unpack+0x20d>
400819fa:	ffa146        	j	40081883 <gz_unpack+0x93>
400819fd:	ffa2c6        	j	4008188c <gz_unpack+0x9c>
40081a00:	020c      	movi.n	a2, 0
40081a02:	f01d      	retw.n
40081a04:	0b0c      	movi.n	a11, 0
40081a06:	1a0c      	movi.n	a10, 1
40081a08:	0acd      	mov.n	a12, a10
40081a0a:	011957        	beq	a9, a5, 40081a0f <gz_unpack+0x21f>
40081a0d:	0bcd      	mov.n	a12, a11
40081a0f:	4198      	l32i.n	a9, a1, 16
40081a11:	419390        	srli	a9, a9, 3
40081a14:	887b      	addi.n	a8, a8, 7
40081a16:	418380        	srli	a8, a8, 3
40081a19:	011897        	beq	a8, a9, 40081a1e <gz_unpack+0x22e>
40081a1c:	0bad      	mov.n	a10, a11
40081a1e:	102ca0        	and	a2, a12, a10
40081a21:	f01d      	retw.n
	...

40081a24 <gz_decode>:
40081a24:	004136        	entry	a1, 32
40081a27:	ecc382        	addi	a8, a3, -20
40081a2a:	fd8091        	l32r	a9, 4008102c <run+0xfec> (1fec <corpus-0x3ffae014>)
40081a2d:	02b987        	bgeu	a9, a8, 40081a33 <gz_decode+0xf>
40081a30:	002486        	j	40081ac6 <gz_decode+0xa2>
40081a33:	2288      	l32i.n	a8, a2, 8
40081a35:	091c      	movi.n	a9, 16
40081a37:	400900        	ssr	a9
40081a3a:	918080        	srl	a8, a8
40081a3d:	0298      	l32i.n	a9, a2, 0
40081a3f:	fd75a1        	l32r	a10, 40081014 <run+0xfd4> (88b1f <corpus-0x3ff274e1>)
40081a42:	0219a7        	beq	a9, a10, 40081a48 <gz_decode+0x24>
40081a45:	001f46        	j	40081ac6 <gz_decode+0xa2>
40081a48:	248080        	extui	a8, a8, 0, 3
40081a4b:	773866        	bnei	a8, 3, 40081ac6 <gz_decode+0xa2>
40081a4e:	086c      	movi.n	a8, -32
40081a50:	b08380        	addx8	a8, a3, a8
40081a53:	449080        	extui	a9, a8, 0, 5
40081a56:	418580        	srli	a8, a8, 5
40081a59:	a0a820        	addx4	a10, a8, a2
40081a5c:	0a88      	l32i.n	a8, a10, 0
40081a5e:	400900        	ssr	a9
40081a61:	918080        	srl	a8, a8
40081a64:	c0afb2        	movi	a11, -64
40081a67:	b063b0        	addx8	a6, a3, a11
40081a6a:	131c      	movi.n	a3, 17
40081a6c:	0f3937        	bltu	a9, a3, 40081a7f <gz_decode+0x5b>
40081a6f:	0b2c      	movi.n	a11, 32
40081a71:	c09b90        	sub	a9, a11, a9
40081a74:	1aa8      	l32i.n	a10, a10, 4
40081a76:	401900        	ssl	a9
40081a79:	a19a00        	sll	a9, a10
40081a7c:	208890        	or	a8, a8, a9
40081a7f:	30c692        	addi	a9, a6, 48
40081a82:	41a590        	srli	a10, a9, 5
40081a85:	a0aa20        	addx4	a10, a10, a2
40081a88:	0ac8      	l32i.n	a12, a10, 0
40081a8a:	44b090        	extui	a11, a9, 0, 5
40081a8d:	400b00        	ssr	a11
40081a90:	9190c0        	srl	a9, a12
40081a93:	f47080        	extui	a7, a8, 0, 16
40081a96:	0f3b37        	bltu	a11, a3, 40081aa9 <gz_decode+0x85>
40081a99:	082c      	movi.n	a8, 32
40081a9b:	c088b0        	sub	a8, a8, a11
40081a9e:	1aa8      	l32i.n	a10, a10, 4
40081aa0:	401800        	ssl	a8
40081aa3:	a18a00        	sll	a8, a10
40081aa6:	209980        	or	a9, a9, a8
40081aa9:	fd5981        	l32r	a8, 40081010 <run+0xfd0> (1000 <corpus-0x3ffaf000>)
40081aac:	163877        	bltu	a8, a7, 40081ac6 <gz_decode+0xa2>
40081aaf:	f48090        	extui	a8, a9, 0, 16
40081ab2:	010856        	bnez	a8, 40081ac6 <gz_decode+0xa2>
40081ab5:	fd5e81        	l32r	a8, 40081030 <run+0xff0> (400817f0 <gz_unpack>)
40081ab8:	02ad      	mov.n	a10, a2
40081aba:	06bd      	mov.n	a11, a6
40081abc:	04cd      	mov.n	a12, a4
40081abe:	07dd      	mov.n	a13, a7
40081ac0:	0008e0        	callx8	a8
40081ac3:	003a56        	bnez	a10, 40081aca <gz_decode+0xa6>
40081ac6:	020c      	movi.n	a2, 0
40081ac8:	f01d      	retw.n
40081aca:	418560        	srli	a8, a6, 5
40081acd:	a0a820        	addx4	a10, a8, a2
40081ad0:	0a88      	l32i.n	a8, a10, 0
40081ad2:	44b060        	extui	a11, a6, 0, 5
40081ad5:	400b00        	ssr	a11
40081ad8:	919080        	srl	a9, a8
40081adb:	082c      	movi.n	a8, 32
40081add:	0d3b37        	bltu	a11, a3, 40081aee <gz_decode+0xca>
40081ae0:	c0b8b0        	sub	a11, a8, a11
40081ae3:	1aa8      	l32i.n	a10, a10, 4
40081ae5:	401b00        	ssl	a11
40081ae8:	a1aa00        	sll	a10, a10
40081aeb:	2099a0        	or	a9, a9, a10
40081aee:	10c6b2        	addi	a11, a6, 16
40081af1:	41a5b0        	srli	a10, a11, 5
40081af4:	a0aa20        	addx4	a10, a10, a2
40081af7:	0ac8      	l32i.n	a12, a10, 0
40081af9:	44b0b0        	extui	a11, a11, 0, 5
40081afc:	400b00        	ssr	a11
40081aff:	9120c0        	srl	a2, a12
40081b02:	f46090        	extui	a6, a9, 0, 16
40081b05:	0d3b37        	bltu	a11, a3, 40081b16 <gz_decode+0xf2>
40081b08:	c088b0        	sub	a8, a8, a11
40081b0b:	1a98      	l32i.n	a9, a10, 4
40081b0d:	401800        	ssl	a8
40081b10:	a18900        	sll	a8, a9
40081b13:	202280        	or	a2, a2, a8
40081b16:	fd4281        	l32r	a8, 40081020 <run+0xfe0> (40081034 <gz_crc>)
40081b19:	04ad      	mov.n	a10, a4
40081b1b:	07bd      	mov.n	a11, a7
40081b1d:	05cd      	mov.n	a12, a5
40081b1f:	0008e0        	callx8	a8
40081b22:	f48020        	extui	a8, a2, 0, 16
40081b25:	118800        	slli	a8, a8, 16
40081b28:	208680        	or	a8, a6, a8
40081b2b:	031a87        	beq	a10, a8, 40081b32 <gz_decode+0x10e>
40081b2e:	020c      	movi.n	a2, 0
40081b30:	f01d      	retw.n
40081b32:	120c      	movi.n	a2, 1
40081b34:	f01d      	retw.n
	...

40081b38 <gz_byte>:
40081b38:	004136        	entry	a1, 32
40081b3b:	823a      	add.n	a8, a2, a3
40081b3d:	000822        	l8ui	a2, a8, 0
40081b40:	f01d      	retw.n
	...

40081b44 <gz_put>:
40081b44:	004136        	entry	a1, 32
40081b47:	449030        	extui	a9, a3, 0, 5
40081b4a:	418530        	srli	a8, a3, 5
40081b4d:	a08820        	addx4	a8, a8, a2
40081b50:	003956        	bnez	a9, 40081b57 <gz_put+0x13>
40081b53:	0a0c      	movi.n	a10, 0
40081b55:	08a9      	s32i.n	a10, a8, 0
40081b57:	401900        	ssl	a9
40081b5a:	a1a400        	sll	a10, a4
40081b5d:	08b8      	l32i.n	a11, a8, 0
40081b5f:	20aba0        	or	a10, a11, a10
40081b62:	08a9      	s32i.n	a10, a8, 0
40081b64:	a95a      	add.n	a10, a9, a5
40081b66:	1b2c      	movi.n	a11, 33
40081b68:	0c3ab7        	bltu	a10, a11, 40081b78 <gz_put+0x34>
40081b6b:	0a2c      	movi.n	a10, 32
40081b6d:	c09a90        	sub	a9, a10, a9
40081b70:	400900        	ssr	a9
40081b73:	919040        	srl	a9, a4
40081b76:	1899      	s32i.n	a9, a8, 4
40081b78:	235a      	add.n	a2, a3, a5
40081b7a:	f01d      	retw.n

40081b7c <gz_match>:
40081b7c:	004136        	entry	a1, 32
40081b7f:	25b357        	bgeu	a3, a5, 40081ba8 <gz_match+0x2c>
40081b82:	924a      	add.n	a9, a2, a4
40081b84:	a23a      	add.n	a10, a2, a3
40081b86:	180c      	movi.n	a8, 1
40081b88:	01a1b2        	movi	a11, 0x101
40081b8b:	082d      	mov.n	a2, a8
40081b8d:	820b      	addi.n	a8, a2, -1
40081b8f:	c98a      	add.n	a12, a9, a8
40081b91:	000cc2        	l8ui	a12, a12, 0
40081b94:	da8a      	add.n	a13, a10, a8
40081b96:	000dd2        	l8ui	a13, a13, 0
40081b99:	0f9dc7        	bne	a13, a12, 40081bac <gz_match+0x30>
40081b9c:	063b27        	bltu	a11, a2, 40081ba6 <gz_match+0x2a>
40081b9f:	c32a      	add.n	a12, a3, a2
40081ba1:	821b      	addi.n	a8, a2, 1
40081ba3:	e43c57        	bltu	a12, a5, 40081b8b <gz_match+0xf>
40081ba6:	f01d      	retw.n
40081ba8:	020c      	movi.n	a2, 0
40081baa:	f01d      	retw.n
40081bac:	082d      	mov.n	a2, a8
40081bae:	f01d      	retw.n

40081bb0 <gz_get>:
40081bb0:	004136        	entry	a1, 32
40081bb3:	418530        	srli	a8, a3, 5
40081bb6:	a09820        	addx4	a9, a8, a2
40081bb9:	0988      	l32i.n	a8, a9, 0
40081bbb:	44a030        	extui	a10, a3, 0, 5
40081bbe:	400a00        	ssr	a10
40081bc1:	918080        	srl	a8, a8
40081bc4:	ba4a      	add.n	a11, a10, a4
40081bc6:	1c2c      	movi.n	a12, 33
40081bc8:	0f3bc7        	bltu	a11, a12, 40081bdb <gz_get+0x2b>
40081bcb:	0b2c      	movi.n	a11, 32
40081bcd:	c0aba0        	sub	a10, a11, a10
40081bd0:	1998      	l32i.n	a9, a9, 4
40081bd2:	401a00        	ssl	a10
40081bd5:	a19900        	sll	a9, a9
40081bd8:	208890        	or	a8, a8, a9
40081bdb:	190c      	movi.n	a9, 1
40081bdd:	401400        	ssl	a4
40081be0:	a19900        	sll	a9, a9
40081be3:	990b      	addi.n	a9, a9, -1
40081be5:	102890        	and	a2, a8, a9
40081be8:	f01d      	retw.n
	...

40081bec <gz_read_length>:
40081bec:	004136        	entry	a1, 32
40081bef:	1da182        	movi	a8, 0x11d
40081bf2:	049487        	bne	a4, a8, 40081bfa <gz_read_length+0xe>
40081bf5:	02a122        	movi	a2, 0x102
40081bf8:	f01d      	retw.n
40081bfa:	09a182        	movi	a8, 0x109
40081bfd:	06b487        	bgeu	a4, a8, 40081c07 <gz_read_length+0x1b>
40081c00:	02af82        	movi	a8, -254
40081c03:	248a      	add.n	a2, a4, a8
40081c05:	f01d      	retw.n
40081c07:	ffae82        	movi	a8, 0xfffffeff
40081c0a:	948a      	add.n	a9, a4, a8
40081c0c:	418290        	srli	a8, a9, 2
40081c0f:	880b      	addi.n	a8, a8, -1
40081c11:	149090        	extui	a9, a9, 0, 2
40081c14:	994b      	addi.n	a9, a9, 4
40081c16:	401800        	ssl	a8
40081c19:	a19900        	sll	a9, a9
40081c1c:	41a530        	srli	a10, a3, 5
40081c1f:	a0ba20        	addx4	a11, a10, a2
40081c22:	0ba8      	l32i.n	a10, a11, 0
40081c24:	44c030        	extui	a12, a3, 0, 5
40081c27:	400c00        	ssr	a12
40081c2a:	91a0a0        	srl	a10, a10
40081c2d:	dc8a      	add.n	a13, a12, a8
40081c2f:	1e2c      	movi.n	a14, 33
40081c31:	0f3de7        	bltu	a13, a14, 40081c44 <gz_read_length+0x58>
40081c34:	0d2c      	movi.n	a13, 32
40081c36:	c0cdc0        	sub	a12, a13, a12
40081c39:	1bb8      	l32i.n	a11, a11, 4
40081c3b:	401c00        	ssl	a12
40081c3e:	a1bb00        	sll	a11, a11
40081c41:	20aab0        	or	a10, a10, a11
40081c44:	1b0c      	movi.n	a11, 1
40081c46:	401800        	ssl	a8
40081c49:	a18b00        	sll	a8, a11
40081c4c:	880b      	addi.n	a8, a8, -1
40081c4e:	108a80        	and	a8, a10, a8
40081c51:	898a      	add.n	a8, a9, a8
40081c53:	283b      	addi.n	a2, a8, 3
40081c55:	f01d      	retw.n
