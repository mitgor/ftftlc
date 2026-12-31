40081000 <heapsort-0x4>:
40081000:	000000        	ill
40081003:	80          	.byte	0x80

40081004 <heapsort>:
40081004:	004136        	entry	a1, 32
40081007:	01b316        	beqz	a3, 40081026 <heapsort+0x22>
4008100a:	080c      	movi.n	a8, 0
4008100c:	fffd91        	l32r	a9, 40081000 <run+0xfa4> (80000000 <fir+0x3ff7ee90>)
4008100f:	03ad      	mov.n	a10, a3
40081011:	b48a      	add.n	a11, a4, a8
40081013:	c28a      	add.n	a12, a2, a8
40081015:	0cc8      	l32i.n	a12, a12, 0
40081017:	30cc90        	xor	a12, a12, a9
4008101a:	0bc9      	s32i.n	a12, a11, 0
4008101c:	884b      	addi.n	a8, a8, 4
4008101e:	aa0b      	addi.n	a10, a10, -1
40081020:	feda56        	bnez	a10, 40081011 <heapsort+0xd>
40081023:	031366        	bnei	a3, 1, 4008102a <heapsort+0x26>
40081026:	032d      	mov.n	a2, a3
40081028:	f01d      	retw.n
4008102a:	41b130        	srli	a11, a3, 1
4008102d:	080c      	movi.n	a8, 0
4008102f:	190c      	movi.n	a9, 1
40081031:	03ad      	mov.n	a10, a3
40081033:	000246        	j	40081040 <heapsort+0x3c>
40081036:	0edd      	mov.n	a13, a14
40081038:	a0dd40        	addx4	a13, a13, a4
4008103b:	0dc9      	s32i.n	a12, a13, 0
4008103d:	e5b9a7        	bgeu	a9, a10, 40081026 <heapsort+0x22>
40081040:	014b16        	beqz	a11, 40081058 <heapsort+0x54>
40081043:	bb0b      	addi.n	a11, a11, -1
40081045:	a0cb40        	addx4	a12, a11, a4
40081048:	0cc8      	l32i.n	a12, a12, 0
4008104a:	117bf0        	slli	a7, a11, 1
4008104d:	20f790        	or	a15, a7, a9
40081050:	0bdd      	mov.n	a13, a11
40081052:	e2bfa7        	bgeu	a15, a10, 40081038 <heapsort+0x34>
40081055:	0005c6        	j	40081070 <heapsort+0x6c>
40081058:	aa0b      	addi.n	a10, a10, -1
4008105a:	a0ba40        	addx4	a11, a10, a4
4008105d:	0bc8      	l32i.n	a12, a11, 0
4008105f:	04d8      	l32i.n	a13, a4, 0
40081061:	0bd9      	s32i.n	a13, a11, 0
40081063:	08bd      	mov.n	a11, a8
40081065:	117bf0        	slli	a7, a11, 1
40081068:	20f790        	or	a15, a7, a9
4008106b:	0bdd      	mov.n	a13, a11
4008106d:	c7bfa7        	bgeu	a15, a10, 40081038 <heapsort+0x34>
40081070:	0bed      	mov.n	a14, a11
40081072:	d72b      	addi.n	a13, a7, 2
40081074:	0cbda7        	bgeu	a13, a10, 40081084 <heapsort+0x80>
40081077:	a07d40        	addx4	a7, a13, a4
4008107a:	0778      	l32i.n	a7, a7, 0
4008107c:	a06f40        	addx4	a6, a15, a4
4008107f:	0668      	l32i.n	a6, a6, 0
40081081:	013677        	bltu	a6, a7, 40081086 <heapsort+0x82>
40081084:	0fdd      	mov.n	a13, a15
40081086:	a0fd40        	addx4	a15, a13, a4
40081089:	0ff8      	l32i.n	a15, a15, 0
4008108b:	a7bcf7        	bgeu	a12, a15, 40081036 <heapsort+0x32>
4008108e:	a0ee40        	addx4	a14, a14, a4
40081091:	0ef9      	s32i.n	a15, a14, 0
40081093:	117df0        	slli	a7, a13, 1
40081096:	20f790        	or	a15, a7, a9
40081099:	0ded      	mov.n	a14, a13
4008109b:	d33fa7        	bltu	a15, a10, 40081072 <heapsort+0x6e>
4008109e:	ffe586        	j	40081038 <heapsort+0x34>
400810a1:	000000        	ill

