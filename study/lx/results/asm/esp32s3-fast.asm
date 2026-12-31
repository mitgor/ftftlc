
build/lx/esp32s3-fast.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6ceebc> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6ceec0> (3fcd0000 <scratch+0x1eebc>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca5124 	
40380028:	3fcb1144 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca5120 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca5124 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb1144 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb1144 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	0162a5        	call8	40381688 <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb1144 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	0190e5        	call8	4038197c <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca5120 <finished>)
4038007d:	ffef91        	l32r	a9, 4038003c <_start+0x34> (1234 <corpus-0x3fc9edcc>)
40380080:	0020c0        	memw
40380083:	0899      	s32i.n	a9, a8, 0
40380085:	f01d      	retw.n
	...

Disassembly of section .codec:

40381000 <gz_crc-0x4c>:
40381000:	ca4100        	float.s	f4, a1, 0
40381003:	ca49203f 	ee.vmulas.u8.accx.ld.xp.qup	q5, a3, a0, q4, q4, q4, q1
40381007:	ca45203f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q4, q4, q4, q5
4038100b:	ca41203f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q4, q4, q4, q1
4038100f:	ca40003f 	ee.vmulas.u8.accx.ld.xp.qup	q4, a3, a0, q4, q0, q4, q0
40381013:	3811743f 	ee.vmulas.s8.qacc.ld.ip.qup	q0, a3, 0xfffffe40, q5, q6, q1, q1
40381017:	40          	.byte	0x40
40381018:	030000        	rsr.lbeg	a0
4038101b:	100000        	and	a0, a0, a0
4038101e:	00          	.byte	00
4038101f:	8b1f00        	moveqz.s	f1, f15, a0
40381022:	0008      	l32i.n	a0, a0, 0
40381024:	00          	.byte	00
40381025:	f80000ff 	ee.vmulas.s16.accx.ld.ip	q0, a15, 0xfffffe00, q4, q0
40381029:	13          	.byte	0x13
4038102a:	4038      	l32i.n	a3, a0, 16
4038102c:	104c      	movi.n	a0, 65
4038102e:	4038      	l32i.n	a3, a0, 16
40381030:	1a28      	l32i.n	a2, a10, 4
40381032:	4038      	l32i.n	a3, a0, 16
40381034:	ca4d20        	float.s	f4, a13, 2
40381037:	3f          	.byte	0x3f
40381038:	0fffffff 	ee.vmulas.s16.accx.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
4038103c:	1fffffff 	ee.vmulas.s16.qacc.ld.ip.qup	q7, a15, -16, q7, q7, q7, q7
40381040:	1fec      	bnez.n	a15, 40381065 <gz_crc+0x19>
40381042:	940000        	extui	a0, a0, 0, 10
40381045:	381a      	add.n	a3, a8, a1
40381047:	170040        	ee.stf.64.xp	f0, f1, a4, a0
4038104a:	4038      	l32i.n	a3, a0, 16

4038104c <gz_crc>:
4038104c:	004136        	entry	a1, 32
4038104f:	ffec81        	l32r	a8, 40381000 <run+0xfc0> (3fca4100 <corpus+0x4100>)
40381052:	1a0c      	movi.n	a10, 1
40381054:	0b0c      	movi.n	a11, 0
40381056:	04b9      	s32i.n	a11, a4, 0
40381058:	944b      	addi.n	a9, a4, 4
4038105a:	000086        	j	40381060 <gz_crc+0x14>
4038105d:	0020f0        	nop
40381060:	08b8      	l32i.n	a11, a8, 0
40381062:	04cd      	mov.n	a12, a4
40381064:	884b      	addi.n	a8, a8, 4
40381066:	0a8a76        	loop	a10, 40381074 <gz_crc+0x28>
40381069:	0cd8      	l32i.n	a13, a12, 0
4038106b:	cc4b      	addi.n	a12, a12, 4
4038106d:	30ddb0        	xor	a13, a13, a11
40381070:	09d9      	s32i.n	a13, a9, 0
40381072:	994b      	addi.n	a9, a9, 4
40381074:	aaaa      	add.n	a10, a10, a10
40381076:	e6fa66        	bnei	a10, 0x100, 40381060 <gz_crc+0x14>
40381079:	f87c      	movi.n	a8, -1
4038107b:	08ad      	mov.n	a10, a8
4038107d:	0b5316        	beqz	a3, 40381136 <gz_crc+0xea>
40381080:	5823b6        	bltui	a3, 2, 403810dc <gz_crc+0x90>
40381083:	5c93b6        	bltui	a3, 10, 403810e3 <gz_crc+0x97>
40381086:	f7c392        	addi	a9, a3, -9
40381089:	997b      	addi.n	a9, a9, 7
4038108b:	8a7c      	movi.n	a10, -8
4038108d:	1099a0        	and	a9, a9, a10
40381090:	41b290        	srli	a11, a9, 2
40381093:	fa7c      	movi.n	a10, -1
40381095:	ffdbc1        	l32r	a12, 40381004 <run+0xfc4> (3fca4920 <corpus+0x4920>)
40381098:	ffdcd1        	l32r	a13, 40381008 <run+0xfc8> (3fca4520 <corpus+0x4520>)
4038109b:	ffdce1        	l32r	a14, 4038100c <run+0xfcc> (3fca4120 <corpus+0x4120>)
4038109e:	000086        	j	403810a4 <gz_crc+0x58>
403810a1:	0020f0        	nop
403810a4:	02fd      	mov.n	a15, a2
403810a6:	2f8b76        	loop	a11, 403810d9 <gz_crc+0x8d>
403810a9:	0f78      	l32i.n	a7, a15, 0
403810ab:	ff4b      	addi.n	a15, a15, 4
403810ad:	30aa70        	xor	a10, a10, a7
403810b0:	7470a0        	extui	a7, a10, 0, 8
403810b3:	a077c0        	addx4	a7, a7, a12
403810b6:	0778      	l32i.n	a7, a7, 0
403810b8:	7468a0        	extui	a6, a10, 8, 8
403810bb:	a066d0        	addx4	a6, a6, a13
403810be:	0668      	l32i.n	a6, a6, 0
403810c0:	7550a0        	extui	a5, a10, 16, 8
403810c3:	a055e0        	addx4	a5, a5, a14
403810c6:	0558      	l32i.n	a5, a5, 0
403810c8:	307760        	xor	a7, a7, a6
403810cb:	75a8a0        	extui	a10, a10, 24, 8
403810ce:	a0aa40        	addx4	a10, a10, a4
403810d1:	0aa8      	l32i.n	a10, a10, 0
403810d3:	307750        	xor	a7, a7, a5
403810d6:	30aa70        	xor	a10, a10, a7
403810d9:	000286        	j	403810e7 <gz_crc+0x9b>
403810dc:	090c      	movi.n	a9, 0
403810de:	fa7c      	movi.n	a10, -1
403810e0:	000dc6        	j	4038111b <gz_crc+0xcf>
403810e3:	090c      	movi.n	a9, 0
403810e5:	fa7c      	movi.n	a10, -1
403810e7:	b30b      	addi.n	a11, a3, -1
403810e9:	c29a      	add.n	a12, a2, a9
403810eb:	000cd2        	l8ui	a13, a12, 0
403810ee:	30dad0        	xor	a13, a10, a13
403810f1:	74d0d0        	extui	a13, a13, 0, 8
403810f4:	a0dd40        	addx4	a13, a13, a4
403810f7:	0dd8      	l32i.n	a13, a13, 0
403810f9:	41a8a0        	srli	a10, a10, 8
403810fc:	30aad0        	xor	a10, a10, a13
403810ff:	010cc2        	l8ui	a12, a12, 1
40381102:	30cac0        	xor	a12, a10, a12
40381105:	74c0c0        	extui	a12, a12, 0, 8
40381108:	a0cc40        	addx4	a12, a12, a4
4038110b:	0cc8      	l32i.n	a12, a12, 0
4038110d:	41a8a0        	srli	a10, a10, 8
40381110:	30aac0        	xor	a10, a10, a12
40381113:	992b      	addi.n	a9, a9, 2
40381115:	d039b7        	bltu	a9, a11, 403810e9 <gz_crc+0x9d>
40381118:	1ab937        	bgeu	a9, a3, 40381136 <gz_crc+0xea>
4038111b:	b29a      	add.n	a11, a2, a9
4038111d:	000bb2        	l8ui	a11, a11, 0
40381120:	30bab0        	xor	a11, a10, a11
40381123:	74b0b0        	extui	a11, a11, 0, 8
40381126:	a0bb40        	addx4	a11, a11, a4
40381129:	0bb8      	l32i.n	a11, a11, 0
4038112b:	41a8a0        	srli	a10, a10, 8
4038112e:	30aba0        	xor	a10, a11, a10
40381131:	991b      	addi.n	a9, a9, 1
40381133:	e43937        	bltu	a9, a3, 4038111b <gz_crc+0xcf>
40381136:	302a80        	xor	a2, a10, a8
40381139:	f01d      	retw.n
	...

