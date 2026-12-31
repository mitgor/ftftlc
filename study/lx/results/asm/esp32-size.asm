
build/lx/esp32-size.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40080000 <_start-0x8>:
40080000:	0004000f 	
40080004:	3ffef000 	

40080008 <_start>:
40080008:	fffe21        	l32r	a2, 40080000 <scratch+0xbfe7c> (4000f <corpus-0x3ff6fff1>)
4008000b:	13e620        	wsr.ps	a2
4008000e:	002010        	rsync
40080011:	fffc11        	l32r	a1, 40080004 <scratch+0xbfe80> (3ffef000 <scratch+0x2ee7c>)
40080014:	0002a5        	call8	40080040 <run>
40080017:	007000        	waiti	0
4008001a:	ffff06        	j	4008001a <_start+0x12>
4008001d:	00          	.byte	00
4008001e:	00          	.byte	00
4008001f:	00          	.byte	00
40080020:	3ffb0000 	
40080024:	3ffb4164 	
40080028:	3ffc0184 	
4008002c:	00001000 	
40080030:	00002008 	
40080034:	00003008 	
40080038:	3ffb4160 	
4008003c:	00001234 	

40080040 <run>:
40080040:	004136        	entry	a1, 32
40080043:	fff761        	l32r	a6, 40080020 <_start+0x18> (3ffb0000 <corpus>)
40080046:	fff771        	l32r	a7, 40080024 <_start+0x1c> (3ffb4164 <output>)
40080049:	fff721        	l32r	a2, 40080028 <_start+0x20> (3ffc0184 <scratch>)
4008004c:	fff931        	l32r	a3, 40080030 <_start+0x28> (2008 <corpus-0x3ffadff8>)
4008004f:	fff941        	l32r	a4, 40080034 <_start+0x2c> (3008 <corpus-0x3ffacff8>)
40080052:	578b      	addi.n	a5, a7, 8
40080054:	fff5d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0184 <scratch>)
40080057:	fff5b1        	l32r	a11, 4008002c <_start+0x24> (1000 <corpus-0x3ffaf000>)
4008005a:	05cd      	mov.n	a12, a5
4008005c:	06ad      	mov.n	a10, a6
4008005e:	0141e5        	call8	4008147c <gz_encode>
40080061:	fff1d1        	l32r	a13, 40080028 <_start+0x20> (3ffc0184 <scratch>)
40080064:	07a9      	s32i.n	a10, a7, 0
40080066:	0abd      	mov.n	a11, a10
40080068:	c73a      	add.n	a12, a7, a3
4008006a:	20a550        	or	a10, a5, a5
4008006d:	016ee5        	call8	4008175c <gz_decode>
40080070:	17a9      	s32i.n	a10, a7, 4
40080072:	774a      	add.n	a7, a7, a4
40080074:	10d662        	addmi	a6, a6, 0x1000
40080077:	d79727        	bne	a7, a2, 40080052 <run+0x12>
4008007a:	ffef81        	l32r	a8, 40080038 <_start+0x30> (3ffb4160 <finished>)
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
4008100f:	120c00        	andbc	b0, b12, b0
40081012:	4008      	l32i.n	a0, a0, 16
40081014:	0812a4        	lsi	f10, a2, 32
40081017:	100040        	and	a0, a0, a4
4008101a:	1f0000        	f64cmph	a0, a0, a0, 1
4008101d:	088b      	addi.n	a0, a8, 8
4008101f:	ff0000        	f64cmph	a0, a0, a0, 15
40081022:	8c0000        	lsi	f0, a0, 0x230
40081025:	400813        	lsi	f1, a8, 0x100
40081028:	1048      	l32i.n	a4, a0, 4
4008102a:	4008      	l32i.n	a0, a0, 16
4008102c:	081804        	mula.dd.ll.ldinc	m1, a8, m0, m2
4008102f:	412040        	srli	a2, a4, 0
40081032:	3ffb      	addi.n	a3, a15, 15
40081034:	ff          	.byte	0xff
40081035:	ff          	.byte	0xff
40081036:	ff          	.byte	0xff
40081037:	0f          	.byte	0xf
40081038:	ff          	.byte	0xff
40081039:	ff          	.byte	0xff
4008103a:	ff          	.byte	0xff
4008103b:	1f          	.byte	0x1f
4008103c:	1fec      	bnez.n	a15, 40081061 <gz_crc+0x19>
4008103e:	700000        	lsi	f0, a0, 0x1c0
40081041:	0818      	l32i.n	a1, a8, 0
40081043:	14f440        	extui	a15, a4, 4, 2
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
40081182:	0cb487        	bgeu	a4, a8, 40081192 <gz_symbol+0x16>
40081185:	ff9f81        	l32r	a8, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081188:	848a      	add.n	a8, a4, a8
4008118a:	300882        	l8ui	a8, a8, 48
4008118d:	890c      	movi.n	a9, 8
4008118f:	000cc6        	j	400811c6 <gz_symbol+0x4a>
40081192:	14f4f6        	bgeui	a4, 0x100, 400811aa <gz_symbol+0x2e>
40081195:	ff9b81        	l32r	a8, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081198:	848a      	add.n	a8, a4, a8
4008119a:	000882        	l8ui	a8, a8, 0
4008119d:	1188f0        	slli	a8, a8, 1
400811a0:	190c      	movi.n	a9, 1
400811a2:	208890        	or	a8, a8, a9
400811a5:	990c      	movi.n	a9, 9
400811a7:	0006c6        	j	400811c6 <gz_symbol+0x4a>
400811aa:	18a182        	movi	a8, 0x118
400811ad:	44b487        	bgeu	a4, a8, 400811f5 <gz_symbol+0x79>
400811b0:	ffd482        	addmi	a8, a4, 0xffffff00
400811b3:	ffa092        	movi	a9, 255
400811b6:	108890        	and	a8, a8, a9
400811b9:	ff9291        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400811bc:	898a      	add.n	a8, a9, a8
400811be:	000882        	l8ui	a8, a8, 0
400811c1:	418180        	srli	a8, a8, 1
400811c4:	790c      	movi.n	a9, 7
400811c6:	41a530        	srli	a10, a3, 5
400811c9:	a0aa20        	addx4	a10, a10, a2
400811cc:	44b030        	extui	a11, a3, 0, 5
400811cf:	01cb16        	beqz	a11, 400811ef <gz_symbol+0x73>
400811d2:	0ac8      	l32i.n	a12, a10, 0
400811d4:	401b00        	ssl	a11
400811d7:	a1d800        	sll	a13, a8
400811da:	20ccd0        	or	a12, a12, a13
400811dd:	0ac9      	s32i.n	a12, a10, 0
400811df:	0d2c      	movi.n	a13, 32
400811e1:	c0bdb0        	sub	a11, a13, a11
400811e4:	09bb97        	bgeu	a11, a9, 400811f1 <gz_symbol+0x75>
400811e7:	91d080        	srl	a13, a8
400811ea:	1ad9      	s32i.n	a13, a10, 4
400811ec:	000046        	j	400811f1 <gz_symbol+0x75>
400811ef:	0a89      	s32i.n	a8, a10, 0
400811f1:	239a      	add.n	a2, a3, a9
400811f3:	f01d      	retw.n
400811f5:	a8c482        	addi	a8, a4, -88
400811f8:	ffa092        	movi	a9, 255
400811fb:	108890        	and	a8, a8, a9
400811fe:	ff8191        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081201:	898a      	add.n	a8, a9, a8
40081203:	000882        	l8ui	a8, a8, 0
40081206:	ffe0c6        	j	4008118d <gz_symbol+0x11>
40081209:	000000        	ill

