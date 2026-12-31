40081000 <heapsort-0x4>:
40081000:	80000000

40081004 <heapsort>:
40081004:	004136        	entry	a1, 32
40081007:	04cd      	mov.n	a12, a4
40081009:	08e316        	beqz	a3, 4008109b <heapsort+0x97>
4008100c:	1193e0        	slli	a9, a3, 2
4008100f:	fcc992        	addi	a9, a9, -4
40081012:	419290        	srli	a9, a9, 2
40081015:	fffad1        	l32r	a13, 40081000 <run+0xfa4> (80000000 <fir+0x3ff7eeb0>)
40081018:	02ad      	mov.n	a10, a2
4008101a:	04bd      	mov.n	a11, a4
4008101c:	991b      	addi.n	a9, a9, 1
4008101e:	0a8976        	loop	a9, 4008102c <heapsort+0x28>
40081021:	0a88      	l32i.n	a8, a10, 0
40081023:	aa4b      	addi.n	a10, a10, 4
40081025:	3088d0        	xor	a8, a8, a13
40081028:	0b89      	s32i.n	a8, a11, 0
4008102a:	bb4b      	addi.n	a11, a11, 4
4008102c:	417130        	srli	a7, a3, 1
4008102f:	681326        	beqi	a3, 1, 4008109b <heapsort+0x97>
40081032:	03ed      	mov.n	a14, a3
40081034:	160c      	movi.n	a6, 1
40081036:	f78c      	beqz.n	a7, 40081049 <heapsort+0x45>
40081038:	770b      	addi.n	a7, a7, -1
4008103a:	977a      	add.n	a9, a7, a7
4008103c:	a087c0        	addx4	a8, a7, a12
4008103f:	991b      	addi.n	a9, a9, 1
40081041:	08f8      	l32i.n	a15, a8, 0
40081043:	1239e7        	bltu	a9, a14, 40081059 <heapsort+0x55>
40081046:	fffb06        	j	40081036 <heapsort+0x32>
40081049:	0c98      	l32i.n	a9, a12, 0
4008104b:	ee0b      	addi.n	a14, a14, -1
4008104d:	a08ec0        	addx4	a8, a14, a12
40081050:	08f8      	l32i.n	a15, a8, 0
40081052:	0899      	s32i.n	a9, a8, 0
40081054:	391e26        	beqi	a14, 1, 40081091 <heapsort+0x8d>
40081057:	069d      	mov.n	a9, a6
40081059:	07ad      	mov.n	a10, a7
4008105b:	000046        	j	40081060 <heapsort+0x5c>
4008105e:	08ad      	mov.n	a10, a8
40081060:	8a1b      	addi.n	a8, a10, 1
40081062:	b058c0        	addx8	a5, a8, a12
40081065:	a0d9c0        	addx4	a13, a9, a12
40081068:	888a      	add.n	a8, a8, a8
4008106a:	0db8      	l32i.n	a11, a13, 0
4008106c:	04b8e7        	bgeu	a8, a14, 40081074 <heapsort+0x70>
4008106f:	0548      	l32i.n	a4, a5, 0
40081071:	043b47        	bltu	a11, a4, 40081079 <heapsort+0x75>
40081074:	098d      	mov.n	a8, a9
40081076:	0000c6        	j	4008107d <heapsort+0x79>
40081079:	04bd      	mov.n	a11, a4
4008107b:	05dd      	mov.n	a13, a5
4008107d:	988a      	add.n	a9, a8, a8
4008107f:	991b      	addi.n	a9, a9, 1
40081081:	a0aac0        	addx4	a10, a10, a12
40081084:	0ebfb7        	bgeu	a15, a11, 40081096 <heapsort+0x92>
40081087:	0ab9      	s32i.n	a11, a10, 0
40081089:	d139e7        	bltu	a9, a14, 4008105e <heapsort+0x5a>
4008108c:	0dad      	mov.n	a10, a13
4008108e:	000106        	j	40081096 <heapsort+0x92>
40081091:	0cf9      	s32i.n	a15, a12, 0
40081093:	000106        	j	4008109b <heapsort+0x97>
40081096:	0af9      	s32i.n	a15, a10, 0
40081098:	ffe686        	j	40081036 <heapsort+0x32>
4008109b:	032d      	mov.n	a2, a3
4008109d:	f01d      	retw.n
	...

