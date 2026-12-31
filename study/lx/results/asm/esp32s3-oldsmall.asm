
build/lx/esp32s3-oldsmall.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6cfa5c> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6cfa60> (3fcd0000 <scratch+0x1fa5c>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca4584 	
40380028:	3fcb05a4 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca4580 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca4584 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb05a4 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb05a4 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	0169a5        	call8	403816f8 <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb05a4 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	019b65        	call8	40381a24 <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca4580 <finished>)
4038007d:	ffef91        	l32r	a9, 4038003c <_start+0x34> (1234 <corpus-0x3fc9edcc>)
40380080:	0020c0        	memw
40380083:	0899      	s32i.n	a9, a8, 0
40380085:	f01d      	retw.n
	...

Disassembly of section .codec:

40381000 <gz_crc-0x34>:
40381000:	ca4100        	float.s	f4, a1, 0
40381003:	ca40003f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q4, q0, q4, q0
40381007:	3811a83f 	ee.vmulas.s8.qacc.ld.ip.qup	q0, a3, 0xfffffe80, q6, q4, q1, q1
4038100b:	40          	.byte	0x40
4038100c:	030000        	rsr.lbeg	a0
4038100f:	100000        	and	a0, a0, a0
40381012:	00          	.byte	00
40381013:	8b1f00        	moveqz.s	f1, f15, a0
40381016:	0008      	l32i.n	a0, a0, 0
40381018:	00          	.byte	00
40381019:	500000ff 	ee.vmulas.u16.qacc.ld.ip.qup	q0, a15, 0, q4, q0, q0, q0
4038101d:	403814        	ee.ld.qacc_l.l.128.ip	a1, 0xfffffb80
40381020:	34          	.byte	0x34
40381021:	10          	.byte	0x10
40381022:	4038      	l32i.n	a3, a0, 16
40381024:	ca4180        	float.s	f4, a1, 8
40381027:	3f          	.byte	0x3f
40381028:	1fffffff 	ee.vmulas.s16.qacc.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
4038102c:	1fec      	bnez.n	a15, 40381051 <gz_crc+0x1d>
4038102e:	f00000        	subx8	a0, a0, a0
40381031:	403817        	bltu	a8, a1, 40381075 <gz_crc+0x41>

40381034 <gz_crc>:
40381034:	004136        	entry	a1, 32
40381037:	080c      	movi.n	a8, 0
40381039:	fff191        	l32r	a9, 40381000 <run+0xfc0> (3fca4100 <corpus+0x4100>)
4038103c:	08ad      	mov.n	a10, a8
4038103e:	34b4a0        	extui	a11, a10, 4, 4
40381041:	a0bb90        	addx4	a11, a11, a9
40381044:	102bb2        	l32i	a11, a11, 64
40381047:	34c0a0        	extui	a12, a10, 0, 4
4038104a:	a0cc90        	addx4	a12, a12, a9
4038104d:	3cd8      	l32i.n	a13, a12, 12
4038104f:	30ddb0        	xor	a13, a13, a11
40381052:	e48a      	add.n	a14, a4, a8
40381054:	3ed9      	s32i.n	a13, a14, 12
40381056:	2cd8      	l32i.n	a13, a12, 8
40381058:	30ddb0        	xor	a13, a13, a11
4038105b:	2ed9      	s32i.n	a13, a14, 8
4038105d:	1cd8      	l32i.n	a13, a12, 4
4038105f:	30ddb0        	xor	a13, a13, a11
40381062:	1ed9      	s32i.n	a13, a14, 4
40381064:	0cc8      	l32i.n	a12, a12, 0
40381066:	30bcb0        	xor	a11, a12, a11
40381069:	0eb9      	s32i.n	a11, a14, 0
4038106b:	10c882        	addi	a8, a8, 16
4038106e:	aa4b      	addi.n	a10, a10, 4
40381070:	cafab6        	bltui	a10, 0x100, 4038103e <gz_crc+0xa>
40381073:	f87c      	movi.n	a8, -1
40381075:	08ad      	mov.n	a10, a8
40381077:	0f0316        	beqz	a3, 4038116b <gz_crc+0x137>
4038107a:	0223f6        	bgeui	a3, 2, 40381080 <gz_crc+0x4c>
4038107d:	002406        	j	40381111 <gz_crc+0xdd>
40381080:	0293f6        	bgeui	a3, 10, 40381086 <gz_crc+0x52>
40381083:	002446        	j	40381118 <gz_crc+0xe4>
40381086:	f7c3b2        	addi	a11, a3, -9
40381089:	090c      	movi.n	a9, 0
4038108b:	fa7c      	movi.n	a10, -1
4038108d:	c29a      	add.n	a12, a2, a9
4038108f:	0cd8      	l32i.n	a13, a12, 0
40381091:	30aad0        	xor	a10, a10, a13
40381094:	41d8a0        	srli	a13, a10, 8
40381097:	74a0a0        	extui	a10, a10, 0, 8
4038109a:	a0aa40        	addx4	a10, a10, a4
4038109d:	0aa8      	l32i.n	a10, a10, 0
4038109f:	30ada0        	xor	a10, a13, a10
403810a2:	41d8a0        	srli	a13, a10, 8
403810a5:	74a0a0        	extui	a10, a10, 0, 8
403810a8:	a0aa40        	addx4	a10, a10, a4
403810ab:	0aa8      	l32i.n	a10, a10, 0
403810ad:	30ada0        	xor	a10, a13, a10
403810b0:	41d8a0        	srli	a13, a10, 8
403810b3:	74a0a0        	extui	a10, a10, 0, 8
403810b6:	a0aa40        	addx4	a10, a10, a4
403810b9:	0aa8      	l32i.n	a10, a10, 0
403810bb:	30ada0        	xor	a10, a13, a10
403810be:	41d8a0        	srli	a13, a10, 8
403810c1:	74a0a0        	extui	a10, a10, 0, 8
403810c4:	a0aa40        	addx4	a10, a10, a4
403810c7:	0aa8      	l32i.n	a10, a10, 0
403810c9:	30ada0        	xor	a10, a13, a10
403810cc:	1cc8      	l32i.n	a12, a12, 4
403810ce:	30aac0        	xor	a10, a10, a12
403810d1:	41c8a0        	srli	a12, a10, 8
403810d4:	74a0a0        	extui	a10, a10, 0, 8
403810d7:	a0aa40        	addx4	a10, a10, a4
403810da:	0aa8      	l32i.n	a10, a10, 0
403810dc:	30aca0        	xor	a10, a12, a10
403810df:	41c8a0        	srli	a12, a10, 8
403810e2:	74a0a0        	extui	a10, a10, 0, 8
403810e5:	a0aa40        	addx4	a10, a10, a4
403810e8:	0aa8      	l32i.n	a10, a10, 0
403810ea:	30aca0        	xor	a10, a12, a10
403810ed:	41c8a0        	srli	a12, a10, 8
403810f0:	74a0a0        	extui	a10, a10, 0, 8
403810f3:	a0aa40        	addx4	a10, a10, a4
403810f6:	0aa8      	l32i.n	a10, a10, 0
403810f8:	30aca0        	xor	a10, a12, a10
403810fb:	41c8a0        	srli	a12, a10, 8
403810fe:	74a0a0        	extui	a10, a10, 0, 8
40381101:	a0aa40        	addx4	a10, a10, a4
40381104:	0aa8      	l32i.n	a10, a10, 0
40381106:	30aca0        	xor	a10, a12, a10
40381109:	998b      	addi.n	a9, a9, 8
4038110b:	0db9b7        	bgeu	a9, a11, 4038111c <gz_crc+0xe8>
4038110e:	ffdec6        	j	4038108d <gz_crc+0x59>
40381111:	090c      	movi.n	a9, 0
40381113:	fa7c      	movi.n	a10, -1
40381115:	000dc6        	j	40381150 <gz_crc+0x11c>
40381118:	090c      	movi.n	a9, 0
4038111a:	fa7c      	movi.n	a10, -1
4038111c:	b30b      	addi.n	a11, a3, -1
4038111e:	c29a      	add.n	a12, a2, a9
40381120:	000cd2        	l8ui	a13, a12, 0
40381123:	30dad0        	xor	a13, a10, a13
40381126:	74d0d0        	extui	a13, a13, 0, 8
40381129:	a0dd40        	addx4	a13, a13, a4
4038112c:	0dd8      	l32i.n	a13, a13, 0
4038112e:	41a8a0        	srli	a10, a10, 8
40381131:	30aad0        	xor	a10, a10, a13
40381134:	010cc2        	l8ui	a12, a12, 1
40381137:	30cac0        	xor	a12, a10, a12
4038113a:	74c0c0        	extui	a12, a12, 0, 8
4038113d:	a0cc40        	addx4	a12, a12, a4
40381140:	0cc8      	l32i.n	a12, a12, 0
40381142:	41a8a0        	srli	a10, a10, 8
40381145:	30aac0        	xor	a10, a10, a12
40381148:	992b      	addi.n	a9, a9, 2
4038114a:	d039b7        	bltu	a9, a11, 4038111e <gz_crc+0xea>
4038114d:	1ab937        	bgeu	a9, a3, 4038116b <gz_crc+0x137>
40381150:	b29a      	add.n	a11, a2, a9
40381152:	000bb2        	l8ui	a11, a11, 0
40381155:	30bab0        	xor	a11, a10, a11
40381158:	74b0b0        	extui	a11, a11, 0, 8
4038115b:	a0bb40        	addx4	a11, a11, a4
4038115e:	0bb8      	l32i.n	a11, a11, 0
40381160:	41a8a0        	srli	a10, a10, 8
40381163:	30aba0        	xor	a10, a11, a10
40381166:	991b      	addi.n	a9, a9, 1
40381168:	e43937        	bltu	a9, a3, 40381150 <gz_crc+0x11c>
4038116b:	302a80        	xor	a2, a10, a8
4038116e:	f01d      	retw.n