400810a4 <decimal>:
400810a4:	006136        	entry	a1, 48
400810a7:	0149      	s32i.n	a4, a1, 0
400810a9:	052316        	beqz	a3, 400810ff <decimal+0x5b>
400810ac:	090c      	movi.n	a9, 0
400810ae:	8a1c      	movi.n	a10, 24
400810b0:	cb7c      	movi.n	a11, -4
400810b2:	ffa0c2        	movi	a12, 255
400810b5:	cd2c      	movi.n	a13, 44
400810b7:	a40c      	movi.n	a4, 10
400810b9:	09fd      	mov.n	a15, a9
400810bb:	098d      	mov.n	a8, a9
400810bd:	097d      	mov.n	a7, a9
400810bf:	096d      	mov.n	a6, a9
400810c1:	000446        	j	400810d6 <decimal+0x32>
400810c4:	01e8      	l32i.n	a14, a1, 0
400810c6:	a0e8e0        	addx4	a14, a8, a14
400810c9:	0e69      	s32i.n	a6, a14, 0
400810cb:	881b      	addi.n	a8, a8, 1
400810cd:	096d      	mov.n	a6, a9
400810cf:	ff8b      	addi.n	a15, a15, 8
400810d1:	771b      	addi.n	a7, a7, 1
400810d3:	241377        	beq	a3, a7, 400810fb <decimal+0x57>
400810d6:	105fa0        	and	a5, a15, a10
400810d9:	10e7b0        	and	a14, a7, a11
400810dc:	e2ea      	add.n	a14, a2, a14
400810de:	0ee8      	l32i.n	a14, a14, 0
400810e0:	400500        	ssr	a5
400810e3:	91e0e0        	srl	a14, a14
400810e6:	105ec0        	and	a5, a14, a12
400810e9:	d715d7        	beq	a5, a13, 400810c4 <decimal+0x20>
400810ec:	82e640        	mull	a14, a6, a4
400810ef:	ee5a      	add.n	a14, a14, a5
400810f1:	d0ce62        	addi	a6, a14, -48
400810f4:	ff8b      	addi.n	a15, a15, 8
400810f6:	771b      	addi.n	a7, a7, 1
400810f8:	da9377        	bne	a3, a7, 400810d6 <decimal+0x32>
400810fb:	082d      	mov.n	a2, a8
400810fd:	f01d      	retw.n
400810ff:	080c      	movi.n	a8, 0
40081101:	082d      	mov.n	a2, a8
40081103:	f01d      	retw.n
40081105:	000000        	ill

40081108 <histogram>:
40081108:	004136        	entry	a1, 32
4008110b:	080c      	movi.n	a8, 0
4008110d:	00a492        	movi	a9, 0x400
40081110:	08ad      	mov.n	a10, a8
40081112:	b4aa      	add.n	a11, a4, a10
40081114:	0b89      	s32i.n	a8, a11, 0
40081116:	aa4b      	addi.n	a10, a10, 4
40081118:	f69a97        	bne	a10, a9, 40081112 <histogram+0xa>
4008111b:	049316        	beqz	a3, 40081168 <histogram+0x60>
4008111e:	ffa082        	movi	a8, 255
40081121:	fca392        	movi	a9, 0x3fc
40081124:	6a1c      	movi.n	a10, 22
40081126:	02b8      	l32i.n	a11, a2, 0
40081128:	10cb80        	and	a12, a11, a8
4008112b:	a0cc40        	addx4	a12, a12, a4
4008112e:	0cd8      	l32i.n	a13, a12, 0
40081130:	dd1b      	addi.n	a13, a13, 1
40081132:	0cd9      	s32i.n	a13, a12, 0
40081134:	41c6b0        	srli	a12, a11, 6
40081137:	10cc90        	and	a12, a12, a9
4008113a:	c4ca      	add.n	a12, a4, a12
4008113c:	0cd8      	l32i.n	a13, a12, 0
4008113e:	dd1b      	addi.n	a13, a13, 1
40081140:	0cd9      	s32i.n	a13, a12, 0
40081142:	41ceb0        	srli	a12, a11, 14
40081145:	10cc90        	and	a12, a12, a9
40081148:	c4ca      	add.n	a12, a4, a12
4008114a:	0cd8      	l32i.n	a13, a12, 0
4008114c:	dd1b      	addi.n	a13, a13, 1
4008114e:	0cd9      	s32i.n	a13, a12, 0
40081150:	400a00        	ssr	a10
40081153:	91b0b0        	srl	a11, a11
40081156:	10bb90        	and	a11, a11, a9
40081159:	b4ba      	add.n	a11, a4, a11
4008115b:	0bc8      	l32i.n	a12, a11, 0
4008115d:	cc1b      	addi.n	a12, a12, 1
4008115f:	0bc9      	s32i.n	a12, a11, 0
40081161:	224b      	addi.n	a2, a2, 4
40081163:	330b      	addi.n	a3, a3, -1
40081165:	fbd356        	bnez	a3, 40081126 <histogram+0x1e>
40081168:	00a122        	movi	a2, 0x100
4008116b:	f01d      	retw.n
4008116d:	000000        	ill

