
build/lx/esp32-compact.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40080000 <_start-0x8>:
40080000:	0004000f 	
40080004:	3ffef000 	

40080008 <_start>:
40080008:	fffe21        	l32r	a2, 40080000 <scratch+0xbfabc> (4000f <corpus-0x3ff6fff1>)
4008000b:	13e620        	wsr.ps	a2
4008000e:	002010        	rsync
40080011:	fffc11        	l32r	a1, 40080004 <scratch+0xbfac0> (3ffef000 <scratch+0x2eabc>)
40080014:	0002a5        	call8	40080040 <run>
40080017:	007000        	waiti	0
4008001a:	ffff06        	j	4008001a <_start+0x12>
4008001d:	00          	.byte	00
4008001e:	00          	.byte	00
4008001f:	00          	.byte	00
40080020:	3ffb0000 	
40080024:	3ffb4524 	
40080028:	3ffc0544 	
4008002c:	00001000 	
40080030:	00002008 	
40080034:	00003008 	
40080038:	3ffb4520 	
4008003c:	00001234 	

40080040 <run>:
40080040:	004136        	entry	a1, 32
40080043:	fff761        	l32r	a6, 40080020 <_start+0x18> (3ffb0000 <corpus>)
40080046:	fff771        	l32r	a7, 40080024 <_start+0x1c> (3ffb4524 <output>)
40080049:	fff721        	l32r	a2, 40080028 <_start+0x20> (3ffc0544 <scratch>)
4008004c:	fff931        	l32r	a3, 40080030 <_start+0x28> (2008 <corpus-0x3ffadff8>)
4008004f:	fff941        	l32r	a4, 40080034 <_start+0x2c> (3008 <corpus-0x3ffacff8>)
40080052:	578b      	addi.n	a5, a7, 8
40080054:	fff5d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0544 <scratch>)
40080057:	fff5b1        	l32r	a11, 4008002c <_start+0x24> (1000 <corpus-0x3ffaf000>)
4008005a:	05cd      	mov.n	a12, a5
4008005c:	06ad      	mov.n	a10, a6
4008005e:	014925        	call8	400814f0 <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0544 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	017765        	call8	400817e4 <gz_decode>
40080070:	17a9      	s32i.n	a10, a7, 4
40080072:	774a      	add.n	a7, a7, a4
40080074:	10d662        	addmi	a6, a6, 0x1000
40080077:	d79727        	bne	a7, a2, 40080052 <run+0x12>
4008007a:	ffef81        	l32r	a8, 40080038 <_start+0x30> (3ffb4520 <finished>)
4008007d:	ffef91        	l32r	a9, 4008003c <_start+0x34> (1234 <corpus-0x3ffaedcc>)
40080080:	0020c0        	memw
40080083:	0899      	s32i.n	a9, a8, 0
40080085:	f01d      	retw.n
	...

Disassembly of section .codec:

40081000 <gz_crc-0x48>:
40081000:	fb4100        	f64addc	a0, a1, 2, 0
40081003:	3f          	.byte	0x3f
40081004:	fb4000        	f64addc	a0, a0, 2, 0
40081007:	3f          	.byte	0x3f
40081008:	117c      	movi.n	a1, -15
4008100a:	4008      	l32i.n	a0, a0, 16
4008100c:	030000        	rsr.lbeg	a0
4008100f:	128000        	andbc	b8, b0, b0
40081012:	4008      	l32i.n	a0, a0, 16
40081014:	1318      	l32i.n	a1, a3, 4
40081016:	4008      	l32i.n	a0, a0, 16
40081018:	001000        	movsp	a0, a0
4008101b:	8b1f00        	moveqz.s	f1, f15, a0
4008101e:	0008      	l32i.n	a0, a0, 0
40081020:	00ff00        	lsi	f0, a15, 0
40081023:	140000        	extui	a0, a0, 0, 2
40081026:	4008      	l32i.n	a0, a0, 16
40081028:	1048      	l32i.n	a4, a0, 4
4008102a:	4008      	l32i.n	a0, a0, 16
4008102c:	188c      	beqz.n	a8, 40081031 <run+0xff1>
4008102e:	4008      	l32i.n	a0, a0, 16
40081030:	fb4120        	f64addc	a2, a1, 2, 0
40081033:	3f          	.byte	0x3f
40081034:	ff          	.byte	0xff
40081035:	ff          	.byte	0xff
40081036:	ff          	.byte	0xff
40081037:	0f          	.byte	0xf
40081038:	ff          	.byte	0xff
40081039:	ff          	.byte	0xff
4008103a:	ff          	.byte	0xff
4008103b:	1f          	.byte	0x1f
4008103c:	1fec      	bnez.n	a15, 40081061 <gz_crc+0x19>
4008103e:	f80000        	lsi	f0, a0, 0x3e0
40081041:	0818      	l32i.n	a1, a8, 0
40081043:	156840        	extui	a6, a4, 24, 2
40081046:	4008      	l32i.n	a0, a0, 16

