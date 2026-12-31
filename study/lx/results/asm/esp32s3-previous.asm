
build/lx/esp32s3-previous.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6cee5c> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6cee60> (3fcd0000 <scratch+0x1ee5c>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca5184 	
40380028:	3fcb11a4 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca5180 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca5184 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb11a4 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb11a4 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	016925        	call8	403816f0 <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb11a4 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	019ae5        	call8	40381a1c <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca5180 <finished>)
4038007d:	ffef91        	l32r	a9, 4038003c <_start+0x34> (1234 <corpus-0x3fc9edcc>)
40380080:	0020c0        	memw
40380083:	0899      	s32i.n	a9, a8, 0
40380085:	f01d      	retw.n
	...

Disassembly of section .codec:

40381000 <gz_crc-0x40>:
40381000:	ca4100        	float.s	f4, a1, 0
40381003:	ca49803f 	ee.vmulas.u8.accx.ld.xp.qup	q5, a3, a0, q6, q0, q4, q1
40381007:	ca45803f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q6, q0, q4, q5
4038100b:	ca41803f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q6, q0, q4, q1
4038100f:	ca40003f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q4, q0, q4, q0
40381013:	3811a03f 	ee.vmulas.s8.qacc.ld.ip.qup	q0, a3, 0xfffffe00, q6, q4, q1, q1
40381017:	40          	.byte	0x40
40381018:	030000        	rsr.lbeg	a0
4038101b:	100000        	and	a0, a0, a0
4038101e:	00          	.byte	00
4038101f:	8b1f00        	moveqz.s	f1, f15, a0
40381022:	0008      	l32i.n	a0, a0, 0
40381024:	00          	.byte	00
40381025:	480000ff 	ee.vmulas.u16.accx.ld.ip.qup	q0, a15, 0xfffffe00, q4, q0, q0, q0
40381029:	403814        	ee.ld.qacc_l.l.128.ip	a1, 0xfffffb80
4038102c:	40          	.byte	0x40
4038102d:	10          	.byte	0x10
4038102e:	4038      	l32i.n	a3, a0, 16
40381030:	ca4d80        	float.s	f4, a13, 8
40381033:	3f          	.byte	0x3f
40381034:	1fffffff 	ee.vmulas.s16.qacc.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
40381038:	1fec      	bnez.n	a15, 4038105d <gz_crc+0x1d>
4038103a:	00          	.byte	00
4038103b:	17e800        	ee.stf.64.xp	f14, f1, a0, a8
4038103e:	4038      	l32i.n	a3, a0, 16

40381040 <gz_crc>:
40381040:	004136        	entry	a1, 32
40381043:	080c      	movi.n	a8, 0
40381045:	ffee91        	l32r	a9, 40381000 <run+0xfc0> (3fca4100 <corpus+0x4100>)
40381048:	08ad      	mov.n	a10, a8
4038104a:	34b4a0        	extui	a11, a10, 4, 4
4038104d:	a0bb90        	addx4	a11, a11, a9
40381050:	102bb2        	l32i	a11, a11, 64
40381053:	34c0a0        	extui	a12, a10, 0, 4
40381056:	a0cc90        	addx4	a12, a12, a9
40381059:	3cd8      	l32i.n	a13, a12, 12
4038105b:	30ddb0        	xor	a13, a13, a11
4038105e:	e48a      	add.n	a14, a4, a8
40381060:	3ed9      	s32i.n	a13, a14, 12
40381062:	2cd8      	l32i.n	a13, a12, 8
40381064:	30ddb0        	xor	a13, a13, a11
40381067:	2ed9      	s32i.n	a13, a14, 8
40381069:	1cd8      	l32i.n	a13, a12, 4
4038106b:	30ddb0        	xor	a13, a13, a11
4038106e:	1ed9      	s32i.n	a13, a14, 4
40381070:	0cc8      	l32i.n	a12, a12, 0
40381072:	30bcb0        	xor	a11, a12, a11
40381075:	0eb9      	s32i.n	a11, a14, 0
40381077:	10c882        	addi	a8, a8, 16
4038107a:	aa4b      	addi.n	a10, a10, 4
4038107c:	cafab6        	bltui	a10, 0x100, 4038104a <gz_crc+0xa>
4038107f:	f87c      	movi.n	a8, -1
40381081:	08ad      	mov.n	a10, a8
40381083:	0db316        	beqz	a3, 40381162 <gz_crc+0x122>
40381086:	0223f6        	bgeui	a3, 2, 4038108c <gz_crc+0x4c>
40381089:	001ec6        	j	40381108 <gz_crc+0xc8>
4038108c:	0293f6        	bgeui	a3, 10, 40381092 <gz_crc+0x52>
4038108f:	001f06        	j	4038110f <gz_crc+0xcf>
40381092:	f7c3b2        	addi	a11, a3, -9
40381095:	090c      	movi.n	a9, 0
40381097:	fa7c      	movi.n	a10, -1
40381099:	ffdac1        	l32r	a12, 40381004 <run+0xfc4> (3fca4980 <corpus+0x4980>)
4038109c:	ffdbd1        	l32r	a13, 40381008 <run+0xfc8> (3fca4580 <corpus+0x4580>)
4038109f:	ffdbe1        	l32r	a14, 4038100c <run+0xfcc> (3fca4180 <corpus+0x4180>)
403810a2:	f29a      	add.n	a15, a2, a9
403810a4:	1f78      	l32i.n	a7, a15, 4
403810a6:	0ff8      	l32i.n	a15, a15, 0
403810a8:	30aaf0        	xor	a10, a10, a15
403810ab:	74f0a0        	extui	a15, a10, 0, 8
403810ae:	a0ffc0        	addx4	a15, a15, a12
403810b1:	0ff8      	l32i.n	a15, a15, 0
403810b3:	7468a0        	extui	a6, a10, 8, 8
403810b6:	a066d0        	addx4	a6, a6, a13
403810b9:	0668      	l32i.n	a6, a6, 0
403810bb:	7550a0        	extui	a5, a10, 16, 8
403810be:	a055e0        	addx4	a5, a5, a14
403810c1:	0558      	l32i.n	a5, a5, 0
403810c3:	30ff60        	xor	a15, a15, a6
403810c6:	7568a0        	extui	a6, a10, 24, 8
403810c9:	a06640        	addx4	a6, a6, a4
403810cc:	0668      	l32i.n	a6, a6, 0
403810ce:	30ff50        	xor	a15, a15, a5
403810d1:	30ff60        	xor	a15, a15, a6
403810d4:	30ff70        	xor	a15, a15, a7
403810d7:	74a0f0        	extui	a10, a15, 0, 8
403810da:	a0aac0        	addx4	a10, a10, a12
403810dd:	0aa8      	l32i.n	a10, a10, 0
403810df:	7478f0        	extui	a7, a15, 8, 8
403810e2:	a077d0        	addx4	a7, a7, a13
403810e5:	0778      	l32i.n	a7, a7, 0
403810e7:	7560f0        	extui	a6, a15, 16, 8
403810ea:	a066e0        	addx4	a6, a6, a14
403810ed:	0668      	l32i.n	a6, a6, 0
403810ef:	30aa70        	xor	a10, a10, a7
403810f2:	7578f0        	extui	a7, a15, 24, 8
403810f5:	a07740        	addx4	a7, a7, a4
403810f8:	0778      	l32i.n	a7, a7, 0
403810fa:	30aa60        	xor	a10, a10, a6
403810fd:	30aa70        	xor	a10, a10, a7
40381100:	998b      	addi.n	a9, a9, 8
40381102:	0db9b7        	bgeu	a9, a11, 40381113 <gz_crc+0xd3>
40381105:	ffe646        	j	403810a2 <gz_crc+0x62>
40381108:	090c      	movi.n	a9, 0
4038110a:	fa7c      	movi.n	a10, -1
4038110c:	000dc6        	j	40381147 <gz_crc+0x107>
4038110f:	090c      	movi.n	a9, 0
40381111:	fa7c      	movi.n	a10, -1
40381113:	b30b      	addi.n	a11, a3, -1
40381115:	c29a      	add.n	a12, a2, a9
40381117:	000cd2        	l8ui	a13, a12, 0
4038111a:	30dad0        	xor	a13, a10, a13
4038111d:	74d0d0        	extui	a13, a13, 0, 8
40381120:	a0dd40        	addx4	a13, a13, a4
40381123:	0dd8      	l32i.n	a13, a13, 0
40381125:	41a8a0        	srli	a10, a10, 8
40381128:	30aad0        	xor	a10, a10, a13
4038112b:	010cc2        	l8ui	a12, a12, 1
4038112e:	30cac0        	xor	a12, a10, a12
40381131:	74c0c0        	extui	a12, a12, 0, 8
40381134:	a0cc40        	addx4	a12, a12, a4
40381137:	0cc8      	l32i.n	a12, a12, 0
40381139:	41a8a0        	srli	a10, a10, 8
4038113c:	30aac0        	xor	a10, a10, a12
4038113f:	992b      	addi.n	a9, a9, 2
40381141:	d039b7        	bltu	a9, a11, 40381115 <gz_crc+0xd5>
40381144:	1ab937        	bgeu	a9, a3, 40381162 <gz_crc+0x122>
40381147:	b29a      	add.n	a11, a2, a9
40381149:	000bb2        	l8ui	a11, a11, 0
4038114c:	30bab0        	xor	a11, a10, a11
4038114f:	74b0b0        	extui	a11, a11, 0, 8
40381152:	a0bb40        	addx4	a11, a11, a4
40381155:	0bb8      	l32i.n	a11, a11, 0
40381157:	41a8a0        	srli	a10, a10, 8
4038115a:	30aba0        	xor	a10, a11, a10
4038115d:	991b      	addi.n	a9, a9, 1
4038115f:	e43937        	bltu	a9, a3, 40381147 <gz_crc+0x107>
40381162:	302a80        	xor	a2, a10, a8
40381165:	f01d      	retw.n
	...

