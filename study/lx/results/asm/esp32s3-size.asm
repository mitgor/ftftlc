
build/lx/esp32s3-size.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6cfe7c> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6cfe80> (3fcd0000 <scratch+0x1fe7c>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca4164 	
40380028:	3fcb0184 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca4160 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca4164 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb0184 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0184 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	0141e5        	call8	4038147c <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0184 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	016ee5        	call8	4038175c <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca4160 <finished>)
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
4038100f:	120c00        	andbc	b0, b12, b0
40381012:	4038      	l32i.n	a3, a0, 16
40381014:	a4          	.byte	0xa4
40381015:	12          	.byte	0x12
40381016:	4038      	l32i.n	a3, a0, 16
40381018:	001000        	movsp	a0, a0
4038101b:	8b1f00        	moveqz.s	f1, f15, a0
4038101e:	0008      	l32i.n	a0, a0, 0
40381020:	00          	.byte	00
40381021:	8c0000ff 	ee.ldf.128.xp	f8, f1, f0, f0, a15, a0
40381025:	13          	.byte	0x13
40381026:	4038      	l32i.n	a3, a0, 16
40381028:	1048      	l32i.n	a4, a0, 4
4038102a:	4038      	l32i.n	a3, a0, 16
4038102c:	04          	.byte	0x4
4038102d:	3818      	l32i.n	a1, a8, 12
4038102f:	412040        	srli	a2, a4, 0
40381032:	3fca      	add.n	a3, a15, a12
40381034:	0fffffff 	ee.vmulas.s16.accx.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
40381038:	1fffffff 	ee.vmulas.s16.qacc.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
4038103c:	1fec      	bnez.n	a15, 40381061 <gz_crc+0x19>
4038103e:	00          	.byte	00
4038103f:	187000        	lsxp	f7, a0, a0
40381042:	4038      	l32i.n	a3, a0, 16
40381044:	f4          	.byte	0xf4
40381045:	403814        	ee.ld.qacc_l.l.128.ip	a1, 0xfffffb80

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
40381182:	0cb487        	bgeu	a4, a8, 40381192 <gz_symbol+0x16>
40381185:	ff9f81        	l32r	a8, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381188:	848a      	add.n	a8, a4, a8
4038118a:	300882        	l8ui	a8, a8, 48
4038118d:	890c      	movi.n	a9, 8
4038118f:	000cc6        	j	403811c6 <gz_symbol+0x4a>
40381192:	14f4f6        	bgeui	a4, 0x100, 403811aa <gz_symbol+0x2e>
40381195:	ff9b81        	l32r	a8, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381198:	848a      	add.n	a8, a4, a8
4038119a:	000882        	l8ui	a8, a8, 0
4038119d:	1188f0        	slli	a8, a8, 1
403811a0:	190c      	movi.n	a9, 1
403811a2:	208890        	or	a8, a8, a9
403811a5:	990c      	movi.n	a9, 9
403811a7:	0006c6        	j	403811c6 <gz_symbol+0x4a>
403811aa:	18a182        	movi	a8, 0x118
403811ad:	44b487        	bgeu	a4, a8, 403811f5 <gz_symbol+0x79>
403811b0:	ffd482        	addmi	a8, a4, 0xffffff00
403811b3:	ffa092        	movi	a9, 255
403811b6:	108890        	and	a8, a8, a9
403811b9:	ff9291        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403811bc:	898a      	add.n	a8, a9, a8
403811be:	000882        	l8ui	a8, a8, 0
403811c1:	418180        	srli	a8, a8, 1
403811c4:	790c      	movi.n	a9, 7
403811c6:	41a530        	srli	a10, a3, 5
403811c9:	a0aa20        	addx4	a10, a10, a2
403811cc:	44b030        	extui	a11, a3, 0, 5
403811cf:	01cb16        	beqz	a11, 403811ef <gz_symbol+0x73>
403811d2:	0ac8      	l32i.n	a12, a10, 0
403811d4:	401b00        	ssl	a11
403811d7:	a1d800        	sll	a13, a8
403811da:	20ccd0        	or	a12, a12, a13
403811dd:	0ac9      	s32i.n	a12, a10, 0
403811df:	0d2c      	movi.n	a13, 32
403811e1:	c0bdb0        	sub	a11, a13, a11
403811e4:	09bb97        	bgeu	a11, a9, 403811f1 <gz_symbol+0x75>
403811e7:	91d080        	srl	a13, a8
403811ea:	1ad9      	s32i.n	a13, a10, 4
403811ec:	000046        	j	403811f1 <gz_symbol+0x75>
403811ef:	0a89      	s32i.n	a8, a10, 0
403811f1:	239a      	add.n	a2, a3, a9
403811f3:	f01d      	retw.n
403811f5:	a8c482        	addi	a8, a4, -88
403811f8:	ffa092        	movi	a9, 255
403811fb:	108890        	and	a8, a8, a9
403811fe:	ff8191        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381201:	898a      	add.n	a8, a9, a8
40381203:	000882        	l8ui	a8, a8, 0
40381206:	ffe0c6        	j	4038118d <gz_symbol+0x11>
40381209:	000000        	ill

