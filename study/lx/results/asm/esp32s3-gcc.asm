
build/lx/esp32s3-gcc.elf:     file format elf32-xtensa-le


Disassembly of section .boot:

40380000 <_start-0x8>:
40380000:	0004000f 	
40380004:	3fcd0000 	

40380008 <_start>:
40380008:	fffe21        	l32r	a2, 40380000 <scratch+0x6cffdc> (4000f <corpus-0x3fc5fff1>)
4038000b:	13e620        	wsr.ps	a2
4038000e:	002010        	rsync
40380011:	fffc11        	l32r	a1, 40380004 <scratch+0x6cffe0> (3fcd0000 <scratch+0x1ffdc>)
40380014:	0002a5        	call8	40380040 <run>
40380017:	007000        	waiti	0
4038001a:	ffff06        	j	4038001a <_start+0x12>
4038001d:	00          	.byte	00
4038001e:	00          	.byte	00
4038001f:	00          	.byte	00
40380020:	3fca0000 	
40380024:	3fca4004 	
40380028:	3fcb0024 	
4038002c:	00001000 	
40380030:	00002008 	
40380034:	00003008 	
40380038:	3fca4000 	
4038003c:	00001234 	

40380040 <run>:
40380040:	004136        	entry	a1, 32
40380043:	fff761        	l32r	a6, 40380020 <_start+0x18> (3fca0000 <corpus>)
40380046:	fff771        	l32r	a7, 40380024 <_start+0x1c> (3fca4004 <output>)
40380049:	fff721        	l32r	a2, 40380028 <_start+0x20> (3fcb0024 <scratch>)
4038004c:	fff931        	l32r	a3, 40380030 <_start+0x28> (2008 <corpus-0x3fc9dff8>)
4038004f:	fff941        	l32r	a4, 40380034 <_start+0x2c> (3008 <corpus-0x3fc9cff8>)
40380052:	578b      	addi.n	a5, a7, 8
40380054:	fff5d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0024 <scratch>)
40380057:	fff5b1        	l32r	a11, 4038002c <_start+0x24> (1000 <corpus-0x3fc9f000>)
4038005a:	05cd      	mov.n	a12, a5
4038005c:	06ad      	mov.n	a10, a6
4038005e:	0165e5        	call8	403816bc <gz_encode>
40380061:	fff1d1        	l32r	a13, 40380028 <_start+0x20> (3fcb0024 <scratch>)
40380064:	07a9      	s32i.n	a10, a7, 0
40380066:	0abd      	mov.n	a11, a10
40380068:	c73a      	add.n	a12, a7, a3
4038006a:	20a550        	or	a10, a5, a5
4038006d:	01b465        	call8	40381bb4 <gz_decode>
40380070:	17a9      	s32i.n	a10, a7, 4
40380072:	774a      	add.n	a7, a7, a4
40380074:	10d662        	addmi	a6, a6, 0x1000
40380077:	d79727        	bne	a7, a2, 40380052 <run+0x12>
4038007a:	ffef81        	l32r	a8, 40380038 <_start+0x30> (3fca4000 <finished>)
4038007d:	ffef91        	l32r	a9, 4038003c <_start+0x34> (1234 <corpus-0x3fc9edcc>)
40380080:	0020c0        	memw
40380083:	0899      	s32i.n	a9, a8, 0
40380085:	f01d      	retw.n
	...

Disassembly of section .codec:

40381000 <gz_crc-0x4>:
40381000:	edb88320 	

40381004 <gz_crc>:
40381004:	004136        	entry	a1, 32
40381007:	fffe91        	l32r	a9, 40381000 <run+0xfc0> (edb88320 <gz_read_length+0xad8064c4>)
4038100a:	04dd      	mov.n	a13, a4
4038100c:	02ed      	mov.n	a14, a2
4038100e:	03fd      	mov.n	a15, a3
40381010:	04cd      	mov.n	a12, a4
40381012:	0a0c      	movi.n	a10, 0
40381014:	00a1b2        	movi	a11, 0x100
40381017:	000346        	j	40381028 <gz_crc+0x24>
4038101a:	090c      	movi.n	a9, 0
4038101c:	f87c      	movi.n	a8, -1
4038101e:	0fbd      	mov.n	a11, a15
40381020:	08cf56        	bnez	a15, 403810b0 <gz_crc+0xac>
40381023:	0f8d      	mov.n	a8, a15
40381025:	002c86        	j	403810db <gz_crc+0xd7>
40381028:	0480a0        	extui	a8, a10, 0, 1
4038102b:	608080        	neg	a8, a8
4038102e:	4171a0        	srli	a7, a10, 1
40381031:	108890        	and	a8, a8, a9
40381034:	308870        	xor	a8, a8, a7
40381037:	047080        	extui	a7, a8, 0, 1
4038103a:	607070        	neg	a7, a7
4038103d:	107790        	and	a7, a7, a9
40381040:	418180        	srli	a8, a8, 1
40381043:	308870        	xor	a8, a8, a7
40381046:	047080        	extui	a7, a8, 0, 1
40381049:	607070        	neg	a7, a7
4038104c:	107790        	and	a7, a7, a9
4038104f:	418180        	srli	a8, a8, 1
40381052:	308870        	xor	a8, a8, a7
40381055:	047080        	extui	a7, a8, 0, 1
40381058:	607070        	neg	a7, a7
4038105b:	107790        	and	a7, a7, a9
4038105e:	418180        	srli	a8, a8, 1
40381061:	308870        	xor	a8, a8, a7
40381064:	047080        	extui	a7, a8, 0, 1
40381067:	607070        	neg	a7, a7
4038106a:	107790        	and	a7, a7, a9
4038106d:	418180        	srli	a8, a8, 1
40381070:	308870        	xor	a8, a8, a7
40381073:	047080        	extui	a7, a8, 0, 1
40381076:	607070        	neg	a7, a7
40381079:	107790        	and	a7, a7, a9
4038107c:	418180        	srli	a8, a8, 1
4038107f:	308870        	xor	a8, a8, a7
40381082:	047080        	extui	a7, a8, 0, 1
40381085:	607070        	neg	a7, a7
40381088:	107790        	and	a7, a7, a9
4038108b:	418180        	srli	a8, a8, 1
4038108e:	308870        	xor	a8, a8, a7
40381091:	047080        	extui	a7, a8, 0, 1
40381094:	607070        	neg	a7, a7
40381097:	418180        	srli	a8, a8, 1
4038109a:	107790        	and	a7, a7, a9
4038109d:	308870        	xor	a8, a8, a7
403810a0:	0c89      	s32i.n	a8, a12, 0
403810a2:	aa1b      	addi.n	a10, a10, 1
403810a4:	cc4b      	addi.n	a12, a12, 4
403810a6:	bb0b      	addi.n	a11, a11, -1
403810a8:	f7cb56        	bnez	a11, 40381028 <gz_crc+0x24>
403810ab:	ffdac6        	j	4038101a <gz_crc+0x16>
403810ae:	00          	.byte	00
403810af:	00          	.byte	00
403810b0:	41a290        	srli	a10, a9, 2
403810b3:	a0aae0        	addx4	a10, a10, a14
403810b6:	0aa8      	l32i.n	a10, a10, 0
403810b8:	41c880        	srli	a12, a8, 8
403810bb:	402900        	ssa8l	a9
403810be:	91a0a0        	srl	a10, a10
403810c1:	3088a0        	xor	a8, a8, a10
403810c4:	748080        	extui	a8, a8, 0, 8
403810c7:	a088d0        	addx4	a8, a8, a13
403810ca:	0888      	l32i.n	a8, a8, 0
403810cc:	991b      	addi.n	a9, a9, 1
403810ce:	3088c0        	xor	a8, a8, a12
403810d1:	bb0b      	addi.n	a11, a11, -1
403810d3:	fd9b56        	bnez	a11, 403810b0 <gz_crc+0xac>
403810d6:	f97c      	movi.n	a9, -1
403810d8:	308890        	xor	a8, a8, a9
403810db:	082d      	mov.n	a2, a8
403810dd:	f01d      	retw.n
403810df:	00          	.byte	00
403810e0:	0000aaaa 	
403810e4:	00005555 	
403810e8:	0000cccc 	
403810ec:	00003333 	
403810f0:	0000f0f0 	
403810f4:	00000f0f 	

403810f8 <gz_rev>:
403810f8:	004136        	entry	a1, 32
403810fb:	fff981        	l32r	a8, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
403810fe:	922a      	add.n	a9, a2, a2
40381100:	109980        	and	a9, a9, a8
40381103:	fff881        	l32r	a8, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
40381106:	412120        	srli	a2, a2, 1
40381109:	102280        	and	a2, a2, a8
4038110c:	fff7a1        	l32r	a10, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
4038110f:	209920        	or	a9, a9, a2
40381112:	1189e0        	slli	a8, a9, 2
40381115:	1088a0        	and	a8, a8, a10
40381118:	fff5a1        	l32r	a10, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
4038111b:	419290        	srli	a9, a9, 2
4038111e:	1099a0        	and	a9, a9, a10
40381121:	208890        	or	a8, a8, a9
40381124:	fff3a1        	l32r	a10, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
40381127:	1198c0        	slli	a9, a8, 4
4038112a:	1099a0        	and	a9, a9, a10
4038112d:	fff1a1        	l32r	a10, 403810f4 <gz_crc+0xf0> (f0f <corpus-0x3fc9f0f1>)
40381130:	418480        	srli	a8, a8, 4
40381133:	1088a0        	and	a8, a8, a10
40381136:	208980        	or	a8, a9, a8
40381139:	112880        	slli	a2, a8, 8
4038113c:	f42020        	extui	a2, a2, 0, 16
4038113f:	418880        	srli	a8, a8, 8
40381142:	f0c332        	addi	a3, a3, -16
40381145:	202280        	or	a2, a2, a8
40381148:	603030        	neg	a3, a3
4038114b:	400300        	ssr	a3
4038114e:	912020        	srl	a2, a2
40381151:	f01d      	retw.n
	...