40381168 <gz_rev>:
40381168:	004136        	entry	a1, 32
4038116b:	ffa082        	movi	a8, 255
4038116e:	109280        	and	a9, a2, a8
40381171:	ffa7a1        	l32r	a10, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381174:	9a9a      	add.n	a9, a10, a9
40381176:	000992        	l8ui	a9, a9, 0
40381179:	019980        	slli	a9, a9, 24
4038117c:	41b820        	srli	a11, a2, 8
4038117f:	108b80        	and	a8, a11, a8
40381182:	8a8a      	add.n	a8, a10, a8
40381184:	000882        	l8ui	a8, a8, 0
40381187:	118800        	slli	a8, a8, 16
4038118a:	208980        	or	a8, a9, a8
4038118d:	091c      	movi.n	a9, 16
4038118f:	400900        	ssr	a9
40381192:	918080        	srl	a8, a8
40381195:	c09930        	sub	a9, a9, a3
40381198:	400900        	ssr	a9
4038119b:	912080        	srl	a2, a8
4038119e:	f01d      	retw.n

403811a0 <gz_symbol>:
403811a0:	004136        	entry	a1, 32
403811a3:	90a082        	movi	a8, 144
403811a6:	3ab487        	bgeu	a4, a8, 403811e4 <gz_symbol+0x44>
403811a9:	ff9981        	l32r	a8, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403811ac:	848a      	add.n	a8, a4, a8
403811ae:	300882        	l8ui	a8, a8, 48
403811b1:	449030        	extui	a9, a3, 0, 5
403811b4:	41a530        	srli	a10, a3, 5
403811b7:	a0aa20        	addx4	a10, a10, a2
403811ba:	003956        	bnez	a9, 403811c1 <gz_symbol+0x21>
403811bd:	0b0c      	movi.n	a11, 0
403811bf:	0ab9      	s32i.n	a11, a10, 0
403811c1:	401900        	ssl	a9
403811c4:	a1b800        	sll	a11, a8
403811c7:	0ac8      	l32i.n	a12, a10, 0
403811c9:	20bcb0        	or	a11, a12, a11
403811cc:	0ab9      	s32i.n	a11, a10, 0
403811ce:	9b1c      	movi.n	a11, 25
403811d0:	0c39b7        	bltu	a9, a11, 403811e0 <gz_symbol+0x40>
403811d3:	0b2c      	movi.n	a11, 32
403811d5:	c09b90        	sub	a9, a11, a9
403811d8:	400900        	ssr	a9
403811db:	918080        	srl	a8, a8
403811de:	1a89      	s32i.n	a8, a10, 4
403811e0:	238b      	addi.n	a2, a3, 8
403811e2:	f01d      	retw.n
403811e4:	42f4f6        	bgeui	a4, 0x100, 4038122a <gz_symbol+0x8a>
403811e7:	ff8a81        	l32r	a8, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403811ea:	848a      	add.n	a8, a4, a8
403811ec:	000882        	l8ui	a8, a8, 0
403811ef:	1188f0        	slli	a8, a8, 1
403811f2:	190c      	movi.n	a9, 1
403811f4:	208890        	or	a8, a8, a9
403811f7:	449030        	extui	a9, a3, 0, 5
403811fa:	41a530        	srli	a10, a3, 5
403811fd:	a0aa20        	addx4	a10, a10, a2
40381200:	003956        	bnez	a9, 40381207 <gz_symbol+0x67>
40381203:	0b0c      	movi.n	a11, 0
40381205:	0ab9      	s32i.n	a11, a10, 0
40381207:	401900        	ssl	a9
4038120a:	a1b800        	sll	a11, a8
4038120d:	0ac8      	l32i.n	a12, a10, 0
4038120f:	20bcb0        	or	a11, a12, a11
40381212:	0ab9      	s32i.n	a11, a10, 0
40381214:	8b1c      	movi.n	a11, 24
40381216:	0c39b7        	bltu	a9, a11, 40381226 <gz_symbol+0x86>
40381219:	0b2c      	movi.n	a11, 32
4038121b:	c09b90        	sub	a9, a11, a9
4038121e:	400900        	ssr	a9
40381221:	918080        	srl	a8, a8
40381224:	1a89      	s32i.n	a8, a10, 4
40381226:	239b      	addi.n	a2, a3, 9
40381228:	f01d      	retw.n
4038122a:	18a182        	movi	a8, 0x118
4038122d:	46b487        	bgeu	a4, a8, 40381277 <gz_symbol+0xd7>
40381230:	ffd482        	addmi	a8, a4, 0xffffff00
40381233:	ffa092        	movi	a9, 255
40381236:	108890        	and	a8, a8, a9
40381239:	ff7591        	l32r	a9, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
4038123c:	898a      	add.n	a8, a9, a8
4038123e:	000882        	l8ui	a8, a8, 0
40381241:	418180        	srli	a8, a8, 1
40381244:	449030        	extui	a9, a3, 0, 5
40381247:	41a530        	srli	a10, a3, 5
4038124a:	a0aa20        	addx4	a10, a10, a2
4038124d:	003956        	bnez	a9, 40381254 <gz_symbol+0xb4>
40381250:	0b0c      	movi.n	a11, 0
40381252:	0ab9      	s32i.n	a11, a10, 0
40381254:	401900        	ssl	a9
40381257:	a1b800        	sll	a11, a8
4038125a:	0ac8      	l32i.n	a12, a10, 0
4038125c:	20bcb0        	or	a11, a12, a11
4038125f:	0ab9      	s32i.n	a11, a10, 0
40381261:	ab1c      	movi.n	a11, 26
40381263:	0c39b7        	bltu	a9, a11, 40381273 <gz_symbol+0xd3>
40381266:	0b2c      	movi.n	a11, 32
40381268:	c09b90        	sub	a9, a11, a9
4038126b:	400900        	ssr	a9
4038126e:	918080        	srl	a8, a8
40381271:	1a89      	s32i.n	a8, a10, 4
40381273:	237b      	addi.n	a2, a3, 7
40381275:	f01d      	retw.n
40381277:	a8c482        	addi	a8, a4, -88
4038127a:	ffa092        	movi	a9, 255
4038127d:	108890        	and	a8, a8, a9
40381280:	ff6491        	l32r	a9, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381283:	898a      	add.n	a8, a9, a8
40381285:	000882        	l8ui	a8, a8, 0
40381288:	449030        	extui	a9, a3, 0, 5
4038128b:	41a530        	srli	a10, a3, 5
4038128e:	a0aa20        	addx4	a10, a10, a2
40381291:	003956        	bnez	a9, 40381298 <gz_symbol+0xf8>
40381294:	0b0c      	movi.n	a11, 0
40381296:	0ab9      	s32i.n	a11, a10, 0
40381298:	401900        	ssl	a9
4038129b:	a1b800        	sll	a11, a8
4038129e:	0ac8      	l32i.n	a12, a10, 0
403812a0:	20bcb0        	or	a11, a12, a11
403812a3:	0ab9      	s32i.n	a11, a10, 0
403812a5:	9b1c      	movi.n	a11, 25
403812a7:	0c39b7        	bltu	a9, a11, 403812b7 <gz_symbol+0x117>
403812aa:	0b2c      	movi.n	a11, 32
403812ac:	c09b90        	sub	a9, a11, a9
403812af:	400900        	ssr	a9
403812b2:	918080        	srl	a8, a8
403812b5:	1a89      	s32i.n	a8, a10, 4
403812b7:	238b      	addi.n	a2, a3, 8
403812b9:	f01d      	retw.n
	...