40081048 <gz_crc>:
40081048:	004136        	entry	a1, 32
4008104b:	ffed81        	l32r	a8, 40081000 <run+0xfc0> (3ffb4100 <corpus+0x4100>)
4008104e:	1a0c      	movi.n	a10, 1
40081050:	0b0c      	movi.n	a11, 0
40081052:	04b9      	s32i.n	a11, a4, 0
40081054:	944b      	addi.n	a9, a4, 4
40081056:	000086        	j	4008105c <gz_crc+0x14>
40081059:	0020f0        	nop
4008105c:	08b8      	l32i.n	a11, a8, 0
4008105e:	04cd      	mov.n	a12, a4
40081060:	884b      	addi.n	a8, a8, 4
40081062:	0a8a76        	loop	a10, 40081070 <gz_crc+0x28>
40081065:	0cd8      	l32i.n	a13, a12, 0
40081067:	cc4b      	addi.n	a12, a12, 4
40081069:	30ddb0        	xor	a13, a13, a11
4008106c:	09d9      	s32i.n	a13, a9, 0
4008106e:	994b      	addi.n	a9, a9, 4
40081070:	aaaa      	add.n	a10, a10, a10
40081072:	e6fa66        	bnei	a10, 0x100, 4008105c <gz_crc+0x14>
40081075:	f87c      	movi.n	a8, -1
40081077:	08ad      	mov.n	a10, a8
40081079:	0c0316        	beqz	a3, 4008113d <gz_crc+0xf5>
4008107c:	0223f6        	bgeui	a3, 2, 40081082 <gz_crc+0x3a>
4008107f:	001806        	j	400810e3 <gz_crc+0x9b>
40081082:	0293f6        	bgeui	a3, 10, 40081088 <gz_crc+0x40>
40081085:	001846        	j	400810ea <gz_crc+0xa2>
40081088:	f7c392        	addi	a9, a3, -9
4008108b:	997b      	addi.n	a9, a9, 7
4008108d:	8a7c      	movi.n	a10, -8
4008108f:	1099a0        	and	a9, a9, a10
40081092:	41b290        	srli	a11, a9, 2
40081095:	fa7c      	movi.n	a10, -1
40081097:	000046        	j	4008109c <gz_crc+0x54>
4008109a:	f03d      	nop.n
4008109c:	02cd      	mov.n	a12, a2
4008109e:	3e8b76        	loop	a11, 400810e0 <gz_crc+0x98>
400810a1:	0cd8      	l32i.n	a13, a12, 0
400810a3:	cc4b      	addi.n	a12, a12, 4
400810a5:	30aad0        	xor	a10, a10, a13
400810a8:	74d0a0        	extui	a13, a10, 0, 8
400810ab:	a0dd40        	addx4	a13, a13, a4
400810ae:	0dd8      	l32i.n	a13, a13, 0
400810b0:	41a8a0        	srli	a10, a10, 8
400810b3:	30aad0        	xor	a10, a10, a13
400810b6:	74d0a0        	extui	a13, a10, 0, 8
400810b9:	a0dd40        	addx4	a13, a13, a4
400810bc:	0dd8      	l32i.n	a13, a13, 0
400810be:	41a8a0        	srli	a10, a10, 8
400810c1:	30aad0        	xor	a10, a10, a13
400810c4:	74d0a0        	extui	a13, a10, 0, 8
400810c7:	a0dd40        	addx4	a13, a13, a4
400810ca:	0dd8      	l32i.n	a13, a13, 0
400810cc:	41a8a0        	srli	a10, a10, 8
400810cf:	30aad0        	xor	a10, a10, a13
400810d2:	74d0a0        	extui	a13, a10, 0, 8
400810d5:	a0dd40        	addx4	a13, a13, a4
400810d8:	0dd8      	l32i.n	a13, a13, 0
400810da:	41a8a0        	srli	a10, a10, 8
400810dd:	30aad0        	xor	a10, a10, a13
400810e0:	000286        	j	400810ee <gz_crc+0xa6>
400810e3:	090c      	movi.n	a9, 0
400810e5:	fa7c      	movi.n	a10, -1
400810e7:	000dc6        	j	40081122 <gz_crc+0xda>
400810ea:	090c      	movi.n	a9, 0
400810ec:	fa7c      	movi.n	a10, -1
400810ee:	b30b      	addi.n	a11, a3, -1
400810f0:	c29a      	add.n	a12, a2, a9
400810f2:	000cd2        	l8ui	a13, a12, 0
400810f5:	30dad0        	xor	a13, a10, a13
400810f8:	74d0d0        	extui	a13, a13, 0, 8
400810fb:	a0dd40        	addx4	a13, a13, a4
400810fe:	0dd8      	l32i.n	a13, a13, 0
40081100:	41a8a0        	srli	a10, a10, 8
40081103:	30aad0        	xor	a10, a10, a13
40081106:	010cc2        	l8ui	a12, a12, 1
40081109:	30cac0        	xor	a12, a10, a12
4008110c:	74c0c0        	extui	a12, a12, 0, 8
4008110f:	a0cc40        	addx4	a12, a12, a4
40081112:	0cc8      	l32i.n	a12, a12, 0
40081114:	41a8a0        	srli	a10, a10, 8
40081117:	30aac0        	xor	a10, a10, a12
4008111a:	992b      	addi.n	a9, a9, 2
4008111c:	d039b7        	bltu	a9, a11, 400810f0 <gz_crc+0xa8>
4008111f:	1ab937        	bgeu	a9, a3, 4008113d <gz_crc+0xf5>
40081122:	b29a      	add.n	a11, a2, a9
40081124:	000bb2        	l8ui	a11, a11, 0
40081127:	30bab0        	xor	a11, a10, a11
4008112a:	74b0b0        	extui	a11, a11, 0, 8
4008112d:	a0bb40        	addx4	a11, a11, a4
40081130:	0bb8      	l32i.n	a11, a11, 0
40081132:	41a8a0        	srli	a10, a10, 8
40081135:	30aba0        	xor	a10, a11, a10
40081138:	991b      	addi.n	a9, a9, 1
4008113a:	e43937        	bltu	a9, a3, 40081122 <gz_crc+0xda>
4008113d:	302a80        	xor	a2, a10, a8
40081140:	f01d      	retw.n
	...

40081144 <gz_rev>:
40081144:	004136        	entry	a1, 32
40081147:	ffa082        	movi	a8, 255
4008114a:	109280        	and	a9, a2, a8
4008114d:	ffada1        	l32r	a10, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081150:	9a9a      	add.n	a9, a10, a9
40081152:	000992        	l8ui	a9, a9, 0
40081155:	019980        	slli	a9, a9, 24
40081158:	41b820        	srli	a11, a2, 8
4008115b:	108b80        	and	a8, a11, a8
4008115e:	8a8a      	add.n	a8, a10, a8
40081160:	000882        	l8ui	a8, a8, 0
40081163:	118800        	slli	a8, a8, 16
40081166:	208980        	or	a8, a9, a8
40081169:	091c      	movi.n	a9, 16
4008116b:	400900        	ssr	a9
4008116e:	918080        	srl	a8, a8
40081171:	c09930        	sub	a9, a9, a3
40081174:	400900        	ssr	a9
40081177:	912080        	srl	a2, a8
4008117a:	f01d      	retw.n

4008117c <gz_symbol>:
4008117c:	004136        	entry	a1, 32
4008117f:	90a082        	movi	a8, 144
40081182:	34b487        	bgeu	a4, a8, 400811ba <gz_symbol+0x3e>
40081185:	ff9f81        	l32r	a8, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081188:	848a      	add.n	a8, a4, a8
4008118a:	300882        	l8ui	a8, a8, 48
4008118d:	419530        	srli	a9, a3, 5
40081190:	a09920        	addx4	a9, a9, a2
40081193:	44a030        	extui	a10, a3, 0, 5
40081196:	01aa16        	beqz	a10, 400811b4 <gz_symbol+0x38>
40081199:	09b8      	l32i.n	a11, a9, 0
4008119b:	401a00        	ssl	a10
4008119e:	a1c800        	sll	a12, a8
400811a1:	20bbc0        	or	a11, a11, a12
400811a4:	09b9      	s32i.n	a11, a9, 0
400811a6:	e7caa2        	addi	a10, a10, -25
400811a9:	009a96        	bltz	a10, 400811b6 <gz_symbol+0x3a>
400811ac:	91c080        	srl	a12, a8
400811af:	19c9      	s32i.n	a12, a9, 4
400811b1:	000046        	j	400811b6 <gz_symbol+0x3a>
400811b4:	0989      	s32i.n	a8, a9, 0
400811b6:	238b      	addi.n	a2, a3, 8
400811b8:	f01d      	retw.n
400811ba:	3cf4f6        	bgeui	a4, 0x100, 400811fa <gz_symbol+0x7e>
400811bd:	ff9181        	l32r	a8, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400811c0:	848a      	add.n	a8, a4, a8
400811c2:	000882        	l8ui	a8, a8, 0
400811c5:	1188f0        	slli	a8, a8, 1
400811c8:	190c      	movi.n	a9, 1
400811ca:	208890        	or	a8, a8, a9
400811cd:	419530        	srli	a9, a3, 5
400811d0:	a09920        	addx4	a9, a9, a2
400811d3:	44a030        	extui	a10, a3, 0, 5
400811d6:	01aa16        	beqz	a10, 400811f4 <gz_symbol+0x78>
400811d9:	09b8      	l32i.n	a11, a9, 0
400811db:	401a00        	ssl	a10
400811de:	a1c800        	sll	a12, a8
400811e1:	20bbc0        	or	a11, a11, a12
400811e4:	09b9      	s32i.n	a11, a9, 0
400811e6:	e8caa2        	addi	a10, a10, -24
400811e9:	009a96        	bltz	a10, 400811f6 <gz_symbol+0x7a>
400811ec:	91c080        	srl	a12, a8
400811ef:	19c9      	s32i.n	a12, a9, 4
400811f1:	000046        	j	400811f6 <gz_symbol+0x7a>
400811f4:	0989      	s32i.n	a8, a9, 0
400811f6:	239b      	addi.n	a2, a3, 9
400811f8:	f01d      	retw.n
400811fa:	18a182        	movi	a8, 0x118
400811fd:	40b487        	bgeu	a4, a8, 40081241 <gz_symbol+0xc5>
40081200:	ffd482        	addmi	a8, a4, 0xffffff00
40081203:	ffa092        	movi	a9, 255
40081206:	108890        	and	a8, a8, a9
40081209:	ff7e91        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
4008120c:	898a      	add.n	a8, a9, a8
4008120e:	000882        	l8ui	a8, a8, 0
40081211:	418180        	srli	a8, a8, 1
40081214:	419530        	srli	a9, a3, 5
40081217:	a09920        	addx4	a9, a9, a2
4008121a:	44a030        	extui	a10, a3, 0, 5
4008121d:	01aa16        	beqz	a10, 4008123b <gz_symbol+0xbf>
40081220:	09b8      	l32i.n	a11, a9, 0
40081222:	401a00        	ssl	a10
40081225:	a1c800        	sll	a12, a8
40081228:	20bbc0        	or	a11, a11, a12
4008122b:	09b9      	s32i.n	a11, a9, 0
4008122d:	e6caa2        	addi	a10, a10, -26
40081230:	009a96        	bltz	a10, 4008123d <gz_symbol+0xc1>
40081233:	91c080        	srl	a12, a8
40081236:	19c9      	s32i.n	a12, a9, 4
40081238:	000046        	j	4008123d <gz_symbol+0xc1>
4008123b:	0989      	s32i.n	a8, a9, 0
4008123d:	237b      	addi.n	a2, a3, 7
4008123f:	f01d      	retw.n
40081241:	a8c482        	addi	a8, a4, -88
40081244:	ffa092        	movi	a9, 255
40081247:	108890        	and	a8, a8, a9
4008124a:	ff6e91        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
4008124d:	898a      	add.n	a8, a9, a8
4008124f:	000882        	l8ui	a8, a8, 0
40081252:	419530        	srli	a9, a3, 5
40081255:	a09920        	addx4	a9, a9, a2
40081258:	44a030        	extui	a10, a3, 0, 5
4008125b:	01aa16        	beqz	a10, 40081279 <gz_symbol+0xfd>
4008125e:	09b8      	l32i.n	a11, a9, 0
40081260:	401a00        	ssl	a10
40081263:	a1c800        	sll	a12, a8
40081266:	20bbc0        	or	a11, a11, a12
40081269:	09b9      	s32i.n	a11, a9, 0
4008126b:	e7caa2        	addi	a10, a10, -25
4008126e:	009a96        	bltz	a10, 4008127b <gz_symbol+0xff>
40081271:	91c080        	srl	a12, a8
40081274:	19c9      	s32i.n	a12, a9, 4
40081276:	000046        	j	4008127b <gz_symbol+0xff>
40081279:	0989      	s32i.n	a8, a9, 0
4008127b:	ffcdc6        	j	400811b6 <gz_symbol+0x3a>
	...

