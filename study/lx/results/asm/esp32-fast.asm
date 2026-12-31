
build/lx/esp32-fast.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40080000 <_start-0x8>:
40080000:	0004000f 	
40080004:	3ffef000 	

40080008 <_start>:
40080008:	fffe21        	l32r	a2, 40080000 <scratch+0xbeebc> (4000f <corpus-0x3ff6fff1>)
4008000b:	13e620        	wsr.ps	a2
4008000e:	002010        	rsync
40080011:	fffc11        	l32r	a1, 40080004 <scratch+0xbeec0> (3ffef000 <scratch+0x2debc>)
40080014:	0002a5        	call8	40080040 <run>
40080017:	007000        	waiti	0
4008001a:	ffff06        	j	4008001a <_start+0x12>
4008001d:	00          	.byte	00
4008001e:	00          	.byte	00
4008001f:	00          	.byte	00
40080020:	3ffb0000 	
40080024:	3ffb5124 	
40080028:	3ffc1144 	
4008002c:	00001000 	
40080030:	00002008 	
40080034:	00003008 	
40080038:	3ffb5120 	
4008003c:	00001234 	

40080040 <run>:
40080040:	004136        	entry	a1, 32
40080043:	fff761        	l32r	a6, 40080020 <_start+0x18> (3ffb0000 <corpus>)
40080046:	fff771        	l32r	a7, 40080024 <_start+0x1c> (3ffb5124 <output>)
40080049:	fff721        	l32r	a2, 40080028 <_start+0x20> (3ffc1144 <scratch>)
4008004c:	fff931        	l32r	a3, 40080030 <_start+0x28> (2008 <corpus-0x3ffadff8>)
4008004f:	fff941        	l32r	a4, 40080034 <_start+0x2c> (3008 <corpus-0x3ffacff8>)
40080052:	578b      	addi.n	a5, a7, 8
40080054:	fff5d1        	l32r	a13, 40080028 <_start+0x20> (3ffc1144 <scratch>)
40080057:	fff5b1        	l32r	a11, 4008002c <_start+0x24> (1000 <corpus-0x3ffaf000>)
4008005a:	05cd      	mov.n	a12, a5
4008005c:	06ad      	mov.n	a10, a6
4008005e:	0162a5        	call8	40081688 <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc1144 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	0190e5        	call8	4008197c <gz_decode>
40080070:	17a9      	s32i.n	a10, a7, 4
40080072:	774a      	add.n	a7, a7, a4
40080074:	10d662        	addmi	a6, a6, 0x1000
40080077:	d79727        	bne	a7, a2, 40080052 <run+0x12>
4008007a:	ffef81        	l32r	a8, 40080038 <_start+0x30> (3ffb5120 <finished>)
4008007d:	ffef91        	l32r	a9, 4008003c <_start+0x34> (1234 <corpus-0x3ffaedcc>)
40080080:	0020c0        	memw
40080083:	0899      	s32i.n	a9, a8, 0
40080085:	f01d      	retw.n
	...

Disassembly of section .codec:

40081000 <gz_crc-0x4c>:
40081000:	fb4100        	f64addc	a0, a1, 2, 0
40081003:	3f          	.byte	0x3f
40081004:	fb4920        	f64addc	a2, a9, 2, 0
40081007:	3f          	.byte	0x3f
40081008:	fb4520        	f64addc	a2, a5, 2, 0
4008100b:	3f          	.byte	0x3f
4008100c:	fb4120        	f64addc	a2, a1, 2, 0
4008100f:	3f          	.byte	0x3f
40081010:	fb4000        	f64addc	a0, a0, 2, 0
40081013:	3f          	.byte	0x3f
40081014:	081174        	lsi	f7, a1, 32
40081017:	000040        	lsi	f4, a0, 0
4008101a:	000003        	lsi	f0, a0, 0
4008101d:	000010        	lsi	f1, a0, 0
40081020:	1f          	.byte	0x1f
40081021:	088b      	addi.n	a0, a8, 8
40081023:	ff0000        	f64cmph	a0, a0, a0, 15
40081026:	f80000        	lsi	f0, a0, 0x3e0
40081029:	400813        	lsi	f1, a8, 0x100
4008102c:	104c      	movi.n	a0, 65
4008102e:	4008      	l32i.n	a0, a0, 16
40081030:	1a28      	l32i.n	a2, a10, 4
40081032:	4008      	l32i.n	a0, a0, 16
40081034:	fb4d20        	f64addc	a2, a13, 2, 0
40081037:	3f          	.byte	0x3f
40081038:	ff          	.byte	0xff
40081039:	ff          	.byte	0xff
4008103a:	ff          	.byte	0xff
4008103b:	0f          	.byte	0xf
4008103c:	ff          	.byte	0xff
4008103d:	ff          	.byte	0xff
4008103e:	ff          	.byte	0xff
4008103f:	1f          	.byte	0x1f
40081040:	1fec      	bnez.n	a15, 40081065 <gz_crc+0x19>
40081042:	940000        	extui	a0, a0, 0, 10
40081045:	081a      	add.n	a0, a8, a1
40081047:	170040        	lsi	f4, a0, 92
4008104a:	4008      	l32i.n	a0, a0, 16

4008104c <gz_crc>:
4008104c:	004136        	entry	a1, 32
4008104f:	ffec81        	l32r	a8, 40081000 <run+0xfc0> (3ffb4100 <corpus+0x4100>)
40081052:	1a0c      	movi.n	a10, 1
40081054:	0b0c      	movi.n	a11, 0
40081056:	04b9      	s32i.n	a11, a4, 0
40081058:	944b      	addi.n	a9, a4, 4
4008105a:	000086        	j	40081060 <gz_crc+0x14>
4008105d:	0020f0        	nop
40081060:	08b8      	l32i.n	a11, a8, 0
40081062:	04cd      	mov.n	a12, a4
40081064:	884b      	addi.n	a8, a8, 4
40081066:	0a8a76        	loop	a10, 40081074 <gz_crc+0x28>
40081069:	0cd8      	l32i.n	a13, a12, 0
4008106b:	cc4b      	addi.n	a12, a12, 4
4008106d:	30ddb0        	xor	a13, a13, a11
40081070:	09d9      	s32i.n	a13, a9, 0
40081072:	994b      	addi.n	a9, a9, 4
40081074:	aaaa      	add.n	a10, a10, a10
40081076:	e6fa66        	bnei	a10, 0x100, 40081060 <gz_crc+0x14>
40081079:	f87c      	movi.n	a8, -1
4008107b:	08ad      	mov.n	a10, a8
4008107d:	0b5316        	beqz	a3, 40081136 <gz_crc+0xea>
40081080:	5823b6        	bltui	a3, 2, 400810dc <gz_crc+0x90>
40081083:	5c93b6        	bltui	a3, 10, 400810e3 <gz_crc+0x97>
40081086:	f7c392        	addi	a9, a3, -9
40081089:	997b      	addi.n	a9, a9, 7
4008108b:	8a7c      	movi.n	a10, -8
4008108d:	1099a0        	and	a9, a9, a10
40081090:	41b290        	srli	a11, a9, 2
40081093:	fa7c      	movi.n	a10, -1
40081095:	ffdbc1        	l32r	a12, 40081004 <run+0xfc4> (3ffb4920 <corpus+0x4920>)
40081098:	ffdcd1        	l32r	a13, 40081008 <run+0xfc8> (3ffb4520 <corpus+0x4520>)
4008109b:	ffdce1        	l32r	a14, 4008100c <run+0xfcc> (3ffb4120 <corpus+0x4120>)
4008109e:	000086        	j	400810a4 <gz_crc+0x58>
400810a1:	0020f0        	nop
400810a4:	02fd      	mov.n	a15, a2
400810a6:	2f8b76        	loop	a11, 400810d9 <gz_crc+0x8d>
400810a9:	0f78      	l32i.n	a7, a15, 0
400810ab:	ff4b      	addi.n	a15, a15, 4
400810ad:	30aa70        	xor	a10, a10, a7
400810b0:	7470a0        	extui	a7, a10, 0, 8
400810b3:	a077c0        	addx4	a7, a7, a12
400810b6:	0778      	l32i.n	a7, a7, 0
400810b8:	7468a0        	extui	a6, a10, 8, 8
400810bb:	a066d0        	addx4	a6, a6, a13
400810be:	0668      	l32i.n	a6, a6, 0
400810c0:	7550a0        	extui	a5, a10, 16, 8
400810c3:	a055e0        	addx4	a5, a5, a14
400810c6:	0558      	l32i.n	a5, a5, 0
400810c8:	307760        	xor	a7, a7, a6
400810cb:	75a8a0        	extui	a10, a10, 24, 8
400810ce:	a0aa40        	addx4	a10, a10, a4
400810d1:	0aa8      	l32i.n	a10, a10, 0
400810d3:	307750        	xor	a7, a7, a5
400810d6:	30aa70        	xor	a10, a10, a7
400810d9:	000286        	j	400810e7 <gz_crc+0x9b>
400810dc:	090c      	movi.n	a9, 0
400810de:	fa7c      	movi.n	a10, -1
400810e0:	000dc6        	j	4008111b <gz_crc+0xcf>
400810e3:	090c      	movi.n	a9, 0
400810e5:	fa7c      	movi.n	a10, -1
400810e7:	b30b      	addi.n	a11, a3, -1
400810e9:	c29a      	add.n	a12, a2, a9
400810eb:	000cd2        	l8ui	a13, a12, 0
400810ee:	30dad0        	xor	a13, a10, a13
400810f1:	74d0d0        	extui	a13, a13, 0, 8
400810f4:	a0dd40        	addx4	a13, a13, a4
400810f7:	0dd8      	l32i.n	a13, a13, 0
400810f9:	41a8a0        	srli	a10, a10, 8
400810fc:	30aad0        	xor	a10, a10, a13
400810ff:	010cc2        	l8ui	a12, a12, 1
40081102:	30cac0        	xor	a12, a10, a12
40081105:	74c0c0        	extui	a12, a12, 0, 8
40081108:	a0cc40        	addx4	a12, a12, a4
4008110b:	0cc8      	l32i.n	a12, a12, 0
4008110d:	41a8a0        	srli	a10, a10, 8
40081110:	30aac0        	xor	a10, a10, a12
40081113:	992b      	addi.n	a9, a9, 2
40081115:	d039b7        	bltu	a9, a11, 400810e9 <gz_crc+0x9d>
40081118:	1ab937        	bgeu	a9, a3, 40081136 <gz_crc+0xea>
4008111b:	b29a      	add.n	a11, a2, a9
4008111d:	000bb2        	l8ui	a11, a11, 0
40081120:	30bab0        	xor	a11, a10, a11
40081123:	74b0b0        	extui	a11, a11, 0, 8
40081126:	a0bb40        	addx4	a11, a11, a4
40081129:	0bb8      	l32i.n	a11, a11, 0
4008112b:	41a8a0        	srli	a10, a10, 8
4008112e:	30aba0        	xor	a10, a11, a10
40081131:	991b      	addi.n	a9, a9, 1
40081133:	e43937        	bltu	a9, a3, 4008111b <gz_crc+0xcf>
40081136:	302a80        	xor	a2, a10, a8
40081139:	f01d      	retw.n
	...

