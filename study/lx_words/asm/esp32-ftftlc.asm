40081000 <heapsort-0x4>:
40081000:	000000        	ill
40081003:	80          	.byte	0x80

40081004 <heapsort>:
40081004:	004136        	entry	a1, 32
40081007:	0bc316        	beqz	a3, 400810c7 <heapsort+0xc3>
4008100a:	fffd81        	l32r	a8, 40081000 <run+0xfa4> (80000000 <fir+0x3ff7ee88>)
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
40081050:	7323b6        	bltui	a3, 2, 400810c7 <heapsort+0xc3>
40081053:	418130        	srli	a8, a3, 1
40081056:	190c      	movi.n	a9, 1
40081058:	2a0c      	movi.n	a10, 2
4008105a:	03bd      	mov.n	a11, a3
4008105c:	000246        	j	40081069 <heapsort+0x65>
4008105f:	0ded      	mov.n	a14, a13
40081061:	a0de40        	addx4	a13, a14, a4
40081064:	0dc9      	s32i.n	a12, a13, 0
40081066:	5db9b7        	bgeu	a9, a11, 400810c7 <heapsort+0xc3>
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
40081097:	11edf0        	slli	a14, a13, 1
4008109a:	20fe90        	or	a15, a14, a9
4008109d:	a07f40        	addx4	a7, a15, a4
400810a0:	90eda0        	addx2	a14, a13, a10
400810a3:	0768      	l32i.n	a6, a7, 0
400810a5:	04beb7        	bgeu	a14, a11, 400810ad <heapsort+0xa9>
400810a8:	1778      	l32i.n	a7, a7, 4
400810aa:	033677        	bltu	a6, a7, 400810b1 <heapsort+0xad>
400810ad:	0fed      	mov.n	a14, a15
400810af:	067d      	mov.n	a7, a6
400810b1:	aabc77        	bgeu	a12, a7, 4008105f <heapsort+0x5b>
400810b4:	a0dd40        	addx4	a13, a13, a4
400810b7:	0d79      	s32i.n	a7, a13, 0
400810b9:	11def0        	slli	a13, a14, 1
400810bc:	20fd90        	or	a15, a13, a9
400810bf:	0edd      	mov.n	a13, a14
400810c1:	d23fb7        	bltu	a15, a11, 40081097 <heapsort+0x93>
400810c4:	ffe646        	j	40081061 <heapsort+0x5d>
400810c7:	032d      	mov.n	a2, a3
400810c9:	f01d      	retw.n
	...

400810cc <decimal>:
400810cc:	004136        	entry	a1, 32
400810cf:	028d      	mov.n	a8, a2
400810d1:	031316        	beqz	a3, 40081106 <decimal+0x3a>
400810d4:	090c      	movi.n	a9, 0
400810d6:	ca2c      	movi.n	a10, 44
400810d8:	ab0c      	movi.n	a11, 10
400810da:	092d      	mov.n	a2, a9
400810dc:	09cd      	mov.n	a12, a9
400810de:	09dd      	mov.n	a13, a9
400810e0:	e8ca      	add.n	a14, a8, a12
400810e2:	000ee2        	l8ui	a14, a14, 0
400810e5:	0f1ea7        	beq	a14, a10, 400810f8 <decimal+0x2c>
400810e8:	82ddb0        	mull	a13, a13, a11
400810eb:	ddea      	add.n	a13, a13, a14
400810ed:	d0cdd2        	addi	a13, a13, -48
400810f0:	cc1b      	addi.n	a12, a12, 1
400810f2:	ea3c37        	bltu	a12, a3, 400810e0 <decimal+0x14>
400810f5:	0002c6        	j	40081104 <decimal+0x38>
400810f8:	a0e240        	addx4	a14, a2, a4
400810fb:	0ed9      	s32i.n	a13, a14, 0
400810fd:	cc1b      	addi.n	a12, a12, 1
400810ff:	221b      	addi.n	a2, a2, 1
40081101:	d93c37        	bltu	a12, a3, 400810de <decimal+0x12>
40081104:	f01d      	retw.n
40081106:	020c      	movi.n	a2, 0
40081108:	f01d      	retw.n
	...

