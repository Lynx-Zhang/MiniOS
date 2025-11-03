
uapp.elf：     文件格式 elf64-littleriscv


Disassembly of section .text.init:

0000000000000000 <_start>:
   0:	0030006f          	j	802 <main>

Disassembly of section .text.atoi:

0000000000000004 <atoi>:
   4:	7179                	addi	sp,sp,-48
   6:	f406                	sd	ra,40(sp)
   8:	f022                	sd	s0,32(sp)
   a:	1800                	addi	s0,sp,48
   c:	fca43c23          	sd	a0,-40(s0)
  10:	fe042623          	sw	zero,-20(s0)
  14:	fd843503          	ld	a0,-40(s0)
  18:	5b8010ef          	jal	ra,15d0 <strlen>
  1c:	87aa                	mv	a5,a0
  1e:	fef42223          	sw	a5,-28(s0)
  22:	fe042423          	sw	zero,-24(s0)
  26:	a83d                	j	64 <atoi+0x60>
  28:	fec42783          	lw	a5,-20(s0)
  2c:	873e                	mv	a4,a5
  2e:	87ba                	mv	a5,a4
  30:	0027979b          	slliw	a5,a5,0x2
  34:	9fb9                	addw	a5,a5,a4
  36:	0017979b          	slliw	a5,a5,0x1
  3a:	0007871b          	sext.w	a4,a5
  3e:	fe842783          	lw	a5,-24(s0)
  42:	fd843683          	ld	a3,-40(s0)
  46:	97b6                	add	a5,a5,a3
  48:	0007c783          	lbu	a5,0(a5)
  4c:	2781                	sext.w	a5,a5
  4e:	9fb9                	addw	a5,a5,a4
  50:	2781                	sext.w	a5,a5
  52:	fd07879b          	addiw	a5,a5,-48
  56:	fef42623          	sw	a5,-20(s0)
  5a:	fe842783          	lw	a5,-24(s0)
  5e:	2785                	addiw	a5,a5,1
  60:	fef42423          	sw	a5,-24(s0)
  64:	fe842783          	lw	a5,-24(s0)
  68:	873e                	mv	a4,a5
  6a:	fe442783          	lw	a5,-28(s0)
  6e:	2701                	sext.w	a4,a4
  70:	2781                	sext.w	a5,a5
  72:	faf74be3          	blt	a4,a5,28 <atoi+0x24>
  76:	fec42783          	lw	a5,-20(s0)
  7a:	853e                	mv	a0,a5
  7c:	70a2                	ld	ra,40(sp)
  7e:	7402                	ld	s0,32(sp)
  80:	6145                	addi	sp,sp,48
  82:	8082                	ret

Disassembly of section .text.get_param:

0000000000000084 <get_param>:
  84:	7179                	addi	sp,sp,-48
  86:	f422                	sd	s0,40(sp)
  88:	1800                	addi	s0,sp,48
  8a:	fca43c23          	sd	a0,-40(s0)
  8e:	a031                	j	9a <get_param+0x16>
  90:	fd843783          	ld	a5,-40(s0)
  94:	0785                	addi	a5,a5,1
  96:	fcf43c23          	sd	a5,-40(s0)
  9a:	fd843783          	ld	a5,-40(s0)
  9e:	0007c783          	lbu	a5,0(a5)
  a2:	873e                	mv	a4,a5
  a4:	02000793          	li	a5,32
  a8:	fef704e3          	beq	a4,a5,90 <get_param+0xc>
  ac:	fe042623          	sw	zero,-20(s0)
  b0:	a035                	j	dc <get_param+0x58>
  b2:	fd843703          	ld	a4,-40(s0)
  b6:	00170793          	addi	a5,a4,1
  ba:	fcf43c23          	sd	a5,-40(s0)
  be:	fec42783          	lw	a5,-20(s0)
  c2:	0017869b          	addiw	a3,a5,1
  c6:	fed42623          	sw	a3,-20(s0)
  ca:	00074703          	lbu	a4,0(a4)
  ce:	00002697          	auipc	a3,0x2
  d2:	83268693          	addi	a3,a3,-1998 # 1900 <string_buf>
  d6:	97b6                	add	a5,a5,a3
  d8:	00e78023          	sb	a4,0(a5)
  dc:	fd843783          	ld	a5,-40(s0)
  e0:	0007c783          	lbu	a5,0(a5)
  e4:	cb91                	beqz	a5,f8 <get_param+0x74>
  e6:	fd843783          	ld	a5,-40(s0)
  ea:	0007c783          	lbu	a5,0(a5)
  ee:	873e                	mv	a4,a5
  f0:	02000793          	li	a5,32
  f4:	faf71fe3          	bne	a4,a5,b2 <get_param+0x2e>
  f8:	00002717          	auipc	a4,0x2
  fc:	80870713          	addi	a4,a4,-2040 # 1900 <string_buf>
 100:	fec42783          	lw	a5,-20(s0)
 104:	97ba                	add	a5,a5,a4
 106:	00078023          	sb	zero,0(a5)
 10a:	00001797          	auipc	a5,0x1
 10e:	7f678793          	addi	a5,a5,2038 # 1900 <string_buf>
 112:	853e                	mv	a0,a5
 114:	7422                	ld	s0,40(sp)
 116:	6145                	addi	sp,sp,48
 118:	8082                	ret

Disassembly of section .text.get_string:

000000000000011a <get_string>:
 11a:	7179                	addi	sp,sp,-48
 11c:	f406                	sd	ra,40(sp)
 11e:	f022                	sd	s0,32(sp)
 120:	1800                	addi	s0,sp,48
 122:	fca43c23          	sd	a0,-40(s0)
 126:	a031                	j	132 <get_string+0x18>
 128:	fd843783          	ld	a5,-40(s0)
 12c:	0785                	addi	a5,a5,1
 12e:	fcf43c23          	sd	a5,-40(s0)
 132:	fd843783          	ld	a5,-40(s0)
 136:	0007c783          	lbu	a5,0(a5)
 13a:	873e                	mv	a4,a5
 13c:	02000793          	li	a5,32
 140:	fef704e3          	beq	a4,a5,128 <get_string+0xe>
 144:	fd843783          	ld	a5,-40(s0)
 148:	0007c783          	lbu	a5,0(a5)
 14c:	873e                	mv	a4,a5
 14e:	02200793          	li	a5,34
 152:	06f71663          	bne	a4,a5,1be <get_string+0xa4>
 156:	fd843783          	ld	a5,-40(s0)
 15a:	0785                	addi	a5,a5,1
 15c:	fcf43c23          	sd	a5,-40(s0)
 160:	fe042623          	sw	zero,-20(s0)
 164:	a035                	j	190 <get_string+0x76>
 166:	fd843703          	ld	a4,-40(s0)
 16a:	00170793          	addi	a5,a4,1
 16e:	fcf43c23          	sd	a5,-40(s0)
 172:	fec42783          	lw	a5,-20(s0)
 176:	0017869b          	addiw	a3,a5,1
 17a:	fed42623          	sw	a3,-20(s0)
 17e:	00074703          	lbu	a4,0(a4)
 182:	00001697          	auipc	a3,0x1
 186:	77e68693          	addi	a3,a3,1918 # 1900 <string_buf>
 18a:	97b6                	add	a5,a5,a3
 18c:	00e78023          	sb	a4,0(a5)
 190:	fd843783          	ld	a5,-40(s0)
 194:	0007c783          	lbu	a5,0(a5)
 198:	873e                	mv	a4,a5
 19a:	02200793          	li	a5,34
 19e:	fcf714e3          	bne	a4,a5,166 <get_string+0x4c>
 1a2:	00001717          	auipc	a4,0x1
 1a6:	75e70713          	addi	a4,a4,1886 # 1900 <string_buf>
 1aa:	fec42783          	lw	a5,-20(s0)
 1ae:	97ba                	add	a5,a5,a4
 1b0:	00078023          	sb	zero,0(a5)
 1b4:	00001797          	auipc	a5,0x1
 1b8:	74c78793          	addi	a5,a5,1868 # 1900 <string_buf>
 1bc:	a031                	j	1c8 <get_string+0xae>
 1be:	fd843503          	ld	a0,-40(s0)
 1c2:	ec3ff0ef          	jal	ra,84 <get_param>
 1c6:	87aa                	mv	a5,a0
 1c8:	853e                	mv	a0,a5
 1ca:	70a2                	ld	ra,40(sp)
 1cc:	7402                	ld	s0,32(sp)
 1ce:	6145                	addi	sp,sp,48
 1d0:	8082                	ret

Disassembly of section .text.parse_cmd:

00000000000001d2 <parse_cmd>:
 1d2:	c9010113          	addi	sp,sp,-880
 1d6:	36113423          	sd	ra,872(sp)
 1da:	36813023          	sd	s0,864(sp)
 1de:	34913c23          	sd	s1,856(sp)
 1e2:	35213823          	sd	s2,848(sp)
 1e6:	35313423          	sd	s3,840(sp)
 1ea:	35413023          	sd	s4,832(sp)
 1ee:	33513c23          	sd	s5,824(sp)
 1f2:	33613823          	sd	s6,816(sp)
 1f6:	33713423          	sd	s7,808(sp)
 1fa:	33813023          	sd	s8,800(sp)
 1fe:	31913c23          	sd	s9,792(sp)
 202:	31a13823          	sd	s10,784(sp)
 206:	31b13423          	sd	s11,776(sp)
 20a:	1e80                	addi	s0,sp,880
 20c:	d0a43423          	sd	a0,-760(s0)
 210:	87ae                	mv	a5,a1
 212:	d0f42223          	sw	a5,-764(s0)
 216:	d0843783          	ld	a5,-760(s0)
 21a:	0007c783          	lbu	a5,0(a5)
 21e:	873e                	mv	a4,a5
 220:	06500793          	li	a5,101
 224:	08f71a63          	bne	a4,a5,2b8 <parse_cmd+0xe6>
 228:	d0843783          	ld	a5,-760(s0)
 22c:	0785                	addi	a5,a5,1
 22e:	0007c783          	lbu	a5,0(a5)
 232:	873e                	mv	a4,a5
 234:	06300793          	li	a5,99
 238:	08f71063          	bne	a4,a5,2b8 <parse_cmd+0xe6>
 23c:	d0843783          	ld	a5,-760(s0)
 240:	0789                	addi	a5,a5,2
 242:	0007c783          	lbu	a5,0(a5)
 246:	873e                	mv	a4,a5
 248:	06800793          	li	a5,104
 24c:	06f71663          	bne	a4,a5,2b8 <parse_cmd+0xe6>
 250:	d0843783          	ld	a5,-760(s0)
 254:	078d                	addi	a5,a5,3
 256:	0007c783          	lbu	a5,0(a5)
 25a:	873e                	mv	a4,a5
 25c:	06f00793          	li	a5,111
 260:	04f71c63          	bne	a4,a5,2b8 <parse_cmd+0xe6>
 264:	d0843783          	ld	a5,-760(s0)
 268:	0791                	addi	a5,a5,4
 26a:	d0f43423          	sd	a5,-760(s0)
 26e:	d0843503          	ld	a0,-760(s0)
 272:	ea9ff0ef          	jal	ra,11a <get_string>
 276:	f6a43823          	sd	a0,-144(s0)
 27a:	f7043503          	ld	a0,-144(s0)
 27e:	352010ef          	jal	ra,15d0 <strlen>
 282:	87aa                	mv	a5,a0
 284:	d0f42223          	sw	a5,-764(s0)
 288:	d0442783          	lw	a5,-764(s0)
 28c:	d0843703          	ld	a4,-760(s0)
 290:	97ba                	add	a5,a5,a4
 292:	d0f43423          	sd	a5,-760(s0)
 296:	d0442783          	lw	a5,-764(s0)
 29a:	863e                	mv	a2,a5
 29c:	f7043583          	ld	a1,-144(s0)
 2a0:	4505                	li	a0,1
 2a2:	366010ef          	jal	ra,1608 <write>
 2a6:	4605                	li	a2,1
 2a8:	00001597          	auipc	a1,0x1
 2ac:	58058593          	addi	a1,a1,1408 # 1828 <lseek+0x50>
 2b0:	4505                	li	a0,1
 2b2:	356010ef          	jal	ra,1608 <write>
 2b6:	a339                	j	7c4 <parse_cmd+0x5f2>
 2b8:	d0843783          	ld	a5,-760(s0)
 2bc:	0007c783          	lbu	a5,0(a5)
 2c0:	873e                	mv	a4,a5
 2c2:	06300793          	li	a5,99
 2c6:	12f71263          	bne	a4,a5,3ea <parse_cmd+0x218>
 2ca:	d0843783          	ld	a5,-760(s0)
 2ce:	0785                	addi	a5,a5,1
 2d0:	0007c783          	lbu	a5,0(a5)
 2d4:	873e                	mv	a4,a5
 2d6:	06100793          	li	a5,97
 2da:	10f71863          	bne	a4,a5,3ea <parse_cmd+0x218>
 2de:	d0843783          	ld	a5,-760(s0)
 2e2:	0789                	addi	a5,a5,2
 2e4:	0007c783          	lbu	a5,0(a5)
 2e8:	873e                	mv	a4,a5
 2ea:	07400793          	li	a5,116
 2ee:	0ef71e63          	bne	a4,a5,3ea <parse_cmd+0x218>
 2f2:	d0843783          	ld	a5,-760(s0)
 2f6:	078d                	addi	a5,a5,3
 2f8:	853e                	mv	a0,a5
 2fa:	d8bff0ef          	jal	ra,84 <get_param>
 2fe:	f6a43423          	sd	a0,-152(s0)
 302:	4585                	li	a1,1
 304:	f6843503          	ld	a0,-152(s0)
 308:	46e010ef          	jal	ra,1776 <open>
 30c:	87aa                	mv	a5,a0
 30e:	f6f42223          	sw	a5,-156(s0)
 312:	f6442783          	lw	a5,-156(s0)
 316:	0007871b          	sext.w	a4,a5
 31a:	57fd                	li	a5,-1
 31c:	00f71b63          	bne	a4,a5,332 <parse_cmd+0x160>
 320:	f6843583          	ld	a1,-152(s0)
 324:	00001517          	auipc	a0,0x1
 328:	50c50513          	addi	a0,a0,1292 # 1830 <lseek+0x58>
 32c:	1da010ef          	jal	ra,1506 <printf>
 330:	a951                	j	7c4 <parse_cmd+0x5f2>
 332:	d1840713          	addi	a4,s0,-744
 336:	f6442783          	lw	a5,-156(s0)
 33a:	1fd00613          	li	a2,509
 33e:	85ba                	mv	a1,a4
 340:	853e                	mv	a0,a5
 342:	3a4010ef          	jal	ra,16e6 <read>
 346:	87aa                	mv	a5,a0
 348:	f6f42023          	sw	a5,-160(s0)
 34c:	f6042783          	lw	a5,-160(s0)
 350:	2781                	sext.w	a5,a5
 352:	ef99                	bnez	a5,370 <parse_cmd+0x19e>
 354:	f8f44783          	lbu	a5,-113(s0)
 358:	0ff7f713          	zext.b	a4,a5
 35c:	47a9                	li	a5,10
 35e:	06f70f63          	beq	a4,a5,3dc <parse_cmd+0x20a>
 362:	00001517          	auipc	a0,0x1
 366:	4e650513          	addi	a0,a0,1254 # 1848 <lseek+0x70>
 36a:	19c010ef          	jal	ra,1506 <printf>
 36e:	a0bd                	j	3dc <parse_cmd+0x20a>
 370:	f8042423          	sw	zero,-120(s0)
 374:	a891                	j	3c8 <parse_cmd+0x1f6>
 376:	f8842783          	lw	a5,-120(s0)
 37a:	f9078793          	addi	a5,a5,-112
 37e:	97a2                	add	a5,a5,s0
 380:	d887c783          	lbu	a5,-632(a5)
 384:	eb91                	bnez	a5,398 <parse_cmd+0x1c6>
 386:	4605                	li	a2,1
 388:	00001597          	auipc	a1,0x1
 38c:	4c858593          	addi	a1,a1,1224 # 1850 <lseek+0x78>
 390:	4505                	li	a0,1
 392:	276010ef          	jal	ra,1608 <write>
 396:	a819                	j	3ac <parse_cmd+0x1da>
 398:	d1840713          	addi	a4,s0,-744
 39c:	f8842783          	lw	a5,-120(s0)
 3a0:	97ba                	add	a5,a5,a4
 3a2:	4605                	li	a2,1
 3a4:	85be                	mv	a1,a5
 3a6:	4505                	li	a0,1
 3a8:	260010ef          	jal	ra,1608 <write>
 3ac:	f8842783          	lw	a5,-120(s0)
 3b0:	f9078793          	addi	a5,a5,-112
 3b4:	97a2                	add	a5,a5,s0
 3b6:	d887c783          	lbu	a5,-632(a5)
 3ba:	f8f407a3          	sb	a5,-113(s0)
 3be:	f8842783          	lw	a5,-120(s0)
 3c2:	2785                	addiw	a5,a5,1
 3c4:	f8f42423          	sw	a5,-120(s0)
 3c8:	f8842783          	lw	a5,-120(s0)
 3cc:	873e                	mv	a4,a5
 3ce:	f6042783          	lw	a5,-160(s0)
 3d2:	2701                	sext.w	a4,a4
 3d4:	2781                	sext.w	a5,a5
 3d6:	faf740e3          	blt	a4,a5,376 <parse_cmd+0x1a4>
 3da:	bfa1                	j	332 <parse_cmd+0x160>
 3dc:	0001                	nop
 3de:	f6442783          	lw	a5,-156(s0)
 3e2:	853e                	mv	a0,a5
 3e4:	3c2010ef          	jal	ra,17a6 <close>
 3e8:	aef1                	j	7c4 <parse_cmd+0x5f2>
 3ea:	d0843783          	ld	a5,-760(s0)
 3ee:	0007c783          	lbu	a5,0(a5)
 3f2:	873e                	mv	a4,a5
 3f4:	06500793          	li	a5,101
 3f8:	3af71e63          	bne	a4,a5,7b4 <parse_cmd+0x5e2>
 3fc:	d0843783          	ld	a5,-760(s0)
 400:	0785                	addi	a5,a5,1
 402:	0007c783          	lbu	a5,0(a5)
 406:	873e                	mv	a4,a5
 408:	06400793          	li	a5,100
 40c:	3af71463          	bne	a4,a5,7b4 <parse_cmd+0x5e2>
 410:	d0843783          	ld	a5,-760(s0)
 414:	0789                	addi	a5,a5,2
 416:	0007c783          	lbu	a5,0(a5)
 41a:	873e                	mv	a4,a5
 41c:	06900793          	li	a5,105
 420:	38f71a63          	bne	a4,a5,7b4 <parse_cmd+0x5e2>
 424:	d0843783          	ld	a5,-760(s0)
 428:	078d                	addi	a5,a5,3
 42a:	0007c783          	lbu	a5,0(a5)
 42e:	873e                	mv	a4,a5
 430:	07400793          	li	a5,116
 434:	38f71063          	bne	a4,a5,7b4 <parse_cmd+0x5e2>
 438:	878a                	mv	a5,sp
 43a:	84be                	mv	s1,a5
 43c:	d0843783          	ld	a5,-760(s0)
 440:	0791                	addi	a5,a5,4
 442:	d0f43423          	sd	a5,-760(s0)
 446:	a031                	j	452 <parse_cmd+0x280>
 448:	d0843783          	ld	a5,-760(s0)
 44c:	0785                	addi	a5,a5,1
 44e:	d0f43423          	sd	a5,-760(s0)
 452:	d0843783          	ld	a5,-760(s0)
 456:	0007c783          	lbu	a5,0(a5)
 45a:	873e                	mv	a4,a5
 45c:	02000793          	li	a5,32
 460:	00f71763          	bne	a4,a5,46e <parse_cmd+0x29c>
 464:	d0843783          	ld	a5,-760(s0)
 468:	0007c783          	lbu	a5,0(a5)
 46c:	fff1                	bnez	a5,448 <parse_cmd+0x276>
 46e:	d0843503          	ld	a0,-760(s0)
 472:	c13ff0ef          	jal	ra,84 <get_param>
 476:	f4a43c23          	sd	a0,-168(s0)
 47a:	f5843503          	ld	a0,-168(s0)
 47e:	152010ef          	jal	ra,15d0 <strlen>
 482:	87aa                	mv	a5,a0
 484:	f4f42a23          	sw	a5,-172(s0)
 488:	f5442783          	lw	a5,-172(s0)
 48c:	2785                	addiw	a5,a5,1
 48e:	2781                	sext.w	a5,a5
 490:	873e                	mv	a4,a5
 492:	177d                	addi	a4,a4,-1
 494:	f4e43423          	sd	a4,-184(s0)
 498:	873e                	mv	a4,a5
 49a:	cee43823          	sd	a4,-784(s0)
 49e:	ce043c23          	sd	zero,-776(s0)
 4a2:	cf043703          	ld	a4,-784(s0)
 4a6:	9375                	srli	a4,a4,0x3d
 4a8:	cf843683          	ld	a3,-776(s0)
 4ac:	068e                	slli	a3,a3,0x3
 4ae:	c8d43c23          	sd	a3,-872(s0)
 4b2:	c9843683          	ld	a3,-872(s0)
 4b6:	8f55                	or	a4,a4,a3
 4b8:	c8e43c23          	sd	a4,-872(s0)
 4bc:	cf043703          	ld	a4,-784(s0)
 4c0:	070e                	slli	a4,a4,0x3
 4c2:	c8e43823          	sd	a4,-880(s0)
 4c6:	873e                	mv	a4,a5
 4c8:	cee43023          	sd	a4,-800(s0)
 4cc:	ce043423          	sd	zero,-792(s0)
 4d0:	ce043703          	ld	a4,-800(s0)
 4d4:	9375                	srli	a4,a4,0x3d
 4d6:	ce843683          	ld	a3,-792(s0)
 4da:	00369d93          	slli	s11,a3,0x3
 4de:	01b76db3          	or	s11,a4,s11
 4e2:	ce043703          	ld	a4,-800(s0)
 4e6:	00371d13          	slli	s10,a4,0x3
 4ea:	07bd                	addi	a5,a5,15
 4ec:	8391                	srli	a5,a5,0x4
 4ee:	0792                	slli	a5,a5,0x4
 4f0:	40f10133          	sub	sp,sp,a5
 4f4:	878a                	mv	a5,sp
 4f6:	87be                	mv	a5,a5
 4f8:	f4f43023          	sd	a5,-192(s0)
 4fc:	f8042223          	sw	zero,-124(s0)
 500:	a025                	j	528 <parse_cmd+0x356>
 502:	f8442783          	lw	a5,-124(s0)
 506:	f5843703          	ld	a4,-168(s0)
 50a:	97ba                	add	a5,a5,a4
 50c:	0007c703          	lbu	a4,0(a5)
 510:	f4043683          	ld	a3,-192(s0)
 514:	f8442783          	lw	a5,-124(s0)
 518:	97b6                	add	a5,a5,a3
 51a:	00e78023          	sb	a4,0(a5)
 51e:	f8442783          	lw	a5,-124(s0)
 522:	2785                	addiw	a5,a5,1
 524:	f8f42223          	sw	a5,-124(s0)
 528:	f8442783          	lw	a5,-124(s0)
 52c:	873e                	mv	a4,a5
 52e:	f5442783          	lw	a5,-172(s0)
 532:	2701                	sext.w	a4,a4
 534:	2781                	sext.w	a5,a5
 536:	fcf746e3          	blt	a4,a5,502 <parse_cmd+0x330>
 53a:	f4043703          	ld	a4,-192(s0)
 53e:	f5442783          	lw	a5,-172(s0)
 542:	97ba                	add	a5,a5,a4
 544:	00078023          	sb	zero,0(a5)
 548:	f5442783          	lw	a5,-172(s0)
 54c:	d0843703          	ld	a4,-760(s0)
 550:	97ba                	add	a5,a5,a4
 552:	d0f43423          	sd	a5,-760(s0)
 556:	a031                	j	562 <parse_cmd+0x390>
 558:	d0843783          	ld	a5,-760(s0)
 55c:	0785                	addi	a5,a5,1
 55e:	d0f43423          	sd	a5,-760(s0)
 562:	d0843783          	ld	a5,-760(s0)
 566:	0007c783          	lbu	a5,0(a5)
 56a:	873e                	mv	a4,a5
 56c:	02000793          	li	a5,32
 570:	00f71763          	bne	a4,a5,57e <parse_cmd+0x3ac>
 574:	d0843783          	ld	a5,-760(s0)
 578:	0007c783          	lbu	a5,0(a5)
 57c:	fff1                	bnez	a5,558 <parse_cmd+0x386>
 57e:	d0843503          	ld	a0,-760(s0)
 582:	b03ff0ef          	jal	ra,84 <get_param>
 586:	f4a43c23          	sd	a0,-168(s0)
 58a:	f5843503          	ld	a0,-168(s0)
 58e:	042010ef          	jal	ra,15d0 <strlen>
 592:	87aa                	mv	a5,a0
 594:	f4f42a23          	sw	a5,-172(s0)
 598:	f5442783          	lw	a5,-172(s0)
 59c:	2785                	addiw	a5,a5,1
 59e:	2781                	sext.w	a5,a5
 5a0:	873e                	mv	a4,a5
 5a2:	177d                	addi	a4,a4,-1
 5a4:	f2e43c23          	sd	a4,-200(s0)
 5a8:	873e                	mv	a4,a5
 5aa:	cce43823          	sd	a4,-816(s0)
 5ae:	cc043c23          	sd	zero,-808(s0)
 5b2:	cd043703          	ld	a4,-816(s0)
 5b6:	9375                	srli	a4,a4,0x3d
 5b8:	cd843683          	ld	a3,-808(s0)
 5bc:	00369c93          	slli	s9,a3,0x3
 5c0:	01976cb3          	or	s9,a4,s9
 5c4:	cd043703          	ld	a4,-816(s0)
 5c8:	00371c13          	slli	s8,a4,0x3
 5cc:	873e                	mv	a4,a5
 5ce:	cce43023          	sd	a4,-832(s0)
 5d2:	cc043423          	sd	zero,-824(s0)
 5d6:	cc043703          	ld	a4,-832(s0)
 5da:	9375                	srli	a4,a4,0x3d
 5dc:	cc843683          	ld	a3,-824(s0)
 5e0:	00369b93          	slli	s7,a3,0x3
 5e4:	01776bb3          	or	s7,a4,s7
 5e8:	cc043703          	ld	a4,-832(s0)
 5ec:	00371b13          	slli	s6,a4,0x3
 5f0:	07bd                	addi	a5,a5,15
 5f2:	8391                	srli	a5,a5,0x4
 5f4:	0792                	slli	a5,a5,0x4
 5f6:	40f10133          	sub	sp,sp,a5
 5fa:	878a                	mv	a5,sp
 5fc:	87be                	mv	a5,a5
 5fe:	f2f43823          	sd	a5,-208(s0)
 602:	f8042023          	sw	zero,-128(s0)
 606:	a025                	j	62e <parse_cmd+0x45c>
 608:	f8042783          	lw	a5,-128(s0)
 60c:	f5843703          	ld	a4,-168(s0)
 610:	97ba                	add	a5,a5,a4
 612:	0007c703          	lbu	a4,0(a5)
 616:	f3043683          	ld	a3,-208(s0)
 61a:	f8042783          	lw	a5,-128(s0)
 61e:	97b6                	add	a5,a5,a3
 620:	00e78023          	sb	a4,0(a5)
 624:	f8042783          	lw	a5,-128(s0)
 628:	2785                	addiw	a5,a5,1
 62a:	f8f42023          	sw	a5,-128(s0)
 62e:	f8042783          	lw	a5,-128(s0)
 632:	873e                	mv	a4,a5
 634:	f5442783          	lw	a5,-172(s0)
 638:	2701                	sext.w	a4,a4
 63a:	2781                	sext.w	a5,a5
 63c:	fcf746e3          	blt	a4,a5,608 <parse_cmd+0x436>
 640:	f3043703          	ld	a4,-208(s0)
 644:	f5442783          	lw	a5,-172(s0)
 648:	97ba                	add	a5,a5,a4
 64a:	00078023          	sb	zero,0(a5)
 64e:	f5442783          	lw	a5,-172(s0)
 652:	d0843703          	ld	a4,-760(s0)
 656:	97ba                	add	a5,a5,a4
 658:	d0f43423          	sd	a5,-760(s0)
 65c:	a031                	j	668 <parse_cmd+0x496>
 65e:	d0843783          	ld	a5,-760(s0)
 662:	0785                	addi	a5,a5,1
 664:	d0f43423          	sd	a5,-760(s0)
 668:	d0843783          	ld	a5,-760(s0)
 66c:	0007c783          	lbu	a5,0(a5)
 670:	873e                	mv	a4,a5
 672:	02000793          	li	a5,32
 676:	00f71763          	bne	a4,a5,684 <parse_cmd+0x4b2>
 67a:	d0843783          	ld	a5,-760(s0)
 67e:	0007c783          	lbu	a5,0(a5)
 682:	fff1                	bnez	a5,65e <parse_cmd+0x48c>
 684:	d0843503          	ld	a0,-760(s0)
 688:	a93ff0ef          	jal	ra,11a <get_string>
 68c:	f4a43c23          	sd	a0,-168(s0)
 690:	f5843503          	ld	a0,-168(s0)
 694:	73d000ef          	jal	ra,15d0 <strlen>
 698:	87aa                	mv	a5,a0
 69a:	f4f42a23          	sw	a5,-172(s0)
 69e:	f5442783          	lw	a5,-172(s0)
 6a2:	2785                	addiw	a5,a5,1
 6a4:	2781                	sext.w	a5,a5
 6a6:	873e                	mv	a4,a5
 6a8:	177d                	addi	a4,a4,-1
 6aa:	f2e43423          	sd	a4,-216(s0)
 6ae:	873e                	mv	a4,a5
 6b0:	cae43823          	sd	a4,-848(s0)
 6b4:	ca043c23          	sd	zero,-840(s0)
 6b8:	cb043703          	ld	a4,-848(s0)
 6bc:	9375                	srli	a4,a4,0x3d
 6be:	cb843683          	ld	a3,-840(s0)
 6c2:	00369a93          	slli	s5,a3,0x3
 6c6:	01576ab3          	or	s5,a4,s5
 6ca:	cb043703          	ld	a4,-848(s0)
 6ce:	00371a13          	slli	s4,a4,0x3
 6d2:	873e                	mv	a4,a5
 6d4:	cae43023          	sd	a4,-864(s0)
 6d8:	ca043423          	sd	zero,-856(s0)
 6dc:	ca043703          	ld	a4,-864(s0)
 6e0:	9375                	srli	a4,a4,0x3d
 6e2:	ca843683          	ld	a3,-856(s0)
 6e6:	00369993          	slli	s3,a3,0x3
 6ea:	013769b3          	or	s3,a4,s3
 6ee:	ca043703          	ld	a4,-864(s0)
 6f2:	00371913          	slli	s2,a4,0x3
 6f6:	07bd                	addi	a5,a5,15
 6f8:	8391                	srli	a5,a5,0x4
 6fa:	0792                	slli	a5,a5,0x4
 6fc:	40f10133          	sub	sp,sp,a5
 700:	878a                	mv	a5,sp
 702:	87be                	mv	a5,a5
 704:	f2f43023          	sd	a5,-224(s0)
 708:	f6042e23          	sw	zero,-132(s0)
 70c:	a025                	j	734 <parse_cmd+0x562>
 70e:	f7c42783          	lw	a5,-132(s0)
 712:	f5843703          	ld	a4,-168(s0)
 716:	97ba                	add	a5,a5,a4
 718:	0007c703          	lbu	a4,0(a5)
 71c:	f2043683          	ld	a3,-224(s0)
 720:	f7c42783          	lw	a5,-132(s0)
 724:	97b6                	add	a5,a5,a3
 726:	00e78023          	sb	a4,0(a5)
 72a:	f7c42783          	lw	a5,-132(s0)
 72e:	2785                	addiw	a5,a5,1
 730:	f6f42e23          	sw	a5,-132(s0)
 734:	f7c42783          	lw	a5,-132(s0)
 738:	873e                	mv	a4,a5
 73a:	f5442783          	lw	a5,-172(s0)
 73e:	2701                	sext.w	a4,a4
 740:	2781                	sext.w	a5,a5
 742:	fcf746e3          	blt	a4,a5,70e <parse_cmd+0x53c>
 746:	f2043703          	ld	a4,-224(s0)
 74a:	f5442783          	lw	a5,-172(s0)
 74e:	97ba                	add	a5,a5,a4
 750:	00078023          	sb	zero,0(a5)
 754:	f5442783          	lw	a5,-172(s0)
 758:	d0843703          	ld	a4,-760(s0)
 75c:	97ba                	add	a5,a5,a4
 75e:	d0f43423          	sd	a5,-760(s0)
 762:	f3043503          	ld	a0,-208(s0)
 766:	89fff0ef          	jal	ra,4 <atoi>
 76a:	87aa                	mv	a5,a0
 76c:	f0f42e23          	sw	a5,-228(s0)
 770:	458d                	li	a1,3
 772:	f4043503          	ld	a0,-192(s0)
 776:	000010ef          	jal	ra,1776 <open>
 77a:	87aa                	mv	a5,a0
 77c:	f0f42c23          	sw	a5,-232(s0)
 780:	f1c42703          	lw	a4,-228(s0)
 784:	f1842783          	lw	a5,-232(s0)
 788:	4601                	li	a2,0
 78a:	85ba                	mv	a1,a4
 78c:	853e                	mv	a0,a5
 78e:	04a010ef          	jal	ra,17d8 <lseek>
 792:	f5442703          	lw	a4,-172(s0)
 796:	f1842783          	lw	a5,-232(s0)
 79a:	863a                	mv	a2,a4
 79c:	f2043583          	ld	a1,-224(s0)
 7a0:	853e                	mv	a0,a5
 7a2:	667000ef          	jal	ra,1608 <write>
 7a6:	f1842783          	lw	a5,-232(s0)
 7aa:	853e                	mv	a0,a5
 7ac:	7fb000ef          	jal	ra,17a6 <close>
 7b0:	8126                	mv	sp,s1
 7b2:	a809                	j	7c4 <parse_cmd+0x5f2>
 7b4:	d0843583          	ld	a1,-760(s0)
 7b8:	00001517          	auipc	a0,0x1
 7bc:	0a050513          	addi	a0,a0,160 # 1858 <lseek+0x80>
 7c0:	547000ef          	jal	ra,1506 <printf>
 7c4:	c9040113          	addi	sp,s0,-880
 7c8:	36813083          	ld	ra,872(sp)
 7cc:	36013403          	ld	s0,864(sp)
 7d0:	35813483          	ld	s1,856(sp)
 7d4:	35013903          	ld	s2,848(sp)
 7d8:	34813983          	ld	s3,840(sp)
 7dc:	34013a03          	ld	s4,832(sp)
 7e0:	33813a83          	ld	s5,824(sp)
 7e4:	33013b03          	ld	s6,816(sp)
 7e8:	32813b83          	ld	s7,808(sp)
 7ec:	32013c03          	ld	s8,800(sp)
 7f0:	31813c83          	ld	s9,792(sp)
 7f4:	31013d03          	ld	s10,784(sp)
 7f8:	30813d83          	ld	s11,776(sp)
 7fc:	37010113          	addi	sp,sp,880
 800:	8082                	ret