40381154 <gz_symbol>:
40381154:	004136        	entry	a1, 32
40381157:	41a530        	srli	a10, a3, 5
4038115a:	8fa092        	movi	a9, 143
4038115d:	448030        	extui	a8, a3, 0, 5
40381160:	a02a20        	addx4	a2, a10, a2
40381163:	663947        	bltu	a9, a4, 403811cd <gz_symbol+0x79>
40381166:	ffdea1        	l32r	a10, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
40381169:	30c442        	addi	a4, a4, 48
4038116c:	944a      	add.n	a9, a4, a4
4038116e:	1099a0        	and	a9, a9, a10
40381171:	ffdca1        	l32r	a10, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
40381174:	414140        	srli	a4, a4, 1
40381177:	1044a0        	and	a4, a4, a10
4038117a:	ffdbb1        	l32r	a11, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
4038117d:	209940        	or	a9, a9, a4
40381180:	11a9e0        	slli	a10, a9, 2
40381183:	10aab0        	and	a10, a10, a11
40381186:	ffd9b1        	l32r	a11, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
40381189:	419290        	srli	a9, a9, 2
4038118c:	1099b0        	and	a9, a9, a11
4038118f:	209a90        	or	a9, a10, a9
40381192:	ffd7b1        	l32r	a11, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
40381195:	11a9c0        	slli	a10, a9, 4
40381198:	10aab0        	and	a10, a10, a11
4038119b:	419490        	srli	a9, a9, 4
4038119e:	209a90        	or	a9, a10, a9
403811a1:	18cc      	bnez.n	a8, 403811a6 <gz_symbol+0x52>
403811a3:	005d06        	j	4038131b <gz_symbol+0x1c7>
403811a6:	02a8      	l32i.n	a10, a2, 0
403811a8:	401800        	ssl	a8
403811ab:	a1b900        	sll	a11, a9
403811ae:	20aab0        	or	a10, a10, a11
403811b1:	02a9      	s32i.n	a10, a2, 0
403811b3:	0b2c      	movi.n	a11, 32
403811b5:	a88b      	addi.n	a10, a8, 8
403811b7:	0dbba7        	bgeu	a11, a10, 403811c8 <gz_symbol+0x74>
403811ba:	e0c882        	addi	a8, a8, -32
403811bd:	608080        	neg	a8, a8
403811c0:	400800        	ssr	a8
403811c3:	919090        	srl	a9, a9
403811c6:	1299      	s32i.n	a9, a2, 4
403811c8:	238b      	addi.n	a2, a3, 8
403811ca:	005486        	j	40381320 <gz_symbol+0x1cc>
403811cd:	ffa092        	movi	a9, 255
403811d0:	7d3947        	bltu	a9, a4, 40381251 <gz_symbol+0xfd>
403811d3:	ffc3a1        	l32r	a10, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
403811d6:	01d442        	addmi	a4, a4, 0x100
403811d9:	944a      	add.n	a9, a4, a4
403811db:	1099a0        	and	a9, a9, a10
403811de:	ffc1a1        	l32r	a10, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
403811e1:	414140        	srli	a4, a4, 1
403811e4:	1044a0        	and	a4, a4, a10
403811e7:	ffc0b1        	l32r	a11, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
403811ea:	209940        	or	a9, a9, a4
403811ed:	11a9e0        	slli	a10, a9, 2
403811f0:	10aab0        	and	a10, a10, a11
403811f3:	ffbeb1        	l32r	a11, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
403811f6:	419290        	srli	a9, a9, 2
403811f9:	1099b0        	and	a9, a9, a11
403811fc:	20aa90        	or	a10, a10, a9
403811ff:	ffbcb1        	l32r	a11, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
40381202:	119ac0        	slli	a9, a10, 4
40381205:	1099b0        	and	a9, a9, a11
40381208:	ffbbb1        	l32r	a11, 403810f4 <gz_crc+0xf0> (f0f <corpus-0x3fc9f0f1>)
4038120b:	41a4a0        	srli	a10, a10, 4
4038120e:	10aab0        	and	a10, a10, a11
40381211:	2099a0        	or	a9, a9, a10
40381214:	119980        	slli	a9, a9, 8
40381217:	419790        	srli	a9, a9, 7
4038121a:	849090        	extui	a9, a9, 0, 9
4038121d:	1a0c      	movi.n	a10, 1
4038121f:	2099a0        	or	a9, a9, a10
40381222:	48cc      	bnez.n	a8, 4038122a <gz_symbol+0xd6>
40381224:	0299      	s32i.n	a9, a2, 0
40381226:	000886        	j	4038124c <gz_symbol+0xf8>
40381229:	00          	.byte	00
4038122a:	02a8      	l32i.n	a10, a2, 0
4038122c:	401800        	ssl	a8
4038122f:	a1b900        	sll	a11, a9
40381232:	20aab0        	or	a10, a10, a11
40381235:	02a9      	s32i.n	a10, a2, 0
40381237:	0b2c      	movi.n	a11, 32
40381239:	a89b      	addi.n	a10, a8, 9
4038123b:	0dbba7        	bgeu	a11, a10, 4038124c <gz_symbol+0xf8>
4038123e:	e0c882        	addi	a8, a8, -32
40381241:	608080        	neg	a8, a8
40381244:	400800        	ssr	a8
40381247:	919090        	srl	a9, a9
4038124a:	1299      	s32i.n	a9, a2, 4
4038124c:	239b      	addi.n	a2, a3, 9
4038124e:	003386        	j	40381320 <gz_symbol+0x1cc>
40381251:	17a192        	movi	a9, 0x117
40381254:	703947        	bltu	a9, a4, 403812c8 <gz_symbol+0x174>
40381257:	ffa2a1        	l32r	a10, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
4038125a:	ffd442        	addmi	a4, a4, 0xffffff00
4038125d:	944a      	add.n	a9, a4, a4
4038125f:	1099a0        	and	a9, a9, a10
40381262:	ffa0a1        	l32r	a10, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
40381265:	414140        	srli	a4, a4, 1
40381268:	1044a0        	and	a4, a4, a10
4038126b:	ff9fb1        	l32r	a11, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
4038126e:	209940        	or	a9, a9, a4
40381271:	11a9e0        	slli	a10, a9, 2
40381274:	10aab0        	and	a10, a10, a11
40381277:	ff9db1        	l32r	a11, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
4038127a:	419290        	srli	a9, a9, 2
4038127d:	1099b0        	and	a9, a9, a11
40381280:	20aa90        	or	a10, a10, a9
40381283:	ff9bb1        	l32r	a11, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
40381286:	119ac0        	slli	a9, a10, 4
40381289:	1099b0        	and	a9, a9, a11
4038128c:	41a4a0        	srli	a10, a10, 4
4038128f:	2099a0        	or	a9, a9, a10
40381292:	119980        	slli	a9, a9, 8
40381295:	419990        	srli	a9, a9, 9
40381298:	48cc      	bnez.n	a8, 403812a0 <gz_symbol+0x14c>
4038129a:	0299      	s32i.n	a9, a2, 0
4038129c:	000886        	j	403812c2 <gz_symbol+0x16e>
4038129f:	00          	.byte	00
403812a0:	02a8      	l32i.n	a10, a2, 0
403812a2:	401800        	ssl	a8
403812a5:	a1b900        	sll	a11, a9
403812a8:	20aab0        	or	a10, a10, a11
403812ab:	02a9      	s32i.n	a10, a2, 0
403812ad:	0b2c      	movi.n	a11, 32
403812af:	a87b      	addi.n	a10, a8, 7
403812b1:	0dbba7        	bgeu	a11, a10, 403812c2 <gz_symbol+0x16e>
403812b4:	e0c882        	addi	a8, a8, -32
403812b7:	608080        	neg	a8, a8
403812ba:	400800        	ssr	a8
403812bd:	919090        	srl	a9, a9
403812c0:	1299      	s32i.n	a9, a2, 4
403812c2:	237b      	addi.n	a2, a3, 7
403812c4:	001606        	j	40381320 <gz_symbol+0x1cc>
403812c7:	00          	.byte	00
403812c8:	ff8691        	l32r	a9, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
403812cb:	a8c442        	addi	a4, a4, -88
403812ce:	a44a      	add.n	a10, a4, a4
403812d0:	10aa90        	and	a10, a10, a9
403812d3:	ff8491        	l32r	a9, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
403812d6:	414140        	srli	a4, a4, 1
403812d9:	104490        	and	a4, a4, a9
403812dc:	ff83b1        	l32r	a11, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
403812df:	20aa40        	or	a10, a10, a4
403812e2:	119ae0        	slli	a9, a10, 2
403812e5:	1099b0        	and	a9, a9, a11
403812e8:	ff81b1        	l32r	a11, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
403812eb:	41a2a0        	srli	a10, a10, 2
403812ee:	10aab0        	and	a10, a10, a11
403812f1:	2099a0        	or	a9, a9, a10
403812f4:	ff7fb1        	l32r	a11, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
403812f7:	11a9c0        	slli	a10, a9, 4
403812fa:	10aab0        	and	a10, a10, a11
403812fd:	ff7db1        	l32r	a11, 403810f4 <gz_crc+0xf0> (f0f <corpus-0x3fc9f0f1>)
40381300:	419490        	srli	a9, a9, 4
40381303:	1099b0        	and	a9, a9, a11
40381306:	20aa90        	or	a10, a10, a9
40381309:	119a80        	slli	a9, a10, 8
4038130c:	f49090        	extui	a9, a9, 0, 16
4038130f:	41a8a0        	srli	a10, a10, 8
40381312:	2099a0        	or	a9, a9, a10
40381315:	419890        	srli	a9, a9, 8
40381318:	e8a856        	bnez	a8, 403811a6 <gz_symbol+0x52>
4038131b:	0299      	s32i.n	a9, a2, 0
4038131d:	ffa9c6        	j	403811c8 <gz_symbol+0x74>
40381320:	f01d      	retw.n
	...