4038113c <gz_rev>:
4038113c:	004136        	entry	a1, 32
4038113f:	ffa082        	movi	a8, 255
40381142:	109280        	and	a9, a2, a8
40381145:	ffb2a1        	l32r	a10, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381148:	9a9a      	add.n	a9, a10, a9
4038114a:	000992        	l8ui	a9, a9, 0
4038114d:	019980        	slli	a9, a9, 24
40381150:	41b820        	srli	a11, a2, 8
40381153:	108b80        	and	a8, a11, a8
40381156:	8a8a      	add.n	a8, a10, a8
40381158:	000882        	l8ui	a8, a8, 0
4038115b:	118800        	slli	a8, a8, 16
4038115e:	208980        	or	a8, a9, a8
40381161:	091c      	movi.n	a9, 16
40381163:	400900        	ssr	a9
40381166:	918080        	srl	a8, a8
40381169:	c09930        	sub	a9, a9, a3
4038116c:	400900        	ssr	a9
4038116f:	912080        	srl	a2, a8
40381172:	f01d      	retw.n

40381174 <gz_symbol>:
40381174:	004136        	entry	a1, 32
40381177:	90a082        	movi	a8, 144
4038117a:	34b487        	bgeu	a4, a8, 403811b2 <gz_symbol+0x3e>
4038117d:	ffa481        	l32r	a8, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381180:	848a      	add.n	a8, a4, a8
40381182:	300882        	l8ui	a8, a8, 48
40381185:	419530        	srli	a9, a3, 5
40381188:	a09920        	addx4	a9, a9, a2
4038118b:	44a030        	extui	a10, a3, 0, 5
4038118e:	01aa16        	beqz	a10, 403811ac <gz_symbol+0x38>
40381191:	09b8      	l32i.n	a11, a9, 0
40381193:	401a00        	ssl	a10
40381196:	a1c800        	sll	a12, a8
40381199:	20bbc0        	or	a11, a11, a12
4038119c:	09b9      	s32i.n	a11, a9, 0
4038119e:	e7caa2        	addi	a10, a10, -25
403811a1:	009a96        	bltz	a10, 403811ae <gz_symbol+0x3a>
403811a4:	91c080        	srl	a12, a8
403811a7:	19c9      	s32i.n	a12, a9, 4
403811a9:	000046        	j	403811ae <gz_symbol+0x3a>
403811ac:	0989      	s32i.n	a8, a9, 0
403811ae:	238b      	addi.n	a2, a3, 8
403811b0:	f01d      	retw.n
403811b2:	3cf4f6        	bgeui	a4, 0x100, 403811f2 <gz_symbol+0x7e>
403811b5:	ff9681        	l32r	a8, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403811b8:	848a      	add.n	a8, a4, a8
403811ba:	000882        	l8ui	a8, a8, 0
403811bd:	1188f0        	slli	a8, a8, 1
403811c0:	190c      	movi.n	a9, 1
403811c2:	208890        	or	a8, a8, a9
403811c5:	419530        	srli	a9, a3, 5
403811c8:	a09920        	addx4	a9, a9, a2
403811cb:	44a030        	extui	a10, a3, 0, 5
403811ce:	01aa16        	beqz	a10, 403811ec <gz_symbol+0x78>
403811d1:	09b8      	l32i.n	a11, a9, 0
403811d3:	401a00        	ssl	a10
403811d6:	a1c800        	sll	a12, a8
403811d9:	20bbc0        	or	a11, a11, a12
403811dc:	09b9      	s32i.n	a11, a9, 0
403811de:	e8caa2        	addi	a10, a10, -24
403811e1:	009a96        	bltz	a10, 403811ee <gz_symbol+0x7a>
403811e4:	91c080        	srl	a12, a8
403811e7:	19c9      	s32i.n	a12, a9, 4
403811e9:	000046        	j	403811ee <gz_symbol+0x7a>
403811ec:	0989      	s32i.n	a8, a9, 0
403811ee:	239b      	addi.n	a2, a3, 9
403811f0:	f01d      	retw.n
403811f2:	18a182        	movi	a8, 0x118
403811f5:	40b487        	bgeu	a4, a8, 40381239 <gz_symbol+0xc5>
403811f8:	ffd482        	addmi	a8, a4, 0xffffff00
403811fb:	ffa092        	movi	a9, 255
403811fe:	108890        	and	a8, a8, a9
40381201:	ff8391        	l32r	a9, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381204:	898a      	add.n	a8, a9, a8
40381206:	000882        	l8ui	a8, a8, 0
40381209:	418180        	srli	a8, a8, 1
4038120c:	419530        	srli	a9, a3, 5
4038120f:	a09920        	addx4	a9, a9, a2
40381212:	44a030        	extui	a10, a3, 0, 5
40381215:	01aa16        	beqz	a10, 40381233 <gz_symbol+0xbf>
40381218:	09b8      	l32i.n	a11, a9, 0
4038121a:	401a00        	ssl	a10
4038121d:	a1c800        	sll	a12, a8
40381220:	20bbc0        	or	a11, a11, a12
40381223:	09b9      	s32i.n	a11, a9, 0
40381225:	e6caa2        	addi	a10, a10, -26
40381228:	009a96        	bltz	a10, 40381235 <gz_symbol+0xc1>
4038122b:	91c080        	srl	a12, a8
4038122e:	19c9      	s32i.n	a12, a9, 4
40381230:	000046        	j	40381235 <gz_symbol+0xc1>
40381233:	0989      	s32i.n	a8, a9, 0
40381235:	237b      	addi.n	a2, a3, 7
40381237:	f01d      	retw.n
40381239:	a8c482        	addi	a8, a4, -88
4038123c:	ffa092        	movi	a9, 255
4038123f:	108890        	and	a8, a8, a9
40381242:	ff7391        	l32r	a9, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381245:	898a      	add.n	a8, a9, a8
40381247:	000882        	l8ui	a8, a8, 0
4038124a:	419530        	srli	a9, a3, 5
4038124d:	a09920        	addx4	a9, a9, a2
40381250:	44a030        	extui	a10, a3, 0, 5
40381253:	01aa16        	beqz	a10, 40381271 <gz_symbol+0xfd>
40381256:	09b8      	l32i.n	a11, a9, 0
40381258:	401a00        	ssl	a10
4038125b:	a1c800        	sll	a12, a8
4038125e:	20bbc0        	or	a11, a11, a12
40381261:	09b9      	s32i.n	a11, a9, 0
40381263:	e7caa2        	addi	a10, a10, -25
40381266:	009a96        	bltz	a10, 40381273 <gz_symbol+0xff>
40381269:	91c080        	srl	a12, a8
4038126c:	19c9      	s32i.n	a12, a9, 4
4038126e:	000046        	j	40381273 <gz_symbol+0xff>
40381271:	0989      	s32i.n	a8, a9, 0
40381273:	238b      	addi.n	a2, a3, 8
40381275:	f01d      	retw.n
	...