403812bc <gz_length>:
403812bc:	004136        	entry	a1, 32
403812bf:	02a182        	movi	a8, 0x102
403812c2:	059487        	bne	a4, a8, 403812cb <gz_length+0xf>
403812c5:	1da1c2        	movi	a12, 0x11d
403812c8:	000286        	j	403812d6 <gz_length+0x1a>
403812cb:	fdc462        	addi	a6, a4, -3
403812ce:	1286f6        	bgeui	a6, 8, 403812e4 <gz_length+0x28>
403812d1:	fea082        	movi	a8, 254
403812d4:	c48a      	add.n	a12, a4, a8
403812d6:	ff4f81        	l32r	a8, 40381014 <run+0xfd4> (403811a0 <gz_symbol>)
403812d9:	02ad      	mov.n	a10, a2
403812db:	03bd      	mov.n	a11, a3
403812dd:	0008e0        	callx8	a8
403812e0:	0a2d      	mov.n	a2, a10
403812e2:	f01d      	retw.n
403812e4:	418160        	srli	a8, a6, 1
403812e7:	150c      	movi.n	a5, 1
403812e9:	057d      	mov.n	a7, a5
403812eb:	0e88b6        	bltui	a8, 8, 403812fd <gz_length+0x41>
403812ee:	170c      	movi.n	a7, 1
403812f0:	780c      	movi.n	a8, 7
403812f2:	771b      	addi.n	a7, a7, 1
403812f4:	400700        	ssr	a7
403812f7:	919060        	srl	a9, a6
403812fa:	f43897        	bltu	a8, a9, 403812f2 <gz_length+0x36>
403812fd:	400700        	ssr	a7
40381300:	918060        	srl	a8, a6
40381303:	a08780        	addx4	a8, a7, a8
40381306:	01a192        	movi	a9, 0x101
40381309:	c89a      	add.n	a12, a8, a9
4038130b:	ff4281        	l32r	a8, 40381014 <run+0xfd4> (403811a0 <gz_symbol>)
4038130e:	02ad      	mov.n	a10, a2
40381310:	03bd      	mov.n	a11, a3
40381312:	0008e0        	callx8	a8
40381315:	401700        	ssl	a7
40381318:	a18500        	sll	a8, a5
4038131b:	880b      	addi.n	a8, a8, -1
4038131d:	108680        	and	a8, a6, a8
40381320:	44b0a0        	extui	a11, a10, 0, 5
40381323:	4195a0        	srli	a9, a10, 5
40381326:	a09920        	addx4	a9, a9, a2
40381329:	003b56        	bnez	a11, 40381330 <gz_length+0x74>
4038132c:	0c0c      	movi.n	a12, 0
4038132e:	09c9      	s32i.n	a12, a9, 0
40381330:	401b00        	ssl	a11
40381333:	a1c800        	sll	a12, a8
40381336:	09d8      	l32i.n	a13, a9, 0
40381338:	20cdc0        	or	a12, a13, a12
4038133b:	09c9      	s32i.n	a12, a9, 0
4038133d:	cb7a      	add.n	a12, a11, a7
4038133f:	1d2c      	movi.n	a13, 33
40381341:	0c3cd7        	bltu	a12, a13, 40381351 <gz_length+0x95>
40381344:	0c2c      	movi.n	a12, 32
40381346:	c0bcb0        	sub	a11, a12, a11
40381349:	400b00        	ssr	a11
4038134c:	918080        	srl	a8, a8
4038134f:	1989      	s32i.n	a8, a9, 4
40381351:	2a7a      	add.n	a2, a10, a7
40381353:	f01d      	retw.n
40381355:	000000        	ill

40381358 <gz_distance>:
40381358:	004136        	entry	a1, 32
4038135b:	940b      	addi.n	a9, a4, -1
4038135d:	4349f6        	bgeui	a9, 4, 403813a4 <gz_distance+0x4c>
40381360:	ffa082        	movi	a8, 255
40381363:	108980        	and	a8, a9, a8
40381366:	ff2a91        	l32r	a9, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381369:	898a      	add.n	a8, a9, a8
4038136b:	000882        	l8ui	a8, a8, 0
4038136e:	418380        	srli	a8, a8, 3
40381371:	449030        	extui	a9, a3, 0, 5
40381374:	41a530        	srli	a10, a3, 5
40381377:	a0aa20        	addx4	a10, a10, a2
4038137a:	003956        	bnez	a9, 40381381 <gz_distance+0x29>
4038137d:	0b0c      	movi.n	a11, 0
4038137f:	0ab9      	s32i.n	a11, a10, 0
40381381:	401900        	ssl	a9
40381384:	a1b800        	sll	a11, a8
40381387:	0ac8      	l32i.n	a12, a10, 0
40381389:	20bcb0        	or	a11, a12, a11
4038138c:	0ab9      	s32i.n	a11, a10, 0
4038138e:	cb1c      	movi.n	a11, 28
40381390:	0c39b7        	bltu	a9, a11, 403813a0 <gz_distance+0x48>
40381393:	0b2c      	movi.n	a11, 32
40381395:	c09b90        	sub	a9, a11, a9
40381398:	400900        	ssr	a9
4038139b:	918080        	srl	a8, a8
4038139e:	1a89      	s32i.n	a8, a10, 4
403813a0:	235b      	addi.n	a2, a3, 5
403813a2:	f01d      	retw.n
403813a4:	418190        	srli	a8, a9, 1
403813a7:	1148b6        	bltui	a8, 4, 403813bc <gz_distance+0x64>
403813aa:	180c      	movi.n	a8, 1
403813ac:	3a0c      	movi.n	a10, 3
403813ae:	881b      	addi.n	a8, a8, 1
403813b0:	400800        	ssr	a8
403813b3:	91b090        	srl	a11, a9
403813b6:	f43ab7        	bltu	a10, a11, 403813ae <gz_distance+0x56>
403813b9:	000046        	j	403813be <gz_distance+0x66>
403813bc:	180c      	movi.n	a8, 1
403813be:	400800        	ssr	a8
403813c1:	91a090        	srl	a10, a9
403813c4:	90a8a0        	addx2	a10, a8, a10
403813c7:	ffa0b2        	movi	a11, 255
403813ca:	10aab0        	and	a10, a10, a11
403813cd:	ff10b1        	l32r	a11, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403813d0:	abaa      	add.n	a10, a11, a10
403813d2:	000aa2        	l8ui	a10, a10, 0
403813d5:	41c3a0        	srli	a12, a10, 3
403813d8:	44d030        	extui	a13, a3, 0, 5
403813db:	41a530        	srli	a10, a3, 5
403813de:	a0ea20        	addx4	a14, a10, a2
403813e1:	0b0c      	movi.n	a11, 0
403813e3:	001d56        	bnez	a13, 403813e8 <gz_distance+0x90>
403813e6:	0eb9      	s32i.n	a11, a14, 0
403813e8:	401d00        	ssl	a13
403813eb:	a1ac00        	sll	a10, a12
403813ee:	0ef8      	l32i.n	a15, a14, 0
403813f0:	20afa0        	or	a10, a15, a10
403813f3:	0ea9      	s32i.n	a10, a14, 0
403813f5:	cf1c      	movi.n	a15, 28
403813f7:	0a2c      	movi.n	a10, 32
403813f9:	0a3df7        	bltu	a13, a15, 40381407 <gz_distance+0xaf>
403813fc:	c0dad0        	sub	a13, a10, a13
403813ff:	400d00        	ssr	a13
40381402:	91c0c0        	srl	a12, a12
40381405:	1ec9      	s32i.n	a12, a14, 4
40381407:	1c0c      	movi.n	a12, 1
40381409:	401800        	ssl	a8
4038140c:	a1cc00        	sll	a12, a12
4038140f:	cc0b      	addi.n	a12, a12, -1
40381411:	10c9c0        	and	a12, a9, a12
40381414:	935b      	addi.n	a9, a3, 5
40381416:	44e090        	extui	a14, a9, 0, 5
40381419:	41d590        	srli	a13, a9, 5
4038141c:	a0dd20        	addx4	a13, a13, a2
4038141f:	001e56        	bnez	a14, 40381424 <gz_distance+0xcc>
40381422:	0db9      	s32i.n	a11, a13, 0
40381424:	401e00        	ssl	a14
40381427:	a1bc00        	sll	a11, a12
4038142a:	0df8      	l32i.n	a15, a13, 0
4038142c:	20bfb0        	or	a11, a15, a11
4038142f:	0db9      	s32i.n	a11, a13, 0
40381431:	be8a      	add.n	a11, a14, a8
40381433:	1f2c      	movi.n	a15, 33
40381435:	0a3bf7        	bltu	a11, a15, 40381443 <gz_distance+0xeb>
40381438:	c0aae0        	sub	a10, a10, a14
4038143b:	400a00        	ssr	a10
4038143e:	91a0c0        	srl	a10, a12
40381441:	1da9      	s32i.n	a10, a13, 4
40381443:	298a      	add.n	a2, a9, a8
40381445:	f01d      	retw.n
	...