4008113c <gz_rev>:
4008113c:	004136        	entry	a1, 32
4008113f:	ffa082        	movi	a8, 255
40081142:	109280        	and	a9, a2, a8
40081145:	ffb2a1        	l32r	a10, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081148:	9a9a      	add.n	a9, a10, a9
4008114a:	000992        	l8ui	a9, a9, 0
4008114d:	019980        	slli	a9, a9, 24
40081150:	41b820        	srli	a11, a2, 8
40081153:	108b80        	and	a8, a11, a8
40081156:	8a8a      	add.n	a8, a10, a8
40081158:	000882        	l8ui	a8, a8, 0
4008115b:	118800        	slli	a8, a8, 16
4008115e:	208980        	or	a8, a9, a8
40081161:	091c      	movi.n	a9, 16
40081163:	400900        	ssr	a9
40081166:	918080        	srl	a8, a8
40081169:	c09930        	sub	a9, a9, a3
4008116c:	400900        	ssr	a9
4008116f:	912080        	srl	a2, a8
40081172:	f01d      	retw.n

40081174 <gz_symbol>:
40081174:	004136        	entry	a1, 32
40081177:	90a082        	movi	a8, 144
4008117a:	34b487        	bgeu	a4, a8, 400811b2 <gz_symbol+0x3e>
4008117d:	ffa481        	l32r	a8, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081180:	848a      	add.n	a8, a4, a8
40081182:	300882        	l8ui	a8, a8, 48
40081185:	419530        	srli	a9, a3, 5
40081188:	a09920        	addx4	a9, a9, a2
4008118b:	44a030        	extui	a10, a3, 0, 5
4008118e:	01aa16        	beqz	a10, 400811ac <gz_symbol+0x38>
40081191:	09b8      	l32i.n	a11, a9, 0
40081193:	401a00        	ssl	a10
40081196:	a1c800        	sll	a12, a8
40081199:	20bbc0        	or	a11, a11, a12
4008119c:	09b9      	s32i.n	a11, a9, 0
4008119e:	e7caa2        	addi	a10, a10, -25
400811a1:	009a96        	bltz	a10, 400811ae <gz_symbol+0x3a>
400811a4:	91c080        	srl	a12, a8
400811a7:	19c9      	s32i.n	a12, a9, 4
400811a9:	000046        	j	400811ae <gz_symbol+0x3a>
400811ac:	0989      	s32i.n	a8, a9, 0
400811ae:	238b      	addi.n	a2, a3, 8
400811b0:	f01d      	retw.n
400811b2:	3cf4f6        	bgeui	a4, 0x100, 400811f2 <gz_symbol+0x7e>
400811b5:	ff9681        	l32r	a8, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400811b8:	848a      	add.n	a8, a4, a8
400811ba:	000882        	l8ui	a8, a8, 0
400811bd:	1188f0        	slli	a8, a8, 1
400811c0:	190c      	movi.n	a9, 1
400811c2:	208890        	or	a8, a8, a9
400811c5:	419530        	srli	a9, a3, 5
400811c8:	a09920        	addx4	a9, a9, a2
400811cb:	44a030        	extui	a10, a3, 0, 5
400811ce:	01aa16        	beqz	a10, 400811ec <gz_symbol+0x78>
400811d1:	09b8      	l32i.n	a11, a9, 0
400811d3:	401a00        	ssl	a10
400811d6:	a1c800        	sll	a12, a8
400811d9:	20bbc0        	or	a11, a11, a12
400811dc:	09b9      	s32i.n	a11, a9, 0
400811de:	e8caa2        	addi	a10, a10, -24
400811e1:	009a96        	bltz	a10, 400811ee <gz_symbol+0x7a>
400811e4:	91c080        	srl	a12, a8
400811e7:	19c9      	s32i.n	a12, a9, 4
400811e9:	000046        	j	400811ee <gz_symbol+0x7a>
400811ec:	0989      	s32i.n	a8, a9, 0
400811ee:	239b      	addi.n	a2, a3, 9
400811f0:	f01d      	retw.n
400811f2:	18a182        	movi	a8, 0x118
400811f5:	40b487        	bgeu	a4, a8, 40081239 <gz_symbol+0xc5>
400811f8:	ffd482        	addmi	a8, a4, 0xffffff00
400811fb:	ffa092        	movi	a9, 255
400811fe:	108890        	and	a8, a8, a9
40081201:	ff8391        	l32r	a9, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081204:	898a      	add.n	a8, a9, a8
40081206:	000882        	l8ui	a8, a8, 0
40081209:	418180        	srli	a8, a8, 1
4008120c:	419530        	srli	a9, a3, 5
4008120f:	a09920        	addx4	a9, a9, a2
40081212:	44a030        	extui	a10, a3, 0, 5
40081215:	01aa16        	beqz	a10, 40081233 <gz_symbol+0xbf>
40081218:	09b8      	l32i.n	a11, a9, 0
4008121a:	401a00        	ssl	a10
4008121d:	a1c800        	sll	a12, a8
40081220:	20bbc0        	or	a11, a11, a12
40081223:	09b9      	s32i.n	a11, a9, 0
40081225:	e6caa2        	addi	a10, a10, -26
40081228:	009a96        	bltz	a10, 40081235 <gz_symbol+0xc1>
4008122b:	91c080        	srl	a12, a8
4008122e:	19c9      	s32i.n	a12, a9, 4
40081230:	000046        	j	40081235 <gz_symbol+0xc1>
40081233:	0989      	s32i.n	a8, a9, 0
40081235:	237b      	addi.n	a2, a3, 7
40081237:	f01d      	retw.n
40081239:	a8c482        	addi	a8, a4, -88
4008123c:	ffa092        	movi	a9, 255
4008123f:	108890        	and	a8, a8, a9
40081242:	ff7391        	l32r	a9, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081245:	898a      	add.n	a8, a9, a8
40081247:	000882        	l8ui	a8, a8, 0
4008124a:	419530        	srli	a9, a3, 5
4008124d:	a09920        	addx4	a9, a9, a2
40081250:	44a030        	extui	a10, a3, 0, 5
40081253:	01aa16        	beqz	a10, 40081271 <gz_symbol+0xfd>
40081256:	09b8      	l32i.n	a11, a9, 0
40081258:	401a00        	ssl	a10
4008125b:	a1c800        	sll	a12, a8
4008125e:	20bbc0        	or	a11, a11, a12
40081261:	09b9      	s32i.n	a11, a9, 0
40081263:	e7caa2        	addi	a10, a10, -25
40081266:	009a96        	bltz	a10, 40081273 <gz_symbol+0xff>
40081269:	91c080        	srl	a12, a8
4008126c:	19c9      	s32i.n	a12, a9, 4
4008126e:	000046        	j	40081273 <gz_symbol+0xff>
40081271:	0989      	s32i.n	a8, a9, 0
40081273:	238b      	addi.n	a2, a3, 8
40081275:	f01d      	retw.n
	...

