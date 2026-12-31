
build/lx/esp32s3-compact.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6cfabc> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6cfac0> (3fcd0000 <scratch+0x1fabc>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca4524 	
40380028:	3fcb0544 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca4520 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca4524 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb0544 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0544 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	014925        	call8	403814f0 <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0544 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	017765        	call8	403817e4 <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca4520 <finished>)
4038007d:	ffef91        	l32r	a9, 4038003c <_start+0x34> (1234 <corpus-0x3fc9edcc>)
40380080:	0020c0        	memw
40380083:	0899      	s32i.n	a9, a8, 0
40380085:	f01d      	retw.n
	...

Disassembly of section .codec:

40381000 <gz_crc-0x48>:
40381000:	ca4100        	float.s	f4, a1, 0
40381003:	ca40003f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q4, q0, q4, q0
40381007:	38117c3f 	ee.vmulas.s8.qacc.ld.ip.qup	q0, a3, 0xfffffec0, q5, q6, q1, q1
4038100b:	40          	.byte	0x40
4038100c:	030000        	rsr.lbeg	a0
4038100f:	128000        	andbc	b8, b0, b0
40381012:	4038      	l32i.n	a3, a0, 16
40381014:	1318      	l32i.n	a1, a3, 4
40381016:	4038      	l32i.n	a3, a0, 16
40381018:	001000        	movsp	a0, a0
4038101b:	8b1f00        	moveqz.s	f1, f15, a0
4038101e:	0008      	l32i.n	a0, a0, 0
40381020:	00          	.byte	00
40381021:	000000ff 	ee.vmulas.s16.accx.ld.ip.qup	q0, a15, 0, q4, q0, q0, q0
40381025:	403814        	ee.ld.qacc_l.l.128.ip	a1, 0xfffffb80
40381028:	1048      	l32i.n	a4, a0, 4
4038102a:	4038      	l32i.n	a3, a0, 16
4038102c:	188c      	beqz.n	a8, 40381031 <run+0xff1>
4038102e:	4038      	l32i.n	a3, a0, 16
40381030:	ca4120        	float.s	f4, a1, 2
40381033:	3f          	.byte	0x3f
40381034:	0fffffff 	ee.vmulas.s16.accx.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
40381038:	1fffffff 	ee.vmulas.s16.qacc.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
4038103c:	1fec      	bnez.n	a15, 40381061 <gz_crc+0x19>
4038103e:	00          	.byte	00
4038103f:	18f800        	lsxp	f15, a8, a0
40381042:	4038      	l32i.n	a3, a0, 16
40381044:	1568      	l32i.n	a6, a5, 4
40381046:	4038      	l32i.n	a3, a0, 16

40381048 <gz_crc>:
40381048:	004136        	entry	a1, 32
4038104b:	ffed81        	l32r	a8, 40381000 <run+0xfc0> (3fca4100 <corpus+0x4100>)
4038104e:	1a0c      	movi.n	a10, 1
40381050:	0b0c      	movi.n	a11, 0
40381052:	04b9      	s32i.n	a11, a4, 0
40381054:	944b      	addi.n	a9, a4, 4
40381056:	000086        	j	4038105c <gz_crc+0x14>
40381059:	0020f0        	nop
4038105c:	08b8      	l32i.n	a11, a8, 0
4038105e:	04cd      	mov.n	a12, a4
40381060:	884b      	addi.n	a8, a8, 4
40381062:	0a8a76        	loop	a10, 40381070 <gz_crc+0x28>
40381065:	0cd8      	l32i.n	a13, a12, 0
40381067:	cc4b      	addi.n	a12, a12, 4
40381069:	30ddb0        	xor	a13, a13, a11
4038106c:	09d9      	s32i.n	a13, a9, 0
4038106e:	994b      	addi.n	a9, a9, 4
40381070:	aaaa      	add.n	a10, a10, a10
40381072:	e6fa66        	bnei	a10, 0x100, 4038105c <gz_crc+0x14>
40381075:	f87c      	movi.n	a8, -1
40381077:	08ad      	mov.n	a10, a8
40381079:	0c0316        	beqz	a3, 4038113d <gz_crc+0xf5>
4038107c:	0223f6        	bgeui	a3, 2, 40381082 <gz_crc+0x3a>
4038107f:	001806        	j	403810e3 <gz_crc+0x9b>
40381082:	0293f6        	bgeui	a3, 10, 40381088 <gz_crc+0x40>
40381085:	001846        	j	403810ea <gz_crc+0xa2>
40381088:	f7c392        	addi	a9, a3, -9
4038108b:	997b      	addi.n	a9, a9, 7
4038108d:	8a7c      	movi.n	a10, -8
4038108f:	1099a0        	and	a9, a9, a10
40381092:	41b290        	srli	a11, a9, 2
40381095:	fa7c      	movi.n	a10, -1
40381097:	000046        	j	4038109c <gz_crc+0x54>
4038109a:	f03d      	nop.n
4038109c:	02cd      	mov.n	a12, a2
4038109e:	3e8b76        	loop	a11, 403810e0 <gz_crc+0x98>
403810a1:	0cd8      	l32i.n	a13, a12, 0
403810a3:	cc4b      	addi.n	a12, a12, 4
403810a5:	30aad0        	xor	a10, a10, a13
403810a8:	74d0a0        	extui	a13, a10, 0, 8
403810ab:	a0dd40        	addx4	a13, a13, a4
403810ae:	0dd8      	l32i.n	a13, a13, 0
403810b0:	41a8a0        	srli	a10, a10, 8
403810b3:	30aad0        	xor	a10, a10, a13
403810b6:	74d0a0        	extui	a13, a10, 0, 8
403810b9:	a0dd40        	addx4	a13, a13, a4
403810bc:	0dd8      	l32i.n	a13, a13, 0
403810be:	41a8a0        	srli	a10, a10, 8
403810c1:	30aad0        	xor	a10, a10, a13
403810c4:	74d0a0        	extui	a13, a10, 0, 8
403810c7:	a0dd40        	addx4	a13, a13, a4
403810ca:	0dd8      	l32i.n	a13, a13, 0
403810cc:	41a8a0        	srli	a10, a10, 8
403810cf:	30aad0        	xor	a10, a10, a13
403810d2:	74d0a0        	extui	a13, a10, 0, 8
403810d5:	a0dd40        	addx4	a13, a13, a4
403810d8:	0dd8      	l32i.n	a13, a13, 0
403810da:	41a8a0        	srli	a10, a10, 8
403810dd:	30aad0        	xor	a10, a10, a13
403810e0:	000286        	j	403810ee <gz_crc+0xa6>
403810e3:	090c      	movi.n	a9, 0
403810e5:	fa7c      	movi.n	a10, -1
403810e7:	000dc6        	j	40381122 <gz_crc+0xda>
403810ea:	090c      	movi.n	a9, 0
403810ec:	fa7c      	movi.n	a10, -1
403810ee:	b30b      	addi.n	a11, a3, -1
403810f0:	c29a      	add.n	a12, a2, a9
403810f2:	000cd2        	l8ui	a13, a12, 0
403810f5:	30dad0        	xor	a13, a10, a13
403810f8:	74d0d0        	extui	a13, a13, 0, 8
403810fb:	a0dd40        	addx4	a13, a13, a4
403810fe:	0dd8      	l32i.n	a13, a13, 0
40381100:	41a8a0        	srli	a10, a10, 8
40381103:	30aad0        	xor	a10, a10, a13
40381106:	010cc2        	l8ui	a12, a12, 1
40381109:	30cac0        	xor	a12, a10, a12
4038110c:	74c0c0        	extui	a12, a12, 0, 8
4038110f:	a0cc40        	addx4	a12, a12, a4
40381112:	0cc8      	l32i.n	a12, a12, 0
40381114:	41a8a0        	srli	a10, a10, 8
40381117:	30aac0        	xor	a10, a10, a12
4038111a:	992b      	addi.n	a9, a9, 2
4038111c:	d039b7        	bltu	a9, a11, 403810f0 <gz_crc+0xa8>
4038111f:	1ab937        	bgeu	a9, a3, 4038113d <gz_crc+0xf5>
40381122:	b29a      	add.n	a11, a2, a9
40381124:	000bb2        	l8ui	a11, a11, 0
40381127:	30bab0        	xor	a11, a10, a11
4038112a:	74b0b0        	extui	a11, a11, 0, 8
4038112d:	a0bb40        	addx4	a11, a11, a4
40381130:	0bb8      	l32i.n	a11, a11, 0
40381132:	41a8a0        	srli	a10, a10, 8
40381135:	30aba0        	xor	a10, a11, a10
40381138:	991b      	addi.n	a9, a9, 1
4038113a:	e43937        	bltu	a9, a3, 40381122 <gz_crc+0xda>
4038113d:	302a80        	xor	a2, a10, a8
40381140:	f01d      	retw.n
	...