4008120c <gz_length>:
4008120c:	004136        	entry	a1, 32
4008120f:	02a182        	movi	a8, 0x102
40081212:	059487        	bne	a4, a8, 4008121b <gz_length+0xf>
40081215:	1da1c2        	movi	a12, 0x11d
40081218:	000286        	j	40081226 <gz_length+0x1a>
4008121b:	fdc462        	addi	a6, a4, -3
4008121e:	1286f6        	bgeui	a6, 8, 40081234 <gz_length+0x28>
40081221:	fea082        	movi	a8, 254
40081224:	c48a      	add.n	a12, a4, a8
40081226:	ff7881        	l32r	a8, 40081008 <run+0xfc8> (4008117c <gz_symbol>)
40081229:	02ad      	mov.n	a10, a2
4008122b:	03bd      	mov.n	a11, a3
4008122d:	0008e0        	callx8	a8
40081230:	0a2d      	mov.n	a2, a10
40081232:	f01d      	retw.n
40081234:	418160        	srli	a8, a6, 1
40081237:	150c      	movi.n	a5, 1
40081239:	057d      	mov.n	a7, a5
4008123b:	0c88b6        	bltui	a8, 8, 4008124b <gz_length+0x3f>
4008123e:	081c      	movi.n	a8, 16
40081240:	208680        	or	a8, a6, a8
40081243:	40f880        	nsau	a8, a8
40081246:	d91c      	movi.n	a9, 29
40081248:	c07980        	sub	a7, a9, a8
4008124b:	400700        	ssr	a7
4008124e:	918060        	srl	a8, a6
40081251:	a08780        	addx4	a8, a7, a8
40081254:	01a192        	movi	a9, 0x101
40081257:	c89a      	add.n	a12, a8, a9
40081259:	ff6b81        	l32r	a8, 40081008 <run+0xfc8> (4008117c <gz_symbol>)
4008125c:	02ad      	mov.n	a10, a2
4008125e:	03bd      	mov.n	a11, a3
40081260:	0008e0        	callx8	a8
40081263:	401700        	ssl	a7
40081266:	a18500        	sll	a8, a5
40081269:	880b      	addi.n	a8, a8, -1
4008126b:	108680        	and	a8, a6, a8
4008126e:	44b0a0        	extui	a11, a10, 0, 5
40081271:	4195a0        	srli	a9, a10, 5
40081274:	a09920        	addx4	a9, a9, a2
40081277:	003b56        	bnez	a11, 4008127e <gz_length+0x72>
4008127a:	0c0c      	movi.n	a12, 0
4008127c:	09c9      	s32i.n	a12, a9, 0
4008127e:	401b00        	ssl	a11
40081281:	a1c800        	sll	a12, a8
40081284:	09d8      	l32i.n	a13, a9, 0
40081286:	20cdc0        	or	a12, a13, a12
40081289:	09c9      	s32i.n	a12, a9, 0
4008128b:	cb7a      	add.n	a12, a11, a7
4008128d:	1d2c      	movi.n	a13, 33
4008128f:	0c3cd7        	bltu	a12, a13, 4008129f <gz_length+0x93>
40081292:	0c2c      	movi.n	a12, 32
40081294:	c0bcb0        	sub	a11, a12, a11
40081297:	400b00        	ssr	a11
4008129a:	918080        	srl	a8, a8
4008129d:	1989      	s32i.n	a8, a9, 4
4008129f:	2a7a      	add.n	a2, a10, a7
400812a1:	f01d      	retw.n
	...