Disassembly of section .text.main:

0000000000000802 <main>:
 802:	7135                	addi	sp,sp,-160
 804:	ed06                	sd	ra,152(sp)
 806:	e922                	sd	s0,144(sp)
 808:	1100                	addi	s0,sp,160
 80a:	463d                	li	a2,15
 80c:	00001597          	auipc	a1,0x1
 810:	06458593          	addi	a1,a1,100 # 1870 <lseek+0x98>
 814:	4505                	li	a0,1
 816:	5f3000ef          	jal	ra,1608 <write>
 81a:	463d                	li	a2,15
 81c:	00001597          	auipc	a1,0x1
 820:	06458593          	addi	a1,a1,100 # 1880 <lseek+0xa8>
 824:	4509                	li	a0,2
 826:	5e3000ef          	jal	ra,1608 <write>
 82a:	fe042623          	sw	zero,-20(s0)
 82e:	00001517          	auipc	a0,0x1
 832:	06250513          	addi	a0,a0,98 # 1890 <lseek+0xb8>
 836:	4d1000ef          	jal	ra,1506 <printf>
 83a:	fe840793          	addi	a5,s0,-24
 83e:	4605                	li	a2,1
 840:	85be                	mv	a1,a5
 842:	4501                	li	a0,0
 844:	6a3000ef          	jal	ra,16e6 <read>
 848:	fe844783          	lbu	a5,-24(s0)
 84c:	873e                	mv	a4,a5
 84e:	47b5                	li	a5,13
 850:	00f71b63          	bne	a4,a5,866 <main+0x64>
 854:	4605                	li	a2,1
 856:	00001597          	auipc	a1,0x1
 85a:	fd258593          	addi	a1,a1,-46 # 1828 <lseek+0x50>
 85e:	4505                	li	a0,1
 860:	5a9000ef          	jal	ra,1608 <write>
 864:	a81d                	j	89a <main+0x98>
 866:	fe844783          	lbu	a5,-24(s0)
 86a:	873e                	mv	a4,a5
 86c:	07f00793          	li	a5,127
 870:	02f71563          	bne	a4,a5,89a <main+0x98>
 874:	fec42783          	lw	a5,-20(s0)
 878:	2781                	sext.w	a5,a5
 87a:	08f05163          	blez	a5,8fc <main+0xfa>
 87e:	460d                	li	a2,3
 880:	00001597          	auipc	a1,0x1
 884:	02858593          	addi	a1,a1,40 # 18a8 <lseek+0xd0>
 888:	4505                	li	a0,1
 88a:	57f000ef          	jal	ra,1608 <write>
 88e:	fec42783          	lw	a5,-20(s0)
 892:	37fd                	addiw	a5,a5,-1
 894:	fef42623          	sw	a5,-20(s0)
 898:	a095                	j	8fc <main+0xfa>
 89a:	fe840793          	addi	a5,s0,-24
 89e:	4605                	li	a2,1
 8a0:	85be                	mv	a1,a5
 8a2:	4505                	li	a0,1
 8a4:	565000ef          	jal	ra,1608 <write>
 8a8:	fe844783          	lbu	a5,-24(s0)
 8ac:	873e                	mv	a4,a5
 8ae:	47b5                	li	a5,13
 8b0:	02f71963          	bne	a4,a5,8e2 <main+0xe0>
 8b4:	fec42783          	lw	a5,-20(s0)
 8b8:	17c1                	addi	a5,a5,-16
 8ba:	97a2                	add	a5,a5,s0
 8bc:	f6078c23          	sb	zero,-136(a5)
 8c0:	fec42703          	lw	a4,-20(s0)
 8c4:	f6840793          	addi	a5,s0,-152
 8c8:	85ba                	mv	a1,a4
 8ca:	853e                	mv	a0,a5
 8cc:	907ff0ef          	jal	ra,1d2 <parse_cmd>
 8d0:	fe042623          	sw	zero,-20(s0)
 8d4:	00001517          	auipc	a0,0x1
 8d8:	fbc50513          	addi	a0,a0,-68 # 1890 <lseek+0xb8>
 8dc:	42b000ef          	jal	ra,1506 <printf>
 8e0:	bfa9                	j	83a <main+0x38>
 8e2:	fec42783          	lw	a5,-20(s0)
 8e6:	0017871b          	addiw	a4,a5,1
 8ea:	fee42623          	sw	a4,-20(s0)
 8ee:	fe844703          	lbu	a4,-24(s0)
 8f2:	17c1                	addi	a5,a5,-16
 8f4:	97a2                	add	a5,a5,s0
 8f6:	f6e78c23          	sb	a4,-136(a5)
 8fa:	b781                	j	83a <main+0x38>
 8fc:	0001                	nop
 8fe:	bf35                	j	83a <main+0x38>

Disassembly of section .text.putc:

0000000000000900 <putc>:
 900:	1101                	addi	sp,sp,-32
 902:	ec22                	sd	s0,24(sp)
 904:	1000                	addi	s0,sp,32
 906:	87aa                	mv	a5,a0
 908:	fef42623          	sw	a5,-20(s0)
 90c:	00002797          	auipc	a5,0x2
 910:	ff478793          	addi	a5,a5,-12 # 2900 <tail>
 914:	439c                	lw	a5,0(a5)
 916:	0017871b          	addiw	a4,a5,1
 91a:	0007069b          	sext.w	a3,a4
 91e:	00002717          	auipc	a4,0x2
 922:	fe270713          	addi	a4,a4,-30 # 2900 <tail>
 926:	c314                	sw	a3,0(a4)
 928:	fec42703          	lw	a4,-20(s0)
 92c:	0ff77713          	zext.b	a4,a4
 930:	00002697          	auipc	a3,0x2
 934:	fd868693          	addi	a3,a3,-40 # 2908 <buffer>
 938:	97b6                	add	a5,a5,a3
 93a:	00e78023          	sb	a4,0(a5)
 93e:	fec42783          	lw	a5,-20(s0)
 942:	0ff7f793          	zext.b	a5,a5
 946:	2781                	sext.w	a5,a5
 948:	853e                	mv	a0,a5
 94a:	6462                	ld	s0,24(sp)
 94c:	6105                	addi	sp,sp,32
 94e:	8082                	ret