4038120c <gz_length>:
4038120c:	004136        	entry	a1, 32
4038120f:	02a182        	movi	a8, 0x102
40381212:	059487        	bne	a4, a8, 4038121b <gz_length+0xf>
40381215:	1da1c2        	movi	a12, 0x11d
40381218:	000286        	j	40381226 <gz_length+0x1a>
4038121b:	fdc462        	addi	a6, a4, -3
4038121e:	1286f6        	bgeui	a6, 8, 40381234 <gz_length+0x28>
40381221:	fea082        	movi	a8, 254
40381224:	c48a      	add.n	a12, a4, a8
40381226:	ff7881        	l32r	a8, 40381008 <run+0xfc8> (4038117c <gz_symbol>)
40381229:	02ad      	mov.n	a10, a2
4038122b:	03bd      	mov.n	a11, a3
4038122d:	0008e0        	callx8	a8
40381230:	0a2d      	mov.n	a2, a10
40381232:	f01d      	retw.n
40381234:	418160        	srli	a8, a6, 1
40381237:	150c      	movi.n	a5, 1
40381239:	057d      	mov.n	a7, a5
4038123b:	0c88b6        	bltui	a8, 8, 4038124b <gz_length+0x3f>
4038123e:	081c      	movi.n	a8, 16
40381240:	208680        	or	a8, a6, a8
40381243:	40f880        	nsau	a8, a8
40381246:	d91c      	movi.n	a9, 29
40381248:	c07980        	sub	a7, a9, a8
4038124b:	400700        	ssr	a7
4038124e:	918060        	srl	a8, a6
40381251:	a08780        	addx4	a8, a7, a8
40381254:	01a192        	movi	a9, 0x101
40381257:	c89a      	add.n	a12, a8, a9
40381259:	ff6b81        	l32r	a8, 40381008 <run+0xfc8> (4038117c <gz_symbol>)
4038125c:	02ad      	mov.n	a10, a2
4038125e:	03bd      	mov.n	a11, a3
40381260:	0008e0        	callx8	a8
40381263:	401700        	ssl	a7
40381266:	a18500        	sll	a8, a5
40381269:	880b      	addi.n	a8, a8, -1
4038126b:	108680        	and	a8, a6, a8
4038126e:	44b0a0        	extui	a11, a10, 0, 5
40381271:	4195a0        	srli	a9, a10, 5
40381274:	a09920        	addx4	a9, a9, a2
40381277:	003b56        	bnez	a11, 4038127e <gz_length+0x72>
4038127a:	0c0c      	movi.n	a12, 0
4038127c:	09c9      	s32i.n	a12, a9, 0
4038127e:	401b00        	ssl	a11
40381281:	a1c800        	sll	a12, a8
40381284:	09d8      	l32i.n	a13, a9, 0
40381286:	20cdc0        	or	a12, a13, a12
40381289:	09c9      	s32i.n	a12, a9, 0
4038128b:	cb7a      	add.n	a12, a11, a7
4038128d:	1d2c      	movi.n	a13, 33
4038128f:	0c3cd7        	bltu	a12, a13, 4038129f <gz_length+0x93>
40381292:	0c2c      	movi.n	a12, 32
40381294:	c0bcb0        	sub	a11, a12, a11
40381297:	400b00        	ssr	a11
4038129a:	918080        	srl	a8, a8
4038129d:	1989      	s32i.n	a8, a9, 4
4038129f:	2a7a      	add.n	a2, a10, a7
403812a1:	f01d      	retw.n
	...

403812a4 <gz_distance>:
403812a4:	004136        	entry	a1, 32
403812a7:	940b      	addi.n	a9, a4, -1
403812a9:	3d49f6        	bgeui	a9, 4, 403812ea <gz_distance+0x46>
403812ac:	ffa082        	movi	a8, 255
403812af:	108980        	and	a8, a9, a8
403812b2:	ff5491        	l32r	a9, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
403812b5:	898a      	add.n	a8, a9, a8
403812b7:	000882        	l8ui	a8, a8, 0
403812ba:	418380        	srli	a8, a8, 3
403812bd:	419530        	srli	a9, a3, 5
403812c0:	a09920        	addx4	a9, a9, a2
403812c3:	44a030        	extui	a10, a3, 0, 5
403812c6:	01aa16        	beqz	a10, 403812e4 <gz_distance+0x40>
403812c9:	09b8      	l32i.n	a11, a9, 0
403812cb:	401a00        	ssl	a10
403812ce:	a1c800        	sll	a12, a8
403812d1:	20bbc0        	or	a11, a11, a12
403812d4:	09b9      	s32i.n	a11, a9, 0
403812d6:	e4caa2        	addi	a10, a10, -28
403812d9:	009a96        	bltz	a10, 403812e6 <gz_distance+0x42>
403812dc:	91c080        	srl	a12, a8
403812df:	19c9      	s32i.n	a12, a9, 4
403812e1:	000046        	j	403812e6 <gz_distance+0x42>
403812e4:	0989      	s32i.n	a8, a9, 0
403812e6:	235b      	addi.n	a2, a3, 5
403812e8:	f01d      	retw.n
403812ea:	418190        	srli	a8, a9, 1
403812ed:	0f48b6        	bltui	a8, 4, 40381300 <gz_distance+0x5c>
403812f0:	880c      	movi.n	a8, 8
403812f2:	208980        	or	a8, a9, a8
403812f5:	40f880        	nsau	a8, a8
403812f8:	ea1c      	movi.n	a10, 30
403812fa:	c08a80        	sub	a8, a10, a8
403812fd:	000046        	j	40381302 <gz_distance+0x5e>
40381300:	180c      	movi.n	a8, 1
40381302:	400800        	ssr	a8
40381305:	91a090        	srl	a10, a9
40381308:	90a8a0        	addx2	a10, a8, a10
4038130b:	ffa0b2        	movi	a11, 255
4038130e:	10aab0        	and	a10, a10, a11
40381311:	ff3cb1        	l32r	a11, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
40381314:	abaa      	add.n	a10, a11, a10
40381316:	000aa2        	l8ui	a10, a10, 0
40381319:	41c3a0        	srli	a12, a10, 3
4038131c:	44d030        	extui	a13, a3, 0, 5
4038131f:	41a530        	srli	a10, a3, 5
40381322:	a0ea20        	addx4	a14, a10, a2
40381325:	0b0c      	movi.n	a11, 0
40381327:	001d56        	bnez	a13, 4038132c <gz_distance+0x88>
4038132a:	0eb9      	s32i.n	a11, a14, 0
4038132c:	401d00        	ssl	a13
4038132f:	a1ac00        	sll	a10, a12
40381332:	0ef8      	l32i.n	a15, a14, 0
40381334:	20afa0        	or	a10, a15, a10
40381337:	0ea9      	s32i.n	a10, a14, 0
40381339:	cf1c      	movi.n	a15, 28
4038133b:	0a2c      	movi.n	a10, 32
4038133d:	0a3df7        	bltu	a13, a15, 4038134b <gz_distance+0xa7>
40381340:	c0dad0        	sub	a13, a10, a13
40381343:	400d00        	ssr	a13
40381346:	91c0c0        	srl	a12, a12
40381349:	1ec9      	s32i.n	a12, a14, 4
4038134b:	1c0c      	movi.n	a12, 1
4038134d:	401800        	ssl	a8
40381350:	a1cc00        	sll	a12, a12
40381353:	cc0b      	addi.n	a12, a12, -1
40381355:	10c9c0        	and	a12, a9, a12
40381358:	935b      	addi.n	a9, a3, 5
4038135a:	44e090        	extui	a14, a9, 0, 5
4038135d:	41d590        	srli	a13, a9, 5
40381360:	a0dd20        	addx4	a13, a13, a2
40381363:	001e56        	bnez	a14, 40381368 <gz_distance+0xc4>
40381366:	0db9      	s32i.n	a11, a13, 0
40381368:	401e00        	ssl	a14
4038136b:	a1bc00        	sll	a11, a12
4038136e:	0df8      	l32i.n	a15, a13, 0
40381370:	20bfb0        	or	a11, a15, a11
40381373:	0db9      	s32i.n	a11, a13, 0
40381375:	be8a      	add.n	a11, a14, a8
40381377:	1f2c      	movi.n	a15, 33
40381379:	0a3bf7        	bltu	a11, a15, 40381387 <gz_distance+0xe3>
4038137c:	c0aae0        	sub	a10, a10, a14
4038137f:	400a00        	ssr	a10
40381382:	91a0c0        	srl	a10, a12
40381385:	1da9      	s32i.n	a10, a13, 4
40381387:	298a      	add.n	a2, a9, a8
40381389:	f01d      	retw.n
	...