400812a4 <gz_distance>:
400812a4:	004136        	entry	a1, 32
400812a7:	940b      	addi.n	a9, a4, -1
400812a9:	3d49f6        	bgeui	a9, 4, 400812ea <gz_distance+0x46>
400812ac:	ffa082        	movi	a8, 255
400812af:	108980        	and	a8, a9, a8
400812b2:	ff5491        	l32r	a9, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
400812b5:	898a      	add.n	a8, a9, a8
400812b7:	000882        	l8ui	a8, a8, 0
400812ba:	418380        	srli	a8, a8, 3
400812bd:	419530        	srli	a9, a3, 5
400812c0:	a09920        	addx4	a9, a9, a2
400812c3:	44a030        	extui	a10, a3, 0, 5
400812c6:	01aa16        	beqz	a10, 400812e4 <gz_distance+0x40>
400812c9:	09b8      	l32i.n	a11, a9, 0
400812cb:	401a00        	ssl	a10
400812ce:	a1c800        	sll	a12, a8
400812d1:	20bbc0        	or	a11, a11, a12
400812d4:	09b9      	s32i.n	a11, a9, 0
400812d6:	e4caa2        	addi	a10, a10, -28
400812d9:	009a96        	bltz	a10, 400812e6 <gz_distance+0x42>
400812dc:	91c080        	srl	a12, a8
400812df:	19c9      	s32i.n	a12, a9, 4
400812e1:	000046        	j	400812e6 <gz_distance+0x42>
400812e4:	0989      	s32i.n	a8, a9, 0
400812e6:	235b      	addi.n	a2, a3, 5
400812e8:	f01d      	retw.n
400812ea:	418190        	srli	a8, a9, 1
400812ed:	0f48b6        	bltui	a8, 4, 40081300 <gz_distance+0x5c>
400812f0:	880c      	movi.n	a8, 8
400812f2:	208980        	or	a8, a9, a8
400812f5:	40f880        	nsau	a8, a8
400812f8:	ea1c      	movi.n	a10, 30
400812fa:	c08a80        	sub	a8, a10, a8
400812fd:	000046        	j	40081302 <gz_distance+0x5e>
40081300:	180c      	movi.n	a8, 1
40081302:	400800        	ssr	a8
40081305:	91a090        	srl	a10, a9
40081308:	90a8a0        	addx2	a10, a8, a10
4008130b:	ffa0b2        	movi	a11, 255
4008130e:	10aab0        	and	a10, a10, a11
40081311:	ff3cb1        	l32r	a11, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
40081314:	abaa      	add.n	a10, a11, a10
40081316:	000aa2        	l8ui	a10, a10, 0
40081319:	41c3a0        	srli	a12, a10, 3
4008131c:	44d030        	extui	a13, a3, 0, 5
4008131f:	41a530        	srli	a10, a3, 5
40081322:	a0ea20        	addx4	a14, a10, a2
40081325:	0b0c      	movi.n	a11, 0
40081327:	001d56        	bnez	a13, 4008132c <gz_distance+0x88>
4008132a:	0eb9      	s32i.n	a11, a14, 0
4008132c:	401d00        	ssl	a13
4008132f:	a1ac00        	sll	a10, a12
40081332:	0ef8      	l32i.n	a15, a14, 0
40081334:	20afa0        	or	a10, a15, a10
40081337:	0ea9      	s32i.n	a10, a14, 0
40081339:	cf1c      	movi.n	a15, 28
4008133b:	0a2c      	movi.n	a10, 32
4008133d:	0a3df7        	bltu	a13, a15, 4008134b <gz_distance+0xa7>
40081340:	c0dad0        	sub	a13, a10, a13
40081343:	400d00        	ssr	a13
40081346:	91c0c0        	srl	a12, a12
40081349:	1ec9      	s32i.n	a12, a14, 4
4008134b:	1c0c      	movi.n	a12, 1
4008134d:	401800        	ssl	a8
40081350:	a1cc00        	sll	a12, a12
40081353:	cc0b      	addi.n	a12, a12, -1
40081355:	10c9c0        	and	a12, a9, a12
40081358:	935b      	addi.n	a9, a3, 5
4008135a:	44e090        	extui	a14, a9, 0, 5
4008135d:	41d590        	srli	a13, a9, 5
40081360:	a0dd20        	addx4	a13, a13, a2
40081363:	001e56        	bnez	a14, 40081368 <gz_distance+0xc4>
40081366:	0db9      	s32i.n	a11, a13, 0
40081368:	401e00        	ssl	a14
4008136b:	a1bc00        	sll	a11, a12
4008136e:	0df8      	l32i.n	a15, a13, 0
40081370:	20bfb0        	or	a11, a15, a11
40081373:	0db9      	s32i.n	a11, a13, 0
40081375:	be8a      	add.n	a11, a14, a8
40081377:	1f2c      	movi.n	a15, 33
40081379:	0a3bf7        	bltu	a11, a15, 40081387 <gz_distance+0xe3>
4008137c:	c0aae0        	sub	a10, a10, a14
4008137f:	400a00        	ssr	a10
40081382:	91a0c0        	srl	a10, a12
40081385:	1da9      	s32i.n	a10, a13, 4
40081387:	298a      	add.n	a2, a9, a8
40081389:	f01d      	retw.n
	...

4008138c <gz_block>:
4008138c:	006136        	entry	a1, 48
4008138f:	00a182        	movi	a8, 0x100
40081392:	3159      	s32i.n	a5, a1, 12
40081394:	059d      	mov.n	a9, a5
40081396:	000086        	j	4008139c <gz_block+0x10>
40081399:	0020f0        	nop
4008139c:	0a0c      	movi.n	a10, 0
4008139e:	0a8876        	loop	a8, 400813ac <gz_block+0x20>
400813a1:	09a9      	s32i.n	a10, a9, 0
400813a3:	19a9      	s32i.n	a10, a9, 4
400813a5:	29a9      	s32i.n	a10, a9, 8
400813a7:	39a9      	s32i.n	a10, a9, 12
400813a9:	10c992        	addi	a9, a9, 16
400813ac:	2488      	l32i.n	a8, a4, 8
400813ae:	ff1791        	l32r	a9, 4008100c <run+0xfcc> (30000 <corpus-0x3ff80000>)
400813b1:	208890        	or	a8, a8, a9
400813b4:	2489      	s32i.n	a8, a4, 8
400813b6:	ff1461        	l32r	a6, 40081008 <run+0xfc8> (4008117c <gz_symbol>)
400813b9:	3b5c      	movi.n	a11, 83
400813bb:	0b0316        	beqz	a3, 4008146f <gz_block+0xe3>
400813be:	070c      	movi.n	a7, 0
400813c0:	fba082        	movi	a8, 251
400813c3:	2189      	s32i.n	a8, a1, 8
400813c5:	f81c      	movi.n	a8, 31
400813c7:	1189      	s32i.n	a8, a1, 4
400813c9:	972b      	addi.n	a9, a7, 2
400813cb:	827a      	add.n	a8, a2, a7
400813cd:	023937        	bltu	a9, a3, 400813d3 <gz_block+0x47>
400813d0:	002246        	j	4008145d <gz_block+0xd1>
400813d3:	000892        	l8ui	a9, a8, 0
400813d6:	21a8      	l32i.n	a10, a1, 8
400813d8:	8299a0        	mull	a9, a9, a10
400813db:	0208a2        	l8ui	a10, a8, 2
400813de:	99aa      	add.n	a9, a9, a10
400813e0:	0108a2        	l8ui	a10, a8, 1
400813e3:	11c8      	l32i.n	a12, a1, 4
400813e5:	82aac0        	mull	a10, a10, a12
400813e8:	99aa      	add.n	a9, a9, a10
400813ea:	949090        	extui	a9, a9, 0, 10
400813ed:	31a8      	l32i.n	a10, a1, 12
400813ef:	a0a9a0        	addx4	a10, a9, a10
400813f2:	0a58      	l32i.n	a5, a10, 0
400813f4:	971b      	addi.n	a9, a7, 1
400813f6:	0a99      	s32i.n	a9, a10, 0
400813f8:	061516        	beqz	a5, 4008145d <gz_block+0xd1>
400813fb:	a52a      	add.n	a10, a5, a2
400813fd:	aa0b      	addi.n	a10, a10, -1
400813ff:	0008c2        	l8ui	a12, a8, 0
40081402:	000ad2        	l8ui	a13, a10, 0
40081405:	549cd7        	bne	a12, a13, 4008145d <gz_block+0xd1>
40081408:	51b937        	bgeu	a9, a3, 4008145d <gz_block+0xd1>
4008140b:	c09390        	sub	a9, a3, a9
4008140e:	01a1c2        	movi	a12, 0x101
40081411:	6399c0        	minu	a9, a9, a12
40081414:	0acd      	mov.n	a12, a10
40081416:	000086        	j	4008141c <gz_block+0x90>
40081419:	0020f0        	nop
4008141c:	08dd      	mov.n	a13, a8
4008141e:	0c8976        	loop	a9, 4008142e <gz_block+0xa2>
40081421:	010de2        	l8ui	a14, a13, 1
40081424:	010cf2        	l8ui	a15, a12, 1
40081427:	dd1b      	addi.n	a13, a13, 1
40081429:	019ef7        	bne	a14, a15, 4008142e <gz_block+0xa2>
4008142c:	cc1b      	addi.n	a12, a12, 1
4008142e:	c09ca0        	sub	a9, a12, a10
40081431:	c91b      	addi.n	a12, a9, 1
40081433:	290c      	movi.n	a9, 2
40081435:	24b9c7        	bgeu	a9, a12, 4008145d <gz_block+0xd1>
40081438:	fef681        	l32r	a8, 40081010 <run+0xfd0> (4008120c <gz_length>)
4008143b:	04ad      	mov.n	a10, a4
4008143d:	01c9      	s32i.n	a12, a1, 0
4008143f:	0008e0        	callx8	a8
40081442:	0abd      	mov.n	a11, a10
40081444:	c08750        	sub	a8, a7, a5
40081447:	c81b      	addi.n	a12, a8, 1
40081449:	fef281        	l32r	a8, 40081014 <run+0xfd4> (400812a4 <gz_distance>)
4008144c:	04ad      	mov.n	a10, a4
4008144e:	0008e0        	callx8	a8
40081451:	0abd      	mov.n	a11, a10
40081453:	0188      	l32i.n	a8, a1, 0
40081455:	778a      	add.n	a7, a7, a8
40081457:	14b737        	bgeu	a7, a3, 4008146f <gz_block+0xe3>
4008145a:	ffdac6        	j	400813c9 <gz_block+0x3d>
4008145d:	771b      	addi.n	a7, a7, 1
4008145f:	0008c2        	l8ui	a12, a8, 0
40081462:	04ad      	mov.n	a10, a4
40081464:	0006e0        	callx8	a6
40081467:	0abd      	mov.n	a11, a10
40081469:	02b737        	bgeu	a7, a3, 4008146f <gz_block+0xe3>
4008146c:	ffd646        	j	400813c9 <gz_block+0x3d>
4008146f:	00a1c2        	movi	a12, 0x100
40081472:	04ad      	mov.n	a10, a4
40081474:	0006e0        	callx8	a6
40081477:	0a2d      	mov.n	a2, a10
40081479:	f01d      	retw.n
	...