40081278 <gz_length>:
40081278:	004136        	entry	a1, 32
4008127b:	02a182        	movi	a8, 0x102
4008127e:	059487        	bne	a4, a8, 40081287 <gz_length+0xf>
40081281:	1da1c2        	movi	a12, 0x11d
40081284:	000286        	j	40081292 <gz_length+0x1a>
40081287:	fdc462        	addi	a6, a4, -3
4008128a:	1286f6        	bgeui	a6, 8, 400812a0 <gz_length+0x28>
4008128d:	fea082        	movi	a8, 254
40081290:	c48a      	add.n	a12, a4, a8
40081292:	ff6081        	l32r	a8, 40081014 <run+0xfd4> (40081174 <gz_symbol>)
40081295:	02ad      	mov.n	a10, a2
40081297:	03bd      	mov.n	a11, a3
40081299:	0008e0        	callx8	a8
4008129c:	0a2d      	mov.n	a2, a10
4008129e:	f01d      	retw.n
400812a0:	418160        	srli	a8, a6, 1
400812a3:	150c      	movi.n	a5, 1
400812a5:	057d      	mov.n	a7, a5
400812a7:	0c88b6        	bltui	a8, 8, 400812b7 <gz_length+0x3f>
400812aa:	081c      	movi.n	a8, 16
400812ac:	208680        	or	a8, a6, a8
400812af:	40f880        	nsau	a8, a8
400812b2:	d91c      	movi.n	a9, 29
400812b4:	c07980        	sub	a7, a9, a8
400812b7:	400700        	ssr	a7
400812ba:	918060        	srl	a8, a6
400812bd:	a08780        	addx4	a8, a7, a8
400812c0:	01a192        	movi	a9, 0x101
400812c3:	c89a      	add.n	a12, a8, a9
400812c5:	ff5381        	l32r	a8, 40081014 <run+0xfd4> (40081174 <gz_symbol>)
400812c8:	02ad      	mov.n	a10, a2
400812ca:	03bd      	mov.n	a11, a3
400812cc:	0008e0        	callx8	a8
400812cf:	401700        	ssl	a7
400812d2:	a18500        	sll	a8, a5
400812d5:	880b      	addi.n	a8, a8, -1
400812d7:	108680        	and	a8, a6, a8
400812da:	44b0a0        	extui	a11, a10, 0, 5
400812dd:	4195a0        	srli	a9, a10, 5
400812e0:	a09920        	addx4	a9, a9, a2
400812e3:	003b56        	bnez	a11, 400812ea <gz_length+0x72>
400812e6:	0c0c      	movi.n	a12, 0
400812e8:	09c9      	s32i.n	a12, a9, 0
400812ea:	401b00        	ssl	a11
400812ed:	a1c800        	sll	a12, a8
400812f0:	09d8      	l32i.n	a13, a9, 0
400812f2:	20cdc0        	or	a12, a13, a12
400812f5:	09c9      	s32i.n	a12, a9, 0
400812f7:	cb7a      	add.n	a12, a11, a7
400812f9:	1d2c      	movi.n	a13, 33
400812fb:	0c3cd7        	bltu	a12, a13, 4008130b <gz_length+0x93>
400812fe:	0c2c      	movi.n	a12, 32
40081300:	c0bcb0        	sub	a11, a12, a11
40081303:	400b00        	ssr	a11
40081306:	918080        	srl	a8, a8
40081309:	1989      	s32i.n	a8, a9, 4
4008130b:	2a7a      	add.n	a2, a10, a7
4008130d:	f01d      	retw.n
	...

40081310 <gz_distance>:
40081310:	004136        	entry	a1, 32
40081313:	940b      	addi.n	a9, a4, -1
40081315:	3d49f6        	bgeui	a9, 4, 40081356 <gz_distance+0x46>
40081318:	ffa082        	movi	a8, 255
4008131b:	108980        	and	a8, a9, a8
4008131e:	ff3c91        	l32r	a9, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081321:	898a      	add.n	a8, a9, a8
40081323:	000882        	l8ui	a8, a8, 0
40081326:	418380        	srli	a8, a8, 3
40081329:	419530        	srli	a9, a3, 5
4008132c:	a09920        	addx4	a9, a9, a2
4008132f:	44a030        	extui	a10, a3, 0, 5
40081332:	01aa16        	beqz	a10, 40081350 <gz_distance+0x40>
40081335:	09b8      	l32i.n	a11, a9, 0
40081337:	401a00        	ssl	a10
4008133a:	a1c800        	sll	a12, a8
4008133d:	20bbc0        	or	a11, a11, a12
40081340:	09b9      	s32i.n	a11, a9, 0
40081342:	e4caa2        	addi	a10, a10, -28
40081345:	009a96        	bltz	a10, 40081352 <gz_distance+0x42>
40081348:	91c080        	srl	a12, a8
4008134b:	19c9      	s32i.n	a12, a9, 4
4008134d:	000046        	j	40081352 <gz_distance+0x42>
40081350:	0989      	s32i.n	a8, a9, 0
40081352:	235b      	addi.n	a2, a3, 5
40081354:	f01d      	retw.n
40081356:	418190        	srli	a8, a9, 1
40081359:	0f48b6        	bltui	a8, 4, 4008136c <gz_distance+0x5c>
4008135c:	880c      	movi.n	a8, 8
4008135e:	208980        	or	a8, a9, a8
40081361:	40f880        	nsau	a8, a8
40081364:	ea1c      	movi.n	a10, 30
40081366:	c08a80        	sub	a8, a10, a8
40081369:	000046        	j	4008136e <gz_distance+0x5e>
4008136c:	180c      	movi.n	a8, 1
4008136e:	400800        	ssr	a8
40081371:	91a090        	srl	a10, a9
40081374:	90a8a0        	addx2	a10, a8, a10
40081377:	ffa0b2        	movi	a11, 255
4008137a:	10aab0        	and	a10, a10, a11
4008137d:	ff24b1        	l32r	a11, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
40081380:	abaa      	add.n	a10, a11, a10
40081382:	000aa2        	l8ui	a10, a10, 0
40081385:	41c3a0        	srli	a12, a10, 3
40081388:	44d030        	extui	a13, a3, 0, 5
4008138b:	41a530        	srli	a10, a3, 5
4008138e:	a0ea20        	addx4	a14, a10, a2
40081391:	0b0c      	movi.n	a11, 0
40081393:	001d56        	bnez	a13, 40081398 <gz_distance+0x88>
40081396:	0eb9      	s32i.n	a11, a14, 0
40081398:	401d00        	ssl	a13
4008139b:	a1ac00        	sll	a10, a12
4008139e:	0ef8      	l32i.n	a15, a14, 0
400813a0:	20afa0        	or	a10, a15, a10
400813a3:	0ea9      	s32i.n	a10, a14, 0
400813a5:	cf1c      	movi.n	a15, 28
400813a7:	0a2c      	movi.n	a10, 32
400813a9:	0a3df7        	bltu	a13, a15, 400813b7 <gz_distance+0xa7>
400813ac:	c0dad0        	sub	a13, a10, a13
400813af:	400d00        	ssr	a13
400813b2:	91c0c0        	srl	a12, a12
400813b5:	1ec9      	s32i.n	a12, a14, 4
400813b7:	1c0c      	movi.n	a12, 1
400813b9:	401800        	ssl	a8
400813bc:	a1cc00        	sll	a12, a12
400813bf:	cc0b      	addi.n	a12, a12, -1
400813c1:	10c9c0        	and	a12, a9, a12
400813c4:	935b      	addi.n	a9, a3, 5
400813c6:	44e090        	extui	a14, a9, 0, 5
400813c9:	41d590        	srli	a13, a9, 5
400813cc:	a0dd20        	addx4	a13, a13, a2
400813cf:	001e56        	bnez	a14, 400813d4 <gz_distance+0xc4>
400813d2:	0db9      	s32i.n	a11, a13, 0
400813d4:	401e00        	ssl	a14
400813d7:	a1bc00        	sll	a11, a12
400813da:	0df8      	l32i.n	a15, a13, 0
400813dc:	20bfb0        	or	a11, a15, a11
400813df:	0db9      	s32i.n	a11, a13, 0
400813e1:	be8a      	add.n	a11, a14, a8
400813e3:	1f2c      	movi.n	a15, 33
400813e5:	0a3bf7        	bltu	a11, a15, 400813f3 <gz_distance+0xe3>
400813e8:	c0aae0        	sub	a10, a10, a14
400813eb:	400a00        	ssr	a10
400813ee:	91a0c0        	srl	a10, a12
400813f1:	1da9      	s32i.n	a10, a13, 4
400813f3:	298a      	add.n	a2, a9, a8
400813f5:	f01d      	retw.n
	...