40381278 <gz_length>:
40381278:	004136        	entry	a1, 32
4038127b:	02a182        	movi	a8, 0x102
4038127e:	059487        	bne	a4, a8, 40381287 <gz_length+0xf>
40381281:	1da1c2        	movi	a12, 0x11d
40381284:	000286        	j	40381292 <gz_length+0x1a>
40381287:	fdc462        	addi	a6, a4, -3
4038128a:	1286f6        	bgeui	a6, 8, 403812a0 <gz_length+0x28>
4038128d:	fea082        	movi	a8, 254
40381290:	c48a      	add.n	a12, a4, a8
40381292:	ff6081        	l32r	a8, 40381014 <run+0xfd4> (40381174 <gz_symbol>)
40381295:	02ad      	mov.n	a10, a2
40381297:	03bd      	mov.n	a11, a3
40381299:	0008e0        	callx8	a8
4038129c:	0a2d      	mov.n	a2, a10
4038129e:	f01d      	retw.n
403812a0:	418160        	srli	a8, a6, 1
403812a3:	150c      	movi.n	a5, 1
403812a5:	057d      	mov.n	a7, a5
403812a7:	0c88b6        	bltui	a8, 8, 403812b7 <gz_length+0x3f>
403812aa:	081c      	movi.n	a8, 16
403812ac:	208680        	or	a8, a6, a8
403812af:	40f880        	nsau	a8, a8
403812b2:	d91c      	movi.n	a9, 29
403812b4:	c07980        	sub	a7, a9, a8
403812b7:	400700        	ssr	a7
403812ba:	918060        	srl	a8, a6
403812bd:	a08780        	addx4	a8, a7, a8
403812c0:	01a192        	movi	a9, 0x101
403812c3:	c89a      	add.n	a12, a8, a9
403812c5:	ff5381        	l32r	a8, 40381014 <run+0xfd4> (40381174 <gz_symbol>)
403812c8:	02ad      	mov.n	a10, a2
403812ca:	03bd      	mov.n	a11, a3
403812cc:	0008e0        	callx8	a8
403812cf:	401700        	ssl	a7
403812d2:	a18500        	sll	a8, a5
403812d5:	880b      	addi.n	a8, a8, -1
403812d7:	108680        	and	a8, a6, a8
403812da:	44b0a0        	extui	a11, a10, 0, 5
403812dd:	4195a0        	srli	a9, a10, 5
403812e0:	a09920        	addx4	a9, a9, a2
403812e3:	003b56        	bnez	a11, 403812ea <gz_length+0x72>
403812e6:	0c0c      	movi.n	a12, 0
403812e8:	09c9      	s32i.n	a12, a9, 0
403812ea:	401b00        	ssl	a11
403812ed:	a1c800        	sll	a12, a8
403812f0:	09d8      	l32i.n	a13, a9, 0
403812f2:	20cdc0        	or	a12, a13, a12
403812f5:	09c9      	s32i.n	a12, a9, 0
403812f7:	cb7a      	add.n	a12, a11, a7
403812f9:	1d2c      	movi.n	a13, 33
403812fb:	0c3cd7        	bltu	a12, a13, 4038130b <gz_length+0x93>
403812fe:	0c2c      	movi.n	a12, 32
40381300:	c0bcb0        	sub	a11, a12, a11
40381303:	400b00        	ssr	a11
40381306:	918080        	srl	a8, a8
40381309:	1989      	s32i.n	a8, a9, 4
4038130b:	2a7a      	add.n	a2, a10, a7
4038130d:	f01d      	retw.n
	...

40381310 <gz_distance>:
40381310:	004136        	entry	a1, 32
40381313:	940b      	addi.n	a9, a4, -1
40381315:	3d49f6        	bgeui	a9, 4, 40381356 <gz_distance+0x46>
40381318:	ffa082        	movi	a8, 255
4038131b:	108980        	and	a8, a9, a8
4038131e:	ff3c91        	l32r	a9, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381321:	898a      	add.n	a8, a9, a8
40381323:	000882        	l8ui	a8, a8, 0
40381326:	418380        	srli	a8, a8, 3
40381329:	419530        	srli	a9, a3, 5
4038132c:	a09920        	addx4	a9, a9, a2
4038132f:	44a030        	extui	a10, a3, 0, 5
40381332:	01aa16        	beqz	a10, 40381350 <gz_distance+0x40>
40381335:	09b8      	l32i.n	a11, a9, 0
40381337:	401a00        	ssl	a10
4038133a:	a1c800        	sll	a12, a8
4038133d:	20bbc0        	or	a11, a11, a12
40381340:	09b9      	s32i.n	a11, a9, 0
40381342:	e4caa2        	addi	a10, a10, -28
40381345:	009a96        	bltz	a10, 40381352 <gz_distance+0x42>
40381348:	91c080        	srl	a12, a8
4038134b:	19c9      	s32i.n	a12, a9, 4
4038134d:	000046        	j	40381352 <gz_distance+0x42>
40381350:	0989      	s32i.n	a8, a9, 0
40381352:	235b      	addi.n	a2, a3, 5
40381354:	f01d      	retw.n
40381356:	418190        	srli	a8, a9, 1
40381359:	0f48b6        	bltui	a8, 4, 4038136c <gz_distance+0x5c>
4038135c:	880c      	movi.n	a8, 8
4038135e:	208980        	or	a8, a9, a8
40381361:	40f880        	nsau	a8, a8
40381364:	ea1c      	movi.n	a10, 30
40381366:	c08a80        	sub	a8, a10, a8
40381369:	000046        	j	4038136e <gz_distance+0x5e>
4038136c:	180c      	movi.n	a8, 1
4038136e:	400800        	ssr	a8
40381371:	91a090        	srl	a10, a9
40381374:	90a8a0        	addx2	a10, a8, a10
40381377:	ffa0b2        	movi	a11, 255
4038137a:	10aab0        	and	a10, a10, a11
4038137d:	ff24b1        	l32r	a11, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
40381380:	abaa      	add.n	a10, a11, a10
40381382:	000aa2        	l8ui	a10, a10, 0
40381385:	41c3a0        	srli	a12, a10, 3
40381388:	44d030        	extui	a13, a3, 0, 5
4038138b:	41a530        	srli	a10, a3, 5
4038138e:	a0ea20        	addx4	a14, a10, a2
40381391:	0b0c      	movi.n	a11, 0
40381393:	001d56        	bnez	a13, 40381398 <gz_distance+0x88>
40381396:	0eb9      	s32i.n	a11, a14, 0
40381398:	401d00        	ssl	a13
4038139b:	a1ac00        	sll	a10, a12
4038139e:	0ef8      	l32i.n	a15, a14, 0
403813a0:	20afa0        	or	a10, a15, a10
403813a3:	0ea9      	s32i.n	a10, a14, 0
403813a5:	cf1c      	movi.n	a15, 28
403813a7:	0a2c      	movi.n	a10, 32
403813a9:	0a3df7        	bltu	a13, a15, 403813b7 <gz_distance+0xa7>
403813ac:	c0dad0        	sub	a13, a10, a13
403813af:	400d00        	ssr	a13
403813b2:	91c0c0        	srl	a12, a12
403813b5:	1ec9      	s32i.n	a12, a14, 4
403813b7:	1c0c      	movi.n	a12, 1
403813b9:	401800        	ssl	a8
403813bc:	a1cc00        	sll	a12, a12
403813bf:	cc0b      	addi.n	a12, a12, -1
403813c1:	10c9c0        	and	a12, a9, a12
403813c4:	935b      	addi.n	a9, a3, 5
403813c6:	44e090        	extui	a14, a9, 0, 5
403813c9:	41d590        	srli	a13, a9, 5
403813cc:	a0dd20        	addx4	a13, a13, a2
403813cf:	001e56        	bnez	a14, 403813d4 <gz_distance+0xc4>
403813d2:	0db9      	s32i.n	a11, a13, 0
403813d4:	401e00        	ssl	a14
403813d7:	a1bc00        	sll	a11, a12
403813da:	0df8      	l32i.n	a15, a13, 0
403813dc:	20bfb0        	or	a11, a15, a11
403813df:	0db9      	s32i.n	a11, a13, 0
403813e1:	be8a      	add.n	a11, a14, a8
403813e3:	1f2c      	movi.n	a15, 33
403813e5:	0a3bf7        	bltu	a11, a15, 403813f3 <gz_distance+0xe3>
403813e8:	c0aae0        	sub	a10, a10, a14
403813eb:	400a00        	ssr	a10
403813ee:	91a0c0        	srl	a10, a12
403813f1:	1da9      	s32i.n	a10, a13, 4
403813f3:	298a      	add.n	a2, a9, a8
403813f5:	f01d      	retw.n
	...