40381324 <gz_length>:
40381324:	004136        	entry	a1, 32
40381327:	02a182        	movi	a8, 0x102
4038132a:	025d      	mov.n	a5, a2
4038132c:	03bd      	mov.n	a11, a3
4038132e:	3e9487        	bne	a4, a8, 40381370 <gz_length+0x4c>
40381331:	418530        	srli	a8, a3, 5
40381334:	449030        	extui	a9, a3, 0, 5
40381337:	a08820        	addx4	a8, a8, a2
4038133a:	69cc      	bnez.n	a9, 40381344 <gz_length+0x20>
4038133c:	a3a092        	movi	a9, 163
4038133f:	0899      	s32i.n	a9, a8, 0
40381341:	000906        	j	40381369 <gz_length+0x45>
40381344:	08c8      	l32i.n	a12, a8, 0
40381346:	a3a0a2        	movi	a10, 163
40381349:	401900        	ssl	a9
4038134c:	a1da00        	sll	a13, a10
4038134f:	20ccd0        	or	a12, a12, a13
40381352:	08c9      	s32i.n	a12, a8, 0
40381354:	0d2c      	movi.n	a13, 32
40381356:	c98b      	addi.n	a12, a9, 8
40381358:	0dbdc7        	bgeu	a13, a12, 40381369 <gz_length+0x45>
4038135b:	e0c992        	addi	a9, a9, -32
4038135e:	609090        	neg	a9, a9
40381361:	400900        	ssr	a9
40381364:	91a0a0        	srl	a10, a10
40381367:	18a9      	s32i.n	a10, a8, 4
40381369:	2b8b      	addi.n	a2, a11, 8
4038136b:	0034c6        	j	40381442 <gz_length+0x11e>
4038136e:	00          	.byte	00
4038136f:	00          	.byte	00
40381370:	fdc462        	addi	a6, a4, -3
40381373:	0e86b6        	bltui	a6, 8, 40381385 <gz_length+0x61>
40381376:	120c      	movi.n	a2, 1
40381378:	418160        	srli	a8, a6, 1
4038137b:	024d      	mov.n	a4, a2
4038137d:	4c0c      	movi.n	a12, 4
4038137f:	7e88b6        	bltui	a8, 8, 40381401 <gz_length+0xdd>
40381382:	0018c6        	j	403813e9 <gz_length+0xc5>
40381385:	ff5681        	l32r	a8, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
40381388:	fec442        	addi	a4, a4, -2
4038138b:	944a      	add.n	a9, a4, a4
4038138d:	109980        	and	a9, a9, a8
40381390:	ff5581        	l32r	a8, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
40381393:	414140        	srli	a4, a4, 1
40381396:	104480        	and	a4, a4, a8
40381399:	ff53a1        	l32r	a10, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
4038139c:	209940        	or	a9, a9, a4
4038139f:	1189e0        	slli	a8, a9, 2
403813a2:	1088a0        	and	a8, a8, a10
403813a5:	419290        	srli	a9, a9, 2
403813a8:	208890        	or	a8, a8, a9
403813ab:	118840        	slli	a8, a8, 12
403813ae:	419530        	srli	a9, a3, 5
403813b1:	44a030        	extui	a10, a3, 0, 5
403813b4:	418980        	srli	a8, a8, 9
403813b7:	a09920        	addx4	a9, a9, a2
403813ba:	4acc      	bnez.n	a10, 403813c2 <gz_length+0x9e>
403813bc:	0989      	s32i.n	a8, a9, 0
403813be:	000886        	j	403813e4 <gz_length+0xc0>
403813c1:	00          	.byte	00
403813c2:	09c8      	l32i.n	a12, a9, 0
403813c4:	401a00        	ssl	a10
403813c7:	a1d800        	sll	a13, a8
403813ca:	20ccd0        	or	a12, a12, a13
403813cd:	09c9      	s32i.n	a12, a9, 0
403813cf:	0d2c      	movi.n	a13, 32
403813d1:	ca7b      	addi.n	a12, a10, 7
403813d3:	0dbdc7        	bgeu	a13, a12, 403813e4 <gz_length+0xc0>
403813d6:	e0caa2        	addi	a10, a10, -32
403813d9:	60a0a0        	neg	a10, a10
403813dc:	400a00        	ssr	a10
403813df:	918080        	srl	a8, a8
403813e2:	1989      	s32i.n	a8, a9, 4
403813e4:	2b7b      	addi.n	a2, a11, 7
403813e6:	001606        	j	40381442 <gz_length+0x11e>
403813e9:	221b      	addi.n	a2, a2, 1
403813eb:	400200        	ssr	a2
403813ee:	918060        	srl	a8, a6
403813f1:	f488f6        	bgeui	a8, 8, 403813e9 <gz_length+0xc5>
403813f4:	140c      	movi.n	a4, 1
403813f6:	401200        	ssl	a2
403813f9:	a14400        	sll	a4, a4
403813fc:	11c2e0        	slli	a12, a2, 2
403813ff:	440b      	addi.n	a4, a4, -1
40381401:	8c8a      	add.n	a8, a12, a8
40381403:	01a1c2        	movi	a12, 0x101
40381406:	c8ca      	add.n	a12, a8, a12
40381408:	05ad      	mov.n	a10, a5
4038140a:	ffd4a5        	call8	40381154 <gz_symbol>
4038140d:	4195a0        	srli	a9, a10, 5
40381410:	4480a0        	extui	a8, a10, 0, 5
40381413:	106640        	and	a6, a6, a4
40381416:	a09950        	addx4	a9, a9, a5
40381419:	0c0c      	movi.n	a12, 0
4038141b:	188c      	beqz.n	a8, 40381420 <gz_length+0xfc>
4038141d:	0029c2        	l32i	a12, a9, 0
40381420:	401800        	ssl	a8
40381423:	a1b600        	sll	a11, a6
40381426:	20bbc0        	or	a11, a11, a12
40381429:	09b9      	s32i.n	a11, a9, 0
4038142b:	0c2c      	movi.n	a12, 32
4038142d:	b82a      	add.n	a11, a8, a2
4038142f:	0dbcb7        	bgeu	a12, a11, 40381440 <gz_length+0x11c>
40381432:	e0c882        	addi	a8, a8, -32
40381435:	608080        	neg	a8, a8
40381438:	400800        	ssr	a8
4038143b:	916060        	srl	a6, a6
4038143e:	1969      	s32i.n	a6, a9, 4
40381440:	2a2a      	add.n	a2, a10, a2
40381442:	f01d      	retw.n

40381444 <gz_distance>:
40381444:	004136        	entry	a1, 32
40381447:	440b      	addi.n	a4, a4, -1
40381449:	41c530        	srli	a12, a3, 5
4038144c:	44b030        	extui	a11, a3, 0, 5
4038144f:	a0cc20        	addx4	a12, a12, a2
40381452:	419140        	srli	a9, a4, 1
40381455:	0b44b6        	bltui	a4, 4, 40381464 <gz_distance+0x20>
40381458:	180c      	movi.n	a8, 1
4038145a:	08ad      	mov.n	a10, a8
4038145c:	2d0c      	movi.n	a13, 2
4038145e:	5a49b6        	bltui	a9, 4, 403814bc <gz_distance+0x78>
40381461:	001006        	j	403814a5 <gz_distance+0x61>
40381464:	ff1fa1        	l32r	a10, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
40381467:	844a      	add.n	a8, a4, a4
40381469:	1088a0        	and	a8, a8, a10
4038146c:	208890        	or	a8, a8, a9
4038146f:	118820        	slli	a8, a8, 14
40381472:	418b80        	srli	a8, a8, 11
40381475:	3bcc      	bnez.n	a11, 4038147c <gz_distance+0x38>
40381477:	0c89      	s32i.n	a8, a12, 0
40381479:	000846        	j	4038149e <gz_distance+0x5a>
4038147c:	0c98      	l32i.n	a9, a12, 0
4038147e:	401b00        	ssl	a11
40381481:	a1a800        	sll	a10, a8
40381484:	2099a0        	or	a9, a9, a10
40381487:	0c99      	s32i.n	a9, a12, 0
40381489:	0a2c      	movi.n	a10, 32
4038148b:	9b5b      	addi.n	a9, a11, 5
4038148d:	0dba97        	bgeu	a10, a9, 4038149e <gz_distance+0x5a>
40381490:	e0cbb2        	addi	a11, a11, -32
40381493:	60b0b0        	neg	a11, a11
40381496:	400b00        	ssr	a11
40381499:	918080        	srl	a8, a8
4038149c:	1c89      	s32i.n	a8, a12, 4
4038149e:	235b      	addi.n	a2, a3, 5
403814a0:	003286        	j	4038156e <gz_distance+0x12a>
403814a3:	00          	.byte	00
403814a4:	00          	.byte	00
403814a5:	881b      	addi.n	a8, a8, 1
403814a7:	400800        	ssr	a8
403814aa:	919040        	srl	a9, a4
403814ad:	f449f6        	bgeui	a9, 4, 403814a5 <gz_distance+0x61>
403814b0:	1a0c      	movi.n	a10, 1
403814b2:	401800        	ssl	a8
403814b5:	a1aa00        	sll	a10, a10
403814b8:	d88a      	add.n	a13, a8, a8
403814ba:	aa0b      	addi.n	a10, a10, -1
403814bc:	ff09e1        	l32r	a14, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
403814bf:	99da      	add.n	a9, a9, a13
403814c1:	d99a      	add.n	a13, a9, a9
403814c3:	10dde0        	and	a13, a13, a14
403814c6:	ff07e1        	l32r	a14, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
403814c9:	419190        	srli	a9, a9, 1
403814cc:	1099e0        	and	a9, a9, a14
403814cf:	20dd90        	or	a13, a13, a9
403814d2:	ff05e1        	l32r	a14, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
403814d5:	119de0        	slli	a9, a13, 2
403814d8:	1099e0        	and	a9, a9, a14
403814db:	ff04e1        	l32r	a14, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
403814de:	41d2d0        	srli	a13, a13, 2
403814e1:	10dde0        	and	a13, a13, a14
403814e4:	2099d0        	or	a9, a9, a13
403814e7:	ff02e1        	l32r	a14, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
403814ea:	11d9c0        	slli	a13, a9, 4
403814ed:	10dde0        	and	a13, a13, a14
403814f0:	ff01e1        	l32r	a14, 403810f4 <gz_crc+0xf0> (f0f <corpus-0x3fc9f0f1>)
403814f3:	419490        	srli	a9, a9, 4
403814f6:	1099e0        	and	a9, a9, a14
403814f9:	20dd90        	or	a13, a13, a9
403814fc:	119d80        	slli	a9, a13, 8
403814ff:	335b      	addi.n	a3, a3, 5
40381501:	41d8d0        	srli	a13, a13, 8
40381504:	f49090        	extui	a9, a9, 0, 16
40381507:	2099d0        	or	a9, a9, a13
4038150a:	41e530        	srli	a14, a3, 5
4038150d:	419b90        	srli	a9, a9, 11
40381510:	10a4a0        	and	a10, a4, a10
40381513:	44d030        	extui	a13, a3, 0, 5
40381516:	a0ee20        	addx4	a14, a14, a2
40381519:	5bcc      	bnez.n	a11, 40381522 <gz_distance+0xde>
4038151b:	0c99      	s32i.n	a9, a12, 0
4038151d:	0eb8      	l32i.n	a11, a14, 0
4038151f:	000a46        	j	4038154c <gz_distance+0x108>
40381522:	0cf8      	l32i.n	a15, a12, 0
40381524:	401b00        	ssl	a11
40381527:	a14900        	sll	a4, a9
4038152a:	20ff40        	or	a15, a15, a4
4038152d:	0cf9      	s32i.n	a15, a12, 0
4038152f:	042c      	movi.n	a4, 32
40381531:	05cbf2        	addi	a15, a11, 5
40381534:	0eb4f7        	bgeu	a4, a15, 40381546 <gz_distance+0x102>
40381537:	e0cbb2        	addi	a11, a11, -32
4038153a:	60b0b0        	neg	a11, a11
4038153d:	400b00        	ssr	a11
40381540:	919090        	srl	a9, a9
40381543:	016c92        	s32i	a9, a12, 4
40381546:	0b0c      	movi.n	a11, 0
40381548:	0d8c      	beqz.n	a13, 4038154c <gz_distance+0x108>
4038154a:	0eb8      	l32i.n	a11, a14, 0
4038154c:	401d00        	ssl	a13
4038154f:	a19a00        	sll	a9, a10
40381552:	2099b0        	or	a9, a9, a11
40381555:	0e99      	s32i.n	a9, a14, 0
40381557:	0b2c      	movi.n	a11, 32
40381559:	98da      	add.n	a9, a8, a13
4038155b:	0dbb97        	bgeu	a11, a9, 4038156c <gz_distance+0x128>
4038155e:	e0cd92        	addi	a9, a13, -32
40381561:	609090        	neg	a9, a9
40381564:	400900        	ssr	a9
40381567:	91a0a0        	srl	a10, a10
4038156a:	1ea9      	s32i.n	a10, a14, 4
4038156c:	283a      	add.n	a2, a8, a3
4038156e:	f01d      	retw.n
40381570:	00030000 	