40381144 <gz_rev>:
40381144:	004136        	entry	a1, 32
40381147:	ffa082        	movi	a8, 255
4038114a:	109280        	and	a9, a2, a8
4038114d:	ffada1        	l32r	a10, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381150:	9a9a      	add.n	a9, a10, a9
40381152:	000992        	l8ui	a9, a9, 0
40381155:	019980        	slli	a9, a9, 24
40381158:	41b820        	srli	a11, a2, 8
4038115b:	108b80        	and	a8, a11, a8
4038115e:	8a8a      	add.n	a8, a10, a8
40381160:	000882        	l8ui	a8, a8, 0
40381163:	118800        	slli	a8, a8, 16
40381166:	208980        	or	a8, a9, a8
40381169:	091c      	movi.n	a9, 16
4038116b:	400900        	ssr	a9
4038116e:	918080        	srl	a8, a8
40381171:	c09930        	sub	a9, a9, a3
40381174:	400900        	ssr	a9
40381177:	912080        	srl	a2, a8
4038117a:	f01d      	retw.n

4038117c <gz_symbol>:
4038117c:	004136        	entry	a1, 32
4038117f:	90a082        	movi	a8, 144
40381182:	34b487        	bgeu	a4, a8, 403811ba <gz_symbol+0x3e>
40381185:	ff9f81        	l32r	a8, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381188:	848a      	add.n	a8, a4, a8
4038118a:	300882        	l8ui	a8, a8, 48
4038118d:	419530        	srli	a9, a3, 5
40381190:	a09920        	addx4	a9, a9, a2
40381193:	44a030        	extui	a10, a3, 0, 5
40381196:	01aa16        	beqz	a10, 403811b4 <gz_symbol+0x38>
40381199:	09b8      	l32i.n	a11, a9, 0
4038119b:	401a00        	ssl	a10
4038119e:	a1c800        	sll	a12, a8
403811a1:	20bbc0        	or	a11, a11, a12
403811a4:	09b9      	s32i.n	a11, a9, 0
403811a6:	e7caa2        	addi	a10, a10, -25
403811a9:	009a96        	bltz	a10, 403811b6 <gz_symbol+0x3a>
403811ac:	91c080        	srl	a12, a8
403811af:	19c9      	s32i.n	a12, a9, 4
403811b1:	000046        	j	403811b6 <gz_symbol+0x3a>
403811b4:	0989      	s32i.n	a8, a9, 0
403811b6:	238b      	addi.n	a2, a3, 8
403811b8:	f01d      	retw.n
403811ba:	3cf4f6        	bgeui	a4, 0x100, 403811fa <gz_symbol+0x7e>
403811bd:	ff9181        	l32r	a8, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403811c0:	848a      	add.n	a8, a4, a8
403811c2:	000882        	l8ui	a8, a8, 0
403811c5:	1188f0        	slli	a8, a8, 1
403811c8:	190c      	movi.n	a9, 1
403811ca:	208890        	or	a8, a8, a9
403811cd:	419530        	srli	a9, a3, 5
403811d0:	a09920        	addx4	a9, a9, a2
403811d3:	44a030        	extui	a10, a3, 0, 5
403811d6:	01aa16        	beqz	a10, 403811f4 <gz_symbol+0x78>
403811d9:	09b8      	l32i.n	a11, a9, 0
403811db:	401a00        	ssl	a10
403811de:	a1c800        	sll	a12, a8
403811e1:	20bbc0        	or	a11, a11, a12
403811e4:	09b9      	s32i.n	a11, a9, 0
403811e6:	e8caa2        	addi	a10, a10, -24
403811e9:	009a96        	bltz	a10, 403811f6 <gz_symbol+0x7a>
403811ec:	91c080        	srl	a12, a8
403811ef:	19c9      	s32i.n	a12, a9, 4
403811f1:	000046        	j	403811f6 <gz_symbol+0x7a>
403811f4:	0989      	s32i.n	a8, a9, 0
403811f6:	239b      	addi.n	a2, a3, 9
403811f8:	f01d      	retw.n
403811fa:	18a182        	movi	a8, 0x118
403811fd:	40b487        	bgeu	a4, a8, 40381241 <gz_symbol+0xc5>
40381200:	ffd482        	addmi	a8, a4, 0xffffff00
40381203:	ffa092        	movi	a9, 255
40381206:	108890        	and	a8, a8, a9
40381209:	ff7e91        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
4038120c:	898a      	add.n	a8, a9, a8
4038120e:	000882        	l8ui	a8, a8, 0
40381211:	418180        	srli	a8, a8, 1
40381214:	419530        	srli	a9, a3, 5
40381217:	a09920        	addx4	a9, a9, a2
4038121a:	44a030        	extui	a10, a3, 0, 5
4038121d:	01aa16        	beqz	a10, 4038123b <gz_symbol+0xbf>
40381220:	09b8      	l32i.n	a11, a9, 0
40381222:	401a00        	ssl	a10
40381225:	a1c800        	sll	a12, a8
40381228:	20bbc0        	or	a11, a11, a12
4038122b:	09b9      	s32i.n	a11, a9, 0
4038122d:	e6caa2        	addi	a10, a10, -26
40381230:	009a96        	bltz	a10, 4038123d <gz_symbol+0xc1>
40381233:	91c080        	srl	a12, a8
40381236:	19c9      	s32i.n	a12, a9, 4
40381238:	000046        	j	4038123d <gz_symbol+0xc1>
4038123b:	0989      	s32i.n	a8, a9, 0
4038123d:	237b      	addi.n	a2, a3, 7
4038123f:	f01d      	retw.n
40381241:	a8c482        	addi	a8, a4, -88
40381244:	ffa092        	movi	a9, 255
40381247:	108890        	and	a8, a8, a9
4038124a:	ff6e91        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
4038124d:	898a      	add.n	a8, a9, a8
4038124f:	000882        	l8ui	a8, a8, 0
40381252:	419530        	srli	a9, a3, 5
40381255:	a09920        	addx4	a9, a9, a2
40381258:	44a030        	extui	a10, a3, 0, 5
4038125b:	01aa16        	beqz	a10, 40381279 <gz_symbol+0xfd>
4038125e:	09b8      	l32i.n	a11, a9, 0
40381260:	401a00        	ssl	a10
40381263:	a1c800        	sll	a12, a8
40381266:	20bbc0        	or	a11, a11, a12
40381269:	09b9      	s32i.n	a11, a9, 0
4038126b:	e7caa2        	addi	a10, a10, -25
4038126e:	009a96        	bltz	a10, 4038127b <gz_symbol+0xff>
40381271:	91c080        	srl	a12, a8
40381274:	19c9      	s32i.n	a12, a9, 4
40381276:	000046        	j	4038127b <gz_symbol+0xff>
40381279:	0989      	s32i.n	a8, a9, 0
4038127b:	ffcdc6        	j	403811b6 <gz_symbol+0x3a>
	...