4008147c <gz_encode>:
4008147c:	004136        	entry	a1, 32
4008147f:	fee681        	l32r	a8, 40081018 <run+0xfd8> (1000 <corpus-0x3ffaf000>)
40081482:	03b837        	bgeu	a8, a3, 40081489 <gz_encode+0xd>
40081485:	020c      	movi.n	a2, 0
40081487:	f01d      	retw.n
40081489:	070c      	movi.n	a7, 0
4008148b:	1479      	s32i.n	a7, a4, 4
4008148d:	fee381        	l32r	a8, 4008101c <run+0xfdc> (88b1f <corpus-0x3ff274e1>)
40081490:	0489      	s32i.n	a8, a4, 0
40081492:	fee381        	l32r	a8, 40081020 <run+0xfe0> (ff00 <corpus-0x3ffa0100>)
40081495:	2489      	s32i.n	a8, a4, 8
40081497:	fee381        	l32r	a8, 40081024 <run+0xfe4> (4008138c <gz_block>)
4008149a:	02ad      	mov.n	a10, a2
4008149c:	03bd      	mov.n	a11, a3
4008149e:	04cd      	mov.n	a12, a4
400814a0:	05dd      	mov.n	a13, a5
400814a2:	0008e0        	callx8	a8
400814a5:	6a7b      	addi.n	a6, a10, 7
400814a7:	fee081        	l32r	a8, 40081028 <run+0xfe8> (40081048 <gz_crc>)
400814aa:	02ad      	mov.n	a10, a2
400814ac:	03bd      	mov.n	a11, a3
400814ae:	05cd      	mov.n	a12, a5
400814b0:	0008e0        	callx8	a8
400814b3:	0a5d      	mov.n	a5, a10
400814b5:	887c      	movi.n	a8, -8
400814b7:	10b680        	and	a11, a6, a8
400814ba:	f4c050        	extui	a12, a5, 0, 16
400814bd:	061c      	movi.n	a6, 16
400814bf:	fedb21        	l32r	a2, 4008102c <run+0xfec> (40081804 <gz_put>)
400814c2:	04ad      	mov.n	a10, a4
400814c4:	06dd      	mov.n	a13, a6
400814c6:	0002e0        	callx8	a2
400814c9:	0abd      	mov.n	a11, a10
400814cb:	400600        	ssr	a6
400814ce:	91c050        	srl	a12, a5
400814d1:	04ad      	mov.n	a10, a4
400814d3:	06dd      	mov.n	a13, a6
400814d5:	0002e0        	callx8	a2
400814d8:	0abd      	mov.n	a11, a10
400814da:	04ad      	mov.n	a10, a4
400814dc:	03cd      	mov.n	a12, a3
400814de:	06dd      	mov.n	a13, a6
400814e0:	0002e0        	callx8	a2
400814e3:	0abd      	mov.n	a11, a10
400814e5:	04ad      	mov.n	a10, a4
400814e7:	07cd      	mov.n	a12, a7
400814e9:	06dd      	mov.n	a13, a6
400814eb:	0002e0        	callx8	a2
400814ee:	4123a0        	srli	a2, a10, 3
400814f1:	f01d      	retw.n
	...