403813f8 <gz_block>:
403813f8:	008136        	entry	a1, 64
403813fb:	00a182        	movi	a8, 0x100
403813fe:	059d      	mov.n	a9, a5
40381400:	000006        	j	40381404 <gz_block+0xc>
40381404:	0a0c      	movi.n	a10, 0
40381406:	0a8876        	loop	a8, 40381414 <gz_block+0x1c>
40381409:	09a9      	s32i.n	a10, a9, 0
4038140b:	19a9      	s32i.n	a10, a9, 4
4038140d:	29a9      	s32i.n	a10, a9, 8
4038140f:	39a9      	s32i.n	a10, a9, 12
40381411:	10c992        	addi	a9, a9, 16
40381414:	2488      	l32i.n	a8, a4, 8
40381416:	ff0091        	l32r	a9, 40381018 <run+0xfd8> (30000 <corpus-0x3fc70000>)
40381419:	208890        	or	a8, a8, a9
4038141c:	2489      	s32i.n	a8, a4, 8
4038141e:	fefd81        	l32r	a8, 40381014 <run+0xfd4> (40381174 <gz_symbol>)
40381421:	7189      	s32i.n	a8, a1, 28
40381423:	3b5c      	movi.n	a11, 83
40381425:	250316        	beqz	a3, 40381679 <gz_block+0x281>
40381428:	060c      	movi.n	a6, 0
4038142a:	fba082        	movi	a8, 251
4038142d:	6189      	s32i.n	a8, a1, 24
4038142f:	f81c      	movi.n	a8, 31
40381431:	5189      	s32i.n	a8, a1, 20
40381433:	0004c6        	j	4038144a <gz_block+0x52>
40381436:	661b      	addi.n	a6, a6, 1
40381438:	0008c2        	l8ui	a12, a8, 0
4038143b:	04ad      	mov.n	a10, a4
4038143d:	7188      	l32i.n	a8, a1, 28
4038143f:	0008e0        	callx8	a8
40381442:	0abd      	mov.n	a11, a10
40381444:	023637        	bltu	a6, a3, 4038144a <gz_block+0x52>
40381447:	008b86        	j	40381679 <gz_block+0x281>
4038144a:	962b      	addi.n	a9, a6, 2
4038144c:	826a      	add.n	a8, a2, a6
4038144e:	e4b937        	bgeu	a9, a3, 40381436 <gz_block+0x3e>
40381451:	000892        	l8ui	a9, a8, 0
40381454:	61a8      	l32i.n	a10, a1, 24
40381456:	8299a0        	mull	a9, a9, a10
40381459:	0208a2        	l8ui	a10, a8, 2
4038145c:	99aa      	add.n	a9, a9, a10
4038145e:	0108a2        	l8ui	a10, a8, 1
40381461:	51c8      	l32i.n	a12, a1, 20
40381463:	82aac0        	mull	a10, a10, a12
40381466:	99aa      	add.n	a9, a9, a10
40381468:	949090        	extui	a9, a9, 0, 10
4038146b:	a0a950        	addx4	a10, a9, a5
4038146e:	0a78      	l32i.n	a7, a10, 0
40381470:	961b      	addi.n	a9, a6, 1
40381472:	0a99      	s32i.n	a9, a10, 0
40381474:	fbe716        	beqz	a7, 40381436 <gz_block+0x3e>
40381477:	a72a      	add.n	a10, a7, a2
40381479:	aa0b      	addi.n	a10, a10, -1
4038147b:	0008c2        	l8ui	a12, a8, 0
4038147e:	000ad2        	l8ui	a13, a10, 0
40381481:	b19cd7        	bne	a12, a13, 40381436 <gz_block+0x3e>
40381484:	aeb937        	bgeu	a9, a3, 40381436 <gz_block+0x3e>
40381487:	c0c390        	sub	a12, a3, a9
4038148a:	01a192        	movi	a9, 0x101
4038148d:	3199      	s32i.n	a9, a1, 12
4038148f:	63cc90        	minu	a12, a12, a9
40381492:	0add      	mov.n	a13, a10
40381494:	059d      	mov.n	a9, a5
40381496:	000086        	j	4038149c <gz_block+0xa4>
40381499:	0020f0        	nop
4038149c:	08ed      	mov.n	a14, a8
4038149e:	0c8c76        	loop	a12, 403814ae <gz_block+0xb6>
403814a1:	010ef2        	l8ui	a15, a14, 1
403814a4:	010d52        	l8ui	a5, a13, 1
403814a7:	ee1b      	addi.n	a14, a14, 1
403814a9:	019f57        	bne	a15, a5, 403814ae <gz_block+0xb6>
403814ac:	dd1b      	addi.n	a13, a13, 1
403814ae:	095d      	mov.n	a5, a9
403814b0:	c0ada0        	sub	a10, a13, a10
403814b3:	9a1b      	addi.n	a9, a10, 1
403814b5:	2a0c      	movi.n	a10, 2
403814b7:	023a97        	bltu	a10, a9, 403814bd <gz_block+0xc5>
403814ba:	ffde06        	j	40381436 <gz_block+0x3e>
403814bd:	02a182        	movi	a8, 0x102
403814c0:	4199      	s32i.n	a9, a1, 16
403814c2:	369987        	bne	a9, a8, 403814fc <gz_block+0x104>
403814c5:	4490b0        	extui	a9, a11, 0, 5
403814c8:	4185b0        	srli	a8, a11, 5
403814cb:	a08840        	addx4	a8, a8, a4
403814ce:	003956        	bnez	a9, 403814d5 <gz_block+0xdd>
403814d1:	0a0c      	movi.n	a10, 0
403814d3:	08a9      	s32i.n	a10, a8, 0
403814d5:	a3a0a2        	movi	a10, 163
403814d8:	401900        	ssl	a9
403814db:	a1ca00        	sll	a12, a10
403814de:	08d8      	l32i.n	a13, a8, 0
403814e0:	20cdc0        	or	a12, a13, a12
403814e3:	08c9      	s32i.n	a12, a8, 0
403814e5:	9c1c      	movi.n	a12, 25
403814e7:	0c39c7        	bltu	a9, a12, 403814f7 <gz_block+0xff>
403814ea:	0c2c      	movi.n	a12, 32
403814ec:	c09c90        	sub	a9, a12, a9
403814ef:	400900        	ssr	a9
403814f2:	9190a0        	srl	a9, a10
403814f5:	1899      	s32i.n	a9, a8, 4
403814f7:	ab8b      	addi.n	a10, a11, 8
403814f9:	0021c6        	j	40381584 <gz_block+0x18c>
403814fc:	fdc9c2        	addi	a12, a9, -3
403814ff:	0e8cf6        	bgeui	a12, 8, 40381511 <gz_block+0x119>
40381502:	fea082        	movi	a8, 254
40381505:	c98a      	add.n	a12, a9, a8
40381507:	04ad      	mov.n	a10, a4
40381509:	7188      	l32i.n	a8, a1, 28
4038150b:	0008e0        	callx8	a8
4038150e:	001c86        	j	40381584 <gz_block+0x18c>
40381511:	4181c0        	srli	a8, a12, 1
40381514:	190c      	movi.n	a9, 1
40381516:	0199      	s32i.n	a9, a1, 0
40381518:	0c88b6        	bltui	a8, 8, 40381528 <gz_block+0x130>
4038151b:	081c      	movi.n	a8, 16
4038151d:	208c80        	or	a8, a12, a8
40381520:	40f880        	nsau	a8, a8
40381523:	da1c      	movi.n	a10, 29
40381525:	c09a80        	sub	a9, a10, a8
40381528:	2199      	s32i.n	a9, a1, 8
4038152a:	400900        	ssr	a9
4038152d:	11c9      	s32i.n	a12, a1, 4
4038152f:	9180c0        	srl	a8, a12
40381532:	a08980        	addx4	a8, a9, a8
40381535:	3198      	l32i.n	a9, a1, 12
40381537:	c89a      	add.n	a12, a8, a9
40381539:	04ad      	mov.n	a10, a4
4038153b:	7188      	l32i.n	a8, a1, 28
4038153d:	0008e0        	callx8	a8
40381540:	21e8      	l32i.n	a14, a1, 8
40381542:	401e00        	ssl	a14
40381545:	0188      	l32i.n	a8, a1, 0
40381547:	a1b800        	sll	a11, a8
4038154a:	4490a0        	extui	a9, a10, 0, 5
4038154d:	4185a0        	srli	a8, a10, 5
40381550:	a08840        	addx4	a8, a8, a4
40381553:	003956        	bnez	a9, 4038155a <gz_block+0x162>
40381556:	0c0c      	movi.n	a12, 0
40381558:	08c9      	s32i.n	a12, a8, 0
4038155a:	bb0b      	addi.n	a11, a11, -1
4038155c:	11c8      	l32i.n	a12, a1, 4
4038155e:	10bcb0        	and	a11, a12, a11
40381561:	401900        	ssl	a9
40381564:	a1cb00        	sll	a12, a11
40381567:	08d8      	l32i.n	a13, a8, 0
40381569:	20cdc0        	or	a12, a13, a12
4038156c:	08c9      	s32i.n	a12, a8, 0
4038156e:	c9ea      	add.n	a12, a9, a14
40381570:	1d2c      	movi.n	a13, 33
40381572:	0c3cd7        	bltu	a12, a13, 40381582 <gz_block+0x18a>
40381575:	0c2c      	movi.n	a12, 32
40381577:	c09c90        	sub	a9, a12, a9
4038157a:	400900        	ssr	a9
4038157d:	9190b0        	srl	a9, a11
40381580:	1899      	s32i.n	a9, a8, 4
40381582:	aaea      	add.n	a10, a10, a14
40381584:	c08670        	sub	a8, a6, a7
40381587:	ffa0f2        	movi	a15, 255
4038158a:	fea1e1        	l32r	a14, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
4038158d:	41d5a0        	srli	a13, a10, 5
40381590:	cc1c      	movi.n	a12, 28
40381592:	ba5b      	addi.n	a11, a10, 5
40381594:	4148f6        	bgeui	a8, 4, 403815d9 <gz_block+0x1e1>
40381597:	1088f0        	and	a8, a8, a15
4038159a:	8e8a      	add.n	a8, a14, a8
4038159c:	0008e2        	l8ui	a14, a8, 0
4038159f:	4490a0        	extui	a9, a10, 0, 5
403815a2:	a08d40        	addx4	a8, a13, a4
403815a5:	003956        	bnez	a9, 403815ac <gz_block+0x1b4>
403815a8:	0a0c      	movi.n	a10, 0
403815aa:	08a9      	s32i.n	a10, a8, 0
403815ac:	41a3e0        	srli	a10, a14, 3
403815af:	401900        	ssl	a9
403815b2:	a1da00        	sll	a13, a10
403815b5:	08e8      	l32i.n	a14, a8, 0
403815b7:	20ded0        	or	a13, a14, a13
403815ba:	08d9      	s32i.n	a13, a8, 0
403815bc:	0c39c7        	bltu	a9, a12, 403815cc <gz_block+0x1d4>
403815bf:	0c2c      	movi.n	a12, 32
403815c1:	c09c90        	sub	a9, a12, a9
403815c4:	400900        	ssr	a9
403815c7:	9190a0        	srl	a9, a10
403815ca:	1899      	s32i.n	a9, a8, 4
403815cc:	4188      	l32i.n	a8, a1, 16
403815ce:	668a      	add.n	a6, a6, a8
403815d0:	02b637        	bgeu	a6, a3, 403815d6 <gz_block+0x1de>
403815d3:	ff9cc6        	j	4038144a <gz_block+0x52>
403815d6:	0027c6        	j	40381679 <gz_block+0x281>
403815d9:	419180        	srli	a9, a8, 1
403815dc:	0f49b6        	bltui	a9, 4, 403815ef <gz_block+0x1f7>
403815df:	890c      	movi.n	a9, 8
403815e1:	209890        	or	a9, a8, a9
403815e4:	40f990        	nsau	a9, a9
403815e7:	e71c      	movi.n	a7, 30
403815e9:	c09790        	sub	a9, a7, a9
403815ec:	000046        	j	403815f1 <gz_block+0x1f9>
403815ef:	190c      	movi.n	a9, 1
403815f1:	400900        	ssr	a9
403815f4:	917080        	srl	a7, a8
403815f7:	907970        	addx2	a7, a9, a7
403815fa:	10f7f0        	and	a15, a7, a15
403815fd:	eefa      	add.n	a14, a14, a15
403815ff:	000ef2        	l8ui	a15, a14, 0
40381602:	44e0a0        	extui	a14, a10, 0, 5
40381605:	a0ad40        	addx4	a10, a13, a4
40381608:	003e56        	bnez	a14, 4038160f <gz_block+0x217>
4038160b:	0d0c      	movi.n	a13, 0
4038160d:	0ad9      	s32i.n	a13, a10, 0
4038160f:	41d3f0        	srli	a13, a15, 3
40381612:	401e00        	ssl	a14
40381615:	a1fd00        	sll	a15, a13
40381618:	0a78      	l32i.n	a7, a10, 0
4038161a:	20f7f0        	or	a15, a7, a15
4038161d:	0af9      	s32i.n	a15, a10, 0
4038161f:	0c3ec7        	bltu	a14, a12, 4038162f <gz_block+0x237>
40381622:	0c2c      	movi.n	a12, 32
40381624:	c0cce0        	sub	a12, a12, a14
40381627:	400c00        	ssr	a12
4038162a:	91c0d0        	srl	a12, a13
4038162d:	1ac9      	s32i.n	a12, a10, 4
4038162f:	1a0c      	movi.n	a10, 1
40381631:	401900        	ssl	a9
40381634:	a1da00        	sll	a13, a10
40381637:	44c0b0        	extui	a12, a11, 0, 5
4038163a:	41a5b0        	srli	a10, a11, 5
4038163d:	a0aa40        	addx4	a10, a10, a4
40381640:	003c56        	bnez	a12, 40381647 <gz_block+0x24f>
40381643:	0e0c      	movi.n	a14, 0
40381645:	0ae9      	s32i.n	a14, a10, 0
40381647:	dd0b      	addi.n	a13, a13, -1
40381649:	1088d0        	and	a8, a8, a13
4038164c:	401c00        	ssl	a12
4038164f:	a1d800        	sll	a13, a8
40381652:	0ae8      	l32i.n	a14, a10, 0
40381654:	20ded0        	or	a13, a14, a13
40381657:	0ad9      	s32i.n	a13, a10, 0
40381659:	dc9a      	add.n	a13, a12, a9
4038165b:	1e2c      	movi.n	a14, 33
4038165d:	0c3de7        	bltu	a13, a14, 4038166d <gz_block+0x275>
40381660:	0d2c      	movi.n	a13, 32
40381662:	c0cdc0        	sub	a12, a13, a12
40381665:	400c00        	ssr	a12
40381668:	918080        	srl	a8, a8
4038166b:	1a89      	s32i.n	a8, a10, 4
4038166d:	bb9a      	add.n	a11, a11, a9
4038166f:	4188      	l32i.n	a8, a1, 16
40381671:	668a      	add.n	a6, a6, a8
40381673:	02b637        	bgeu	a6, a3, 40381679 <gz_block+0x281>
40381676:	ff7406        	j	4038144a <gz_block+0x52>
40381679:	00a1c2        	movi	a12, 0x100
4038167c:	04ad      	mov.n	a10, a4
4038167e:	7188      	l32i.n	a8, a1, 28
40381680:	0008e0        	callx8	a8
40381683:	0a2d      	mov.n	a2, a10
40381685:	f01d      	retw.n
	...