40381280 <gz_length>:
40381280:	004136        	entry	a1, 32
40381283:	02a182        	movi	a8, 0x102
40381286:	059487        	bne	a4, a8, 4038128f <gz_length+0xf>
40381289:	1da1c2        	movi	a12, 0x11d
4038128c:	000286        	j	4038129a <gz_length+0x1a>
4038128f:	fdc462        	addi	a6, a4, -3
40381292:	1286f6        	bgeui	a6, 8, 403812a8 <gz_length+0x28>
40381295:	fea082        	movi	a8, 254
40381298:	c48a      	add.n	a12, a4, a8
4038129a:	ff5b81        	l32r	a8, 40381008 <run+0xfc8> (4038117c <gz_symbol>)
4038129d:	02ad      	mov.n	a10, a2
4038129f:	03bd      	mov.n	a11, a3
403812a1:	0008e0        	callx8	a8
403812a4:	0a2d      	mov.n	a2, a10
403812a6:	f01d      	retw.n
403812a8:	418160        	srli	a8, a6, 1
403812ab:	150c      	movi.n	a5, 1
403812ad:	057d      	mov.n	a7, a5
403812af:	0c88b6        	bltui	a8, 8, 403812bf <gz_length+0x3f>
403812b2:	081c      	movi.n	a8, 16
403812b4:	208680        	or	a8, a6, a8
403812b7:	40f880        	nsau	a8, a8
403812ba:	d91c      	movi.n	a9, 29
403812bc:	c07980        	sub	a7, a9, a8
403812bf:	400700        	ssr	a7
403812c2:	918060        	srl	a8, a6
403812c5:	a08780        	addx4	a8, a7, a8
403812c8:	01a192        	movi	a9, 0x101
403812cb:	c89a      	add.n	a12, a8, a9
403812cd:	ff4e81        	l32r	a8, 40381008 <run+0xfc8> (4038117c <gz_symbol>)
403812d0:	02ad      	mov.n	a10, a2
403812d2:	03bd      	mov.n	a11, a3
403812d4:	0008e0        	callx8	a8
403812d7:	401700        	ssl	a7
403812da:	a18500        	sll	a8, a5
403812dd:	880b      	addi.n	a8, a8, -1
403812df:	108680        	and	a8, a6, a8
403812e2:	44b0a0        	extui	a11, a10, 0, 5
403812e5:	4195a0        	srli	a9, a10, 5
403812e8:	a09920        	addx4	a9, a9, a2
403812eb:	003b56        	bnez	a11, 403812f2 <gz_length+0x72>
403812ee:	0c0c      	movi.n	a12, 0
403812f0:	09c9      	s32i.n	a12, a9, 0
403812f2:	401b00        	ssl	a11
403812f5:	a1c800        	sll	a12, a8
403812f8:	09d8      	l32i.n	a13, a9, 0
403812fa:	20cdc0        	or	a12, a13, a12
403812fd:	09c9      	s32i.n	a12, a9, 0
403812ff:	cb7a      	add.n	a12, a11, a7
40381301:	1d2c      	movi.n	a13, 33
40381303:	0c3cd7        	bltu	a12, a13, 40381313 <gz_length+0x93>
40381306:	0c2c      	movi.n	a12, 32
40381308:	c0bcb0        	sub	a11, a12, a11
4038130b:	400b00        	ssr	a11
4038130e:	918080        	srl	a8, a8
40381311:	1989      	s32i.n	a8, a9, 4
40381313:	2a7a      	add.n	a2, a10, a7
40381315:	f01d      	retw.n
	...

40381318 <gz_distance>:
40381318:	004136        	entry	a1, 32
4038131b:	940b      	addi.n	a9, a4, -1
4038131d:	3d49f6        	bgeui	a9, 4, 4038135e <gz_distance+0x46>
40381320:	ffa082        	movi	a8, 255
40381323:	108980        	and	a8, a9, a8
40381326:	ff3791        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381329:	898a      	add.n	a8, a9, a8
4038132b:	000882        	l8ui	a8, a8, 0
4038132e:	418380        	srli	a8, a8, 3
40381331:	419530        	srli	a9, a3, 5
40381334:	a09920        	addx4	a9, a9, a2
40381337:	44a030        	extui	a10, a3, 0, 5
4038133a:	01aa16        	beqz	a10, 40381358 <gz_distance+0x40>
4038133d:	09b8      	l32i.n	a11, a9, 0
4038133f:	401a00        	ssl	a10
40381342:	a1c800        	sll	a12, a8
40381345:	20bbc0        	or	a11, a11, a12
40381348:	09b9      	s32i.n	a11, a9, 0
4038134a:	e4caa2        	addi	a10, a10, -28
4038134d:	009a96        	bltz	a10, 4038135a <gz_distance+0x42>
40381350:	91c080        	srl	a12, a8
40381353:	19c9      	s32i.n	a12, a9, 4
40381355:	000046        	j	4038135a <gz_distance+0x42>
40381358:	0989      	s32i.n	a8, a9, 0
4038135a:	235b      	addi.n	a2, a3, 5
4038135c:	f01d      	retw.n
4038135e:	418190        	srli	a8, a9, 1
40381361:	0f48b6        	bltui	a8, 4, 40381374 <gz_distance+0x5c>
40381364:	880c      	movi.n	a8, 8
40381366:	208980        	or	a8, a9, a8
40381369:	40f880        	nsau	a8, a8
4038136c:	ea1c      	movi.n	a10, 30
4038136e:	c08a80        	sub	a8, a10, a8
40381371:	000046        	j	40381376 <gz_distance+0x5e>
40381374:	180c      	movi.n	a8, 1
40381376:	400800        	ssr	a8
40381379:	91a090        	srl	a10, a9
4038137c:	90a8a0        	addx2	a10, a8, a10
4038137f:	ffa0b2        	movi	a11, 255
40381382:	10aab0        	and	a10, a10, a11
40381385:	ff1fb1        	l32r	a11, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381388:	abaa      	add.n	a10, a11, a10
4038138a:	000aa2        	l8ui	a10, a10, 0
4038138d:	41c3a0        	srli	a12, a10, 3
40381390:	44d030        	extui	a13, a3, 0, 5
40381393:	41a530        	srli	a10, a3, 5
40381396:	a0ea20        	addx4	a14, a10, a2
40381399:	0b0c      	movi.n	a11, 0
4038139b:	001d56        	bnez	a13, 403813a0 <gz_distance+0x88>
4038139e:	0eb9      	s32i.n	a11, a14, 0
403813a0:	401d00        	ssl	a13
403813a3:	a1ac00        	sll	a10, a12
403813a6:	0ef8      	l32i.n	a15, a14, 0
403813a8:	20afa0        	or	a10, a15, a10
403813ab:	0ea9      	s32i.n	a10, a14, 0
403813ad:	cf1c      	movi.n	a15, 28
403813af:	0a2c      	movi.n	a10, 32
403813b1:	0a3df7        	bltu	a13, a15, 403813bf <gz_distance+0xa7>
403813b4:	c0dad0        	sub	a13, a10, a13
403813b7:	400d00        	ssr	a13
403813ba:	91c0c0        	srl	a12, a12
403813bd:	1ec9      	s32i.n	a12, a14, 4
403813bf:	1c0c      	movi.n	a12, 1
403813c1:	401800        	ssl	a8
403813c4:	a1cc00        	sll	a12, a12
403813c7:	cc0b      	addi.n	a12, a12, -1
403813c9:	10c9c0        	and	a12, a9, a12
403813cc:	935b      	addi.n	a9, a3, 5
403813ce:	44e090        	extui	a14, a9, 0, 5
403813d1:	41d590        	srli	a13, a9, 5
403813d4:	a0dd20        	addx4	a13, a13, a2
403813d7:	001e56        	bnez	a14, 403813dc <gz_distance+0xc4>
403813da:	0db9      	s32i.n	a11, a13, 0
403813dc:	401e00        	ssl	a14
403813df:	a1bc00        	sll	a11, a12
403813e2:	0df8      	l32i.n	a15, a13, 0
403813e4:	20bfb0        	or	a11, a15, a11
403813e7:	0db9      	s32i.n	a11, a13, 0
403813e9:	be8a      	add.n	a11, a14, a8
403813eb:	1f2c      	movi.n	a15, 33
403813ed:	0a3bf7        	bltu	a11, a15, 403813fb <gz_distance+0xe3>
403813f0:	c0aae0        	sub	a10, a10, a14
403813f3:	400a00        	ssr	a10
403813f6:	91a0c0        	srl	a10, a12
403813f9:	1da9      	s32i.n	a10, a13, 4
403813fb:	298a      	add.n	a2, a9, a8
403813fd:	f01d      	retw.n
	...