400814f4 <gz_unpack>:
400814f4:	008136        	entry	a1, 64
400814f7:	056d      	mov.n	a6, a5
400814f9:	485c      	movi.n	a8, 84
400814fb:	02b387        	bgeu	a3, a8, 40081501 <gz_unpack+0xd>
400814fe:	008dc6        	j	40081739 <gz_unpack+0x245>
40081501:	090c      	movi.n	a9, 0
40081503:	385c      	movi.n	a8, 83
40081505:	fecaf1        	l32r	a15, 40081030 <run+0xff0> (3ffb4120 <corpus+0x4120>)
40081508:	d70c      	movi.n	a7, 13
4008150a:	febe51        	l32r	a5, 40081004 <run+0xfc4> (3ffb4000 <corpus+0x4000>)
4008150d:	3139      	s32i.n	a3, a1, 12
4008150f:	6169      	s32i.n	a6, a1, 24
40081511:	51f9      	s32i.n	a15, a1, 20
40081513:	4179      	s32i.n	a7, a1, 16
40081515:	7159      	s32i.n	a5, a1, 28
40081517:	2129      	s32i.n	a2, a1, 8
40081519:	41a380        	srli	a10, a8, 3
4008151c:	a2aa      	add.n	a10, a2, a10
4008151e:	001aa2        	l16ui	a10, a10, 0
40081521:	24b080        	extui	a11, a8, 0, 3
40081524:	400b00        	ssr	a11
40081527:	91a0a0        	srl	a10, a10
4008152a:	44b0a0        	extui	a11, a10, 0, 5
4008152d:	90bbf0        	addx2	a11, a11, a15
40081530:	001bb2        	l16ui	a11, a11, 0
40081533:	41dcb0        	srli	a13, a11, 12
40081536:	c0e7d0        	sub	a14, a7, a13
40081539:	34a5a0        	extui	a10, a10, 5, 4
4008153c:	a5aa      	add.n	a10, a5, a10
4008153e:	000aa2        	l8ui	a10, a10, 0
40081541:	400e00        	ssr	a14
40081544:	91a0a0        	srl	a10, a10
40081547:	abaa      	add.n	a10, a11, a10
40081549:	84a0a0        	extui	a10, a10, 0, 9
4008154c:	88da      	add.n	a8, a8, a13
4008154e:	febad1        	l32r	a13, 40081038 <run+0xff8> (1fffffff <corpus-0x1ffb0001>)
40081551:	1ffaf6        	bgeui	a10, 0x100, 40081574 <gz_unpack+0x80>
40081554:	023967        	bltu	a9, a6, 4008155a <gz_unpack+0x66>
40081557:	007786        	j	40081739 <gz_unpack+0x245>
4008155a:	10b9d0        	and	a11, a9, a13
4008155d:	b4ba      	add.n	a11, a4, a11
4008155f:	14c090        	extui	a12, a9, 0, 2
40081562:	003c56        	bnez	a12, 40081569 <gz_unpack+0x75>
40081565:	0c0c      	movi.n	a12, 0
40081567:	0bc9      	s32i.n	a12, a11, 0
40081569:	004ba2        	s8i	a10, a11, 0
4008156c:	991b      	addi.n	a9, a9, 1
4008156e:	a73837        	bltu	a8, a3, 40081519 <gz_unpack+0x25>
40081571:	007106        	j	40081739 <gz_unpack+0x245>
40081574:	1da1b2        	movi	a11, 0x11d
40081577:	02bba7        	bgeu	a11, a10, 4008157d <gz_unpack+0x89>
4008157a:	006ec6        	j	40081739 <gz_unpack+0x245>
4008157d:	02fa66        	bnei	a10, 0x100, 40081583 <gz_unpack+0x8f>
40081580:	006e46        	j	4008173d <gz_unpack+0x249>
40081583:	1e0c      	movi.n	a14, 1
40081585:	ffae52        	movi	a5, 0xfffffeff
40081588:	1c2c      	movi.n	a12, 33
4008158a:	072c      	movi.n	a7, 32
4008158c:	059ab7        	bne	a10, a11, 40081595 <gz_unpack+0xa1>
4008158f:	02a1f2        	movi	a15, 0x102
40081592:	001706        	j	400815f2 <gz_unpack+0xfe>
40081595:	09a1b2        	movi	a11, 0x109
40081598:	07bab7        	bgeu	a10, a11, 400815a3 <gz_unpack+0xaf>
4008159b:	02afb2        	movi	a11, -254
4008159e:	faba      	add.n	a15, a10, a11
400815a0:	001386        	j	400815f2 <gz_unpack+0xfe>
400815a3:	ba5a      	add.n	a11, a10, a5
400815a5:	41f2b0        	srli	a15, a11, 2
400815a8:	ff0b      	addi.n	a15, a15, -1
400815aa:	14b0b0        	extui	a11, a11, 0, 2
400815ad:	bb4b      	addi.n	a11, a11, 4
400815af:	401f00        	ssl	a15
400815b2:	a1bb00        	sll	a11, a11
400815b5:	11b9      	s32i.n	a11, a1, 4
400815b7:	41b580        	srli	a11, a8, 5
400815ba:	a0bb20        	addx4	a11, a11, a2
400815bd:	01b9      	s32i.n	a11, a1, 0
400815bf:	0bb8      	l32i.n	a11, a11, 0
400815c1:	446080        	extui	a6, a8, 0, 5
400815c4:	400600        	ssr	a6
400815c7:	91b0b0        	srl	a11, a11
400815ca:	36fa      	add.n	a3, a6, a15
400815cc:	0f33c7        	bltu	a3, a12, 400815df <gz_unpack+0xeb>
400815cf:	c06760        	sub	a6, a7, a6
400815d2:	0138      	l32i.n	a3, a1, 0
400815d4:	1338      	l32i.n	a3, a3, 4
400815d6:	401600        	ssl	a6
400815d9:	a16300        	sll	a6, a3
400815dc:	20bb60        	or	a11, a11, a6
400815df:	401f00        	ssl	a15
400815e2:	a1fe00        	sll	a15, a14
400815e5:	ff0b      	addi.n	a15, a15, -1
400815e7:	10bbf0        	and	a11, a11, a15
400815ea:	11f8      	l32i.n	a15, a1, 4
400815ec:	bfba      	add.n	a11, a15, a11
400815ee:	fb3b      	addi.n	a15, a11, 3
400815f0:	3138      	l32i.n	a3, a1, 12
400815f2:	f7aeb2        	movi	a11, 0xfffffef7
400815f5:	baba      	add.n	a11, a10, a11
400815f7:	461c      	movi.n	a6, 20
400815f9:	08bb67        	bgeu	a11, a6, 40081605 <gz_unpack+0x111>
400815fc:	aa5a      	add.n	a10, a10, a5
400815fe:	41a2a0        	srli	a10, a10, 2
40081601:	8a8a      	add.n	a8, a10, a8
40081603:	880b      	addi.n	a8, a8, -1
40081605:	44b080        	extui	a11, a8, 0, 5
40081608:	41a580        	srli	a10, a8, 5
4008160b:	a06a20        	addx4	a6, a10, a2
4008160e:	06a8      	l32i.n	a10, a6, 0
40081610:	400b00        	ssr	a11
40081613:	91a0a0        	srl	a10, a10
40081616:	c51c      	movi.n	a5, 28
40081618:	0d3b57        	bltu	a11, a5, 40081629 <gz_unpack+0x135>
4008161b:	c0b7b0        	sub	a11, a7, a11
4008161e:	1668      	l32i.n	a6, a6, 4
40081620:	401b00        	ssl	a11
40081623:	a1b600        	sll	a11, a6
40081626:	20aab0        	or	a10, a10, a11
40081629:	44a0a0        	extui	a10, a10, 0, 5
4008162c:	ffa0b2        	movi	a11, 255
4008162f:	10aab0        	and	a10, a10, a11
40081632:	71b8      	l32i.n	a11, a1, 28
40081634:	abaa      	add.n	a10, a11, a10
40081636:	000aa2        	l8ui	a10, a10, 0
40081639:	41b3a0        	srli	a11, a10, 3
4008163c:	da1c      	movi.n	a10, 29
4008163e:	02bab7        	bgeu	a10, a11, 40081644 <gz_unpack+0x150>
40081641:	003d06        	j	40081739 <gz_unpack+0x245>
40081644:	885b      	addi.n	a8, a8, 5
40081646:	584bb6        	bltui	a11, 4, 400816a2 <gz_unpack+0x1ae>
40081649:	075d      	mov.n	a5, a7
4008164b:	41a1b0        	srli	a10, a11, 1
4008164e:	aa0b      	addi.n	a10, a10, -1
40081650:	04b0b0        	extui	a11, a11, 0, 1
40081653:	bb2b      	addi.n	a11, a11, 2
40081655:	401a00        	ssl	a10
40081658:	0c7d      	mov.n	a7, a12
4008165a:	02cd      	mov.n	a12, a2
4008165c:	a12b00        	sll	a2, a11
4008165f:	41b580        	srli	a11, a8, 5
40081662:	a06bc0        	addx4	a6, a11, a12
40081665:	06b8      	l32i.n	a11, a6, 0
40081667:	443080        	extui	a3, a8, 0, 5
4008166a:	400300        	ssr	a3
4008166d:	91b0b0        	srl	a11, a11
40081670:	c3aa      	add.n	a12, a3, a10
40081672:	0d3c77        	bltu	a12, a7, 40081683 <gz_unpack+0x18f>
40081675:	c0c530        	sub	a12, a5, a3
40081678:	1678      	l32i.n	a7, a6, 4
4008167a:	401c00        	ssl	a12
4008167d:	a1c700        	sll	a12, a7
40081680:	20bbc0        	or	a11, a11, a12
40081683:	3138      	l32i.n	a3, a1, 12
40081685:	6168      	l32i.n	a6, a1, 24
40081687:	88aa      	add.n	a8, a8, a10
40081689:	1c0c      	movi.n	a12, 1
4008168b:	401a00        	ssl	a10
4008168e:	a1ac00        	sll	a10, a12
40081691:	aa0b      	addi.n	a10, a10, -1
40081693:	10aba0        	and	a10, a11, a10
40081696:	a2aa      	add.n	a10, a2, a10
40081698:	7a1b      	addi.n	a7, a10, 1
4008169a:	2128      	l32i.n	a2, a1, 8
4008169c:	0cb977        	bgeu	a9, a7, 400816ac <gz_unpack+0x1b8>
4008169f:	002586        	j	40081739 <gz_unpack+0x245>
400816a2:	7b1b      	addi.n	a7, a11, 1
400816a4:	6168      	l32i.n	a6, a1, 24
400816a6:	02b977        	bgeu	a9, a7, 400816ac <gz_unpack+0x1b8>
400816a9:	002306        	j	40081739 <gz_unpack+0x245>
400816ac:	c0a690        	sub	a10, a6, a9
400816af:	02baf7        	bgeu	a10, a15, 400816b5 <gz_unpack+0x1c1>
400816b2:	0020c6        	j	40081739 <gz_unpack+0x245>
400816b5:	7158      	l32i.n	a5, a1, 28
400816b7:	074f16        	beqz	a15, 4008172f <gz_unpack+0x23b>
400816ba:	20a9f0        	or	a10, a9, a15
400816bd:	fe5db1        	l32r	a11, 40081034 <run+0xff4> (fffffff <corpus-0x2ffb0001>)
400816c0:	3d3ba7        	bltu	a11, a10, 40081701 <gz_unpack+0x20d>
400816c3:	a70b      	addi.n	a10, a7, -1
400816c5:	38ba97        	bgeu	a10, a9, 40081701 <gz_unpack+0x20d>
400816c8:	035f16        	beqz	a15, 40081701 <gz_unpack+0x20d>
400816cb:	a49a      	add.n	a10, a4, a9
400816cd:	c0ba70        	sub	a11, a10, a7
400816d0:	99fa      	add.n	a9, a9, a15
400816d2:	60c090        	neg	a12, a9
400816d5:	3d0c      	movi.n	a13, 3
400816d7:	10ccd0        	and	a12, a12, a13
400816da:	000086        	j	400816e0 <gz_unpack+0x1ec>
400816dd:	0020f0        	nop
400816e0:	0add      	mov.n	a13, a10
400816e2:	098f76        	loop	a15, 400816ef <gz_unpack+0x1fb>
400816e5:	000be2        	l8ui	a14, a11, 0
400816e8:	bb1b      	addi.n	a11, a11, 1
400816ea:	004de2        	s8i	a14, a13, 0
400816ed:	dd1b      	addi.n	a13, a13, 1
400816ef:	00bc16        	beqz	a12, 400816fe <gz_unpack+0x20a>
400816f2:	0e0c      	movi.n	a14, 0
400816f4:	004de2        	s8i	a14, a13, 0
400816f7:	dd1b      	addi.n	a13, a13, 1
400816f9:	cc0b      	addi.n	a12, a12, -1
400816fb:	ff5c56        	bnez	a12, 400816f4 <gz_unpack+0x200>
400816fe:	000b46        	j	4008172f <gz_unpack+0x23b>
40081701:	af0b      	addi.n	a10, a15, -1
40081703:	60f070        	neg	a15, a7
40081706:	10b9d0        	and	a11, a9, a13
40081709:	b4ba      	add.n	a11, a4, a11
4008170b:	cf9a      	add.n	a12, a15, a9
4008170d:	c4ca      	add.n	a12, a4, a12
4008170f:	000c72        	l8ui	a7, a12, 0
40081712:	14c090        	extui	a12, a9, 0, 2
40081715:	003c56        	bnez	a12, 4008171c <gz_unpack+0x228>
40081718:	0c0c      	movi.n	a12, 0
4008171a:	0bc9      	s32i.n	a12, a11, 0
4008171c:	004b72        	s8i	a7, a11, 0
4008171f:	070c      	movi.n	a7, 0
40081721:	0ebd      	mov.n	a11, a14
40081723:	019a77        	bne	a10, a7, 40081728 <gz_unpack+0x234>
40081726:	07bd      	mov.n	a11, a7
40081728:	aa0b      	addi.n	a10, a10, -1
4008172a:	991b      	addi.n	a9, a9, 1
4008172c:	fd6b56        	bnez	a11, 40081706 <gz_unpack+0x212>
4008172f:	51f8      	l32i.n	a15, a1, 20
40081731:	4178      	l32i.n	a7, a1, 16
40081733:	02b837        	bgeu	a8, a3, 40081739 <gz_unpack+0x245>
40081736:	ff77c6        	j	40081519 <gz_unpack+0x25>
40081739:	020c      	movi.n	a2, 0
4008173b:	f01d      	retw.n
4008173d:	0b0c      	movi.n	a11, 0
4008173f:	1a0c      	movi.n	a10, 1
40081741:	0acd      	mov.n	a12, a10
40081743:	011697        	beq	a6, a9, 40081748 <gz_unpack+0x254>
40081746:	0bcd      	mov.n	a12, a11
40081748:	419330        	srli	a9, a3, 3
4008174b:	887b      	addi.n	a8, a8, 7
4008174d:	418380        	srli	a8, a8, 3
40081750:	011897        	beq	a8, a9, 40081755 <gz_unpack+0x261>
40081753:	0bad      	mov.n	a10, a11
40081755:	102ca0        	and	a2, a12, a10
40081758:	f01d      	retw.n
	...