400813f8 <gz_block>:
400813f8:	008136        	entry	a1, 64
400813fb:	00a182        	movi	a8, 0x100
400813fe:	059d      	mov.n	a9, a5
40081400:	000006        	j	40081404 <gz_block+0xc>
40081404:	0a0c      	movi.n	a10, 0
40081406:	0a8876        	loop	a8, 40081414 <gz_block+0x1c>
40081409:	09a9      	s32i.n	a10, a9, 0
4008140b:	19a9      	s32i.n	a10, a9, 4
4008140d:	29a9      	s32i.n	a10, a9, 8
4008140f:	39a9      	s32i.n	a10, a9, 12
40081411:	10c992        	addi	a9, a9, 16
40081414:	2488      	l32i.n	a8, a4, 8
40081416:	ff0091        	l32r	a9, 40081018 <run+0xfd8> (30000 <corpus-0x3ff80000>)
40081419:	208890        	or	a8, a8, a9
4008141c:	2489      	s32i.n	a8, a4, 8
4008141e:	fefd81        	l32r	a8, 40081014 <run+0xfd4> (40081174 <gz_symbol>)
40081421:	7189      	s32i.n	a8, a1, 28
40081423:	3b5c      	movi.n	a11, 83
40081425:	250316        	beqz	a3, 40081679 <gz_block+0x281>
40081428:	060c      	movi.n	a6, 0
4008142a:	fba082        	movi	a8, 251
4008142d:	6189      	s32i.n	a8, a1, 24
4008142f:	f81c      	movi.n	a8, 31
40081431:	5189      	s32i.n	a8, a1, 20
40081433:	0004c6        	j	4008144a <gz_block+0x52>
40081436:	661b      	addi.n	a6, a6, 1
40081438:	0008c2        	l8ui	a12, a8, 0
4008143b:	04ad      	mov.n	a10, a4
4008143d:	7188      	l32i.n	a8, a1, 28
4008143f:	0008e0        	callx8	a8
40081442:	0abd      	mov.n	a11, a10
40081444:	023637        	bltu	a6, a3, 4008144a <gz_block+0x52>
40081447:	008b86        	j	40081679 <gz_block+0x281>
4008144a:	962b      	addi.n	a9, a6, 2
4008144c:	826a      	add.n	a8, a2, a6
4008144e:	e4b937        	bgeu	a9, a3, 40081436 <gz_block+0x3e>
40081451:	000892        	l8ui	a9, a8, 0
40081454:	61a8      	l32i.n	a10, a1, 24
40081456:	8299a0        	mull	a9, a9, a10
40081459:	0208a2        	l8ui	a10, a8, 2
4008145c:	99aa      	add.n	a9, a9, a10
4008145e:	0108a2        	l8ui	a10, a8, 1
40081461:	51c8      	l32i.n	a12, a1, 20
40081463:	82aac0        	mull	a10, a10, a12
40081466:	99aa      	add.n	a9, a9, a10
40081468:	949090        	extui	a9, a9, 0, 10
4008146b:	a0a950        	addx4	a10, a9, a5
4008146e:	0a78      	l32i.n	a7, a10, 0
40081470:	961b      	addi.n	a9, a6, 1
40081472:	0a99      	s32i.n	a9, a10, 0
40081474:	fbe716        	beqz	a7, 40081436 <gz_block+0x3e>
40081477:	a72a      	add.n	a10, a7, a2
40081479:	aa0b      	addi.n	a10, a10, -1
4008147b:	0008c2        	l8ui	a12, a8, 0
4008147e:	000ad2        	l8ui	a13, a10, 0
40081481:	b19cd7        	bne	a12, a13, 40081436 <gz_block+0x3e>
40081484:	aeb937        	bgeu	a9, a3, 40081436 <gz_block+0x3e>
40081487:	c0c390        	sub	a12, a3, a9
4008148a:	01a192        	movi	a9, 0x101
4008148d:	3199      	s32i.n	a9, a1, 12
4008148f:	63cc90        	minu	a12, a12, a9
40081492:	0add      	mov.n	a13, a10
40081494:	059d      	mov.n	a9, a5
40081496:	000086        	j	4008149c <gz_block+0xa4>
40081499:	0020f0        	nop
4008149c:	08ed      	mov.n	a14, a8
4008149e:	0c8c76        	loop	a12, 400814ae <gz_block+0xb6>
400814a1:	010ef2        	l8ui	a15, a14, 1
400814a4:	010d52        	l8ui	a5, a13, 1
400814a7:	ee1b      	addi.n	a14, a14, 1
400814a9:	019f57        	bne	a15, a5, 400814ae <gz_block+0xb6>
400814ac:	dd1b      	addi.n	a13, a13, 1
400814ae:	095d      	mov.n	a5, a9
400814b0:	c0ada0        	sub	a10, a13, a10
400814b3:	9a1b      	addi.n	a9, a10, 1
400814b5:	2a0c      	movi.n	a10, 2
400814b7:	023a97        	bltu	a10, a9, 400814bd <gz_block+0xc5>
400814ba:	ffde06        	j	40081436 <gz_block+0x3e>
400814bd:	02a182        	movi	a8, 0x102
400814c0:	4199      	s32i.n	a9, a1, 16
400814c2:	369987        	bne	a9, a8, 400814fc <gz_block+0x104>
400814c5:	4490b0        	extui	a9, a11, 0, 5
400814c8:	4185b0        	srli	a8, a11, 5
400814cb:	a08840        	addx4	a8, a8, a4
400814ce:	003956        	bnez	a9, 400814d5 <gz_block+0xdd>
400814d1:	0a0c      	movi.n	a10, 0
400814d3:	08a9      	s32i.n	a10, a8, 0
400814d5:	a3a0a2        	movi	a10, 163
400814d8:	401900        	ssl	a9
400814db:	a1ca00        	sll	a12, a10
400814de:	08d8      	l32i.n	a13, a8, 0
400814e0:	20cdc0        	or	a12, a13, a12
400814e3:	08c9      	s32i.n	a12, a8, 0
400814e5:	9c1c      	movi.n	a12, 25
400814e7:	0c39c7        	bltu	a9, a12, 400814f7 <gz_block+0xff>
400814ea:	0c2c      	movi.n	a12, 32
400814ec:	c09c90        	sub	a9, a12, a9
400814ef:	400900        	ssr	a9
400814f2:	9190a0        	srl	a9, a10
400814f5:	1899      	s32i.n	a9, a8, 4
400814f7:	ab8b      	addi.n	a10, a11, 8
400814f9:	0021c6        	j	40081584 <gz_block+0x18c>
400814fc:	fdc9c2        	addi	a12, a9, -3
400814ff:	0e8cf6        	bgeui	a12, 8, 40081511 <gz_block+0x119>
40081502:	fea082        	movi	a8, 254
40081505:	c98a      	add.n	a12, a9, a8
40081507:	04ad      	mov.n	a10, a4
40081509:	7188      	l32i.n	a8, a1, 28
4008150b:	0008e0        	callx8	a8
4008150e:	001c86        	j	40081584 <gz_block+0x18c>
40081511:	4181c0        	srli	a8, a12, 1
40081514:	190c      	movi.n	a9, 1
40081516:	0199      	s32i.n	a9, a1, 0
40081518:	0c88b6        	bltui	a8, 8, 40081528 <gz_block+0x130>
4008151b:	081c      	movi.n	a8, 16
4008151d:	208c80        	or	a8, a12, a8
40081520:	40f880        	nsau	a8, a8
40081523:	da1c      	movi.n	a10, 29
40081525:	c09a80        	sub	a9, a10, a8
40081528:	2199      	s32i.n	a9, a1, 8
4008152a:	400900        	ssr	a9
4008152d:	11c9      	s32i.n	a12, a1, 4
4008152f:	9180c0        	srl	a8, a12
40081532:	a08980        	addx4	a8, a9, a8
40081535:	3198      	l32i.n	a9, a1, 12
40081537:	c89a      	add.n	a12, a8, a9
40081539:	04ad      	mov.n	a10, a4
4008153b:	7188      	l32i.n	a8, a1, 28
4008153d:	0008e0        	callx8	a8
40081540:	21e8      	l32i.n	a14, a1, 8
40081542:	401e00        	ssl	a14
40081545:	0188      	l32i.n	a8, a1, 0
40081547:	a1b800        	sll	a11, a8
4008154a:	4490a0        	extui	a9, a10, 0, 5
4008154d:	4185a0        	srli	a8, a10, 5
40081550:	a08840        	addx4	a8, a8, a4
40081553:	003956        	bnez	a9, 4008155a <gz_block+0x162>
40081556:	0c0c      	movi.n	a12, 0
40081558:	08c9      	s32i.n	a12, a8, 0
4008155a:	bb0b      	addi.n	a11, a11, -1
4008155c:	11c8      	l32i.n	a12, a1, 4
4008155e:	10bcb0        	and	a11, a12, a11
40081561:	401900        	ssl	a9
40081564:	a1cb00        	sll	a12, a11
40081567:	08d8      	l32i.n	a13, a8, 0
40081569:	20cdc0        	or	a12, a13, a12
4008156c:	08c9      	s32i.n	a12, a8, 0
4008156e:	c9ea      	add.n	a12, a9, a14
40081570:	1d2c      	movi.n	a13, 33
40081572:	0c3cd7        	bltu	a12, a13, 40081582 <gz_block+0x18a>
40081575:	0c2c      	movi.n	a12, 32
40081577:	c09c90        	sub	a9, a12, a9
4008157a:	400900        	ssr	a9
4008157d:	9190b0        	srl	a9, a11
40081580:	1899      	s32i.n	a9, a8, 4
40081582:	aaea      	add.n	a10, a10, a14
40081584:	c08670        	sub	a8, a6, a7
40081587:	ffa0f2        	movi	a15, 255
4008158a:	fea1e1        	l32r	a14, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
4008158d:	41d5a0        	srli	a13, a10, 5
40081590:	cc1c      	movi.n	a12, 28
40081592:	ba5b      	addi.n	a11, a10, 5
40081594:	4148f6        	bgeui	a8, 4, 400815d9 <gz_block+0x1e1>
40081597:	1088f0        	and	a8, a8, a15
4008159a:	8e8a      	add.n	a8, a14, a8
4008159c:	0008e2        	l8ui	a14, a8, 0
4008159f:	4490a0        	extui	a9, a10, 0, 5
400815a2:	a08d40        	addx4	a8, a13, a4
400815a5:	003956        	bnez	a9, 400815ac <gz_block+0x1b4>
400815a8:	0a0c      	movi.n	a10, 0
400815aa:	08a9      	s32i.n	a10, a8, 0
400815ac:	41a3e0        	srli	a10, a14, 3
400815af:	401900        	ssl	a9
400815b2:	a1da00        	sll	a13, a10
400815b5:	08e8      	l32i.n	a14, a8, 0
400815b7:	20ded0        	or	a13, a14, a13
400815ba:	08d9      	s32i.n	a13, a8, 0
400815bc:	0c39c7        	bltu	a9, a12, 400815cc <gz_block+0x1d4>
400815bf:	0c2c      	movi.n	a12, 32
400815c1:	c09c90        	sub	a9, a12, a9
400815c4:	400900        	ssr	a9
400815c7:	9190a0        	srl	a9, a10
400815ca:	1899      	s32i.n	a9, a8, 4
400815cc:	4188      	l32i.n	a8, a1, 16
400815ce:	668a      	add.n	a6, a6, a8
400815d0:	02b637        	bgeu	a6, a3, 400815d6 <gz_block+0x1de>
400815d3:	ff9cc6        	j	4008144a <gz_block+0x52>
400815d6:	0027c6        	j	40081679 <gz_block+0x281>
400815d9:	419180        	srli	a9, a8, 1
400815dc:	0f49b6        	bltui	a9, 4, 400815ef <gz_block+0x1f7>
400815df:	890c      	movi.n	a9, 8
400815e1:	209890        	or	a9, a8, a9
400815e4:	40f990        	nsau	a9, a9
400815e7:	e71c      	movi.n	a7, 30
400815e9:	c09790        	sub	a9, a7, a9
400815ec:	000046        	j	400815f1 <gz_block+0x1f9>
400815ef:	190c      	movi.n	a9, 1
400815f1:	400900        	ssr	a9
400815f4:	917080        	srl	a7, a8
400815f7:	907970        	addx2	a7, a9, a7
400815fa:	10f7f0        	and	a15, a7, a15
400815fd:	eefa      	add.n	a14, a14, a15
400815ff:	000ef2        	l8ui	a15, a14, 0
40081602:	44e0a0        	extui	a14, a10, 0, 5
40081605:	a0ad40        	addx4	a10, a13, a4
40081608:	003e56        	bnez	a14, 4008160f <gz_block+0x217>
4008160b:	0d0c      	movi.n	a13, 0
4008160d:	0ad9      	s32i.n	a13, a10, 0
4008160f:	41d3f0        	srli	a13, a15, 3
40081612:	401e00        	ssl	a14
40081615:	a1fd00        	sll	a15, a13
40081618:	0a78      	l32i.n	a7, a10, 0
4008161a:	20f7f0        	or	a15, a7, a15
4008161d:	0af9      	s32i.n	a15, a10, 0
4008161f:	0c3ec7        	bltu	a14, a12, 4008162f <gz_block+0x237>
40081622:	0c2c      	movi.n	a12, 32
40081624:	c0cce0        	sub	a12, a12, a14
40081627:	400c00        	ssr	a12
4008162a:	91c0d0        	srl	a12, a13
4008162d:	1ac9      	s32i.n	a12, a10, 4
4008162f:	1a0c      	movi.n	a10, 1
40081631:	401900        	ssl	a9
40081634:	a1da00        	sll	a13, a10
40081637:	44c0b0        	extui	a12, a11, 0, 5
4008163a:	41a5b0        	srli	a10, a11, 5
4008163d:	a0aa40        	addx4	a10, a10, a4
40081640:	003c56        	bnez	a12, 40081647 <gz_block+0x24f>
40081643:	0e0c      	movi.n	a14, 0
40081645:	0ae9      	s32i.n	a14, a10, 0
40081647:	dd0b      	addi.n	a13, a13, -1
40081649:	1088d0        	and	a8, a8, a13
4008164c:	401c00        	ssl	a12
4008164f:	a1d800        	sll	a13, a8
40081652:	0ae8      	l32i.n	a14, a10, 0
40081654:	20ded0        	or	a13, a14, a13
40081657:	0ad9      	s32i.n	a13, a10, 0
40081659:	dc9a      	add.n	a13, a12, a9
4008165b:	1e2c      	movi.n	a14, 33
4008165d:	0c3de7        	bltu	a13, a14, 4008166d <gz_block+0x275>
40081660:	0d2c      	movi.n	a13, 32
40081662:	c0cdc0        	sub	a12, a13, a12
40081665:	400c00        	ssr	a12
40081668:	918080        	srl	a8, a8
4008166b:	1a89      	s32i.n	a8, a10, 4
4008166d:	bb9a      	add.n	a11, a11, a9
4008166f:	4188      	l32i.n	a8, a1, 16
40081671:	668a      	add.n	a6, a6, a8
40081673:	02b637        	bgeu	a6, a3, 40081679 <gz_block+0x281>
40081676:	ff7406        	j	4008144a <gz_block+0x52>
40081679:	00a1c2        	movi	a12, 0x100
4008167c:	04ad      	mov.n	a10, a4
4008167e:	7188      	l32i.n	a8, a1, 28
40081680:	0008e0        	callx8	a8
40081683:	0a2d      	mov.n	a2, a10
40081685:	f01d      	retw.n
	...