40381688 <gz_encode>:
40381688:	004136        	entry	a1, 32
4038168b:	fe6481        	l32r	a8, 4038101c <run+0xfdc> (1000 <corpus-0x3fc9f000>)
4038168e:	03b837        	bgeu	a8, a3, 40381695 <gz_encode+0xd>
40381691:	020c      	movi.n	a2, 0
40381693:	f01d      	retw.n
40381695:	070c      	movi.n	a7, 0
40381697:	1479      	s32i.n	a7, a4, 4
40381699:	fe6181        	l32r	a8, 40381020 <run+0xfe0> (88b1f <corpus-0x3fc174e1>)
4038169c:	0489      	s32i.n	a8, a4, 0
4038169e:	fe6181        	l32r	a8, 40381024 <run+0xfe4> (ff00 <corpus-0x3fc90100>)
403816a1:	2489      	s32i.n	a8, a4, 8
403816a3:	fe6181        	l32r	a8, 40381028 <run+0xfe8> (403813f8 <gz_block>)
403816a6:	02ad      	mov.n	a10, a2
403816a8:	03bd      	mov.n	a11, a3
403816aa:	04cd      	mov.n	a12, a4
403816ac:	05dd      	mov.n	a13, a5
403816ae:	0008e0        	callx8	a8
403816b1:	6a7b      	addi.n	a6, a10, 7
403816b3:	fe5e81        	l32r	a8, 4038102c <run+0xfec> (4038104c <gz_crc>)
403816b6:	02ad      	mov.n	a10, a2
403816b8:	03bd      	mov.n	a11, a3
403816ba:	05cd      	mov.n	a12, a5
403816bc:	0008e0        	callx8	a8
403816bf:	0a5d      	mov.n	a5, a10
403816c1:	887c      	movi.n	a8, -8
403816c3:	10b680        	and	a11, a6, a8
403816c6:	f4c050        	extui	a12, a5, 0, 16
403816c9:	061c      	movi.n	a6, 16
403816cb:	fe5921        	l32r	a2, 40381030 <run+0xff0> (40381a28 <gz_put>)
403816ce:	04ad      	mov.n	a10, a4
403816d0:	06dd      	mov.n	a13, a6
403816d2:	0002e0        	callx8	a2
403816d5:	0abd      	mov.n	a11, a10
403816d7:	400600        	ssr	a6
403816da:	91c050        	srl	a12, a5
403816dd:	04ad      	mov.n	a10, a4
403816df:	06dd      	mov.n	a13, a6
403816e1:	0002e0        	callx8	a2
403816e4:	0abd      	mov.n	a11, a10
403816e6:	04ad      	mov.n	a10, a4
403816e8:	03cd      	mov.n	a12, a3
403816ea:	06dd      	mov.n	a13, a6
403816ec:	0002e0        	callx8	a2
403816ef:	0abd      	mov.n	a11, a10
403816f1:	04ad      	mov.n	a10, a4
403816f3:	07cd      	mov.n	a12, a7
403816f5:	06dd      	mov.n	a13, a6
403816f7:	0002e0        	callx8	a2
403816fa:	4123a0        	srli	a2, a10, 3
403816fd:	f01d      	retw.n
	...