Disassembly of section .text.isspace:

0000000000000950 <isspace>:
 950:	1101                	addi	sp,sp,-32
 952:	ec22                	sd	s0,24(sp)
 954:	1000                	addi	s0,sp,32
 956:	87aa                	mv	a5,a0
 958:	fef42623          	sw	a5,-20(s0)
 95c:	fec42783          	lw	a5,-20(s0)
 960:	0007871b          	sext.w	a4,a5
 964:	02000793          	li	a5,32
 968:	02f70063          	beq	a4,a5,988 <isspace+0x38>
 96c:	fec42783          	lw	a5,-20(s0)
 970:	0007871b          	sext.w	a4,a5
 974:	47a1                	li	a5,8
 976:	00e7db63          	bge	a5,a4,98c <isspace+0x3c>
 97a:	fec42783          	lw	a5,-20(s0)
 97e:	0007871b          	sext.w	a4,a5
 982:	47b5                	li	a5,13
 984:	00e7c463          	blt	a5,a4,98c <isspace+0x3c>
 988:	4785                	li	a5,1
 98a:	a011                	j	98e <isspace+0x3e>
 98c:	4781                	li	a5,0
 98e:	853e                	mv	a0,a5
 990:	6462                	ld	s0,24(sp)
 992:	6105                	addi	sp,sp,32
 994:	8082                	ret

Disassembly of section .text.strtol:

0000000000000996 <strtol>:
 996:	715d                	addi	sp,sp,-80
 998:	e486                	sd	ra,72(sp)
 99a:	e0a2                	sd	s0,64(sp)
 99c:	0880                	addi	s0,sp,80
 99e:	fca43423          	sd	a0,-56(s0)
 9a2:	fcb43023          	sd	a1,-64(s0)
 9a6:	87b2                	mv	a5,a2
 9a8:	faf42e23          	sw	a5,-68(s0)
 9ac:	fe043423          	sd	zero,-24(s0)
 9b0:	fe0403a3          	sb	zero,-25(s0)
 9b4:	fc843783          	ld	a5,-56(s0)
 9b8:	fcf43c23          	sd	a5,-40(s0)
 9bc:	a031                	j	9c8 <strtol+0x32>
 9be:	fd843783          	ld	a5,-40(s0)
 9c2:	0785                	addi	a5,a5,1
 9c4:	fcf43c23          	sd	a5,-40(s0)
 9c8:	fd843783          	ld	a5,-40(s0)
 9cc:	0007c783          	lbu	a5,0(a5)
 9d0:	2781                	sext.w	a5,a5
 9d2:	853e                	mv	a0,a5
 9d4:	f7dff0ef          	jal	ra,950 <isspace>
 9d8:	87aa                	mv	a5,a0
 9da:	f3f5                	bnez	a5,9be <strtol+0x28>
 9dc:	fd843783          	ld	a5,-40(s0)
 9e0:	0007c783          	lbu	a5,0(a5)
 9e4:	873e                	mv	a4,a5
 9e6:	02d00793          	li	a5,45
 9ea:	00f71b63          	bne	a4,a5,a00 <strtol+0x6a>
 9ee:	4785                	li	a5,1
 9f0:	fef403a3          	sb	a5,-25(s0)
 9f4:	fd843783          	ld	a5,-40(s0)
 9f8:	0785                	addi	a5,a5,1
 9fa:	fcf43c23          	sd	a5,-40(s0)
 9fe:	a839                	j	a1c <strtol+0x86>
 a00:	fd843783          	ld	a5,-40(s0)
 a04:	0007c783          	lbu	a5,0(a5)
 a08:	873e                	mv	a4,a5
 a0a:	02b00793          	li	a5,43
 a0e:	00f71763          	bne	a4,a5,a1c <strtol+0x86>
 a12:	fd843783          	ld	a5,-40(s0)
 a16:	0785                	addi	a5,a5,1
 a18:	fcf43c23          	sd	a5,-40(s0)
 a1c:	fbc42783          	lw	a5,-68(s0)
 a20:	2781                	sext.w	a5,a5
 a22:	e3ad                	bnez	a5,a84 <strtol+0xee>
 a24:	fd843783          	ld	a5,-40(s0)
 a28:	0007c783          	lbu	a5,0(a5)
 a2c:	873e                	mv	a4,a5
 a2e:	03000793          	li	a5,48
 a32:	04f71663          	bne	a4,a5,a7e <strtol+0xe8>
 a36:	fd843783          	ld	a5,-40(s0)
 a3a:	0785                	addi	a5,a5,1
 a3c:	fcf43c23          	sd	a5,-40(s0)
 a40:	fd843783          	ld	a5,-40(s0)
 a44:	0007c783          	lbu	a5,0(a5)
 a48:	873e                	mv	a4,a5
 a4a:	07800793          	li	a5,120
 a4e:	00f70b63          	beq	a4,a5,a64 <strtol+0xce>
 a52:	fd843783          	ld	a5,-40(s0)
 a56:	0007c783          	lbu	a5,0(a5)
 a5a:	873e                	mv	a4,a5
 a5c:	05800793          	li	a5,88
 a60:	00f71b63          	bne	a4,a5,a76 <strtol+0xe0>
 a64:	47c1                	li	a5,16
 a66:	faf42e23          	sw	a5,-68(s0)
 a6a:	fd843783          	ld	a5,-40(s0)
 a6e:	0785                	addi	a5,a5,1
 a70:	fcf43c23          	sd	a5,-40(s0)
 a74:	a801                	j	a84 <strtol+0xee>
 a76:	47a1                	li	a5,8
 a78:	faf42e23          	sw	a5,-68(s0)
 a7c:	a021                	j	a84 <strtol+0xee>
 a7e:	47a9                	li	a5,10
 a80:	faf42e23          	sw	a5,-68(s0)
 a84:	fd843783          	ld	a5,-40(s0)
 a88:	0007c783          	lbu	a5,0(a5)
 a8c:	873e                	mv	a4,a5
 a8e:	02f00793          	li	a5,47
 a92:	02e7f563          	bgeu	a5,a4,abc <strtol+0x126>
 a96:	fd843783          	ld	a5,-40(s0)
 a9a:	0007c783          	lbu	a5,0(a5)
 a9e:	873e                	mv	a4,a5
 aa0:	03900793          	li	a5,57
 aa4:	00e7ec63          	bltu	a5,a4,abc <strtol+0x126>
 aa8:	fd843783          	ld	a5,-40(s0)
 aac:	0007c783          	lbu	a5,0(a5)
 ab0:	2781                	sext.w	a5,a5
 ab2:	fd07879b          	addiw	a5,a5,-48
 ab6:	fcf42a23          	sw	a5,-44(s0)
 aba:	a885                	j	b2a <strtol+0x194>
 abc:	fd843783          	ld	a5,-40(s0)
 ac0:	0007c783          	lbu	a5,0(a5)
 ac4:	873e                	mv	a4,a5
 ac6:	06000793          	li	a5,96
 aca:	02e7f563          	bgeu	a5,a4,af4 <strtol+0x15e>
 ace:	fd843783          	ld	a5,-40(s0)
 ad2:	0007c783          	lbu	a5,0(a5)
 ad6:	873e                	mv	a4,a5
 ad8:	07a00793          	li	a5,122
 adc:	00e7ec63          	bltu	a5,a4,af4 <strtol+0x15e>
 ae0:	fd843783          	ld	a5,-40(s0)
 ae4:	0007c783          	lbu	a5,0(a5)
 ae8:	2781                	sext.w	a5,a5
 aea:	fa97879b          	addiw	a5,a5,-87
 aee:	fcf42a23          	sw	a5,-44(s0)
 af2:	a825                	j	b2a <strtol+0x194>
 af4:	fd843783          	ld	a5,-40(s0)
 af8:	0007c783          	lbu	a5,0(a5)
 afc:	873e                	mv	a4,a5
 afe:	04000793          	li	a5,64
 b02:	04e7ff63          	bgeu	a5,a4,b60 <strtol+0x1ca>
 b06:	fd843783          	ld	a5,-40(s0)
 b0a:	0007c783          	lbu	a5,0(a5)
 b0e:	873e                	mv	a4,a5
 b10:	05a00793          	li	a5,90
 b14:	04e7e663          	bltu	a5,a4,b60 <strtol+0x1ca>
 b18:	fd843783          	ld	a5,-40(s0)
 b1c:	0007c783          	lbu	a5,0(a5)
 b20:	2781                	sext.w	a5,a5
 b22:	fc97879b          	addiw	a5,a5,-55
 b26:	fcf42a23          	sw	a5,-44(s0)
 b2a:	fd442783          	lw	a5,-44(s0)
 b2e:	873e                	mv	a4,a5
 b30:	fbc42783          	lw	a5,-68(s0)
 b34:	2701                	sext.w	a4,a4
 b36:	2781                	sext.w	a5,a5
 b38:	02f75363          	bge	a4,a5,b5e <strtol+0x1c8>
 b3c:	fbc42703          	lw	a4,-68(s0)
 b40:	fe843783          	ld	a5,-24(s0)
 b44:	02f70733          	mul	a4,a4,a5
 b48:	fd442783          	lw	a5,-44(s0)
 b4c:	97ba                	add	a5,a5,a4
 b4e:	fef43423          	sd	a5,-24(s0)
 b52:	fd843783          	ld	a5,-40(s0)
 b56:	0785                	addi	a5,a5,1
 b58:	fcf43c23          	sd	a5,-40(s0)
 b5c:	b725                	j	a84 <strtol+0xee>
 b5e:	0001                	nop
 b60:	fc043783          	ld	a5,-64(s0)
 b64:	c791                	beqz	a5,b70 <strtol+0x1da>
 b66:	fc043783          	ld	a5,-64(s0)
 b6a:	fd843703          	ld	a4,-40(s0)
 b6e:	e398                	sd	a4,0(a5)
 b70:	fe744783          	lbu	a5,-25(s0)
 b74:	0ff7f793          	zext.b	a5,a5
 b78:	c791                	beqz	a5,b84 <strtol+0x1ee>
 b7a:	fe843783          	ld	a5,-24(s0)
 b7e:	40f007b3          	neg	a5,a5
 b82:	a019                	j	b88 <strtol+0x1f2>
 b84:	fe843783          	ld	a5,-24(s0)
 b88:	853e                	mv	a0,a5
 b8a:	60a6                	ld	ra,72(sp)
 b8c:	6406                	ld	s0,64(sp)
 b8e:	6161                	addi	sp,sp,80
 b90:	8082                	ret

Disassembly of section .text.puts_wo_nl:

0000000000000b92 <puts_wo_nl>:
 b92:	7179                	addi	sp,sp,-48
 b94:	f406                	sd	ra,40(sp)
 b96:	f022                	sd	s0,32(sp)
 b98:	1800                	addi	s0,sp,48
 b9a:	fca43c23          	sd	a0,-40(s0)
 b9e:	fcb43823          	sd	a1,-48(s0)
 ba2:	fd043783          	ld	a5,-48(s0)
 ba6:	e799                	bnez	a5,bb4 <puts_wo_nl+0x22>
 ba8:	00001797          	auipc	a5,0x1
 bac:	d0878793          	addi	a5,a5,-760 # 18b0 <lseek+0xd8>
 bb0:	fcf43823          	sd	a5,-48(s0)
 bb4:	fd043783          	ld	a5,-48(s0)
 bb8:	fef43423          	sd	a5,-24(s0)
 bbc:	a839                	j	bda <puts_wo_nl+0x48>
 bbe:	fe843783          	ld	a5,-24(s0)
 bc2:	00178713          	addi	a4,a5,1
 bc6:	fee43423          	sd	a4,-24(s0)
 bca:	0007c783          	lbu	a5,0(a5)
 bce:	0007871b          	sext.w	a4,a5
 bd2:	fd843783          	ld	a5,-40(s0)
 bd6:	853a                	mv	a0,a4
 bd8:	9782                	jalr	a5
 bda:	fe843783          	ld	a5,-24(s0)
 bde:	0007c783          	lbu	a5,0(a5)
 be2:	fff1                	bnez	a5,bbe <puts_wo_nl+0x2c>
 be4:	fe843703          	ld	a4,-24(s0)
 be8:	fd043783          	ld	a5,-48(s0)
 bec:	40f707b3          	sub	a5,a4,a5
 bf0:	2781                	sext.w	a5,a5
 bf2:	853e                	mv	a0,a5
 bf4:	70a2                	ld	ra,40(sp)
 bf6:	7402                	ld	s0,32(sp)
 bf8:	6145                	addi	sp,sp,48
 bfa:	8082                	ret

Disassembly of section .text.print_dec_int:

0000000000000bfc <print_dec_int>:
 bfc:	7159                	addi	sp,sp,-112
 bfe:	f486                	sd	ra,104(sp)
 c00:	f0a2                	sd	s0,96(sp)
 c02:	1880                	addi	s0,sp,112
 c04:	faa43423          	sd	a0,-88(s0)
 c08:	fab43023          	sd	a1,-96(s0)
 c0c:	87b2                	mv	a5,a2
 c0e:	f8d43823          	sd	a3,-112(s0)
 c12:	f8f40fa3          	sb	a5,-97(s0)
 c16:	f9f44783          	lbu	a5,-97(s0)
 c1a:	0ff7f793          	zext.b	a5,a5
 c1e:	c38d                	beqz	a5,c40 <print_dec_int+0x44>
 c20:	fa043703          	ld	a4,-96(s0)
 c24:	57fd                	li	a5,-1
 c26:	17fe                	slli	a5,a5,0x3f
 c28:	00f71c63          	bne	a4,a5,c40 <print_dec_int+0x44>
 c2c:	00001597          	auipc	a1,0x1
 c30:	c8c58593          	addi	a1,a1,-884 # 18b8 <lseek+0xe0>
 c34:	fa843503          	ld	a0,-88(s0)
 c38:	f5bff0ef          	jal	ra,b92 <puts_wo_nl>
 c3c:	87aa                	mv	a5,a0
 c3e:	a415                	j	e62 <print_dec_int+0x266>
 c40:	f9043783          	ld	a5,-112(s0)
 c44:	47dc                	lw	a5,12(a5)
 c46:	e791                	bnez	a5,c52 <print_dec_int+0x56>
 c48:	fa043783          	ld	a5,-96(s0)
 c4c:	e399                	bnez	a5,c52 <print_dec_int+0x56>
 c4e:	4781                	li	a5,0
 c50:	ac09                	j	e62 <print_dec_int+0x266>
 c52:	fe0407a3          	sb	zero,-17(s0)
 c56:	f9f44783          	lbu	a5,-97(s0)
 c5a:	0ff7f793          	zext.b	a5,a5
 c5e:	cf91                	beqz	a5,c7a <print_dec_int+0x7e>
 c60:	fa043783          	ld	a5,-96(s0)
 c64:	0007db63          	bgez	a5,c7a <print_dec_int+0x7e>
 c68:	4785                	li	a5,1
 c6a:	fef407a3          	sb	a5,-17(s0)
 c6e:	fa043783          	ld	a5,-96(s0)
 c72:	40f007b3          	neg	a5,a5
 c76:	faf43023          	sd	a5,-96(s0)
 c7a:	fe042423          	sw	zero,-24(s0)
 c7e:	f9f44783          	lbu	a5,-97(s0)
 c82:	0ff7f793          	zext.b	a5,a5
 c86:	c395                	beqz	a5,caa <print_dec_int+0xae>
 c88:	fef44783          	lbu	a5,-17(s0)
 c8c:	0ff7f793          	zext.b	a5,a5
 c90:	eb99                	bnez	a5,ca6 <print_dec_int+0xaa>
 c92:	f9043783          	ld	a5,-112(s0)
 c96:	0057c783          	lbu	a5,5(a5)
 c9a:	e791                	bnez	a5,ca6 <print_dec_int+0xaa>
 c9c:	f9043783          	ld	a5,-112(s0)
 ca0:	0047c783          	lbu	a5,4(a5)
 ca4:	c399                	beqz	a5,caa <print_dec_int+0xae>
 ca6:	4785                	li	a5,1
 ca8:	a011                	j	cac <print_dec_int+0xb0>
 caa:	4781                	li	a5,0
 cac:	fcf40ba3          	sb	a5,-41(s0)
 cb0:	fd744783          	lbu	a5,-41(s0)
 cb4:	8b85                	andi	a5,a5,1
 cb6:	fcf40ba3          	sb	a5,-41(s0)
 cba:	fa043703          	ld	a4,-96(s0)
 cbe:	47a9                	li	a5,10
 cc0:	02f777b3          	remu	a5,a4,a5
 cc4:	0ff7f713          	zext.b	a4,a5
 cc8:	fe842783          	lw	a5,-24(s0)
 ccc:	0017869b          	addiw	a3,a5,1
 cd0:	fed42423          	sw	a3,-24(s0)
 cd4:	0307071b          	addiw	a4,a4,48
 cd8:	0ff77713          	zext.b	a4,a4
 cdc:	17c1                	addi	a5,a5,-16
 cde:	97a2                	add	a5,a5,s0
 ce0:	fce78423          	sb	a4,-56(a5)
 ce4:	fa043703          	ld	a4,-96(s0)
 ce8:	47a9                	li	a5,10
 cea:	02f757b3          	divu	a5,a4,a5
 cee:	faf43023          	sd	a5,-96(s0)
 cf2:	fa043783          	ld	a5,-96(s0)
 cf6:	f3f1                	bnez	a5,cba <print_dec_int+0xbe>
 cf8:	f9043783          	ld	a5,-112(s0)
 cfc:	47dc                	lw	a5,12(a5)
 cfe:	873e                	mv	a4,a5
 d00:	57fd                	li	a5,-1
 d02:	00f71d63          	bne	a4,a5,d1c <print_dec_int+0x120>
 d06:	f9043783          	ld	a5,-112(s0)
 d0a:	0037c783          	lbu	a5,3(a5)
 d0e:	c799                	beqz	a5,d1c <print_dec_int+0x120>
 d10:	f9043783          	ld	a5,-112(s0)
 d14:	4798                	lw	a4,8(a5)
 d16:	f9043783          	ld	a5,-112(s0)
 d1a:	c7d8                	sw	a4,12(a5)
 d1c:	fe042223          	sw	zero,-28(s0)
 d20:	f9043783          	ld	a5,-112(s0)
 d24:	4798                	lw	a4,8(a5)
 d26:	fe842783          	lw	a5,-24(s0)
 d2a:	fcf42823          	sw	a5,-48(s0)
 d2e:	f9043783          	ld	a5,-112(s0)
 d32:	47dc                	lw	a5,12(a5)
 d34:	fcf42623          	sw	a5,-52(s0)
 d38:	fd042783          	lw	a5,-48(s0)
 d3c:	85be                	mv	a1,a5
 d3e:	fcc42783          	lw	a5,-52(s0)
 d42:	863e                	mv	a2,a5
 d44:	0006069b          	sext.w	a3,a2
 d48:	0005879b          	sext.w	a5,a1
 d4c:	00f6d363          	bge	a3,a5,d52 <print_dec_int+0x156>
 d50:	862e                	mv	a2,a1
 d52:	0006079b          	sext.w	a5,a2
 d56:	40f707bb          	subw	a5,a4,a5
 d5a:	0007871b          	sext.w	a4,a5
 d5e:	fd744783          	lbu	a5,-41(s0)
 d62:	2781                	sext.w	a5,a5
 d64:	40f707bb          	subw	a5,a4,a5
 d68:	fef42023          	sw	a5,-32(s0)
 d6c:	a005                	j	d8c <print_dec_int+0x190>
 d6e:	fa843783          	ld	a5,-88(s0)
 d72:	02000513          	li	a0,32
 d76:	9782                	jalr	a5
 d78:	fe442783          	lw	a5,-28(s0)
 d7c:	2785                	addiw	a5,a5,1
 d7e:	fef42223          	sw	a5,-28(s0)
 d82:	fe042783          	lw	a5,-32(s0)
 d86:	37fd                	addiw	a5,a5,-1
 d88:	fef42023          	sw	a5,-32(s0)
 d8c:	fe042783          	lw	a5,-32(s0)
 d90:	2781                	sext.w	a5,a5
 d92:	fcf04ee3          	bgtz	a5,d6e <print_dec_int+0x172>
 d96:	fd744783          	lbu	a5,-41(s0)
 d9a:	0ff7f793          	zext.b	a5,a5
 d9e:	cf85                	beqz	a5,dd6 <print_dec_int+0x1da>
 da0:	fef44783          	lbu	a5,-17(s0)
 da4:	0ff7f793          	zext.b	a5,a5
 da8:	c781                	beqz	a5,db0 <print_dec_int+0x1b4>
 daa:	02d00793          	li	a5,45
 dae:	a819                	j	dc4 <print_dec_int+0x1c8>
 db0:	f9043783          	ld	a5,-112(s0)
 db4:	0057c783          	lbu	a5,5(a5)
 db8:	c781                	beqz	a5,dc0 <print_dec_int+0x1c4>
 dba:	02b00793          	li	a5,43
 dbe:	a019                	j	dc4 <print_dec_int+0x1c8>
 dc0:	02000793          	li	a5,32
 dc4:	fa843703          	ld	a4,-88(s0)
 dc8:	853e                	mv	a0,a5
 dca:	9702                	jalr	a4
 dcc:	fe442783          	lw	a5,-28(s0)
 dd0:	2785                	addiw	a5,a5,1
 dd2:	fef42223          	sw	a5,-28(s0)
 dd6:	fe842783          	lw	a5,-24(s0)
 dda:	fcf42e23          	sw	a5,-36(s0)
 dde:	a005                	j	dfe <print_dec_int+0x202>
 de0:	fa843783          	ld	a5,-88(s0)
 de4:	03000513          	li	a0,48
 de8:	9782                	jalr	a5
 dea:	fe442783          	lw	a5,-28(s0)
 dee:	2785                	addiw	a5,a5,1
 df0:	fef42223          	sw	a5,-28(s0)
 df4:	fdc42783          	lw	a5,-36(s0)
 df8:	2785                	addiw	a5,a5,1
 dfa:	fcf42e23          	sw	a5,-36(s0)
 dfe:	f9043783          	ld	a5,-112(s0)
 e02:	47d8                	lw	a4,12(a5)
 e04:	fd744783          	lbu	a5,-41(s0)
 e08:	2781                	sext.w	a5,a5
 e0a:	40f707bb          	subw	a5,a4,a5
 e0e:	0007871b          	sext.w	a4,a5
 e12:	fdc42783          	lw	a5,-36(s0)
 e16:	2781                	sext.w	a5,a5
 e18:	fce7c4e3          	blt	a5,a4,de0 <print_dec_int+0x1e4>
 e1c:	fe842783          	lw	a5,-24(s0)
 e20:	37fd                	addiw	a5,a5,-1
 e22:	fcf42c23          	sw	a5,-40(s0)
 e26:	a03d                	j	e54 <print_dec_int+0x258>
 e28:	fd842783          	lw	a5,-40(s0)
 e2c:	17c1                	addi	a5,a5,-16
 e2e:	97a2                	add	a5,a5,s0
 e30:	fc87c783          	lbu	a5,-56(a5)
 e34:	0007871b          	sext.w	a4,a5
 e38:	fa843783          	ld	a5,-88(s0)
 e3c:	853a                	mv	a0,a4
 e3e:	9782                	jalr	a5
 e40:	fe442783          	lw	a5,-28(s0)
 e44:	2785                	addiw	a5,a5,1
 e46:	fef42223          	sw	a5,-28(s0)
 e4a:	fd842783          	lw	a5,-40(s0)
 e4e:	37fd                	addiw	a5,a5,-1
 e50:	fcf42c23          	sw	a5,-40(s0)
 e54:	fd842783          	lw	a5,-40(s0)
 e58:	2781                	sext.w	a5,a5
 e5a:	fc07d7e3          	bgez	a5,e28 <print_dec_int+0x22c>
 e5e:	fe442783          	lw	a5,-28(s0)
 e62:	853e                	mv	a0,a5
 e64:	70a6                	ld	ra,104(sp)
 e66:	7406                	ld	s0,96(sp)
 e68:	6165                	addi	sp,sp,112
 e6a:	8082                	ret

Disassembly of section .text.vprintfmt:

0000000000000e6c <vprintfmt>:
     e6c:	7131                	addi	sp,sp,-192
     e6e:	fd06                	sd	ra,184(sp)
     e70:	f922                	sd	s0,176(sp)
     e72:	0180                	addi	s0,sp,192
     e74:	f4a43c23          	sd	a0,-168(s0)
     e78:	f4b43823          	sd	a1,-176(s0)
     e7c:	f4c43423          	sd	a2,-184(s0)
     e80:	f8043023          	sd	zero,-128(s0)
     e84:	f8043423          	sd	zero,-120(s0)
     e88:	fe042623          	sw	zero,-20(s0)
     e8c:	a585                	j	14ec <vprintfmt+0x680>
     e8e:	f8044783          	lbu	a5,-128(s0)
     e92:	60078563          	beqz	a5,149c <vprintfmt+0x630>
     e96:	f5043783          	ld	a5,-176(s0)
     e9a:	0007c783          	lbu	a5,0(a5)
     e9e:	873e                	mv	a4,a5
     ea0:	02300793          	li	a5,35
     ea4:	00f71663          	bne	a4,a5,eb0 <vprintfmt+0x44>
     ea8:	4785                	li	a5,1
     eaa:	f8f40123          	sb	a5,-126(s0)
     eae:	ad15                	j	14e2 <vprintfmt+0x676>
     eb0:	f5043783          	ld	a5,-176(s0)
     eb4:	0007c783          	lbu	a5,0(a5)
     eb8:	873e                	mv	a4,a5
     eba:	03000793          	li	a5,48
     ebe:	00f71663          	bne	a4,a5,eca <vprintfmt+0x5e>
     ec2:	4785                	li	a5,1
     ec4:	f8f401a3          	sb	a5,-125(s0)
     ec8:	ad29                	j	14e2 <vprintfmt+0x676>
     eca:	f5043783          	ld	a5,-176(s0)
     ece:	0007c783          	lbu	a5,0(a5)
     ed2:	873e                	mv	a4,a5
     ed4:	06c00793          	li	a5,108
     ed8:	02f70d63          	beq	a4,a5,f12 <vprintfmt+0xa6>
     edc:	f5043783          	ld	a5,-176(s0)
     ee0:	0007c783          	lbu	a5,0(a5)
     ee4:	873e                	mv	a4,a5
     ee6:	07a00793          	li	a5,122
     eea:	02f70463          	beq	a4,a5,f12 <vprintfmt+0xa6>
     eee:	f5043783          	ld	a5,-176(s0)
     ef2:	0007c783          	lbu	a5,0(a5)
     ef6:	873e                	mv	a4,a5
     ef8:	07400793          	li	a5,116
     efc:	00f70b63          	beq	a4,a5,f12 <vprintfmt+0xa6>
     f00:	f5043783          	ld	a5,-176(s0)
     f04:	0007c783          	lbu	a5,0(a5)
     f08:	873e                	mv	a4,a5
     f0a:	06a00793          	li	a5,106
     f0e:	00f71663          	bne	a4,a5,f1a <vprintfmt+0xae>
     f12:	4785                	li	a5,1
     f14:	f8f400a3          	sb	a5,-127(s0)
     f18:	a3e9                	j	14e2 <vprintfmt+0x676>
     f1a:	f5043783          	ld	a5,-176(s0)
     f1e:	0007c783          	lbu	a5,0(a5)
     f22:	873e                	mv	a4,a5
     f24:	02b00793          	li	a5,43
     f28:	00f71663          	bne	a4,a5,f34 <vprintfmt+0xc8>
     f2c:	4785                	li	a5,1
     f2e:	f8f402a3          	sb	a5,-123(s0)
     f32:	ab45                	j	14e2 <vprintfmt+0x676>
     f34:	f5043783          	ld	a5,-176(s0)
     f38:	0007c783          	lbu	a5,0(a5)
     f3c:	873e                	mv	a4,a5
     f3e:	02000793          	li	a5,32
     f42:	00f71663          	bne	a4,a5,f4e <vprintfmt+0xe2>
     f46:	4785                	li	a5,1
     f48:	f8f40223          	sb	a5,-124(s0)
     f4c:	ab59                	j	14e2 <vprintfmt+0x676>
     f4e:	f5043783          	ld	a5,-176(s0)
     f52:	0007c783          	lbu	a5,0(a5)
     f56:	873e                	mv	a4,a5
     f58:	02a00793          	li	a5,42
     f5c:	00f71c63          	bne	a4,a5,f74 <vprintfmt+0x108>
     f60:	f4843783          	ld	a5,-184(s0)
     f64:	00878713          	addi	a4,a5,8
     f68:	f4e43423          	sd	a4,-184(s0)
     f6c:	439c                	lw	a5,0(a5)
     f6e:	f8f42423          	sw	a5,-120(s0)
     f72:	ab85                	j	14e2 <vprintfmt+0x676>
     f74:	f5043783          	ld	a5,-176(s0)
     f78:	0007c783          	lbu	a5,0(a5)
     f7c:	873e                	mv	a4,a5
     f7e:	03000793          	li	a5,48
     f82:	02e7fe63          	bgeu	a5,a4,fbe <vprintfmt+0x152>
     f86:	f5043783          	ld	a5,-176(s0)
     f8a:	0007c783          	lbu	a5,0(a5)
     f8e:	873e                	mv	a4,a5
     f90:	03900793          	li	a5,57
     f94:	02e7e563          	bltu	a5,a4,fbe <vprintfmt+0x152>
     f98:	f5043783          	ld	a5,-176(s0)
     f9c:	f5040713          	addi	a4,s0,-176
     fa0:	4629                	li	a2,10
     fa2:	85ba                	mv	a1,a4
     fa4:	853e                	mv	a0,a5
     fa6:	9f1ff0ef          	jal	ra,996 <strtol>
     faa:	87aa                	mv	a5,a0
     fac:	2781                	sext.w	a5,a5
     fae:	f8f42423          	sw	a5,-120(s0)
     fb2:	f5043783          	ld	a5,-176(s0)
     fb6:	17fd                	addi	a5,a5,-1
     fb8:	f4f43823          	sd	a5,-176(s0)
     fbc:	a31d                	j	14e2 <vprintfmt+0x676>
     fbe:	f5043783          	ld	a5,-176(s0)
     fc2:	0007c783          	lbu	a5,0(a5)
     fc6:	873e                	mv	a4,a5
     fc8:	02e00793          	li	a5,46
     fcc:	04f71d63          	bne	a4,a5,1026 <vprintfmt+0x1ba>
     fd0:	f5043783          	ld	a5,-176(s0)
     fd4:	0785                	addi	a5,a5,1
     fd6:	f4f43823          	sd	a5,-176(s0)
     fda:	f5043783          	ld	a5,-176(s0)
     fde:	0007c783          	lbu	a5,0(a5)
     fe2:	873e                	mv	a4,a5
     fe4:	02a00793          	li	a5,42
     fe8:	00f71c63          	bne	a4,a5,1000 <vprintfmt+0x194>
     fec:	f4843783          	ld	a5,-184(s0)
     ff0:	00878713          	addi	a4,a5,8
     ff4:	f4e43423          	sd	a4,-184(s0)
     ff8:	439c                	lw	a5,0(a5)
     ffa:	f8f42623          	sw	a5,-116(s0)
     ffe:	a1d5                	j	14e2 <vprintfmt+0x676>
    1000:	f5043783          	ld	a5,-176(s0)
    1004:	f5040713          	addi	a4,s0,-176
    1008:	4629                	li	a2,10
    100a:	85ba                	mv	a1,a4
    100c:	853e                	mv	a0,a5
    100e:	989ff0ef          	jal	ra,996 <strtol>
    1012:	87aa                	mv	a5,a0
    1014:	2781                	sext.w	a5,a5
    1016:	f8f42623          	sw	a5,-116(s0)
    101a:	f5043783          	ld	a5,-176(s0)
    101e:	17fd                	addi	a5,a5,-1
    1020:	f4f43823          	sd	a5,-176(s0)
    1024:	a97d                	j	14e2 <vprintfmt+0x676>
    1026:	f5043783          	ld	a5,-176(s0)
    102a:	0007c783          	lbu	a5,0(a5)
    102e:	873e                	mv	a4,a5
    1030:	07800793          	li	a5,120
    1034:	02f70463          	beq	a4,a5,105c <vprintfmt+0x1f0>
    1038:	f5043783          	ld	a5,-176(s0)
    103c:	0007c783          	lbu	a5,0(a5)
    1040:	873e                	mv	a4,a5
    1042:	05800793          	li	a5,88
    1046:	00f70b63          	beq	a4,a5,105c <vprintfmt+0x1f0>
    104a:	f5043783          	ld	a5,-176(s0)
    104e:	0007c783          	lbu	a5,0(a5)
    1052:	873e                	mv	a4,a5
    1054:	07000793          	li	a5,112
    1058:	26f71d63          	bne	a4,a5,12d2 <vprintfmt+0x466>
    105c:	f5043783          	ld	a5,-176(s0)
    1060:	0007c783          	lbu	a5,0(a5)
    1064:	873e                	mv	a4,a5
    1066:	07000793          	li	a5,112
    106a:	00f70563          	beq	a4,a5,1074 <vprintfmt+0x208>
    106e:	f8144783          	lbu	a5,-127(s0)
    1072:	c399                	beqz	a5,1078 <vprintfmt+0x20c>
    1074:	4785                	li	a5,1
    1076:	a011                	j	107a <vprintfmt+0x20e>
    1078:	4781                	li	a5,0
    107a:	faf403a3          	sb	a5,-89(s0)
    107e:	fa744783          	lbu	a5,-89(s0)
    1082:	8b85                	andi	a5,a5,1
    1084:	faf403a3          	sb	a5,-89(s0)
    1088:	fa744783          	lbu	a5,-89(s0)
    108c:	0ff7f793          	zext.b	a5,a5
    1090:	cb89                	beqz	a5,10a2 <vprintfmt+0x236>
    1092:	f4843783          	ld	a5,-184(s0)
    1096:	00878713          	addi	a4,a5,8
    109a:	f4e43423          	sd	a4,-184(s0)
    109e:	639c                	ld	a5,0(a5)
    10a0:	a811                	j	10b4 <vprintfmt+0x248>
    10a2:	f4843783          	ld	a5,-184(s0)
    10a6:	00878713          	addi	a4,a5,8
    10aa:	f4e43423          	sd	a4,-184(s0)
    10ae:	439c                	lw	a5,0(a5)
    10b0:	1782                	slli	a5,a5,0x20
    10b2:	9381                	srli	a5,a5,0x20
    10b4:	fef43023          	sd	a5,-32(s0)
    10b8:	f8c42783          	lw	a5,-116(s0)
    10bc:	e385                	bnez	a5,10dc <vprintfmt+0x270>
    10be:	fe043783          	ld	a5,-32(s0)
    10c2:	ef89                	bnez	a5,10dc <vprintfmt+0x270>
    10c4:	f5043783          	ld	a5,-176(s0)
    10c8:	0007c783          	lbu	a5,0(a5)
    10cc:	873e                	mv	a4,a5
    10ce:	07000793          	li	a5,112
    10d2:	00f70563          	beq	a4,a5,10dc <vprintfmt+0x270>
    10d6:	f8040023          	sb	zero,-128(s0)
    10da:	a121                	j	14e2 <vprintfmt+0x676>
    10dc:	f5043783          	ld	a5,-176(s0)
    10e0:	0007c783          	lbu	a5,0(a5)
    10e4:	873e                	mv	a4,a5
    10e6:	07000793          	li	a5,112
    10ea:	00f70863          	beq	a4,a5,10fa <vprintfmt+0x28e>
    10ee:	f8244783          	lbu	a5,-126(s0)
    10f2:	c791                	beqz	a5,10fe <vprintfmt+0x292>
    10f4:	fe043783          	ld	a5,-32(s0)
    10f8:	c399                	beqz	a5,10fe <vprintfmt+0x292>
    10fa:	4785                	li	a5,1
    10fc:	a011                	j	1100 <vprintfmt+0x294>
    10fe:	4781                	li	a5,0
    1100:	faf40323          	sb	a5,-90(s0)
    1104:	fa644783          	lbu	a5,-90(s0)
    1108:	8b85                	andi	a5,a5,1
    110a:	faf40323          	sb	a5,-90(s0)
    110e:	fc042e23          	sw	zero,-36(s0)
    1112:	f5043783          	ld	a5,-176(s0)
    1116:	0007c783          	lbu	a5,0(a5)
    111a:	873e                	mv	a4,a5
    111c:	05800793          	li	a5,88
    1120:	00f71763          	bne	a4,a5,112e <vprintfmt+0x2c2>
    1124:	00000797          	auipc	a5,0x0
    1128:	7ac78793          	addi	a5,a5,1964 # 18d0 <upperxdigits.1>
    112c:	a029                	j	1136 <vprintfmt+0x2ca>
    112e:	00000797          	auipc	a5,0x0
    1132:	7ba78793          	addi	a5,a5,1978 # 18e8 <lowerxdigits.0>
    1136:	f8f43c23          	sd	a5,-104(s0)
    113a:	fe043783          	ld	a5,-32(s0)
    113e:	8bbd                	andi	a5,a5,15
    1140:	f9843703          	ld	a4,-104(s0)
    1144:	973e                	add	a4,a4,a5
    1146:	fdc42783          	lw	a5,-36(s0)
    114a:	0017869b          	addiw	a3,a5,1
    114e:	fcd42e23          	sw	a3,-36(s0)
    1152:	00074703          	lbu	a4,0(a4)
    1156:	17c1                	addi	a5,a5,-16
    1158:	97a2                	add	a5,a5,s0
    115a:	f8e78023          	sb	a4,-128(a5)
    115e:	fe043783          	ld	a5,-32(s0)
    1162:	8391                	srli	a5,a5,0x4
    1164:	fef43023          	sd	a5,-32(s0)
    1168:	fe043783          	ld	a5,-32(s0)
    116c:	f7f9                	bnez	a5,113a <vprintfmt+0x2ce>
    116e:	f8c42783          	lw	a5,-116(s0)
    1172:	873e                	mv	a4,a5
    1174:	57fd                	li	a5,-1
    1176:	02f71263          	bne	a4,a5,119a <vprintfmt+0x32e>
    117a:	f8344783          	lbu	a5,-125(s0)
    117e:	cf91                	beqz	a5,119a <vprintfmt+0x32e>
    1180:	f8842703          	lw	a4,-120(s0)
    1184:	fa644783          	lbu	a5,-90(s0)
    1188:	2781                	sext.w	a5,a5
    118a:	0017979b          	slliw	a5,a5,0x1
    118e:	2781                	sext.w	a5,a5
    1190:	40f707bb          	subw	a5,a4,a5
    1194:	2781                	sext.w	a5,a5
    1196:	f8f42623          	sw	a5,-116(s0)
    119a:	f8842703          	lw	a4,-120(s0)
    119e:	fa644783          	lbu	a5,-90(s0)
    11a2:	2781                	sext.w	a5,a5
    11a4:	0017979b          	slliw	a5,a5,0x1
    11a8:	2781                	sext.w	a5,a5
    11aa:	40f707bb          	subw	a5,a4,a5
    11ae:	0007871b          	sext.w	a4,a5
    11b2:	fdc42783          	lw	a5,-36(s0)
    11b6:	f8f42a23          	sw	a5,-108(s0)
    11ba:	f8c42783          	lw	a5,-116(s0)
    11be:	f8f42823          	sw	a5,-112(s0)
    11c2:	f9442783          	lw	a5,-108(s0)
    11c6:	85be                	mv	a1,a5
    11c8:	f9042783          	lw	a5,-112(s0)
    11cc:	863e                	mv	a2,a5
    11ce:	0006069b          	sext.w	a3,a2
    11d2:	0005879b          	sext.w	a5,a1
    11d6:	00f6d363          	bge	a3,a5,11dc <vprintfmt+0x370>
    11da:	862e                	mv	a2,a1
    11dc:	0006079b          	sext.w	a5,a2
    11e0:	40f707bb          	subw	a5,a4,a5
    11e4:	fcf42c23          	sw	a5,-40(s0)
    11e8:	a005                	j	1208 <vprintfmt+0x39c>
    11ea:	f5843783          	ld	a5,-168(s0)
    11ee:	02000513          	li	a0,32
    11f2:	9782                	jalr	a5
    11f4:	fec42783          	lw	a5,-20(s0)
    11f8:	2785                	addiw	a5,a5,1
    11fa:	fef42623          	sw	a5,-20(s0)
    11fe:	fd842783          	lw	a5,-40(s0)
    1202:	37fd                	addiw	a5,a5,-1
    1204:	fcf42c23          	sw	a5,-40(s0)
    1208:	fd842783          	lw	a5,-40(s0)
    120c:	2781                	sext.w	a5,a5
    120e:	fcf04ee3          	bgtz	a5,11ea <vprintfmt+0x37e>
    1212:	fa644783          	lbu	a5,-90(s0)
    1216:	0ff7f793          	zext.b	a5,a5
    121a:	cf8d                	beqz	a5,1254 <vprintfmt+0x3e8>
    121c:	f5843783          	ld	a5,-168(s0)
    1220:	03000513          	li	a0,48
    1224:	9782                	jalr	a5
    1226:	f5043783          	ld	a5,-176(s0)
    122a:	0007c783          	lbu	a5,0(a5)
    122e:	873e                	mv	a4,a5
    1230:	05800793          	li	a5,88
    1234:	00f71563          	bne	a4,a5,123e <vprintfmt+0x3d2>
    1238:	05800793          	li	a5,88
    123c:	a019                	j	1242 <vprintfmt+0x3d6>
    123e:	07800793          	li	a5,120
    1242:	f5843703          	ld	a4,-168(s0)
    1246:	853e                	mv	a0,a5
    1248:	9702                	jalr	a4
    124a:	fec42783          	lw	a5,-20(s0)
    124e:	2789                	addiw	a5,a5,2
    1250:	fef42623          	sw	a5,-20(s0)
    1254:	fdc42783          	lw	a5,-36(s0)
    1258:	fcf42a23          	sw	a5,-44(s0)
    125c:	a005                	j	127c <vprintfmt+0x410>
    125e:	f5843783          	ld	a5,-168(s0)
    1262:	03000513          	li	a0,48
    1266:	9782                	jalr	a5
    1268:	fec42783          	lw	a5,-20(s0)
    126c:	2785                	addiw	a5,a5,1
    126e:	fef42623          	sw	a5,-20(s0)
    1272:	fd442783          	lw	a5,-44(s0)
    1276:	2785                	addiw	a5,a5,1
    1278:	fcf42a23          	sw	a5,-44(s0)
    127c:	f8c42703          	lw	a4,-116(s0)
    1280:	fd442783          	lw	a5,-44(s0)
    1284:	2781                	sext.w	a5,a5
    1286:	fce7cce3          	blt	a5,a4,125e <vprintfmt+0x3f2>
    128a:	fdc42783          	lw	a5,-36(s0)
    128e:	37fd                	addiw	a5,a5,-1
    1290:	fcf42823          	sw	a5,-48(s0)
    1294:	a03d                	j	12c2 <vprintfmt+0x456>
    1296:	fd042783          	lw	a5,-48(s0)
    129a:	17c1                	addi	a5,a5,-16
    129c:	97a2                	add	a5,a5,s0
    129e:	f807c783          	lbu	a5,-128(a5)
    12a2:	0007871b          	sext.w	a4,a5
    12a6:	f5843783          	ld	a5,-168(s0)
    12aa:	853a                	mv	a0,a4
    12ac:	9782                	jalr	a5
    12ae:	fec42783          	lw	a5,-20(s0)
    12b2:	2785                	addiw	a5,a5,1
    12b4:	fef42623          	sw	a5,-20(s0)
    12b8:	fd042783          	lw	a5,-48(s0)
    12bc:	37fd                	addiw	a5,a5,-1
    12be:	fcf42823          	sw	a5,-48(s0)
    12c2:	fd042783          	lw	a5,-48(s0)
    12c6:	2781                	sext.w	a5,a5
    12c8:	fc07d7e3          	bgez	a5,1296 <vprintfmt+0x42a>
    12cc:	f8040023          	sb	zero,-128(s0)
    12d0:	ac09                	j	14e2 <vprintfmt+0x676>
    12d2:	f5043783          	ld	a5,-176(s0)
    12d6:	0007c783          	lbu	a5,0(a5)
    12da:	873e                	mv	a4,a5
    12dc:	06400793          	li	a5,100
    12e0:	02f70463          	beq	a4,a5,1308 <vprintfmt+0x49c>
    12e4:	f5043783          	ld	a5,-176(s0)
    12e8:	0007c783          	lbu	a5,0(a5)
    12ec:	873e                	mv	a4,a5
    12ee:	06900793          	li	a5,105
    12f2:	00f70b63          	beq	a4,a5,1308 <vprintfmt+0x49c>
    12f6:	f5043783          	ld	a5,-176(s0)
    12fa:	0007c783          	lbu	a5,0(a5)
    12fe:	873e                	mv	a4,a5
    1300:	07500793          	li	a5,117
    1304:	06f71763          	bne	a4,a5,1372 <vprintfmt+0x506>
    1308:	f8144783          	lbu	a5,-127(s0)
    130c:	cb89                	beqz	a5,131e <vprintfmt+0x4b2>
    130e:	f4843783          	ld	a5,-184(s0)
    1312:	00878713          	addi	a4,a5,8
    1316:	f4e43423          	sd	a4,-184(s0)
    131a:	639c                	ld	a5,0(a5)
    131c:	a801                	j	132c <vprintfmt+0x4c0>
    131e:	f4843783          	ld	a5,-184(s0)
    1322:	00878713          	addi	a4,a5,8
    1326:	f4e43423          	sd	a4,-184(s0)
    132a:	439c                	lw	a5,0(a5)
    132c:	faf43423          	sd	a5,-88(s0)
    1330:	fa843583          	ld	a1,-88(s0)
    1334:	f5043783          	ld	a5,-176(s0)
    1338:	0007c783          	lbu	a5,0(a5)
    133c:	0007871b          	sext.w	a4,a5
    1340:	07500793          	li	a5,117
    1344:	40f707b3          	sub	a5,a4,a5
    1348:	00f037b3          	snez	a5,a5
    134c:	0ff7f793          	zext.b	a5,a5
    1350:	f8040713          	addi	a4,s0,-128
    1354:	86ba                	mv	a3,a4
    1356:	863e                	mv	a2,a5
    1358:	f5843503          	ld	a0,-168(s0)
    135c:	8a1ff0ef          	jal	ra,bfc <print_dec_int>
    1360:	87aa                	mv	a5,a0
    1362:	fec42703          	lw	a4,-20(s0)
    1366:	9fb9                	addw	a5,a5,a4
    1368:	fef42623          	sw	a5,-20(s0)
    136c:	f8040023          	sb	zero,-128(s0)
    1370:	aa8d                	j	14e2 <vprintfmt+0x676>
    1372:	f5043783          	ld	a5,-176(s0)
    1376:	0007c783          	lbu	a5,0(a5)
    137a:	873e                	mv	a4,a5
    137c:	06e00793          	li	a5,110
    1380:	04f71563          	bne	a4,a5,13ca <vprintfmt+0x55e>
    1384:	f8144783          	lbu	a5,-127(s0)
    1388:	c385                	beqz	a5,13a8 <vprintfmt+0x53c>
    138a:	f4843783          	ld	a5,-184(s0)
    138e:	00878713          	addi	a4,a5,8
    1392:	f4e43423          	sd	a4,-184(s0)
    1396:	639c                	ld	a5,0(a5)
    1398:	faf43823          	sd	a5,-80(s0)
    139c:	fec42703          	lw	a4,-20(s0)
    13a0:	fb043783          	ld	a5,-80(s0)
    13a4:	e398                	sd	a4,0(a5)
    13a6:	a839                	j	13c4 <vprintfmt+0x558>
    13a8:	f4843783          	ld	a5,-184(s0)
    13ac:	00878713          	addi	a4,a5,8
    13b0:	f4e43423          	sd	a4,-184(s0)
    13b4:	639c                	ld	a5,0(a5)
    13b6:	faf43c23          	sd	a5,-72(s0)
    13ba:	fb843783          	ld	a5,-72(s0)
    13be:	fec42703          	lw	a4,-20(s0)
    13c2:	c398                	sw	a4,0(a5)
    13c4:	f8040023          	sb	zero,-128(s0)
    13c8:	aa29                	j	14e2 <vprintfmt+0x676>
    13ca:	f5043783          	ld	a5,-176(s0)
    13ce:	0007c783          	lbu	a5,0(a5)
    13d2:	873e                	mv	a4,a5
    13d4:	07300793          	li	a5,115
    13d8:	02f71a63          	bne	a4,a5,140c <vprintfmt+0x5a0>
    13dc:	f4843783          	ld	a5,-184(s0)
    13e0:	00878713          	addi	a4,a5,8
    13e4:	f4e43423          	sd	a4,-184(s0)
    13e8:	639c                	ld	a5,0(a5)
    13ea:	fcf43023          	sd	a5,-64(s0)
    13ee:	fc043583          	ld	a1,-64(s0)
    13f2:	f5843503          	ld	a0,-168(s0)
    13f6:	f9cff0ef          	jal	ra,b92 <puts_wo_nl>
    13fa:	87aa                	mv	a5,a0
    13fc:	fec42703          	lw	a4,-20(s0)
    1400:	9fb9                	addw	a5,a5,a4
    1402:	fef42623          	sw	a5,-20(s0)
    1406:	f8040023          	sb	zero,-128(s0)
    140a:	a8e1                	j	14e2 <vprintfmt+0x676>
    140c:	f5043783          	ld	a5,-176(s0)
    1410:	0007c783          	lbu	a5,0(a5)
    1414:	873e                	mv	a4,a5
    1416:	06300793          	li	a5,99
    141a:	02f71963          	bne	a4,a5,144c <vprintfmt+0x5e0>
    141e:	f4843783          	ld	a5,-184(s0)
    1422:	00878713          	addi	a4,a5,8
    1426:	f4e43423          	sd	a4,-184(s0)
    142a:	439c                	lw	a5,0(a5)
    142c:	fcf42623          	sw	a5,-52(s0)
    1430:	fcc42703          	lw	a4,-52(s0)
    1434:	f5843783          	ld	a5,-168(s0)
    1438:	853a                	mv	a0,a4
    143a:	9782                	jalr	a5
    143c:	fec42783          	lw	a5,-20(s0)
    1440:	2785                	addiw	a5,a5,1
    1442:	fef42623          	sw	a5,-20(s0)
    1446:	f8040023          	sb	zero,-128(s0)
    144a:	a861                	j	14e2 <vprintfmt+0x676>
    144c:	f5043783          	ld	a5,-176(s0)
    1450:	0007c783          	lbu	a5,0(a5)
    1454:	873e                	mv	a4,a5
    1456:	02500793          	li	a5,37
    145a:	00f71f63          	bne	a4,a5,1478 <vprintfmt+0x60c>
    145e:	f5843783          	ld	a5,-168(s0)
    1462:	02500513          	li	a0,37
    1466:	9782                	jalr	a5
    1468:	fec42783          	lw	a5,-20(s0)
    146c:	2785                	addiw	a5,a5,1
    146e:	fef42623          	sw	a5,-20(s0)
    1472:	f8040023          	sb	zero,-128(s0)
    1476:	a0b5                	j	14e2 <vprintfmt+0x676>
    1478:	f5043783          	ld	a5,-176(s0)
    147c:	0007c783          	lbu	a5,0(a5)
    1480:	0007871b          	sext.w	a4,a5
    1484:	f5843783          	ld	a5,-168(s0)
    1488:	853a                	mv	a0,a4
    148a:	9782                	jalr	a5
    148c:	fec42783          	lw	a5,-20(s0)
    1490:	2785                	addiw	a5,a5,1
    1492:	fef42623          	sw	a5,-20(s0)
    1496:	f8040023          	sb	zero,-128(s0)
    149a:	a0a1                	j	14e2 <vprintfmt+0x676>
    149c:	f5043783          	ld	a5,-176(s0)
    14a0:	0007c783          	lbu	a5,0(a5)
    14a4:	873e                	mv	a4,a5
    14a6:	02500793          	li	a5,37
    14aa:	00f71d63          	bne	a4,a5,14c4 <vprintfmt+0x658>
    14ae:	f8043023          	sd	zero,-128(s0)
    14b2:	f8043423          	sd	zero,-120(s0)
    14b6:	4785                	li	a5,1
    14b8:	f8f40023          	sb	a5,-128(s0)
    14bc:	57fd                	li	a5,-1
    14be:	f8f42623          	sw	a5,-116(s0)
    14c2:	a005                	j	14e2 <vprintfmt+0x676>
    14c4:	f5043783          	ld	a5,-176(s0)
    14c8:	0007c783          	lbu	a5,0(a5)
    14cc:	0007871b          	sext.w	a4,a5
    14d0:	f5843783          	ld	a5,-168(s0)
    14d4:	853a                	mv	a0,a4
    14d6:	9782                	jalr	a5
    14d8:	fec42783          	lw	a5,-20(s0)
    14dc:	2785                	addiw	a5,a5,1
    14de:	fef42623          	sw	a5,-20(s0)
    14e2:	f5043783          	ld	a5,-176(s0)
    14e6:	0785                	addi	a5,a5,1
    14e8:	f4f43823          	sd	a5,-176(s0)
    14ec:	f5043783          	ld	a5,-176(s0)
    14f0:	0007c783          	lbu	a5,0(a5)
    14f4:	98079de3          	bnez	a5,e8e <vprintfmt+0x22>
    14f8:	fec42783          	lw	a5,-20(s0)
    14fc:	853e                	mv	a0,a5
    14fe:	70ea                	ld	ra,184(sp)
    1500:	744a                	ld	s0,176(sp)
    1502:	6129                	addi	sp,sp,192
    1504:	8082                	ret