40081688 <gz_encode>:
40081688:	004136        	entry	a1, 32
4008168b:	fe6481        	l32r	a8, 4008101c <run+0xfdc> (1000 <corpus-0x3ffaf000>)
4008168e:	03b837        	bgeu	a8, a3, 40081695 <gz_encode+0xd>
40081691:	020c      	movi.n	a2, 0
40081693:	f01d      	retw.n
40081695:	070c      	movi.n	a7, 0
40081697:	1479      	s32i.n	a7, a4, 4
40081699:	fe6181        	l32r	a8, 40081020 <run+0xfe0> (88b1f <corpus-0x3ff274e1>)
4008169c:	0489      	s32i.n	a8, a4, 0
4008169e:	fe6181        	l32r	a8, 40081024 <run+0xfe4> (ff00 <corpus-0x3ffa0100>)
400816a1:	2489      	s32i.n	a8, a4, 8
400816a3:	fe6181        	l32r	a8, 40081028 <run+0xfe8> (400813f8 <gz_block>)
400816a6:	02ad      	mov.n	a10, a2
400816a8:	03bd      	mov.n	a11, a3
400816aa:	04cd      	mov.n	a12, a4
400816ac:	05dd      	mov.n	a13, a5
400816ae:	0008e0        	callx8	a8
400816b1:	6a7b      	addi.n	a6, a10, 7
400816b3:	fe5e81        	l32r	a8, 4008102c <run+0xfec> (4008104c <gz_crc>)
400816b6:	02ad      	mov.n	a10, a2
400816b8:	03bd      	mov.n	a11, a3
400816ba:	05cd      	mov.n	a12, a5
400816bc:	0008e0        	callx8	a8
400816bf:	0a5d      	mov.n	a5, a10
400816c1:	887c      	movi.n	a8, -8
400816c3:	10b680        	and	a11, a6, a8
400816c6:	f4c050        	extui	a12, a5, 0, 16
400816c9:	061c      	movi.n	a6, 16
400816cb:	fe5921        	l32r	a2, 40081030 <run+0xff0> (40081a28 <gz_put>)
400816ce:	04ad      	mov.n	a10, a4
400816d0:	06dd      	mov.n	a13, a6
400816d2:	0002e0        	callx8	a2
400816d5:	0abd      	mov.n	a11, a10
400816d7:	400600        	ssr	a6
400816da:	91c050        	srl	a12, a5
400816dd:	04ad      	mov.n	a10, a4
400816df:	06dd      	mov.n	a13, a6
400816e1:	0002e0        	callx8	a2
400816e4:	0abd      	mov.n	a11, a10
400816e6:	04ad      	mov.n	a10, a4
400816e8:	03cd      	mov.n	a12, a3
400816ea:	06dd      	mov.n	a13, a6
400816ec:	0002e0        	callx8	a2
400816ef:	0abd      	mov.n	a11, a10
400816f1:	04ad      	mov.n	a10, a4
400816f3:	07cd      	mov.n	a12, a7
400816f5:	06dd      	mov.n	a13, a6
400816f7:	0002e0        	callx8	a2
400816fa:	4123a0        	srli	a2, a10, 3
400816fd:	f01d      	retw.n
	...