40081280 <gz_length>:
40081280:	004136        	entry	a1, 32
40081283:	02a182        	movi	a8, 0x102
40081286:	059487        	bne	a4, a8, 4008128f <gz_length+0xf>
40081289:	1da1c2        	movi	a12, 0x11d
4008128c:	000286        	j	4008129a <gz_length+0x1a>
4008128f:	fdc462        	addi	a6, a4, -3
40081292:	1286f6        	bgeui	a6, 8, 400812a8 <gz_length+0x28>
40081295:	fea082        	movi	a8, 254
40081298:	c48a      	add.n	a12, a4, a8
4008129a:	ff5b81        	l32r	a8, 40081008 <run+0xfc8> (4008117c <gz_symbol>)
4008129d:	02ad      	mov.n	a10, a2
4008129f:	03bd      	mov.n	a11, a3
400812a1:	0008e0        	callx8	a8
400812a4:	0a2d      	mov.n	a2, a10
400812a6:	f01d      	retw.n
400812a8:	418160        	srli	a8, a6, 1
400812ab:	150c      	movi.n	a5, 1
400812ad:	057d      	mov.n	a7, a5
400812af:	0c88b6        	bltui	a8, 8, 400812bf <gz_length+0x3f>
400812b2:	081c      	movi.n	a8, 16
400812b4:	208680        	or	a8, a6, a8
400812b7:	40f880        	nsau	a8, a8
400812ba:	d91c      	movi.n	a9, 29
400812bc:	c07980        	sub	a7, a9, a8
400812bf:	400700        	ssr	a7
400812c2:	918060        	srl	a8, a6
400812c5:	a08780        	addx4	a8, a7, a8
400812c8:	01a192        	movi	a9, 0x101
400812cb:	c89a      	add.n	a12, a8, a9
400812cd:	ff4e81        	l32r	a8, 40081008 <run+0xfc8> (4008117c <gz_symbol>)
400812d0:	02ad      	mov.n	a10, a2
400812d2:	03bd      	mov.n	a11, a3
400812d4:	0008e0        	callx8	a8
400812d7:	401700        	ssl	a7
400812da:	a18500        	sll	a8, a5
400812dd:	880b      	addi.n	a8, a8, -1
400812df:	108680        	and	a8, a6, a8
400812e2:	44b0a0        	extui	a11, a10, 0, 5
400812e5:	4195a0        	srli	a9, a10, 5
400812e8:	a09920        	addx4	a9, a9, a2
400812eb:	003b56        	bnez	a11, 400812f2 <gz_length+0x72>
400812ee:	0c0c      	movi.n	a12, 0
400812f0:	09c9      	s32i.n	a12, a9, 0
400812f2:	401b00        	ssl	a11
400812f5:	a1c800        	sll	a12, a8
400812f8:	09d8      	l32i.n	a13, a9, 0
400812fa:	20cdc0        	or	a12, a13, a12
400812fd:	09c9      	s32i.n	a12, a9, 0
400812ff:	cb7a      	add.n	a12, a11, a7
40081301:	1d2c      	movi.n	a13, 33
40081303:	0c3cd7        	bltu	a12, a13, 40081313 <gz_length+0x93>
40081306:	0c2c      	movi.n	a12, 32
40081308:	c0bcb0        	sub	a11, a12, a11
4008130b:	400b00        	ssr	a11
4008130e:	918080        	srl	a8, a8
40081311:	1989      	s32i.n	a8, a9, 4
40081313:	2a7a      	add.n	a2, a10, a7
40081315:	f01d      	retw.n
	...