40381170 <gz_rev>:
40381170:	004136        	entry	a1, 32
40381173:	ffa082        	movi	a8, 255
40381176:	109280        	and	a9, a2, a8
40381179:	ffa2a1        	l32r	a10, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
4038117c:	9a9a      	add.n	a9, a10, a9
4038117e:	000992        	l8ui	a9, a9, 0
40381181:	019980        	slli	a9, a9, 24
40381184:	41b820        	srli	a11, a2, 8
40381187:	108b80        	and	a8, a11, a8
4038118a:	8a8a      	add.n	a8, a10, a8
4038118c:	000882        	l8ui	a8, a8, 0
4038118f:	118800        	slli	a8, a8, 16
40381192:	208980        	or	a8, a9, a8
40381195:	091c      	movi.n	a9, 16
40381197:	400900        	ssr	a9
4038119a:	918080        	srl	a8, a8
4038119d:	c09930        	sub	a9, a9, a3
403811a0:	400900        	ssr	a9
403811a3:	912080        	srl	a2, a8
403811a6:	f01d      	retw.n

403811a8 <gz_symbol>:
403811a8:	004136        	entry	a1, 32
403811ab:	90a082        	movi	a8, 144
403811ae:	3ab487        	bgeu	a4, a8, 403811ec <gz_symbol+0x44>
403811b1:	ff9481        	l32r	a8, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403811b4:	848a      	add.n	a8, a4, a8
403811b6:	300882        	l8ui	a8, a8, 48
403811b9:	449030        	extui	a9, a3, 0, 5
403811bc:	41a530        	srli	a10, a3, 5
403811bf:	a0aa20        	addx4	a10, a10, a2
403811c2:	003956        	bnez	a9, 403811c9 <gz_symbol+0x21>
403811c5:	0b0c      	movi.n	a11, 0
403811c7:	0ab9      	s32i.n	a11, a10, 0
403811c9:	401900        	ssl	a9
403811cc:	a1b800        	sll	a11, a8
403811cf:	0ac8      	l32i.n	a12, a10, 0
403811d1:	20bcb0        	or	a11, a12, a11
403811d4:	0ab9      	s32i.n	a11, a10, 0
403811d6:	9b1c      	movi.n	a11, 25
403811d8:	0c39b7        	bltu	a9, a11, 403811e8 <gz_symbol+0x40>
403811db:	0b2c      	movi.n	a11, 32
403811dd:	c09b90        	sub	a9, a11, a9
403811e0:	400900        	ssr	a9
403811e3:	918080        	srl	a8, a8
403811e6:	1a89      	s32i.n	a8, a10, 4
403811e8:	238b      	addi.n	a2, a3, 8
403811ea:	f01d      	retw.n
403811ec:	42f4f6        	bgeui	a4, 0x100, 40381232 <gz_symbol+0x8a>
403811ef:	ff8581        	l32r	a8, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403811f2:	848a      	add.n	a8, a4, a8
403811f4:	000882        	l8ui	a8, a8, 0
403811f7:	1188f0        	slli	a8, a8, 1
403811fa:	190c      	movi.n	a9, 1
403811fc:	208890        	or	a8, a8, a9
403811ff:	449030        	extui	a9, a3, 0, 5
40381202:	41a530        	srli	a10, a3, 5
40381205:	a0aa20        	addx4	a10, a10, a2
40381208:	003956        	bnez	a9, 4038120f <gz_symbol+0x67>
4038120b:	0b0c      	movi.n	a11, 0
4038120d:	0ab9      	s32i.n	a11, a10, 0
4038120f:	401900        	ssl	a9
40381212:	a1b800        	sll	a11, a8
40381215:	0ac8      	l32i.n	a12, a10, 0
40381217:	20bcb0        	or	a11, a12, a11
4038121a:	0ab9      	s32i.n	a11, a10, 0
4038121c:	8b1c      	movi.n	a11, 24
4038121e:	0c39b7        	bltu	a9, a11, 4038122e <gz_symbol+0x86>
40381221:	0b2c      	movi.n	a11, 32
40381223:	c09b90        	sub	a9, a11, a9
40381226:	400900        	ssr	a9
40381229:	918080        	srl	a8, a8
4038122c:	1a89      	s32i.n	a8, a10, 4
4038122e:	239b      	addi.n	a2, a3, 9
40381230:	f01d      	retw.n
40381232:	18a182        	movi	a8, 0x118
40381235:	46b487        	bgeu	a4, a8, 4038127f <gz_symbol+0xd7>
40381238:	ffd482        	addmi	a8, a4, 0xffffff00
4038123b:	ffa092        	movi	a9, 255
4038123e:	108890        	and	a8, a8, a9
40381241:	ff7091        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381244:	898a      	add.n	a8, a9, a8
40381246:	000882        	l8ui	a8, a8, 0
40381249:	418180        	srli	a8, a8, 1
4038124c:	449030        	extui	a9, a3, 0, 5
4038124f:	41a530        	srli	a10, a3, 5
40381252:	a0aa20        	addx4	a10, a10, a2
40381255:	003956        	bnez	a9, 4038125c <gz_symbol+0xb4>
40381258:	0b0c      	movi.n	a11, 0
4038125a:	0ab9      	s32i.n	a11, a10, 0
4038125c:	401900        	ssl	a9
4038125f:	a1b800        	sll	a11, a8
40381262:	0ac8      	l32i.n	a12, a10, 0
40381264:	20bcb0        	or	a11, a12, a11
40381267:	0ab9      	s32i.n	a11, a10, 0
40381269:	ab1c      	movi.n	a11, 26
4038126b:	0c39b7        	bltu	a9, a11, 4038127b <gz_symbol+0xd3>
4038126e:	0b2c      	movi.n	a11, 32
40381270:	c09b90        	sub	a9, a11, a9
40381273:	400900        	ssr	a9
40381276:	918080        	srl	a8, a8
40381279:	1a89      	s32i.n	a8, a10, 4
4038127b:	237b      	addi.n	a2, a3, 7
4038127d:	f01d      	retw.n
4038127f:	a8c482        	addi	a8, a4, -88
40381282:	ffa092        	movi	a9, 255
40381285:	108890        	and	a8, a8, a9
40381288:	ff5f91        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
4038128b:	898a      	add.n	a8, a9, a8
4038128d:	000882        	l8ui	a8, a8, 0
40381290:	449030        	extui	a9, a3, 0, 5
40381293:	41a530        	srli	a10, a3, 5
40381296:	a0aa20        	addx4	a10, a10, a2
40381299:	003956        	bnez	a9, 403812a0 <gz_symbol+0xf8>
4038129c:	0b0c      	movi.n	a11, 0
4038129e:	0ab9      	s32i.n	a11, a10, 0
403812a0:	401900        	ssl	a9
403812a3:	a1b800        	sll	a11, a8
403812a6:	0ac8      	l32i.n	a12, a10, 0
403812a8:	20bcb0        	or	a11, a12, a11
403812ab:	0ab9      	s32i.n	a11, a10, 0
403812ad:	9b1c      	movi.n	a11, 25
403812af:	0c39b7        	bltu	a9, a11, 403812bf <gz_symbol+0x117>
403812b2:	0b2c      	movi.n	a11, 32
403812b4:	c09b90        	sub	a9, a11, a9
403812b7:	400900        	ssr	a9
403812ba:	918080        	srl	a8, a8
403812bd:	1a89      	s32i.n	a8, a10, 4
403812bf:	238b      	addi.n	a2, a3, 8
403812c1:	f01d      	retw.n
	...