40081700 <gz_unpack>:
40081700:	008136        	entry	a1, 64
40081703:	485c      	movi.n	a8, 84
40081705:	02b387        	bgeu	a3, a8, 4008170b <gz_unpack+0xb>
40081708:	008f06        	j	40081948 <gz_unpack+0x248>
4008170b:	090c      	movi.n	a9, 0
4008170d:	385c      	movi.n	a8, 83
4008170f:	fe4961        	l32r	a6, 40081034 <run+0xff4> (3ffb4d20 <corpus+0x4d20>)
40081712:	fe4ab1        	l32r	a11, 4008103c <run+0xffc> (1fffffff <corpus-0x1ffb0001>)
40081715:	4159      	s32i.n	a5, a1, 16
40081717:	3129      	s32i.n	a2, a1, 12
40081719:	2169      	s32i.n	a6, a1, 8
4008171b:	1139      	s32i.n	a3, a1, 4
4008171d:	000286        	j	4008172b <gz_unpack+0x2b>
40081720:	004ce2        	s8i	a14, a12, 0
40081723:	991b      	addi.n	a9, a9, 1
40081725:	023837        	bltu	a8, a3, 4008172b <gz_unpack+0x2b>
40081728:	008706        	j	40081948 <gz_unpack+0x248>
4008172b:	41a380        	srli	a10, a8, 3
4008172e:	a2aa      	add.n	a10, a2, a10
40081730:	001aa2        	l16ui	a10, a10, 0
40081733:	24c080        	extui	a12, a8, 0, 3
40081736:	400c00        	ssr	a12
40081739:	91a0a0        	srl	a10, a10
4008173c:	84a0a0        	extui	a10, a10, 0, 9
4008173f:	90aa60        	addx2	a10, a10, a6
40081742:	001aa2        	l16ui	a10, a10, 0
40081745:	41cca0        	srli	a12, a10, 12
40081748:	88ca      	add.n	a8, a8, a12
4008174a:	84e0a0        	extui	a14, a10, 0, 9
4008174d:	17fef6        	bgeui	a14, 0x100, 40081768 <gz_unpack+0x68>
40081750:	023957        	bltu	a9, a5, 40081756 <gz_unpack+0x56>
40081753:	007c46        	j	40081948 <gz_unpack+0x248>
40081756:	10a9b0        	and	a10, a9, a11
40081759:	c4aa      	add.n	a12, a4, a10
4008175b:	14a090        	extui	a10, a9, 0, 2
4008175e:	fbea56        	bnez	a10, 40081720 <gz_unpack+0x20>
40081761:	0a0c      	movi.n	a10, 0
40081763:	0ca9      	s32i.n	a10, a12, 0
40081765:	ffedc6        	j	40081720 <gz_unpack+0x20>
40081768:	1da1d2        	movi	a13, 0x11d
4008176b:	02bde7        	bgeu	a13, a14, 40081771 <gz_unpack+0x71>
4008176e:	007586        	j	40081948 <gz_unpack+0x248>
40081771:	02fe66        	bnei	a14, 0x100, 40081777 <gz_unpack+0x77>
40081774:	007506        	j	4008194c <gz_unpack+0x24c>
40081777:	ffaef2        	movi	a15, 0xfffffeff
4008177a:	1c0c      	movi.n	a12, 1
4008177c:	021ed7        	beq	a14, a13, 40081782 <gz_unpack+0x82>
4008177f:	002d46        	j	40081838 <gz_unpack+0x138>
40081782:	02a1d2        	movi	a13, 0x102
40081785:	f7aea2        	movi	a10, 0xfffffef7
40081788:	aeaa      	add.n	a10, a14, a10
4008178a:	471c      	movi.n	a7, 20
4008178c:	08ba77        	bgeu	a10, a7, 40081798 <gz_unpack+0x98>
4008178f:	aefa      	add.n	a10, a14, a15
40081791:	41a2a0        	srli	a10, a10, 2
40081794:	8a8a      	add.n	a8, a10, a8
40081796:	880b      	addi.n	a8, a8, -1
40081798:	44f080        	extui	a15, a8, 0, 5
4008179b:	41a580        	srli	a10, a8, 5
4008179e:	a07a20        	addx4	a7, a10, a2
400817a1:	07a8      	l32i.n	a10, a7, 0
400817a3:	400f00        	ssr	a15
400817a6:	91e0a0        	srl	a14, a10
400817a9:	ca1c      	movi.n	a10, 28
400817ab:	0f3fa7        	bltu	a15, a10, 400817be <gz_unpack+0xbe>
400817ae:	0a2c      	movi.n	a10, 32
400817b0:	c0aaf0        	sub	a10, a10, a15
400817b3:	17f8      	l32i.n	a15, a7, 4
400817b5:	401a00        	ssl	a10
400817b8:	a1af00        	sll	a10, a15
400817bb:	20eea0        	or	a14, a14, a10
400817be:	44a0e0        	extui	a10, a14, 0, 5
400817c1:	ffa0e2        	movi	a14, 255
400817c4:	10aae0        	and	a10, a10, a14
400817c7:	fe12e1        	l32r	a14, 40081010 <run+0xfd0> (3ffb4000 <corpus+0x4000>)
400817ca:	aeaa      	add.n	a10, a14, a10
400817cc:	000aa2        	l8ui	a10, a10, 0
400817cf:	41f3a0        	srli	a15, a10, 3
400817d2:	da1c      	movi.n	a10, 29
400817d4:	02baf7        	bgeu	a10, a15, 400817da <gz_unpack+0xda>
400817d7:	005b46        	j	40081948 <gz_unpack+0x248>
400817da:	885b      	addi.n	a8, a8, 5
400817dc:	764fb6        	bltui	a15, 4, 40081856 <gz_unpack+0x156>
400817df:	41a1f0        	srli	a10, a15, 1
400817e2:	ea0b      	addi.n	a14, a10, -1
400817e4:	04a0f0        	extui	a10, a15, 0, 1
400817e7:	aa2b      	addi.n	a10, a10, 2
400817e9:	401e00        	ssl	a14
400817ec:	a13a00        	sll	a3, a10
400817ef:	41a580        	srli	a10, a8, 5
400817f2:	a06a20        	addx4	a6, a10, a2
400817f5:	0678      	l32i.n	a7, a6, 0
400817f7:	44a080        	extui	a10, a8, 0, 5
400817fa:	400a00        	ssr	a10
400817fd:	917070        	srl	a7, a7
40081800:	5aea      	add.n	a5, a10, a14
40081802:	1f2c      	movi.n	a15, 33
40081804:	0f35f7        	bltu	a5, a15, 40081817 <gz_unpack+0x117>
40081807:	0f2c      	movi.n	a15, 32
40081809:	c0afa0        	sub	a10, a15, a10
4008180c:	16f8      	l32i.n	a15, a6, 4
4008180e:	401a00        	ssl	a10
40081811:	a1af00        	sll	a10, a15
40081814:	2077a0        	or	a7, a7, a10
40081817:	4158      	l32i.n	a5, a1, 16
40081819:	2168      	l32i.n	a6, a1, 8
4008181b:	88ea      	add.n	a8, a8, a14
4008181d:	1a0c      	movi.n	a10, 1
4008181f:	401e00        	ssl	a14
40081822:	a1aa00        	sll	a10, a10
40081825:	aa0b      	addi.n	a10, a10, -1
40081827:	10a7a0        	and	a10, a7, a10
4008182a:	a3aa      	add.n	a10, a3, a10
4008182c:	ea1b      	addi.n	a14, a10, 1
4008182e:	1138      	l32i.n	a3, a1, 4
40081830:	3128      	l32i.n	a2, a1, 12
40081832:	28b9e7        	bgeu	a9, a14, 4008185e <gz_unpack+0x15e>
40081835:	0043c6        	j	40081948 <gz_unpack+0x248>
40081838:	09a1a2        	movi	a10, 0x109
4008183b:	023ea7        	bltu	a14, a10, 40081841 <gz_unpack+0x141>
4008183e:	0028c6        	j	400818e5 <gz_unpack+0x1e5>
40081841:	02afa2        	movi	a10, -254
40081844:	deaa      	add.n	a13, a14, a10
40081846:	f7aea2        	movi	a10, 0xfffffef7
40081849:	aeaa      	add.n	a10, a14, a10
4008184b:	471c      	movi.n	a7, 20
4008184d:	023a77        	bltu	a10, a7, 40081853 <gz_unpack+0x153>
40081850:	ffd106        	j	40081798 <gz_unpack+0x98>
40081853:	ffce06        	j	4008178f <gz_unpack+0x8f>
40081856:	ef1b      	addi.n	a14, a15, 1
40081858:	02b9e7        	bgeu	a9, a14, 4008185e <gz_unpack+0x15e>
4008185b:	003a46        	j	40081948 <gz_unpack+0x248>
4008185e:	c0a590        	sub	a10, a5, a9
40081861:	02bad7        	bgeu	a10, a13, 40081867 <gz_unpack+0x167>
40081864:	003806        	j	40081948 <gz_unpack+0x248>
40081867:	ebad16        	beqz	a13, 40081725 <gz_unpack+0x25>
4008186a:	20a9d0        	or	a10, a9, a13
4008186d:	fdf2f1        	l32r	a15, 40081038 <run+0xff8> (fffffff <corpus-0x2ffb0001>)
40081870:	3d3fa7        	bltu	a15, a10, 400818b1 <gz_unpack+0x1b1>
40081873:	ae0b      	addi.n	a10, a14, -1
40081875:	38ba97        	bgeu	a10, a9, 400818b1 <gz_unpack+0x1b1>
40081878:	035d16        	beqz	a13, 400818b1 <gz_unpack+0x1b1>
4008187b:	a49a      	add.n	a10, a4, a9
4008187d:	c0cae0        	sub	a12, a10, a14
40081880:	99da      	add.n	a9, a9, a13
40081882:	60e090        	neg	a14, a9
40081885:	3f0c      	movi.n	a15, 3
40081887:	10eef0        	and	a14, a14, a15
4008188a:	000086        	j	40081890 <gz_unpack+0x190>
4008188d:	0020f0        	nop
40081890:	0afd      	mov.n	a15, a10
40081892:	098d76        	loop	a13, 4008189f <gz_unpack+0x19f>
40081895:	000c72        	l8ui	a7, a12, 0
40081898:	cc1b      	addi.n	a12, a12, 1
4008189a:	004f72        	s8i	a7, a15, 0
4008189d:	ff1b      	addi.n	a15, a15, 1
4008189f:	00be16        	beqz	a14, 400818ae <gz_unpack+0x1ae>
400818a2:	070c      	movi.n	a7, 0
400818a4:	004f72        	s8i	a7, a15, 0
400818a7:	ff1b      	addi.n	a15, a15, 1
400818a9:	ee0b      	addi.n	a14, a14, -1
400818ab:	ff5e56        	bnez	a14, 400818a4 <gz_unpack+0x1a4>
400818ae:	ff9cc6        	j	40081725 <gz_unpack+0x25>
400818b1:	dd0b      	addi.n	a13, a13, -1
400818b3:	60e0e0        	neg	a14, a14
400818b6:	000186        	j	400818c0 <gz_unpack+0x1c0>
400818b9:	dd0b      	addi.n	a13, a13, -1
400818bb:	991b      	addi.n	a9, a9, 1
400818bd:	e64f16        	beqz	a15, 40081725 <gz_unpack+0x25>
400818c0:	10a9b0        	and	a10, a9, a11
400818c3:	f4aa      	add.n	a15, a4, a10
400818c5:	ae9a      	add.n	a10, a14, a9
400818c7:	a4aa      	add.n	a10, a4, a10
400818c9:	000a72        	l8ui	a7, a10, 0
400818cc:	14a090        	extui	a10, a9, 0, 2
400818cf:	003a56        	bnez	a10, 400818d6 <gz_unpack+0x1d6>
400818d2:	0a0c      	movi.n	a10, 0
400818d4:	0fa9      	s32i.n	a10, a15, 0
400818d6:	004f72        	s8i	a7, a15, 0
400818d9:	0a0c      	movi.n	a10, 0
400818db:	0cfd      	mov.n	a15, a12
400818dd:	d89da7        	bne	a13, a10, 400818b9 <gz_unpack+0x1b9>
400818e0:	0afd      	mov.n	a15, a10
400818e2:	fff4c6        	j	400818b9 <gz_unpack+0x1b9>
400818e5:	aefa      	add.n	a10, a14, a15
400818e7:	41d2a0        	srli	a13, a10, 2
400818ea:	dd0b      	addi.n	a13, a13, -1
400818ec:	14a0a0        	extui	a10, a10, 0, 2
400818ef:	aa4b      	addi.n	a10, a10, 4
400818f1:	401d00        	ssl	a13
400818f4:	a1aa00        	sll	a10, a10
400818f7:	01a9      	s32i.n	a10, a1, 0
400818f9:	41a580        	srli	a10, a8, 5
400818fc:	a02a20        	addx4	a2, a10, a2
400818ff:	0268      	l32i.n	a6, a2, 0
40081901:	44a080        	extui	a10, a8, 0, 5
40081904:	400a00        	ssr	a10
40081907:	916060        	srl	a6, a6
4008190a:	5ada      	add.n	a5, a10, a13
4008190c:	172c      	movi.n	a7, 33
4008190e:	0f3577        	bltu	a5, a7, 40081921 <gz_unpack+0x221>
40081911:	072c      	movi.n	a7, 32
40081913:	c0a7a0        	sub	a10, a7, a10
40081916:	1278      	l32i.n	a7, a2, 4
40081918:	401a00        	ssl	a10
4008191b:	a1a700        	sll	a10, a7
4008191e:	2066a0        	or	a6, a6, a10
40081921:	401d00        	ssl	a13
40081924:	a1ac00        	sll	a10, a12
40081927:	aa0b      	addi.n	a10, a10, -1
40081929:	10a6a0        	and	a10, a6, a10
4008192c:	01d8      	l32i.n	a13, a1, 0
4008192e:	adaa      	add.n	a10, a13, a10
40081930:	da3b      	addi.n	a13, a10, 3
40081932:	4158      	l32i.n	a5, a1, 16
40081934:	3128      	l32i.n	a2, a1, 12
40081936:	2168      	l32i.n	a6, a1, 8
40081938:	f7aea2        	movi	a10, 0xfffffef7
4008193b:	aeaa      	add.n	a10, a14, a10
4008193d:	471c      	movi.n	a7, 20
4008193f:	02ba77        	bgeu	a10, a7, 40081945 <gz_unpack+0x245>
40081942:	ff9246        	j	4008178f <gz_unpack+0x8f>
40081945:	ff93c6        	j	40081798 <gz_unpack+0x98>
40081948:	020c      	movi.n	a2, 0
4008194a:	f01d      	retw.n
4008194c:	0b0c      	movi.n	a11, 0
4008194e:	1a0c      	movi.n	a10, 1
40081950:	0acd      	mov.n	a12, a10
40081952:	111597        	beq	a5, a9, 40081967 <gz_unpack+0x267>
40081955:	0bcd      	mov.n	a12, a11
40081957:	419330        	srli	a9, a3, 3
4008195a:	887b      	addi.n	a8, a8, 7
4008195c:	418380        	srli	a8, a8, 3
4008195f:	0f9897        	bne	a8, a9, 40081972 <gz_unpack+0x272>
40081962:	102ca0        	and	a2, a12, a10
40081965:	f01d      	retw.n
40081967:	419330        	srli	a9, a3, 3
4008196a:	887b      	addi.n	a8, a8, 7
4008196c:	418380        	srli	a8, a8, 3
4008196f:	ef1897        	beq	a8, a9, 40081962 <gz_unpack+0x262>
40081972:	0bad      	mov.n	a10, a11
40081974:	102ca0        	and	a2, a12, a10
40081977:	f01d      	retw.n
40081979:	000000        	ill