4038138c <gz_block>:
4038138c:	006136        	entry	a1, 48
4038138f:	00a182        	movi	a8, 0x100
40381392:	3159      	s32i.n	a5, a1, 12
40381394:	059d      	mov.n	a9, a5
40381396:	000086        	j	4038139c <gz_block+0x10>
40381399:	0020f0        	nop
4038139c:	0a0c      	movi.n	a10, 0
4038139e:	0a8876        	loop	a8, 403813ac <gz_block+0x20>
403813a1:	09a9      	s32i.n	a10, a9, 0
403813a3:	19a9      	s32i.n	a10, a9, 4
403813a5:	29a9      	s32i.n	a10, a9, 8
403813a7:	39a9      	s32i.n	a10, a9, 12
403813a9:	10c992        	addi	a9, a9, 16
403813ac:	2488      	l32i.n	a8, a4, 8
403813ae:	ff1791        	l32r	a9, 4038100c <run+0xfcc> (30000 <corpus-0x3fc70000>)
403813b1:	208890        	or	a8, a8, a9
403813b4:	2489      	s32i.n	a8, a4, 8
403813b6:	ff1461        	l32r	a6, 40381008 <run+0xfc8> (4038117c <gz_symbol>)
403813b9:	3b5c      	movi.n	a11, 83
403813bb:	0b0316        	beqz	a3, 4038146f <gz_block+0xe3>
403813be:	070c      	movi.n	a7, 0
403813c0:	fba082        	movi	a8, 251
403813c3:	2189      	s32i.n	a8, a1, 8
403813c5:	f81c      	movi.n	a8, 31
403813c7:	1189      	s32i.n	a8, a1, 4
403813c9:	972b      	addi.n	a9, a7, 2
403813cb:	827a      	add.n	a8, a2, a7
403813cd:	023937        	bltu	a9, a3, 403813d3 <gz_block+0x47>
403813d0:	002246        	j	4038145d <gz_block+0xd1>
403813d3:	000892        	l8ui	a9, a8, 0
403813d6:	21a8      	l32i.n	a10, a1, 8
403813d8:	8299a0        	mull	a9, a9, a10
403813db:	0208a2        	l8ui	a10, a8, 2
403813de:	99aa      	add.n	a9, a9, a10
403813e0:	0108a2        	l8ui	a10, a8, 1
403813e3:	11c8      	l32i.n	a12, a1, 4
403813e5:	82aac0        	mull	a10, a10, a12
403813e8:	99aa      	add.n	a9, a9, a10
403813ea:	949090        	extui	a9, a9, 0, 10
403813ed:	31a8      	l32i.n	a10, a1, 12
403813ef:	a0a9a0        	addx4	a10, a9, a10
403813f2:	0a58      	l32i.n	a5, a10, 0
403813f4:	971b      	addi.n	a9, a7, 1
403813f6:	0a99      	s32i.n	a9, a10, 0
403813f8:	061516        	beqz	a5, 4038145d <gz_block+0xd1>
403813fb:	a52a      	add.n	a10, a5, a2
403813fd:	aa0b      	addi.n	a10, a10, -1
403813ff:	0008c2        	l8ui	a12, a8, 0
40381402:	000ad2        	l8ui	a13, a10, 0
40381405:	549cd7        	bne	a12, a13, 4038145d <gz_block+0xd1>
40381408:	51b937        	bgeu	a9, a3, 4038145d <gz_block+0xd1>
4038140b:	c09390        	sub	a9, a3, a9
4038140e:	01a1c2        	movi	a12, 0x101
40381411:	6399c0        	minu	a9, a9, a12
40381414:	0acd      	mov.n	a12, a10
40381416:	000086        	j	4038141c <gz_block+0x90>
40381419:	0020f0        	nop
4038141c:	08dd      	mov.n	a13, a8
4038141e:	0c8976        	loop	a9, 4038142e <gz_block+0xa2>
40381421:	010de2        	l8ui	a14, a13, 1
40381424:	010cf2        	l8ui	a15, a12, 1
40381427:	dd1b      	addi.n	a13, a13, 1
40381429:	019ef7        	bne	a14, a15, 4038142e <gz_block+0xa2>
4038142c:	cc1b      	addi.n	a12, a12, 1
4038142e:	c09ca0        	sub	a9, a12, a10
40381431:	c91b      	addi.n	a12, a9, 1
40381433:	290c      	movi.n	a9, 2
40381435:	24b9c7        	bgeu	a9, a12, 4038145d <gz_block+0xd1>
40381438:	fef681        	l32r	a8, 40381010 <run+0xfd0> (4038120c <gz_length>)
4038143b:	04ad      	mov.n	a10, a4
4038143d:	01c9      	s32i.n	a12, a1, 0
4038143f:	0008e0        	callx8	a8
40381442:	0abd      	mov.n	a11, a10
40381444:	c08750        	sub	a8, a7, a5
40381447:	c81b      	addi.n	a12, a8, 1
40381449:	fef281        	l32r	a8, 40381014 <run+0xfd4> (403812a4 <gz_distance>)
4038144c:	04ad      	mov.n	a10, a4
4038144e:	0008e0        	callx8	a8
40381451:	0abd      	mov.n	a11, a10
40381453:	0188      	l32i.n	a8, a1, 0
40381455:	778a      	add.n	a7, a7, a8
40381457:	14b737        	bgeu	a7, a3, 4038146f <gz_block+0xe3>
4038145a:	ffdac6        	j	403813c9 <gz_block+0x3d>
4038145d:	771b      	addi.n	a7, a7, 1
4038145f:	0008c2        	l8ui	a12, a8, 0
40381462:	04ad      	mov.n	a10, a4
40381464:	0006e0        	callx8	a6
40381467:	0abd      	mov.n	a11, a10
40381469:	02b737        	bgeu	a7, a3, 4038146f <gz_block+0xe3>
4038146c:	ffd646        	j	403813c9 <gz_block+0x3d>
4038146f:	00a1c2        	movi	a12, 0x100
40381472:	04ad      	mov.n	a10, a4
40381474:	0006e0        	callx8	a6
40381477:	0a2d      	mov.n	a2, a10
40381479:	f01d      	retw.n
	...