40381448 <gz_block>:
40381448:	00a136        	entry	a1, 80
4038144b:	9149      	s32i.n	a4, a1, 36
4038144d:	026d      	mov.n	a6, a2
4038144f:	490c      	movi.n	a9, 4
40381451:	070c      	movi.n	a7, 0
40381453:	fda382        	movi	a8, 0x3fd
40381456:	09ad      	mov.n	a10, a9
40381458:	a09a50        	addx4	a9, a10, a5
4038145b:	fcc9b2        	addi	a11, a9, -4
4038145e:	0b79      	s32i.n	a7, a11, 0
40381460:	f8c9b2        	addi	a11, a9, -8
40381463:	0b79      	s32i.n	a7, a11, 0
40381465:	f4c9b2        	addi	a11, a9, -12
40381468:	0b79      	s32i.n	a7, a11, 0
4038146a:	f0c992        	addi	a9, a9, -16
4038146d:	0979      	s32i.n	a7, a9, 0
4038146f:	9a4b      	addi.n	a9, a10, 4
40381471:	e12a87        	blt	a10, a8, 40381456 <gz_block+0xe>
40381474:	91a8      	l32i.n	a10, a1, 36
40381476:	2a88      	l32i.n	a8, a10, 8
40381478:	fee891        	l32r	a9, 40381018 <run+0xfd8> (30000 <corpus-0x3fc70000>)
4038147b:	208890        	or	a8, a8, a9
4038147e:	2a89      	s32i.n	a8, a10, 8
40381480:	fee541        	l32r	a4, 40381014 <run+0xfd4> (403811a0 <gz_symbol>)
40381483:	3b5c      	movi.n	a11, 83
40381485:	258316        	beqz	a3, 403816e1 <gz_block+0x299>
40381488:	fba082        	movi	a8, 251
4038148b:	8189      	s32i.n	a8, a1, 32
4038148d:	f81c      	movi.n	a8, 31
4038148f:	7189      	s32i.n	a8, a1, 28
40381491:	01a182        	movi	a8, 0x101
40381494:	5189      	s32i.n	a8, a1, 20
40381496:	280c      	movi.n	a8, 2
40381498:	4189      	s32i.n	a8, a1, 16
4038149a:	2169      	s32i.n	a6, a1, 8
4038149c:	1159      	s32i.n	a5, a1, 4
4038149e:	3149      	s32i.n	a4, a1, 12
403814a0:	000446        	j	403814b5 <gz_block+0x6d>
403814a3:	771b      	addi.n	a7, a7, 1
403814a5:	0008c2        	l8ui	a12, a8, 0
403814a8:	91a8      	l32i.n	a10, a1, 36
403814aa:	0004e0        	callx8	a4
403814ad:	0abd      	mov.n	a11, a10
403814af:	023737        	bltu	a7, a3, 403814b5 <gz_block+0x6d>
403814b2:	008ac6        	j	403816e1 <gz_block+0x299>
403814b5:	972b      	addi.n	a9, a7, 2
403814b7:	867a      	add.n	a8, a6, a7
403814b9:	e6b937        	bgeu	a9, a3, 403814a3 <gz_block+0x5b>
403814bc:	000892        	l8ui	a9, a8, 0
403814bf:	81a8      	l32i.n	a10, a1, 32
403814c1:	8299a0        	mull	a9, a9, a10
403814c4:	0208a2        	l8ui	a10, a8, 2
403814c7:	99aa      	add.n	a9, a9, a10
403814c9:	0108a2        	l8ui	a10, a8, 1
403814cc:	71c8      	l32i.n	a12, a1, 28
403814ce:	82aac0        	mull	a10, a10, a12
403814d1:	99aa      	add.n	a9, a9, a10
403814d3:	949090        	extui	a9, a9, 0, 10
403814d6:	a0a950        	addx4	a10, a9, a5
403814d9:	0a28      	l32i.n	a2, a10, 0
403814db:	971b      	addi.n	a9, a7, 1
403814dd:	0a99      	s32i.n	a9, a10, 0
403814df:	fc0216        	beqz	a2, 403814a3 <gz_block+0x5b>
403814e2:	a26a      	add.n	a10, a2, a6
403814e4:	aa0b      	addi.n	a10, a10, -1
403814e6:	639930        	minu	a9, a9, a3
403814e9:	c09390        	sub	a9, a3, a9
403814ec:	51c8      	l32i.n	a12, a1, 20
403814ee:	6399c0        	minu	a9, a9, a12
403814f1:	991b      	addi.n	a9, a9, 1
403814f3:	0acd      	mov.n	a12, a10
403814f5:	ffffc6        	j	403814f8 <gz_block+0xb0>
403814f8:	08dd      	mov.n	a13, a8
403814fa:	0c8976        	loop	a9, 4038150a <gz_block+0xc2>
403814fd:	000de2        	l8ui	a14, a13, 0
40381500:	000cf2        	l8ui	a15, a12, 0
40381503:	dd1b      	addi.n	a13, a13, 1
40381505:	019ef7        	bne	a14, a15, 4038150a <gz_block+0xc2>
40381508:	cc1b      	addi.n	a12, a12, 1
4038150a:	c0aca0        	sub	a10, a12, a10
4038150d:	4198      	l32i.n	a9, a1, 16
4038150f:	0239a7        	bltu	a9, a10, 40381515 <gz_block+0xcd>
40381512:	ffe346        	j	403814a3 <gz_block+0x5b>
40381515:	02a182        	movi	a8, 0x102
40381518:	61a9      	s32i.n	a10, a1, 24
4038151a:	389a87        	bne	a10, a8, 40381556 <gz_block+0x10e>
4038151d:	4490b0        	extui	a9, a11, 0, 5
40381520:	4185b0        	srli	a8, a11, 5
40381523:	91a8      	l32i.n	a10, a1, 36
40381525:	a088a0        	addx4	a8, a8, a10
40381528:	003956        	bnez	a9, 4038152f <gz_block+0xe7>
4038152b:	0a0c      	movi.n	a10, 0
4038152d:	08a9      	s32i.n	a10, a8, 0
4038152f:	a3a0a2        	movi	a10, 163
40381532:	401900        	ssl	a9
40381535:	a1ca00        	sll	a12, a10
40381538:	08d8      	l32i.n	a13, a8, 0
4038153a:	20cdc0        	or	a12, a13, a12
4038153d:	08c9      	s32i.n	a12, a8, 0
4038153f:	9c1c      	movi.n	a12, 25
40381541:	0c39c7        	bltu	a9, a12, 40381551 <gz_block+0x109>
40381544:	0c2c      	movi.n	a12, 32
40381546:	c09c90        	sub	a9, a12, a9
40381549:	400900        	ssr	a9
4038154c:	9190a0        	srl	a9, a10
4038154f:	1899      	s32i.n	a9, a8, 4
40381551:	ab8b      	addi.n	a10, a11, 8
40381553:	0021c6        	j	403815de <gz_block+0x196>
40381556:	fdca42        	addi	a4, a10, -3
40381559:	0e84f6        	bgeui	a4, 8, 4038156b <gz_block+0x123>
4038155c:	fea082        	movi	a8, 254
4038155f:	ca8a      	add.n	a12, a10, a8
40381561:	91a8      	l32i.n	a10, a1, 36
40381563:	3148      	l32i.n	a4, a1, 12
40381565:	0004e0        	callx8	a4
40381568:	001c86        	j	403815de <gz_block+0x196>
4038156b:	418140        	srli	a8, a4, 1
4038156e:	160c      	movi.n	a6, 1
40381570:	0169      	s32i.n	a6, a1, 0
40381572:	0c88b6        	bltui	a8, 8, 40381582 <gz_block+0x13a>
40381575:	661b      	addi.n	a6, a6, 1
40381577:	400600        	ssr	a6
4038157a:	918040        	srl	a8, a4
4038157d:	790c      	movi.n	a9, 7
4038157f:	f23987        	bltu	a9, a8, 40381575 <gz_block+0x12d>
40381582:	400600        	ssr	a6
40381585:	918040        	srl	a8, a4
40381588:	a08680        	addx4	a8, a6, a8
4038158b:	5198      	l32i.n	a9, a1, 20
4038158d:	c89a      	add.n	a12, a8, a9
4038158f:	9158      	l32i.n	a5, a1, 36
40381591:	05ad      	mov.n	a10, a5
40381593:	3188      	l32i.n	a8, a1, 12
40381595:	0008e0        	callx8	a8
40381598:	401600        	ssl	a6
4038159b:	0188      	l32i.n	a8, a1, 0
4038159d:	a1b800        	sll	a11, a8
403815a0:	4490a0        	extui	a9, a10, 0, 5
403815a3:	4185a0        	srli	a8, a10, 5
403815a6:	a08850        	addx4	a8, a8, a5
403815a9:	003956        	bnez	a9, 403815b0 <gz_block+0x168>
403815ac:	0c0c      	movi.n	a12, 0
403815ae:	08c9      	s32i.n	a12, a8, 0
403815b0:	bb0b      	addi.n	a11, a11, -1
403815b2:	10b4b0        	and	a11, a4, a11
403815b5:	401900        	ssl	a9
403815b8:	a1cb00        	sll	a12, a11
403815bb:	08d8      	l32i.n	a13, a8, 0
403815bd:	20cdc0        	or	a12, a13, a12
403815c0:	08c9      	s32i.n	a12, a8, 0
403815c2:	c96a      	add.n	a12, a9, a6
403815c4:	1d2c      	movi.n	a13, 33
403815c6:	0c3cd7        	bltu	a12, a13, 403815d6 <gz_block+0x18e>
403815c9:	0c2c      	movi.n	a12, 32
403815cb:	c09c90        	sub	a9, a12, a9
403815ce:	400900        	ssr	a9
403815d1:	9190b0        	srl	a9, a11
403815d4:	1899      	s32i.n	a9, a8, 4
403815d6:	aa6a      	add.n	a10, a10, a6
403815d8:	2168      	l32i.n	a6, a1, 8
403815da:	1158      	l32i.n	a5, a1, 4
403815dc:	3148      	l32i.n	a4, a1, 12
403815de:	c09720        	sub	a9, a7, a2
403815e1:	ffa0f2        	movi	a15, 255
403815e4:	fe8be1        	l32r	a14, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403815e7:	41d5a0        	srli	a13, a10, 5
403815ea:	cc1c      	movi.n	a12, 28
403815ec:	ba5b      	addi.n	a11, a10, 5
403815ee:	4349f6        	bgeui	a9, 4, 40381635 <gz_block+0x1ed>
403815f1:	1089f0        	and	a8, a9, a15
403815f4:	8e8a      	add.n	a8, a14, a8
403815f6:	0008e2        	l8ui	a14, a8, 0
403815f9:	4490a0        	extui	a9, a10, 0, 5
403815fc:	9188      	l32i.n	a8, a1, 36
403815fe:	a08d80        	addx4	a8, a13, a8
40381601:	003956        	bnez	a9, 40381608 <gz_block+0x1c0>
40381604:	0a0c      	movi.n	a10, 0
40381606:	08a9      	s32i.n	a10, a8, 0
40381608:	41a3e0        	srli	a10, a14, 3
4038160b:	401900        	ssl	a9
4038160e:	a1da00        	sll	a13, a10
40381611:	08e8      	l32i.n	a14, a8, 0
40381613:	20ded0        	or	a13, a14, a13
40381616:	08d9      	s32i.n	a13, a8, 0
40381618:	0c39c7        	bltu	a9, a12, 40381628 <gz_block+0x1e0>
4038161b:	0c2c      	movi.n	a12, 32
4038161d:	c09c90        	sub	a9, a12, a9
40381620:	400900        	ssr	a9
40381623:	9190a0        	srl	a9, a10
40381626:	1899      	s32i.n	a9, a8, 4
40381628:	6188      	l32i.n	a8, a1, 24
4038162a:	778a      	add.n	a7, a7, a8
4038162c:	02b737        	bgeu	a7, a3, 40381632 <gz_block+0x1ea>
4038162f:	ffa086        	j	403814b5 <gz_block+0x6d>
40381632:	002ac6        	j	403816e1 <gz_block+0x299>
40381635:	418190        	srli	a8, a9, 1
40381638:	1148b6        	bltui	a8, 4, 4038164d <gz_block+0x205>
4038163b:	180c      	movi.n	a8, 1
4038163d:	881b      	addi.n	a8, a8, 1
4038163f:	400800        	ssr	a8
40381642:	916090        	srl	a6, a9
40381645:	340c      	movi.n	a4, 3
40381647:	f23467        	bltu	a4, a6, 4038163d <gz_block+0x1f5>
4038164a:	000046        	j	4038164f <gz_block+0x207>
4038164d:	180c      	movi.n	a8, 1
4038164f:	400800        	ssr	a8
40381652:	916090        	srl	a6, a9
40381655:	906860        	addx2	a6, a8, a6
40381658:	10f6f0        	and	a15, a6, a15
4038165b:	eefa      	add.n	a14, a14, a15
4038165d:	000ef2        	l8ui	a15, a14, 0
40381660:	44e0a0        	extui	a14, a10, 0, 5
40381663:	91a8      	l32i.n	a10, a1, 36
40381665:	a0ada0        	addx4	a10, a13, a10
40381668:	003e56        	bnez	a14, 4038166f <gz_block+0x227>
4038166b:	0d0c      	movi.n	a13, 0
4038166d:	0ad9      	s32i.n	a13, a10, 0
4038166f:	41d3f0        	srli	a13, a15, 3
40381672:	401e00        	ssl	a14
40381675:	a1fd00        	sll	a15, a13
40381678:	0a68      	l32i.n	a6, a10, 0
4038167a:	20f6f0        	or	a15, a6, a15
4038167d:	0af9      	s32i.n	a15, a10, 0
4038167f:	0c3ec7        	bltu	a14, a12, 4038168f <gz_block+0x247>
40381682:	0c2c      	movi.n	a12, 32
40381684:	c0cce0        	sub	a12, a12, a14
40381687:	400c00        	ssr	a12
4038168a:	91c0d0        	srl	a12, a13
4038168d:	1ac9      	s32i.n	a12, a10, 4
4038168f:	1a0c      	movi.n	a10, 1
40381691:	401800        	ssl	a8
40381694:	a1da00        	sll	a13, a10
40381697:	44c0b0        	extui	a12, a11, 0, 5
4038169a:	41a5b0        	srli	a10, a11, 5
4038169d:	91e8      	l32i.n	a14, a1, 36
4038169f:	a0aae0        	addx4	a10, a10, a14
403816a2:	2168      	l32i.n	a6, a1, 8
403816a4:	1158      	l32i.n	a5, a1, 4
403816a6:	3148      	l32i.n	a4, a1, 12
403816a8:	003c56        	bnez	a12, 403816af <gz_block+0x267>
403816ab:	0e0c      	movi.n	a14, 0
403816ad:	0ae9      	s32i.n	a14, a10, 0
403816af:	dd0b      	addi.n	a13, a13, -1
403816b1:	1099d0        	and	a9, a9, a13
403816b4:	401c00        	ssl	a12
403816b7:	a1d900        	sll	a13, a9
403816ba:	0ae8      	l32i.n	a14, a10, 0
403816bc:	20ded0        	or	a13, a14, a13
403816bf:	0ad9      	s32i.n	a13, a10, 0
403816c1:	dc8a      	add.n	a13, a12, a8
403816c3:	1e2c      	movi.n	a14, 33
403816c5:	0c3de7        	bltu	a13, a14, 403816d5 <gz_block+0x28d>
403816c8:	0d2c      	movi.n	a13, 32
403816ca:	c0cdc0        	sub	a12, a13, a12
403816cd:	400c00        	ssr	a12
403816d0:	919090        	srl	a9, a9
403816d3:	1a99      	s32i.n	a9, a10, 4
403816d5:	bb8a      	add.n	a11, a11, a8
403816d7:	6188      	l32i.n	a8, a1, 24
403816d9:	778a      	add.n	a7, a7, a8
403816db:	02b737        	bgeu	a7, a3, 403816e1 <gz_block+0x299>
403816de:	ff74c6        	j	403814b5 <gz_block+0x6d>
403816e1:	00a1c2        	movi	a12, 0x100
403816e4:	91a8      	l32i.n	a10, a1, 36
403816e6:	0004e0        	callx8	a4
403816e9:	0a2d      	mov.n	a2, a10
403816eb:	f01d      	retw.n
403816ed:	000000        	ill

