40081000 <heapsort-0x4>:
40081000:	000000        	ill
40081003:	80          	.byte	0x80

40081004 <heapsort>:
40081004:	004136        	entry	a1, 32
40081007:	0c2316        	beqz	a3, 400810cd <heapsort+0xc9>
4008100a:	fffd81        	l32r	a8, 40081000 <run+0xfa4> (80000000 <fir+0x3ff7edbc>)
4008100d:	2b23b6        	bltui	a3, 2, 4008103c <heapsort+0x38>
40081010:	a30b      	addi.n	a10, a3, -1
40081012:	090c      	movi.n	a9, 0
40081014:	4b0c      	movi.n	a11, 4
40081016:	a0c940        	addx4	a12, a9, a4
40081019:	a0d920        	addx4	a13, a9, a2
4008101c:	0dd8      	l32i.n	a13, a13, 0
4008101e:	30dd80        	xor	a13, a13, a8
40081021:	0cd9      	s32i.n	a13, a12, 0
40081023:	a0c9b0        	addx4	a12, a9, a11
40081026:	d4ca      	add.n	a13, a4, a12
40081028:	c2ca      	add.n	a12, a2, a12
4008102a:	0cc8      	l32i.n	a12, a12, 0
4008102c:	30cc80        	xor	a12, a12, a8
4008102f:	0dc9      	s32i.n	a12, a13, 0
40081031:	992b      	addi.n	a9, a9, 2
40081033:	df39a7        	bltu	a9, a10, 40081016 <heapsort+0x12>
40081036:	043937        	bltu	a9, a3, 4008103e <heapsort+0x3a>
40081039:	0004c6        	j	40081050 <heapsort+0x4c>
4008103c:	090c      	movi.n	a9, 0
4008103e:	a0a940        	addx4	a10, a9, a4
40081041:	a0b920        	addx4	a11, a9, a2
40081044:	0bb8      	l32i.n	a11, a11, 0
40081046:	30bb80        	xor	a11, a11, a8
40081049:	0ab9      	s32i.n	a11, a10, 0
4008104b:	991b      	addi.n	a9, a9, 1
4008104d:	ed3937        	bltu	a9, a3, 4008103e <heapsort+0x3a>
40081050:	7923b6        	bltui	a3, 2, 400810cd <heapsort+0xc9>
40081053:	418130        	srli	a8, a3, 1
40081056:	190c      	movi.n	a9, 1
40081058:	2a0c      	movi.n	a10, 2
4008105a:	03bd      	mov.n	a11, a3
4008105c:	000246        	j	40081069 <heapsort+0x65>
4008105f:	0ded      	mov.n	a14, a13
40081061:	a0de40        	addx4	a13, a14, a4
40081064:	0dc9      	s32i.n	a12, a13, 0
40081066:	63b9b7        	bgeu	a9, a11, 400810cd <heapsort+0xc9>
40081069:	014816        	beqz	a8, 40081081 <heapsort+0x7d>
4008106c:	880b      	addi.n	a8, a8, -1
4008106e:	a0c840        	addx4	a12, a8, a4
40081071:	0cc8      	l32i.n	a12, a12, 0
40081073:	08dd      	mov.n	a13, a8
40081075:	11edf0        	slli	a14, a13, 1
40081078:	20ee90        	or	a14, a14, a9
4008107b:	183eb7        	bltu	a14, a11, 40081097 <heapsort+0x93>
4008107e:	fff746        	j	4008105f <heapsort+0x5b>
40081081:	bb0b      	addi.n	a11, a11, -1
40081083:	a0db40        	addx4	a13, a11, a4
40081086:	0dc8      	l32i.n	a12, a13, 0
40081088:	04e8      	l32i.n	a14, a4, 0
4008108a:	0de9      	s32i.n	a14, a13, 0
4008108c:	0d0c      	movi.n	a13, 0
4008108e:	11edf0        	slli	a14, a13, 1
40081091:	20ee90        	or	a14, a14, a9
40081094:	c7beb7        	bgeu	a14, a11, 4008105f <heapsort+0x5b>
40081097:	90eda0        	addx2	a14, a13, a10
4008109a:	11fdf0        	slli	a15, a13, 1
4008109d:	20ff90        	or	a15, a15, a9
400810a0:	0cbeb7        	bgeu	a14, a11, 400810b0 <heapsort+0xac>
400810a3:	a07e40        	addx4	a7, a14, a4
400810a6:	0778      	l32i.n	a7, a7, 0
400810a8:	a06f40        	addx4	a6, a15, a4
400810ab:	0668      	l32i.n	a6, a6, 0
400810ad:	013677        	bltu	a6, a7, 400810b2 <heapsort+0xae>
400810b0:	0fed      	mov.n	a14, a15
400810b2:	a0fe40        	addx4	a15, a14, a4
400810b5:	0ff8      	l32i.n	a15, a15, 0
400810b7:	a4bcf7        	bgeu	a12, a15, 4008105f <heapsort+0x5b>
400810ba:	a0dd40        	addx4	a13, a13, a4
400810bd:	0df9      	s32i.n	a15, a13, 0
400810bf:	11def0        	slli	a13, a14, 1
400810c2:	20fd90        	or	a15, a13, a9
400810c5:	0edd      	mov.n	a13, a14
400810c7:	cc3fb7        	bltu	a15, a11, 40081097 <heapsort+0x93>
400810ca:	ffe4c6        	j	40081061 <heapsort+0x5d>
400810cd:	032d      	mov.n	a2, a3
400810cf:	f01d      	retw.n
400810d1:	000000        	ill