4008197c <gz_decode>:
4008197c:	006136        	entry	a1, 48
4008197f:	ecc382        	addi	a8, a3, -20
40081982:	fdaf91        	l32r	a9, 40081040 <run+0x1000> (1fec <corpus-0x3ffae014>)
40081985:	563987        	bltu	a9, a8, 400819df <gz_decode+0x63>
40081988:	0268      	l32i.n	a6, a2, 0
4008198a:	0b5c      	movi.n	a11, 80
4008198c:	3c0c      	movi.n	a12, 3
4008198e:	fdad71        	l32r	a7, 40081044 <run+0x1004> (40081a94 <gz_get>)
40081991:	02ad      	mov.n	a10, a2
40081993:	0007e0        	callx8	a7
40081996:	fda281        	l32r	a8, 40081020 <run+0xfe0> (88b1f <corpus-0x3ff274e1>)
40081999:	429687        	bne	a6, a8, 400819df <gz_decode+0x63>
4008199c:	3f3a66        	bnei	a10, 3, 400819df <gz_decode+0x63>
4008199f:	086c      	movi.n	a8, -32
400819a1:	b0b380        	addx8	a11, a3, a8
400819a4:	061c      	movi.n	a6, 16
400819a6:	02ad      	mov.n	a10, a2
400819a8:	06cd      	mov.n	a12, a6
400819aa:	0007e0        	callx8	a7
400819ad:	21a9      	s32i.n	a10, a1, 8
400819af:	087c      	movi.n	a8, -16
400819b1:	b0b380        	addx8	a11, a3, a8
400819b4:	02ad      	mov.n	a10, a2
400819b6:	06cd      	mov.n	a12, a6
400819b8:	0007e0        	callx8	a7
400819bb:	2198      	l32i.n	a9, a1, 8
400819bd:	fd9781        	l32r	a8, 4008101c <run+0xfdc> (1000 <corpus-0x3ffaf000>)
400819c0:	1b3897        	bltu	a8, a9, 400819df <gz_decode+0x63>
400819c3:	018a56        	bnez	a10, 400819df <gz_decode+0x63>
400819c6:	c0af82        	movi	a8, -64
400819c9:	b06380        	addx8	a6, a3, a8
400819cc:	fd9f81        	l32r	a8, 40081048 <run+0x1008> (40081700 <gz_unpack>)
400819cf:	02ad      	mov.n	a10, a2
400819d1:	06bd      	mov.n	a11, a6
400819d3:	04cd      	mov.n	a12, a4
400819d5:	093d      	mov.n	a3, a9
400819d7:	03dd      	mov.n	a13, a3
400819d9:	0008e0        	callx8	a8
400819dc:	003a56        	bnez	a10, 400819e3 <gz_decode+0x67>
400819df:	020c      	movi.n	a2, 0
400819e1:	f01d      	retw.n
400819e3:	0c1c      	movi.n	a12, 16
400819e5:	01c9      	s32i.n	a12, a1, 0
400819e7:	02ad      	mov.n	a10, a2
400819e9:	06bd      	mov.n	a11, a6
400819eb:	0007e0        	callx8	a7
400819ee:	11a9      	s32i.n	a10, a1, 4
400819f0:	10c6b2        	addi	a11, a6, 16
400819f3:	02ad      	mov.n	a10, a2
400819f5:	01c8      	l32i.n	a12, a1, 0
400819f7:	0007e0        	callx8	a7
400819fa:	118a00        	slli	a8, a10, 16
400819fd:	1198      	l32i.n	a9, a1, 4
400819ff:	207980        	or	a7, a9, a8
40081a02:	fd8a81        	l32r	a8, 4008102c <run+0xfec> (4008104c <gz_crc>)
40081a05:	04ad      	mov.n	a10, a4
40081a07:	03bd      	mov.n	a11, a3
40081a09:	05cd      	mov.n	a12, a5
40081a0b:	0008e0        	callx8	a8
40081a0e:	031a77        	beq	a10, a7, 40081a15 <gz_decode+0x99>
40081a11:	020c      	movi.n	a2, 0
40081a13:	f01d      	retw.n
40081a15:	120c      	movi.n	a2, 1
40081a17:	f01d      	retw.n
40081a19:	000000        	ill