4008175c <gz_decode>:
4008175c:	006136        	entry	a1, 48
4008175f:	ecc382        	addi	a8, a3, -20
40081762:	fe3691        	l32r	a9, 4008103c <run+0xffc> (1fec <corpus-0x3ffae014>)
40081765:	02b987        	bgeu	a9, a8, 4008176b <gz_decode+0xf>
40081768:	002106        	j	400817f0 <gz_decode+0x94>
4008176b:	0268      	l32i.n	a6, a2, 0
4008176d:	0b5c      	movi.n	a11, 80
4008176f:	3c0c      	movi.n	a12, 3
40081771:	fe3371        	l32r	a7, 40081040 <run+0x1000> (40081870 <gz_get>)
40081774:	02ad      	mov.n	a10, a2
40081776:	0007e0        	callx8	a7
40081779:	fe2881        	l32r	a8, 4008101c <run+0xfdc> (88b1f <corpus-0x3ff274e1>)
4008177c:	709687        	bne	a6, a8, 400817f0 <gz_decode+0x94>
4008177f:	6d3a66        	bnei	a10, 3, 400817f0 <gz_decode+0x94>
40081782:	086c      	movi.n	a8, -32
40081784:	b0b380        	addx8	a11, a3, a8
40081787:	061c      	movi.n	a6, 16
40081789:	02ad      	mov.n	a10, a2
4008178b:	06cd      	mov.n	a12, a6
4008178d:	0007e0        	callx8	a7
40081790:	21a9      	s32i.n	a10, a1, 8
40081792:	087c      	movi.n	a8, -16
40081794:	b0b380        	addx8	a11, a3, a8
40081797:	02ad      	mov.n	a10, a2
40081799:	06cd      	mov.n	a12, a6
4008179b:	0007e0        	callx8	a7
4008179e:	2198      	l32i.n	a9, a1, 8
400817a0:	fe1e81        	l32r	a8, 40081018 <run+0xfd8> (1000 <corpus-0x3ffaf000>)
400817a3:	493897        	bltu	a8, a9, 400817f0 <gz_decode+0x94>
400817a6:	046a56        	bnez	a10, 400817f0 <gz_decode+0x94>
400817a9:	c0af82        	movi	a8, -64
400817ac:	b06380        	addx8	a6, a3, a8
400817af:	fe2581        	l32r	a8, 40081044 <run+0x1004> (400814f4 <gz_unpack>)
400817b2:	02ad      	mov.n	a10, a2
400817b4:	06bd      	mov.n	a11, a6
400817b6:	04cd      	mov.n	a12, a4
400817b8:	093d      	mov.n	a3, a9
400817ba:	03dd      	mov.n	a13, a3
400817bc:	0008e0        	callx8	a8
400817bf:	02da16        	beqz	a10, 400817f0 <gz_decode+0x94>
400817c2:	0c1c      	movi.n	a12, 16
400817c4:	01c9      	s32i.n	a12, a1, 0
400817c6:	02ad      	mov.n	a10, a2
400817c8:	06bd      	mov.n	a11, a6
400817ca:	0007e0        	callx8	a7
400817cd:	11a9      	s32i.n	a10, a1, 4
400817cf:	10c6b2        	addi	a11, a6, 16
400817d2:	02ad      	mov.n	a10, a2
400817d4:	01c8      	l32i.n	a12, a1, 0
400817d6:	0007e0        	callx8	a7
400817d9:	118a00        	slli	a8, a10, 16
400817dc:	1198      	l32i.n	a9, a1, 4
400817de:	207980        	or	a7, a9, a8
400817e1:	fe1181        	l32r	a8, 40081028 <run+0xfe8> (40081048 <gz_crc>)
400817e4:	04ad      	mov.n	a10, a4
400817e6:	03bd      	mov.n	a11, a3
400817e8:	05cd      	mov.n	a12, a5
400817ea:	0008e0        	callx8	a8
400817ed:	031a77        	beq	a10, a7, 400817f4 <gz_decode+0x98>
400817f0:	020c      	movi.n	a2, 0
400817f2:	f01d      	retw.n
400817f4:	120c      	movi.n	a2, 1
400817f6:	f01d      	retw.n

