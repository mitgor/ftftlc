40381000 <heapsort-0x4>:
40381000:	000000        	ill
40381003:	80          	.byte	0x80

40381004 <heapsort>:
40381004:	004136        	entry	a1, 32
40381007:	0bc316        	beqz	a3, 403810c7 <heapsort+0xc3>
4038100a:	fffd81        	l32r	a8, 40381000 <run+0xfa4> (80000000 <fir+0x3fc7ee88>)
4038100d:	2b23b6        	bltui	a3, 2, 4038103c <heapsort+0x38>
40381010:	a30b      	addi.n	a10, a3, -1
40381012:	090c      	movi.n	a9, 0
40381014:	4b0c      	movi.n	a11, 4
40381016:	a0c940        	addx4	a12, a9, a4
40381019:	a0d920        	addx4	a13, a9, a2
4038101c:	0dd8      	l32i.n	a13, a13, 0
4038101e:	30dd80        	xor	a13, a13, a8
40381021:	0cd9      	s32i.n	a13, a12, 0
40381023:	a0c9b0        	addx4	a12, a9, a11
40381026:	d4ca      	add.n	a13, a4, a12
40381028:	c2ca      	add.n	a12, a2, a12
4038102a:	0cc8      	l32i.n	a12, a12, 0
4038102c:	30cc80        	xor	a12, a12, a8
4038102f:	0dc9      	s32i.n	a12, a13, 0
40381031:	992b      	addi.n	a9, a9, 2
40381033:	df39a7        	bltu	a9, a10, 40381016 <heapsort+0x12>
40381036:	043937        	bltu	a9, a3, 4038103e <heapsort+0x3a>
40381039:	0004c6        	j	40381050 <heapsort+0x4c>
4038103c:	090c      	movi.n	a9, 0
4038103e:	a0a940        	addx4	a10, a9, a4
40381041:	a0b920        	addx4	a11, a9, a2
40381044:	0bb8      	l32i.n	a11, a11, 0
40381046:	30bb80        	xor	a11, a11, a8
40381049:	0ab9      	s32i.n	a11, a10, 0
4038104b:	991b      	addi.n	a9, a9, 1
4038104d:	ed3937        	bltu	a9, a3, 4038103e <heapsort+0x3a>
40381050:	7323b6        	bltui	a3, 2, 403810c7 <heapsort+0xc3>
40381053:	418130        	srli	a8, a3, 1
40381056:	190c      	movi.n	a9, 1
40381058:	2a0c      	movi.n	a10, 2
4038105a:	03bd      	mov.n	a11, a3
4038105c:	000246        	j	40381069 <heapsort+0x65>
4038105f:	0ded      	mov.n	a14, a13
40381061:	a0de40        	addx4	a13, a14, a4
40381064:	0dc9      	s32i.n	a12, a13, 0
40381066:	5db9b7        	bgeu	a9, a11, 403810c7 <heapsort+0xc3>
40381069:	014816        	beqz	a8, 40381081 <heapsort+0x7d>
4038106c:	880b      	addi.n	a8, a8, -1
4038106e:	a0c840        	addx4	a12, a8, a4
40381071:	0cc8      	l32i.n	a12, a12, 0
40381073:	08dd      	mov.n	a13, a8
40381075:	11edf0        	slli	a14, a13, 1
40381078:	20ee90        	or	a14, a14, a9
4038107b:	183eb7        	bltu	a14, a11, 40381097 <heapsort+0x93>
4038107e:	fff746        	j	4038105f <heapsort+0x5b>
40381081:	bb0b      	addi.n	a11, a11, -1
40381083:	a0db40        	addx4	a13, a11, a4
40381086:	0dc8      	l32i.n	a12, a13, 0
40381088:	04e8      	l32i.n	a14, a4, 0
4038108a:	0de9      	s32i.n	a14, a13, 0
4038108c:	0d0c      	movi.n	a13, 0
4038108e:	11edf0        	slli	a14, a13, 1
40381091:	20ee90        	or	a14, a14, a9
40381094:	c7beb7        	bgeu	a14, a11, 4038105f <heapsort+0x5b>
40381097:	11edf0        	slli	a14, a13, 1
4038109a:	20fe90        	or	a15, a14, a9
4038109d:	a07f40        	addx4	a7, a15, a4
403810a0:	90eda0        	addx2	a14, a13, a10
403810a3:	0768      	l32i.n	a6, a7, 0
403810a5:	04beb7        	bgeu	a14, a11, 403810ad <heapsort+0xa9>
403810a8:	1778      	l32i.n	a7, a7, 4
403810aa:	033677        	bltu	a6, a7, 403810b1 <heapsort+0xad>
403810ad:	0fed      	mov.n	a14, a15
403810af:	067d      	mov.n	a7, a6
403810b1:	aabc77        	bgeu	a12, a7, 4038105f <heapsort+0x5b>
403810b4:	a0dd40        	addx4	a13, a13, a4
403810b7:	0d79      	s32i.n	a7, a13, 0
403810b9:	11def0        	slli	a13, a14, 1
403810bc:	20fd90        	or	a15, a13, a9
403810bf:	0edd      	mov.n	a13, a14
403810c1:	d23fb7        	bltu	a15, a11, 40381097 <heapsort+0x93>
403810c4:	ffe646        	j	40381061 <heapsort+0x5d>
403810c7:	032d      	mov.n	a2, a3
403810c9:	f01d      	retw.n
	...