403812c4 <gz_length>:
403812c4:	004136        	entry	a1, 32
403812c7:	02a182        	movi	a8, 0x102
403812ca:	059487        	bne	a4, a8, 403812d3 <gz_length+0xf>
403812cd:	1da1c2        	movi	a12, 0x11d
403812d0:	000286        	j	403812de <gz_length+0x1a>
403812d3:	fdc462        	addi	a6, a4, -3
403812d6:	1286f6        	bgeui	a6, 8, 403812ec <gz_length+0x28>
403812d9:	fea082        	movi	a8, 254
403812dc:	c48a      	add.n	a12, a4, a8
403812de:	ff4a81        	l32r	a8, 40381008 <run+0xfc8> (403811a8 <gz_symbol>)
403812e1:	02ad      	mov.n	a10, a2
403812e3:	03bd      	mov.n	a11, a3
403812e5:	0008e0        	callx8	a8
403812e8:	0a2d      	mov.n	a2, a10
403812ea:	f01d      	retw.n
403812ec:	418160        	srli	a8, a6, 1
403812ef:	150c      	movi.n	a5, 1
403812f1:	057d      	mov.n	a7, a5
403812f3:	0e88b6        	bltui	a8, 8, 40381305 <gz_length+0x41>
403812f6:	170c      	movi.n	a7, 1
403812f8:	780c      	movi.n	a8, 7
403812fa:	771b      	addi.n	a7, a7, 1
403812fc:	400700        	ssr	a7
403812ff:	919060        	srl	a9, a6
40381302:	f43897        	bltu	a8, a9, 403812fa <gz_length+0x36>
40381305:	400700        	ssr	a7
40381308:	918060        	srl	a8, a6
4038130b:	a08780        	addx4	a8, a7, a8
4038130e:	01a192        	movi	a9, 0x101
40381311:	c89a      	add.n	a12, a8, a9
40381313:	ff3d81        	l32r	a8, 40381008 <run+0xfc8> (403811a8 <gz_symbol>)
40381316:	02ad      	mov.n	a10, a2
40381318:	03bd      	mov.n	a11, a3
4038131a:	0008e0        	callx8	a8
4038131d:	401700        	ssl	a7
40381320:	a18500        	sll	a8, a5
40381323:	880b      	addi.n	a8, a8, -1
40381325:	108680        	and	a8, a6, a8
40381328:	44b0a0        	extui	a11, a10, 0, 5
4038132b:	4195a0        	srli	a9, a10, 5
4038132e:	a09920        	addx4	a9, a9, a2
40381331:	003b56        	bnez	a11, 40381338 <gz_length+0x74>
40381334:	0c0c      	movi.n	a12, 0
40381336:	09c9      	s32i.n	a12, a9, 0
40381338:	401b00        	ssl	a11
4038133b:	a1c800        	sll	a12, a8
4038133e:	09d8      	l32i.n	a13, a9, 0
40381340:	20cdc0        	or	a12, a13, a12
40381343:	09c9      	s32i.n	a12, a9, 0
40381345:	cb7a      	add.n	a12, a11, a7
40381347:	1d2c      	movi.n	a13, 33
40381349:	0c3cd7        	bltu	a12, a13, 40381359 <gz_length+0x95>
4038134c:	0c2c      	movi.n	a12, 32
4038134e:	c0bcb0        	sub	a11, a12, a11
40381351:	400b00        	ssr	a11
40381354:	918080        	srl	a8, a8
40381357:	1989      	s32i.n	a8, a9, 4
40381359:	2a7a      	add.n	a2, a10, a7
4038135b:	f01d      	retw.n
4038135d:	000000        	ill

40381360 <gz_distance>:
40381360:	004136        	entry	a1, 32
40381363:	940b      	addi.n	a9, a4, -1
40381365:	4349f6        	bgeui	a9, 4, 403813ac <gz_distance+0x4c>
40381368:	ffa082        	movi	a8, 255
4038136b:	108980        	and	a8, a9, a8
4038136e:	ff2591        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381371:	898a      	add.n	a8, a9, a8
40381373:	000882        	l8ui	a8, a8, 0
40381376:	418380        	srli	a8, a8, 3
40381379:	449030        	extui	a9, a3, 0, 5
4038137c:	41a530        	srli	a10, a3, 5
4038137f:	a0aa20        	addx4	a10, a10, a2
40381382:	003956        	bnez	a9, 40381389 <gz_distance+0x29>
40381385:	0b0c      	movi.n	a11, 0
40381387:	0ab9      	s32i.n	a11, a10, 0
40381389:	401900        	ssl	a9
4038138c:	a1b800        	sll	a11, a8
4038138f:	0ac8      	l32i.n	a12, a10, 0
40381391:	20bcb0        	or	a11, a12, a11
40381394:	0ab9      	s32i.n	a11, a10, 0
40381396:	cb1c      	movi.n	a11, 28
40381398:	0c39b7        	bltu	a9, a11, 403813a8 <gz_distance+0x48>
4038139b:	0b2c      	movi.n	a11, 32
4038139d:	c09b90        	sub	a9, a11, a9
403813a0:	400900        	ssr	a9
403813a3:	918080        	srl	a8, a8
403813a6:	1a89      	s32i.n	a8, a10, 4
403813a8:	235b      	addi.n	a2, a3, 5
403813aa:	f01d      	retw.n
403813ac:	418190        	srli	a8, a9, 1
403813af:	1148b6        	bltui	a8, 4, 403813c4 <gz_distance+0x64>
403813b2:	180c      	movi.n	a8, 1
403813b4:	3a0c      	movi.n	a10, 3
403813b6:	881b      	addi.n	a8, a8, 1
403813b8:	400800        	ssr	a8
403813bb:	91b090        	srl	a11, a9
403813be:	f43ab7        	bltu	a10, a11, 403813b6 <gz_distance+0x56>
403813c1:	000046        	j	403813c6 <gz_distance+0x66>
403813c4:	180c      	movi.n	a8, 1
403813c6:	400800        	ssr	a8
403813c9:	91a090        	srl	a10, a9
403813cc:	90a8a0        	addx2	a10, a8, a10
403813cf:	ffa0b2        	movi	a11, 255
403813d2:	10aab0        	and	a10, a10, a11
403813d5:	ff0bb1        	l32r	a11, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403813d8:	abaa      	add.n	a10, a11, a10
403813da:	000aa2        	l8ui	a10, a10, 0
403813dd:	41c3a0        	srli	a12, a10, 3
403813e0:	44d030        	extui	a13, a3, 0, 5
403813e3:	41a530        	srli	a10, a3, 5
403813e6:	a0ea20        	addx4	a14, a10, a2
403813e9:	0b0c      	movi.n	a11, 0
403813eb:	001d56        	bnez	a13, 403813f0 <gz_distance+0x90>
403813ee:	0eb9      	s32i.n	a11, a14, 0
403813f0:	401d00        	ssl	a13
403813f3:	a1ac00        	sll	a10, a12
403813f6:	0ef8      	l32i.n	a15, a14, 0
403813f8:	20afa0        	or	a10, a15, a10
403813fb:	0ea9      	s32i.n	a10, a14, 0
403813fd:	cf1c      	movi.n	a15, 28
403813ff:	0a2c      	movi.n	a10, 32
40381401:	0a3df7        	bltu	a13, a15, 4038140f <gz_distance+0xaf>
40381404:	c0dad0        	sub	a13, a10, a13
40381407:	400d00        	ssr	a13
4038140a:	91c0c0        	srl	a12, a12
4038140d:	1ec9      	s32i.n	a12, a14, 4
4038140f:	1c0c      	movi.n	a12, 1
40381411:	401800        	ssl	a8
40381414:	a1cc00        	sll	a12, a12
40381417:	cc0b      	addi.n	a12, a12, -1
40381419:	10c9c0        	and	a12, a9, a12
4038141c:	935b      	addi.n	a9, a3, 5
4038141e:	44e090        	extui	a14, a9, 0, 5
40381421:	41d590        	srli	a13, a9, 5
40381424:	a0dd20        	addx4	a13, a13, a2
40381427:	001e56        	bnez	a14, 4038142c <gz_distance+0xcc>
4038142a:	0db9      	s32i.n	a11, a13, 0
4038142c:	401e00        	ssl	a14
4038142f:	a1bc00        	sll	a11, a12
40381432:	0df8      	l32i.n	a15, a13, 0
40381434:	20bfb0        	or	a11, a15, a11
40381437:	0db9      	s32i.n	a11, a13, 0
40381439:	be8a      	add.n	a11, a14, a8
4038143b:	1f2c      	movi.n	a15, 33
4038143d:	0a3bf7        	bltu	a11, a15, 4038144b <gz_distance+0xeb>
40381440:	c0aae0        	sub	a10, a10, a14
40381443:	400a00        	ssr	a10
40381446:	91a0c0        	srl	a10, a12
40381449:	1da9      	s32i.n	a10, a13, 4
4038144b:	298a      	add.n	a2, a9, a8
4038144d:	f01d      	retw.n
	...