40381400 <gz_block>:
40381400:	006136        	entry	a1, 48
40381403:	00a182        	movi	a8, 0x100
40381406:	3159      	s32i.n	a5, a1, 12
40381408:	059d      	mov.n	a9, a5
4038140a:	000086        	j	40381410 <gz_block+0x10>
4038140d:	0020f0        	nop
40381410:	0a0c      	movi.n	a10, 0
40381412:	0a8876        	loop	a8, 40381420 <gz_block+0x20>
40381415:	09a9      	s32i.n	a10, a9, 0
40381417:	19a9      	s32i.n	a10, a9, 4
40381419:	29a9      	s32i.n	a10, a9, 8
4038141b:	39a9      	s32i.n	a10, a9, 12
4038141d:	10c992        	addi	a9, a9, 16
40381420:	2488      	l32i.n	a8, a4, 8
40381422:	fefa91        	l32r	a9, 4038100c <run+0xfcc> (30000 <corpus-0x3fc70000>)
40381425:	208890        	or	a8, a8, a9
40381428:	2489      	s32i.n	a8, a4, 8
4038142a:	fef761        	l32r	a6, 40381008 <run+0xfc8> (4038117c <gz_symbol>)
4038142d:	3b5c      	movi.n	a11, 83
4038142f:	0b0316        	beqz	a3, 403814e3 <gz_block+0xe3>
40381432:	070c      	movi.n	a7, 0
40381434:	fba082        	movi	a8, 251
40381437:	2189      	s32i.n	a8, a1, 8
40381439:	f81c      	movi.n	a8, 31
4038143b:	1189      	s32i.n	a8, a1, 4
4038143d:	972b      	addi.n	a9, a7, 2
4038143f:	827a      	add.n	a8, a2, a7
40381441:	023937        	bltu	a9, a3, 40381447 <gz_block+0x47>
40381444:	002246        	j	403814d1 <gz_block+0xd1>
40381447:	000892        	l8ui	a9, a8, 0
4038144a:	21a8      	l32i.n	a10, a1, 8
4038144c:	8299a0        	mull	a9, a9, a10
4038144f:	0208a2        	l8ui	a10, a8, 2
40381452:	99aa      	add.n	a9, a9, a10
40381454:	0108a2        	l8ui	a10, a8, 1
40381457:	11c8      	l32i.n	a12, a1, 4
40381459:	82aac0        	mull	a10, a10, a12
4038145c:	99aa      	add.n	a9, a9, a10
4038145e:	949090        	extui	a9, a9, 0, 10
40381461:	31a8      	l32i.n	a10, a1, 12
40381463:	a0a9a0        	addx4	a10, a9, a10
40381466:	0a58      	l32i.n	a5, a10, 0
40381468:	971b      	addi.n	a9, a7, 1
4038146a:	0a99      	s32i.n	a9, a10, 0
4038146c:	061516        	beqz	a5, 403814d1 <gz_block+0xd1>
4038146f:	a52a      	add.n	a10, a5, a2
40381471:	aa0b      	addi.n	a10, a10, -1
40381473:	0008c2        	l8ui	a12, a8, 0
40381476:	000ad2        	l8ui	a13, a10, 0
40381479:	549cd7        	bne	a12, a13, 403814d1 <gz_block+0xd1>
4038147c:	51b937        	bgeu	a9, a3, 403814d1 <gz_block+0xd1>
4038147f:	c09390        	sub	a9, a3, a9
40381482:	01a1c2        	movi	a12, 0x101
40381485:	6399c0        	minu	a9, a9, a12
40381488:	0acd      	mov.n	a12, a10
4038148a:	000086        	j	40381490 <gz_block+0x90>
4038148d:	0020f0        	nop
40381490:	08dd      	mov.n	a13, a8
40381492:	0c8976        	loop	a9, 403814a2 <gz_block+0xa2>
40381495:	010de2        	l8ui	a14, a13, 1
40381498:	010cf2        	l8ui	a15, a12, 1
4038149b:	dd1b      	addi.n	a13, a13, 1
4038149d:	019ef7        	bne	a14, a15, 403814a2 <gz_block+0xa2>
403814a0:	cc1b      	addi.n	a12, a12, 1
403814a2:	c09ca0        	sub	a9, a12, a10
403814a5:	c91b      	addi.n	a12, a9, 1
403814a7:	290c      	movi.n	a9, 2
403814a9:	24b9c7        	bgeu	a9, a12, 403814d1 <gz_block+0xd1>
403814ac:	fed981        	l32r	a8, 40381010 <run+0xfd0> (40381280 <gz_length>)
403814af:	04ad      	mov.n	a10, a4
403814b1:	01c9      	s32i.n	a12, a1, 0
403814b3:	0008e0        	callx8	a8
403814b6:	0abd      	mov.n	a11, a10
403814b8:	c08750        	sub	a8, a7, a5
403814bb:	c81b      	addi.n	a12, a8, 1
403814bd:	fed581        	l32r	a8, 40381014 <run+0xfd4> (40381318 <gz_distance>)
403814c0:	04ad      	mov.n	a10, a4
403814c2:	0008e0        	callx8	a8
403814c5:	0abd      	mov.n	a11, a10
403814c7:	0188      	l32i.n	a8, a1, 0
403814c9:	778a      	add.n	a7, a7, a8
403814cb:	14b737        	bgeu	a7, a3, 403814e3 <gz_block+0xe3>
403814ce:	ffdac6        	j	4038143d <gz_block+0x3d>
403814d1:	771b      	addi.n	a7, a7, 1
403814d3:	0008c2        	l8ui	a12, a8, 0
403814d6:	04ad      	mov.n	a10, a4
403814d8:	0006e0        	callx8	a6
403814db:	0abd      	mov.n	a11, a10
403814dd:	02b737        	bgeu	a7, a3, 403814e3 <gz_block+0xe3>
403814e0:	ffd646        	j	4038143d <gz_block+0x3d>
403814e3:	00a1c2        	movi	a12, 0x100
403814e6:	04ad      	mov.n	a10, a4
403814e8:	0006e0        	callx8	a6
403814eb:	0a2d      	mov.n	a2, a10
403814ed:	f01d      	retw.n
	...