403816f0 <gz_encode>:
403816f0:	006136        	entry	a1, 48
403816f3:	fe4a81        	l32r	a8, 4038101c <run+0xfdc> (1000 <corpus-0x3fc9f000>)
403816f6:	03b837        	bgeu	a8, a3, 403816fd <gz_encode+0xd>
403816f9:	020c      	movi.n	a2, 0
403816fb:	f01d      	retw.n
403816fd:	080c      	movi.n	a8, 0
403816ff:	2189      	s32i.n	a8, a1, 8
40381701:	1489      	s32i.n	a8, a4, 4
40381703:	fe4781        	l32r	a8, 40381020 <run+0xfe0> (88b1f <corpus-0x3fc174e1>)
40381706:	0489      	s32i.n	a8, a4, 0
40381708:	fe4781        	l32r	a8, 40381024 <run+0xfe4> (ff00 <corpus-0x3fc90100>)
4038170b:	2489      	s32i.n	a8, a4, 8
4038170d:	fe4681        	l32r	a8, 40381028 <run+0xfe8> (40381448 <gz_block>)
40381710:	02ad      	mov.n	a10, a2
40381712:	03bd      	mov.n	a11, a3
40381714:	04cd      	mov.n	a12, a4
40381716:	05dd      	mov.n	a13, a5
40381718:	0008e0        	callx8	a8
4038171b:	7a7b      	addi.n	a7, a10, 7
4038171d:	881c      	movi.n	a8, 24
4038171f:	106780        	and	a6, a7, a8
40381722:	887c      	movi.n	a8, -8
40381724:	1189      	s32i.n	a8, a1, 4
40381726:	418570        	srli	a8, a7, 5
40381729:	0189      	s32i.n	a8, a1, 0
4038172b:	fe4081        	l32r	a8, 4038102c <run+0xfec> (40381040 <gz_crc>)
4038172e:	02ad      	mov.n	a10, a2
40381730:	03bd      	mov.n	a11, a3
40381732:	05cd      	mov.n	a12, a5
40381734:	2158      	l32i.n	a5, a1, 8
40381736:	0008e0        	callx8	a8
40381739:	f4c0a0        	extui	a12, a10, 0, 16
4038173c:	0188      	l32i.n	a8, a1, 0
4038173e:	a0d840        	addx4	a13, a8, a4
40381741:	001656        	bnez	a6, 40381746 <gz_encode+0x56>
40381744:	0d59      	s32i.n	a5, a13, 0
40381746:	1188      	l32i.n	a8, a1, 4
40381748:	108780        	and	a8, a7, a8
4038174b:	401600        	ssl	a6
4038174e:	a19c00        	sll	a9, a12
40381751:	0db8      	l32i.n	a11, a13, 0
40381753:	209b90        	or	a9, a11, a9
40381756:	0d99      	s32i.n	a9, a13, 0
40381758:	191c      	movi.n	a9, 17
4038175a:	0b2c      	movi.n	a11, 32
4038175c:	0a3697        	bltu	a6, a9, 4038176a <gz_encode+0x7a>
4038175f:	c0eb60        	sub	a14, a11, a6
40381762:	400e00        	ssr	a14
40381765:	91c0c0        	srl	a12, a12
40381768:	1dc9      	s32i.n	a12, a13, 4
4038176a:	0c1c      	movi.n	a12, 16
4038176c:	400c00        	ssr	a12
4038176f:	91a0a0        	srl	a10, a10
40381772:	10c8d2        	addi	a13, a8, 16
40381775:	44c0d0        	extui	a12, a13, 0, 5
40381778:	41d5d0        	srli	a13, a13, 5
4038177b:	a0dd40        	addx4	a13, a13, a4
4038177e:	001c56        	bnez	a12, 40381783 <gz_encode+0x93>
40381781:	0d59      	s32i.n	a5, a13, 0
40381783:	401c00        	ssl	a12
40381786:	a1ea00        	sll	a14, a10
40381789:	0df8      	l32i.n	a15, a13, 0
4038178b:	20efe0        	or	a14, a15, a14
4038178e:	0de9      	s32i.n	a14, a13, 0
40381790:	0a3c97        	bltu	a12, a9, 4038179e <gz_encode+0xae>
40381793:	c0cbc0        	sub	a12, a11, a12
40381796:	400c00        	ssr	a12
40381799:	91a0a0        	srl	a10, a10
4038179c:	1da9      	s32i.n	a10, a13, 4
4038179e:	20c8c2        	addi	a12, a8, 32
403817a1:	44a0c0        	extui	a10, a12, 0, 5
403817a4:	41c5c0        	srli	a12, a12, 5
403817a7:	a0cc40        	addx4	a12, a12, a4
403817aa:	001a56        	bnez	a10, 403817af <gz_encode+0xbf>
403817ad:	0c59      	s32i.n	a5, a12, 0
403817af:	401a00        	ssl	a10
403817b2:	a1d300        	sll	a13, a3
403817b5:	0ce8      	l32i.n	a14, a12, 0
403817b7:	20ded0        	or	a13, a14, a13
403817ba:	0cd9      	s32i.n	a13, a12, 0
403817bc:	0a3a97        	bltu	a10, a9, 403817ca <gz_encode+0xda>
403817bf:	c0aba0        	sub	a10, a11, a10
403817c2:	400a00        	ssr	a10
403817c5:	91a030        	srl	a10, a3
403817c8:	1ca9      	s32i.n	a10, a12, 4
403817ca:	30c8b2        	addi	a11, a8, 48
403817cd:	44a0b0        	extui	a10, a11, 0, 5
403817d0:	41b5b0        	srli	a11, a11, 5
403817d3:	a0bb40        	addx4	a11, a11, a4
403817d6:	001a56        	bnez	a10, 403817db <gz_encode+0xeb>
403817d9:	0b59      	s32i.n	a5, a11, 0
403817db:	013a97        	bltu	a10, a9, 403817e0 <gz_encode+0xf0>
403817de:	1b59      	s32i.n	a5, a11, 4
403817e0:	40c882        	addi	a8, a8, 64
403817e3:	412380        	srli	a2, a8, 3
403817e6:	f01d      	retw.n