40381450 <gz_block>:
40381450:	00a136        	entry	a1, 80
40381453:	9149      	s32i.n	a4, a1, 36
40381455:	026d      	mov.n	a6, a2
40381457:	490c      	movi.n	a9, 4
40381459:	070c      	movi.n	a7, 0
4038145b:	fda382        	movi	a8, 0x3fd
4038145e:	09ad      	mov.n	a10, a9
40381460:	a09a50        	addx4	a9, a10, a5
40381463:	fcc9b2        	addi	a11, a9, -4
40381466:	0b79      	s32i.n	a7, a11, 0
40381468:	f8c9b2        	addi	a11, a9, -8
4038146b:	0b79      	s32i.n	a7, a11, 0
4038146d:	f4c9b2        	addi	a11, a9, -12
40381470:	0b79      	s32i.n	a7, a11, 0
40381472:	f0c992        	addi	a9, a9, -16
40381475:	0979      	s32i.n	a7, a9, 0
40381477:	9a4b      	addi.n	a9, a10, 4
40381479:	e12a87        	blt	a10, a8, 4038145e <gz_block+0xe>
4038147c:	91a8      	l32i.n	a10, a1, 36
4038147e:	2a88      	l32i.n	a8, a10, 8
40381480:	fee391        	l32r	a9, 4038100c <run+0xfcc> (30000 <corpus-0x3fc70000>)
40381483:	208890        	or	a8, a8, a9
40381486:	2a89      	s32i.n	a8, a10, 8
40381488:	fee041        	l32r	a4, 40381008 <run+0xfc8> (403811a8 <gz_symbol>)
4038148b:	3b5c      	movi.n	a11, 83
4038148d:	258316        	beqz	a3, 403816e9 <gz_block+0x299>
40381490:	fba082        	movi	a8, 251
40381493:	8189      	s32i.n	a8, a1, 32
40381495:	f81c      	movi.n	a8, 31
40381497:	7189      	s32i.n	a8, a1, 28
40381499:	01a182        	movi	a8, 0x101
4038149c:	5189      	s32i.n	a8, a1, 20
4038149e:	280c      	movi.n	a8, 2
403814a0:	4189      	s32i.n	a8, a1, 16
403814a2:	2169      	s32i.n	a6, a1, 8
403814a4:	1159      	s32i.n	a5, a1, 4
403814a6:	3149      	s32i.n	a4, a1, 12
403814a8:	000446        	j	403814bd <gz_block+0x6d>
403814ab:	771b      	addi.n	a7, a7, 1
403814ad:	0008c2        	l8ui	a12, a8, 0
403814b0:	91a8      	l32i.n	a10, a1, 36
403814b2:	0004e0        	callx8	a4
403814b5:	0abd      	mov.n	a11, a10
403814b7:	023737        	bltu	a7, a3, 403814bd <gz_block+0x6d>
403814ba:	008ac6        	j	403816e9 <gz_block+0x299>
403814bd:	972b      	addi.n	a9, a7, 2
403814bf:	867a      	add.n	a8, a6, a7
403814c1:	e6b937        	bgeu	a9, a3, 403814ab <gz_block+0x5b>
403814c4:	000892        	l8ui	a9, a8, 0
403814c7:	81a8      	l32i.n	a10, a1, 32
403814c9:	8299a0        	mull	a9, a9, a10
403814cc:	0208a2        	l8ui	a10, a8, 2
403814cf:	99aa      	add.n	a9, a9, a10
403814d1:	0108a2        	l8ui	a10, a8, 1
403814d4:	71c8      	l32i.n	a12, a1, 28
403814d6:	82aac0        	mull	a10, a10, a12
403814d9:	99aa      	add.n	a9, a9, a10
403814db:	949090        	extui	a9, a9, 0, 10
403814de:	a0a950        	addx4	a10, a9, a5
403814e1:	0a28      	l32i.n	a2, a10, 0
403814e3:	971b      	addi.n	a9, a7, 1
403814e5:	0a99      	s32i.n	a9, a10, 0
403814e7:	fc0216        	beqz	a2, 403814ab <gz_block+0x5b>
403814ea:	a26a      	add.n	a10, a2, a6
403814ec:	aa0b      	addi.n	a10, a10, -1
403814ee:	639930        	minu	a9, a9, a3
403814f1:	c09390        	sub	a9, a3, a9
403814f4:	51c8      	l32i.n	a12, a1, 20
403814f6:	6399c0        	minu	a9, a9, a12
403814f9:	991b      	addi.n	a9, a9, 1
403814fb:	0acd      	mov.n	a12, a10
403814fd:	ffffc6        	j	40381500 <gz_block+0xb0>
40381500:	08dd      	mov.n	a13, a8
40381502:	0c8976        	loop	a9, 40381512 <gz_block+0xc2>
40381505:	000de2        	l8ui	a14, a13, 0
40381508:	000cf2        	l8ui	a15, a12, 0
4038150b:	dd1b      	addi.n	a13, a13, 1
4038150d:	019ef7        	bne	a14, a15, 40381512 <gz_block+0xc2>
40381510:	cc1b      	addi.n	a12, a12, 1
40381512:	c0aca0        	sub	a10, a12, a10
40381515:	4198      	l32i.n	a9, a1, 16
40381517:	0239a7        	bltu	a9, a10, 4038151d <gz_block+0xcd>
4038151a:	ffe346        	j	403814ab <gz_block+0x5b>
4038151d:	02a182        	movi	a8, 0x102
40381520:	61a9      	s32i.n	a10, a1, 24
40381522:	389a87        	bne	a10, a8, 4038155e <gz_block+0x10e>
40381525:	4490b0        	extui	a9, a11, 0, 5
40381528:	4185b0        	srli	a8, a11, 5
4038152b:	91a8      	l32i.n	a10, a1, 36
4038152d:	a088a0        	addx4	a8, a8, a10
40381530:	003956        	bnez	a9, 40381537 <gz_block+0xe7>
40381533:	0a0c      	movi.n	a10, 0
40381535:	08a9      	s32i.n	a10, a8, 0
40381537:	a3a0a2        	movi	a10, 163
4038153a:	401900        	ssl	a9
4038153d:	a1ca00        	sll	a12, a10
40381540:	08d8      	l32i.n	a13, a8, 0
40381542:	20cdc0        	or	a12, a13, a12
40381545:	08c9      	s32i.n	a12, a8, 0
40381547:	9c1c      	movi.n	a12, 25
40381549:	0c39c7        	bltu	a9, a12, 40381559 <gz_block+0x109>
4038154c:	0c2c      	movi.n	a12, 32
4038154e:	c09c90        	sub	a9, a12, a9
40381551:	400900        	ssr	a9
40381554:	9190a0        	srl	a9, a10
40381557:	1899      	s32i.n	a9, a8, 4
40381559:	ab8b      	addi.n	a10, a11, 8
4038155b:	0021c6        	j	403815e6 <gz_block+0x196>
4038155e:	fdca42        	addi	a4, a10, -3
40381561:	0e84f6        	bgeui	a4, 8, 40381573 <gz_block+0x123>
40381564:	fea082        	movi	a8, 254
40381567:	ca8a      	add.n	a12, a10, a8
40381569:	91a8      	l32i.n	a10, a1, 36
4038156b:	3148      	l32i.n	a4, a1, 12
4038156d:	0004e0        	callx8	a4
40381570:	001c86        	j	403815e6 <gz_block+0x196>
40381573:	418140        	srli	a8, a4, 1
40381576:	160c      	movi.n	a6, 1
40381578:	0169      	s32i.n	a6, a1, 0
4038157a:	0c88b6        	bltui	a8, 8, 4038158a <gz_block+0x13a>
4038157d:	661b      	addi.n	a6, a6, 1
4038157f:	400600        	ssr	a6
40381582:	918040        	srl	a8, a4
40381585:	790c      	movi.n	a9, 7
40381587:	f23987        	bltu	a9, a8, 4038157d <gz_block+0x12d>
4038158a:	400600        	ssr	a6
4038158d:	918040        	srl	a8, a4
40381590:	a08680        	addx4	a8, a6, a8
40381593:	5198      	l32i.n	a9, a1, 20
40381595:	c89a      	add.n	a12, a8, a9
40381597:	9158      	l32i.n	a5, a1, 36
40381599:	05ad      	mov.n	a10, a5
4038159b:	3188      	l32i.n	a8, a1, 12
4038159d:	0008e0        	callx8	a8
403815a0:	401600        	ssl	a6
403815a3:	0188      	l32i.n	a8, a1, 0
403815a5:	a1b800        	sll	a11, a8
403815a8:	4490a0        	extui	a9, a10, 0, 5
403815ab:	4185a0        	srli	a8, a10, 5
403815ae:	a08850        	addx4	a8, a8, a5
403815b1:	003956        	bnez	a9, 403815b8 <gz_block+0x168>
403815b4:	0c0c      	movi.n	a12, 0
403815b6:	08c9      	s32i.n	a12, a8, 0
403815b8:	bb0b      	addi.n	a11, a11, -1
403815ba:	10b4b0        	and	a11, a4, a11
403815bd:	401900        	ssl	a9
403815c0:	a1cb00        	sll	a12, a11
403815c3:	08d8      	l32i.n	a13, a8, 0
403815c5:	20cdc0        	or	a12, a13, a12
403815c8:	08c9      	s32i.n	a12, a8, 0
403815ca:	c96a      	add.n	a12, a9, a6
403815cc:	1d2c      	movi.n	a13, 33
403815ce:	0c3cd7        	bltu	a12, a13, 403815de <gz_block+0x18e>
403815d1:	0c2c      	movi.n	a12, 32
403815d3:	c09c90        	sub	a9, a12, a9
403815d6:	400900        	ssr	a9
403815d9:	9190b0        	srl	a9, a11
403815dc:	1899      	s32i.n	a9, a8, 4
403815de:	aa6a      	add.n	a10, a10, a6
403815e0:	2168      	l32i.n	a6, a1, 8
403815e2:	1158      	l32i.n	a5, a1, 4
403815e4:	3148      	l32i.n	a4, a1, 12
403815e6:	c09720        	sub	a9, a7, a2
403815e9:	ffa0f2        	movi	a15, 255
403815ec:	fe86e1        	l32r	a14, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403815ef:	41d5a0        	srli	a13, a10, 5
403815f2:	cc1c      	movi.n	a12, 28
403815f4:	ba5b      	addi.n	a11, a10, 5
403815f6:	4349f6        	bgeui	a9, 4, 4038163d <gz_block+0x1ed>
403815f9:	1089f0        	and	a8, a9, a15
403815fc:	8e8a      	add.n	a8, a14, a8
403815fe:	0008e2        	l8ui	a14, a8, 0
40381601:	4490a0        	extui	a9, a10, 0, 5
40381604:	9188      	l32i.n	a8, a1, 36
40381606:	a08d80        	addx4	a8, a13, a8
40381609:	003956        	bnez	a9, 40381610 <gz_block+0x1c0>
4038160c:	0a0c      	movi.n	a10, 0
4038160e:	08a9      	s32i.n	a10, a8, 0
40381610:	41a3e0        	srli	a10, a14, 3
40381613:	401900        	ssl	a9
40381616:	a1da00        	sll	a13, a10
40381619:	08e8      	l32i.n	a14, a8, 0
4038161b:	20ded0        	or	a13, a14, a13
4038161e:	08d9      	s32i.n	a13, a8, 0
40381620:	0c39c7        	bltu	a9, a12, 40381630 <gz_block+0x1e0>
40381623:	0c2c      	movi.n	a12, 32
40381625:	c09c90        	sub	a9, a12, a9
40381628:	400900        	ssr	a9
4038162b:	9190a0        	srl	a9, a10
4038162e:	1899      	s32i.n	a9, a8, 4
40381630:	6188      	l32i.n	a8, a1, 24
40381632:	778a      	add.n	a7, a7, a8
40381634:	02b737        	bgeu	a7, a3, 4038163a <gz_block+0x1ea>
40381637:	ffa086        	j	403814bd <gz_block+0x6d>
4038163a:	002ac6        	j	403816e9 <gz_block+0x299>
4038163d:	418190        	srli	a8, a9, 1
40381640:	1148b6        	bltui	a8, 4, 40381655 <gz_block+0x205>
40381643:	180c      	movi.n	a8, 1
40381645:	881b      	addi.n	a8, a8, 1
40381647:	400800        	ssr	a8
4038164a:	916090        	srl	a6, a9
4038164d:	340c      	movi.n	a4, 3
4038164f:	f23467        	bltu	a4, a6, 40381645 <gz_block+0x1f5>
40381652:	000046        	j	40381657 <gz_block+0x207>
40381655:	180c      	movi.n	a8, 1
40381657:	400800        	ssr	a8
4038165a:	916090        	srl	a6, a9
4038165d:	906860        	addx2	a6, a8, a6
40381660:	10f6f0        	and	a15, a6, a15
40381663:	eefa      	add.n	a14, a14, a15
40381665:	000ef2        	l8ui	a15, a14, 0
40381668:	44e0a0        	extui	a14, a10, 0, 5
4038166b:	91a8      	l32i.n	a10, a1, 36
4038166d:	a0ada0        	addx4	a10, a13, a10
40381670:	003e56        	bnez	a14, 40381677 <gz_block+0x227>
40381673:	0d0c      	movi.n	a13, 0
40381675:	0ad9      	s32i.n	a13, a10, 0
40381677:	41d3f0        	srli	a13, a15, 3
4038167a:	401e00        	ssl	a14
4038167d:	a1fd00        	sll	a15, a13
40381680:	0a68      	l32i.n	a6, a10, 0
40381682:	20f6f0        	or	a15, a6, a15
40381685:	0af9      	s32i.n	a15, a10, 0
40381687:	0c3ec7        	bltu	a14, a12, 40381697 <gz_block+0x247>
4038168a:	0c2c      	movi.n	a12, 32
4038168c:	c0cce0        	sub	a12, a12, a14
4038168f:	400c00        	ssr	a12
40381692:	91c0d0        	srl	a12, a13
40381695:	1ac9      	s32i.n	a12, a10, 4
40381697:	1a0c      	movi.n	a10, 1
40381699:	401800        	ssl	a8
4038169c:	a1da00        	sll	a13, a10
4038169f:	44c0b0        	extui	a12, a11, 0, 5
403816a2:	41a5b0        	srli	a10, a11, 5
403816a5:	91e8      	l32i.n	a14, a1, 36
403816a7:	a0aae0        	addx4	a10, a10, a14
403816aa:	2168      	l32i.n	a6, a1, 8
403816ac:	1158      	l32i.n	a5, a1, 4
403816ae:	3148      	l32i.n	a4, a1, 12
403816b0:	003c56        	bnez	a12, 403816b7 <gz_block+0x267>
403816b3:	0e0c      	movi.n	a14, 0
403816b5:	0ae9      	s32i.n	a14, a10, 0
403816b7:	dd0b      	addi.n	a13, a13, -1
403816b9:	1099d0        	and	a9, a9, a13
403816bc:	401c00        	ssl	a12
403816bf:	a1d900        	sll	a13, a9
403816c2:	0ae8      	l32i.n	a14, a10, 0
403816c4:	20ded0        	or	a13, a14, a13
403816c7:	0ad9      	s32i.n	a13, a10, 0
403816c9:	dc8a      	add.n	a13, a12, a8
403816cb:	1e2c      	movi.n	a14, 33
403816cd:	0c3de7        	bltu	a13, a14, 403816dd <gz_block+0x28d>
403816d0:	0d2c      	movi.n	a13, 32
403816d2:	c0cdc0        	sub	a12, a13, a12
403816d5:	400c00        	ssr	a12
403816d8:	919090        	srl	a9, a9
403816db:	1a99      	s32i.n	a9, a10, 4
403816dd:	bb8a      	add.n	a11, a11, a8
403816df:	6188      	l32i.n	a8, a1, 24
403816e1:	778a      	add.n	a7, a7, a8
403816e3:	02b737        	bgeu	a7, a3, 403816e9 <gz_block+0x299>
403816e6:	ff74c6        	j	403814bd <gz_block+0x6d>
403816e9:	00a1c2        	movi	a12, 0x100
403816ec:	91a8      	l32i.n	a10, a1, 36
403816ee:	0004e0        	callx8	a4
403816f1:	0a2d      	mov.n	a2, a10
403816f3:	f01d      	retw.n
403816f5:	000000        	ill