400810d4 <decimal>:
400810d4:	004136        	entry	a1, 32
400810d7:	04b316        	beqz	a3, 40081126 <decimal+0x52>
400810da:	090c      	movi.n	a9, 0
400810dc:	3a0c      	movi.n	a10, 3
400810de:	cb7c      	movi.n	a11, -4
400810e0:	ffa0c2        	movi	a12, 255
400810e3:	cd2c      	movi.n	a13, 44
400810e5:	ae0c      	movi.n	a14, 10
400810e7:	098d      	mov.n	a8, a9
400810e9:	09fd      	mov.n	a15, a9
400810eb:	097d      	mov.n	a7, a9
400810ed:	106fa0        	and	a6, a15, a10
400810f0:	1166d0        	slli	a6, a6, 3
400810f3:	105fb0        	and	a5, a15, a11
400810f6:	525a      	add.n	a5, a2, a5
400810f8:	0558      	l32i.n	a5, a5, 0
400810fa:	400600        	ssr	a6
400810fd:	916050        	srl	a6, a5
40081100:	1066c0        	and	a6, a6, a12
40081103:	0f16d7        	beq	a6, a13, 40081116 <decimal+0x42>
40081106:	8277e0        	mull	a7, a7, a14
40081109:	776a      	add.n	a7, a7, a6
4008110b:	d0c772        	addi	a7, a7, -48
4008110e:	ff1b      	addi.n	a15, a15, 1
40081110:	d93f37        	bltu	a15, a3, 400810ed <decimal+0x19>
40081113:	0002c6        	j	40081122 <decimal+0x4e>
40081116:	a06840        	addx4	a6, a8, a4
40081119:	0679      	s32i.n	a7, a6, 0
4008111b:	ff1b      	addi.n	a15, a15, 1
4008111d:	881b      	addi.n	a8, a8, 1
4008111f:	c83f37        	bltu	a15, a3, 400810eb <decimal+0x17>
40081122:	082d      	mov.n	a2, a8
40081124:	f01d      	retw.n
40081126:	080c      	movi.n	a8, 0
40081128:	082d      	mov.n	a2, a8
4008112a:	f01d      	retw.n