403814f0 <gz_encode>:
403814f0:	004136        	entry	a1, 32
403814f3:	fec981        	l32r	a8, 40381018 <run+0xfd8> (1000 <corpus-0x3fc9f000>)
403814f6:	03b837        	bgeu	a8, a3, 403814fd <gz_encode+0xd>
403814f9:	020c      	movi.n	a2, 0
403814fb:	f01d      	retw.n
403814fd:	070c      	movi.n	a7, 0
403814ff:	1479      	s32i.n	a7, a4, 4
40381501:	fec681        	l32r	a8, 4038101c <run+0xfdc> (88b1f <corpus-0x3fc174e1>)
40381504:	0489      	s32i.n	a8, a4, 0
40381506:	fec681        	l32r	a8, 40381020 <run+0xfe0> (ff00 <corpus-0x3fc90100>)
40381509:	2489      	s32i.n	a8, a4, 8
4038150b:	fec681        	l32r	a8, 40381024 <run+0xfe4> (40381400 <gz_block>)
4038150e:	02ad      	mov.n	a10, a2
40381510:	03bd      	mov.n	a11, a3
40381512:	04cd      	mov.n	a12, a4
40381514:	05dd      	mov.n	a13, a5
40381516:	0008e0        	callx8	a8
40381519:	6a7b      	addi.n	a6, a10, 7
4038151b:	fec381        	l32r	a8, 40381028 <run+0xfe8> (40381048 <gz_crc>)
4038151e:	02ad      	mov.n	a10, a2
40381520:	03bd      	mov.n	a11, a3
40381522:	05cd      	mov.n	a12, a5
40381524:	0008e0        	callx8	a8
40381527:	0a5d      	mov.n	a5, a10
40381529:	887c      	movi.n	a8, -8
4038152b:	10b680        	and	a11, a6, a8
4038152e:	f4c050        	extui	a12, a5, 0, 16
40381531:	061c      	movi.n	a6, 16
40381533:	febe21        	l32r	a2, 4038102c <run+0xfec> (4038188c <gz_put>)
40381536:	04ad      	mov.n	a10, a4
40381538:	06dd      	mov.n	a13, a6
4038153a:	0002e0        	callx8	a2
4038153d:	0abd      	mov.n	a11, a10
4038153f:	400600        	ssr	a6
40381542:	91c050        	srl	a12, a5
40381545:	04ad      	mov.n	a10, a4
40381547:	06dd      	mov.n	a13, a6
40381549:	0002e0        	callx8	a2
4038154c:	0abd      	mov.n	a11, a10
4038154e:	04ad      	mov.n	a10, a4
40381550:	03cd      	mov.n	a12, a3
40381552:	06dd      	mov.n	a13, a6
40381554:	0002e0        	callx8	a2
40381557:	0abd      	mov.n	a11, a10
40381559:	04ad      	mov.n	a10, a4
4038155b:	07cd      	mov.n	a12, a7
4038155d:	06dd      	mov.n	a13, a6
4038155f:	0002e0        	callx8	a2
40381562:	4123a0        	srli	a2, a10, 3
40381565:	f01d      	retw.n
	...