403810cc <decimal>:
403810cc:	004136        	entry	a1, 32
403810cf:	028d      	mov.n	a8, a2
403810d1:	031316        	beqz	a3, 40381106 <decimal+0x3a>
403810d4:	090c      	movi.n	a9, 0
403810d6:	ca2c      	movi.n	a10, 44
403810d8:	ab0c      	movi.n	a11, 10
403810da:	092d      	mov.n	a2, a9
403810dc:	09cd      	mov.n	a12, a9
403810de:	09dd      	mov.n	a13, a9
403810e0:	e8ca      	add.n	a14, a8, a12
403810e2:	000ee2        	l8ui	a14, a14, 0
403810e5:	0f1ea7        	beq	a14, a10, 403810f8 <decimal+0x2c>
403810e8:	82ddb0        	mull	a13, a13, a11
403810eb:	ddea      	add.n	a13, a13, a14
403810ed:	d0cdd2        	addi	a13, a13, -48
403810f0:	cc1b      	addi.n	a12, a12, 1
403810f2:	ea3c37        	bltu	a12, a3, 403810e0 <decimal+0x14>
403810f5:	0002c6        	j	40381104 <decimal+0x38>
403810f8:	a0e240        	addx4	a14, a2, a4
403810fb:	0ed9      	s32i.n	a13, a14, 0
403810fd:	cc1b      	addi.n	a12, a12, 1
403810ff:	221b      	addi.n	a2, a2, 1
40381101:	d93c37        	bltu	a12, a3, 403810de <decimal+0x12>
40381104:	f01d      	retw.n
40381106:	020c      	movi.n	a2, 0
40381108:	f01d      	retw.n
	...