Disassembly of section .text.printf:

0000000000001506 <printf>:
    1506:	7119                	addi	sp,sp,-128
    1508:	fc06                	sd	ra,56(sp)
    150a:	f822                	sd	s0,48(sp)
    150c:	0080                	addi	s0,sp,64
    150e:	fca43423          	sd	a0,-56(s0)
    1512:	e40c                	sd	a1,8(s0)
    1514:	e810                	sd	a2,16(s0)
    1516:	ec14                	sd	a3,24(s0)
    1518:	f018                	sd	a4,32(s0)
    151a:	f41c                	sd	a5,40(s0)
    151c:	03043823          	sd	a6,48(s0)
    1520:	03143c23          	sd	a7,56(s0)
    1524:	fe042623          	sw	zero,-20(s0)
    1528:	04040793          	addi	a5,s0,64
    152c:	fcf43023          	sd	a5,-64(s0)
    1530:	fc043783          	ld	a5,-64(s0)
    1534:	fc878793          	addi	a5,a5,-56
    1538:	fcf43823          	sd	a5,-48(s0)
    153c:	fd043783          	ld	a5,-48(s0)
    1540:	863e                	mv	a2,a5
    1542:	fc843583          	ld	a1,-56(s0)
    1546:	fffff517          	auipc	a0,0xfffff
    154a:	3ba50513          	addi	a0,a0,954 # 900 <putc>
    154e:	91fff0ef          	jal	ra,e6c <vprintfmt>
    1552:	87aa                	mv	a5,a0
    1554:	fef42623          	sw	a5,-20(s0)
    1558:	4785                	li	a5,1
    155a:	fef43023          	sd	a5,-32(s0)
    155e:	00001797          	auipc	a5,0x1
    1562:	3a278793          	addi	a5,a5,930 # 2900 <tail>
    1566:	439c                	lw	a5,0(a5)
    1568:	0017871b          	addiw	a4,a5,1
    156c:	0007069b          	sext.w	a3,a4
    1570:	00001717          	auipc	a4,0x1
    1574:	39070713          	addi	a4,a4,912 # 2900 <tail>
    1578:	c314                	sw	a3,0(a4)
    157a:	00001717          	auipc	a4,0x1
    157e:	38e70713          	addi	a4,a4,910 # 2908 <buffer>
    1582:	97ba                	add	a5,a5,a4
    1584:	00078023          	sb	zero,0(a5)
    1588:	00001797          	auipc	a5,0x1
    158c:	37878793          	addi	a5,a5,888 # 2900 <tail>
    1590:	4390                	lw	a2,0(a5)
    1592:	fe043703          	ld	a4,-32(s0)
    1596:	00001697          	auipc	a3,0x1
    159a:	37268693          	addi	a3,a3,882 # 2908 <buffer>
    159e:	fd843783          	ld	a5,-40(s0)
    15a2:	04000893          	li	a7,64
    15a6:	853a                	mv	a0,a4
    15a8:	85b6                	mv	a1,a3
    15aa:	8632                	mv	a2,a2
    15ac:	00000073          	ecall
    15b0:	87aa                	mv	a5,a0
    15b2:	fcf43c23          	sd	a5,-40(s0)
    15b6:	00001797          	auipc	a5,0x1
    15ba:	34a78793          	addi	a5,a5,842 # 2900 <tail>
    15be:	0007a023          	sw	zero,0(a5)
    15c2:	fec42783          	lw	a5,-20(s0)
    15c6:	853e                	mv	a0,a5
    15c8:	70e2                	ld	ra,56(sp)
    15ca:	7442                	ld	s0,48(sp)
    15cc:	6109                	addi	sp,sp,128
    15ce:	8082                	ret