4038147c <gz_encode>:
4038147c:	004136        	entry	a1, 32
4038147f:	fee681        	l32r	a8, 40381018 <run+0xfd8> (1000 <corpus-0x3fc9f000>)
40381482:	03b837        	bgeu	a8, a3, 40381489 <gz_encode+0xd>
40381485:	020c      	movi.n	a2, 0
40381487:	f01d      	retw.n
40381489:	070c      	movi.n	a7, 0
4038148b:	1479      	s32i.n	a7, a4, 4
4038148d:	fee381        	l32r	a8, 4038101c <run+0xfdc> (88b1f <corpus-0x3fc174e1>)
40381490:	0489      	s32i.n	a8, a4, 0
40381492:	fee381        	l32r	a8, 40381020 <run+0xfe0> (ff00 <corpus-0x3fc90100>)
40381495:	2489      	s32i.n	a8, a4, 8
40381497:	fee381        	l32r	a8, 40381024 <run+0xfe4> (4038138c <gz_block>)
4038149a:	02ad      	mov.n	a10, a2
4038149c:	03bd      	mov.n	a11, a3
4038149e:	04cd      	mov.n	a12, a4
403814a0:	05dd      	mov.n	a13, a5
403814a2:	0008e0        	callx8	a8
403814a5:	6a7b      	addi.n	a6, a10, 7
403814a7:	fee081        	l32r	a8, 40381028 <run+0xfe8> (40381048 <gz_crc>)
403814aa:	02ad      	mov.n	a10, a2
403814ac:	03bd      	mov.n	a11, a3
403814ae:	05cd      	mov.n	a12, a5
403814b0:	0008e0        	callx8	a8
403814b3:	0a5d      	mov.n	a5, a10
403814b5:	887c      	movi.n	a8, -8
403814b7:	10b680        	and	a11, a6, a8
403814ba:	f4c050        	extui	a12, a5, 0, 16
403814bd:	061c      	movi.n	a6, 16
403814bf:	fedb21        	l32r	a2, 4038102c <run+0xfec> (40381804 <gz_put>)
403814c2:	04ad      	mov.n	a10, a4
403814c4:	06dd      	mov.n	a13, a6
403814c6:	0002e0        	callx8	a2
403814c9:	0abd      	mov.n	a11, a10
403814cb:	400600        	ssr	a6
403814ce:	91c050        	srl	a12, a5
403814d1:	04ad      	mov.n	a10, a4
403814d3:	06dd      	mov.n	a13, a6
403814d5:	0002e0        	callx8	a2
403814d8:	0abd      	mov.n	a11, a10
403814da:	04ad      	mov.n	a10, a4
403814dc:	03cd      	mov.n	a12, a3
403814de:	06dd      	mov.n	a13, a6
403814e0:	0002e0        	callx8	a2
403814e3:	0abd      	mov.n	a11, a10
403814e5:	04ad      	mov.n	a10, a4
403814e7:	07cd      	mov.n	a12, a7
403814e9:	06dd      	mov.n	a13, a6
403814eb:	0002e0        	callx8	a2
403814ee:	4123a0        	srli	a2, a10, 3
403814f1:	f01d      	retw.n
	...