4038110c <histogram>:
4038110c:	004136        	entry	a1, 32
4038110f:	082c      	movi.n	a8, 32
40381111:	049d      	mov.n	a9, a4
40381113:	000046        	j	40381118 <histogram+0xc>
40381116:	f03d      	nop.n
40381118:	0a0c      	movi.n	a10, 0
4038111a:	128876        	loop	a8, 40381130 <histogram+0x24>
4038111d:	09a9      	s32i.n	a10, a9, 0
4038111f:	19a9      	s32i.n	a10, a9, 4
40381121:	29a9      	s32i.n	a10, a9, 8
40381123:	39a9      	s32i.n	a10, a9, 12
40381125:	49a9      	s32i.n	a10, a9, 16
40381127:	59a9      	s32i.n	a10, a9, 20
40381129:	69a9      	s32i.n	a10, a9, 24
4038112b:	79a9      	s32i.n	a10, a9, 28
4038112d:	20c992        	addi	a9, a9, 32
40381130:	03f316        	beqz	a3, 40381173 <histogram+0x67>
40381133:	001356        	bnez	a3, 40381138 <histogram+0x2c>
40381136:	130c      	movi.n	a3, 1
40381138:	000006        	j	4038113c <histogram+0x30>
4038113c:	048d      	mov.n	a8, a4
4038113e:	318376        	loop	a3, 40381173 <histogram+0x67>
40381141:	000292        	l8ui	a9, a2, 0
40381144:	0102a2        	l8ui	a10, a2, 1
40381147:	0202b2        	l8ui	a11, a2, 2
4038114a:	0302c2        	l8ui	a12, a2, 3
4038114d:	a09980        	addx4	a9, a9, a8
40381150:	09d8      	l32i.n	a13, a9, 0
40381152:	a0aa80        	addx4	a10, a10, a8
40381155:	dd1b      	addi.n	a13, a13, 1
40381157:	09d9      	s32i.n	a13, a9, 0
40381159:	0ad8      	l32i.n	a13, a10, 0
4038115b:	a0bb80        	addx4	a11, a11, a8
4038115e:	dd1b      	addi.n	a13, a13, 1
40381160:	0ad9      	s32i.n	a13, a10, 0
40381162:	0bd8      	l32i.n	a13, a11, 0
40381164:	a0cc80        	addx4	a12, a12, a8
40381167:	dd1b      	addi.n	a13, a13, 1
40381169:	0bd9      	s32i.n	a13, a11, 0
4038116b:	0cd8      	l32i.n	a13, a12, 0
4038116d:	224b      	addi.n	a2, a2, 4
4038116f:	dd1b      	addi.n	a13, a13, 1
40381171:	0cd9      	s32i.n	a13, a12, 0
40381173:	00a122        	movi	a2, 0x100
40381176:	f01d      	retw.n