400817f8 <gz_byte>:
400817f8:	004136        	entry	a1, 32
400817fb:	823a      	add.n	a8, a2, a3
400817fd:	000822        	l8ui	a2, a8, 0
40081800:	f01d      	retw.n
	...

40081804 <gz_put>:
40081804:	004136        	entry	a1, 32
40081807:	449030        	extui	a9, a3, 0, 5
4008180a:	418530        	srli	a8, a3, 5
4008180d:	a08820        	addx4	a8, a8, a2
40081810:	003956        	bnez	a9, 40081817 <gz_put+0x13>
40081813:	0a0c      	movi.n	a10, 0
40081815:	08a9      	s32i.n	a10, a8, 0
40081817:	401900        	ssl	a9
4008181a:	a1a400        	sll	a10, a4
4008181d:	08b8      	l32i.n	a11, a8, 0
4008181f:	20aba0        	or	a10, a11, a10
40081822:	08a9      	s32i.n	a10, a8, 0
40081824:	a95a      	add.n	a10, a9, a5
40081826:	1b2c      	movi.n	a11, 33
40081828:	0c3ab7        	bltu	a10, a11, 40081838 <gz_put+0x34>
4008182b:	0a2c      	movi.n	a10, 32
4008182d:	c09a90        	sub	a9, a10, a9
40081830:	400900        	ssr	a9
40081833:	919040        	srl	a9, a4
40081836:	1899      	s32i.n	a9, a8, 4
40081838:	235a      	add.n	a2, a3, a5
4008183a:	f01d      	retw.n