403816f8 <gz_encode>:
403816f8:	006136        	entry	a1, 48
403816fb:	fe4581        	l32r	a8, 40381010 <run+0xfd0> (1000 <corpus-0x3fc9f000>)
403816fe:	03b837        	bgeu	a8, a3, 40381705 <gz_encode+0xd>
40381701:	020c      	movi.n	a2, 0
40381703:	f01d      	retw.n
40381705:	080c      	movi.n	a8, 0
40381707:	2189      	s32i.n	a8, a1, 8
40381709:	1489      	s32i.n	a8, a4, 4
4038170b:	fe4281        	l32r	a8, 40381014 <run+0xfd4> (88b1f <corpus-0x3fc174e1>)
4038170e:	0489      	s32i.n	a8, a4, 0
40381710:	fe4281        	l32r	a8, 40381018 <run+0xfd8> (ff00 <corpus-0x3fc90100>)
40381713:	2489      	s32i.n	a8, a4, 8
40381715:	fe4181        	l32r	a8, 4038101c <run+0xfdc> (40381450 <gz_block>)
40381718:	02ad      	mov.n	a10, a2
4038171a:	03bd      	mov.n	a11, a3
4038171c:	04cd      	mov.n	a12, a4
4038171e:	05dd      	mov.n	a13, a5
40381720:	0008e0        	callx8	a8
40381723:	7a7b      	addi.n	a7, a10, 7
40381725:	881c      	movi.n	a8, 24
40381727:	106780        	and	a6, a7, a8
4038172a:	887c      	movi.n	a8, -8
4038172c:	1189      	s32i.n	a8, a1, 4
4038172e:	418570        	srli	a8, a7, 5
40381731:	0189      	s32i.n	a8, a1, 0
40381733:	fe3b81        	l32r	a8, 40381020 <run+0xfe0> (40381034 <gz_crc>)
40381736:	02ad      	mov.n	a10, a2
40381738:	03bd      	mov.n	a11, a3
4038173a:	05cd      	mov.n	a12, a5
4038173c:	2158      	l32i.n	a5, a1, 8
4038173e:	0008e0        	callx8	a8
40381741:	f4c0a0        	extui	a12, a10, 0, 16
40381744:	0188      	l32i.n	a8, a1, 0
40381746:	a0d840        	addx4	a13, a8, a4
40381749:	001656        	bnez	a6, 4038174e <gz_encode+0x56>
4038174c:	0d59      	s32i.n	a5, a13, 0
4038174e:	1188      	l32i.n	a8, a1, 4
40381750:	108780        	and	a8, a7, a8
40381753:	401600        	ssl	a6
40381756:	a19c00        	sll	a9, a12
40381759:	0db8      	l32i.n	a11, a13, 0
4038175b:	209b90        	or	a9, a11, a9
4038175e:	0d99      	s32i.n	a9, a13, 0
40381760:	191c      	movi.n	a9, 17
40381762:	0b2c      	movi.n	a11, 32
40381764:	0a3697        	bltu	a6, a9, 40381772 <gz_encode+0x7a>
40381767:	c0eb60        	sub	a14, a11, a6
4038176a:	400e00        	ssr	a14
4038176d:	91c0c0        	srl	a12, a12
40381770:	1dc9      	s32i.n	a12, a13, 4
40381772:	0c1c      	movi.n	a12, 16
40381774:	400c00        	ssr	a12
40381777:	91a0a0        	srl	a10, a10
4038177a:	10c8d2        	addi	a13, a8, 16
4038177d:	44c0d0        	extui	a12, a13, 0, 5
40381780:	41d5d0        	srli	a13, a13, 5
40381783:	a0dd40        	addx4	a13, a13, a4
40381786:	001c56        	bnez	a12, 4038178b <gz_encode+0x93>
40381789:	0d59      	s32i.n	a5, a13, 0
4038178b:	401c00        	ssl	a12
4038178e:	a1ea00        	sll	a14, a10
40381791:	0df8      	l32i.n	a15, a13, 0
40381793:	20efe0        	or	a14, a15, a14
40381796:	0de9      	s32i.n	a14, a13, 0
40381798:	0a3c97        	bltu	a12, a9, 403817a6 <gz_encode+0xae>
4038179b:	c0cbc0        	sub	a12, a11, a12
4038179e:	400c00        	ssr	a12
403817a1:	91a0a0        	srl	a10, a10
403817a4:	1da9      	s32i.n	a10, a13, 4
403817a6:	20c8c2        	addi	a12, a8, 32
403817a9:	44a0c0        	extui	a10, a12, 0, 5
403817ac:	41c5c0        	srli	a12, a12, 5
403817af:	a0cc40        	addx4	a12, a12, a4
403817b2:	001a56        	bnez	a10, 403817b7 <gz_encode+0xbf>
403817b5:	0c59      	s32i.n	a5, a12, 0
403817b7:	401a00        	ssl	a10
403817ba:	a1d300        	sll	a13, a3
403817bd:	0ce8      	l32i.n	a14, a12, 0
403817bf:	20ded0        	or	a13, a14, a13
403817c2:	0cd9      	s32i.n	a13, a12, 0
403817c4:	0a3a97        	bltu	a10, a9, 403817d2 <gz_encode+0xda>
403817c7:	c0aba0        	sub	a10, a11, a10
403817ca:	400a00        	ssr	a10
403817cd:	91a030        	srl	a10, a3
403817d0:	1ca9      	s32i.n	a10, a12, 4
403817d2:	30c8b2        	addi	a11, a8, 48
403817d5:	44a0b0        	extui	a10, a11, 0, 5
403817d8:	41b5b0        	srli	a11, a11, 5
403817db:	a0bb40        	addx4	a11, a11, a4
403817de:	001a56        	bnez	a10, 403817e3 <gz_encode+0xeb>
403817e1:	0b59      	s32i.n	a5, a11, 0
403817e3:	013a97        	bltu	a10, a9, 403817e8 <gz_encode+0xf0>
403817e6:	1b59      	s32i.n	a5, a11, 4
403817e8:	40c882        	addi	a8, a8, 64
403817eb:	412380        	srli	a2, a8, 3
403817ee:	f01d      	retw.n