403817e8 <gz_unpack>:
403817e8:	008136        	entry	a1, 64
403817eb:	485c      	movi.n	a8, 84
403817ed:	4139      	s32i.n	a3, a1, 16
403817ef:	02b387        	bgeu	a3, a8, 403817f5 <gz_unpack+0xd>
403817f2:	008086        	j	403819f8 <gz_unpack+0x210>
403817f5:	090c      	movi.n	a9, 0
403817f7:	385c      	movi.n	a8, 83
403817f9:	fe0d61        	l32r	a6, 40381030 <run+0xff0> (3fca4d80 <corpus+0x4d80>)
403817fc:	1da132        	movi	a3, 0x11d
403817ff:	2169      	s32i.n	a6, a1, 8
40381801:	3139      	s32i.n	a3, a1, 12
40381803:	fe0cc1        	l32r	a12, 40381034 <run+0xff4> (1fffffff <corpus-0x1fca0001>)
40381806:	0001c6        	j	40381811 <gz_unpack+0x29>
40381809:	41a8      	l32i.n	a10, a1, 16
4038180b:	0238a7        	bltu	a8, a10, 40381811 <gz_unpack+0x29>
4038180e:	007986        	j	403819f8 <gz_unpack+0x210>
40381811:	41a380        	srli	a10, a8, 3
40381814:	a2aa      	add.n	a10, a2, a10
40381816:	001aa2        	l16ui	a10, a10, 0
40381819:	24b080        	extui	a11, a8, 0, 3
4038181c:	400b00        	ssr	a11
4038181f:	91a0a0        	srl	a10, a10
40381822:	84a0a0        	extui	a10, a10, 0, 9
40381825:	90aa60        	addx2	a10, a10, a6
40381828:	001aa2        	l16ui	a10, a10, 0
4038182b:	41bca0        	srli	a11, a10, 12
4038182e:	88ba      	add.n	a8, a8, a11
40381830:	84f0a0        	extui	a15, a10, 0, 9
40381833:	02ff66        	bnei	a15, 0x100, 40381839 <gz_unpack+0x51>
40381836:	007086        	j	403819fc <gz_unpack+0x214>
40381839:	02b3f7        	bgeu	a3, a15, 4038183f <gz_unpack+0x57>
4038183c:	006e06        	j	403819f8 <gz_unpack+0x210>
4038183f:	ffa0e2        	movi	a14, 255
40381842:	193ef7        	bltu	a14, a15, 4038185f <gz_unpack+0x77>
40381845:	023957        	bltu	a9, a5, 4038184b <gz_unpack+0x63>
40381848:	006b06        	j	403819f8 <gz_unpack+0x210>
4038184b:	10a9c0        	and	a10, a9, a12
4038184e:	d4aa      	add.n	a13, a4, a10
40381850:	14a090        	extui	a10, a9, 0, 2
40381853:	003a56        	bnez	a10, 4038185a <gz_unpack+0x72>
40381856:	0a0c      	movi.n	a10, 0
40381858:	0da9      	s32i.n	a10, a13, 0
4038185a:	004df2        	s8i	a15, a13, 0
4038185d:	991b      	addi.n	a9, a9, 1
4038185f:	01a1a2        	movi	a10, 0x101
40381862:	a33fa7        	bltu	a15, a10, 40381809 <gz_unpack+0x21>
40381865:	ffae72        	movi	a7, 0xfffffeff
40381868:	021f37        	beq	a15, a3, 4038186e <gz_unpack+0x86>
4038186b:	002c86        	j	40381921 <gz_unpack+0x139>
4038186e:	02a1d2        	movi	a13, 0x102
40381871:	f7aea2        	movi	a10, 0xfffffef7
40381874:	afaa      	add.n	a10, a15, a10
40381876:	4b1c      	movi.n	a11, 20
40381878:	08bab7        	bgeu	a10, a11, 40381884 <gz_unpack+0x9c>
4038187b:	af7a      	add.n	a10, a15, a7
4038187d:	41a2a0        	srli	a10, a10, 2
40381880:	8a8a      	add.n	a8, a10, a8
40381882:	880b      	addi.n	a8, a8, -1
40381884:	44a080        	extui	a10, a8, 0, 5
40381887:	41b580        	srli	a11, a8, 5
4038188a:	a07b20        	addx4	a7, a11, a2
4038188d:	07b8      	l32i.n	a11, a7, 0
4038188f:	400a00        	ssr	a10
40381892:	91f0b0        	srl	a15, a11
40381895:	cb1c      	movi.n	a11, 28
40381897:	0f3ab7        	bltu	a10, a11, 403818aa <gz_unpack+0xc2>
4038189a:	0b2c      	movi.n	a11, 32
4038189c:	c0aba0        	sub	a10, a11, a10
4038189f:	17b8      	l32i.n	a11, a7, 4
403818a1:	401a00        	ssl	a10
403818a4:	a1ab00        	sll	a10, a11
403818a7:	20ffa0        	or	a15, a15, a10
403818aa:	44a0f0        	extui	a10, a15, 0, 5
403818ad:	10aae0        	and	a10, a10, a14
403818b0:	fdd8b1        	l32r	a11, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403818b3:	abaa      	add.n	a10, a11, a10
403818b5:	000aa2        	l8ui	a10, a10, 0
403818b8:	41f3a0        	srli	a15, a10, 3
403818bb:	da1c      	movi.n	a10, 29
403818bd:	02baf7        	bgeu	a10, a15, 403818c3 <gz_unpack+0xdb>
403818c0:	004d06        	j	403819f8 <gz_unpack+0x210>
403818c3:	885b      	addi.n	a8, a8, 5
403818c5:	734fb6        	bltui	a15, 4, 4038193c <gz_unpack+0x154>
403818c8:	053d      	mov.n	a3, a5
403818ca:	41a1f0        	srli	a10, a15, 1
403818cd:	ea0b      	addi.n	a14, a10, -1
403818cf:	04a0f0        	extui	a10, a15, 0, 1
403818d2:	aa2b      	addi.n	a10, a10, 2
403818d4:	401e00        	ssl	a14
403818d7:	a1fa00        	sll	a15, a10
403818da:	41a580        	srli	a10, a8, 5
403818dd:	a0aa20        	addx4	a10, a10, a2
403818e0:	0a78      	l32i.n	a7, a10, 0
403818e2:	44b080        	extui	a11, a8, 0, 5
403818e5:	400b00        	ssr	a11
403818e8:	917070        	srl	a7, a7
403818eb:	6bea      	add.n	a6, a11, a14
403818ed:	152c      	movi.n	a5, 33
403818ef:	0f3657        	bltu	a6, a5, 40381902 <gz_unpack+0x11a>
403818f2:	062c      	movi.n	a6, 32
403818f4:	c0b6b0        	sub	a11, a6, a11
403818f7:	1aa8      	l32i.n	a10, a10, 4
403818f9:	401b00        	ssl	a11
403818fc:	a1aa00        	sll	a10, a10
403818ff:	2077a0        	or	a7, a7, a10
40381902:	035d      	mov.n	a5, a3
40381904:	2168      	l32i.n	a6, a1, 8
40381906:	88ea      	add.n	a8, a8, a14
40381908:	1a0c      	movi.n	a10, 1
4038190a:	401e00        	ssl	a14
4038190d:	a1aa00        	sll	a10, a10
40381910:	aa0b      	addi.n	a10, a10, -1
40381912:	10a7a0        	and	a10, a7, a10
40381915:	afaa      	add.n	a10, a15, a10
40381917:	ea1b      	addi.n	a14, a10, 1
40381919:	3138      	l32i.n	a3, a1, 12
4038191b:	25b9e7        	bgeu	a9, a14, 40381944 <gz_unpack+0x15c>
4038191e:	003586        	j	403819f8 <gz_unpack+0x210>
40381921:	09a1a2        	movi	a10, 0x109
40381924:	69bfa7        	bgeu	a15, a10, 40381991 <gz_unpack+0x1a9>
40381927:	02afa2        	movi	a10, -254
4038192a:	dfaa      	add.n	a13, a15, a10
4038192c:	f7aea2        	movi	a10, 0xfffffef7
4038192f:	afaa      	add.n	a10, a15, a10
40381931:	4b1c      	movi.n	a11, 20
40381933:	023ab7        	bltu	a10, a11, 40381939 <gz_unpack+0x151>
40381936:	ffd286        	j	40381884 <gz_unpack+0x9c>
40381939:	ffcf86        	j	4038187b <gz_unpack+0x93>
4038193c:	ef1b      	addi.n	a14, a15, 1
4038193e:	02b9e7        	bgeu	a9, a14, 40381944 <gz_unpack+0x15c>
40381941:	002cc6        	j	403819f8 <gz_unpack+0x210>
40381944:	c0a590        	sub	a10, a5, a9
40381947:	02bad7        	bgeu	a10, a13, 4038194d <gz_unpack+0x165>
4038194a:	002a86        	j	403819f8 <gz_unpack+0x210>
4038194d:	00cd56        	bnez	a13, 4038195d <gz_unpack+0x175>
40381950:	ffad46        	j	40381809 <gz_unpack+0x21>
40381953:	004fa2        	s8i	a10, a15, 0
40381956:	dd0b      	addi.n	a13, a13, -1
40381958:	991b      	addi.n	a9, a9, 1
4038195a:	eabd16        	beqz	a13, 40381809 <gz_unpack+0x21>
4038195d:	10a9c0        	and	a10, a9, a12
40381960:	f4aa      	add.n	a15, a4, a10
40381962:	c0a9e0        	sub	a10, a9, a14
40381965:	74aa      	add.n	a7, a4, a10
40381967:	0007a2        	l8ui	a10, a7, 0
4038196a:	14b090        	extui	a11, a9, 0, 2
4038196d:	fe2b56        	bnez	a11, 40381953 <gz_unpack+0x16b>
40381970:	0fa9      	s32i.n	a10, a15, 0
40381972:	4b0c      	movi.n	a11, 4
40381974:	dbbbd7        	bgeu	a11, a13, 40381953 <gz_unpack+0x16b>
40381977:	0107a2        	l8ui	a10, a7, 1
4038197a:	014fa2        	s8i	a10, a15, 1
4038197d:	0207a2        	l8ui	a10, a7, 2
40381980:	024fa2        	s8i	a10, a15, 2
40381983:	0307a2        	l8ui	a10, a7, 3
40381986:	034fa2        	s8i	a10, a15, 3
40381989:	fccdd2        	addi	a13, a13, -4
4038198c:	994b      	addi.n	a9, a9, 4
4038198e:	fff2c6        	j	4038195d <gz_unpack+0x175>
40381991:	1159      	s32i.n	a5, a1, 4
40381993:	af7a      	add.n	a10, a15, a7
40381995:	41b2a0        	srli	a11, a10, 2
40381998:	db0b      	addi.n	a13, a11, -1
4038199a:	14a0a0        	extui	a10, a10, 0, 2
4038199d:	aa4b      	addi.n	a10, a10, 4
4038199f:	401d00        	ssl	a13
403819a2:	a1aa00        	sll	a10, a10
403819a5:	01a9      	s32i.n	a10, a1, 0
403819a7:	41a580        	srli	a10, a8, 5
403819aa:	a0aa20        	addx4	a10, a10, a2
403819ad:	0a68      	l32i.n	a6, a10, 0
403819af:	44b080        	extui	a11, a8, 0, 5
403819b2:	400b00        	ssr	a11
403819b5:	916060        	srl	a6, a6
403819b8:	3bda      	add.n	a3, a11, a13
403819ba:	152c      	movi.n	a5, 33
403819bc:	0f3357        	bltu	a3, a5, 403819cf <gz_unpack+0x1e7>
403819bf:	052c      	movi.n	a5, 32
403819c1:	c0b5b0        	sub	a11, a5, a11
403819c4:	1aa8      	l32i.n	a10, a10, 4
403819c6:	401b00        	ssl	a11
403819c9:	a1aa00        	sll	a10, a10
403819cc:	2066a0        	or	a6, a6, a10
403819cf:	1a0c      	movi.n	a10, 1
403819d1:	401d00        	ssl	a13
403819d4:	a1aa00        	sll	a10, a10
403819d7:	aa0b      	addi.n	a10, a10, -1
403819d9:	10a6a0        	and	a10, a6, a10
403819dc:	01b8      	l32i.n	a11, a1, 0
403819de:	abaa      	add.n	a10, a11, a10
403819e0:	da3b      	addi.n	a13, a10, 3
403819e2:	1158      	l32i.n	a5, a1, 4
403819e4:	2168      	l32i.n	a6, a1, 8
403819e6:	3138      	l32i.n	a3, a1, 12
403819e8:	f7aea2        	movi	a10, 0xfffffef7
403819eb:	afaa      	add.n	a10, a15, a10
403819ed:	4b1c      	movi.n	a11, 20
403819ef:	02bab7        	bgeu	a10, a11, 403819f5 <gz_unpack+0x20d>
403819f2:	ffa146        	j	4038187b <gz_unpack+0x93>
403819f5:	ffa2c6        	j	40381884 <gz_unpack+0x9c>
403819f8:	020c      	movi.n	a2, 0
403819fa:	f01d      	retw.n
403819fc:	0b0c      	movi.n	a11, 0
403819fe:	1a0c      	movi.n	a10, 1
40381a00:	0acd      	mov.n	a12, a10
40381a02:	011957        	beq	a9, a5, 40381a07 <gz_unpack+0x21f>
40381a05:	0bcd      	mov.n	a12, a11
40381a07:	4198      	l32i.n	a9, a1, 16
40381a09:	419390        	srli	a9, a9, 3
40381a0c:	887b      	addi.n	a8, a8, 7
40381a0e:	418380        	srli	a8, a8, 3
40381a11:	011897        	beq	a8, a9, 40381a16 <gz_unpack+0x22e>
40381a14:	0bad      	mov.n	a10, a11
40381a16:	102ca0        	and	a2, a12, a10
40381a19:	f01d      	retw.n
	...