40081318 <gz_distance>:
40081318:	004136        	entry	a1, 32
4008131b:	940b      	addi.n	a9, a4, -1
4008131d:	3d49f6        	bgeui	a9, 4, 4008135e <gz_distance+0x46>
40081320:	ffa082        	movi	a8, 255
40081323:	108980        	and	a8, a9, a8
40081326:	ff3791        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081329:	898a      	add.n	a8, a9, a8
4008132b:	000882        	l8ui	a8, a8, 0
4008132e:	418380        	srli	a8, a8, 3
40081331:	419530        	srli	a9, a3, 5
40081334:	a09920        	addx4	a9, a9, a2
40081337:	44a030        	extui	a10, a3, 0, 5
4008133a:	01aa16        	beqz	a10, 40081358 <gz_distance+0x40>
4008133d:	09b8      	l32i.n	a11, a9, 0
4008133f:	401a00        	ssl	a10
40081342:	a1c800        	sll	a12, a8
40081345:	20bbc0        	or	a11, a11, a12
40081348:	09b9      	s32i.n	a11, a9, 0
4008134a:	e4caa2        	addi	a10, a10, -28
4008134d:	009a96        	bltz	a10, 4008135a <gz_distance+0x42>
40081350:	91c080        	srl	a12, a8
40081353:	19c9      	s32i.n	a12, a9, 4
40081355:	000046        	j	4008135a <gz_distance+0x42>
40081358:	0989      	s32i.n	a8, a9, 0
4008135a:	235b      	addi.n	a2, a3, 5
4008135c:	f01d      	retw.n
4008135e:	418190        	srli	a8, a9, 1
40081361:	0f48b6        	bltui	a8, 4, 40081374 <gz_distance+0x5c>
40081364:	880c      	movi.n	a8, 8
40081366:	208980        	or	a8, a9, a8
40081369:	40f880        	nsau	a8, a8
4008136c:	ea1c      	movi.n	a10, 30
4008136e:	c08a80        	sub	a8, a10, a8
40081371:	000046        	j	40081376 <gz_distance+0x5e>
40081374:	180c      	movi.n	a8, 1
40081376:	400800        	ssr	a8
40081379:	91a090        	srl	a10, a9
4008137c:	90a8a0        	addx2	a10, a8, a10
4008137f:	ffa0b2        	movi	a11, 255
40081382:	10aab0        	and	a10, a10, a11
40081385:	ff1fb1        	l32r	a11, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081388:	abaa      	add.n	a10, a11, a10
4008138a:	000aa2        	l8ui	a10, a10, 0
4008138d:	41c3a0        	srli	a12, a10, 3
40081390:	44d030        	extui	a13, a3, 0, 5
40081393:	41a530        	srli	a10, a3, 5
40081396:	a0ea20        	addx4	a14, a10, a2
40081399:	0b0c      	movi.n	a11, 0
4008139b:	001d56        	bnez	a13, 400813a0 <gz_distance+0x88>
4008139e:	0eb9      	s32i.n	a11, a14, 0
400813a0:	401d00        	ssl	a13
400813a3:	a1ac00        	sll	a10, a12
400813a6:	0ef8      	l32i.n	a15, a14, 0
400813a8:	20afa0        	or	a10, a15, a10
400813ab:	0ea9      	s32i.n	a10, a14, 0
400813ad:	cf1c      	movi.n	a15, 28
400813af:	0a2c      	movi.n	a10, 32
400813b1:	0a3df7        	bltu	a13, a15, 400813bf <gz_distance+0xa7>
400813b4:	c0dad0        	sub	a13, a10, a13
400813b7:	400d00        	ssr	a13
400813ba:	91c0c0        	srl	a12, a12
400813bd:	1ec9      	s32i.n	a12, a14, 4
400813bf:	1c0c      	movi.n	a12, 1
400813c1:	401800        	ssl	a8
400813c4:	a1cc00        	sll	a12, a12
400813c7:	cc0b      	addi.n	a12, a12, -1
400813c9:	10c9c0        	and	a12, a9, a12
400813cc:	935b      	addi.n	a9, a3, 5
400813ce:	44e090        	extui	a14, a9, 0, 5
400813d1:	41d590        	srli	a13, a9, 5
400813d4:	a0dd20        	addx4	a13, a13, a2
400813d7:	001e56        	bnez	a14, 400813dc <gz_distance+0xc4>
400813da:	0db9      	s32i.n	a11, a13, 0
400813dc:	401e00        	ssl	a14
400813df:	a1bc00        	sll	a11, a12
400813e2:	0df8      	l32i.n	a15, a13, 0
400813e4:	20bfb0        	or	a11, a15, a11
400813e7:	0db9      	s32i.n	a11, a13, 0
400813e9:	be8a      	add.n	a11, a14, a8
400813eb:	1f2c      	movi.n	a15, 33
400813ed:	0a3bf7        	bltu	a11, a15, 400813fb <gz_distance+0xe3>
400813f0:	c0aae0        	sub	a10, a10, a14
400813f3:	400a00        	ssr	a10
400813f6:	91a0c0        	srl	a10, a12
400813f9:	1da9      	s32i.n	a10, a13, 4
400813fb:	298a      	add.n	a2, a9, a8
400813fd:	f01d      	retw.n
	...

40081400 <gz_block>:
40081400:	006136        	entry	a1, 48
40081403:	00a182        	movi	a8, 0x100
40081406:	3159      	s32i.n	a5, a1, 12
40081408:	059d      	mov.n	a9, a5
4008140a:	000086        	j	40081410 <gz_block+0x10>
4008140d:	0020f0        	nop
40081410:	0a0c      	movi.n	a10, 0
40081412:	0a8876        	loop	a8, 40081420 <gz_block+0x20>
40081415:	09a9      	s32i.n	a10, a9, 0
40081417:	19a9      	s32i.n	a10, a9, 4
40081419:	29a9      	s32i.n	a10, a9, 8
4008141b:	39a9      	s32i.n	a10, a9, 12
4008141d:	10c992        	addi	a9, a9, 16
40081420:	2488      	l32i.n	a8, a4, 8
40081422:	fefa91        	l32r	a9, 4008100c <run+0xfcc> (30000 <corpus-0x3ff80000>)
40081425:	208890        	or	a8, a8, a9
40081428:	2489      	s32i.n	a8, a4, 8
4008142a:	fef761        	l32r	a6, 40081008 <run+0xfc8> (4008117c <gz_symbol>)
4008142d:	3b5c      	movi.n	a11, 83
4008142f:	0b0316        	beqz	a3, 400814e3 <gz_block+0xe3>
40081432:	070c      	movi.n	a7, 0
40081434:	fba082        	movi	a8, 251
40081437:	2189      	s32i.n	a8, a1, 8
40081439:	f81c      	movi.n	a8, 31
4008143b:	1189      	s32i.n	a8, a1, 4
4008143d:	972b      	addi.n	a9, a7, 2
4008143f:	827a      	add.n	a8, a2, a7
40081441:	023937        	bltu	a9, a3, 40081447 <gz_block+0x47>
40081444:	002246        	j	400814d1 <gz_block+0xd1>
40081447:	000892        	l8ui	a9, a8, 0
4008144a:	21a8      	l32i.n	a10, a1, 8
4008144c:	8299a0        	mull	a9, a9, a10
4008144f:	0208a2        	l8ui	a10, a8, 2
40081452:	99aa      	add.n	a9, a9, a10
40081454:	0108a2        	l8ui	a10, a8, 1
40081457:	11c8      	l32i.n	a12, a1, 4
40081459:	82aac0        	mull	a10, a10, a12
4008145c:	99aa      	add.n	a9, a9, a10
4008145e:	949090        	extui	a9, a9, 0, 10
40081461:	31a8      	l32i.n	a10, a1, 12
40081463:	a0a9a0        	addx4	a10, a9, a10
40081466:	0a58      	l32i.n	a5, a10, 0
40081468:	971b      	addi.n	a9, a7, 1
4008146a:	0a99      	s32i.n	a9, a10, 0
4008146c:	061516        	beqz	a5, 400814d1 <gz_block+0xd1>
4008146f:	a52a      	add.n	a10, a5, a2
40081471:	aa0b      	addi.n	a10, a10, -1
40081473:	0008c2        	l8ui	a12, a8, 0
40081476:	000ad2        	l8ui	a13, a10, 0
40081479:	549cd7        	bne	a12, a13, 400814d1 <gz_block+0xd1>
4008147c:	51b937        	bgeu	a9, a3, 400814d1 <gz_block+0xd1>
4008147f:	c09390        	sub	a9, a3, a9
40081482:	01a1c2        	movi	a12, 0x101
40081485:	6399c0        	minu	a9, a9, a12
40081488:	0acd      	mov.n	a12, a10
4008148a:	000086        	j	40081490 <gz_block+0x90>
4008148d:	0020f0        	nop
40081490:	08dd      	mov.n	a13, a8
40081492:	0c8976        	loop	a9, 400814a2 <gz_block+0xa2>
40081495:	010de2        	l8ui	a14, a13, 1
40081498:	010cf2        	l8ui	a15, a12, 1
4008149b:	dd1b      	addi.n	a13, a13, 1
4008149d:	019ef7        	bne	a14, a15, 400814a2 <gz_block+0xa2>
400814a0:	cc1b      	addi.n	a12, a12, 1
400814a2:	c09ca0        	sub	a9, a12, a10
400814a5:	c91b      	addi.n	a12, a9, 1
400814a7:	290c      	movi.n	a9, 2
400814a9:	24b9c7        	bgeu	a9, a12, 400814d1 <gz_block+0xd1>
400814ac:	fed981        	l32r	a8, 40081010 <run+0xfd0> (40081280 <gz_length>)
400814af:	04ad      	mov.n	a10, a4
400814b1:	01c9      	s32i.n	a12, a1, 0
400814b3:	0008e0        	callx8	a8
400814b6:	0abd      	mov.n	a11, a10
400814b8:	c08750        	sub	a8, a7, a5
400814bb:	c81b      	addi.n	a12, a8, 1
400814bd:	fed581        	l32r	a8, 40081014 <run+0xfd4> (40081318 <gz_distance>)
400814c0:	04ad      	mov.n	a10, a4
400814c2:	0008e0        	callx8	a8
400814c5:	0abd      	mov.n	a11, a10
400814c7:	0188      	l32i.n	a8, a1, 0
400814c9:	778a      	add.n	a7, a7, a8
400814cb:	14b737        	bgeu	a7, a3, 400814e3 <gz_block+0xe3>
400814ce:	ffdac6        	j	4008143d <gz_block+0x3d>
400814d1:	771b      	addi.n	a7, a7, 1
400814d3:	0008c2        	l8ui	a12, a8, 0
400814d6:	04ad      	mov.n	a10, a4
400814d8:	0006e0        	callx8	a6
400814db:	0abd      	mov.n	a11, a10
400814dd:	02b737        	bgeu	a7, a3, 400814e3 <gz_block+0xe3>
400814e0:	ffd646        	j	4008143d <gz_block+0x3d>
400814e3:	00a1c2        	movi	a12, 0x100
400814e6:	04ad      	mov.n	a10, a4
400814e8:	0006e0        	callx8	a6
400814eb:	0a2d      	mov.n	a2, a10
400814ed:	f01d      	retw.n
	...