40381574 <gz_block>:
40381574:	006136        	entry	a1, 48
40381577:	059d      	mov.n	a9, a5
40381579:	1159      	s32i.n	a5, a1, 4
4038157b:	0149      	s32i.n	a4, a1, 0
4038157d:	0a0c      	movi.n	a10, 0
4038157f:	00a482        	movi	a8, 0x400
40381582:	038876        	loop	a8, 40381589 <gz_block+0x15>
40381585:	09a9      	s32i.n	a10, a9, 0
40381587:	994b      	addi.n	a9, a9, 4
40381589:	01a8      	l32i.n	a10, a1, 0
4038158b:	fff991        	l32r	a9, 40381570 <gz_distance+0x12c> (30000 <corpus-0x3fc70000>)
4038158e:	2a88      	l32i.n	a8, a10, 8
40381590:	208890        	or	a8, a8, a9
40381593:	2a89      	s32i.n	a8, a10, 8
40381595:	111316        	beqz	a3, 403816aa <gz_block+0x136>
40381598:	3b5c      	movi.n	a11, 83
4038159a:	00a072        	movi	a7, 0
4038159d:	01a042        	movi	a4, 1
403815a0:	41c270        	srli	a12, a7, 2
403815a3:	11e7d0        	slli	a14, a7, 3
403815a6:	891c      	movi.n	a9, 24
403815a8:	872b      	addi.n	a8, a7, 2
403815aa:	571b      	addi.n	a5, a7, 1
403815ac:	a0cc20        	addx4	a12, a12, a2
403815af:	10ee90        	and	a14, a14, a9
403815b2:	023837        	bltu	a8, a3, 403815b8 <gz_block+0x44>
403815b5:	002bc6        	j	40381668 <gz_block+0xf4>
403815b8:	0c98      	l32i.n	a9, a12, 0
403815ba:	41a250        	srli	a10, a5, 2
403815bd:	41d280        	srli	a13, a8, 2
403815c0:	a0aa20        	addx4	a10, a10, a2
403815c3:	0aa8      	l32i.n	a10, a10, 0
403815c5:	a0dd20        	addx4	a13, a13, a2
403815c8:	400e00        	ssr	a14
403815cb:	919090        	srl	a9, a9
403815ce:	749090        	extui	a9, a9, 0, 8
403815d1:	0df8      	l32i.n	a15, a13, 0
403815d3:	402500        	ssa8l	a5
403815d6:	91a0a0        	srl	a10, a10
403815d9:	11d9a0        	slli	a13, a9, 6
403815dc:	74a0a0        	extui	a10, a10, 0, 8
403815df:	c0dd90        	sub	a13, a13, a9
403815e2:	402800        	ssa8l	a8
403815e5:	9180f0        	srl	a8, a15
403815e8:	e0dd90        	subx4	a13, a13, a9
403815eb:	748080        	extui	a8, a8, 0, 8
403815ee:	119ab0        	slli	a9, a10, 5
403815f1:	88da      	add.n	a8, a8, a13
403815f3:	c099a0        	sub	a9, a9, a10
403815f6:	889a      	add.n	a8, a8, a9
403815f8:	1198      	l32i.n	a9, a1, 4
403815fa:	948080        	extui	a8, a8, 0, 10
403815fd:	a08890        	addx4	a8, a8, a9
40381600:	08d8      	l32i.n	a13, a8, 0
40381602:	0859      	s32i.n	a5, a8, 0
40381604:	060d16        	beqz	a13, 40381668 <gz_block+0xf4>
40381607:	ad0b      	addi.n	a10, a13, -1
40381609:	5bb737        	bgeu	a7, a3, 40381668 <gz_block+0xf4>
4038160c:	079d      	mov.n	a9, a7
4038160e:	00a062        	movi	a6, 0
40381611:	418290        	srli	a8, a9, 2
40381614:	41f2a0        	srli	a15, a10, 2
40381617:	a08820        	addx4	a8, a8, a2
4038161a:	a0ff20        	addx4	a15, a15, a2
4038161d:	0888      	l32i.n	a8, a8, 0
4038161f:	0ff8      	l32i.n	a15, a15, 0
40381621:	402900        	ssa8l	a9
40381624:	918080        	srl	a8, a8
40381627:	402a00        	ssa8l	a10
4038162a:	91f0f0        	srl	a15, a15
4038162d:	3088f0        	xor	a8, a8, a15
40381630:	748080        	extui	a8, a8, 0, 8
40381633:	18dc      	bnez.n	a8, 40381648 <gz_block+0xd4>
40381635:	661b      	addi.n	a6, a6, 1
40381637:	feaef2        	movi	a15, 0xfffffefe
4038163a:	f6fa      	add.n	a15, a6, a15
4038163c:	9384f0        	movnez	a8, a4, a15
4038163f:	991b      	addi.n	a9, a9, 1
40381641:	aa1b      	addi.n	a10, a10, 1
40381643:	188c      	beqz.n	a8, 40381648 <gz_block+0xd4>
40381645:	c83937        	bltu	a9, a3, 40381611 <gz_block+0x9d>
40381648:	1c36b6        	bltui	a6, 3, 40381668 <gz_block+0xf4>
4038164b:	01a8      	l32i.n	a10, a1, 0
4038164d:	06cd      	mov.n	a12, a6
4038164f:	21d9      	s32i.n	a13, a1, 8
40381651:	ffcd25        	call8	40381324 <gz_length>
40381654:	21d8      	l32i.n	a13, a1, 8
40381656:	0abd      	mov.n	a11, a10
40381658:	01a8      	l32i.n	a10, a1, 0
4038165a:	c0c5d0        	sub	a12, a5, a13
4038165d:	ffde65        	call8	40381444 <gz_distance>
40381660:	0abd      	mov.n	a11, a10
40381662:	776a      	add.n	a7, a7, a6
40381664:	000506        	j	4038167c <gz_block+0x108>
40381667:	00          	.byte	00
40381668:	0cc8      	l32i.n	a12, a12, 0
4038166a:	01a8      	l32i.n	a10, a1, 0
4038166c:	400e00        	ssr	a14
4038166f:	91c0c0        	srl	a12, a12
40381672:	74c0c0        	extui	a12, a12, 0, 8
40381675:	ffade5        	call8	40381154 <gz_symbol>
40381678:	0abd      	mov.n	a11, a10
4038167a:	057d      	mov.n	a7, a5
4038167c:	02b737        	bgeu	a7, a3, 40381682 <gz_block+0x10e>
4038167f:	ffc746        	j	403815a0 <gz_block+0x2c>
40381682:	4490b0        	extui	a9, a11, 0, 5
40381685:	4185b0        	srli	a8, a11, 5
40381688:	2b7b      	addi.n	a2, a11, 7
4038168a:	89cc      	bnez.n	a9, 40381696 <gz_block+0x122>
4038168c:	01a8      	l32i.n	a10, a1, 0
4038168e:	a088a0        	addx4	a8, a8, a10
40381691:	0899      	s32i.n	a9, a8, 0
40381693:	000546        	j	403816ac <gz_block+0x138>
40381696:	997b      	addi.n	a9, a9, 7
40381698:	0a2c      	movi.n	a10, 32
4038169a:	0eba97        	bgeu	a10, a9, 403816ac <gz_block+0x138>
4038169d:	0198      	l32i.n	a9, a1, 0
4038169f:	a08890        	addx4	a8, a8, a9
403816a2:	090c      	movi.n	a9, 0
403816a4:	1899      	s32i.n	a9, a8, 4
403816a6:	000086        	j	403816ac <gz_block+0x138>
403816a9:	00          	.byte	00
403816aa:	a25c      	movi.n	a2, 90
403816ac:	f01d      	retw.n
403816ae:	00          	.byte	00
403816af:	00          	.byte	00
403816b0:	00001000 	
403816b4:	00088b1f 	
403816b8:	0000ff00 	