400810a0 <decimal>:
400810a0:	004136        	entry	a1, 32
400810a3:	02cd      	mov.n	a12, a2
400810a5:	c3bc      	beqz.n	a3, 400810e5 <decimal+0x45>
400810a7:	0a0c      	movi.n	a10, 0
400810a9:	0abd      	mov.n	a11, a10
400810ab:	0a2d      	mov.n	a2, a10
400810ad:	cd2c      	movi.n	a13, 44
400810af:	0aed      	mov.n	a14, a10
400810b1:	4182a0        	srli	a8, a10, 2
400810b4:	a088c0        	addx4	a8, a8, a12
400810b7:	0888      	l32i.n	a8, a8, 0
400810b9:	a09bb0        	addx4	a9, a11, a11
400810bc:	402a00        	ssa8l	a10
400810bf:	918080        	srl	a8, a8
400810c2:	748080        	extui	a8, a8, 0, 8
400810c5:	909980        	addx2	a9, a9, a8
400810c8:	0c98d7        	bne	a8, a13, 400810d8 <decimal+0x38>
400810cb:	a08240        	addx4	a8, a2, a4
400810ce:	08b9      	s32i.n	a11, a8, 0
400810d0:	221b      	addi.n	a2, a2, 1
400810d2:	0ebd      	mov.n	a11, a14
400810d4:	0000c6        	j	400810db <decimal+0x3b>
400810d7:	00          	.byte	00
400810d8:	d0c9b2        	addi	a11, a9, -48
400810db:	aa1b      	addi.n	a10, a10, 1
400810dd:	330b      	addi.n	a3, a3, -1
400810df:	fce356        	bnez	a3, 400810b1 <decimal+0x11>
400810e2:	000046        	j	400810e7 <decimal+0x47>
400810e5:	032d      	mov.n	a2, a3
400810e7:	f01d      	retw.n
400810e9:	000000        	ill

400810ec <histogram>:
400810ec:	004136        	entry	a1, 32
400810ef:	04bd      	mov.n	a11, a4
400810f1:	049d      	mov.n	a9, a4
400810f3:	00a0a2        	movi	a10, 0
400810f6:	00a182        	movi	a8, 0x100
400810f9:	038876        	loop	a8, 40081100 <histogram+0x14>
400810fc:	09a9      	s32i.n	a10, a9, 0
400810fe:	994b      	addi.n	a9, a9, 4
40081100:	044316        	beqz	a3, 40081148 <histogram+0x5c>
40081103:	11c3e0        	slli	a12, a3, 2
40081106:	fcccc2        	addi	a12, a12, -4
40081109:	41c2c0        	srli	a12, a12, 2
4008110c:	02dd      	mov.n	a13, a2
4008110e:	01ccc2        	addi	a12, a12, 1
40081111:	338c76        	loop	a12, 40081148 <histogram+0x5c>
40081114:	0d88      	l32i.n	a8, a13, 0
40081116:	dd4b      	addi.n	a13, a13, 4
40081118:	749080        	extui	a9, a8, 0, 8
4008111b:	a099b0        	addx4	a9, a9, a11
4008111e:	09e8      	l32i.n	a14, a9, 0
40081120:	74a880        	extui	a10, a8, 8, 8
40081123:	ee1b      	addi.n	a14, a14, 1
40081125:	09e9      	s32i.n	a14, a9, 0
40081127:	a0aab0        	addx4	a10, a10, a11
4008112a:	0ae8      	l32i.n	a14, a10, 0
4008112c:	759080        	extui	a9, a8, 16, 8
4008112f:	ee1b      	addi.n	a14, a14, 1
40081131:	0ae9      	s32i.n	a14, a10, 0
40081133:	a099b0        	addx4	a9, a9, a11
40081136:	09a8      	l32i.n	a10, a9, 0
40081138:	758880        	extui	a8, a8, 24, 8
4008113b:	aa1b      	addi.n	a10, a10, 1
4008113d:	09a9      	s32i.n	a10, a9, 0
4008113f:	a088b0        	addx4	a8, a8, a11
40081142:	0898      	l32i.n	a9, a8, 0
40081144:	991b      	addi.n	a9, a9, 1
40081146:	0899      	s32i.n	a9, a8, 0
40081148:	00a122        	movi	a2, 0x100
4008114b:	f01d      	retw.n
4008114d:	000000        	ill