Disassembly of section .text.strlen:

00000000000015d0 <strlen>:
    15d0:	7179                	addi	sp,sp,-48
    15d2:	f422                	sd	s0,40(sp)
    15d4:	1800                	addi	s0,sp,48
    15d6:	fca43c23          	sd	a0,-40(s0)
    15da:	fe042623          	sw	zero,-20(s0)
    15de:	a031                	j	15ea <strlen+0x1a>
    15e0:	fec42783          	lw	a5,-20(s0)
    15e4:	2785                	addiw	a5,a5,1
    15e6:	fef42623          	sw	a5,-20(s0)
    15ea:	fd843783          	ld	a5,-40(s0)
    15ee:	00178713          	addi	a4,a5,1
    15f2:	fce43c23          	sd	a4,-40(s0)
    15f6:	0007c783          	lbu	a5,0(a5)
    15fa:	f3fd                	bnez	a5,15e0 <strlen+0x10>
    15fc:	fec42783          	lw	a5,-20(s0)
    1600:	853e                	mv	a0,a5
    1602:	7422                	ld	s0,40(sp)
    1604:	6145                	addi	sp,sp,48
    1606:	8082                	ret

Disassembly of section .text.write:

0000000000001608 <write>:
    1608:	715d                	addi	sp,sp,-80
    160a:	e4a2                	sd	s0,72(sp)
    160c:	0880                	addi	s0,sp,80
    160e:	86aa                	mv	a3,a0
    1610:	fcb43023          	sd	a1,-64(s0)
    1614:	fac43c23          	sd	a2,-72(s0)
    1618:	fcd42623          	sw	a3,-52(s0)
    161c:	868a                	mv	a3,sp
    161e:	85b6                	mv	a1,a3
    1620:	fb843683          	ld	a3,-72(s0)
    1624:	0685                	addi	a3,a3,1
    1626:	8636                	mv	a2,a3
    1628:	167d                	addi	a2,a2,-1
    162a:	fec43023          	sd	a2,-32(s0)
    162e:	8e36                	mv	t3,a3
    1630:	4e81                	li	t4,0
    1632:	03de5613          	srli	a2,t3,0x3d
    1636:	003e9893          	slli	a7,t4,0x3
    163a:	011668b3          	or	a7,a2,a7
    163e:	003e1813          	slli	a6,t3,0x3
    1642:	8336                	mv	t1,a3
    1644:	4381                	li	t2,0
    1646:	03d35613          	srli	a2,t1,0x3d
    164a:	00339793          	slli	a5,t2,0x3
    164e:	8fd1                	or	a5,a5,a2
    1650:	00331713          	slli	a4,t1,0x3
    1654:	00f68793          	addi	a5,a3,15
    1658:	8391                	srli	a5,a5,0x4
    165a:	0792                	slli	a5,a5,0x4
    165c:	40f10133          	sub	sp,sp,a5
    1660:	878a                	mv	a5,sp
    1662:	87be                	mv	a5,a5
    1664:	fcf43c23          	sd	a5,-40(s0)
    1668:	fe042623          	sw	zero,-20(s0)
    166c:	a025                	j	1694 <write+0x8c>
    166e:	fec42783          	lw	a5,-20(s0)
    1672:	fc043703          	ld	a4,-64(s0)
    1676:	97ba                	add	a5,a5,a4
    1678:	0007c703          	lbu	a4,0(a5)
    167c:	fd843683          	ld	a3,-40(s0)
    1680:	fec42783          	lw	a5,-20(s0)
    1684:	97b6                	add	a5,a5,a3
    1686:	00e78023          	sb	a4,0(a5)
    168a:	fec42783          	lw	a5,-20(s0)
    168e:	2785                	addiw	a5,a5,1
    1690:	fef42623          	sw	a5,-20(s0)
    1694:	fec42783          	lw	a5,-20(s0)
    1698:	fb843703          	ld	a4,-72(s0)
    169c:	fce7e9e3          	bltu	a5,a4,166e <write+0x66>
    16a0:	fd843703          	ld	a4,-40(s0)
    16a4:	fb843783          	ld	a5,-72(s0)
    16a8:	97ba                	add	a5,a5,a4
    16aa:	00078023          	sb	zero,0(a5)
    16ae:	fcc42703          	lw	a4,-52(s0)
    16b2:	fd843683          	ld	a3,-40(s0)
    16b6:	fb843603          	ld	a2,-72(s0)
    16ba:	fd043783          	ld	a5,-48(s0)
    16be:	04000893          	li	a7,64
    16c2:	853a                	mv	a0,a4
    16c4:	85b6                	mv	a1,a3
    16c6:	8632                	mv	a2,a2
    16c8:	00000073          	ecall
    16cc:	87aa                	mv	a5,a0
    16ce:	fcf43823          	sd	a5,-48(s0)
    16d2:	fd043783          	ld	a5,-48(s0)
    16d6:	2781                	sext.w	a5,a5
    16d8:	812e                	mv	sp,a1
    16da:	853e                	mv	a0,a5
    16dc:	fb040113          	addi	sp,s0,-80
    16e0:	6426                	ld	s0,72(sp)
    16e2:	6161                	addi	sp,sp,80
    16e4:	8082                	ret

Disassembly of section .text.read:

00000000000016e6 <read>:
    16e6:	7139                	addi	sp,sp,-64
    16e8:	fc22                	sd	s0,56(sp)
    16ea:	0080                	addi	s0,sp,64
    16ec:	87aa                	mv	a5,a0
    16ee:	fcb43823          	sd	a1,-48(s0)
    16f2:	fcc43423          	sd	a2,-56(s0)
    16f6:	fcf42e23          	sw	a5,-36(s0)
    16fa:	fdc42703          	lw	a4,-36(s0)
    16fe:	fd043683          	ld	a3,-48(s0)
    1702:	fc843603          	ld	a2,-56(s0)
    1706:	fe843783          	ld	a5,-24(s0)
    170a:	03f00893          	li	a7,63
    170e:	853a                	mv	a0,a4
    1710:	85b6                	mv	a1,a3
    1712:	8632                	mv	a2,a2
    1714:	00000073          	ecall
    1718:	87aa                	mv	a5,a0
    171a:	fef43423          	sd	a5,-24(s0)
    171e:	fe843783          	ld	a5,-24(s0)
    1722:	2781                	sext.w	a5,a5
    1724:	853e                	mv	a0,a5
    1726:	7462                	ld	s0,56(sp)
    1728:	6121                	addi	sp,sp,64
    172a:	8082                	ret

Disassembly of section .text.sys_openat:

000000000000172c <sys_openat>:
    172c:	7179                	addi	sp,sp,-48
    172e:	f422                	sd	s0,40(sp)
    1730:	1800                	addi	s0,sp,48
    1732:	87aa                	mv	a5,a0
    1734:	fcb43823          	sd	a1,-48(s0)
    1738:	8732                	mv	a4,a2
    173a:	fcf42e23          	sw	a5,-36(s0)
    173e:	87ba                	mv	a5,a4
    1740:	fcf42c23          	sw	a5,-40(s0)
    1744:	fdc42703          	lw	a4,-36(s0)
    1748:	fd842603          	lw	a2,-40(s0)
    174c:	fd043683          	ld	a3,-48(s0)
    1750:	fe843783          	ld	a5,-24(s0)
    1754:	03800893          	li	a7,56
    1758:	853a                	mv	a0,a4
    175a:	85b6                	mv	a1,a3
    175c:	8632                	mv	a2,a2
    175e:	00000073          	ecall
    1762:	87aa                	mv	a5,a0
    1764:	fef43423          	sd	a5,-24(s0)
    1768:	fe843783          	ld	a5,-24(s0)
    176c:	2781                	sext.w	a5,a5
    176e:	853e                	mv	a0,a5
    1770:	7422                	ld	s0,40(sp)
    1772:	6145                	addi	sp,sp,48
    1774:	8082                	ret

Disassembly of section .text.open:

0000000000001776 <open>:
    1776:	1101                	addi	sp,sp,-32
    1778:	ec06                	sd	ra,24(sp)
    177a:	e822                	sd	s0,16(sp)
    177c:	1000                	addi	s0,sp,32
    177e:	fea43423          	sd	a0,-24(s0)
    1782:	87ae                	mv	a5,a1
    1784:	fef42223          	sw	a5,-28(s0)
    1788:	fe442783          	lw	a5,-28(s0)
    178c:	863e                	mv	a2,a5
    178e:	fe843583          	ld	a1,-24(s0)
    1792:	f9c00513          	li	a0,-100
    1796:	f97ff0ef          	jal	ra,172c <sys_openat>
    179a:	87aa                	mv	a5,a0
    179c:	853e                	mv	a0,a5
    179e:	60e2                	ld	ra,24(sp)
    17a0:	6442                	ld	s0,16(sp)
    17a2:	6105                	addi	sp,sp,32
    17a4:	8082                	ret

Disassembly of section .text.close:

00000000000017a6 <close>:
    17a6:	7179                	addi	sp,sp,-48
    17a8:	f422                	sd	s0,40(sp)
    17aa:	1800                	addi	s0,sp,48
    17ac:	87aa                	mv	a5,a0
    17ae:	fcf42e23          	sw	a5,-36(s0)
    17b2:	fdc42703          	lw	a4,-36(s0)
    17b6:	fe843783          	ld	a5,-24(s0)
    17ba:	03900893          	li	a7,57
    17be:	853a                	mv	a0,a4
    17c0:	00000073          	ecall
    17c4:	87aa                	mv	a5,a0
    17c6:	fef43423          	sd	a5,-24(s0)
    17ca:	fe843783          	ld	a5,-24(s0)
    17ce:	2781                	sext.w	a5,a5
    17d0:	853e                	mv	a0,a5
    17d2:	7422                	ld	s0,40(sp)
    17d4:	6145                	addi	sp,sp,48
    17d6:	8082                	ret

Disassembly of section .text.lseek:

00000000000017d8 <lseek>:
    17d8:	7179                	addi	sp,sp,-48
    17da:	f422                	sd	s0,40(sp)
    17dc:	1800                	addi	s0,sp,48
    17de:	87aa                	mv	a5,a0
    17e0:	86ae                	mv	a3,a1
    17e2:	8732                	mv	a4,a2
    17e4:	fcf42e23          	sw	a5,-36(s0)
    17e8:	87b6                	mv	a5,a3
    17ea:	fcf42c23          	sw	a5,-40(s0)
    17ee:	87ba                	mv	a5,a4
    17f0:	fcf42a23          	sw	a5,-44(s0)
    17f4:	fdc42703          	lw	a4,-36(s0)
    17f8:	fd842683          	lw	a3,-40(s0)
    17fc:	fd442603          	lw	a2,-44(s0)
    1800:	fe843783          	ld	a5,-24(s0)
    1804:	03e00893          	li	a7,62
    1808:	853a                	mv	a0,a4
    180a:	85b6                	mv	a1,a3
    180c:	8632                	mv	a2,a2
    180e:	00000073          	ecall
    1812:	87aa                	mv	a5,a0
    1814:	fef43423          	sd	a5,-24(s0)
    1818:	fe843783          	ld	a5,-24(s0)
    181c:	2781                	sext.w	a5,a5
    181e:	853e                	mv	a0,a5
    1820:	7422                	ld	s0,40(sp)
    1822:	6145                	addi	sp,sp,48
    1824:	8082                	ret