40381700 <gz_unpack>:
40381700:	008136        	entry	a1, 64
40381703:	485c      	movi.n	a8, 84
40381705:	02b387        	bgeu	a3, a8, 4038170b <gz_unpack+0xb>
40381708:	008f06        	j	40381948 <gz_unpack+0x248>
4038170b:	090c      	movi.n	a9, 0
4038170d:	385c      	movi.n	a8, 83
4038170f:	fe4961        	l32r	a6, 40381034 <run+0xff4> (3fca4d20 <corpus+0x4d20>)
40381712:	fe4ab1        	l32r	a11, 4038103c <run+0xffc> (1fffffff <corpus-0x1fca0001>)
40381715:	4159      	s32i.n	a5, a1, 16
40381717:	3129      	s32i.n	a2, a1, 12
40381719:	2169      	s32i.n	a6, a1, 8
4038171b:	1139      	s32i.n	a3, a1, 4
4038171d:	000286        	j	4038172b <gz_unpack+0x2b>
40381720:	004ce2        	s8i	a14, a12, 0
40381723:	991b      	addi.n	a9, a9, 1
40381725:	023837        	bltu	a8, a3, 4038172b <gz_unpack+0x2b>
40381728:	008706        	j	40381948 <gz_unpack+0x248>
4038172b:	41a380        	srli	a10, a8, 3
4038172e:	a2aa      	add.n	a10, a2, a10
40381730:	001aa2        	l16ui	a10, a10, 0
40381733:	24c080        	extui	a12, a8, 0, 3
40381736:	400c00        	ssr	a12
40381739:	91a0a0        	srl	a10, a10
4038173c:	84a0a0        	extui	a10, a10, 0, 9
4038173f:	90aa60        	addx2	a10, a10, a6
40381742:	001aa2        	l16ui	a10, a10, 0
40381745:	41cca0        	srli	a12, a10, 12
40381748:	88ca      	add.n	a8, a8, a12
4038174a:	84e0a0        	extui	a14, a10, 0, 9
4038174d:	17fef6        	bgeui	a14, 0x100, 40381768 <gz_unpack+0x68>
40381750:	023957        	bltu	a9, a5, 40381756 <gz_unpack+0x56>
40381753:	007c46        	j	40381948 <gz_unpack+0x248>
40381756:	10a9b0        	and	a10, a9, a11
40381759:	c4aa      	add.n	a12, a4, a10
4038175b:	14a090        	extui	a10, a9, 0, 2
4038175e:	fbea56        	bnez	a10, 40381720 <gz_unpack+0x20>
40381761:	0a0c      	movi.n	a10, 0
40381763:	0ca9      	s32i.n	a10, a12, 0
40381765:	ffedc6        	j	40381720 <gz_unpack+0x20>
40381768:	1da1d2        	movi	a13, 0x11d
4038176b:	02bde7        	bgeu	a13, a14, 40381771 <gz_unpack+0x71>
4038176e:	007586        	j	40381948 <gz_unpack+0x248>
40381771:	02fe66        	bnei	a14, 0x100, 40381777 <gz_unpack+0x77>
40381774:	007506        	j	4038194c <gz_unpack+0x24c>
40381777:	ffaef2        	movi	a15, 0xfffffeff
4038177a:	1c0c      	movi.n	a12, 1
4038177c:	021ed7        	beq	a14, a13, 40381782 <gz_unpack+0x82>
4038177f:	002d46        	j	40381838 <gz_unpack+0x138>
40381782:	02a1d2        	movi	a13, 0x102
40381785:	f7aea2        	movi	a10, 0xfffffef7
40381788:	aeaa      	add.n	a10, a14, a10
4038178a:	471c      	movi.n	a7, 20
4038178c:	08ba77        	bgeu	a10, a7, 40381798 <gz_unpack+0x98>
4038178f:	aefa      	add.n	a10, a14, a15
40381791:	41a2a0        	srli	a10, a10, 2
40381794:	8a8a      	add.n	a8, a10, a8
40381796:	880b      	addi.n	a8, a8, -1
40381798:	44f080        	extui	a15, a8, 0, 5
4038179b:	41a580        	srli	a10, a8, 5
4038179e:	a07a20        	addx4	a7, a10, a2
403817a1:	07a8      	l32i.n	a10, a7, 0
403817a3:	400f00        	ssr	a15
403817a6:	91e0a0        	srl	a14, a10
403817a9:	ca1c      	movi.n	a10, 28
403817ab:	0f3fa7        	bltu	a15, a10, 403817be <gz_unpack+0xbe>
403817ae:	0a2c      	movi.n	a10, 32
403817b0:	c0aaf0        	sub	a10, a10, a15
403817b3:	17f8      	l32i.n	a15, a7, 4
403817b5:	401a00        	ssl	a10
403817b8:	a1af00        	sll	a10, a15
403817bb:	20eea0        	or	a14, a14, a10
403817be:	44a0e0        	extui	a10, a14, 0, 5
403817c1:	ffa0e2        	movi	a14, 255
403817c4:	10aae0        	and	a10, a10, a14
403817c7:	fe12e1        	l32r	a14, 40381010 <run+0xfd0> (3fca4000 <corpus+0x4000>)
403817ca:	aeaa      	add.n	a10, a14, a10
403817cc:	000aa2        	l8ui	a10, a10, 0
403817cf:	41f3a0        	srli	a15, a10, 3
403817d2:	da1c      	movi.n	a10, 29
403817d4:	02baf7        	bgeu	a10, a15, 403817da <gz_unpack+0xda>
403817d7:	005b46        	j	40381948 <gz_unpack+0x248>
403817da:	885b      	addi.n	a8, a8, 5
403817dc:	764fb6        	bltui	a15, 4, 40381856 <gz_unpack+0x156>
403817df:	41a1f0        	srli	a10, a15, 1
403817e2:	ea0b      	addi.n	a14, a10, -1
403817e4:	04a0f0        	extui	a10, a15, 0, 1
403817e7:	aa2b      	addi.n	a10, a10, 2
403817e9:	401e00        	ssl	a14
403817ec:	a13a00        	sll	a3, a10
403817ef:	41a580        	srli	a10, a8, 5
403817f2:	a06a20        	addx4	a6, a10, a2
403817f5:	0678      	l32i.n	a7, a6, 0
403817f7:	44a080        	extui	a10, a8, 0, 5
403817fa:	400a00        	ssr	a10
403817fd:	917070        	srl	a7, a7
40381800:	5aea      	add.n	a5, a10, a14
40381802:	1f2c      	movi.n	a15, 33
40381804:	0f35f7        	bltu	a5, a15, 40381817 <gz_unpack+0x117>
40381807:	0f2c      	movi.n	a15, 32
40381809:	c0afa0        	sub	a10, a15, a10
4038180c:	16f8      	l32i.n	a15, a6, 4
4038180e:	401a00        	ssl	a10
40381811:	a1af00        	sll	a10, a15
40381814:	2077a0        	or	a7, a7, a10
40381817:	4158      	l32i.n	a5, a1, 16
40381819:	2168      	l32i.n	a6, a1, 8
4038181b:	88ea      	add.n	a8, a8, a14
4038181d:	1a0c      	movi.n	a10, 1
4038181f:	401e00        	ssl	a14
40381822:	a1aa00        	sll	a10, a10
40381825:	aa0b      	addi.n	a10, a10, -1
40381827:	10a7a0        	and	a10, a7, a10
4038182a:	a3aa      	add.n	a10, a3, a10
4038182c:	ea1b      	addi.n	a14, a10, 1
4038182e:	1138      	l32i.n	a3, a1, 4
40381830:	3128      	l32i.n	a2, a1, 12
40381832:	28b9e7        	bgeu	a9, a14, 4038185e <gz_unpack+0x15e>
40381835:	0043c6        	j	40381948 <gz_unpack+0x248>
40381838:	09a1a2        	movi	a10, 0x109
4038183b:	023ea7        	bltu	a14, a10, 40381841 <gz_unpack+0x141>
4038183e:	0028c6        	j	403818e5 <gz_unpack+0x1e5>
40381841:	02afa2        	movi	a10, -254
40381844:	deaa      	add.n	a13, a14, a10
40381846:	f7aea2        	movi	a10, 0xfffffef7
40381849:	aeaa      	add.n	a10, a14, a10
4038184b:	471c      	movi.n	a7, 20
4038184d:	023a77        	bltu	a10, a7, 40381853 <gz_unpack+0x153>
40381850:	ffd106        	j	40381798 <gz_unpack+0x98>
40381853:	ffce06        	j	4038178f <gz_unpack+0x8f>
40381856:	ef1b      	addi.n	a14, a15, 1
40381858:	02b9e7        	bgeu	a9, a14, 4038185e <gz_unpack+0x15e>
4038185b:	003a46        	j	40381948 <gz_unpack+0x248>
4038185e:	c0a590        	sub	a10, a5, a9
40381861:	02bad7        	bgeu	a10, a13, 40381867 <gz_unpack+0x167>
40381864:	003806        	j	40381948 <gz_unpack+0x248>
40381867:	ebad16        	beqz	a13, 40381725 <gz_unpack+0x25>
4038186a:	20a9d0        	or	a10, a9, a13
4038186d:	fdf2f1        	l32r	a15, 40381038 <run+0xff8> (fffffff <corpus-0x2fca0001>)
40381870:	3d3fa7        	bltu	a15, a10, 403818b1 <gz_unpack+0x1b1>
40381873:	ae0b      	addi.n	a10, a14, -1
40381875:	38ba97        	bgeu	a10, a9, 403818b1 <gz_unpack+0x1b1>
40381878:	035d16        	beqz	a13, 403818b1 <gz_unpack+0x1b1>
4038187b:	a49a      	add.n	a10, a4, a9
4038187d:	c0cae0        	sub	a12, a10, a14
40381880:	99da      	add.n	a9, a9, a13
40381882:	60e090        	neg	a14, a9
40381885:	3f0c      	movi.n	a15, 3
40381887:	10eef0        	and	a14, a14, a15
4038188a:	000086        	j	40381890 <gz_unpack+0x190>
4038188d:	0020f0        	nop
40381890:	0afd      	mov.n	a15, a10
40381892:	098d76        	loop	a13, 4038189f <gz_unpack+0x19f>
40381895:	000c72        	l8ui	a7, a12, 0
40381898:	cc1b      	addi.n	a12, a12, 1
4038189a:	004f72        	s8i	a7, a15, 0
4038189d:	ff1b      	addi.n	a15, a15, 1
4038189f:	00be16        	beqz	a14, 403818ae <gz_unpack+0x1ae>
403818a2:	070c      	movi.n	a7, 0
403818a4:	004f72        	s8i	a7, a15, 0
403818a7:	ff1b      	addi.n	a15, a15, 1
403818a9:	ee0b      	addi.n	a14, a14, -1
403818ab:	ff5e56        	bnez	a14, 403818a4 <gz_unpack+0x1a4>
403818ae:	ff9cc6        	j	40381725 <gz_unpack+0x25>
403818b1:	dd0b      	addi.n	a13, a13, -1
403818b3:	60e0e0        	neg	a14, a14
403818b6:	000186        	j	403818c0 <gz_unpack+0x1c0>
403818b9:	dd0b      	addi.n	a13, a13, -1
403818bb:	991b      	addi.n	a9, a9, 1
403818bd:	e64f16        	beqz	a15, 40381725 <gz_unpack+0x25>
403818c0:	10a9b0        	and	a10, a9, a11
403818c3:	f4aa      	add.n	a15, a4, a10
403818c5:	ae9a      	add.n	a10, a14, a9
403818c7:	a4aa      	add.n	a10, a4, a10
403818c9:	000a72        	l8ui	a7, a10, 0
403818cc:	14a090        	extui	a10, a9, 0, 2
403818cf:	003a56        	bnez	a10, 403818d6 <gz_unpack+0x1d6>
403818d2:	0a0c      	movi.n	a10, 0
403818d4:	0fa9      	s32i.n	a10, a15, 0
403818d6:	004f72        	s8i	a7, a15, 0
403818d9:	0a0c      	movi.n	a10, 0
403818db:	0cfd      	mov.n	a15, a12
403818dd:	d89da7        	bne	a13, a10, 403818b9 <gz_unpack+0x1b9>
403818e0:	0afd      	mov.n	a15, a10
403818e2:	fff4c6        	j	403818b9 <gz_unpack+0x1b9>
403818e5:	aefa      	add.n	a10, a14, a15
403818e7:	41d2a0        	srli	a13, a10, 2
403818ea:	dd0b      	addi.n	a13, a13, -1
403818ec:	14a0a0        	extui	a10, a10, 0, 2
403818ef:	aa4b      	addi.n	a10, a10, 4
403818f1:	401d00        	ssl	a13
403818f4:	a1aa00        	sll	a10, a10
403818f7:	01a9      	s32i.n	a10, a1, 0
403818f9:	41a580        	srli	a10, a8, 5
403818fc:	a02a20        	addx4	a2, a10, a2
403818ff:	0268      	l32i.n	a6, a2, 0
40381901:	44a080        	extui	a10, a8, 0, 5
40381904:	400a00        	ssr	a10
40381907:	916060        	srl	a6, a6
4038190a:	5ada      	add.n	a5, a10, a13
4038190c:	172c      	movi.n	a7, 33
4038190e:	0f3577        	bltu	a5, a7, 40381921 <gz_unpack+0x221>
40381911:	072c      	movi.n	a7, 32
40381913:	c0a7a0        	sub	a10, a7, a10
40381916:	1278      	l32i.n	a7, a2, 4
40381918:	401a00        	ssl	a10
4038191b:	a1a700        	sll	a10, a7
4038191e:	2066a0        	or	a6, a6, a10
40381921:	401d00        	ssl	a13
40381924:	a1ac00        	sll	a10, a12
40381927:	aa0b      	addi.n	a10, a10, -1
40381929:	10a6a0        	and	a10, a6, a10
4038192c:	01d8      	l32i.n	a13, a1, 0
4038192e:	adaa      	add.n	a10, a13, a10
40381930:	da3b      	addi.n	a13, a10, 3
40381932:	4158      	l32i.n	a5, a1, 16
40381934:	3128      	l32i.n	a2, a1, 12
40381936:	2168      	l32i.n	a6, a1, 8
40381938:	f7aea2        	movi	a10, 0xfffffef7
4038193b:	aeaa      	add.n	a10, a14, a10
4038193d:	471c      	movi.n	a7, 20
4038193f:	02ba77        	bgeu	a10, a7, 40381945 <gz_unpack+0x245>
40381942:	ff9246        	j	4038178f <gz_unpack+0x8f>
40381945:	ff93c6        	j	40381798 <gz_unpack+0x98>
40381948:	020c      	movi.n	a2, 0
4038194a:	f01d      	retw.n
4038194c:	0b0c      	movi.n	a11, 0
4038194e:	1a0c      	movi.n	a10, 1
40381950:	0acd      	mov.n	a12, a10
40381952:	111597        	beq	a5, a9, 40381967 <gz_unpack+0x267>
40381955:	0bcd      	mov.n	a12, a11
40381957:	419330        	srli	a9, a3, 3
4038195a:	887b      	addi.n	a8, a8, 7
4038195c:	418380        	srli	a8, a8, 3
4038195f:	0f9897        	bne	a8, a9, 40381972 <gz_unpack+0x272>
40381962:	102ca0        	and	a2, a12, a10
40381965:	f01d      	retw.n
40381967:	419330        	srli	a9, a3, 3
4038196a:	887b      	addi.n	a8, a8, 7
4038196c:	418380        	srli	a8, a8, 3
4038196f:	ef1897        	beq	a8, a9, 40381962 <gz_unpack+0x262>
40381972:	0bad      	mov.n	a10, a11
40381974:	102ca0        	and	a2, a12, a10
40381977:	f01d      	retw.n
40381979:	000000        	ill