40081150 <fir>:
40081150:	006136        	entry	a1, 48
40081153:	059d      	mov.n	a9, a5
40081155:	0b3316        	beqz	a3, 4008120c <fir+0xbc>
40081158:	1173e0        	slli	a7, a3, 2
4008115b:	fcc772        	addi	a7, a7, -4
4008115e:	417270        	srli	a7, a7, 2
40081161:	028d      	mov.n	a8, a2
40081163:	046d      	mov.n	a6, a4
40081165:	80a052        	movi	a5, 128
40081168:	771b      	addi.n	a7, a7, 1
4008116a:	0139      	s32i.n	a3, a1, 0
4008116c:	08a8      	l32i.n	a10, a8, 0
4008116e:	18c8      	l32i.n	a12, a8, 4
40081170:	09d8      	l32i.n	a13, a9, 0
40081172:	19b8      	l32i.n	a11, a9, 4
40081174:	28f8      	l32i.n	a15, a8, 8
40081176:	2948      	l32i.n	a4, a9, 8
40081178:	82ccb0        	mull	a12, a12, a11
4008117b:	82aad0        	mull	a10, a10, a13
4008117e:	38e8      	l32i.n	a14, a8, 12
40081180:	39b8      	l32i.n	a11, a9, 12
40081182:	4828      	l32i.n	a2, a8, 16
40081184:	49d8      	l32i.n	a13, a9, 16
40081186:	82ff40        	mull	a15, a15, a4
40081189:	aaca      	add.n	a10, a10, a12
4008118b:	5848      	l32i.n	a4, a8, 20
4008118d:	59c8      	l32i.n	a12, a9, 20
4008118f:	82eeb0        	mull	a14, a14, a11
40081192:	aa5a      	add.n	a10, a10, a5
40081194:	68b8      	l32i.n	a11, a8, 24
40081196:	6938      	l32i.n	a3, a9, 24
40081198:	ffaa      	add.n	a15, a15, a10
4008119a:	82d2d0        	mull	a13, a2, a13
4008119d:	78a8      	l32i.n	a10, a8, 28
4008119f:	7928      	l32i.n	a2, a9, 28
400811a1:	eefa      	add.n	a14, a14, a15
400811a3:	82c4c0        	mull	a12, a4, a12
400811a6:	88f8      	l32i.n	a15, a8, 32
400811a8:	8948      	l32i.n	a4, a9, 32
400811aa:	ddea      	add.n	a13, a13, a14
400811ac:	82bb30        	mull	a11, a11, a3
400811af:	98e8      	l32i.n	a14, a8, 36
400811b1:	9938      	l32i.n	a3, a9, 36
400811b3:	ccda      	add.n	a12, a12, a13
400811b5:	82aa20        	mull	a10, a10, a2
400811b8:	a8d8      	l32i.n	a13, a8, 40
400811ba:	a928      	l32i.n	a2, a9, 40
400811bc:	bbca      	add.n	a11, a11, a12
400811be:	82ff40        	mull	a15, a15, a4
400811c1:	b8c8      	l32i.n	a12, a8, 44
400811c3:	b948      	l32i.n	a4, a9, 44
400811c5:	aaba      	add.n	a10, a10, a11
400811c7:	82ee30        	mull	a14, a14, a3
400811ca:	c8b8      	l32i.n	a11, a8, 48
400811cc:	ffaa      	add.n	a15, a15, a10
400811ce:	82dd20        	mull	a13, a13, a2
400811d1:	c938      	l32i.n	a3, a9, 48
400811d3:	d8a8      	l32i.n	a10, a8, 52
400811d5:	eefa      	add.n	a14, a14, a15
400811d7:	d928      	l32i.n	a2, a9, 52
400811d9:	82cc40        	mull	a12, a12, a4
400811dc:	e8f8      	l32i.n	a15, a8, 56
400811de:	e948      	l32i.n	a4, a9, 56
400811e0:	ddea      	add.n	a13, a13, a14
400811e2:	82bb30        	mull	a11, a11, a3
400811e5:	f8e8      	l32i.n	a14, a8, 60
400811e7:	822a20        	mull	a2, a10, a2
400811ea:	ccda      	add.n	a12, a12, a13
400811ec:	f9a8      	l32i.n	a10, a9, 60
400811ee:	82ff40        	mull	a15, a15, a4
400811f1:	bbca      	add.n	a11, a11, a12
400811f3:	82eea0        	mull	a14, a14, a10
400811f6:	a2ba      	add.n	a10, a2, a11
400811f8:	ffaa      	add.n	a15, a15, a10
400811fa:	aefa      	add.n	a10, a14, a15
400811fc:	41a8a0        	srli	a10, a10, 8
400811ff:	06a9      	s32i.n	a10, a6, 0
40081201:	884b      	addi.n	a8, a8, 4
40081203:	664b      	addi.n	a6, a6, 4
40081205:	770b      	addi.n	a7, a7, -1
40081207:	f61756        	bnez	a7, 4008116c <fir+0x1c>
4008120a:	0138      	l32i.n	a3, a1, 0
4008120c:	032d      	mov.n	a2, a3
4008120e:	f01d      	retw.n