400814f0 <gz_encode>:
400814f0:	004136        	entry	a1, 32
400814f3:	fec981        	l32r	a8, 40081018 <run+0xfd8> (1000 <corpus-0x3ffaf000>)
400814f6:	03b837        	bgeu	a8, a3, 400814fd <gz_encode+0xd>
400814f9:	020c      	movi.n	a2, 0
400814fb:	f01d      	retw.n
400814fd:	070c      	movi.n	a7, 0
400814ff:	1479      	s32i.n	a7, a4, 4
40081501:	fec681        	l32r	a8, 4008101c <run+0xfdc> (88b1f <corpus-0x3ff274e1>)
40081504:	0489      	s32i.n	a8, a4, 0
40081506:	fec681        	l32r	a8, 40081020 <run+0xfe0> (ff00 <corpus-0x3ffa0100>)
40081509:	2489      	s32i.n	a8, a4, 8
4008150b:	fec681        	l32r	a8, 40081024 <run+0xfe4> (40081400 <gz_block>)
4008150e:	02ad      	mov.n	a10, a2
40081510:	03bd      	mov.n	a11, a3
40081512:	04cd      	mov.n	a12, a4
40081514:	05dd      	mov.n	a13, a5
40081516:	0008e0        	callx8	a8
40081519:	6a7b      	addi.n	a6, a10, 7
4008151b:	fec381        	l32r	a8, 40081028 <run+0xfe8> (40081048 <gz_crc>)
4008151e:	02ad      	mov.n	a10, a2
40081520:	03bd      	mov.n	a11, a3
40081522:	05cd      	mov.n	a12, a5
40081524:	0008e0        	callx8	a8
40081527:	0a5d      	mov.n	a5, a10
40081529:	887c      	movi.n	a8, -8
4008152b:	10b680        	and	a11, a6, a8
4008152e:	f4c050        	extui	a12, a5, 0, 16
40081531:	061c      	movi.n	a6, 16
40081533:	febe21        	l32r	a2, 4008102c <run+0xfec> (4008188c <gz_put>)
40081536:	04ad      	mov.n	a10, a4
40081538:	06dd      	mov.n	a13, a6
4008153a:	0002e0        	callx8	a2
4008153d:	0abd      	mov.n	a11, a10
4008153f:	400600        	ssr	a6
40081542:	91c050        	srl	a12, a5
40081545:	04ad      	mov.n	a10, a4
40081547:	06dd      	mov.n	a13, a6
40081549:	0002e0        	callx8	a2
4008154c:	0abd      	mov.n	a11, a10
4008154e:	04ad      	mov.n	a10, a4
40081550:	03cd      	mov.n	a12, a3
40081552:	06dd      	mov.n	a13, a6
40081554:	0002e0        	callx8	a2
40081557:	0abd      	mov.n	a11, a10
40081559:	04ad      	mov.n	a10, a4
4008155b:	07cd      	mov.n	a12, a7
4008155d:	06dd      	mov.n	a13, a6
4008155f:	0002e0        	callx8	a2
40081562:	4123a0        	srli	a2, a10, 3
40081565:	f01d      	retw.n
	...