4038197c <gz_decode>:
4038197c:	006136        	entry	a1, 48
4038197f:	ecc382        	addi	a8, a3, -20
40381982:	fdaf91        	l32r	a9, 40381040 <run+0x1000> (1fec <corpus-0x3fc9e014>)
40381985:	563987        	bltu	a9, a8, 403819df <gz_decode+0x63>
40381988:	0268      	l32i.n	a6, a2, 0
4038198a:	0b5c      	movi.n	a11, 80
4038198c:	3c0c      	movi.n	a12, 3
4038198e:	fdad71        	l32r	a7, 40381044 <run+0x1004> (40381a94 <gz_get>)
40381991:	02ad      	mov.n	a10, a2
40381993:	0007e0        	callx8	a7
40381996:	fda281        	l32r	a8, 40381020 <run+0xfe0> (88b1f <corpus-0x3fc174e1>)
40381999:	429687        	bne	a6, a8, 403819df <gz_decode+0x63>
4038199c:	3f3a66        	bnei	a10, 3, 403819df <gz_decode+0x63>
4038199f:	086c      	movi.n	a8, -32
403819a1:	b0b380        	addx8	a11, a3, a8
403819a4:	061c      	movi.n	a6, 16
403819a6:	02ad      	mov.n	a10, a2
403819a8:	06cd      	mov.n	a12, a6
403819aa:	0007e0        	callx8	a7
403819ad:	21a9      	s32i.n	a10, a1, 8
403819af:	087c      	movi.n	a8, -16
403819b1:	b0b380        	addx8	a11, a3, a8
403819b4:	02ad      	mov.n	a10, a2
403819b6:	06cd      	mov.n	a12, a6
403819b8:	0007e0        	callx8	a7
403819bb:	2198      	l32i.n	a9, a1, 8
403819bd:	fd9781        	l32r	a8, 4038101c <run+0xfdc> (1000 <corpus-0x3fc9f000>)
403819c0:	1b3897        	bltu	a8, a9, 403819df <gz_decode+0x63>
403819c3:	018a56        	bnez	a10, 403819df <gz_decode+0x63>
403819c6:	c0af82        	movi	a8, -64
403819c9:	b06380        	addx8	a6, a3, a8
403819cc:	fd9f81        	l32r	a8, 40381048 <run+0x1008> (40381700 <gz_unpack>)
403819cf:	02ad      	mov.n	a10, a2
403819d1:	06bd      	mov.n	a11, a6
403819d3:	04cd      	mov.n	a12, a4
403819d5:	093d      	mov.n	a3, a9
403819d7:	03dd      	mov.n	a13, a3
403819d9:	0008e0        	callx8	a8
403819dc:	003a56        	bnez	a10, 403819e3 <gz_decode+0x67>
403819df:	020c      	movi.n	a2, 0
403819e1:	f01d      	retw.n
403819e3:	0c1c      	movi.n	a12, 16
403819e5:	01c9      	s32i.n	a12, a1, 0
403819e7:	02ad      	mov.n	a10, a2
403819e9:	06bd      	mov.n	a11, a6
403819eb:	0007e0        	callx8	a7
403819ee:	11a9      	s32i.n	a10, a1, 4
403819f0:	10c6b2        	addi	a11, a6, 16
403819f3:	02ad      	mov.n	a10, a2
403819f5:	01c8      	l32i.n	a12, a1, 0
403819f7:	0007e0        	callx8	a7
403819fa:	118a00        	slli	a8, a10, 16
403819fd:	1198      	l32i.n	a9, a1, 4
403819ff:	207980        	or	a7, a9, a8
40381a02:	fd8a81        	l32r	a8, 4038102c <run+0xfec> (4038104c <gz_crc>)
40381a05:	04ad      	mov.n	a10, a4
40381a07:	03bd      	mov.n	a11, a3
40381a09:	05cd      	mov.n	a12, a5
40381a0b:	0008e0        	callx8	a8
40381a0e:	031a77        	beq	a10, a7, 40381a15 <gz_decode+0x99>
40381a11:	020c      	movi.n	a2, 0
40381a13:	f01d      	retw.n
40381a15:	120c      	movi.n	a2, 1
40381a17:	f01d      	retw.n
40381a19:	000000        	ill