4008112c <histogram>:
4008112c:	004136        	entry	a1, 32
4008112f:	0a0c      	movi.n	a10, 0
40081131:	1b0c      	movi.n	a11, 1
40081133:	fda0c2        	movi	a12, 253
40081136:	0aed      	mov.n	a14, a10
40081138:	0a8d      	mov.n	a8, a10
4008113a:	000106        	j	40081142 <histogram+0x16>
4008113d:	09ed      	mov.n	a14, a9
4008113f:	03dd16        	beqz	a13, 40081180 <histogram+0x54>
40081142:	a09e40        	addx4	a9, a14, a4
40081145:	39a9      	s32i.n	a10, a9, 12
40081147:	29a9      	s32i.n	a10, a9, 8
40081149:	19a9      	s32i.n	a10, a9, 4
4008114b:	09a9      	s32i.n	a10, a9, 0
4008114d:	9e4b      	addi.n	a9, a14, 4
4008114f:	0bdd      	mov.n	a13, a11
40081151:	11b9c7        	bgeu	a9, a12, 40081166 <histogram+0x3a>
40081154:	0bfd      	mov.n	a15, a11
40081156:	13b9e7        	bgeu	a9, a14, 4008116d <histogram+0x41>
40081159:	88fa      	add.n	a8, a8, a15
4008115b:	0bed      	mov.n	a14, a11
4008115d:	15a8a7        	bge	a8, a10, 40081176 <histogram+0x4a>
40081160:	d918a7        	beq	a8, a10, 4008113d <histogram+0x11>
40081163:	000506        	j	4008117b <histogram+0x4f>
40081166:	0add      	mov.n	a13, a10
40081168:	0bfd      	mov.n	a15, a11
4008116a:	eb39e7        	bltu	a9, a14, 40081159 <histogram+0x2d>
4008116d:	0afd      	mov.n	a15, a10
4008116f:	88fa      	add.n	a8, a8, a15
40081171:	0bed      	mov.n	a14, a11
40081173:	e928a7        	blt	a8, a10, 40081160 <histogram+0x34>
40081176:	0aed      	mov.n	a14, a10
40081178:	c118a7        	beq	a8, a10, 4008113d <histogram+0x11>
4008117b:	0edd      	mov.n	a13, a14
4008117d:	ffef06        	j	4008113d <histogram+0x11>
40081180:	0b0c      	movi.n	a11, 0
40081182:	1c0c      	movi.n	a12, 1
40081184:	00a1a2        	movi	a10, 0x100
40081187:	0cdd      	mov.n	a13, a12
40081189:	0bb9a7        	bgeu	a9, a10, 40081198 <histogram+0x6c>
4008118c:	0da8b7        	bge	a8, a11, 4008119d <histogram+0x71>
4008118f:	0f98b7        	bne	a8, a11, 400811a2 <histogram+0x76>
40081192:	011d56        	bnez	a13, 400811a7 <histogram+0x7b>
40081195:	001386        	j	400811e7 <histogram+0xbb>
40081198:	0bdd      	mov.n	a13, a11
4008119a:	f128b7        	blt	a8, a11, 4008118f <histogram+0x63>
4008119d:	0bcd      	mov.n	a12, a11
4008119f:	ef18b7        	beq	a8, a11, 40081192 <histogram+0x66>
400811a2:	0cdd      	mov.n	a13, a12
400811a4:	03fd16        	beqz	a13, 400811e7 <histogram+0xbb>
400811a7:	1c0c      	movi.n	a12, 1
400811a9:	000086        	j	400811af <histogram+0x83>
400811ac:	037d16        	beqz	a13, 400811e7 <histogram+0xbb>
400811af:	a0d940        	addx4	a13, a9, a4
400811b2:	0db9      	s32i.n	a11, a13, 0
400811b4:	991b      	addi.n	a9, a9, 1
400811b6:	0cdd      	mov.n	a13, a12
400811b8:	11b9a7        	bgeu	a9, a10, 400811cd <histogram+0xa1>
400811bb:	0ced      	mov.n	a14, a12
400811bd:	1399b7        	bne	a9, a11, 400811d4 <histogram+0xa8>
400811c0:	88ea      	add.n	a8, a8, a14
400811c2:	0ced      	mov.n	a14, a12
400811c4:	15a8b7        	bge	a8, a11, 400811dd <histogram+0xb1>
400811c7:	e118b7        	beq	a8, a11, 400811ac <histogram+0x80>
400811ca:	000506        	j	400811e2 <histogram+0xb6>
400811cd:	0bdd      	mov.n	a13, a11
400811cf:	0ced      	mov.n	a14, a12
400811d1:	eb19b7        	beq	a9, a11, 400811c0 <histogram+0x94>
400811d4:	0bed      	mov.n	a14, a11
400811d6:	88ea      	add.n	a8, a8, a14
400811d8:	0ced      	mov.n	a14, a12
400811da:	e928b7        	blt	a8, a11, 400811c7 <histogram+0x9b>
400811dd:	0bed      	mov.n	a14, a11
400811df:	c918b7        	beq	a8, a11, 400811ac <histogram+0x80>
400811e2:	0edd      	mov.n	a13, a14
400811e4:	fff106        	j	400811ac <histogram+0x80>
400811e7:	051316        	beqz	a3, 4008123c <histogram+0x110>
400811ea:	1c0c      	movi.n	a12, 1
400811ec:	ffa082        	movi	a8, 255
400811ef:	fca392        	movi	a9, 0x3fc
400811f2:	6a1c      	movi.n	a10, 22
400811f4:	0cbd      	mov.n	a11, a12
400811f6:	a0cb20        	addx4	a12, a11, a2
400811f9:	fcccc2        	addi	a12, a12, -4
400811fc:	0cc8      	l32i.n	a12, a12, 0
400811fe:	10dc80        	and	a13, a12, a8
40081201:	a0dd40        	addx4	a13, a13, a4
40081204:	0de8      	l32i.n	a14, a13, 0
40081206:	ee1b      	addi.n	a14, a14, 1
40081208:	0de9      	s32i.n	a14, a13, 0
4008120a:	41d6c0        	srli	a13, a12, 6
4008120d:	10dd90        	and	a13, a13, a9
40081210:	d4da      	add.n	a13, a4, a13
40081212:	0de8      	l32i.n	a14, a13, 0
40081214:	ee1b      	addi.n	a14, a14, 1
40081216:	0de9      	s32i.n	a14, a13, 0
40081218:	41dec0        	srli	a13, a12, 14
4008121b:	10dd90        	and	a13, a13, a9
4008121e:	d4da      	add.n	a13, a4, a13
40081220:	0de8      	l32i.n	a14, a13, 0
40081222:	ee1b      	addi.n	a14, a14, 1
40081224:	0de9      	s32i.n	a14, a13, 0
40081226:	400a00        	ssr	a10
40081229:	91c0c0        	srl	a12, a12
4008122c:	10cc90        	and	a12, a12, a9
4008122f:	c4ca      	add.n	a12, a4, a12
40081231:	0cd8      	l32i.n	a13, a12, 0
40081233:	dd1b      	addi.n	a13, a13, 1
40081235:	0cd9      	s32i.n	a13, a12, 0
40081237:	cb1b      	addi.n	a12, a11, 1
40081239:	b73b37        	bltu	a11, a3, 400811f4 <histogram+0xc8>
4008123c:	00a122        	movi	a2, 0x100
4008123f:	f01d      	retw.n
40081241:	000000        	ill