403814f4 <gz_unpack>:
403814f4:	008136        	entry	a1, 64
403814f7:	056d      	mov.n	a6, a5
403814f9:	485c      	movi.n	a8, 84
403814fb:	02b387        	bgeu	a3, a8, 40381501 <gz_unpack+0xd>
403814fe:	008dc6        	j	40381739 <gz_unpack+0x245>
40381501:	090c      	movi.n	a9, 0
40381503:	385c      	movi.n	a8, 83
40381505:	fecaf1        	l32r	a15, 40381030 <run+0xff0> (3fca4120 <corpus+0x4120>)
40381508:	d70c      	movi.n	a7, 13
4038150a:	febe51        	l32r	a5, 40381004 <run+0xfc4> (3fca4000 <corpus+0x4000>)
4038150d:	3139      	s32i.n	a3, a1, 12
4038150f:	6169      	s32i.n	a6, a1, 24
40381511:	51f9      	s32i.n	a15, a1, 20
40381513:	4179      	s32i.n	a7, a1, 16
40381515:	7159      	s32i.n	a5, a1, 28
40381517:	2129      	s32i.n	a2, a1, 8
40381519:	41a380        	srli	a10, a8, 3
4038151c:	a2aa      	add.n	a10, a2, a10
4038151e:	001aa2        	l16ui	a10, a10, 0
40381521:	24b080        	extui	a11, a8, 0, 3
40381524:	400b00        	ssr	a11
40381527:	91a0a0        	srl	a10, a10
4038152a:	44b0a0        	extui	a11, a10, 0, 5
4038152d:	90bbf0        	addx2	a11, a11, a15
40381530:	001bb2        	l16ui	a11, a11, 0
40381533:	41dcb0        	srli	a13, a11, 12
40381536:	c0e7d0        	sub	a14, a7, a13
40381539:	34a5a0        	extui	a10, a10, 5, 4
4038153c:	a5aa      	add.n	a10, a5, a10
4038153e:	000aa2        	l8ui	a10, a10, 0
40381541:	400e00        	ssr	a14
40381544:	91a0a0        	srl	a10, a10
40381547:	abaa      	add.n	a10, a11, a10
40381549:	84a0a0        	extui	a10, a10, 0, 9
4038154c:	88da      	add.n	a8, a8, a13
4038154e:	febad1        	l32r	a13, 40381038 <run+0xff8> (1fffffff <corpus-0x1fca0001>)
40381551:	1ffaf6        	bgeui	a10, 0x100, 40381574 <gz_unpack+0x80>
40381554:	023967        	bltu	a9, a6, 4038155a <gz_unpack+0x66>
40381557:	007786        	j	40381739 <gz_unpack+0x245>
4038155a:	10b9d0        	and	a11, a9, a13
4038155d:	b4ba      	add.n	a11, a4, a11
4038155f:	14c090        	extui	a12, a9, 0, 2
40381562:	003c56        	bnez	a12, 40381569 <gz_unpack+0x75>
40381565:	0c0c      	movi.n	a12, 0
40381567:	0bc9      	s32i.n	a12, a11, 0
40381569:	004ba2        	s8i	a10, a11, 0
4038156c:	991b      	addi.n	a9, a9, 1
4038156e:	a73837        	bltu	a8, a3, 40381519 <gz_unpack+0x25>
40381571:	007106        	j	40381739 <gz_unpack+0x245>
40381574:	1da1b2        	movi	a11, 0x11d
40381577:	02bba7        	bgeu	a11, a10, 4038157d <gz_unpack+0x89>
4038157a:	006ec6        	j	40381739 <gz_unpack+0x245>
4038157d:	02fa66        	bnei	a10, 0x100, 40381583 <gz_unpack+0x8f>
40381580:	006e46        	j	4038173d <gz_unpack+0x249>
40381583:	1e0c      	movi.n	a14, 1
40381585:	ffae52        	movi	a5, 0xfffffeff
40381588:	1c2c      	movi.n	a12, 33
4038158a:	072c      	movi.n	a7, 32
4038158c:	059ab7        	bne	a10, a11, 40381595 <gz_unpack+0xa1>
4038158f:	02a1f2        	movi	a15, 0x102
40381592:	001706        	j	403815f2 <gz_unpack+0xfe>
40381595:	09a1b2        	movi	a11, 0x109
40381598:	07bab7        	bgeu	a10, a11, 403815a3 <gz_unpack+0xaf>
4038159b:	02afb2        	movi	a11, -254
4038159e:	faba      	add.n	a15, a10, a11
403815a0:	001386        	j	403815f2 <gz_unpack+0xfe>
403815a3:	ba5a      	add.n	a11, a10, a5
403815a5:	41f2b0        	srli	a15, a11, 2
403815a8:	ff0b      	addi.n	a15, a15, -1
403815aa:	14b0b0        	extui	a11, a11, 0, 2
403815ad:	bb4b      	addi.n	a11, a11, 4
403815af:	401f00        	ssl	a15
403815b2:	a1bb00        	sll	a11, a11
403815b5:	11b9      	s32i.n	a11, a1, 4
403815b7:	41b580        	srli	a11, a8, 5
403815ba:	a0bb20        	addx4	a11, a11, a2
403815bd:	01b9      	s32i.n	a11, a1, 0
403815bf:	0bb8      	l32i.n	a11, a11, 0
403815c1:	446080        	extui	a6, a8, 0, 5
403815c4:	400600        	ssr	a6
403815c7:	91b0b0        	srl	a11, a11
403815ca:	36fa      	add.n	a3, a6, a15
403815cc:	0f33c7        	bltu	a3, a12, 403815df <gz_unpack+0xeb>
403815cf:	c06760        	sub	a6, a7, a6
403815d2:	0138      	l32i.n	a3, a1, 0
403815d4:	1338      	l32i.n	a3, a3, 4
403815d6:	401600        	ssl	a6
403815d9:	a16300        	sll	a6, a3
403815dc:	20bb60        	or	a11, a11, a6
403815df:	401f00        	ssl	a15
403815e2:	a1fe00        	sll	a15, a14
403815e5:	ff0b      	addi.n	a15, a15, -1
403815e7:	10bbf0        	and	a11, a11, a15
403815ea:	11f8      	l32i.n	a15, a1, 4
403815ec:	bfba      	add.n	a11, a15, a11
403815ee:	fb3b      	addi.n	a15, a11, 3
403815f0:	3138      	l32i.n	a3, a1, 12
403815f2:	f7aeb2        	movi	a11, 0xfffffef7
403815f5:	baba      	add.n	a11, a10, a11
403815f7:	461c      	movi.n	a6, 20
403815f9:	08bb67        	bgeu	a11, a6, 40381605 <gz_unpack+0x111>
403815fc:	aa5a      	add.n	a10, a10, a5
403815fe:	41a2a0        	srli	a10, a10, 2
40381601:	8a8a      	add.n	a8, a10, a8
40381603:	880b      	addi.n	a8, a8, -1
40381605:	44b080        	extui	a11, a8, 0, 5
40381608:	41a580        	srli	a10, a8, 5
4038160b:	a06a20        	addx4	a6, a10, a2
4038160e:	06a8      	l32i.n	a10, a6, 0
40381610:	400b00        	ssr	a11
40381613:	91a0a0        	srl	a10, a10
40381616:	c51c      	movi.n	a5, 28
40381618:	0d3b57        	bltu	a11, a5, 40381629 <gz_unpack+0x135>
4038161b:	c0b7b0        	sub	a11, a7, a11
4038161e:	1668      	l32i.n	a6, a6, 4
40381620:	401b00        	ssl	a11
40381623:	a1b600        	sll	a11, a6
40381626:	20aab0        	or	a10, a10, a11
40381629:	44a0a0        	extui	a10, a10, 0, 5
4038162c:	ffa0b2        	movi	a11, 255
4038162f:	10aab0        	and	a10, a10, a11
40381632:	71b8      	l32i.n	a11, a1, 28
40381634:	abaa      	add.n	a10, a11, a10
40381636:	000aa2        	l8ui	a10, a10, 0
40381639:	41b3a0        	srli	a11, a10, 3
4038163c:	da1c      	movi.n	a10, 29
4038163e:	02bab7        	bgeu	a10, a11, 40381644 <gz_unpack+0x150>
40381641:	003d06        	j	40381739 <gz_unpack+0x245>
40381644:	885b      	addi.n	a8, a8, 5
40381646:	584bb6        	bltui	a11, 4, 403816a2 <gz_unpack+0x1ae>
40381649:	075d      	mov.n	a5, a7
4038164b:	41a1b0        	srli	a10, a11, 1
4038164e:	aa0b      	addi.n	a10, a10, -1
40381650:	04b0b0        	extui	a11, a11, 0, 1
40381653:	bb2b      	addi.n	a11, a11, 2
40381655:	401a00        	ssl	a10
40381658:	0c7d      	mov.n	a7, a12
4038165a:	02cd      	mov.n	a12, a2
4038165c:	a12b00        	sll	a2, a11
4038165f:	41b580        	srli	a11, a8, 5
40381662:	a06bc0        	addx4	a6, a11, a12
40381665:	06b8      	l32i.n	a11, a6, 0
40381667:	443080        	extui	a3, a8, 0, 5
4038166a:	400300        	ssr	a3
4038166d:	91b0b0        	srl	a11, a11
40381670:	c3aa      	add.n	a12, a3, a10
40381672:	0d3c77        	bltu	a12, a7, 40381683 <gz_unpack+0x18f>
40381675:	c0c530        	sub	a12, a5, a3
40381678:	1678      	l32i.n	a7, a6, 4
4038167a:	401c00        	ssl	a12
4038167d:	a1c700        	sll	a12, a7
40381680:	20bbc0        	or	a11, a11, a12
40381683:	3138      	l32i.n	a3, a1, 12
40381685:	6168      	l32i.n	a6, a1, 24
40381687:	88aa      	add.n	a8, a8, a10
40381689:	1c0c      	movi.n	a12, 1
4038168b:	401a00        	ssl	a10
4038168e:	a1ac00        	sll	a10, a12
40381691:	aa0b      	addi.n	a10, a10, -1
40381693:	10aba0        	and	a10, a11, a10
40381696:	a2aa      	add.n	a10, a2, a10
40381698:	7a1b      	addi.n	a7, a10, 1
4038169a:	2128      	l32i.n	a2, a1, 8
4038169c:	0cb977        	bgeu	a9, a7, 403816ac <gz_unpack+0x1b8>
4038169f:	002586        	j	40381739 <gz_unpack+0x245>
403816a2:	7b1b      	addi.n	a7, a11, 1
403816a4:	6168      	l32i.n	a6, a1, 24
403816a6:	02b977        	bgeu	a9, a7, 403816ac <gz_unpack+0x1b8>
403816a9:	002306        	j	40381739 <gz_unpack+0x245>
403816ac:	c0a690        	sub	a10, a6, a9
403816af:	02baf7        	bgeu	a10, a15, 403816b5 <gz_unpack+0x1c1>
403816b2:	0020c6        	j	40381739 <gz_unpack+0x245>
403816b5:	7158      	l32i.n	a5, a1, 28
403816b7:	074f16        	beqz	a15, 4038172f <gz_unpack+0x23b>
403816ba:	20a9f0        	or	a10, a9, a15
403816bd:	fe5db1        	l32r	a11, 40381034 <run+0xff4> (fffffff <corpus-0x2fca0001>)
403816c0:	3d3ba7        	bltu	a11, a10, 40381701 <gz_unpack+0x20d>
403816c3:	a70b      	addi.n	a10, a7, -1
403816c5:	38ba97        	bgeu	a10, a9, 40381701 <gz_unpack+0x20d>
403816c8:	035f16        	beqz	a15, 40381701 <gz_unpack+0x20d>
403816cb:	a49a      	add.n	a10, a4, a9
403816cd:	c0ba70        	sub	a11, a10, a7
403816d0:	99fa      	add.n	a9, a9, a15
403816d2:	60c090        	neg	a12, a9
403816d5:	3d0c      	movi.n	a13, 3
403816d7:	10ccd0        	and	a12, a12, a13
403816da:	000086        	j	403816e0 <gz_unpack+0x1ec>
403816dd:	0020f0        	nop
403816e0:	0add      	mov.n	a13, a10
403816e2:	098f76        	loop	a15, 403816ef <gz_unpack+0x1fb>
403816e5:	000be2        	l8ui	a14, a11, 0
403816e8:	bb1b      	addi.n	a11, a11, 1
403816ea:	004de2        	s8i	a14, a13, 0
403816ed:	dd1b      	addi.n	a13, a13, 1
403816ef:	00bc16        	beqz	a12, 403816fe <gz_unpack+0x20a>
403816f2:	0e0c      	movi.n	a14, 0
403816f4:	004de2        	s8i	a14, a13, 0
403816f7:	dd1b      	addi.n	a13, a13, 1
403816f9:	cc0b      	addi.n	a12, a12, -1
403816fb:	ff5c56        	bnez	a12, 403816f4 <gz_unpack+0x200>
403816fe:	000b46        	j	4038172f <gz_unpack+0x23b>
40381701:	af0b      	addi.n	a10, a15, -1
40381703:	60f070        	neg	a15, a7
40381706:	10b9d0        	and	a11, a9, a13
40381709:	b4ba      	add.n	a11, a4, a11
4038170b:	cf9a      	add.n	a12, a15, a9
4038170d:	c4ca      	add.n	a12, a4, a12
4038170f:	000c72        	l8ui	a7, a12, 0
40381712:	14c090        	extui	a12, a9, 0, 2
40381715:	003c56        	bnez	a12, 4038171c <gz_unpack+0x228>
40381718:	0c0c      	movi.n	a12, 0
4038171a:	0bc9      	s32i.n	a12, a11, 0
4038171c:	004b72        	s8i	a7, a11, 0
4038171f:	070c      	movi.n	a7, 0
40381721:	0ebd      	mov.n	a11, a14
40381723:	019a77        	bne	a10, a7, 40381728 <gz_unpack+0x234>
40381726:	07bd      	mov.n	a11, a7
40381728:	aa0b      	addi.n	a10, a10, -1
4038172a:	991b      	addi.n	a9, a9, 1
4038172c:	fd6b56        	bnez	a11, 40381706 <gz_unpack+0x212>
4038172f:	51f8      	l32i.n	a15, a1, 20
40381731:	4178      	l32i.n	a7, a1, 16
40381733:	02b837        	bgeu	a8, a3, 40381739 <gz_unpack+0x245>
40381736:	ff77c6        	j	40381519 <gz_unpack+0x25>
40381739:	020c      	movi.n	a2, 0
4038173b:	f01d      	retw.n
4038173d:	0b0c      	movi.n	a11, 0
4038173f:	1a0c      	movi.n	a10, 1
40381741:	0acd      	mov.n	a12, a10
40381743:	011697        	beq	a6, a9, 40381748 <gz_unpack+0x254>
40381746:	0bcd      	mov.n	a12, a11
40381748:	419330        	srli	a9, a3, 3
4038174b:	887b      	addi.n	a8, a8, 7
4038174d:	418380        	srli	a8, a8, 3
40381750:	011897        	beq	a8, a9, 40381755 <gz_unpack+0x261>
40381753:	0bad      	mov.n	a10, a11
40381755:	102ca0        	and	a2, a12, a10
40381758:	f01d      	retw.n
	...