40081568 <gz_unpack>:
40081568:	008136        	entry	a1, 64
4008156b:	485c      	movi.n	a8, 84
4008156d:	02b387        	bgeu	a3, a8, 40081573 <gz_unpack+0xb>
40081570:	008f06        	j	400817b0 <gz_unpack+0x248>
40081573:	090c      	movi.n	a9, 0
40081575:	385c      	movi.n	a8, 83
40081577:	feae61        	l32r	a6, 40081030 <run+0xff0> (3ffb4120 <corpus+0x4120>)
4008157a:	feafb1        	l32r	a11, 40081038 <run+0xff8> (1fffffff <corpus-0x1ffb0001>)
4008157d:	4159      	s32i.n	a5, a1, 16
4008157f:	3129      	s32i.n	a2, a1, 12
40081581:	2169      	s32i.n	a6, a1, 8
40081583:	1139      	s32i.n	a3, a1, 4
40081585:	000286        	j	40081593 <gz_unpack+0x2b>
40081588:	004ce2        	s8i	a14, a12, 0
4008158b:	991b      	addi.n	a9, a9, 1
4008158d:	023837        	bltu	a8, a3, 40081593 <gz_unpack+0x2b>
40081590:	008706        	j	400817b0 <gz_unpack+0x248>
40081593:	41a380        	srli	a10, a8, 3
40081596:	a2aa      	add.n	a10, a2, a10
40081598:	001aa2        	l16ui	a10, a10, 0
4008159b:	24c080        	extui	a12, a8, 0, 3
4008159e:	400c00        	ssr	a12
400815a1:	91a0a0        	srl	a10, a10
400815a4:	84a0a0        	extui	a10, a10, 0, 9
400815a7:	90aa60        	addx2	a10, a10, a6
400815aa:	001aa2        	l16ui	a10, a10, 0
400815ad:	41cca0        	srli	a12, a10, 12
400815b0:	88ca      	add.n	a8, a8, a12
400815b2:	84e0a0        	extui	a14, a10, 0, 9
400815b5:	17fef6        	bgeui	a14, 0x100, 400815d0 <gz_unpack+0x68>
400815b8:	023957        	bltu	a9, a5, 400815be <gz_unpack+0x56>
400815bb:	007c46        	j	400817b0 <gz_unpack+0x248>
400815be:	10a9b0        	and	a10, a9, a11
400815c1:	c4aa      	add.n	a12, a4, a10
400815c3:	14a090        	extui	a10, a9, 0, 2
400815c6:	fbea56        	bnez	a10, 40081588 <gz_unpack+0x20>
400815c9:	0a0c      	movi.n	a10, 0
400815cb:	0ca9      	s32i.n	a10, a12, 0
400815cd:	ffedc6        	j	40081588 <gz_unpack+0x20>
400815d0:	1da1d2        	movi	a13, 0x11d
400815d3:	02bde7        	bgeu	a13, a14, 400815d9 <gz_unpack+0x71>
400815d6:	007586        	j	400817b0 <gz_unpack+0x248>
400815d9:	02fe66        	bnei	a14, 0x100, 400815df <gz_unpack+0x77>
400815dc:	007506        	j	400817b4 <gz_unpack+0x24c>
400815df:	ffaef2        	movi	a15, 0xfffffeff
400815e2:	1c0c      	movi.n	a12, 1
400815e4:	021ed7        	beq	a14, a13, 400815ea <gz_unpack+0x82>
400815e7:	002d46        	j	400816a0 <gz_unpack+0x138>
400815ea:	02a1d2        	movi	a13, 0x102
400815ed:	f7aea2        	movi	a10, 0xfffffef7
400815f0:	aeaa      	add.n	a10, a14, a10
400815f2:	471c      	movi.n	a7, 20
400815f4:	08ba77        	bgeu	a10, a7, 40081600 <gz_unpack+0x98>
400815f7:	aefa      	add.n	a10, a14, a15
400815f9:	41a2a0        	srli	a10, a10, 2
400815fc:	8a8a      	add.n	a8, a10, a8
400815fe:	880b      	addi.n	a8, a8, -1
40081600:	44f080        	extui	a15, a8, 0, 5
40081603:	41a580        	srli	a10, a8, 5
40081606:	a07a20        	addx4	a7, a10, a2
40081609:	07a8      	l32i.n	a10, a7, 0
4008160b:	400f00        	ssr	a15
4008160e:	91e0a0        	srl	a14, a10
40081611:	ca1c      	movi.n	a10, 28
40081613:	0f3fa7        	bltu	a15, a10, 40081626 <gz_unpack+0xbe>
40081616:	0a2c      	movi.n	a10, 32
40081618:	c0aaf0        	sub	a10, a10, a15
4008161b:	17f8      	l32i.n	a15, a7, 4
4008161d:	401a00        	ssl	a10
40081620:	a1af00        	sll	a10, a15
40081623:	20eea0        	or	a14, a14, a10
40081626:	44a0e0        	extui	a10, a14, 0, 5
40081629:	ffa0e2        	movi	a14, 255
4008162c:	10aae0        	and	a10, a10, a14
4008162f:	fe75e1        	l32r	a14, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081632:	aeaa      	add.n	a10, a14, a10
40081634:	000aa2        	l8ui	a10, a10, 0
40081637:	41f3a0        	srli	a15, a10, 3
4008163a:	da1c      	movi.n	a10, 29
4008163c:	02baf7        	bgeu	a10, a15, 40081642 <gz_unpack+0xda>
4008163f:	005b46        	j	400817b0 <gz_unpack+0x248>
40081642:	885b      	addi.n	a8, a8, 5
40081644:	764fb6        	bltui	a15, 4, 400816be <gz_unpack+0x156>
40081647:	41a1f0        	srli	a10, a15, 1
4008164a:	ea0b      	addi.n	a14, a10, -1
4008164c:	04a0f0        	extui	a10, a15, 0, 1
4008164f:	aa2b      	addi.n	a10, a10, 2
40081651:	401e00        	ssl	a14
40081654:	a13a00        	sll	a3, a10
40081657:	41a580        	srli	a10, a8, 5
4008165a:	a06a20        	addx4	a6, a10, a2
4008165d:	0678      	l32i.n	a7, a6, 0
4008165f:	44a080        	extui	a10, a8, 0, 5
40081662:	400a00        	ssr	a10
40081665:	917070        	srl	a7, a7
40081668:	5aea      	add.n	a5, a10, a14
4008166a:	1f2c      	movi.n	a15, 33
4008166c:	0f35f7        	bltu	a5, a15, 4008167f <gz_unpack+0x117>
4008166f:	0f2c      	movi.n	a15, 32
40081671:	c0afa0        	sub	a10, a15, a10
40081674:	16f8      	l32i.n	a15, a6, 4
40081676:	401a00        	ssl	a10
40081679:	a1af00        	sll	a10, a15
4008167c:	2077a0        	or	a7, a7, a10
4008167f:	4158      	l32i.n	a5, a1, 16
40081681:	2168      	l32i.n	a6, a1, 8
40081683:	88ea      	add.n	a8, a8, a14
40081685:	1a0c      	movi.n	a10, 1
40081687:	401e00        	ssl	a14
4008168a:	a1aa00        	sll	a10, a10
4008168d:	aa0b      	addi.n	a10, a10, -1
4008168f:	10a7a0        	and	a10, a7, a10
40081692:	a3aa      	add.n	a10, a3, a10
40081694:	ea1b      	addi.n	a14, a10, 1
40081696:	1138      	l32i.n	a3, a1, 4
40081698:	3128      	l32i.n	a2, a1, 12
4008169a:	28b9e7        	bgeu	a9, a14, 400816c6 <gz_unpack+0x15e>
4008169d:	0043c6        	j	400817b0 <gz_unpack+0x248>
400816a0:	09a1a2        	movi	a10, 0x109
400816a3:	023ea7        	bltu	a14, a10, 400816a9 <gz_unpack+0x141>
400816a6:	0028c6        	j	4008174d <gz_unpack+0x1e5>
400816a9:	02afa2        	movi	a10, -254
400816ac:	deaa      	add.n	a13, a14, a10
400816ae:	f7aea2        	movi	a10, 0xfffffef7
400816b1:	aeaa      	add.n	a10, a14, a10
400816b3:	471c      	movi.n	a7, 20
400816b5:	023a77        	bltu	a10, a7, 400816bb <gz_unpack+0x153>
400816b8:	ffd106        	j	40081600 <gz_unpack+0x98>
400816bb:	ffce06        	j	400815f7 <gz_unpack+0x8f>
400816be:	ef1b      	addi.n	a14, a15, 1
400816c0:	02b9e7        	bgeu	a9, a14, 400816c6 <gz_unpack+0x15e>
400816c3:	003a46        	j	400817b0 <gz_unpack+0x248>
400816c6:	c0a590        	sub	a10, a5, a9
400816c9:	02bad7        	bgeu	a10, a13, 400816cf <gz_unpack+0x167>
400816cc:	003806        	j	400817b0 <gz_unpack+0x248>
400816cf:	ebad16        	beqz	a13, 4008158d <gz_unpack+0x25>
400816d2:	20a9d0        	or	a10, a9, a13
400816d5:	fe57f1        	l32r	a15, 40081034 <run+0xff4> (fffffff <corpus-0x2ffb0001>)
400816d8:	3d3fa7        	bltu	a15, a10, 40081719 <gz_unpack+0x1b1>
400816db:	ae0b      	addi.n	a10, a14, -1
400816dd:	38ba97        	bgeu	a10, a9, 40081719 <gz_unpack+0x1b1>
400816e0:	035d16        	beqz	a13, 40081719 <gz_unpack+0x1b1>
400816e3:	a49a      	add.n	a10, a4, a9
400816e5:	c0cae0        	sub	a12, a10, a14
400816e8:	99da      	add.n	a9, a9, a13
400816ea:	60e090        	neg	a14, a9
400816ed:	3f0c      	movi.n	a15, 3
400816ef:	10eef0        	and	a14, a14, a15
400816f2:	000086        	j	400816f8 <gz_unpack+0x190>
400816f5:	0020f0        	nop
400816f8:	0afd      	mov.n	a15, a10
400816fa:	098d76        	loop	a13, 40081707 <gz_unpack+0x19f>
400816fd:	000c72        	l8ui	a7, a12, 0
40081700:	cc1b      	addi.n	a12, a12, 1
40081702:	004f72        	s8i	a7, a15, 0
40081705:	ff1b      	addi.n	a15, a15, 1
40081707:	00be16        	beqz	a14, 40081716 <gz_unpack+0x1ae>
4008170a:	070c      	movi.n	a7, 0
4008170c:	004f72        	s8i	a7, a15, 0
4008170f:	ff1b      	addi.n	a15, a15, 1
40081711:	ee0b      	addi.n	a14, a14, -1
40081713:	ff5e56        	bnez	a14, 4008170c <gz_unpack+0x1a4>
40081716:	ff9cc6        	j	4008158d <gz_unpack+0x25>
40081719:	dd0b      	addi.n	a13, a13, -1
4008171b:	60e0e0        	neg	a14, a14
4008171e:	000186        	j	40081728 <gz_unpack+0x1c0>
40081721:	dd0b      	addi.n	a13, a13, -1
40081723:	991b      	addi.n	a9, a9, 1
40081725:	e64f16        	beqz	a15, 4008158d <gz_unpack+0x25>
40081728:	10a9b0        	and	a10, a9, a11
4008172b:	f4aa      	add.n	a15, a4, a10
4008172d:	ae9a      	add.n	a10, a14, a9
4008172f:	a4aa      	add.n	a10, a4, a10
40081731:	000a72        	l8ui	a7, a10, 0
40081734:	14a090        	extui	a10, a9, 0, 2
40081737:	003a56        	bnez	a10, 4008173e <gz_unpack+0x1d6>
4008173a:	0a0c      	movi.n	a10, 0
4008173c:	0fa9      	s32i.n	a10, a15, 0
4008173e:	004f72        	s8i	a7, a15, 0
40081741:	0a0c      	movi.n	a10, 0
40081743:	0cfd      	mov.n	a15, a12
40081745:	d89da7        	bne	a13, a10, 40081721 <gz_unpack+0x1b9>
40081748:	0afd      	mov.n	a15, a10
4008174a:	fff4c6        	j	40081721 <gz_unpack+0x1b9>
4008174d:	aefa      	add.n	a10, a14, a15
4008174f:	41d2a0        	srli	a13, a10, 2
40081752:	dd0b      	addi.n	a13, a13, -1
40081754:	14a0a0        	extui	a10, a10, 0, 2
40081757:	aa4b      	addi.n	a10, a10, 4
40081759:	401d00        	ssl	a13
4008175c:	a1aa00        	sll	a10, a10
4008175f:	01a9      	s32i.n	a10, a1, 0
40081761:	41a580        	srli	a10, a8, 5
40081764:	a02a20        	addx4	a2, a10, a2
40081767:	0268      	l32i.n	a6, a2, 0
40081769:	44a080        	extui	a10, a8, 0, 5
4008176c:	400a00        	ssr	a10
4008176f:	916060        	srl	a6, a6
40081772:	5ada      	add.n	a5, a10, a13
40081774:	172c      	movi.n	a7, 33
40081776:	0f3577        	bltu	a5, a7, 40081789 <gz_unpack+0x221>
40081779:	072c      	movi.n	a7, 32
4008177b:	c0a7a0        	sub	a10, a7, a10
4008177e:	1278      	l32i.n	a7, a2, 4
40081780:	401a00        	ssl	a10
40081783:	a1a700        	sll	a10, a7
40081786:	2066a0        	or	a6, a6, a10
40081789:	401d00        	ssl	a13
4008178c:	a1ac00        	sll	a10, a12
4008178f:	aa0b      	addi.n	a10, a10, -1
40081791:	10a6a0        	and	a10, a6, a10
40081794:	01d8      	l32i.n	a13, a1, 0
40081796:	adaa      	add.n	a10, a13, a10
40081798:	da3b      	addi.n	a13, a10, 3
4008179a:	4158      	l32i.n	a5, a1, 16
4008179c:	3128      	l32i.n	a2, a1, 12
4008179e:	2168      	l32i.n	a6, a1, 8
400817a0:	f7aea2        	movi	a10, 0xfffffef7
400817a3:	aeaa      	add.n	a10, a14, a10
400817a5:	471c      	movi.n	a7, 20
400817a7:	02ba77        	bgeu	a10, a7, 400817ad <gz_unpack+0x245>
400817aa:	ff9246        	j	400815f7 <gz_unpack+0x8f>
400817ad:	ff93c6        	j	40081600 <gz_unpack+0x98>
400817b0:	020c      	movi.n	a2, 0
400817b2:	f01d      	retw.n
400817b4:	0b0c      	movi.n	a11, 0
400817b6:	1a0c      	movi.n	a10, 1
400817b8:	0acd      	mov.n	a12, a10
400817ba:	111597        	beq	a5, a9, 400817cf <gz_unpack+0x267>
400817bd:	0bcd      	mov.n	a12, a11
400817bf:	419330        	srli	a9, a3, 3
400817c2:	887b      	addi.n	a8, a8, 7
400817c4:	418380        	srli	a8, a8, 3
400817c7:	0f9897        	bne	a8, a9, 400817da <gz_unpack+0x272>
400817ca:	102ca0        	and	a2, a12, a10
400817cd:	f01d      	retw.n
400817cf:	419330        	srli	a9, a3, 3
400817d2:	887b      	addi.n	a8, a8, 7
400817d4:	418380        	srli	a8, a8, 3
400817d7:	ef1897        	beq	a8, a9, 400817ca <gz_unpack+0x262>
400817da:	0bad      	mov.n	a10, a11
400817dc:	102ca0        	and	a2, a12, a10
400817df:	f01d      	retw.n
400817e1:	000000        	ill