40381a1c <gz_decode>:
40381a1c:	004136        	entry	a1, 32
40381a1f:	ecc382        	addi	a8, a3, -20
40381a22:	fd8591        	l32r	a9, 40381038 <run+0xff8> (1fec <corpus-0x3fc9e014>)
40381a25:	02b987        	bgeu	a9, a8, 40381a2b <gz_decode+0xf>
40381a28:	002486        	j	40381abe <gz_decode+0xa2>
40381a2b:	2288      	l32i.n	a8, a2, 8
40381a2d:	091c      	movi.n	a9, 16
40381a2f:	400900        	ssr	a9
40381a32:	918080        	srl	a8, a8
40381a35:	0298      	l32i.n	a9, a2, 0
40381a37:	fd7aa1        	l32r	a10, 40381020 <run+0xfe0> (88b1f <corpus-0x3fc174e1>)
40381a3a:	0219a7        	beq	a9, a10, 40381a40 <gz_decode+0x24>
40381a3d:	001f46        	j	40381abe <gz_decode+0xa2>
40381a40:	248080        	extui	a8, a8, 0, 3
40381a43:	773866        	bnei	a8, 3, 40381abe <gz_decode+0xa2>
40381a46:	086c      	movi.n	a8, -32
40381a48:	b08380        	addx8	a8, a3, a8
40381a4b:	449080        	extui	a9, a8, 0, 5
40381a4e:	418580        	srli	a8, a8, 5
40381a51:	a0a820        	addx4	a10, a8, a2
40381a54:	0a88      	l32i.n	a8, a10, 0
40381a56:	400900        	ssr	a9
40381a59:	918080        	srl	a8, a8
40381a5c:	c0afb2        	movi	a11, -64
40381a5f:	b063b0        	addx8	a6, a3, a11
40381a62:	131c      	movi.n	a3, 17
40381a64:	0f3937        	bltu	a9, a3, 40381a77 <gz_decode+0x5b>
40381a67:	0b2c      	movi.n	a11, 32
40381a69:	c09b90        	sub	a9, a11, a9
40381a6c:	1aa8      	l32i.n	a10, a10, 4
40381a6e:	401900        	ssl	a9
40381a71:	a19a00        	sll	a9, a10
40381a74:	208890        	or	a8, a8, a9
40381a77:	30c692        	addi	a9, a6, 48
40381a7a:	41a590        	srli	a10, a9, 5
40381a7d:	a0aa20        	addx4	a10, a10, a2
40381a80:	0ac8      	l32i.n	a12, a10, 0
40381a82:	44b090        	extui	a11, a9, 0, 5
40381a85:	400b00        	ssr	a11
40381a88:	9190c0        	srl	a9, a12
40381a8b:	f47080        	extui	a7, a8, 0, 16
40381a8e:	0f3b37        	bltu	a11, a3, 40381aa1 <gz_decode+0x85>
40381a91:	082c      	movi.n	a8, 32
40381a93:	c088b0        	sub	a8, a8, a11
40381a96:	1aa8      	l32i.n	a10, a10, 4
40381a98:	401800        	ssl	a8
40381a9b:	a18a00        	sll	a8, a10
40381a9e:	209980        	or	a9, a9, a8
40381aa1:	fd5e81        	l32r	a8, 4038101c <run+0xfdc> (1000 <corpus-0x3fc9f000>)
40381aa4:	163877        	bltu	a8, a7, 40381abe <gz_decode+0xa2>
40381aa7:	f48090        	extui	a8, a9, 0, 16
40381aaa:	010856        	bnez	a8, 40381abe <gz_decode+0xa2>
40381aad:	fd6381        	l32r	a8, 4038103c <run+0xffc> (403817e8 <gz_unpack>)
40381ab0:	02ad      	mov.n	a10, a2
40381ab2:	06bd      	mov.n	a11, a6
40381ab4:	04cd      	mov.n	a12, a4
40381ab6:	07dd      	mov.n	a13, a7
40381ab8:	0008e0        	callx8	a8
40381abb:	003a56        	bnez	a10, 40381ac2 <gz_decode+0xa6>
40381abe:	020c      	movi.n	a2, 0
40381ac0:	f01d      	retw.n
40381ac2:	418560        	srli	a8, a6, 5
40381ac5:	a0a820        	addx4	a10, a8, a2
40381ac8:	0a88      	l32i.n	a8, a10, 0
40381aca:	44b060        	extui	a11, a6, 0, 5
40381acd:	400b00        	ssr	a11
40381ad0:	919080        	srl	a9, a8
40381ad3:	082c      	movi.n	a8, 32
40381ad5:	0d3b37        	bltu	a11, a3, 40381ae6 <gz_decode+0xca>
40381ad8:	c0b8b0        	sub	a11, a8, a11
40381adb:	1aa8      	l32i.n	a10, a10, 4
40381add:	401b00        	ssl	a11
40381ae0:	a1aa00        	sll	a10, a10
40381ae3:	2099a0        	or	a9, a9, a10
40381ae6:	10c6b2        	addi	a11, a6, 16
40381ae9:	41a5b0        	srli	a10, a11, 5
40381aec:	a0aa20        	addx4	a10, a10, a2
40381aef:	0ac8      	l32i.n	a12, a10, 0
40381af1:	44b0b0        	extui	a11, a11, 0, 5
40381af4:	400b00        	ssr	a11
40381af7:	9120c0        	srl	a2, a12
40381afa:	f46090        	extui	a6, a9, 0, 16
40381afd:	0d3b37        	bltu	a11, a3, 40381b0e <gz_decode+0xf2>
40381b00:	c088b0        	sub	a8, a8, a11
40381b03:	1a98      	l32i.n	a9, a10, 4
40381b05:	401800        	ssl	a8
40381b08:	a18900        	sll	a8, a9
40381b0b:	202280        	or	a2, a2, a8
40381b0e:	fd4781        	l32r	a8, 4038102c <run+0xfec> (40381040 <gz_crc>)
40381b11:	04ad      	mov.n	a10, a4
40381b13:	07bd      	mov.n	a11, a7
40381b15:	05cd      	mov.n	a12, a5
40381b17:	0008e0        	callx8	a8
40381b1a:	f48020        	extui	a8, a2, 0, 16
40381b1d:	118800        	slli	a8, a8, 16
40381b20:	208680        	or	a8, a6, a8
40381b23:	031a87        	beq	a10, a8, 40381b2a <gz_decode+0x10e>
40381b26:	020c      	movi.n	a2, 0
40381b28:	f01d      	retw.n
40381b2a:	120c      	movi.n	a2, 1
40381b2c:	f01d      	retw.n
	...