4008110c <histogram>:
4008110c:	004136        	entry	a1, 32
4008110f:	082c      	movi.n	a8, 32
40081111:	049d      	mov.n	a9, a4
40081113:	000046        	j	40081118 <histogram+0xc>
40081116:	f03d      	nop.n
40081118:	0a0c      	movi.n	a10, 0
4008111a:	128876        	loop	a8, 40081130 <histogram+0x24>
4008111d:	09a9      	s32i.n	a10, a9, 0
4008111f:	19a9      	s32i.n	a10, a9, 4
40081121:	29a9      	s32i.n	a10, a9, 8
40081123:	39a9      	s32i.n	a10, a9, 12
40081125:	49a9      	s32i.n	a10, a9, 16
40081127:	59a9      	s32i.n	a10, a9, 20
40081129:	69a9      	s32i.n	a10, a9, 24
4008112b:	79a9      	s32i.n	a10, a9, 28
4008112d:	20c992        	addi	a9, a9, 32
40081130:	03f316        	beqz	a3, 40081173 <histogram+0x67>
40081133:	001356        	bnez	a3, 40081138 <histogram+0x2c>
40081136:	130c      	movi.n	a3, 1
40081138:	000006        	j	4008113c <histogram+0x30>
4008113c:	048d      	mov.n	a8, a4
4008113e:	318376        	loop	a3, 40081173 <histogram+0x67>
40081141:	000292        	l8ui	a9, a2, 0
40081144:	0102a2        	l8ui	a10, a2, 1
40081147:	0202b2        	l8ui	a11, a2, 2
4008114a:	0302c2        	l8ui	a12, a2, 3
4008114d:	a09980        	addx4	a9, a9, a8
40081150:	09d8      	l32i.n	a13, a9, 0
40081152:	a0aa80        	addx4	a10, a10, a8
40081155:	dd1b      	addi.n	a13, a13, 1
40081157:	09d9      	s32i.n	a13, a9, 0
40081159:	0ad8      	l32i.n	a13, a10, 0
4008115b:	a0bb80        	addx4	a11, a11, a8
4008115e:	dd1b      	addi.n	a13, a13, 1
40081160:	0ad9      	s32i.n	a13, a10, 0
40081162:	0bd8      	l32i.n	a13, a11, 0
40081164:	a0cc80        	addx4	a12, a12, a8
40081167:	dd1b      	addi.n	a13, a13, 1
40081169:	0bd9      	s32i.n	a13, a11, 0
4008116b:	0cd8      	l32i.n	a13, a12, 0
4008116d:	224b      	addi.n	a2, a2, 4
4008116f:	dd1b      	addi.n	a13, a13, 1
40081171:	0cd9      	s32i.n	a13, a12, 0
40081173:	00a122        	movi	a2, 0x100
40081176:	f01d      	retw.n