40381a1c <gz_byte>:
40381a1c:	004136        	entry	a1, 32
40381a1f:	823a      	add.n	a8, a2, a3
40381a21:	000822        	l8ui	a2, a8, 0
40381a24:	f01d      	retw.n
	...

40381a28 <gz_put>:
40381a28:	004136        	entry	a1, 32
40381a2b:	449030        	extui	a9, a3, 0, 5
40381a2e:	418530        	srli	a8, a3, 5
40381a31:	a08820        	addx4	a8, a8, a2
40381a34:	003956        	bnez	a9, 40381a3b <gz_put+0x13>
40381a37:	0a0c      	movi.n	a10, 0
40381a39:	08a9      	s32i.n	a10, a8, 0
40381a3b:	401900        	ssl	a9
40381a3e:	a1a400        	sll	a10, a4
40381a41:	08b8      	l32i.n	a11, a8, 0
40381a43:	20aba0        	or	a10, a11, a10
40381a46:	08a9      	s32i.n	a10, a8, 0
40381a48:	a95a      	add.n	a10, a9, a5
40381a4a:	1b2c      	movi.n	a11, 33
40381a4c:	0c3ab7        	bltu	a10, a11, 40381a5c <gz_put+0x34>
40381a4f:	0a2c      	movi.n	a10, 32
40381a51:	c09a90        	sub	a9, a10, a9
40381a54:	400900        	ssr	a9
40381a57:	919040        	srl	a9, a4
40381a5a:	1899      	s32i.n	a9, a8, 4
40381a5c:	235a      	add.n	a2, a3, a5
40381a5e:	f01d      	retw.n

40381a60 <gz_match>:
40381a60:	004136        	entry	a1, 32
40381a63:	25b357        	bgeu	a3, a5, 40381a8c <gz_match+0x2c>
40381a66:	924a      	add.n	a9, a2, a4
40381a68:	a23a      	add.n	a10, a2, a3
40381a6a:	180c      	movi.n	a8, 1
40381a6c:	01a1b2        	movi	a11, 0x101
40381a6f:	082d      	mov.n	a2, a8
40381a71:	820b      	addi.n	a8, a2, -1
40381a73:	c98a      	add.n	a12, a9, a8
40381a75:	000cc2        	l8ui	a12, a12, 0
40381a78:	da8a      	add.n	a13, a10, a8
40381a7a:	000dd2        	l8ui	a13, a13, 0
40381a7d:	0f9dc7        	bne	a13, a12, 40381a90 <gz_match+0x30>
40381a80:	063b27        	bltu	a11, a2, 40381a8a <gz_match+0x2a>
40381a83:	c32a      	add.n	a12, a3, a2
40381a85:	821b      	addi.n	a8, a2, 1
40381a87:	e43c57        	bltu	a12, a5, 40381a6f <gz_match+0xf>
40381a8a:	f01d      	retw.n
40381a8c:	020c      	movi.n	a2, 0
40381a8e:	f01d      	retw.n
40381a90:	082d      	mov.n	a2, a8
40381a92:	f01d      	retw.n

40381a94 <gz_get>:
40381a94:	004136        	entry	a1, 32
40381a97:	418530        	srli	a8, a3, 5
40381a9a:	a09820        	addx4	a9, a8, a2
40381a9d:	0988      	l32i.n	a8, a9, 0
40381a9f:	44a030        	extui	a10, a3, 0, 5
40381aa2:	400a00        	ssr	a10
40381aa5:	918080        	srl	a8, a8
40381aa8:	ba4a      	add.n	a11, a10, a4
40381aaa:	1c2c      	movi.n	a12, 33
40381aac:	0f3bc7        	bltu	a11, a12, 40381abf <gz_get+0x2b>
40381aaf:	0b2c      	movi.n	a11, 32
40381ab1:	c0aba0        	sub	a10, a11, a10
40381ab4:	1998      	l32i.n	a9, a9, 4
40381ab6:	401a00        	ssl	a10
40381ab9:	a19900        	sll	a9, a9
40381abc:	208890        	or	a8, a8, a9
40381abf:	190c      	movi.n	a9, 1
40381ac1:	401400        	ssl	a4
40381ac4:	a19900        	sll	a9, a9
40381ac7:	990b      	addi.n	a9, a9, -1
40381ac9:	102890        	and	a2, a8, a9
40381acc:	f01d      	retw.n
	...

40381ad0 <gz_read_length>:
40381ad0:	004136        	entry	a1, 32
40381ad3:	1da182        	movi	a8, 0x11d
40381ad6:	049487        	bne	a4, a8, 40381ade <gz_read_length+0xe>
40381ad9:	02a122        	movi	a2, 0x102
40381adc:	f01d      	retw.n
40381ade:	09a182        	movi	a8, 0x109
40381ae1:	06b487        	bgeu	a4, a8, 40381aeb <gz_read_length+0x1b>
40381ae4:	02af82        	movi	a8, -254
40381ae7:	248a      	add.n	a2, a4, a8
40381ae9:	f01d      	retw.n
40381aeb:	ffae82        	movi	a8, 0xfffffeff
40381aee:	948a      	add.n	a9, a4, a8
40381af0:	418290        	srli	a8, a9, 2
40381af3:	880b      	addi.n	a8, a8, -1
40381af5:	149090        	extui	a9, a9, 0, 2
40381af8:	994b      	addi.n	a9, a9, 4
40381afa:	401800        	ssl	a8
40381afd:	a19900        	sll	a9, a9
40381b00:	41a530        	srli	a10, a3, 5
40381b03:	a0ba20        	addx4	a11, a10, a2
40381b06:	0ba8      	l32i.n	a10, a11, 0
40381b08:	44c030        	extui	a12, a3, 0, 5
40381b0b:	400c00        	ssr	a12
40381b0e:	91a0a0        	srl	a10, a10
40381b11:	dc8a      	add.n	a13, a12, a8
40381b13:	1e2c      	movi.n	a14, 33
40381b15:	0f3de7        	bltu	a13, a14, 40381b28 <gz_read_length+0x58>
40381b18:	0d2c      	movi.n	a13, 32
40381b1a:	c0cdc0        	sub	a12, a13, a12
40381b1d:	1bb8      	l32i.n	a11, a11, 4
40381b1f:	401c00        	ssl	a12
40381b22:	a1bb00        	sll	a11, a11
40381b25:	20aab0        	or	a10, a10, a11
40381b28:	1b0c      	movi.n	a11, 1
40381b2a:	401800        	ssl	a8
40381b2d:	a18b00        	sll	a8, a11
40381b30:	880b      	addi.n	a8, a8, -1
40381b32:	108a80        	and	a8, a10, a8
40381b35:	898a      	add.n	a8, a9, a8
40381b37:	283b      	addi.n	a2, a8, 3
40381b39:	f01d      	retw.n