40081170 <fir>:
40081170:	004136        	entry	a1, 32
40081173:	0bd316        	beqz	a3, 40081234 <fir+0xc4>
40081176:	20c282        	addi	a8, a2, 32
40081179:	80a092        	movi	a9, 128
4008117c:	03ad      	mov.n	a10, a3
4008117e:	15b8      	l32i.n	a11, a5, 4
40081180:	e4c8c2        	addi	a12, a8, -28
40081183:	0cc8      	l32i.n	a12, a12, 0
40081185:	82bbc0        	mull	a11, a11, a12
40081188:	05c8      	l32i.n	a12, a5, 0
4008118a:	e0c8d2        	addi	a13, a8, -32
4008118d:	0dd8      	l32i.n	a13, a13, 0
4008118f:	82ccd0        	mull	a12, a12, a13
40081192:	bcba      	add.n	a11, a12, a11
40081194:	25c8      	l32i.n	a12, a5, 8
40081196:	e8c8d2        	addi	a13, a8, -24
40081199:	0dd8      	l32i.n	a13, a13, 0
4008119b:	82ccd0        	mull	a12, a12, a13
4008119e:	bbca      	add.n	a11, a11, a12
400811a0:	35c8      	l32i.n	a12, a5, 12
400811a2:	ecc8d2        	addi	a13, a8, -20
400811a5:	0dd8      	l32i.n	a13, a13, 0
400811a7:	82ccd0        	mull	a12, a12, a13
400811aa:	bbca      	add.n	a11, a11, a12
400811ac:	45c8      	l32i.n	a12, a5, 16
400811ae:	f0c8d2        	addi	a13, a8, -16
400811b1:	0dd8      	l32i.n	a13, a13, 0
400811b3:	82ccd0        	mull	a12, a12, a13
400811b6:	bbca      	add.n	a11, a11, a12
400811b8:	55c8      	l32i.n	a12, a5, 20
400811ba:	f4c8d2        	addi	a13, a8, -12
400811bd:	0dd8      	l32i.n	a13, a13, 0
400811bf:	82ccd0        	mull	a12, a12, a13
400811c2:	bbca      	add.n	a11, a11, a12
400811c4:	65c8      	l32i.n	a12, a5, 24
400811c6:	f8c8d2        	addi	a13, a8, -8
400811c9:	0dd8      	l32i.n	a13, a13, 0
400811cb:	82ccd0        	mull	a12, a12, a13
400811ce:	bbca      	add.n	a11, a11, a12
400811d0:	75c8      	l32i.n	a12, a5, 28
400811d2:	fcc8d2        	addi	a13, a8, -4
400811d5:	0dd8      	l32i.n	a13, a13, 0
400811d7:	82ccd0        	mull	a12, a12, a13
400811da:	bbca      	add.n	a11, a11, a12
400811dc:	08c8      	l32i.n	a12, a8, 0
400811de:	85d8      	l32i.n	a13, a5, 32
400811e0:	82cdc0        	mull	a12, a13, a12
400811e3:	bbca      	add.n	a11, a11, a12
400811e5:	18c8      	l32i.n	a12, a8, 4
400811e7:	95d8      	l32i.n	a13, a5, 36
400811e9:	82cdc0        	mull	a12, a13, a12
400811ec:	bbca      	add.n	a11, a11, a12
400811ee:	28c8      	l32i.n	a12, a8, 8
400811f0:	a5d8      	l32i.n	a13, a5, 40
400811f2:	82cdc0        	mull	a12, a13, a12
400811f5:	bbca      	add.n	a11, a11, a12
400811f7:	38c8      	l32i.n	a12, a8, 12
400811f9:	b5d8      	l32i.n	a13, a5, 44
400811fb:	82cdc0        	mull	a12, a13, a12
400811fe:	bbca      	add.n	a11, a11, a12
40081200:	48c8      	l32i.n	a12, a8, 16
40081202:	c5d8      	l32i.n	a13, a5, 48
40081204:	82cdc0        	mull	a12, a13, a12
40081207:	bbca      	add.n	a11, a11, a12
40081209:	58c8      	l32i.n	a12, a8, 20
4008120b:	d5d8      	l32i.n	a13, a5, 52
4008120d:	82cdc0        	mull	a12, a13, a12
40081210:	bbca      	add.n	a11, a11, a12
40081212:	68c8      	l32i.n	a12, a8, 24
40081214:	e5d8      	l32i.n	a13, a5, 56
40081216:	82cdc0        	mull	a12, a13, a12
40081219:	bbca      	add.n	a11, a11, a12
4008121b:	78c8      	l32i.n	a12, a8, 28
4008121d:	f5d8      	l32i.n	a13, a5, 60
4008121f:	82cdc0        	mull	a12, a13, a12
40081222:	bbca      	add.n	a11, a11, a12
40081224:	bb9a      	add.n	a11, a11, a9
40081226:	41b8b0        	srli	a11, a11, 8
40081229:	04b9      	s32i.n	a11, a4, 0
4008122b:	884b      	addi.n	a8, a8, 4
4008122d:	444b      	addi.n	a4, a4, 4
4008122f:	aa0b      	addi.n	a10, a10, -1
40081231:	f49a56        	bnez	a10, 4008117e <fir+0xe>
40081234:	032d      	mov.n	a2, a3
40081236:	f01d      	retw.n