403816bc <gz_encode>:
403816bc:	006136        	entry	a1, 48
403816bf:	fffc81        	l32r	a8, 403816b0 <gz_block+0x13c> (1000 <corpus-0x3fc9f000>)
403816c2:	027d      	mov.n	a7, a2
403816c4:	03bd      	mov.n	a11, a3
403816c6:	04cd      	mov.n	a12, a4
403816c8:	05dd      	mov.n	a13, a5
403816ca:	020c      	movi.n	a2, 0
403816cc:	02b837        	bgeu	a8, a3, 403816d2 <gz_encode+0x16>
403816cf:	007fc6        	j	403818d2 <gz_encode+0x216>
403816d2:	fff881        	l32r	a8, 403816b4 <gz_block+0x140> (88b1f <corpus-0x3fc174e1>)
403816d5:	1429      	s32i.n	a2, a4, 4
403816d7:	0489      	s32i.n	a8, a4, 0
403816d9:	fff781        	l32r	a8, 403816b8 <gz_block+0x144> (ff00 <corpus-0x3fc90100>)
403816dc:	07ad      	mov.n	a10, a7
403816de:	2489      	s32i.n	a8, a4, 8
403816e0:	2159      	s32i.n	a5, a1, 8
403816e2:	1149      	s32i.n	a4, a1, 4
403816e4:	0139      	s32i.n	a3, a1, 0
403816e6:	ffe8e5        	call8	40381574 <gz_block>
403816e9:	21d8      	l32i.n	a13, a1, 8
403816eb:	5a7b      	addi.n	a5, a10, 7
403816ed:	867c      	movi.n	a6, -8
403816ef:	fe4491        	l32r	a9, 40381000 <run+0xfc0> (edb88320 <gz_read_length+0xad8064c4>)
403816f2:	01b8      	l32i.n	a11, a1, 0
403816f4:	11c8      	l32i.n	a12, a1, 4
403816f6:	106560        	and	a6, a5, a6
403816f9:	0dfd      	mov.n	a15, a13
403816fb:	02ad      	mov.n	a10, a2
403816fd:	00a1e2        	movi	a14, 0x100
40381700:	000446        	j	40381715 <gz_encode+0x59>
40381703:	f97c      	movi.n	a9, -1
40381705:	0a0c      	movi.n	a10, 0
40381707:	8f1c      	movi.n	a15, 24
40381709:	0bed      	mov.n	a14, a11
4038170b:	08db56        	bnez	a11, 4038179c <gz_encode+0xe0>
4038170e:	0b8d      	mov.n	a8, a11
40381710:	0bdd      	mov.n	a13, a11
40381712:	002fc6        	j	403817d5 <gz_encode+0x119>
40381715:	0480a0        	extui	a8, a10, 0, 1
40381718:	608080        	neg	a8, a8
4038171b:	4141a0        	srli	a4, a10, 1
4038171e:	108890        	and	a8, a8, a9
40381721:	308840        	xor	a8, a8, a4
40381724:	044080        	extui	a4, a8, 0, 1
40381727:	604040        	neg	a4, a4
4038172a:	104490        	and	a4, a4, a9
4038172d:	418180        	srli	a8, a8, 1
40381730:	308840        	xor	a8, a8, a4
40381733:	044080        	extui	a4, a8, 0, 1
40381736:	604040        	neg	a4, a4
40381739:	104490        	and	a4, a4, a9
4038173c:	418180        	srli	a8, a8, 1
4038173f:	308840        	xor	a8, a8, a4
40381742:	044080        	extui	a4, a8, 0, 1
40381745:	604040        	neg	a4, a4
40381748:	104490        	and	a4, a4, a9
4038174b:	418180        	srli	a8, a8, 1
4038174e:	308840        	xor	a8, a8, a4
40381751:	044080        	extui	a4, a8, 0, 1
40381754:	604040        	neg	a4, a4
40381757:	104490        	and	a4, a4, a9
4038175a:	418180        	srli	a8, a8, 1
4038175d:	308840        	xor	a8, a8, a4
40381760:	044080        	extui	a4, a8, 0, 1
40381763:	604040        	neg	a4, a4
40381766:	104490        	and	a4, a4, a9
40381769:	418180        	srli	a8, a8, 1
4038176c:	308840        	xor	a8, a8, a4
4038176f:	044080        	extui	a4, a8, 0, 1
40381772:	604040        	neg	a4, a4
40381775:	104490        	and	a4, a4, a9
40381778:	418180        	srli	a8, a8, 1
4038177b:	308840        	xor	a8, a8, a4
4038177e:	044080        	extui	a4, a8, 0, 1
40381781:	604040        	neg	a4, a4
40381784:	418180        	srli	a8, a8, 1
40381787:	104490        	and	a4, a4, a9
4038178a:	308840        	xor	a8, a8, a4
4038178d:	0f89      	s32i.n	a8, a15, 0
4038178f:	aa1b      	addi.n	a10, a10, 1
40381791:	ff4b      	addi.n	a15, a15, 4
40381793:	ee0b      	addi.n	a14, a14, -1
40381795:	f7ce56        	bnez	a14, 40381715 <gz_encode+0x59>
40381798:	ffd9c6        	j	40381703 <gz_encode+0x47>
4038179b:	00          	.byte	00
4038179c:	f482a0        	extui	a8, a10, 2, 16
4038179f:	1188e0        	slli	a8, a8, 2
403817a2:	878a      	add.n	a8, a7, a8
403817a4:	114ad0        	slli	a4, a10, 3
403817a7:	0888      	l32i.n	a8, a8, 0
403817a9:	1044f0        	and	a4, a4, a15
403817ac:	400400        	ssr	a4
403817af:	918080        	srl	a8, a8
403817b2:	308980        	xor	a8, a9, a8
403817b5:	748080        	extui	a8, a8, 0, 8
403817b8:	a088d0        	addx4	a8, a8, a13
403817bb:	0888      	l32i.n	a8, a8, 0
403817bd:	419890        	srli	a9, a9, 8
403817c0:	309890        	xor	a9, a8, a9
403817c3:	aa1b      	addi.n	a10, a10, 1
403817c5:	ee0b      	addi.n	a14, a14, -1
403817c7:	fd1e56        	bnez	a14, 4038179c <gz_encode+0xe0>
403817ca:	f87c      	movi.n	a8, -1
403817cc:	308980        	xor	a8, a9, a8
403817cf:	f4d080        	extui	a13, a8, 0, 16
403817d2:	f58080        	extui	a8, a8, 16, 16
403817d5:	8e1c      	movi.n	a14, 24
403817d7:	10c672        	addi	a7, a6, 16
403817da:	41a560        	srli	a10, a6, 5
403817dd:	1095e0        	and	a9, a5, a14
403817e0:	41f570        	srli	a15, a7, 5
403817e3:	a0aac0        	addx4	a10, a10, a12
403817e6:	1c85e7        	bany	a5, a14, 40381806 <gz_encode+0x14a>
403817e9:	0ad9      	s32i.n	a13, a10, 0
403817eb:	a0ffc0        	addx4	a15, a15, a12
403817ee:	0f98      	l32i.n	a9, a15, 0
403817f0:	11a800        	slli	a10, a8, 16
403817f3:	20c682        	addi	a8, a6, 32
403817f6:	2099a0        	or	a9, a9, a10
403817f9:	418580        	srli	a8, a8, 5
403817fc:	0f99      	s32i.n	a9, a15, 0
403817fe:	a088c0        	addx4	a8, a8, a12
40381801:	08b9      	s32i.n	a11, a8, 0
40381803:	003146        	j	403818cc <gz_encode+0x210>
40381806:	0ae8      	l32i.n	a14, a10, 0
40381808:	401900        	ssl	a9
4038180b:	a15d00        	sll	a5, a13
4038180e:	20ee50        	or	a14, a14, a5
40381811:	0ae9      	s32i.n	a14, a10, 0
40381813:	052c      	movi.n	a5, 32
40381815:	10c9e2        	addi	a14, a9, 16
40381818:	04b5e7        	bgeu	a5, a14, 40381820 <gz_encode+0x164>
4038181b:	41d8d0        	srli	a13, a13, 8
4038181e:	1ad9      	s32i.n	a13, a10, 4
40381820:	44a070        	extui	a10, a7, 0, 5
40381823:	a0ffc0        	addx4	a15, a15, a12
40381826:	4aec      	bnez.n	a10, 4038184e <gz_encode+0x192>
40381828:	20c6d2        	addi	a13, a6, 32
4038182b:	41d5d0        	srli	a13, a13, 5
4038182e:	0f89      	s32i.n	a8, a15, 0
40381830:	a08dc0        	addx4	a8, a13, a12
40381833:	08d8      	l32i.n	a13, a8, 0
40381835:	401900        	ssl	a9
40381838:	a1fb00        	sll	a15, a11
4038183b:	20ddf0        	or	a13, a13, a15
4038183e:	08d9      	s32i.n	a13, a8, 0
40381840:	30c6f2        	addi	a15, a6, 48
40381843:	0d2c      	movi.n	a13, 32
40381845:	41f5f0        	srli	a15, a15, 5
40381848:	553de7        	bltu	a13, a14, 403818a1 <gz_encode+0x1e5>
4038184b:	0018c6        	j	403818b2 <gz_encode+0x1f6>
4038184e:	0fd8      	l32i.n	a13, a15, 0
40381850:	401a00        	ssl	a10
40381853:	a17800        	sll	a7, a8
40381856:	20dd70        	or	a13, a13, a7
40381859:	0fd9      	s32i.n	a13, a15, 0
4038185b:	10caa2        	addi	a10, a10, 16
4038185e:	0d2c      	movi.n	a13, 32
40381860:	143da7        	bltu	a13, a10, 40381878 <gz_encode+0x1bc>
40381863:	20c682        	addi	a8, a6, 32
40381866:	30c6a2        	addi	a10, a6, 48
40381869:	41d580        	srli	a13, a8, 5
4038186c:	41f5a0        	srli	a15, a10, 5
4038186f:	a08dc0        	addx4	a8, a13, a12
40381872:	44a0a0        	extui	a10, a10, 0, 5
40381875:	000586        	j	4038188f <gz_encode+0x1d3>
40381878:	20c6d2        	addi	a13, a6, 32
4038187b:	30c6a2        	addi	a10, a6, 48
4038187e:	418880        	srli	a8, a8, 8
40381881:	41d5d0        	srli	a13, a13, 5
40381884:	1f89      	s32i.n	a8, a15, 4
40381886:	41f5a0        	srli	a15, a10, 5
40381889:	a08dc0        	addx4	a8, a13, a12
4038188c:	44a0a0        	extui	a10, a10, 0, 5
4038188f:	08d8      	l32i.n	a13, a8, 0
40381891:	401900        	ssl	a9
40381894:	a17b00        	sll	a7, a11
40381897:	20dd70        	or	a13, a13, a7
4038189a:	08d9      	s32i.n	a13, a8, 0
4038189c:	0d2c      	movi.n	a13, 32
4038189e:	0ebde7        	bgeu	a13, a14, 403818b0 <gz_encode+0x1f4>
403818a1:	e0c992        	addi	a9, a9, -32
403818a4:	609090        	neg	a9, a9
403818a7:	400900        	ssr	a9
403818aa:	91b0b0        	srl	a11, a11
403818ad:	0168b2        	s32i	a11, a8, 4
403818b0:	9acc      	bnez.n	a10, 403818bd <gz_encode+0x201>
403818b2:	a08fc0        	addx4	a8, a15, a12
403818b5:	090c      	movi.n	a9, 0
403818b7:	0899      	s32i.n	a9, a8, 0
403818b9:	0003c6        	j	403818cc <gz_encode+0x210>
403818bc:	00          	.byte	00
403818bd:	10ca82        	addi	a8, a10, 16
403818c0:	092c      	movi.n	a9, 32
403818c2:	06b987        	bgeu	a9, a8, 403818cc <gz_encode+0x210>
403818c5:	a08fc0        	addx4	a8, a15, a12
403818c8:	090c      	movi.n	a9, 0
403818ca:	1899      	s32i.n	a9, a8, 4
403818cc:	40c662        	addi	a6, a6, 64
403818cf:	412360        	srli	a2, a6, 3
403818d2:	f01d      	retw.n