4038175c <gz_decode>:
4038175c:	006136        	entry	a1, 48
4038175f:	ecc382        	addi	a8, a3, -20
40381762:	fe3691        	l32r	a9, 4038103c <run+0xffc> (1fec <corpus-0x3fc9e014>)
40381765:	02b987        	bgeu	a9, a8, 4038176b <gz_decode+0xf>
40381768:	002106        	j	403817f0 <gz_decode+0x94>
4038176b:	0268      	l32i.n	a6, a2, 0
4038176d:	0b5c      	movi.n	a11, 80
4038176f:	3c0c      	movi.n	a12, 3
40381771:	fe3371        	l32r	a7, 40381040 <run+0x1000> (40381870 <gz_get>)
40381774:	02ad      	mov.n	a10, a2
40381776:	0007e0        	callx8	a7
40381779:	fe2881        	l32r	a8, 4038101c <run+0xfdc> (88b1f <corpus-0x3fc174e1>)
4038177c:	709687        	bne	a6, a8, 403817f0 <gz_decode+0x94>
4038177f:	6d3a66        	bnei	a10, 3, 403817f0 <gz_decode+0x94>
40381782:	086c      	movi.n	a8, -32
40381784:	b0b380        	addx8	a11, a3, a8
40381787:	061c      	movi.n	a6, 16
40381789:	02ad      	mov.n	a10, a2
4038178b:	06cd      	mov.n	a12, a6
4038178d:	0007e0        	callx8	a7
40381790:	21a9      	s32i.n	a10, a1, 8
40381792:	087c      	movi.n	a8, -16
40381794:	b0b380        	addx8	a11, a3, a8
40381797:	02ad      	mov.n	a10, a2
40381799:	06cd      	mov.n	a12, a6
4038179b:	0007e0        	callx8	a7
4038179e:	2198      	l32i.n	a9, a1, 8
403817a0:	fe1e81        	l32r	a8, 40381018 <run+0xfd8> (1000 <corpus-0x3fc9f000>)
403817a3:	493897        	bltu	a8, a9, 403817f0 <gz_decode+0x94>
403817a6:	046a56        	bnez	a10, 403817f0 <gz_decode+0x94>
403817a9:	c0af82        	movi	a8, -64
403817ac:	b06380        	addx8	a6, a3, a8
403817af:	fe2581        	l32r	a8, 40381044 <run+0x1004> (403814f4 <gz_unpack>)
403817b2:	02ad      	mov.n	a10, a2
403817b4:	06bd      	mov.n	a11, a6
403817b6:	04cd      	mov.n	a12, a4
403817b8:	093d      	mov.n	a3, a9
403817ba:	03dd      	mov.n	a13, a3
403817bc:	0008e0        	callx8	a8
403817bf:	02da16        	beqz	a10, 403817f0 <gz_decode+0x94>
403817c2:	0c1c      	movi.n	a12, 16
403817c4:	01c9      	s32i.n	a12, a1, 0
403817c6:	02ad      	mov.n	a10, a2
403817c8:	06bd      	mov.n	a11, a6
403817ca:	0007e0        	callx8	a7
403817cd:	11a9      	s32i.n	a10, a1, 4
403817cf:	10c6b2        	addi	a11, a6, 16
403817d2:	02ad      	mov.n	a10, a2
403817d4:	01c8      	l32i.n	a12, a1, 0
403817d6:	0007e0        	callx8	a7
403817d9:	118a00        	slli	a8, a10, 16
403817dc:	1198      	l32i.n	a9, a1, 4
403817de:	207980        	or	a7, a9, a8
403817e1:	fe1181        	l32r	a8, 40381028 <run+0xfe8> (40381048 <gz_crc>)
403817e4:	04ad      	mov.n	a10, a4
403817e6:	03bd      	mov.n	a11, a3
403817e8:	05cd      	mov.n	a12, a5
403817ea:	0008e0        	callx8	a8
403817ed:	031a77        	beq	a10, a7, 403817f4 <gz_decode+0x98>
403817f0:	020c      	movi.n	a2, 0
403817f2:	f01d      	retw.n
403817f4:	120c      	movi.n	a2, 1
403817f6:	f01d      	retw.n