40381b30 <gz_byte>:
40381b30:	004136        	entry	a1, 32
40381b33:	823a      	add.n	a8, a2, a3
40381b35:	000822        	l8ui	a2, a8, 0
40381b38:	f01d      	retw.n
	...

40381b3c <gz_put>:
40381b3c:	004136        	entry	a1, 32
40381b3f:	449030        	extui	a9, a3, 0, 5
40381b42:	418530        	srli	a8, a3, 5
40381b45:	a08820        	addx4	a8, a8, a2
40381b48:	003956        	bnez	a9, 40381b4f <gz_put+0x13>
40381b4b:	0a0c      	movi.n	a10, 0
40381b4d:	08a9      	s32i.n	a10, a8, 0
40381b4f:	401900        	ssl	a9
40381b52:	a1a400        	sll	a10, a4
40381b55:	08b8      	l32i.n	a11, a8, 0
40381b57:	20aba0        	or	a10, a11, a10
40381b5a:	08a9      	s32i.n	a10, a8, 0
40381b5c:	a95a      	add.n	a10, a9, a5
40381b5e:	1b2c      	movi.n	a11, 33
40381b60:	0c3ab7        	bltu	a10, a11, 40381b70 <gz_put+0x34>
40381b63:	0a2c      	movi.n	a10, 32
40381b65:	c09a90        	sub	a9, a10, a9
40381b68:	400900        	ssr	a9
40381b6b:	919040        	srl	a9, a4
40381b6e:	1899      	s32i.n	a9, a8, 4
40381b70:	235a      	add.n	a2, a3, a5
40381b72:	f01d      	retw.n

40381b74 <gz_match>:
40381b74:	004136        	entry	a1, 32
40381b77:	25b357        	bgeu	a3, a5, 40381ba0 <gz_match+0x2c>
40381b7a:	924a      	add.n	a9, a2, a4
40381b7c:	a23a      	add.n	a10, a2, a3
40381b7e:	180c      	movi.n	a8, 1
40381b80:	01a1b2        	movi	a11, 0x101
40381b83:	082d      	mov.n	a2, a8
40381b85:	820b      	addi.n	a8, a2, -1
40381b87:	c98a      	add.n	a12, a9, a8
40381b89:	000cc2        	l8ui	a12, a12, 0
40381b8c:	da8a      	add.n	a13, a10, a8
40381b8e:	000dd2        	l8ui	a13, a13, 0
40381b91:	0f9dc7        	bne	a13, a12, 40381ba4 <gz_match+0x30>
40381b94:	063b27        	bltu	a11, a2, 40381b9e <gz_match+0x2a>
40381b97:	c32a      	add.n	a12, a3, a2
40381b99:	821b      	addi.n	a8, a2, 1
40381b9b:	e43c57        	bltu	a12, a5, 40381b83 <gz_match+0xf>
40381b9e:	f01d      	retw.n
40381ba0:	020c      	movi.n	a2, 0
40381ba2:	f01d      	retw.n
40381ba4:	082d      	mov.n	a2, a8
40381ba6:	f01d      	retw.n

40381ba8 <gz_get>:
40381ba8:	004136        	entry	a1, 32
40381bab:	418530        	srli	a8, a3, 5
40381bae:	a09820        	addx4	a9, a8, a2
40381bb1:	0988      	l32i.n	a8, a9, 0
40381bb3:	44a030        	extui	a10, a3, 0, 5
40381bb6:	400a00        	ssr	a10
40381bb9:	918080        	srl	a8, a8
40381bbc:	ba4a      	add.n	a11, a10, a4
40381bbe:	1c2c      	movi.n	a12, 33
40381bc0:	0f3bc7        	bltu	a11, a12, 40381bd3 <gz_get+0x2b>
40381bc3:	0b2c      	movi.n	a11, 32
40381bc5:	c0aba0        	sub	a10, a11, a10
40381bc8:	1998      	l32i.n	a9, a9, 4
40381bca:	401a00        	ssl	a10
40381bcd:	a19900        	sll	a9, a9
40381bd0:	208890        	or	a8, a8, a9
40381bd3:	190c      	movi.n	a9, 1
40381bd5:	401400        	ssl	a4
40381bd8:	a19900        	sll	a9, a9
40381bdb:	990b      	addi.n	a9, a9, -1
40381bdd:	102890        	and	a2, a8, a9
40381be0:	f01d      	retw.n
	...

40381be4 <gz_read_length>:
40381be4:	004136        	entry	a1, 32
40381be7:	1da182        	movi	a8, 0x11d
40381bea:	049487        	bne	a4, a8, 40381bf2 <gz_read_length+0xe>
40381bed:	02a122        	movi	a2, 0x102
40381bf0:	f01d      	retw.n
40381bf2:	09a182        	movi	a8, 0x109
40381bf5:	06b487        	bgeu	a4, a8, 40381bff <gz_read_length+0x1b>
40381bf8:	02af82        	movi	a8, -254
40381bfb:	248a      	add.n	a2, a4, a8
40381bfd:	f01d      	retw.n
40381bff:	ffae82        	movi	a8, 0xfffffeff
40381c02:	948a      	add.n	a9, a4, a8
40381c04:	418290        	srli	a8, a9, 2
40381c07:	880b      	addi.n	a8, a8, -1
40381c09:	149090        	extui	a9, a9, 0, 2
40381c0c:	994b      	addi.n	a9, a9, 4
40381c0e:	401800        	ssl	a8
40381c11:	a19900        	sll	a9, a9
40381c14:	41a530        	srli	a10, a3, 5
40381c17:	a0ba20        	addx4	a11, a10, a2
40381c1a:	0ba8      	l32i.n	a10, a11, 0
40381c1c:	44c030        	extui	a12, a3, 0, 5
40381c1f:	400c00        	ssr	a12
40381c22:	91a0a0        	srl	a10, a10
40381c25:	dc8a      	add.n	a13, a12, a8
40381c27:	1e2c      	movi.n	a14, 33
40381c29:	0f3de7        	bltu	a13, a14, 40381c3c <gz_read_length+0x58>
40381c2c:	0d2c      	movi.n	a13, 32
40381c2e:	c0cdc0        	sub	a12, a13, a12
40381c31:	1bb8      	l32i.n	a11, a11, 4
40381c33:	401c00        	ssl	a12
40381c36:	a1bb00        	sll	a11, a11
40381c39:	20aab0        	or	a10, a10, a11
40381c3c:	1b0c      	movi.n	a11, 1
40381c3e:	401800        	ssl	a8
40381c41:	a18b00        	sll	a8, a11
40381c44:	880b      	addi.n	a8, a8, -1
40381c46:	108a80        	and	a8, a10, a8
40381c49:	898a      	add.n	a8, a9, a8
40381c4b:	283b      	addi.n	a2, a8, 3
40381c4d:	f01d      	retw.n