403818d4 <gz_unpack>:
403818d4:	006136        	entry	a1, 48
403818d7:	0f0c      	movi.n	a15, 0
403818d9:	0159      	s32i.n	a5, a1, 0
403818db:	385c      	movi.n	a8, 83
403818dd:	072c      	movi.n	a7, 32
403818df:	00adc6        	j	40381b9a <gz_unpack+0x2c6>
403818e2:	416580        	srli	a6, a8, 5
403818e5:	a06620        	addx4	a6, a6, a2
403818e8:	06b8      	l32i.n	a11, a6, 0
403818ea:	44c080        	extui	a12, a8, 0, 5
403818ed:	5c9b      	addi.n	a5, a12, 9
403818ef:	400800        	ssr	a8
403818f2:	91b0b0        	srl	a11, a11
403818f5:	10b757        	bgeu	a7, a5, 40381909 <gz_unpack+0x35>
403818f8:	1668      	l32i.n	a6, a6, 4
403818fa:	e0ccc2        	addi	a12, a12, -32
403818fd:	60c0c0        	neg	a12, a12
40381900:	401c00        	ssl	a12
40381903:	a1c600        	sll	a12, a6
40381906:	20bbc0        	or	a11, a11, a12
40381909:	fdf561        	l32r	a6, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
4038190c:	84b0b0        	extui	a11, a11, 0, 9
4038190f:	cbba      	add.n	a12, a11, a11
40381911:	10cc60        	and	a12, a12, a6
40381914:	fdf461        	l32r	a6, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
40381917:	41b1b0        	srli	a11, a11, 1
4038191a:	10bb60        	and	a11, a11, a6
4038191d:	20ccb0        	or	a12, a12, a11
40381920:	fdf261        	l32r	a6, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
40381923:	11bce0        	slli	a11, a12, 2
40381926:	41c2c0        	srli	a12, a12, 2
40381929:	10cca0        	and	a12, a12, a10
4038192c:	10bb60        	and	a11, a11, a6
4038192f:	20bbc0        	or	a11, a11, a12
40381932:	11cbc0        	slli	a12, a11, 4
40381935:	41b4b0        	srli	a11, a11, 4
40381938:	10bbe0        	and	a11, a11, a14
4038193b:	10cc90        	and	a12, a12, a9
4038193e:	20ccb0        	or	a12, a12, a11
40381941:	11bc80        	slli	a11, a12, 8
40381944:	f4b0b0        	extui	a11, a11, 0, 16
40381947:	41c8c0        	srli	a12, a12, 8
4038194a:	20bbc0        	or	a11, a11, a12
4038194d:	41c7b0        	srli	a12, a11, 7
40381950:	0c3dc7        	bltu	a13, a12, 40381960 <gz_unpack+0x8c>
40381953:	41b9b0        	srli	a11, a11, 9
40381956:	01dbc2        	addmi	a12, a11, 0x100
40381959:	067b56        	bnez	a11, 403819c4 <gz_unpack+0xf0>
4038195c:	001086        	j	403819a2 <gz_unpack+0xce>
4038195f:	00          	.byte	00
40381960:	a0cc62        	addi	a6, a12, -96
40381963:	1fa152        	movi	a5, 0x11f
40381966:	0a3567        	bltu	a5, a6, 40381974 <gz_unpack+0xa0>
40381969:	41b8b0        	srli	a11, a11, 8
4038196c:	d0cbb2        	addi	a11, a11, -48
4038196f:	888b      	addi.n	a8, a8, 8
40381971:	001746        	j	403819d2 <gz_unpack+0xfe>
40381974:	80ae62        	movi	a6, 0xfffffe80
40381977:	6c6a      	add.n	a6, a12, a6
40381979:	f50c      	movi.n	a5, 15
4038197b:	09b567        	bgeu	a5, a6, 40381988 <gz_unpack+0xb4>
4038197e:	ffdcb2        	addmi	a11, a12, 0xffffff00
40381981:	889b      	addi.n	a8, a8, 9
40381983:	0012c6        	j	403819d2 <gz_unpack+0xfe>
40381986:	00          	.byte	00
40381987:	00          	.byte	00
40381988:	41b8b0        	srli	a11, a11, 8
4038198b:	58cbc2        	addi	a12, a11, 88
4038198e:	1da1b2        	movi	a11, 0x11d
40381991:	888b      	addi.n	a8, a8, 8
40381993:	05bbc7        	bgeu	a11, a12, 4038199c <gz_unpack+0xc8>
40381996:	020c      	movi.n	a2, 0
40381998:	008486        	j	40381bae <gz_unpack+0x2da>
4038199b:	00          	.byte	00
4038199c:	6c9cb7        	bne	a12, a11, 40381a0c <gz_unpack+0x138>
4038199f:	003246        	j	40381a6c <gz_unpack+0x198>
403819a2:	88eb      	addi.n	a8, a8, 14
403819a4:	01a8      	l32i.n	a10, a1, 0
403819a6:	418380        	srli	a8, a8, 3
403819a9:	413330        	srli	a3, a3, 3
403819ac:	090c      	movi.n	a9, 0
403819ae:	c08830        	sub	a8, a8, a3
403819b1:	120c      	movi.n	a2, 1
403819b3:	932980        	movnez	a2, a9, a8
403819b6:	c0ffa0        	sub	a15, a15, a10
403819b9:	180c      	movi.n	a8, 1
403819bb:	9389f0        	movnez	a8, a9, a15
403819be:	102280        	and	a2, a2, a8
403819c1:	007a46        	j	40381bae <gz_unpack+0x2da>
403819c4:	08a1d2        	movi	a13, 0x108
403819c7:	887b      	addi.n	a8, a8, 7
403819c9:	5b2b      	addi.n	a5, a11, 2
403819cb:	3d3dc7        	bltu	a13, a12, 40381a0c <gz_unpack+0x138>
403819ce:	002746        	j	40381a6f <gz_unpack+0x19b>
403819d1:	00          	.byte	00
403819d2:	01c8      	l32i.n	a12, a1, 0
403819d4:	bebfc7        	bgeu	a15, a12, 40381996 <gz_unpack+0xc2>
403819d7:	11cfd0        	slli	a12, a15, 3
403819da:	4165c0        	srli	a6, a12, 5
403819dd:	44c0c0        	extui	a12, a12, 0, 5
403819e0:	a06640        	addx4	a6, a6, a4
403819e3:	3ccc      	bnez.n	a12, 403819ea <gz_unpack+0x116>
403819e5:	06b9      	s32i.n	a11, a6, 0
403819e7:	000546        	j	40381a00 <gz_unpack+0x12c>
403819ea:	0658      	l32i.n	a5, a6, 0
403819ec:	401c00        	ssl	a12
403819ef:	a1bb00        	sll	a11, a11
403819f2:	2055b0        	or	a5, a5, a11
403819f5:	0659      	s32i.n	a5, a6, 0
403819f7:	cc8b      	addi.n	a12, a12, 8
403819f9:	03b7c7        	bgeu	a7, a12, 40381a00 <gz_unpack+0x12c>
403819fc:	0b0c      	movi.n	a11, 0
403819fe:	16b9      	s32i.n	a11, a6, 4
40381a00:	ff1b      	addi.n	a15, a15, 1
40381a02:	02b837        	bgeu	a8, a3, 40381a08 <gz_unpack+0x134>
40381a05:	ffb646        	j	403818e2 <gz_unpack+0xe>
40381a08:	ffe286        	j	40381996 <gz_unpack+0xc2>
40381a0b:	00          	.byte	00
40381a0c:	ffaeb2        	movi	a11, 0xfffffeff
40381a0f:	ccba      	add.n	a12, a12, a11
40381a11:	4162c0        	srli	a6, a12, 2
40381a14:	41b580        	srli	a11, a8, 5
40381a17:	14c0c0        	extui	a12, a12, 0, 2
40381a1a:	a0bb20        	addx4	a11, a11, a2
40381a1d:	e60b      	addi.n	a14, a6, -1
40381a1f:	cc4b      	addi.n	a12, a12, 4
40381a21:	11b9      	s32i.n	a11, a1, 4
40381a23:	401e00        	ssl	a14
40381a26:	a1cc00        	sll	a12, a12
40381a29:	21c9      	s32i.n	a12, a1, 8
40381a2b:	11c8      	l32i.n	a12, a1, 4
40381a2d:	44d080        	extui	a13, a8, 0, 5
40381a30:	0cc8      	l32i.n	a12, a12, 0
40381a32:	beda      	add.n	a11, a14, a13
40381a34:	052c      	movi.n	a5, 32
40381a36:	400800        	ssr	a8
40381a39:	91c0c0        	srl	a12, a12
40381a3c:	12b5b7        	bgeu	a5, a11, 40381a52 <gz_unpack+0x17e>
40381a3f:	11b8      	l32i.n	a11, a1, 4
40381a41:	e0cdd2        	addi	a13, a13, -32
40381a44:	1bb8      	l32i.n	a11, a11, 4
40381a46:	60d0d0        	neg	a13, a13
40381a49:	401d00        	ssl	a13
40381a4c:	a1bb00        	sll	a11, a11
40381a4f:	20ccb0        	or	a12, a12, a11
40381a52:	1b0c      	movi.n	a11, 1
40381a54:	401e00        	ssl	a14
40381a57:	a1bb00        	sll	a11, a11
40381a5a:	bb0b      	addi.n	a11, a11, -1
40381a5c:	10bbc0        	and	a11, a11, a12
40381a5f:	21c8      	l32i.n	a12, a1, 8
40381a61:	880b      	addi.n	a8, a8, -1
40381a63:	cc3b      	addi.n	a12, a12, 3
40381a65:	5bca      	add.n	a5, a11, a12
40381a67:	868a      	add.n	a8, a6, a8
40381a69:	000086        	j	40381a6f <gz_unpack+0x19b>
40381a6c:	02a152        	movi	a5, 0x102
40381a6f:	41d580        	srli	a13, a8, 5
40381a72:	a0dd20        	addx4	a13, a13, a2
40381a75:	0db8      	l32i.n	a11, a13, 0
40381a77:	44c080        	extui	a12, a8, 0, 5
40381a7a:	ec5b      	addi.n	a14, a12, 5
40381a7c:	062c      	movi.n	a6, 32
40381a7e:	400800        	ssr	a8
40381a81:	91b0b0        	srl	a11, a11
40381a84:	10b6e7        	bgeu	a6, a14, 40381a98 <gz_unpack+0x1c4>
40381a87:	1dd8      	l32i.n	a13, a13, 4
40381a89:	e0ccc2        	addi	a12, a12, -32
40381a8c:	60c0c0        	neg	a12, a12
40381a8f:	401c00        	ssl	a12
40381a92:	a1cd00        	sll	a12, a13
40381a95:	20bbc0        	or	a11, a11, a12
40381a98:	fd92d1        	l32r	a13, 403810e0 <gz_crc+0xdc> (aaaa <corpus-0x3fc95556>)
40381a9b:	44c0b0        	extui	a12, a11, 0, 5
40381a9e:	bcca      	add.n	a11, a12, a12
40381aa0:	10bbd0        	and	a11, a11, a13
40381aa3:	fd90d1        	l32r	a13, 403810e4 <gz_crc+0xe0> (5555 <corpus-0x3fc9aaab>)
40381aa6:	41c1c0        	srli	a12, a12, 1
40381aa9:	10ccd0        	and	a12, a12, a13
40381aac:	20bbc0        	or	a11, a11, a12
40381aaf:	fd8ed1        	l32r	a13, 403810e8 <gz_crc+0xe4> (cccc <corpus-0x3fc93334>)
40381ab2:	11cbe0        	slli	a12, a11, 2
40381ab5:	41b2b0        	srli	a11, a11, 2
40381ab8:	10ccd0        	and	a12, a12, a13
40381abb:	10bba0        	and	a11, a11, a10
40381abe:	20bcb0        	or	a11, a12, a11
40381ac1:	11abc0        	slli	a10, a11, 4
40381ac4:	109a90        	and	a9, a10, a9
40381ac7:	41b4b0        	srli	a11, a11, 4
40381aca:	2099b0        	or	a9, a9, a11
40381acd:	41c390        	srli	a12, a9, 3
40381ad0:	da1c      	movi.n	a10, 29
40381ad2:	119980        	slli	a9, a9, 8
40381ad5:	02bac7        	bgeu	a10, a12, 40381adb <gz_unpack+0x207>
40381ad8:	ffae86        	j	40381996 <gz_unpack+0xc2>
40381adb:	885b      	addi.n	a8, a8, 5
40381add:	044cf6        	bgeui	a12, 4, 40381ae5 <gz_unpack+0x211>
40381ae0:	cc1b      	addi.n	a12, a12, 1
40381ae2:	0012c6        	j	40381b31 <gz_unpack+0x25d>
40381ae5:	04b0c0        	extui	a11, a12, 0, 1
40381ae8:	41a580        	srli	a10, a8, 5
40381aeb:	419c90        	srli	a9, a9, 12
40381aee:	990b      	addi.n	a9, a9, -1
40381af0:	bb2b      	addi.n	a11, a11, 2
40381af2:	a0aa20        	addx4	a10, a10, a2
40381af5:	44c080        	extui	a12, a8, 0, 5
40381af8:	401900        	ssl	a9
40381afb:	a16b00        	sll	a6, a11
40381afe:	0ab8      	l32i.n	a11, a10, 0
40381b00:	d9ca      	add.n	a13, a9, a12
40381b02:	0e2c      	movi.n	a14, 32
40381b04:	400800        	ssr	a8
40381b07:	91b0b0        	srl	a11, a11
40381b0a:	10bed7        	bgeu	a14, a13, 40381b1e <gz_unpack+0x24a>
40381b0d:	1aa8      	l32i.n	a10, a10, 4
40381b0f:	e0ccc2        	addi	a12, a12, -32
40381b12:	60c0c0        	neg	a12, a12
40381b15:	401c00        	ssl	a12
40381b18:	a1aa00        	sll	a10, a10
40381b1b:	20bba0        	or	a11, a11, a10
40381b1e:	1c0c      	movi.n	a12, 1
40381b20:	401900        	ssl	a9
40381b23:	a1cc00        	sll	a12, a12
40381b26:	cc0b      	addi.n	a12, a12, -1
40381b28:	10ccb0        	and	a12, a12, a11
40381b2b:	661b      	addi.n	a6, a6, 1
40381b2d:	cc6a      	add.n	a12, a12, a6
40381b2f:	889a      	add.n	a8, a8, a9
40381b31:	0198      	l32i.n	a9, a1, 0
40381b33:	c099f0        	sub	a9, a9, a15
40381b36:	02b957        	bgeu	a9, a5, 40381b3c <gz_unpack+0x268>
40381b39:	ff9646        	j	40381996 <gz_unpack+0xc2>
40381b3c:	629fc0        	saltu	a9, a15, a12
40381b3f:	02bfc7        	bgeu	a15, a12, 40381b45 <gz_unpack+0x271>
40381b42:	ff9406        	j	40381996 <gz_unpack+0xc2>
40381b45:	c0dfc0        	sub	a13, a15, a12
40381b48:	11efd0        	slli	a14, a15, 3
40381b4b:	ff5a      	add.n	a15, a15, a5
40381b4d:	c0cfc0        	sub	a12, a15, a12
40381b50:	016182        	s32i	a8, a1, 4
40381b53:	c0ccd0        	sub	a12, a12, a13
40381b56:	208990        	or	a8, a9, a9
40381b59:	3b8c76        	loop	a12, 40381b98 <gz_unpack+0x2c4>
40381b5c:	4192d0        	srli	a9, a13, 2
40381b5f:	a09940        	addx4	a9, a9, a4
40381b62:	09a8      	l32i.n	a10, a9, 0
40381b64:	44b0e0        	extui	a11, a14, 0, 5
40381b67:	402d00        	ssa8l	a13
40381b6a:	91a0a0        	srl	a10, a10
40381b6d:	4195e0        	srli	a9, a14, 5
40381b70:	74a0a0        	extui	a10, a10, 0, 8
40381b73:	6b8b      	addi.n	a6, a11, 8
40381b75:	a09940        	addx4	a9, a9, a4
40381b78:	401b00        	ssl	a11
40381b7b:	a15a00        	sll	a5, a10
40381b7e:	4bcc      	bnez.n	a11, 40381b86 <gz_unpack+0x2b2>
40381b80:	09a9      	s32i.n	a10, a9, 0
40381b82:	000386        	j	40381b94 <gz_unpack+0x2c0>
40381b85:	00          	.byte	00
40381b86:	09a8      	l32i.n	a10, a9, 0
40381b88:	20aa50        	or	a10, a10, a5
40381b8b:	09a9      	s32i.n	a10, a9, 0
40381b8d:	0a2c      	movi.n	a10, 32
40381b8f:	01ba67        	bgeu	a10, a6, 40381b94 <gz_unpack+0x2c0>
40381b92:	1989      	s32i.n	a8, a9, 4
40381b94:	dd1b      	addi.n	a13, a13, 1
40381b96:	ee8b      	addi.n	a14, a14, 8
40381b98:	1188      	l32i.n	a8, a1, 4
40381b9a:	023837        	bltu	a8, a3, 40381ba0 <gz_unpack+0x2cc>
40381b9d:	ff7d46        	j	40381996 <gz_unpack+0xc2>
40381ba0:	fd53a1        	l32r	a10, 403810ec <gz_crc+0xe8> (3333 <corpus-0x3fc9cccd>)
40381ba3:	fd5391        	l32r	a9, 403810f0 <gz_crc+0xec> (f0f0 <corpus-0x3fc90f10>)
40381ba6:	fd53e1        	l32r	a14, 403810f4 <gz_crc+0xf0> (f0f <corpus-0x3fc9f0f1>)
40381ba9:	fd5c      	movi.n	a13, 95
40381bab:	ff4cc6        	j	403818e2 <gz_unpack+0xe>
40381bae:	f01d      	retw.n
40381bb0:	00001fec 	