400817e4 <gz_decode>:
400817e4:	006136        	entry	a1, 48
400817e7:	ecc382        	addi	a8, a3, -20
400817ea:	fe1491        	l32r	a9, 4008103c <run+0xffc> (1fec <corpus-0x3ffae014>)
400817ed:	02b987        	bgeu	a9, a8, 400817f3 <gz_decode+0xf>
400817f0:	002106        	j	40081878 <gz_decode+0x94>
400817f3:	0268      	l32i.n	a6, a2, 0
400817f5:	0b5c      	movi.n	a11, 80
400817f7:	3c0c      	movi.n	a12, 3
400817f9:	fe1171        	l32r	a7, 40081040 <run+0x1000> (400818f8 <gz_get>)
400817fc:	02ad      	mov.n	a10, a2
400817fe:	0007e0        	callx8	a7
40081801:	fe0681        	l32r	a8, 4008101c <run+0xfdc> (88b1f <corpus-0x3ff274e1>)
40081804:	709687        	bne	a6, a8, 40081878 <gz_decode+0x94>
40081807:	6d3a66        	bnei	a10, 3, 40081878 <gz_decode+0x94>
4008180a:	086c      	movi.n	a8, -32
4008180c:	b0b380        	addx8	a11, a3, a8
4008180f:	061c      	movi.n	a6, 16
40081811:	02ad      	mov.n	a10, a2
40081813:	06cd      	mov.n	a12, a6
40081815:	0007e0        	callx8	a7
40081818:	21a9      	s32i.n	a10, a1, 8
4008181a:	087c      	movi.n	a8, -16
4008181c:	b0b380        	addx8	a11, a3, a8
4008181f:	02ad      	mov.n	a10, a2
40081821:	06cd      	mov.n	a12, a6
40081823:	0007e0        	callx8	a7
40081826:	2198      	l32i.n	a9, a1, 8
40081828:	fdfc81        	l32r	a8, 40081018 <run+0xfd8> (1000 <corpus-0x3ffaf000>)
4008182b:	493897        	bltu	a8, a9, 40081878 <gz_decode+0x94>
4008182e:	046a56        	bnez	a10, 40081878 <gz_decode+0x94>
40081831:	c0af82        	movi	a8, -64
40081834:	b06380        	addx8	a6, a3, a8
40081837:	fe0381        	l32r	a8, 40081044 <run+0x1004> (40081568 <gz_unpack>)
4008183a:	02ad      	mov.n	a10, a2
4008183c:	06bd      	mov.n	a11, a6
4008183e:	04cd      	mov.n	a12, a4
40081840:	093d      	mov.n	a3, a9
40081842:	03dd      	mov.n	a13, a3
40081844:	0008e0        	callx8	a8
40081847:	02da16        	beqz	a10, 40081878 <gz_decode+0x94>
4008184a:	0c1c      	movi.n	a12, 16
4008184c:	01c9      	s32i.n	a12, a1, 0
4008184e:	02ad      	mov.n	a10, a2
40081850:	06bd      	mov.n	a11, a6
40081852:	0007e0        	callx8	a7
40081855:	11a9      	s32i.n	a10, a1, 4
40081857:	10c6b2        	addi	a11, a6, 16
4008185a:	02ad      	mov.n	a10, a2
4008185c:	01c8      	l32i.n	a12, a1, 0
4008185e:	0007e0        	callx8	a7
40081861:	118a00        	slli	a8, a10, 16
40081864:	1198      	l32i.n	a9, a1, 4
40081866:	207980        	or	a7, a9, a8
40081869:	fdef81        	l32r	a8, 40081028 <run+0xfe8> (40081048 <gz_crc>)
4008186c:	04ad      	mov.n	a10, a4
4008186e:	03bd      	mov.n	a11, a3
40081870:	05cd      	mov.n	a12, a5
40081872:	0008e0        	callx8	a8
40081875:	031a77        	beq	a10, a7, 4008187c <gz_decode+0x98>
40081878:	020c      	movi.n	a2, 0
4008187a:	f01d      	retw.n
4008187c:	120c      	movi.n	a2, 1
4008187e:	f01d      	retw.n