40081178 <fir>:
40081178:	006136        	entry	a1, 48
4008117b:	104316        	beqz	a3, 40081283 <fir+0x10b>
4008117e:	038d      	mov.n	a8, a3
40081180:	0139      	s32i.n	a3, a1, 0
40081182:	fcc892        	addi	a9, a8, -4
40081185:	359c90        	extui	a9, a9, 28, 4
40081188:	01b956        	bnez	a9, 400811a7 <fir+0x2f>
4008118b:	a0a840        	addx4	a10, a8, a4
4008118e:	aa0b      	addi.n	a10, a10, -1
40081190:	c0ba50        	sub	a11, a10, a5
40081193:	1198e0        	slli	a9, a8, 2
40081196:	3fc9c2        	addi	a12, a9, 63
40081199:	0a3bc7        	bltu	a11, a12, 400811a7 <fir+0x2f>
4008119c:	c0ba20        	sub	a11, a10, a2
4008119f:	cc9a      	add.n	a12, a12, a9
400811a1:	fcccc2        	addi	a12, a12, -4
400811a4:	02bbc7        	bgeu	a11, a12, 400811aa <fir+0x32>
400811a7:	0029c6        	j	40081252 <fir+0xda>
400811aa:	fcc882        	addi	a8, a8, -4
400811ad:	ffffc6        	j	400811b0 <fir+0x38>
400811b0:	02d8      	l32i.n	a13, a2, 0
400811b2:	12e8      	l32i.n	a14, a2, 4
400811b4:	22f8      	l32i.n	a15, a2, 8
400811b6:	80a092        	movi	a9, 128
400811b9:	09ad      	mov.n	a10, a9
400811bb:	09bd      	mov.n	a11, a9
400811bd:	09cd      	mov.n	a12, a9
400811bf:	430c      	movi.n	a3, 4
400811c1:	658376        	loop	a3, 4008122a <fir+0xb2>
400811c4:	0568      	l32i.n	a6, a5, 0
400811c6:	3278      	l32i.n	a7, a2, 12
400811c8:	82dd60        	mull	a13, a13, a6
400811cb:	823e60        	mull	a3, a14, a6
400811ce:	99da      	add.n	a9, a9, a13
400811d0:	aa3a      	add.n	a10, a10, a3
400811d2:	82df60        	mull	a13, a15, a6
400811d5:	823760        	mull	a3, a7, a6
400811d8:	bbda      	add.n	a11, a11, a13
400811da:	cc3a      	add.n	a12, a12, a3
400811dc:	1568      	l32i.n	a6, a5, 4
400811de:	42d8      	l32i.n	a13, a2, 16
400811e0:	82ee60        	mull	a14, a14, a6
400811e3:	823f60        	mull	a3, a15, a6
400811e6:	99ea      	add.n	a9, a9, a14
400811e8:	aa3a      	add.n	a10, a10, a3
400811ea:	82e760        	mull	a14, a7, a6
400811ed:	823d60        	mull	a3, a13, a6
400811f0:	bbea      	add.n	a11, a11, a14
400811f2:	cc3a      	add.n	a12, a12, a3
400811f4:	2568      	l32i.n	a6, a5, 8
400811f6:	52e8      	l32i.n	a14, a2, 20
400811f8:	82ff60        	mull	a15, a15, a6
400811fb:	823760        	mull	a3, a7, a6
400811fe:	99fa      	add.n	a9, a9, a15
40081200:	aa3a      	add.n	a10, a10, a3
40081202:	82fd60        	mull	a15, a13, a6
40081205:	823e60        	mull	a3, a14, a6
40081208:	bbfa      	add.n	a11, a11, a15
4008120a:	cc3a      	add.n	a12, a12, a3
4008120c:	3568      	l32i.n	a6, a5, 12
4008120e:	62f8      	l32i.n	a15, a2, 24
40081210:	827760        	mull	a7, a7, a6
40081213:	823d60        	mull	a3, a13, a6
40081216:	997a      	add.n	a9, a9, a7
40081218:	aa3a      	add.n	a10, a10, a3
4008121a:	827e60        	mull	a7, a14, a6
4008121d:	823f60        	mull	a3, a15, a6
40081220:	bb7a      	add.n	a11, a11, a7
40081222:	cc3a      	add.n	a12, a12, a3
40081224:	10c222        	addi	a2, a2, 16
40081227:	10c552        	addi	a5, a5, 16
4008122a:	419890        	srli	a9, a9, 8
4008122d:	0499      	s32i.n	a9, a4, 0
4008122f:	41a8a0        	srli	a10, a10, 8
40081232:	14a9      	s32i.n	a10, a4, 4
40081234:	41b8b0        	srli	a11, a11, 8
40081237:	24b9      	s32i.n	a11, a4, 8
40081239:	41c8c0        	srli	a12, a12, 8
4008123c:	34c9      	s32i.n	a12, a4, 12
4008123e:	d0c222        	addi	a2, a2, -48
40081241:	c0c552        	addi	a5, a5, -64
40081244:	10c442        	addi	a4, a4, 16
40081247:	fcc882        	addi	a8, a8, -4
4008124a:	f628d6        	bgez	a8, 400811b0 <fir+0x38>
4008124d:	884b      	addi.n	a8, a8, 4
4008124f:	02e816        	beqz	a8, 40081281 <fir+0x109>
40081252:	001856        	bnez	a8, 40081257 <fir+0xdf>
40081255:	180c      	movi.n	a8, 1
40081257:	05ad      	mov.n	a10, a5
40081259:	80a092        	movi	a9, 128
4008125c:	000006        	j	40081260 <fir+0xe8>
4008125f:	0b1c00        	lsi	f0, a12, 44
40081262:	0c8b76        	loop	a11, 40081272 <fir+0xfa>
40081265:	02c8      	l32i.n	a12, a2, 0
40081267:	0ad8      	l32i.n	a13, a10, 0
40081269:	224b      	addi.n	a2, a2, 4
4008126b:	82ccd0        	mull	a12, a12, a13
4008126e:	aa4b      	addi.n	a10, a10, 4
40081270:	99ca      	add.n	a9, a9, a12
40081272:	419890        	srli	a9, a9, 8
40081275:	0499      	s32i.n	a9, a4, 0
40081277:	c4c222        	addi	a2, a2, -60
4008127a:	444b      	addi.n	a4, a4, 4
4008127c:	880b      	addi.n	a8, a8, -1
4008127e:	fd5856        	bnez	a8, 40081257 <fir+0xdf>
40081281:	0138      	l32i.n	a3, a1, 0
40081283:	032d      	mov.n	a2, a3
40081285:	f01d      	retw.n