40381bb4 <gz_decode>:
40381bb4:	006136        	entry	a1, 48
40381bb7:	fffea1        	l32r	a10, 40381bb0 <gz_unpack+0x2dc> (1fec <corpus-0x3fc9e014>)
40381bba:	ecc392        	addi	a9, a3, -20
40381bbd:	05ba97        	bgeu	a10, a9, 40381bc6 <gz_decode+0x12>
40381bc0:	020c      	movi.n	a2, 0
40381bc2:	006f86        	j	40381d84 <gz_decode+0x1d0>
40381bc5:	00          	.byte	00
40381bc6:	2298      	l32i.n	a9, a2, 8
40381bc8:	fe6aa1        	l32r	a10, 40381570 <gz_distance+0x12c> (30000 <corpus-0x3fc70000>)
40381bcb:	259090        	extui	a9, a9, 16, 3
40381bce:	119900        	slli	a9, a9, 16
40381bd1:	c099a0        	sub	a9, a9, a10
40381bd4:	1b0c      	movi.n	a11, 1
40381bd6:	83b990        	moveqz	a11, a9, a9
40381bd9:	fe3956        	bnez	a9, 40381bc0 <gz_decode+0xc>
40381bdc:	feb691        	l32r	a9, 403816b4 <gz_block+0x140> (88b1f <corpus-0x3fc174e1>)
40381bdf:	02a8      	l32i.n	a10, a2, 0
40381be1:	c0aa90        	sub	a10, a10, a9
40381be4:	190c      	movi.n	a9, 1
40381be6:	839ba0        	moveqz	a9, a11, a10
40381be9:	fd3956        	bnez	a9, 40381bc0 <gz_decode+0xc>
40381bec:	f8c382        	addi	a8, a3, -8
40381bef:	11b8d0        	slli	a11, a8, 3
40381bf2:	4175b0        	srli	a7, a11, 5
40381bf5:	771b      	addi.n	a7, a7, 1
40381bf7:	f47070        	extui	a7, a7, 0, 16
40381bfa:	a07720        	addx4	a7, a7, a2
40381bfd:	07d8      	l32i.n	a13, a7, 0
40381bff:	4460b0        	extui	a6, a11, 0, 5
40381c02:	10c632        	addi	a3, a6, 16
40381c05:	082c      	movi.n	a8, 32
40381c07:	400b00        	ssr	a11
40381c0a:	91d0d0        	srl	a13, a13
40381c0d:	07b837        	bgeu	a8, a3, 40381c18 <gz_decode+0x64>
40381c10:	1788      	l32i.n	a8, a7, 4
40381c12:	118880        	slli	a8, a8, 8
40381c15:	20dd80        	or	a13, a13, a8
40381c18:	30cbf2        	addi	a15, a11, 48
40381c1b:	f495f0        	extui	a9, a15, 5, 16
40381c1e:	a09920        	addx4	a9, a9, a2
40381c21:	0988      	l32i.n	a8, a9, 0
40381c23:	fea3c1        	l32r	a12, 403816b0 <gz_block+0x13c> (1000 <corpus-0x3fc9f000>)
40381c26:	44a0f0        	extui	a10, a15, 0, 5
40381c29:	f4d0d0        	extui	a13, a13, 0, 16
40381c2c:	10caa2        	addi	a10, a10, 16
40381c2f:	0e2c      	movi.n	a14, 32
40381c31:	62ccd0        	saltu	a12, a12, a13
40381c34:	400f00        	ssr	a15
40381c37:	918080        	srl	a8, a8
40381c3a:	07bea7        	bgeu	a14, a10, 40381c45 <gz_decode+0x91>
40381c3d:	1998      	l32i.n	a9, a9, 4
40381c3f:	119980        	slli	a9, a9, 8
40381c42:	208890        	or	a8, a8, a9
40381c45:	f48080        	extui	a8, a8, 0, 16
40381c48:	f74856        	bnez	a8, 40381bc0 <gz_decode+0xc>
40381c4b:	f71c56        	bnez	a12, 40381bc0 <gz_decode+0xc>
40381c4e:	04cd      	mov.n	a12, a4
40381c50:	02ad      	mov.n	a10, a2
40381c52:	11d9      	s32i.n	a13, a1, 4
40381c54:	01b9      	s32i.n	a11, a1, 0
40381c56:	ffc7e5        	call8	403818d4 <gz_unpack>
40381c59:	f63a16        	beqz	a10, 40381bc0 <gz_decode+0xc>
40381c5c:	fcc782        	addi	a8, a7, -4
40381c5f:	08a8      	l32i.n	a10, a8, 0
40381c61:	082c      	movi.n	a8, 32
40381c63:	01b8      	l32i.n	a11, a1, 0
40381c65:	11d8      	l32i.n	a13, a1, 4
40381c67:	400600        	ssr	a6
40381c6a:	91a0a0        	srl	a10, a10
40381c6d:	08b837        	bgeu	a8, a3, 40381c79 <gz_decode+0xc5>
40381c70:	002782        	l32i	a8, a7, 0
40381c73:	118880        	slli	a8, a8, 8
40381c76:	20aa80        	or	a10, a10, a8
40381c79:	10cbb2        	addi	a11, a11, 16
40381c7c:	f495b0        	extui	a9, a11, 5, 16
40381c7f:	a09920        	addx4	a9, a9, a2
40381c82:	0988      	l32i.n	a8, a9, 0
40381c84:	44c0b0        	extui	a12, a11, 0, 5
40381c87:	10ccc2        	addi	a12, a12, 16
40381c8a:	0e2c      	movi.n	a14, 32
40381c8c:	f4a0a0        	extui	a10, a10, 0, 16
40381c8f:	400b00        	ssr	a11
40381c92:	918080        	srl	a8, a8
40381c95:	07bec7        	bgeu	a14, a12, 40381ca0 <gz_decode+0xec>
40381c98:	1998      	l32i.n	a9, a9, 4
40381c9a:	119980        	slli	a9, a9, 8
40381c9d:	208890        	or	a8, a8, a9
40381ca0:	118800        	slli	a8, a8, 16
40381ca3:	20e8a0        	or	a14, a8, a10
40381ca6:	fcd691        	l32r	a9, 40381000 <run+0xfc0> (edb88320 <gz_read_length+0xad8064c4>)
40381ca9:	05cd      	mov.n	a12, a5
40381cab:	0a0c      	movi.n	a10, 0
40381cad:	00a1b2        	movi	a11, 0x100
40381cb0:	000346        	j	40381cc1 <gz_decode+0x10d>
40381cb3:	f97c      	movi.n	a9, -1
40381cb5:	0a0c      	movi.n	a10, 0
40381cb7:	8c1c      	movi.n	a12, 24
40381cb9:	0dbd      	mov.n	a11, a13
40381cbb:	089d56        	bnez	a13, 40381d48 <gz_decode+0x194>
40381cbe:	002e46        	j	40381d7b <gz_decode+0x1c7>
40381cc1:	0480a0        	extui	a8, a10, 0, 1
40381cc4:	608080        	neg	a8, a8
40381cc7:	41f1a0        	srli	a15, a10, 1
40381cca:	108890        	and	a8, a8, a9
40381ccd:	3088f0        	xor	a8, a8, a15
40381cd0:	04f080        	extui	a15, a8, 0, 1
40381cd3:	60f0f0        	neg	a15, a15
40381cd6:	10ff90        	and	a15, a15, a9
40381cd9:	418180        	srli	a8, a8, 1
40381cdc:	3088f0        	xor	a8, a8, a15
40381cdf:	04f080        	extui	a15, a8, 0, 1
40381ce2:	60f0f0        	neg	a15, a15
40381ce5:	10ff90        	and	a15, a15, a9
40381ce8:	418180        	srli	a8, a8, 1
40381ceb:	3088f0        	xor	a8, a8, a15
40381cee:	04f080        	extui	a15, a8, 0, 1
40381cf1:	60f0f0        	neg	a15, a15
40381cf4:	10ff90        	and	a15, a15, a9
40381cf7:	418180        	srli	a8, a8, 1
40381cfa:	3088f0        	xor	a8, a8, a15
40381cfd:	04f080        	extui	a15, a8, 0, 1
40381d00:	60f0f0        	neg	a15, a15
40381d03:	10ff90        	and	a15, a15, a9
40381d06:	418180        	srli	a8, a8, 1
40381d09:	3088f0        	xor	a8, a8, a15
40381d0c:	04f080        	extui	a15, a8, 0, 1
40381d0f:	60f0f0        	neg	a15, a15
40381d12:	10ff90        	and	a15, a15, a9
40381d15:	418180        	srli	a8, a8, 1
40381d18:	3088f0        	xor	a8, a8, a15
40381d1b:	04f080        	extui	a15, a8, 0, 1
40381d1e:	60f0f0        	neg	a15, a15
40381d21:	10ff90        	and	a15, a15, a9
40381d24:	418180        	srli	a8, a8, 1
40381d27:	3088f0        	xor	a8, a8, a15
40381d2a:	04f080        	extui	a15, a8, 0, 1
40381d2d:	60f0f0        	neg	a15, a15
40381d30:	418180        	srli	a8, a8, 1
40381d33:	10ff90        	and	a15, a15, a9
40381d36:	3088f0        	xor	a8, a8, a15
40381d39:	0c89      	s32i.n	a8, a12, 0
40381d3b:	aa1b      	addi.n	a10, a10, 1
40381d3d:	cc4b      	addi.n	a12, a12, 4
40381d3f:	bb0b      	addi.n	a11, a11, -1
40381d41:	f7cb56        	bnez	a11, 40381cc1 <gz_decode+0x10d>
40381d44:	ffdac6        	j	40381cb3 <gz_decode+0xff>
40381d47:	00          	.byte	00
40381d48:	f482a0        	extui	a8, a10, 2, 16
40381d4b:	1188e0        	slli	a8, a8, 2
40381d4e:	848a      	add.n	a8, a4, a8
40381d50:	11dad0        	slli	a13, a10, 3
40381d53:	0888      	l32i.n	a8, a8, 0
40381d55:	10ddc0        	and	a13, a13, a12
40381d58:	400d00        	ssr	a13
40381d5b:	918080        	srl	a8, a8
40381d5e:	308980        	xor	a8, a9, a8
40381d61:	748080        	extui	a8, a8, 0, 8
40381d64:	a08850        	addx4	a8, a8, a5
40381d67:	0888      	l32i.n	a8, a8, 0
40381d69:	419890        	srli	a9, a9, 8
40381d6c:	309890        	xor	a9, a8, a9
40381d6f:	aa1b      	addi.n	a10, a10, 1
40381d71:	bb0b      	addi.n	a11, a11, -1
40381d73:	fd1b56        	bnez	a11, 40381d48 <gz_decode+0x194>
40381d76:	fd7c      	movi.n	a13, -1
40381d78:	30d9d0        	xor	a13, a9, a13
40381d7b:	c0eed0        	sub	a14, a14, a13
40381d7e:	40fe20        	nsau	a2, a14
40381d81:	412520        	srli	a2, a2, 5
40381d84:	f01d      	retw.n
	...