403817f8 <gz_byte>:
403817f8:	004136        	entry	a1, 32
403817fb:	823a      	add.n	a8, a2, a3
403817fd:	000822        	l8ui	a2, a8, 0
40381800:	f01d      	retw.n
	...

40381804 <gz_put>:
40381804:	004136        	entry	a1, 32
40381807:	449030        	extui	a9, a3, 0, 5
4038180a:	418530        	srli	a8, a3, 5
4038180d:	a08820        	addx4	a8, a8, a2
40381810:	003956        	bnez	a9, 40381817 <gz_put+0x13>
40381813:	0a0c      	movi.n	a10, 0
40381815:	08a9      	s32i.n	a10, a8, 0
40381817:	401900        	ssl	a9
4038181a:	a1a400        	sll	a10, a4
4038181d:	08b8      	l32i.n	a11, a8, 0
4038181f:	20aba0        	or	a10, a11, a10
40381822:	08a9      	s32i.n	a10, a8, 0
40381824:	a95a      	add.n	a10, a9, a5
40381826:	1b2c      	movi.n	a11, 33
40381828:	0c3ab7        	bltu	a10, a11, 40381838 <gz_put+0x34>
4038182b:	0a2c      	movi.n	a10, 32
4038182d:	c09a90        	sub	a9, a10, a9
40381830:	400900        	ssr	a9
40381833:	919040        	srl	a9, a4
40381836:	1899      	s32i.n	a9, a8, 4
40381838:	235a      	add.n	a2, a3, a5
4038183a:	f01d      	retw.n