40081a1c <gz_byte>:
40081a1c:	004136        	entry	a1, 32
40081a1f:	823a      	add.n	a8, a2, a3
40081a21:	000822        	l8ui	a2, a8, 0
40081a24:	f01d      	retw.n
	...

40081a28 <gz_put>:
40081a28:	004136        	entry	a1, 32
40081a2b:	449030        	extui	a9, a3, 0, 5
40081a2e:	418530        	srli	a8, a3, 5
40081a31:	a08820        	addx4	a8, a8, a2
40081a34:	003956        	bnez	a9, 40081a3b <gz_put+0x13>
40081a37:	0a0c      	movi.n	a10, 0
40081a39:	08a9      	s32i.n	a10, a8, 0
40081a3b:	401900        	ssl	a9
40081a3e:	a1a400        	sll	a10, a4
40081a41:	08b8      	l32i.n	a11, a8, 0
40081a43:	20aba0        	or	a10, a11, a10
40081a46:	08a9      	s32i.n	a10, a8, 0
40081a48:	a95a      	add.n	a10, a9, a5
40081a4a:	1b2c      	movi.n	a11, 33
40081a4c:	0c3ab7        	bltu	a10, a11, 40081a5c <gz_put+0x34>
40081a4f:	0a2c      	movi.n	a10, 32
40081a51:	c09a90        	sub	a9, a10, a9
40081a54:	400900        	ssr	a9
40081a57:	919040        	srl	a9, a4
40081a5a:	1899      	s32i.n	a9, a8, 4
40081a5c:	235a      	add.n	a2, a3, a5
40081a5e:	f01d      	retw.n

40081a60 <gz_match>:
40081a60:	004136        	entry	a1, 32
40081a63:	25b357        	bgeu	a3, a5, 40081a8c <gz_match+0x2c>
40081a66:	924a      	add.n	a9, a2, a4
40081a68:	a23a      	add.n	a10, a2, a3
40081a6a:	180c      	movi.n	a8, 1
40081a6c:	01a1b2        	movi	a11, 0x101
40081a6f:	082d      	mov.n	a2, a8
40081a71:	820b      	addi.n	a8, a2, -1
40081a73:	c98a      	add.n	a12, a9, a8
40081a75:	000cc2        	l8ui	a12, a12, 0
40081a78:	da8a      	add.n	a13, a10, a8
40081a7a:	000dd2        	l8ui	a13, a13, 0
40081a7d:	0f9dc7        	bne	a13, a12, 40081a90 <gz_match+0x30>
40081a80:	063b27        	bltu	a11, a2, 40081a8a <gz_match+0x2a>
40081a83:	c32a      	add.n	a12, a3, a2
40081a85:	821b      	addi.n	a8, a2, 1
40081a87:	e43c57        	bltu	a12, a5, 40081a6f <gz_match+0xf>
40081a8a:	f01d      	retw.n
40081a8c:	020c      	movi.n	a2, 0
40081a8e:	f01d      	retw.n
40081a90:	082d      	mov.n	a2, a8
40081a92:	f01d      	retw.n

40081a94 <gz_get>:
40081a94:	004136        	entry	a1, 32
40081a97:	418530        	srli	a8, a3, 5
40081a9a:	a09820        	addx4	a9, a8, a2
40081a9d:	0988      	l32i.n	a8, a9, 0
40081a9f:	44a030        	extui	a10, a3, 0, 5
40081aa2:	400a00        	ssr	a10
40081aa5:	918080        	srl	a8, a8
40081aa8:	ba4a      	add.n	a11, a10, a4
40081aaa:	1c2c      	movi.n	a12, 33
40081aac:	0f3bc7        	bltu	a11, a12, 40081abf <gz_get+0x2b>
40081aaf:	0b2c      	movi.n	a11, 32
40081ab1:	c0aba0        	sub	a10, a11, a10
40081ab4:	1998      	l32i.n	a9, a9, 4
40081ab6:	401a00        	ssl	a10
40081ab9:	a19900        	sll	a9, a9
40081abc:	208890        	or	a8, a8, a9
40081abf:	190c      	movi.n	a9, 1
40081ac1:	401400        	ssl	a4
40081ac4:	a19900        	sll	a9, a9
40081ac7:	990b      	addi.n	a9, a9, -1
40081ac9:	102890        	and	a2, a8, a9
40081acc:	f01d      	retw.n
	...

40081ad0 <gz_read_length>:
40081ad0:	004136        	entry	a1, 32
40081ad3:	1da182        	movi	a8, 0x11d
40081ad6:	049487        	bne	a4, a8, 40081ade <gz_read_length+0xe>
40081ad9:	02a122        	movi	a2, 0x102
40081adc:	f01d      	retw.n
40081ade:	09a182        	movi	a8, 0x109
40081ae1:	06b487        	bgeu	a4, a8, 40081aeb <gz_read_length+0x1b>
40081ae4:	02af82        	movi	a8, -254
40081ae7:	248a      	add.n	a2, a4, a8
40081ae9:	f01d      	retw.n
40081aeb:	ffae82        	movi	a8, 0xfffffeff
40081aee:	948a      	add.n	a9, a4, a8
40081af0:	418290        	srli	a8, a9, 2
40081af3:	880b      	addi.n	a8, a8, -1
40081af5:	149090        	extui	a9, a9, 0, 2
40081af8:	994b      	addi.n	a9, a9, 4
40081afa:	401800        	ssl	a8
40081afd:	a19900        	sll	a9, a9
40081b00:	41a530        	srli	a10, a3, 5
40081b03:	a0ba20        	addx4	a11, a10, a2
40081b06:	0ba8      	l32i.n	a10, a11, 0
40081b08:	44c030        	extui	a12, a3, 0, 5
40081b0b:	400c00        	ssr	a12
40081b0e:	91a0a0        	srl	a10, a10
40081b11:	dc8a      	add.n	a13, a12, a8
40081b13:	1e2c      	movi.n	a14, 33
40081b15:	0f3de7        	bltu	a13, a14, 40081b28 <gz_read_length+0x58>
40081b18:	0d2c      	movi.n	a13, 32
40081b1a:	c0cdc0        	sub	a12, a13, a12
40081b1d:	1bb8      	l32i.n	a11, a11, 4
40081b1f:	401c00        	ssl	a12
40081b22:	a1bb00        	sll	a11, a11
40081b25:	20aab0        	or	a10, a10, a11
40081b28:	1b0c      	movi.n	a11, 1
40081b2a:	401800        	ssl	a8
40081b2d:	a18b00        	sll	a8, a11
40081b30:	880b      	addi.n	a8, a8, -1
40081b32:	108a80        	and	a8, a10, a8
40081b35:	898a      	add.n	a8, a9, a8
40081b37:	283b      	addi.n	a2, a8, 3
40081b39:	f01d      	retw.n