40381d88 <gz_byte>:
40381d88:	004136        	entry	a1, 32
40381d8b:	418230        	srli	a8, a3, 2
40381d8e:	a08820        	addx4	a8, a8, a2
40381d91:	0828      	l32i.n	a2, a8, 0
40381d93:	402300        	ssa8l	a3
40381d96:	912020        	srl	a2, a2
40381d99:	742020        	extui	a2, a2, 0, 8
40381d9c:	f01d      	retw.n
	...

40381da0 <gz_put>:
40381da0:	004136        	entry	a1, 32
40381da3:	419530        	srli	a9, a3, 5
40381da6:	448030        	extui	a8, a3, 0, 5
40381da9:	a09920        	addx4	a9, a9, a2
40381dac:	0b0c      	movi.n	a11, 0
40381dae:	002816        	beqz	a8, 40381db4 <gz_put+0x14>
40381db1:	0029b2        	l32i	a11, a9, 0
40381db4:	401800        	ssl	a8
40381db7:	a1a400        	sll	a10, a4
40381dba:	20aab0        	or	a10, a10, a11
40381dbd:	09a9      	s32i.n	a10, a9, 0
40381dbf:	0b2c      	movi.n	a11, 32
40381dc1:	a85a      	add.n	a10, a8, a5
40381dc3:	0dbba7        	bgeu	a11, a10, 40381dd4 <gz_put+0x34>
40381dc6:	e0c882        	addi	a8, a8, -32
40381dc9:	608080        	neg	a8, a8
40381dcc:	400800        	ssr	a8
40381dcf:	914040        	srl	a4, a4
40381dd2:	1949      	s32i.n	a4, a9, 4
40381dd4:	235a      	add.n	a2, a3, a5
40381dd6:	f01d      	retw.n

40381dd8 <gz_match>:
40381dd8:	004136        	entry	a1, 32
40381ddb:	02ad      	mov.n	a10, a2
40381ddd:	020c      	movi.n	a2, 0
40381ddf:	39b357        	bgeu	a3, a5, 40381e1c <gz_match+0x44>
40381de2:	feaec2        	movi	a12, 0xfffffefe
40381de5:	01a0b2        	movi	a11, 1
40381de8:	418240        	srli	a8, a4, 2
40381deb:	419230        	srli	a9, a3, 2
40381dee:	a088a0        	addx4	a8, a8, a10
40381df1:	a099a0        	addx4	a9, a9, a10
40381df4:	0888      	l32i.n	a8, a8, 0
40381df6:	0998      	l32i.n	a9, a9, 0
40381df8:	402400        	ssa8l	a4
40381dfb:	918080        	srl	a8, a8
40381dfe:	402300        	ssa8l	a3
40381e01:	919090        	srl	a9, a9
40381e04:	308890        	xor	a8, a8, a9
40381e07:	748080        	extui	a8, a8, 0, 8
40381e0a:	e8cc      	bnez.n	a8, 40381e1c <gz_match+0x44>
40381e0c:	221b      	addi.n	a2, a2, 1
40381e0e:	92ca      	add.n	a9, a2, a12
40381e10:	938b90        	movnez	a8, a11, a9
40381e13:	331b      	addi.n	a3, a3, 1
40381e15:	441b      	addi.n	a4, a4, 1
40381e17:	188c      	beqz.n	a8, 40381e1c <gz_match+0x44>
40381e19:	cb3357        	bltu	a3, a5, 40381de8 <gz_match+0x10>
40381e1c:	f01d      	retw.n
	...

40381e20 <gz_get>:
40381e20:	004136        	entry	a1, 32
40381e23:	419530        	srli	a9, a3, 5
40381e26:	a09920        	addx4	a9, a9, a2
40381e29:	0928      	l32i.n	a2, a9, 0
40381e2b:	448030        	extui	a8, a3, 0, 5
40381e2e:	a84a      	add.n	a10, a8, a4
40381e30:	0b2c      	movi.n	a11, 32
40381e32:	400300        	ssr	a3
40381e35:	912020        	srl	a2, a2
40381e38:	10bba7        	bgeu	a11, a10, 40381e4c <gz_get+0x2c>
40381e3b:	1998      	l32i.n	a9, a9, 4
40381e3d:	e0c882        	addi	a8, a8, -32
40381e40:	608080        	neg	a8, a8
40381e43:	401800        	ssl	a8
40381e46:	a18900        	sll	a8, a9
40381e49:	202280        	or	a2, a2, a8
40381e4c:	180c      	movi.n	a8, 1
40381e4e:	401400        	ssl	a4
40381e51:	a18800        	sll	a8, a8
40381e54:	880b      	addi.n	a8, a8, -1
40381e56:	102820        	and	a2, a8, a2
40381e59:	f01d      	retw.n
	...

40381e5c <gz_read_length>:
40381e5c:	004136        	entry	a1, 32
40381e5f:	1da182        	movi	a8, 0x11d
40381e62:	621487        	beq	a4, a8, 40381ec8 <gz_read_length+0x6c>
40381e65:	08a182        	movi	a8, 0x108
40381e68:	083847        	bltu	a8, a4, 40381e74 <gz_read_length+0x18>
40381e6b:	02af82        	movi	a8, -254
40381e6e:	248a      	add.n	a2, a4, a8
40381e70:	0015c6        	j	40381ecb <gz_read_length+0x6f>
40381e73:	00          	.byte	00
40381e74:	ffae82        	movi	a8, 0xfffffeff
40381e77:	448a      	add.n	a4, a4, a8
40381e79:	41a530        	srli	a10, a3, 5
40381e7c:	418240        	srli	a8, a4, 2
40381e7f:	a0aa20        	addx4	a10, a10, a2
40381e82:	880b      	addi.n	a8, a8, -1
40381e84:	0a98      	l32i.n	a9, a10, 0
40381e86:	144040        	extui	a4, a4, 0, 2
40381e89:	44b030        	extui	a11, a3, 0, 5
40381e8c:	444b      	addi.n	a4, a4, 4
40381e8e:	d8ba      	add.n	a13, a8, a11
40381e90:	0e2c      	movi.n	a14, 32
40381e92:	401800        	ssl	a8
40381e95:	a1c400        	sll	a12, a4
40381e98:	400300        	ssr	a3
40381e9b:	919090        	srl	a9, a9
40381e9e:	10bed7        	bgeu	a14, a13, 40381eb2 <gz_read_length+0x56>
40381ea1:	1aa8      	l32i.n	a10, a10, 4
40381ea3:	e0cbb2        	addi	a11, a11, -32
40381ea6:	60b0b0        	neg	a11, a11
40381ea9:	401b00        	ssl	a11
40381eac:	a1aa00        	sll	a10, a10
40381eaf:	2099a0        	or	a9, a9, a10
40381eb2:	120c      	movi.n	a2, 1
40381eb4:	401800        	ssl	a8
40381eb7:	a12200        	sll	a2, a2
40381eba:	220b      	addi.n	a2, a2, -1
40381ebc:	104290        	and	a4, a2, a9
40381ebf:	8c3b      	addi.n	a8, a12, 3
40381ec1:	248a      	add.n	a2, a4, a8
40381ec3:	000106        	j	40381ecb <gz_read_length+0x6f>
40381ec6:	00          	.byte	00
40381ec7:	00          	.byte	00
40381ec8:	02a122        	movi	a2, 0x102
40381ecb:	f01d      	retw.n