4038183c <gz_match>:
4038183c:	004136        	entry	a1, 32
4038183f:	25b357        	bgeu	a3, a5, 40381868 <gz_match+0x2c>
40381842:	924a      	add.n	a9, a2, a4
40381844:	a23a      	add.n	a10, a2, a3
40381846:	180c      	movi.n	a8, 1
40381848:	01a1b2        	movi	a11, 0x101
4038184b:	082d      	mov.n	a2, a8
4038184d:	820b      	addi.n	a8, a2, -1
4038184f:	c98a      	add.n	a12, a9, a8
40381851:	000cc2        	l8ui	a12, a12, 0
40381854:	da8a      	add.n	a13, a10, a8
40381856:	000dd2        	l8ui	a13, a13, 0
40381859:	0f9dc7        	bne	a13, a12, 4038186c <gz_match+0x30>
4038185c:	063b27        	bltu	a11, a2, 40381866 <gz_match+0x2a>
4038185f:	c32a      	add.n	a12, a3, a2
40381861:	821b      	addi.n	a8, a2, 1
40381863:	e43c57        	bltu	a12, a5, 4038184b <gz_match+0xf>
40381866:	f01d      	retw.n
40381868:	020c      	movi.n	a2, 0
4038186a:	f01d      	retw.n
4038186c:	082d      	mov.n	a2, a8
4038186e:	f01d      	retw.n

40381870 <gz_get>:
40381870:	004136        	entry	a1, 32
40381873:	418530        	srli	a8, a3, 5
40381876:	a09820        	addx4	a9, a8, a2
40381879:	0988      	l32i.n	a8, a9, 0
4038187b:	44a030        	extui	a10, a3, 0, 5
4038187e:	400a00        	ssr	a10
40381881:	918080        	srl	a8, a8
40381884:	ba4a      	add.n	a11, a10, a4
40381886:	1c2c      	movi.n	a12, 33
40381888:	0f3bc7        	bltu	a11, a12, 4038189b <gz_get+0x2b>
4038188b:	0b2c      	movi.n	a11, 32
4038188d:	c0aba0        	sub	a10, a11, a10
40381890:	1998      	l32i.n	a9, a9, 4
40381892:	401a00        	ssl	a10
40381895:	a19900        	sll	a9, a9
40381898:	208890        	or	a8, a8, a9
4038189b:	190c      	movi.n	a9, 1
4038189d:	401400        	ssl	a4
403818a0:	a19900        	sll	a9, a9
403818a3:	990b      	addi.n	a9, a9, -1
403818a5:	102890        	and	a2, a8, a9
403818a8:	f01d      	retw.n
	...

403818ac <gz_read_length>:
403818ac:	004136        	entry	a1, 32
403818af:	1da182        	movi	a8, 0x11d
403818b2:	049487        	bne	a4, a8, 403818ba <gz_read_length+0xe>
403818b5:	02a122        	movi	a2, 0x102
403818b8:	f01d      	retw.n
403818ba:	09a182        	movi	a8, 0x109
403818bd:	06b487        	bgeu	a4, a8, 403818c7 <gz_read_length+0x1b>
403818c0:	02af82        	movi	a8, -254
403818c3:	248a      	add.n	a2, a4, a8
403818c5:	f01d      	retw.n
403818c7:	ffae82        	movi	a8, 0xfffffeff
403818ca:	948a      	add.n	a9, a4, a8
403818cc:	418290        	srli	a8, a9, 2
403818cf:	880b      	addi.n	a8, a8, -1
403818d1:	149090        	extui	a9, a9, 0, 2
403818d4:	994b      	addi.n	a9, a9, 4
403818d6:	401800        	ssl	a8
403818d9:	a19900        	sll	a9, a9
403818dc:	41a530        	srli	a10, a3, 5
403818df:	a0ba20        	addx4	a11, a10, a2
403818e2:	0ba8      	l32i.n	a10, a11, 0
403818e4:	44c030        	extui	a12, a3, 0, 5
403818e7:	400c00        	ssr	a12
403818ea:	91a0a0        	srl	a10, a10
403818ed:	dc8a      	add.n	a13, a12, a8
403818ef:	1e2c      	movi.n	a14, 33
403818f1:	0f3de7        	bltu	a13, a14, 40381904 <gz_read_length+0x58>
403818f4:	0d2c      	movi.n	a13, 32
403818f6:	c0cdc0        	sub	a12, a13, a12
403818f9:	1bb8      	l32i.n	a11, a11, 4
403818fb:	401c00        	ssl	a12
403818fe:	a1bb00        	sll	a11, a11
40381901:	20aab0        	or	a10, a10, a11
40381904:	1b0c      	movi.n	a11, 1
40381906:	401800        	ssl	a8
40381909:	a18b00        	sll	a8, a11
4038190c:	880b      	addi.n	a8, a8, -1
4038190e:	108a80        	and	a8, a10, a8
40381911:	898a      	add.n	a8, a9, a8
40381913:	283b      	addi.n	a2, a8, 3
40381915:	f01d      	retw.n