40081244 <fir>:
40081244:	00c136        	entry	a1, 96
40081247:	038d      	mov.n	a8, a3
40081249:	151816        	beqz	a8, 4008139e <fir+0x15a>
4008124c:	3cc5a2        	addi	a10, a5, 60
4008124f:	38c592        	addi	a9, a5, 56
40081252:	4199      	s32i.n	a9, a1, 16
40081254:	34c592        	addi	a9, a5, 52
40081257:	30c5c2        	addi	a12, a5, 48
4008125a:	2cc5d2        	addi	a13, a5, 44
4008125d:	28c5e2        	addi	a14, a5, 40
40081260:	24c572        	addi	a7, a5, 36
40081263:	20c562        	addi	a6, a5, 32
40081266:	1cc532        	addi	a3, a5, 28
40081269:	18c5f2        	addi	a15, a5, 24
4008126c:	14c5b2        	addi	a11, a5, 20
4008126f:	c1b9      	s32i.n	a11, a1, 48
40081271:	d1f9      	s32i.n	a15, a1, 52
40081273:	a139      	s32i.n	a3, a1, 40
40081275:	b169      	s32i.n	a6, a1, 44
40081277:	9179      	s32i.n	a7, a1, 36
40081279:	10c5f2        	addi	a15, a5, 16
4008127c:	81e9      	s32i.n	a14, a1, 32
4008127e:	65cb      	addi.n	a6, a5, 12
40081280:	61d9      	s32i.n	a13, a1, 24
40081282:	358b      	addi.n	a3, a5, 8
40081284:	09dd      	mov.n	a13, a9
40081286:	b54b      	addi.n	a11, a5, 4
40081288:	0b7d      	mov.n	a7, a11
4008128a:	fb0c      	movi.n	a11, 15
4008128c:	c4afe2        	movi	a14, -60
4008128f:	71e9      	s32i.n	a14, a1, 28
40081291:	80a0e2        	movi	a14, 128
40081294:	51e9      	s32i.n	a14, a1, 20
40081296:	31d9      	s32i.n	a13, a1, 12
40081298:	21c9      	s32i.n	a12, a1, 8
4008129a:	11f9      	s32i.n	a15, a1, 4
4008129c:	0169      	s32i.n	a6, a1, 0
4008129e:	03dd      	mov.n	a13, a3
400812a0:	07cd      	mov.n	a12, a7
400812a2:	f2cbe2        	addi	a14, a11, -14
400812a5:	a0fe20        	addx4	a15, a14, a2
400812a8:	0ff8      	l32i.n	a15, a15, 0
400812aa:	0c78      	l32i.n	a7, a12, 0
400812ac:	827f70        	mull	a7, a15, a7
400812af:	7198      	l32i.n	a9, a1, 28
400812b1:	a0fb90        	addx4	a15, a11, a9
400812b4:	62fa      	add.n	a6, a2, a15
400812b6:	0668      	l32i.n	a6, a6, 0
400812b8:	089d      	mov.n	a9, a8
400812ba:	0588      	l32i.n	a8, a5, 0
400812bc:	828680        	mull	a8, a6, a8
400812bf:	887a      	add.n	a8, a8, a7
400812c1:	a07b20        	addx4	a7, a11, a2
400812c4:	ccc762        	addi	a6, a7, -52
400812c7:	0668      	l32i.n	a6, a6, 0
400812c9:	0a3d      	mov.n	a3, a10
400812cb:	04ad      	mov.n	a10, a4
400812cd:	0d48      	l32i.n	a4, a13, 0
400812cf:	826640        	mull	a6, a6, a4
400812d2:	886a      	add.n	a8, a8, a6
400812d4:	d0c762        	addi	a6, a7, -48
400812d7:	0668      	l32i.n	a6, a6, 0
400812d9:	0148      	l32i.n	a4, a1, 0
400812db:	0448      	l32i.n	a4, a4, 0
400812dd:	826640        	mull	a6, a6, a4
400812e0:	886a      	add.n	a8, a8, a6
400812e2:	d4c762        	addi	a6, a7, -44
400812e5:	0668      	l32i.n	a6, a6, 0
400812e7:	1148      	l32i.n	a4, a1, 4
400812e9:	0448      	l32i.n	a4, a4, 0
400812eb:	826640        	mull	a6, a6, a4
400812ee:	886a      	add.n	a8, a8, a6
400812f0:	d8c762        	addi	a6, a7, -40
400812f3:	0668      	l32i.n	a6, a6, 0
400812f5:	c148      	l32i.n	a4, a1, 48
400812f7:	0448      	l32i.n	a4, a4, 0
400812f9:	826640        	mull	a6, a6, a4
400812fc:	886a      	add.n	a8, a8, a6
400812fe:	dcc762        	addi	a6, a7, -36
40081301:	0668      	l32i.n	a6, a6, 0
40081303:	d148      	l32i.n	a4, a1, 52
40081305:	0448      	l32i.n	a4, a4, 0
40081307:	826640        	mull	a6, a6, a4
4008130a:	886a      	add.n	a8, a8, a6
4008130c:	e0c762        	addi	a6, a7, -32
4008130f:	0668      	l32i.n	a6, a6, 0
40081311:	a148      	l32i.n	a4, a1, 40
40081313:	0448      	l32i.n	a4, a4, 0
40081315:	826640        	mull	a6, a6, a4
40081318:	886a      	add.n	a8, a8, a6
4008131a:	e4c762        	addi	a6, a7, -28
4008131d:	0668      	l32i.n	a6, a6, 0
4008131f:	b148      	l32i.n	a4, a1, 44
40081321:	0448      	l32i.n	a4, a4, 0
40081323:	826640        	mull	a6, a6, a4
40081326:	886a      	add.n	a8, a8, a6
40081328:	e8c762        	addi	a6, a7, -24
4008132b:	0668      	l32i.n	a6, a6, 0
4008132d:	9148      	l32i.n	a4, a1, 36
4008132f:	0448      	l32i.n	a4, a4, 0
40081331:	826640        	mull	a6, a6, a4
40081334:	886a      	add.n	a8, a8, a6
40081336:	ecc762        	addi	a6, a7, -20
40081339:	0668      	l32i.n	a6, a6, 0
4008133b:	8148      	l32i.n	a4, a1, 32
4008133d:	0448      	l32i.n	a4, a4, 0
4008133f:	826640        	mull	a6, a6, a4
40081342:	886a      	add.n	a8, a8, a6
40081344:	f0c762        	addi	a6, a7, -16
40081347:	0668      	l32i.n	a6, a6, 0
40081349:	6148      	l32i.n	a4, a1, 24
4008134b:	0448      	l32i.n	a4, a4, 0
4008134d:	826640        	mull	a6, a6, a4
40081350:	886a      	add.n	a8, a8, a6
40081352:	f4c762        	addi	a6, a7, -12
40081355:	0668      	l32i.n	a6, a6, 0
40081357:	2148      	l32i.n	a4, a1, 8
40081359:	0448      	l32i.n	a4, a4, 0
4008135b:	826640        	mull	a6, a6, a4
4008135e:	886a      	add.n	a8, a8, a6
40081360:	f8c762        	addi	a6, a7, -8
40081363:	0668      	l32i.n	a6, a6, 0
40081365:	3148      	l32i.n	a4, a1, 12
40081367:	0448      	l32i.n	a4, a4, 0
40081369:	826640        	mull	a6, a6, a4
4008136c:	886a      	add.n	a8, a8, a6
4008136e:	fcc762        	addi	a6, a7, -4
40081371:	0668      	l32i.n	a6, a6, 0
40081373:	4148      	l32i.n	a4, a1, 16
40081375:	0448      	l32i.n	a4, a4, 0
40081377:	826640        	mull	a6, a6, a4
4008137a:	0a4d      	mov.n	a4, a10
4008137c:	03ad      	mov.n	a10, a3
4008137e:	886a      	add.n	a8, a8, a6
40081380:	0778      	l32i.n	a7, a7, 0
40081382:	0a68      	l32i.n	a6, a10, 0
40081384:	827760        	mull	a7, a7, a6
40081387:	887a      	add.n	a8, a8, a7
40081389:	5178      	l32i.n	a7, a1, 20
4008138b:	887a      	add.n	a8, a8, a7
4008138d:	418880        	srli	a8, a8, 8
40081390:	f4fa      	add.n	a15, a4, a15
40081392:	0f89      	s32i.n	a8, a15, 0
40081394:	098d      	mov.n	a8, a9
40081396:	bb1b      	addi.n	a11, a11, 1
40081398:	02be87        	bgeu	a14, a8, 4008139e <fir+0x15a>
4008139b:	ffc0c6        	j	400812a2 <fir+0x5e>
4008139e:	082d      	mov.n	a2, a8
400813a0:	f01d      	retw.n