40081880 <gz_byte>:
40081880:	004136        	entry	a1, 32
40081883:	823a      	add.n	a8, a2, a3
40081885:	000822        	l8ui	a2, a8, 0
40081888:	f01d      	retw.n
	...

4008188c <gz_put>:
4008188c:	004136        	entry	a1, 32
4008188f:	449030        	extui	a9, a3, 0, 5
40081892:	418530        	srli	a8, a3, 5
40081895:	a08820        	addx4	a8, a8, a2
40081898:	003956        	bnez	a9, 4008189f <gz_put+0x13>
4008189b:	0a0c      	movi.n	a10, 0
4008189d:	08a9      	s32i.n	a10, a8, 0
4008189f:	401900        	ssl	a9
400818a2:	a1a400        	sll	a10, a4
400818a5:	08b8      	l32i.n	a11, a8, 0
400818a7:	20aba0        	or	a10, a11, a10
400818aa:	08a9      	s32i.n	a10, a8, 0
400818ac:	a95a      	add.n	a10, a9, a5
400818ae:	1b2c      	movi.n	a11, 33
400818b0:	0c3ab7        	bltu	a10, a11, 400818c0 <gz_put+0x34>
400818b3:	0a2c      	movi.n	a10, 32
400818b5:	c09a90        	sub	a9, a10, a9
400818b8:	400900        	ssr	a9
400818bb:	919040        	srl	a9, a4
400818be:	1899      	s32i.n	a9, a8, 4
400818c0:	235a      	add.n	a2, a3, a5
400818c2:	f01d      	retw.n

400818c4 <gz_match>:
400818c4:	004136        	entry	a1, 32
400818c7:	25b357        	bgeu	a3, a5, 400818f0 <gz_match+0x2c>
400818ca:	924a      	add.n	a9, a2, a4
400818cc:	a23a      	add.n	a10, a2, a3
400818ce:	180c      	movi.n	a8, 1
400818d0:	01a1b2        	movi	a11, 0x101
400818d3:	082d      	mov.n	a2, a8
400818d5:	820b      	addi.n	a8, a2, -1
400818d7:	c98a      	add.n	a12, a9, a8
400818d9:	000cc2        	l8ui	a12, a12, 0
400818dc:	da8a      	add.n	a13, a10, a8
400818de:	000dd2        	l8ui	a13, a13, 0
400818e1:	0f9dc7        	bne	a13, a12, 400818f4 <gz_match+0x30>
400818e4:	063b27        	bltu	a11, a2, 400818ee <gz_match+0x2a>
400818e7:	c32a      	add.n	a12, a3, a2
400818e9:	821b      	addi.n	a8, a2, 1
400818eb:	e43c57        	bltu	a12, a5, 400818d3 <gz_match+0xf>
400818ee:	f01d      	retw.n
400818f0:	020c      	movi.n	a2, 0
400818f2:	f01d      	retw.n
400818f4:	082d      	mov.n	a2, a8
400818f6:	f01d      	retw.n

400818f8 <gz_get>:
400818f8:	004136        	entry	a1, 32
400818fb:	418530        	srli	a8, a3, 5
400818fe:	a09820        	addx4	a9, a8, a2
40081901:	0988      	l32i.n	a8, a9, 0
40081903:	44a030        	extui	a10, a3, 0, 5
40081906:	400a00        	ssr	a10
40081909:	918080        	srl	a8, a8
4008190c:	ba4a      	add.n	a11, a10, a4
4008190e:	1c2c      	movi.n	a12, 33
40081910:	0f3bc7        	bltu	a11, a12, 40081923 <gz_get+0x2b>
40081913:	0b2c      	movi.n	a11, 32
40081915:	c0aba0        	sub	a10, a11, a10
40081918:	1998      	l32i.n	a9, a9, 4
4008191a:	401a00        	ssl	a10
4008191d:	a19900        	sll	a9, a9
40081920:	208890        	or	a8, a8, a9
40081923:	190c      	movi.n	a9, 1
40081925:	401400        	ssl	a4
40081928:	a19900        	sll	a9, a9
4008192b:	990b      	addi.n	a9, a9, -1
4008192d:	102890        	and	a2, a8, a9
40081930:	f01d      	retw.n
	...

40081934 <gz_read_length>:
40081934:	004136        	entry	a1, 32
40081937:	1da182        	movi	a8, 0x11d
4008193a:	049487        	bne	a4, a8, 40081942 <gz_read_length+0xe>
4008193d:	02a122        	movi	a2, 0x102
40081940:	f01d      	retw.n
40081942:	09a182        	movi	a8, 0x109
40081945:	06b487        	bgeu	a4, a8, 4008194f <gz_read_length+0x1b>
40081948:	02af82        	movi	a8, -254
4008194b:	248a      	add.n	a2, a4, a8
4008194d:	f01d      	retw.n
4008194f:	ffae82        	movi	a8, 0xfffffeff
40081952:	948a      	add.n	a9, a4, a8
40081954:	418290        	srli	a8, a9, 2
40081957:	880b      	addi.n	a8, a8, -1
40081959:	149090        	extui	a9, a9, 0, 2
4008195c:	994b      	addi.n	a9, a9, 4
4008195e:	401800        	ssl	a8
40081961:	a19900        	sll	a9, a9
40081964:	41a530        	srli	a10, a3, 5
40081967:	a0ba20        	addx4	a11, a10, a2
4008196a:	0ba8      	l32i.n	a10, a11, 0
4008196c:	44c030        	extui	a12, a3, 0, 5
4008196f:	400c00        	ssr	a12
40081972:	91a0a0        	srl	a10, a10
40081975:	dc8a      	add.n	a13, a12, a8
40081977:	1e2c      	movi.n	a14, 33
40081979:	0f3de7        	bltu	a13, a14, 4008198c <gz_read_length+0x58>
4008197c:	0d2c      	movi.n	a13, 32
4008197e:	c0cdc0        	sub	a12, a13, a12
40081981:	1bb8      	l32i.n	a11, a11, 4
40081983:	401c00        	ssl	a12
40081986:	a1bb00        	sll	a11, a11
40081989:	20aab0        	or	a10, a10, a11
4008198c:	1b0c      	movi.n	a11, 1
4008198e:	401800        	ssl	a8
40081991:	a18b00        	sll	a8, a11
40081994:	880b      	addi.n	a8, a8, -1
40081996:	108a80        	and	a8, a10, a8
40081999:	898a      	add.n	a8, a9, a8
4008199b:	283b      	addi.n	a2, a8, 3
4008199d:	f01d      	retw.n