4008183c <gz_match>:
4008183c:	004136        	entry	a1, 32
4008183f:	25b357        	bgeu	a3, a5, 40081868 <gz_match+0x2c>
40081842:	924a      	add.n	a9, a2, a4
40081844:	a23a      	add.n	a10, a2, a3
40081846:	180c      	movi.n	a8, 1
40081848:	01a1b2        	movi	a11, 0x101
4008184b:	082d      	mov.n	a2, a8
4008184d:	820b      	addi.n	a8, a2, -1
4008184f:	c98a      	add.n	a12, a9, a8
40081851:	000cc2        	l8ui	a12, a12, 0
40081854:	da8a      	add.n	a13, a10, a8
40081856:	000dd2        	l8ui	a13, a13, 0
40081859:	0f9dc7        	bne	a13, a12, 4008186c <gz_match+0x30>
4008185c:	063b27        	bltu	a11, a2, 40081866 <gz_match+0x2a>
4008185f:	c32a      	add.n	a12, a3, a2
40081861:	821b      	addi.n	a8, a2, 1
40081863:	e43c57        	bltu	a12, a5, 4008184b <gz_match+0xf>
40081866:	f01d      	retw.n
40081868:	020c      	movi.n	a2, 0
4008186a:	f01d      	retw.n
4008186c:	082d      	mov.n	a2, a8
4008186e:	f01d      	retw.n

40081870 <gz_get>:
40081870:	004136        	entry	a1, 32
40081873:	418530        	srli	a8, a3, 5
40081876:	a09820        	addx4	a9, a8, a2
40081879:	0988      	l32i.n	a8, a9, 0
4008187b:	44a030        	extui	a10, a3, 0, 5
4008187e:	400a00        	ssr	a10
40081881:	918080        	srl	a8, a8
40081884:	ba4a      	add.n	a11, a10, a4
40081886:	1c2c      	movi.n	a12, 33
40081888:	0f3bc7        	bltu	a11, a12, 4008189b <gz_get+0x2b>
4008188b:	0b2c      	movi.n	a11, 32
4008188d:	c0aba0        	sub	a10, a11, a10
40081890:	1998      	l32i.n	a9, a9, 4
40081892:	401a00        	ssl	a10
40081895:	a19900        	sll	a9, a9
40081898:	208890        	or	a8, a8, a9
4008189b:	190c      	movi.n	a9, 1
4008189d:	401400        	ssl	a4
400818a0:	a19900        	sll	a9, a9
400818a3:	990b      	addi.n	a9, a9, -1
400818a5:	102890        	and	a2, a8, a9
400818a8:	f01d      	retw.n
	...

400818ac <gz_read_length>:
400818ac:	004136        	entry	a1, 32
400818af:	1da182        	movi	a8, 0x11d
400818b2:	049487        	bne	a4, a8, 400818ba <gz_read_length+0xe>
400818b5:	02a122        	movi	a2, 0x102
400818b8:	f01d      	retw.n
400818ba:	09a182        	movi	a8, 0x109
400818bd:	06b487        	bgeu	a4, a8, 400818c7 <gz_read_length+0x1b>
400818c0:	02af82        	movi	a8, -254
400818c3:	248a      	add.n	a2, a4, a8
400818c5:	f01d      	retw.n
400818c7:	ffae82        	movi	a8, 0xfffffeff
400818ca:	948a      	add.n	a9, a4, a8
400818cc:	418290        	srli	a8, a9, 2
400818cf:	880b      	addi.n	a8, a8, -1
400818d1:	149090        	extui	a9, a9, 0, 2
400818d4:	994b      	addi.n	a9, a9, 4
400818d6:	401800        	ssl	a8
400818d9:	a19900        	sll	a9, a9
400818dc:	41a530        	srli	a10, a3, 5
400818df:	a0ba20        	addx4	a11, a10, a2
400818e2:	0ba8      	l32i.n	a10, a11, 0
400818e4:	44c030        	extui	a12, a3, 0, 5
400818e7:	400c00        	ssr	a12
400818ea:	91a0a0        	srl	a10, a10
400818ed:	dc8a      	add.n	a13, a12, a8
400818ef:	1e2c      	movi.n	a14, 33
400818f1:	0f3de7        	bltu	a13, a14, 40081904 <gz_read_length+0x58>
400818f4:	0d2c      	movi.n	a13, 32
400818f6:	c0cdc0        	sub	a12, a13, a12
400818f9:	1bb8      	l32i.n	a11, a11, 4
400818fb:	401c00        	ssl	a12
400818fe:	a1bb00        	sll	a11, a11
40081901:	20aab0        	or	a10, a10, a11
40081904:	1b0c      	movi.n	a11, 1
40081906:	401800        	ssl	a8
40081909:	a18b00        	sll	a8, a11
4008190c:	880b      	addi.n	a8, a8, -1
4008190e:	108a80        	and	a8, a10, a8
40081911:	898a      	add.n	a8, a9, a8
40081913:	283b      	addi.n	a2, a8, 3
40081915:	f01d      	retw.n