40381178 <fir>:
40381178:	006136        	entry	a1, 48
4038117b:	104316        	beqz	a3, 40381283 <fir+0x10b>
4038117e:	038d      	mov.n	a8, a3
40381180:	0139      	s32i.n	a3, a1, 0
40381182:	fcc892        	addi	a9, a8, -4
40381185:	359c90        	extui	a9, a9, 28, 4
40381188:	01b956        	bnez	a9, 403811a7 <fir+0x2f>
4038118b:	a0a840        	addx4	a10, a8, a4
4038118e:	aa0b      	addi.n	a10, a10, -1
40381190:	c0ba50        	sub	a11, a10, a5
40381193:	1198e0        	slli	a9, a8, 2
40381196:	3fc9c2        	addi	a12, a9, 63
40381199:	0a3bc7        	bltu	a11, a12, 403811a7 <fir+0x2f>
4038119c:	c0ba20        	sub	a11, a10, a2
4038119f:	cc9a      	add.n	a12, a12, a9
403811a1:	fcccc2        	addi	a12, a12, -4
403811a4:	02bbc7        	bgeu	a11, a12, 403811aa <fir+0x32>
403811a7:	0029c6        	j	40381252 <fir+0xda>
403811aa:	fcc882        	addi	a8, a8, -4
403811ad:	ffffc6        	j	403811b0 <fir+0x38>
403811b0:	02d8      	l32i.n	a13, a2, 0
403811b2:	12e8      	l32i.n	a14, a2, 4
403811b4:	22f8      	l32i.n	a15, a2, 8
403811b6:	80a092        	movi	a9, 128
403811b9:	09ad      	mov.n	a10, a9
403811bb:	09bd      	mov.n	a11, a9
403811bd:	09cd      	mov.n	a12, a9
403811bf:	430c      	movi.n	a3, 4
403811c1:	658376        	loop	a3, 4038122a <fir+0xb2>
403811c4:	0568      	l32i.n	a6, a5, 0
403811c6:	3278      	l32i.n	a7, a2, 12
403811c8:	82dd60        	mull	a13, a13, a6
403811cb:	823e60        	mull	a3, a14, a6
403811ce:	99da      	add.n	a9, a9, a13
403811d0:	aa3a      	add.n	a10, a10, a3
403811d2:	82df60        	mull	a13, a15, a6
403811d5:	823760        	mull	a3, a7, a6
403811d8:	bbda      	add.n	a11, a11, a13
403811da:	cc3a      	add.n	a12, a12, a3
403811dc:	1568      	l32i.n	a6, a5, 4
403811de:	42d8      	l32i.n	a13, a2, 16
403811e0:	82ee60        	mull	a14, a14, a6
403811e3:	823f60        	mull	a3, a15, a6
403811e6:	99ea      	add.n	a9, a9, a14
403811e8:	aa3a      	add.n	a10, a10, a3
403811ea:	82e760        	mull	a14, a7, a6
403811ed:	823d60        	mull	a3, a13, a6
403811f0:	bbea      	add.n	a11, a11, a14
403811f2:	cc3a      	add.n	a12, a12, a3
403811f4:	2568      	l32i.n	a6, a5, 8
403811f6:	52e8      	l32i.n	a14, a2, 20
403811f8:	82ff60        	mull	a15, a15, a6
403811fb:	823760        	mull	a3, a7, a6
403811fe:	99fa      	add.n	a9, a9, a15
40381200:	aa3a      	add.n	a10, a10, a3
40381202:	82fd60        	mull	a15, a13, a6
40381205:	823e60        	mull	a3, a14, a6
40381208:	bbfa      	add.n	a11, a11, a15
4038120a:	cc3a      	add.n	a12, a12, a3
4038120c:	3568      	l32i.n	a6, a5, 12
4038120e:	62f8      	l32i.n	a15, a2, 24
40381210:	827760        	mull	a7, a7, a6
40381213:	823d60        	mull	a3, a13, a6
40381216:	997a      	add.n	a9, a9, a7
40381218:	aa3a      	add.n	a10, a10, a3
4038121a:	827e60        	mull	a7, a14, a6
4038121d:	823f60        	mull	a3, a15, a6
40381220:	bb7a      	add.n	a11, a11, a7
40381222:	cc3a      	add.n	a12, a12, a3
40381224:	10c222        	addi	a2, a2, 16
40381227:	10c552        	addi	a5, a5, 16
4038122a:	419890        	srli	a9, a9, 8
4038122d:	0499      	s32i.n	a9, a4, 0
4038122f:	41a8a0        	srli	a10, a10, 8
40381232:	14a9      	s32i.n	a10, a4, 4
40381234:	41b8b0        	srli	a11, a11, 8
40381237:	24b9      	s32i.n	a11, a4, 8
40381239:	41c8c0        	srli	a12, a12, 8
4038123c:	34c9      	s32i.n	a12, a4, 12
4038123e:	d0c222        	addi	a2, a2, -48
40381241:	c0c552        	addi	a5, a5, -64
40381244:	10c442        	addi	a4, a4, 16
40381247:	fcc882        	addi	a8, a8, -4
4038124a:	f628d6        	bgez	a8, 403811b0 <fir+0x38>
4038124d:	884b      	addi.n	a8, a8, 4
4038124f:	02e816        	beqz	a8, 40381281 <fir+0x109>
40381252:	001856        	bnez	a8, 40381257 <fir+0xdf>
40381255:	180c      	movi.n	a8, 1
40381257:	05ad      	mov.n	a10, a5
40381259:	80a092        	movi	a9, 128
4038125c:	000006        	j	40381260 <fir+0xe8>
4038125f:	00          	.byte	00
40381260:	0b1c      	movi.n	a11, 16
40381262:	0c8b76        	loop	a11, 40381272 <fir+0xfa>
40381265:	02c8      	l32i.n	a12, a2, 0
40381267:	0ad8      	l32i.n	a13, a10, 0
40381269:	224b      	addi.n	a2, a2, 4
4038126b:	82ccd0        	mull	a12, a12, a13
4038126e:	aa4b      	addi.n	a10, a10, 4
40381270:	99ca      	add.n	a9, a9, a12
40381272:	419890        	srli	a9, a9, 8
40381275:	0499      	s32i.n	a9, a4, 0
40381277:	c4c222        	addi	a2, a2, -60
4038127a:	444b      	addi.n	a4, a4, 4
4038127c:	880b      	addi.n	a8, a8, -1
4038127e:	fd5856        	bnez	a8, 40381257 <fir+0xdf>
40381281:	0138      	l32i.n	a3, a1, 0
40381283:	032d      	mov.n	a2, a3
40381285:	f01d      	retw.n