403817f0 <gz_unpack>:
403817f0:	008136        	entry	a1, 64
403817f3:	485c      	movi.n	a8, 84
403817f5:	4139      	s32i.n	a3, a1, 16
403817f7:	02b387        	bgeu	a3, a8, 403817fd <gz_unpack+0xd>
403817fa:	008086        	j	40381a00 <gz_unpack+0x210>
403817fd:	090c      	movi.n	a9, 0
403817ff:	385c      	movi.n	a8, 83
40381801:	fe0861        	l32r	a6, 40381024 <run+0xfe4> (3fca4180 <corpus+0x4180>)
40381804:	1da132        	movi	a3, 0x11d
40381807:	2169      	s32i.n	a6, a1, 8
40381809:	3139      	s32i.n	a3, a1, 12
4038180b:	fe07c1        	l32r	a12, 40381028 <run+0xfe8> (1fffffff <corpus-0x1fca0001>)
4038180e:	0001c6        	j	40381819 <gz_unpack+0x29>
40381811:	41a8      	l32i.n	a10, a1, 16
40381813:	0238a7        	bltu	a8, a10, 40381819 <gz_unpack+0x29>
40381816:	007986        	j	40381a00 <gz_unpack+0x210>
40381819:	41a380        	srli	a10, a8, 3
4038181c:	a2aa      	add.n	a10, a2, a10
4038181e:	001aa2        	l16ui	a10, a10, 0
40381821:	24b080        	extui	a11, a8, 0, 3
40381824:	400b00        	ssr	a11
40381827:	91a0a0        	srl	a10, a10
4038182a:	84a0a0        	extui	a10, a10, 0, 9
4038182d:	90aa60        	addx2	a10, a10, a6
40381830:	001aa2        	l16ui	a10, a10, 0
40381833:	41bca0        	srli	a11, a10, 12
40381836:	88ba      	add.n	a8, a8, a11
40381838:	84f0a0        	extui	a15, a10, 0, 9
4038183b:	02ff66        	bnei	a15, 0x100, 40381841 <gz_unpack+0x51>
4038183e:	007086        	j	40381a04 <gz_unpack+0x214>
40381841:	02b3f7        	bgeu	a3, a15, 40381847 <gz_unpack+0x57>
40381844:	006e06        	j	40381a00 <gz_unpack+0x210>
40381847:	ffa0e2        	movi	a14, 255
4038184a:	193ef7        	bltu	a14, a15, 40381867 <gz_unpack+0x77>
4038184d:	023957        	bltu	a9, a5, 40381853 <gz_unpack+0x63>
40381850:	006b06        	j	40381a00 <gz_unpack+0x210>
40381853:	10a9c0        	and	a10, a9, a12
40381856:	d4aa      	add.n	a13, a4, a10
40381858:	14a090        	extui	a10, a9, 0, 2
4038185b:	003a56        	bnez	a10, 40381862 <gz_unpack+0x72>
4038185e:	0a0c      	movi.n	a10, 0
40381860:	0da9      	s32i.n	a10, a13, 0
40381862:	004df2        	s8i	a15, a13, 0
40381865:	991b      	addi.n	a9, a9, 1
40381867:	01a1a2        	movi	a10, 0x101
4038186a:	a33fa7        	bltu	a15, a10, 40381811 <gz_unpack+0x21>
4038186d:	ffae72        	movi	a7, 0xfffffeff
40381870:	021f37        	beq	a15, a3, 40381876 <gz_unpack+0x86>
40381873:	002c86        	j	40381929 <gz_unpack+0x139>
40381876:	02a1d2        	movi	a13, 0x102
40381879:	f7aea2        	movi	a10, 0xfffffef7
4038187c:	afaa      	add.n	a10, a15, a10
4038187e:	4b1c      	movi.n	a11, 20
40381880:	08bab7        	bgeu	a10, a11, 4038188c <gz_unpack+0x9c>
40381883:	af7a      	add.n	a10, a15, a7
40381885:	41a2a0        	srli	a10, a10, 2
40381888:	8a8a      	add.n	a8, a10, a8
4038188a:	880b      	addi.n	a8, a8, -1
4038188c:	44a080        	extui	a10, a8, 0, 5
4038188f:	41b580        	srli	a11, a8, 5
40381892:	a07b20        	addx4	a7, a11, a2
40381895:	07b8      	l32i.n	a11, a7, 0
40381897:	400a00        	ssr	a10
4038189a:	91f0b0        	srl	a15, a11
4038189d:	cb1c      	movi.n	a11, 28
4038189f:	0f3ab7        	bltu	a10, a11, 403818b2 <gz_unpack+0xc2>
403818a2:	0b2c      	movi.n	a11, 32
403818a4:	c0aba0        	sub	a10, a11, a10
403818a7:	17b8      	l32i.n	a11, a7, 4
403818a9:	401a00        	ssl	a10
403818ac:	a1ab00        	sll	a10, a11
403818af:	20ffa0        	or	a15, a15, a10
403818b2:	44a0f0        	extui	a10, a15, 0, 5
403818b5:	10aae0        	and	a10, a10, a14
403818b8:	fdd3b1        	l32r	a11, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403818bb:	abaa      	add.n	a10, a11, a10
403818bd:	000aa2        	l8ui	a10, a10, 0
403818c0:	41f3a0        	srli	a15, a10, 3
403818c3:	da1c      	movi.n	a10, 29
403818c5:	02baf7        	bgeu	a10, a15, 403818cb <gz_unpack+0xdb>
403818c8:	004d06        	j	40381a00 <gz_unpack+0x210>
403818cb:	885b      	addi.n	a8, a8, 5
403818cd:	734fb6        	bltui	a15, 4, 40381944 <gz_unpack+0x154>
403818d0:	053d      	mov.n	a3, a5
403818d2:	41a1f0        	srli	a10, a15, 1
403818d5:	ea0b      	addi.n	a14, a10, -1
403818d7:	04a0f0        	extui	a10, a15, 0, 1
403818da:	aa2b      	addi.n	a10, a10, 2
403818dc:	401e00        	ssl	a14
403818df:	a1fa00        	sll	a15, a10
403818e2:	41a580        	srli	a10, a8, 5
403818e5:	a0aa20        	addx4	a10, a10, a2
403818e8:	0a78      	l32i.n	a7, a10, 0
403818ea:	44b080        	extui	a11, a8, 0, 5
403818ed:	400b00        	ssr	a11
403818f0:	917070        	srl	a7, a7
403818f3:	6bea      	add.n	a6, a11, a14
403818f5:	152c      	movi.n	a5, 33
403818f7:	0f3657        	bltu	a6, a5, 4038190a <gz_unpack+0x11a>
403818fa:	062c      	movi.n	a6, 32
403818fc:	c0b6b0        	sub	a11, a6, a11
403818ff:	1aa8      	l32i.n	a10, a10, 4
40381901:	401b00        	ssl	a11
40381904:	a1aa00        	sll	a10, a10
40381907:	2077a0        	or	a7, a7, a10
4038190a:	035d      	mov.n	a5, a3
4038190c:	2168      	l32i.n	a6, a1, 8
4038190e:	88ea      	add.n	a8, a8, a14
40381910:	1a0c      	movi.n	a10, 1
40381912:	401e00        	ssl	a14
40381915:	a1aa00        	sll	a10, a10
40381918:	aa0b      	addi.n	a10, a10, -1
4038191a:	10a7a0        	and	a10, a7, a10
4038191d:	afaa      	add.n	a10, a15, a10
4038191f:	ea1b      	addi.n	a14, a10, 1
40381921:	3138      	l32i.n	a3, a1, 12
40381923:	25b9e7        	bgeu	a9, a14, 4038194c <gz_unpack+0x15c>
40381926:	003586        	j	40381a00 <gz_unpack+0x210>
40381929:	09a1a2        	movi	a10, 0x109
4038192c:	69bfa7        	bgeu	a15, a10, 40381999 <gz_unpack+0x1a9>
4038192f:	02afa2        	movi	a10, -254
40381932:	dfaa      	add.n	a13, a15, a10
40381934:	f7aea2        	movi	a10, 0xfffffef7
40381937:	afaa      	add.n	a10, a15, a10
40381939:	4b1c      	movi.n	a11, 20
4038193b:	023ab7        	bltu	a10, a11, 40381941 <gz_unpack+0x151>
4038193e:	ffd286        	j	4038188c <gz_unpack+0x9c>
40381941:	ffcf86        	j	40381883 <gz_unpack+0x93>
40381944:	ef1b      	addi.n	a14, a15, 1
40381946:	02b9e7        	bgeu	a9, a14, 4038194c <gz_unpack+0x15c>
40381949:	002cc6        	j	40381a00 <gz_unpack+0x210>
4038194c:	c0a590        	sub	a10, a5, a9
4038194f:	02bad7        	bgeu	a10, a13, 40381955 <gz_unpack+0x165>
40381952:	002a86        	j	40381a00 <gz_unpack+0x210>
40381955:	00cd56        	bnez	a13, 40381965 <gz_unpack+0x175>
40381958:	ffad46        	j	40381811 <gz_unpack+0x21>
4038195b:	004fa2        	s8i	a10, a15, 0
4038195e:	dd0b      	addi.n	a13, a13, -1
40381960:	991b      	addi.n	a9, a9, 1
40381962:	eabd16        	beqz	a13, 40381811 <gz_unpack+0x21>
40381965:	10a9c0        	and	a10, a9, a12
40381968:	f4aa      	add.n	a15, a4, a10
4038196a:	c0a9e0        	sub	a10, a9, a14
4038196d:	74aa      	add.n	a7, a4, a10
4038196f:	0007a2        	l8ui	a10, a7, 0
40381972:	14b090        	extui	a11, a9, 0, 2
40381975:	fe2b56        	bnez	a11, 4038195b <gz_unpack+0x16b>
40381978:	0fa9      	s32i.n	a10, a15, 0
4038197a:	4b0c      	movi.n	a11, 4
4038197c:	dbbbd7        	bgeu	a11, a13, 4038195b <gz_unpack+0x16b>
4038197f:	0107a2        	l8ui	a10, a7, 1
40381982:	014fa2        	s8i	a10, a15, 1
40381985:	0207a2        	l8ui	a10, a7, 2
40381988:	024fa2        	s8i	a10, a15, 2
4038198b:	0307a2        	l8ui	a10, a7, 3
4038198e:	034fa2        	s8i	a10, a15, 3
40381991:	fccdd2        	addi	a13, a13, -4
40381994:	994b      	addi.n	a9, a9, 4
40381996:	fff2c6        	j	40381965 <gz_unpack+0x175>
40381999:	1159      	s32i.n	a5, a1, 4
4038199b:	af7a      	add.n	a10, a15, a7
4038199d:	41b2a0        	srli	a11, a10, 2
403819a0:	db0b      	addi.n	a13, a11, -1
403819a2:	14a0a0        	extui	a10, a10, 0, 2
403819a5:	aa4b      	addi.n	a10, a10, 4
403819a7:	401d00        	ssl	a13
403819aa:	a1aa00        	sll	a10, a10
403819ad:	01a9      	s32i.n	a10, a1, 0
403819af:	41a580        	srli	a10, a8, 5
403819b2:	a0aa20        	addx4	a10, a10, a2
403819b5:	0a68      	l32i.n	a6, a10, 0
403819b7:	44b080        	extui	a11, a8, 0, 5
403819ba:	400b00        	ssr	a11
403819bd:	916060        	srl	a6, a6
403819c0:	3bda      	add.n	a3, a11, a13
403819c2:	152c      	movi.n	a5, 33
403819c4:	0f3357        	bltu	a3, a5, 403819d7 <gz_unpack+0x1e7>
403819c7:	052c      	movi.n	a5, 32
403819c9:	c0b5b0        	sub	a11, a5, a11
403819cc:	1aa8      	l32i.n	a10, a10, 4
403819ce:	401b00        	ssl	a11
403819d1:	a1aa00        	sll	a10, a10
403819d4:	2066a0        	or	a6, a6, a10
403819d7:	1a0c      	movi.n	a10, 1
403819d9:	401d00        	ssl	a13
403819dc:	a1aa00        	sll	a10, a10
403819df:	aa0b      	addi.n	a10, a10, -1
403819e1:	10a6a0        	and	a10, a6, a10
403819e4:	01b8      	l32i.n	a11, a1, 0
403819e6:	abaa      	add.n	a10, a11, a10
403819e8:	da3b      	addi.n	a13, a10, 3
403819ea:	1158      	l32i.n	a5, a1, 4
403819ec:	2168      	l32i.n	a6, a1, 8
403819ee:	3138      	l32i.n	a3, a1, 12
403819f0:	f7aea2        	movi	a10, 0xfffffef7
403819f3:	afaa      	add.n	a10, a15, a10
403819f5:	4b1c      	movi.n	a11, 20
403819f7:	02bab7        	bgeu	a10, a11, 403819fd <gz_unpack+0x20d>
403819fa:	ffa146        	j	40381883 <gz_unpack+0x93>
403819fd:	ffa2c6        	j	4038188c <gz_unpack+0x9c>
40381a00:	020c      	movi.n	a2, 0
40381a02:	f01d      	retw.n
40381a04:	0b0c      	movi.n	a11, 0
40381a06:	1a0c      	movi.n	a10, 1
40381a08:	0acd      	mov.n	a12, a10
40381a0a:	011957        	beq	a9, a5, 40381a0f <gz_unpack+0x21f>
40381a0d:	0bcd      	mov.n	a12, a11
40381a0f:	4198      	l32i.n	a9, a1, 16
40381a11:	419390        	srli	a9, a9, 3
40381a14:	887b      	addi.n	a8, a8, 7
40381a16:	418380        	srli	a8, a8, 3
40381a19:	011897        	beq	a8, a9, 40381a1e <gz_unpack+0x22e>
40381a1c:	0bad      	mov.n	a10, a11
40381a1e:	102ca0        	and	a2, a12, a10
40381a21:	f01d      	retw.n
	...