40381568 <gz_unpack>:
40381568:	008136        	entry	a1, 64
4038156b:	485c      	movi.n	a8, 84
4038156d:	02b387        	bgeu	a3, a8, 40381573 <gz_unpack+0xb>
40381570:	008f06        	j	403817b0 <gz_unpack+0x248>
40381573:	090c      	movi.n	a9, 0
40381575:	385c      	movi.n	a8, 83
40381577:	feae61        	l32r	a6, 40381030 <run+0xff0> (3fca4120 <corpus+0x4120>)
4038157a:	feafb1        	l32r	a11, 40381038 <run+0xff8> (1fffffff <corpus-0x1fca0001>)
4038157d:	4159      	s32i.n	a5, a1, 16
4038157f:	3129      	s32i.n	a2, a1, 12
40381581:	2169      	s32i.n	a6, a1, 8
40381583:	1139      	s32i.n	a3, a1, 4
40381585:	000286        	j	40381593 <gz_unpack+0x2b>
40381588:	004ce2        	s8i	a14, a12, 0
4038158b:	991b      	addi.n	a9, a9, 1
4038158d:	023837        	bltu	a8, a3, 40381593 <gz_unpack+0x2b>
40381590:	008706        	j	403817b0 <gz_unpack+0x248>
40381593:	41a380        	srli	a10, a8, 3
40381596:	a2aa      	add.n	a10, a2, a10
40381598:	001aa2        	l16ui	a10, a10, 0
4038159b:	24c080        	extui	a12, a8, 0, 3
4038159e:	400c00        	ssr	a12
403815a1:	91a0a0        	srl	a10, a10
403815a4:	84a0a0        	extui	a10, a10, 0, 9
403815a7:	90aa60        	addx2	a10, a10, a6
403815aa:	001aa2        	l16ui	a10, a10, 0
403815ad:	41cca0        	srli	a12, a10, 12
403815b0:	88ca      	add.n	a8, a8, a12
403815b2:	84e0a0        	extui	a14, a10, 0, 9
403815b5:	17fef6        	bgeui	a14, 0x100, 403815d0 <gz_unpack+0x68>
403815b8:	023957        	bltu	a9, a5, 403815be <gz_unpack+0x56>
403815bb:	007c46        	j	403817b0 <gz_unpack+0x248>
403815be:	10a9b0        	and	a10, a9, a11
403815c1:	c4aa      	add.n	a12, a4, a10
403815c3:	14a090        	extui	a10, a9, 0, 2
403815c6:	fbea56        	bnez	a10, 40381588 <gz_unpack+0x20>
403815c9:	0a0c      	movi.n	a10, 0
403815cb:	0ca9      	s32i.n	a10, a12, 0
403815cd:	ffedc6        	j	40381588 <gz_unpack+0x20>
403815d0:	1da1d2        	movi	a13, 0x11d
403815d3:	02bde7        	bgeu	a13, a14, 403815d9 <gz_unpack+0x71>
403815d6:	007586        	j	403817b0 <gz_unpack+0x248>
403815d9:	02fe66        	bnei	a14, 0x100, 403815df <gz_unpack+0x77>
403815dc:	007506        	j	403817b4 <gz_unpack+0x24c>
403815df:	ffaef2        	movi	a15, 0xfffffeff
403815e2:	1c0c      	movi.n	a12, 1
403815e4:	021ed7        	beq	a14, a13, 403815ea <gz_unpack+0x82>
403815e7:	002d46        	j	403816a0 <gz_unpack+0x138>
403815ea:	02a1d2        	movi	a13, 0x102
403815ed:	f7aea2        	movi	a10, 0xfffffef7
403815f0:	aeaa      	add.n	a10, a14, a10
403815f2:	471c      	movi.n	a7, 20
403815f4:	08ba77        	bgeu	a10, a7, 40381600 <gz_unpack+0x98>
403815f7:	aefa      	add.n	a10, a14, a15
403815f9:	41a2a0        	srli	a10, a10, 2
403815fc:	8a8a      	add.n	a8, a10, a8
403815fe:	880b      	addi.n	a8, a8, -1
40381600:	44f080        	extui	a15, a8, 0, 5
40381603:	41a580        	srli	a10, a8, 5
40381606:	a07a20        	addx4	a7, a10, a2
40381609:	07a8      	l32i.n	a10, a7, 0
4038160b:	400f00        	ssr	a15
4038160e:	91e0a0        	srl	a14, a10
40381611:	ca1c      	movi.n	a10, 28
40381613:	0f3fa7        	bltu	a15, a10, 40381626 <gz_unpack+0xbe>
40381616:	0a2c      	movi.n	a10, 32
40381618:	c0aaf0        	sub	a10, a10, a15
4038161b:	17f8      	l32i.n	a15, a7, 4
4038161d:	401a00        	ssl	a10
40381620:	a1af00        	sll	a10, a15
40381623:	20eea0        	or	a14, a14, a10
40381626:	44a0e0        	extui	a10, a14, 0, 5
40381629:	ffa0e2        	movi	a14, 255
4038162c:	10aae0        	and	a10, a10, a14
4038162f:	fe75e1        	l32r	a14, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381632:	aeaa      	add.n	a10, a14, a10
40381634:	000aa2        	l8ui	a10, a10, 0
40381637:	41f3a0        	srli	a15, a10, 3
4038163a:	da1c      	movi.n	a10, 29
4038163c:	02baf7        	bgeu	a10, a15, 40381642 <gz_unpack+0xda>
4038163f:	005b46        	j	403817b0 <gz_unpack+0x248>
40381642:	885b      	addi.n	a8, a8, 5
40381644:	764fb6        	bltui	a15, 4, 403816be <gz_unpack+0x156>
40381647:	41a1f0        	srli	a10, a15, 1
4038164a:	ea0b      	addi.n	a14, a10, -1
4038164c:	04a0f0        	extui	a10, a15, 0, 1
4038164f:	aa2b      	addi.n	a10, a10, 2
40381651:	401e00        	ssl	a14
40381654:	a13a00        	sll	a3, a10
40381657:	41a580        	srli	a10, a8, 5
4038165a:	a06a20        	addx4	a6, a10, a2
4038165d:	0678      	l32i.n	a7, a6, 0
4038165f:	44a080        	extui	a10, a8, 0, 5
40381662:	400a00        	ssr	a10
40381665:	917070        	srl	a7, a7
40381668:	5aea      	add.n	a5, a10, a14
4038166a:	1f2c      	movi.n	a15, 33
4038166c:	0f35f7        	bltu	a5, a15, 4038167f <gz_unpack+0x117>
4038166f:	0f2c      	movi.n	a15, 32
40381671:	c0afa0        	sub	a10, a15, a10
40381674:	16f8      	l32i.n	a15, a6, 4
40381676:	401a00        	ssl	a10
40381679:	a1af00        	sll	a10, a15
4038167c:	2077a0        	or	a7, a7, a10
4038167f:	4158      	l32i.n	a5, a1, 16
40381681:	2168      	l32i.n	a6, a1, 8
40381683:	88ea      	add.n	a8, a8, a14
40381685:	1a0c      	movi.n	a10, 1
40381687:	401e00        	ssl	a14
4038168a:	a1aa00        	sll	a10, a10
4038168d:	aa0b      	addi.n	a10, a10, -1
4038168f:	10a7a0        	and	a10, a7, a10
40381692:	a3aa      	add.n	a10, a3, a10
40381694:	ea1b      	addi.n	a14, a10, 1
40381696:	1138      	l32i.n	a3, a1, 4
40381698:	3128      	l32i.n	a2, a1, 12
4038169a:	28b9e7        	bgeu	a9, a14, 403816c6 <gz_unpack+0x15e>
4038169d:	0043c6        	j	403817b0 <gz_unpack+0x248>
403816a0:	09a1a2        	movi	a10, 0x109
403816a3:	023ea7        	bltu	a14, a10, 403816a9 <gz_unpack+0x141>
403816a6:	0028c6        	j	4038174d <gz_unpack+0x1e5>
403816a9:	02afa2        	movi	a10, -254
403816ac:	deaa      	add.n	a13, a14, a10
403816ae:	f7aea2        	movi	a10, 0xfffffef7
403816b1:	aeaa      	add.n	a10, a14, a10
403816b3:	471c      	movi.n	a7, 20
403816b5:	023a77        	bltu	a10, a7, 403816bb <gz_unpack+0x153>
403816b8:	ffd106        	j	40381600 <gz_unpack+0x98>
403816bb:	ffce06        	j	403815f7 <gz_unpack+0x8f>
403816be:	ef1b      	addi.n	a14, a15, 1
403816c0:	02b9e7        	bgeu	a9, a14, 403816c6 <gz_unpack+0x15e>
403816c3:	003a46        	j	403817b0 <gz_unpack+0x248>
403816c6:	c0a590        	sub	a10, a5, a9
403816c9:	02bad7        	bgeu	a10, a13, 403816cf <gz_unpack+0x167>
403816cc:	003806        	j	403817b0 <gz_unpack+0x248>
403816cf:	ebad16        	beqz	a13, 4038158d <gz_unpack+0x25>
403816d2:	20a9d0        	or	a10, a9, a13
403816d5:	fe57f1        	l32r	a15, 40381034 <run+0xff4> (fffffff <corpus-0x2fca0001>)
403816d8:	3d3fa7        	bltu	a15, a10, 40381719 <gz_unpack+0x1b1>
403816db:	ae0b      	addi.n	a10, a14, -1
403816dd:	38ba97        	bgeu	a10, a9, 40381719 <gz_unpack+0x1b1>
403816e0:	035d16        	beqz	a13, 40381719 <gz_unpack+0x1b1>
403816e3:	a49a      	add.n	a10, a4, a9
403816e5:	c0cae0        	sub	a12, a10, a14
403816e8:	99da      	add.n	a9, a9, a13
403816ea:	60e090        	neg	a14, a9
403816ed:	3f0c      	movi.n	a15, 3
403816ef:	10eef0        	and	a14, a14, a15
403816f2:	000086        	j	403816f8 <gz_unpack+0x190>
403816f5:	0020f0        	nop
403816f8:	0afd      	mov.n	a15, a10
403816fa:	098d76        	loop	a13, 40381707 <gz_unpack+0x19f>
403816fd:	000c72        	l8ui	a7, a12, 0
40381700:	cc1b      	addi.n	a12, a12, 1
40381702:	004f72        	s8i	a7, a15, 0
40381705:	ff1b      	addi.n	a15, a15, 1
40381707:	00be16        	beqz	a14, 40381716 <gz_unpack+0x1ae>
4038170a:	070c      	movi.n	a7, 0
4038170c:	004f72        	s8i	a7, a15, 0
4038170f:	ff1b      	addi.n	a15, a15, 1
40381711:	ee0b      	addi.n	a14, a14, -1
40381713:	ff5e56        	bnez	a14, 4038170c <gz_unpack+0x1a4>
40381716:	ff9cc6        	j	4038158d <gz_unpack+0x25>
40381719:	dd0b      	addi.n	a13, a13, -1
4038171b:	60e0e0        	neg	a14, a14
4038171e:	000186        	j	40381728 <gz_unpack+0x1c0>
40381721:	dd0b      	addi.n	a13, a13, -1
40381723:	991b      	addi.n	a9, a9, 1
40381725:	e64f16        	beqz	a15, 4038158d <gz_unpack+0x25>
40381728:	10a9b0        	and	a10, a9, a11
4038172b:	f4aa      	add.n	a15, a4, a10
4038172d:	ae9a      	add.n	a10, a14, a9
4038172f:	a4aa      	add.n	a10, a4, a10
40381731:	000a72        	l8ui	a7, a10, 0
40381734:	14a090        	extui	a10, a9, 0, 2
40381737:	003a56        	bnez	a10, 4038173e <gz_unpack+0x1d6>
4038173a:	0a0c      	movi.n	a10, 0
4038173c:	0fa9      	s32i.n	a10, a15, 0
4038173e:	004f72        	s8i	a7, a15, 0
40381741:	0a0c      	movi.n	a10, 0
40381743:	0cfd      	mov.n	a15, a12
40381745:	d89da7        	bne	a13, a10, 40381721 <gz_unpack+0x1b9>
40381748:	0afd      	mov.n	a15, a10
4038174a:	fff4c6        	j	40381721 <gz_unpack+0x1b9>
4038174d:	aefa      	add.n	a10, a14, a15
4038174f:	41d2a0        	srli	a13, a10, 2
40381752:	dd0b      	addi.n	a13, a13, -1
40381754:	14a0a0        	extui	a10, a10, 0, 2
40381757:	aa4b      	addi.n	a10, a10, 4
40381759:	401d00        	ssl	a13
4038175c:	a1aa00        	sll	a10, a10
4038175f:	01a9      	s32i.n	a10, a1, 0
40381761:	41a580        	srli	a10, a8, 5
40381764:	a02a20        	addx4	a2, a10, a2
40381767:	0268      	l32i.n	a6, a2, 0
40381769:	44a080        	extui	a10, a8, 0, 5
4038176c:	400a00        	ssr	a10
4038176f:	916060        	srl	a6, a6
40381772:	5ada      	add.n	a5, a10, a13
40381774:	172c      	movi.n	a7, 33
40381776:	0f3577        	bltu	a5, a7, 40381789 <gz_unpack+0x221>
40381779:	072c      	movi.n	a7, 32
4038177b:	c0a7a0        	sub	a10, a7, a10
4038177e:	1278      	l32i.n	a7, a2, 4
40381780:	401a00        	ssl	a10
40381783:	a1a700        	sll	a10, a7
40381786:	2066a0        	or	a6, a6, a10
40381789:	401d00        	ssl	a13
4038178c:	a1ac00        	sll	a10, a12
4038178f:	aa0b      	addi.n	a10, a10, -1
40381791:	10a6a0        	and	a10, a6, a10
40381794:	01d8      	l32i.n	a13, a1, 0
40381796:	adaa      	add.n	a10, a13, a10
40381798:	da3b      	addi.n	a13, a10, 3
4038179a:	4158      	l32i.n	a5, a1, 16
4038179c:	3128      	l32i.n	a2, a1, 12
4038179e:	2168      	l32i.n	a6, a1, 8
403817a0:	f7aea2        	movi	a10, 0xfffffef7
403817a3:	aeaa      	add.n	a10, a14, a10
403817a5:	471c      	movi.n	a7, 20
403817a7:	02ba77        	bgeu	a10, a7, 403817ad <gz_unpack+0x245>
403817aa:	ff9246        	j	403815f7 <gz_unpack+0x8f>
403817ad:	ff93c6        	j	40381600 <gz_unpack+0x98>
403817b0:	020c      	movi.n	a2, 0
403817b2:	f01d      	retw.n
403817b4:	0b0c      	movi.n	a11, 0
403817b6:	1a0c      	movi.n	a10, 1
403817b8:	0acd      	mov.n	a12, a10
403817ba:	111597        	beq	a5, a9, 403817cf <gz_unpack+0x267>
403817bd:	0bcd      	mov.n	a12, a11
403817bf:	419330        	srli	a9, a3, 3
403817c2:	887b      	addi.n	a8, a8, 7
403817c4:	418380        	srli	a8, a8, 3
403817c7:	0f9897        	bne	a8, a9, 403817da <gz_unpack+0x272>
403817ca:	102ca0        	and	a2, a12, a10
403817cd:	f01d      	retw.n
403817cf:	419330        	srli	a9, a3, 3
403817d2:	887b      	addi.n	a8, a8, 7
403817d4:	418380        	srli	a8, a8, 3
403817d7:	ef1897        	beq	a8, a9, 403817ca <gz_unpack+0x262>
403817da:	0bad      	mov.n	a10, a11
403817dc:	102ca0        	and	a2, a12, a10
403817df:	f01d      	retw.n
403817e1:	000000        	ill