40381a24 <gz_decode>:
40381a24:	004136        	entry	a1, 32
40381a27:	ecc382        	addi	a8, a3, -20
40381a2a:	fd8091        	l32r	a9, 4038102c <run+0xfec> (1fec <corpus-0x3fc9e014>)
40381a2d:	02b987        	bgeu	a9, a8, 40381a33 <gz_decode+0xf>
40381a30:	002486        	j	40381ac6 <gz_decode+0xa2>
40381a33:	2288      	l32i.n	a8, a2, 8
40381a35:	091c      	movi.n	a9, 16
40381a37:	400900        	ssr	a9
40381a3a:	918080        	srl	a8, a8
40381a3d:	0298      	l32i.n	a9, a2, 0
40381a3f:	fd75a1        	l32r	a10, 40381014 <run+0xfd4> (88b1f <corpus-0x3fc174e1>)
40381a42:	0219a7        	beq	a9, a10, 40381a48 <gz_decode+0x24>
40381a45:	001f46        	j	40381ac6 <gz_decode+0xa2>
40381a48:	248080        	extui	a8, a8, 0, 3
40381a4b:	773866        	bnei	a8, 3, 40381ac6 <gz_decode+0xa2>
40381a4e:	086c      	movi.n	a8, -32
40381a50:	b08380        	addx8	a8, a3, a8
40381a53:	449080        	extui	a9, a8, 0, 5
40381a56:	418580        	srli	a8, a8, 5
40381a59:	a0a820        	addx4	a10, a8, a2
40381a5c:	0a88      	l32i.n	a8, a10, 0
40381a5e:	400900        	ssr	a9
40381a61:	918080        	srl	a8, a8
40381a64:	c0afb2        	movi	a11, -64
40381a67:	b063b0        	addx8	a6, a3, a11
40381a6a:	131c      	movi.n	a3, 17
40381a6c:	0f3937        	bltu	a9, a3, 40381a7f <gz_decode+0x5b>
40381a6f:	0b2c      	movi.n	a11, 32
40381a71:	c09b90        	sub	a9, a11, a9
40381a74:	1aa8      	l32i.n	a10, a10, 4
40381a76:	401900        	ssl	a9
40381a79:	a19a00        	sll	a9, a10
40381a7c:	208890        	or	a8, a8, a9
40381a7f:	30c692        	addi	a9, a6, 48
40381a82:	41a590        	srli	a10, a9, 5
40381a85:	a0aa20        	addx4	a10, a10, a2
40381a88:	0ac8      	l32i.n	a12, a10, 0
40381a8a:	44b090        	extui	a11, a9, 0, 5
40381a8d:	400b00        	ssr	a11
40381a90:	9190c0        	srl	a9, a12
40381a93:	f47080        	extui	a7, a8, 0, 16
40381a96:	0f3b37        	bltu	a11, a3, 40381aa9 <gz_decode+0x85>
40381a99:	082c      	movi.n	a8, 32
40381a9b:	c088b0        	sub	a8, a8, a11
40381a9e:	1aa8      	l32i.n	a10, a10, 4
40381aa0:	401800        	ssl	a8
40381aa3:	a18a00        	sll	a8, a10
40381aa6:	209980        	or	a9, a9, a8
40381aa9:	fd5981        	l32r	a8, 40381010 <run+0xfd0> (1000 <corpus-0x3fc9f000>)
40381aac:	163877        	bltu	a8, a7, 40381ac6 <gz_decode+0xa2>
40381aaf:	f48090        	extui	a8, a9, 0, 16
40381ab2:	010856        	bnez	a8, 40381ac6 <gz_decode+0xa2>
40381ab5:	fd5e81        	l32r	a8, 40381030 <run+0xff0> (403817f0 <gz_unpack>)
40381ab8:	02ad      	mov.n	a10, a2
40381aba:	06bd      	mov.n	a11, a6
40381abc:	04cd      	mov.n	a12, a4
40381abe:	07dd      	mov.n	a13, a7
40381ac0:	0008e0        	callx8	a8
40381ac3:	003a56        	bnez	a10, 40381aca <gz_decode+0xa6>
40381ac6:	020c      	movi.n	a2, 0
40381ac8:	f01d      	retw.n
40381aca:	418560        	srli	a8, a6, 5
40381acd:	a0a820        	addx4	a10, a8, a2
40381ad0:	0a88      	l32i.n	a8, a10, 0
40381ad2:	44b060        	extui	a11, a6, 0, 5
40381ad5:	400b00        	ssr	a11
40381ad8:	919080        	srl	a9, a8
40381adb:	082c      	movi.n	a8, 32
40381add:	0d3b37        	bltu	a11, a3, 40381aee <gz_decode+0xca>
40381ae0:	c0b8b0        	sub	a11, a8, a11
40381ae3:	1aa8      	l32i.n	a10, a10, 4
40381ae5:	401b00        	ssl	a11
40381ae8:	a1aa00        	sll	a10, a10
40381aeb:	2099a0        	or	a9, a9, a10
40381aee:	10c6b2        	addi	a11, a6, 16
40381af1:	41a5b0        	srli	a10, a11, 5
40381af4:	a0aa20        	addx4	a10, a10, a2
40381af7:	0ac8      	l32i.n	a12, a10, 0
40381af9:	44b0b0        	extui	a11, a11, 0, 5
40381afc:	400b00        	ssr	a11
40381aff:	9120c0        	srl	a2, a12
40381b02:	f46090        	extui	a6, a9, 0, 16
40381b05:	0d3b37        	bltu	a11, a3, 40381b16 <gz_decode+0xf2>
40381b08:	c088b0        	sub	a8, a8, a11
40381b0b:	1a98      	l32i.n	a9, a10, 4
40381b0d:	401800        	ssl	a8
40381b10:	a18900        	sll	a8, a9
40381b13:	202280        	or	a2, a2, a8
40381b16:	fd4281        	l32r	a8, 40381020 <run+0xfe0> (40381034 <gz_crc>)
40381b19:	04ad      	mov.n	a10, a4
40381b1b:	07bd      	mov.n	a11, a7
40381b1d:	05cd      	mov.n	a12, a5
40381b1f:	0008e0        	callx8	a8
40381b22:	f48020        	extui	a8, a2, 0, 16
40381b25:	118800        	slli	a8, a8, 16
40381b28:	208680        	or	a8, a6, a8
40381b2b:	031a87        	beq	a10, a8, 40381b32 <gz_decode+0x10e>
40381b2e:	020c      	movi.n	a2, 0
40381b30:	f01d      	retw.n
40381b32:	120c      	movi.n	a2, 1
40381b34:	f01d      	retw.n
	...

40381b38 <gz_byte>:
40381b38:	004136        	entry	a1, 32
40381b3b:	823a      	add.n	a8, a2, a3
40381b3d:	000822        	l8ui	a2, a8, 0
40381b40:	f01d      	retw.n
	...

40381b44 <gz_put>:
40381b44:	004136        	entry	a1, 32
40381b47:	449030        	extui	a9, a3, 0, 5
40381b4a:	418530        	srli	a8, a3, 5
40381b4d:	a08820        	addx4	a8, a8, a2
40381b50:	003956        	bnez	a9, 40381b57 <gz_put+0x13>
40381b53:	0a0c      	movi.n	a10, 0
40381b55:	08a9      	s32i.n	a10, a8, 0
40381b57:	401900        	ssl	a9
40381b5a:	a1a400        	sll	a10, a4
40381b5d:	08b8      	l32i.n	a11, a8, 0
40381b5f:	20aba0        	or	a10, a11, a10
40381b62:	08a9      	s32i.n	a10, a8, 0
40381b64:	a95a      	add.n	a10, a9, a5
40381b66:	1b2c      	movi.n	a11, 33
40381b68:	0c3ab7        	bltu	a10, a11, 40381b78 <gz_put+0x34>
40381b6b:	0a2c      	movi.n	a10, 32
40381b6d:	c09a90        	sub	a9, a10, a9
40381b70:	400900        	ssr	a9
40381b73:	919040        	srl	a9, a4
40381b76:	1899      	s32i.n	a9, a8, 4
40381b78:	235a      	add.n	a2, a3, a5
40381b7a:	f01d      	retw.n

40381b7c <gz_match>:
40381b7c:	004136        	entry	a1, 32
40381b7f:	25b357        	bgeu	a3, a5, 40381ba8 <gz_match+0x2c>
40381b82:	924a      	add.n	a9, a2, a4
40381b84:	a23a      	add.n	a10, a2, a3
40381b86:	180c      	movi.n	a8, 1
40381b88:	01a1b2        	movi	a11, 0x101
40381b8b:	082d      	mov.n	a2, a8
40381b8d:	820b      	addi.n	a8, a2, -1
40381b8f:	c98a      	add.n	a12, a9, a8
40381b91:	000cc2        	l8ui	a12, a12, 0
40381b94:	da8a      	add.n	a13, a10, a8
40381b96:	000dd2        	l8ui	a13, a13, 0
40381b99:	0f9dc7        	bne	a13, a12, 40381bac <gz_match+0x30>
40381b9c:	063b27        	bltu	a11, a2, 40381ba6 <gz_match+0x2a>
40381b9f:	c32a      	add.n	a12, a3, a2
40381ba1:	821b      	addi.n	a8, a2, 1
40381ba3:	e43c57        	bltu	a12, a5, 40381b8b <gz_match+0xf>
40381ba6:	f01d      	retw.n
40381ba8:	020c      	movi.n	a2, 0
40381baa:	f01d      	retw.n
40381bac:	082d      	mov.n	a2, a8
40381bae:	f01d      	retw.n

40381bb0 <gz_get>:
40381bb0:	004136        	entry	a1, 32
40381bb3:	418530        	srli	a8, a3, 5
40381bb6:	a09820        	addx4	a9, a8, a2
40381bb9:	0988      	l32i.n	a8, a9, 0
40381bbb:	44a030        	extui	a10, a3, 0, 5
40381bbe:	400a00        	ssr	a10
40381bc1:	918080        	srl	a8, a8
40381bc4:	ba4a      	add.n	a11, a10, a4
40381bc6:	1c2c      	movi.n	a12, 33
40381bc8:	0f3bc7        	bltu	a11, a12, 40381bdb <gz_get+0x2b>
40381bcb:	0b2c      	movi.n	a11, 32
40381bcd:	c0aba0        	sub	a10, a11, a10
40381bd0:	1998      	l32i.n	a9, a9, 4
40381bd2:	401a00        	ssl	a10
40381bd5:	a19900        	sll	a9, a9
40381bd8:	208890        	or	a8, a8, a9
40381bdb:	190c      	movi.n	a9, 1
40381bdd:	401400        	ssl	a4
40381be0:	a19900        	sll	a9, a9
40381be3:	990b      	addi.n	a9, a9, -1
40381be5:	102890        	and	a2, a8, a9
40381be8:	f01d      	retw.n
	...

40381bec <gz_read_length>:
40381bec:	004136        	entry	a1, 32
40381bef:	1da182        	movi	a8, 0x11d
40381bf2:	049487        	bne	a4, a8, 40381bfa <gz_read_length+0xe>
40381bf5:	02a122        	movi	a2, 0x102
40381bf8:	f01d      	retw.n
40381bfa:	09a182        	movi	a8, 0x109
40381bfd:	06b487        	bgeu	a4, a8, 40381c07 <gz_read_length+0x1b>
40381c00:	02af82        	movi	a8, -254
40381c03:	248a      	add.n	a2, a4, a8
40381c05:	f01d      	retw.n
40381c07:	ffae82        	movi	a8, 0xfffffeff
40381c0a:	948a      	add.n	a9, a4, a8
40381c0c:	418290        	srli	a8, a9, 2
40381c0f:	880b      	addi.n	a8, a8, -1
40381c11:	149090        	extui	a9, a9, 0, 2
40381c14:	994b      	addi.n	a9, a9, 4
40381c16:	401800        	ssl	a8
40381c19:	a19900        	sll	a9, a9
40381c1c:	41a530        	srli	a10, a3, 5
40381c1f:	a0ba20        	addx4	a11, a10, a2
40381c22:	0ba8      	l32i.n	a10, a11, 0
40381c24:	44c030        	extui	a12, a3, 0, 5
40381c27:	400c00        	ssr	a12
40381c2a:	91a0a0        	srl	a10, a10
40381c2d:	dc8a      	add.n	a13, a12, a8
40381c2f:	1e2c      	movi.n	a14, 33
40381c31:	0f3de7        	bltu	a13, a14, 40381c44 <gz_read_length+0x58>
40381c34:	0d2c      	movi.n	a13, 32
40381c36:	c0cdc0        	sub	a12, a13, a12
40381c39:	1bb8      	l32i.n	a11, a11, 4
40381c3b:	401c00        	ssl	a12
40381c3e:	a1bb00        	sll	a11, a11
40381c41:	20aab0        	or	a10, a10, a11
40381c44:	1b0c      	movi.n	a11, 1
40381c46:	401800        	ssl	a8
40381c49:	a18b00        	sll	a8, a11
40381c4c:	880b      	addi.n	a8, a8, -1
40381c4e:	108a80        	and	a8, a10, a8
40381c51:	898a      	add.n	a8, a9, a8
40381c53:	283b      	addi.n	a2, a8, 3
40381c55:	f01d      	retw.n