403817e4 <gz_decode>:
403817e4:	006136        	entry	a1, 48
403817e7:	ecc382        	addi	a8, a3, -20
403817ea:	fe1491        	l32r	a9, 4038103c <run+0xffc> (1fec <corpus-0x3fc9e014>)
403817ed:	02b987        	bgeu	a9, a8, 403817f3 <gz_decode+0xf>
403817f0:	002106        	j	40381878 <gz_decode+0x94>
403817f3:	0268      	l32i.n	a6, a2, 0
403817f5:	0b5c      	movi.n	a11, 80
403817f7:	3c0c      	movi.n	a12, 3
403817f9:	fe1171        	l32r	a7, 40381040 <run+0x1000> (403818f8 <gz_get>)
403817fc:	02ad      	mov.n	a10, a2
403817fe:	0007e0        	callx8	a7
40381801:	fe0681        	l32r	a8, 4038101c <run+0xfdc> (88b1f <corpus-0x3fc174e1>)
40381804:	709687        	bne	a6, a8, 40381878 <gz_decode+0x94>
40381807:	6d3a66        	bnei	a10, 3, 40381878 <gz_decode+0x94>
4038180a:	086c      	movi.n	a8, -32
4038180c:	b0b380        	addx8	a11, a3, a8
4038180f:	061c      	movi.n	a6, 16
40381811:	02ad      	mov.n	a10, a2
40381813:	06cd      	mov.n	a12, a6
40381815:	0007e0        	callx8	a7
40381818:	21a9      	s32i.n	a10, a1, 8
4038181a:	087c      	movi.n	a8, -16
4038181c:	b0b380        	addx8	a11, a3, a8
4038181f:	02ad      	mov.n	a10, a2
40381821:	06cd      	mov.n	a12, a6
40381823:	0007e0        	callx8	a7
40381826:	2198      	l32i.n	a9, a1, 8
40381828:	fdfc81        	l32r	a8, 40381018 <run+0xfd8> (1000 <corpus-0x3fc9f000>)
4038182b:	493897        	bltu	a8, a9, 40381878 <gz_decode+0x94>
4038182e:	046a56        	bnez	a10, 40381878 <gz_decode+0x94>
40381831:	c0af82        	movi	a8, -64
40381834:	b06380        	addx8	a6, a3, a8
40381837:	fe0381        	l32r	a8, 40381044 <run+0x1004> (40381568 <gz_unpack>)
4038183a:	02ad      	mov.n	a10, a2
4038183c:	06bd      	mov.n	a11, a6
4038183e:	04cd      	mov.n	a12, a4
40381840:	093d      	mov.n	a3, a9
40381842:	03dd      	mov.n	a13, a3
40381844:	0008e0        	callx8	a8
40381847:	02da16        	beqz	a10, 40381878 <gz_decode+0x94>
4038184a:	0c1c      	movi.n	a12, 16
4038184c:	01c9      	s32i.n	a12, a1, 0
4038184e:	02ad      	mov.n	a10, a2
40381850:	06bd      	mov.n	a11, a6
40381852:	0007e0        	callx8	a7
40381855:	11a9      	s32i.n	a10, a1, 4
40381857:	10c6b2        	addi	a11, a6, 16
4038185a:	02ad      	mov.n	a10, a2
4038185c:	01c8      	l32i.n	a12, a1, 0
4038185e:	0007e0        	callx8	a7
40381861:	118a00        	slli	a8, a10, 16
40381864:	1198      	l32i.n	a9, a1, 4
40381866:	207980        	or	a7, a9, a8
40381869:	fdef81        	l32r	a8, 40381028 <run+0xfe8> (40381048 <gz_crc>)
4038186c:	04ad      	mov.n	a10, a4
4038186e:	03bd      	mov.n	a11, a3
40381870:	05cd      	mov.n	a12, a5
40381872:	0008e0        	callx8	a8
40381875:	031a77        	beq	a10, a7, 4038187c <gz_decode+0x98>
40381878:	020c      	movi.n	a2, 0
4038187a:	f01d      	retw.n
4038187c:	120c      	movi.n	a2, 1
4038187e:	f01d      	retw.n

40381880 <gz_byte>:
40381880:	004136        	entry	a1, 32
40381883:	823a      	add.n	a8, a2, a3
40381885:	000822        	l8ui	a2, a8, 0
40381888:	f01d      	retw.n
	...

4038188c <gz_put>:
4038188c:	004136        	entry	a1, 32
4038188f:	449030        	extui	a9, a3, 0, 5
40381892:	418530        	srli	a8, a3, 5
40381895:	a08820        	addx4	a8, a8, a2
40381898:	003956        	bnez	a9, 4038189f <gz_put+0x13>
4038189b:	0a0c      	movi.n	a10, 0
4038189d:	08a9      	s32i.n	a10, a8, 0
4038189f:	401900        	ssl	a9
403818a2:	a1a400        	sll	a10, a4
403818a5:	08b8      	l32i.n	a11, a8, 0
403818a7:	20aba0        	or	a10, a11, a10
403818aa:	08a9      	s32i.n	a10, a8, 0
403818ac:	a95a      	add.n	a10, a9, a5
403818ae:	1b2c      	movi.n	a11, 33
403818b0:	0c3ab7        	bltu	a10, a11, 403818c0 <gz_put+0x34>
403818b3:	0a2c      	movi.n	a10, 32
403818b5:	c09a90        	sub	a9, a10, a9
403818b8:	400900        	ssr	a9
403818bb:	919040        	srl	a9, a4
403818be:	1899      	s32i.n	a9, a8, 4
403818c0:	235a      	add.n	a2, a3, a5
403818c2:	f01d      	retw.n

403818c4 <gz_match>:
403818c4:	004136        	entry	a1, 32
403818c7:	25b357        	bgeu	a3, a5, 403818f0 <gz_match+0x2c>
403818ca:	924a      	add.n	a9, a2, a4
403818cc:	a23a      	add.n	a10, a2, a3
403818ce:	180c      	movi.n	a8, 1
403818d0:	01a1b2        	movi	a11, 0x101
403818d3:	082d      	mov.n	a2, a8
403818d5:	820b      	addi.n	a8, a2, -1
403818d7:	c98a      	add.n	a12, a9, a8
403818d9:	000cc2        	l8ui	a12, a12, 0
403818dc:	da8a      	add.n	a13, a10, a8
403818de:	000dd2        	l8ui	a13, a13, 0
403818e1:	0f9dc7        	bne	a13, a12, 403818f4 <gz_match+0x30>
403818e4:	063b27        	bltu	a11, a2, 403818ee <gz_match+0x2a>
403818e7:	c32a      	add.n	a12, a3, a2
403818e9:	821b      	addi.n	a8, a2, 1
403818eb:	e43c57        	bltu	a12, a5, 403818d3 <gz_match+0xf>
403818ee:	f01d      	retw.n
403818f0:	020c      	movi.n	a2, 0
403818f2:	f01d      	retw.n
403818f4:	082d      	mov.n	a2, a8
403818f6:	f01d      	retw.n

403818f8 <gz_get>:
403818f8:	004136        	entry	a1, 32
403818fb:	418530        	srli	a8, a3, 5
403818fe:	a09820        	addx4	a9, a8, a2
40381901:	0988      	l32i.n	a8, a9, 0
40381903:	44a030        	extui	a10, a3, 0, 5
40381906:	400a00        	ssr	a10
40381909:	918080        	srl	a8, a8
4038190c:	ba4a      	add.n	a11, a10, a4
4038190e:	1c2c      	movi.n	a12, 33
40381910:	0f3bc7        	bltu	a11, a12, 40381923 <gz_get+0x2b>
40381913:	0b2c      	movi.n	a11, 32
40381915:	c0aba0        	sub	a10, a11, a10
40381918:	1998      	l32i.n	a9, a9, 4
4038191a:	401a00        	ssl	a10
4038191d:	a19900        	sll	a9, a9
40381920:	208890        	or	a8, a8, a9
40381923:	190c      	movi.n	a9, 1
40381925:	401400        	ssl	a4
40381928:	a19900        	sll	a9, a9
4038192b:	990b      	addi.n	a9, a9, -1
4038192d:	102890        	and	a2, a8, a9
40381930:	f01d      	retw.n
	...

40381934 <gz_read_length>:
40381934:	004136        	entry	a1, 32
40381937:	1da182        	movi	a8, 0x11d
4038193a:	049487        	bne	a4, a8, 40381942 <gz_read_length+0xe>
4038193d:	02a122        	movi	a2, 0x102
40381940:	f01d      	retw.n
40381942:	09a182        	movi	a8, 0x109
40381945:	06b487        	bgeu	a4, a8, 4038194f <gz_read_length+0x1b>
40381948:	02af82        	movi	a8, -254
4038194b:	248a      	add.n	a2, a4, a8
4038194d:	f01d      	retw.n
4038194f:	ffae82        	movi	a8, 0xfffffeff
40381952:	948a      	add.n	a9, a4, a8
40381954:	418290        	srli	a8, a9, 2
40381957:	880b      	addi.n	a8, a8, -1
40381959:	149090        	extui	a9, a9, 0, 2
4038195c:	994b      	addi.n	a9, a9, 4
4038195e:	401800        	ssl	a8
40381961:	a19900        	sll	a9, a9
40381964:	41a530        	srli	a10, a3, 5
40381967:	a0ba20        	addx4	a11, a10, a2
4038196a:	0ba8      	l32i.n	a10, a11, 0
4038196c:	44c030        	extui	a12, a3, 0, 5
4038196f:	400c00        	ssr	a12
40381972:	91a0a0        	srl	a10, a10
40381975:	dc8a      	add.n	a13, a12, a8
40381977:	1e2c      	movi.n	a14, 33
40381979:	0f3de7        	bltu	a13, a14, 4038198c <gz_read_length+0x58>
4038197c:	0d2c      	movi.n	a13, 32
4038197e:	c0cdc0        	sub	a12, a13, a12
40381981:	1bb8      	l32i.n	a11, a11, 4
40381983:	401c00        	ssl	a12
40381986:	a1bb00        	sll	a11, a11
40381989:	20aab0        	or	a10, a10, a11
4038198c:	1b0c      	movi.n	a11, 1
4038198e:	401800        	ssl	a8
40381991:	a18b00        	sll	a8, a11
40381994:	880b      	addi.n	a8, a8, -1
40381996:	108a80        	and	a8, a10, a8
40381999:	898a      	add.n	a8, a9, a8
4038199b:	283b      	addi.n	a2, a8, 3
4038199d:	f01d      	retw.n
