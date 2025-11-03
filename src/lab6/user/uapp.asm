
uapp：     文件格式 elf64-littleriscv


Disassembly of section .text:

00000000000100e8 <_start>:
   100e8:	0030006f          	j	108ea <main>

00000000000100ec <atoi>:
   100ec:	7179                	addi	sp,sp,-48
   100ee:	f406                	sd	ra,40(sp)
   100f0:	f022                	sd	s0,32(sp)
   100f2:	1800                	addi	s0,sp,48
   100f4:	fca43c23          	sd	a0,-40(s0)
   100f8:	fe042623          	sw	zero,-20(s0)
   100fc:	fd843503          	ld	a0,-40(s0)
   10100:	5b8010ef          	jal	ra,116b8 <strlen>
   10104:	87aa                	mv	a5,a0
   10106:	fef42223          	sw	a5,-28(s0)
   1010a:	fe042423          	sw	zero,-24(s0)
   1010e:	a83d                	j	1014c <atoi+0x60>
   10110:	fec42783          	lw	a5,-20(s0)
   10114:	873e                	mv	a4,a5
   10116:	87ba                	mv	a5,a4
   10118:	0027979b          	slliw	a5,a5,0x2
   1011c:	9fb9                	addw	a5,a5,a4
   1011e:	0017979b          	slliw	a5,a5,0x1
   10122:	0007871b          	sext.w	a4,a5
   10126:	fe842783          	lw	a5,-24(s0)
   1012a:	fd843683          	ld	a3,-40(s0)
   1012e:	97b6                	add	a5,a5,a3
   10130:	0007c783          	lbu	a5,0(a5)
   10134:	2781                	sext.w	a5,a5
   10136:	9fb9                	addw	a5,a5,a4
   10138:	2781                	sext.w	a5,a5
   1013a:	fd07879b          	addiw	a5,a5,-48
   1013e:	fef42623          	sw	a5,-20(s0)
   10142:	fe842783          	lw	a5,-24(s0)
   10146:	2785                	addiw	a5,a5,1
   10148:	fef42423          	sw	a5,-24(s0)
   1014c:	fe842783          	lw	a5,-24(s0)
   10150:	873e                	mv	a4,a5
   10152:	fe442783          	lw	a5,-28(s0)
   10156:	2701                	sext.w	a4,a4
   10158:	2781                	sext.w	a5,a5
   1015a:	faf74be3          	blt	a4,a5,10110 <atoi+0x24>
   1015e:	fec42783          	lw	a5,-20(s0)
   10162:	853e                	mv	a0,a5
   10164:	70a2                	ld	ra,40(sp)
   10166:	7402                	ld	s0,32(sp)
   10168:	6145                	addi	sp,sp,48
   1016a:	8082                	ret

000000000001016c <get_param>:
   1016c:	7179                	addi	sp,sp,-48
   1016e:	f422                	sd	s0,40(sp)
   10170:	1800                	addi	s0,sp,48
   10172:	fca43c23          	sd	a0,-40(s0)
   10176:	a031                	j	10182 <get_param+0x16>
   10178:	fd843783          	ld	a5,-40(s0)
   1017c:	0785                	addi	a5,a5,1
   1017e:	fcf43c23          	sd	a5,-40(s0)
   10182:	fd843783          	ld	a5,-40(s0)
   10186:	0007c783          	lbu	a5,0(a5)
   1018a:	873e                	mv	a4,a5
   1018c:	02000793          	li	a5,32
   10190:	fef704e3          	beq	a4,a5,10178 <get_param+0xc>
   10194:	fe042623          	sw	zero,-20(s0)
   10198:	a035                	j	101c4 <get_param+0x58>
   1019a:	fd843703          	ld	a4,-40(s0)
   1019e:	00170793          	addi	a5,a4,1
   101a2:	fcf43c23          	sd	a5,-40(s0)
   101a6:	fec42783          	lw	a5,-20(s0)
   101aa:	0017869b          	addiw	a3,a5,1
   101ae:	fed42623          	sw	a3,-20(s0)
   101b2:	00074703          	lbu	a4,0(a4)
   101b6:	00003697          	auipc	a3,0x3
   101ba:	83268693          	addi	a3,a3,-1998 # 129e8 <string_buf>
   101be:	97b6                	add	a5,a5,a3
   101c0:	00e78023          	sb	a4,0(a5)
   101c4:	fd843783          	ld	a5,-40(s0)
   101c8:	0007c783          	lbu	a5,0(a5)
   101cc:	cb91                	beqz	a5,101e0 <get_param+0x74>
   101ce:	fd843783          	ld	a5,-40(s0)
   101d2:	0007c783          	lbu	a5,0(a5)
   101d6:	873e                	mv	a4,a5
   101d8:	02000793          	li	a5,32
   101dc:	faf71fe3          	bne	a4,a5,1019a <get_param+0x2e>
   101e0:	00003717          	auipc	a4,0x3
   101e4:	80870713          	addi	a4,a4,-2040 # 129e8 <string_buf>
   101e8:	fec42783          	lw	a5,-20(s0)
   101ec:	97ba                	add	a5,a5,a4
   101ee:	00078023          	sb	zero,0(a5)
   101f2:	00002797          	auipc	a5,0x2
   101f6:	7f678793          	addi	a5,a5,2038 # 129e8 <string_buf>
   101fa:	853e                	mv	a0,a5
   101fc:	7422                	ld	s0,40(sp)
   101fe:	6145                	addi	sp,sp,48
   10200:	8082                	ret

0000000000010202 <get_string>:
   10202:	7179                	addi	sp,sp,-48
   10204:	f406                	sd	ra,40(sp)
   10206:	f022                	sd	s0,32(sp)
   10208:	1800                	addi	s0,sp,48
   1020a:	fca43c23          	sd	a0,-40(s0)
   1020e:	a031                	j	1021a <get_string+0x18>
   10210:	fd843783          	ld	a5,-40(s0)
   10214:	0785                	addi	a5,a5,1
   10216:	fcf43c23          	sd	a5,-40(s0)
   1021a:	fd843783          	ld	a5,-40(s0)
   1021e:	0007c783          	lbu	a5,0(a5)
   10222:	873e                	mv	a4,a5
   10224:	02000793          	li	a5,32
   10228:	fef704e3          	beq	a4,a5,10210 <get_string+0xe>
   1022c:	fd843783          	ld	a5,-40(s0)
   10230:	0007c783          	lbu	a5,0(a5)
   10234:	873e                	mv	a4,a5
   10236:	02200793          	li	a5,34
   1023a:	06f71663          	bne	a4,a5,102a6 <get_string+0xa4>
   1023e:	fd843783          	ld	a5,-40(s0)
   10242:	0785                	addi	a5,a5,1
   10244:	fcf43c23          	sd	a5,-40(s0)
   10248:	fe042623          	sw	zero,-20(s0)
   1024c:	a035                	j	10278 <get_string+0x76>
   1024e:	fd843703          	ld	a4,-40(s0)
   10252:	00170793          	addi	a5,a4,1
   10256:	fcf43c23          	sd	a5,-40(s0)
   1025a:	fec42783          	lw	a5,-20(s0)
   1025e:	0017869b          	addiw	a3,a5,1
   10262:	fed42623          	sw	a3,-20(s0)
   10266:	00074703          	lbu	a4,0(a4)
   1026a:	00002697          	auipc	a3,0x2
   1026e:	77e68693          	addi	a3,a3,1918 # 129e8 <string_buf>
   10272:	97b6                	add	a5,a5,a3
   10274:	00e78023          	sb	a4,0(a5)
   10278:	fd843783          	ld	a5,-40(s0)
   1027c:	0007c783          	lbu	a5,0(a5)
   10280:	873e                	mv	a4,a5
   10282:	02200793          	li	a5,34
   10286:	fcf714e3          	bne	a4,a5,1024e <get_string+0x4c>
   1028a:	00002717          	auipc	a4,0x2
   1028e:	75e70713          	addi	a4,a4,1886 # 129e8 <string_buf>
   10292:	fec42783          	lw	a5,-20(s0)
   10296:	97ba                	add	a5,a5,a4
   10298:	00078023          	sb	zero,0(a5)
   1029c:	00002797          	auipc	a5,0x2
   102a0:	74c78793          	addi	a5,a5,1868 # 129e8 <string_buf>
   102a4:	a031                	j	102b0 <get_string+0xae>
   102a6:	fd843503          	ld	a0,-40(s0)
   102aa:	ec3ff0ef          	jal	ra,1016c <get_param>
   102ae:	87aa                	mv	a5,a0
   102b0:	853e                	mv	a0,a5
   102b2:	70a2                	ld	ra,40(sp)
   102b4:	7402                	ld	s0,32(sp)
   102b6:	6145                	addi	sp,sp,48
   102b8:	8082                	ret

00000000000102ba <parse_cmd>:
   102ba:	c9010113          	addi	sp,sp,-880
   102be:	36113423          	sd	ra,872(sp)
   102c2:	36813023          	sd	s0,864(sp)
   102c6:	34913c23          	sd	s1,856(sp)
   102ca:	35213823          	sd	s2,848(sp)
   102ce:	35313423          	sd	s3,840(sp)
   102d2:	35413023          	sd	s4,832(sp)
   102d6:	33513c23          	sd	s5,824(sp)
   102da:	33613823          	sd	s6,816(sp)
   102de:	33713423          	sd	s7,808(sp)
   102e2:	33813023          	sd	s8,800(sp)
   102e6:	31913c23          	sd	s9,792(sp)
   102ea:	31a13823          	sd	s10,784(sp)
   102ee:	31b13423          	sd	s11,776(sp)
   102f2:	1e80                	addi	s0,sp,880
   102f4:	d0a43423          	sd	a0,-760(s0)
   102f8:	87ae                	mv	a5,a1
   102fa:	d0f42223          	sw	a5,-764(s0)
   102fe:	d0843783          	ld	a5,-760(s0)
   10302:	0007c783          	lbu	a5,0(a5)
   10306:	873e                	mv	a4,a5
   10308:	06500793          	li	a5,101
   1030c:	08f71a63          	bne	a4,a5,103a0 <parse_cmd+0xe6>
   10310:	d0843783          	ld	a5,-760(s0)
   10314:	0785                	addi	a5,a5,1
   10316:	0007c783          	lbu	a5,0(a5)
   1031a:	873e                	mv	a4,a5
   1031c:	06300793          	li	a5,99
   10320:	08f71063          	bne	a4,a5,103a0 <parse_cmd+0xe6>
   10324:	d0843783          	ld	a5,-760(s0)
   10328:	0789                	addi	a5,a5,2
   1032a:	0007c783          	lbu	a5,0(a5)
   1032e:	873e                	mv	a4,a5
   10330:	06800793          	li	a5,104
   10334:	06f71663          	bne	a4,a5,103a0 <parse_cmd+0xe6>
   10338:	d0843783          	ld	a5,-760(s0)
   1033c:	078d                	addi	a5,a5,3
   1033e:	0007c783          	lbu	a5,0(a5)
   10342:	873e                	mv	a4,a5
   10344:	06f00793          	li	a5,111
   10348:	04f71c63          	bne	a4,a5,103a0 <parse_cmd+0xe6>
   1034c:	d0843783          	ld	a5,-760(s0)
   10350:	0791                	addi	a5,a5,4
   10352:	d0f43423          	sd	a5,-760(s0)
   10356:	d0843503          	ld	a0,-760(s0)
   1035a:	ea9ff0ef          	jal	ra,10202 <get_string>
   1035e:	f6a43823          	sd	a0,-144(s0)
   10362:	f7043503          	ld	a0,-144(s0)
   10366:	352010ef          	jal	ra,116b8 <strlen>
   1036a:	87aa                	mv	a5,a0
   1036c:	d0f42223          	sw	a5,-764(s0)
   10370:	d0442783          	lw	a5,-764(s0)
   10374:	d0843703          	ld	a4,-760(s0)
   10378:	97ba                	add	a5,a5,a4
   1037a:	d0f43423          	sd	a5,-760(s0)
   1037e:	d0442783          	lw	a5,-764(s0)
   10382:	863e                	mv	a2,a5
   10384:	f7043583          	ld	a1,-144(s0)
   10388:	4505                	li	a0,1
   1038a:	366010ef          	jal	ra,116f0 <write>
   1038e:	4605                	li	a2,1
   10390:	00001597          	auipc	a1,0x1
   10394:	58058593          	addi	a1,a1,1408 # 11910 <lseek+0x50>
   10398:	4505                	li	a0,1
   1039a:	356010ef          	jal	ra,116f0 <write>
   1039e:	a339                	j	108ac <parse_cmd+0x5f2>
   103a0:	d0843783          	ld	a5,-760(s0)
   103a4:	0007c783          	lbu	a5,0(a5)
   103a8:	873e                	mv	a4,a5
   103aa:	06300793          	li	a5,99
   103ae:	12f71263          	bne	a4,a5,104d2 <parse_cmd+0x218>
   103b2:	d0843783          	ld	a5,-760(s0)
   103b6:	0785                	addi	a5,a5,1
   103b8:	0007c783          	lbu	a5,0(a5)
   103bc:	873e                	mv	a4,a5
   103be:	06100793          	li	a5,97
   103c2:	10f71863          	bne	a4,a5,104d2 <parse_cmd+0x218>
   103c6:	d0843783          	ld	a5,-760(s0)
   103ca:	0789                	addi	a5,a5,2
   103cc:	0007c783          	lbu	a5,0(a5)
   103d0:	873e                	mv	a4,a5
   103d2:	07400793          	li	a5,116
   103d6:	0ef71e63          	bne	a4,a5,104d2 <parse_cmd+0x218>
   103da:	d0843783          	ld	a5,-760(s0)
   103de:	078d                	addi	a5,a5,3
   103e0:	853e                	mv	a0,a5
   103e2:	d8bff0ef          	jal	ra,1016c <get_param>
   103e6:	f6a43423          	sd	a0,-152(s0)
   103ea:	4585                	li	a1,1
   103ec:	f6843503          	ld	a0,-152(s0)
   103f0:	46e010ef          	jal	ra,1185e <open>
   103f4:	87aa                	mv	a5,a0
   103f6:	f6f42223          	sw	a5,-156(s0)
   103fa:	f6442783          	lw	a5,-156(s0)
   103fe:	0007871b          	sext.w	a4,a5
   10402:	57fd                	li	a5,-1
   10404:	00f71b63          	bne	a4,a5,1041a <parse_cmd+0x160>
   10408:	f6843583          	ld	a1,-152(s0)
   1040c:	00001517          	auipc	a0,0x1
   10410:	50c50513          	addi	a0,a0,1292 # 11918 <lseek+0x58>
   10414:	1da010ef          	jal	ra,115ee <printf>
   10418:	a951                	j	108ac <parse_cmd+0x5f2>
   1041a:	d1840713          	addi	a4,s0,-744
   1041e:	f6442783          	lw	a5,-156(s0)
   10422:	1fd00613          	li	a2,509
   10426:	85ba                	mv	a1,a4
   10428:	853e                	mv	a0,a5
   1042a:	3a4010ef          	jal	ra,117ce <read>
   1042e:	87aa                	mv	a5,a0
   10430:	f6f42023          	sw	a5,-160(s0)
   10434:	f6042783          	lw	a5,-160(s0)
   10438:	2781                	sext.w	a5,a5
   1043a:	ef99                	bnez	a5,10458 <parse_cmd+0x19e>
   1043c:	f8f44783          	lbu	a5,-113(s0)
   10440:	0ff7f713          	zext.b	a4,a5
   10444:	47a9                	li	a5,10
   10446:	06f70f63          	beq	a4,a5,104c4 <parse_cmd+0x20a>
   1044a:	00001517          	auipc	a0,0x1
   1044e:	4e650513          	addi	a0,a0,1254 # 11930 <lseek+0x70>
   10452:	19c010ef          	jal	ra,115ee <printf>
   10456:	a0bd                	j	104c4 <parse_cmd+0x20a>
   10458:	f8042423          	sw	zero,-120(s0)
   1045c:	a891                	j	104b0 <parse_cmd+0x1f6>
   1045e:	f8842783          	lw	a5,-120(s0)
   10462:	f9078793          	addi	a5,a5,-112
   10466:	97a2                	add	a5,a5,s0
   10468:	d887c783          	lbu	a5,-632(a5)
   1046c:	eb91                	bnez	a5,10480 <parse_cmd+0x1c6>
   1046e:	4605                	li	a2,1
   10470:	00001597          	auipc	a1,0x1
   10474:	4c858593          	addi	a1,a1,1224 # 11938 <lseek+0x78>
   10478:	4505                	li	a0,1
   1047a:	276010ef          	jal	ra,116f0 <write>
   1047e:	a819                	j	10494 <parse_cmd+0x1da>
   10480:	d1840713          	addi	a4,s0,-744
   10484:	f8842783          	lw	a5,-120(s0)
   10488:	97ba                	add	a5,a5,a4
   1048a:	4605                	li	a2,1
   1048c:	85be                	mv	a1,a5
   1048e:	4505                	li	a0,1
   10490:	260010ef          	jal	ra,116f0 <write>
   10494:	f8842783          	lw	a5,-120(s0)
   10498:	f9078793          	addi	a5,a5,-112
   1049c:	97a2                	add	a5,a5,s0
   1049e:	d887c783          	lbu	a5,-632(a5)
   104a2:	f8f407a3          	sb	a5,-113(s0)
   104a6:	f8842783          	lw	a5,-120(s0)
   104aa:	2785                	addiw	a5,a5,1
   104ac:	f8f42423          	sw	a5,-120(s0)
   104b0:	f8842783          	lw	a5,-120(s0)
   104b4:	873e                	mv	a4,a5
   104b6:	f6042783          	lw	a5,-160(s0)
   104ba:	2701                	sext.w	a4,a4
   104bc:	2781                	sext.w	a5,a5
   104be:	faf740e3          	blt	a4,a5,1045e <parse_cmd+0x1a4>
   104c2:	bfa1                	j	1041a <parse_cmd+0x160>
   104c4:	0001                	nop
   104c6:	f6442783          	lw	a5,-156(s0)
   104ca:	853e                	mv	a0,a5
   104cc:	3c2010ef          	jal	ra,1188e <close>
   104d0:	aef1                	j	108ac <parse_cmd+0x5f2>
   104d2:	d0843783          	ld	a5,-760(s0)
   104d6:	0007c783          	lbu	a5,0(a5)
   104da:	873e                	mv	a4,a5
   104dc:	06500793          	li	a5,101
   104e0:	3af71e63          	bne	a4,a5,1089c <parse_cmd+0x5e2>
   104e4:	d0843783          	ld	a5,-760(s0)
   104e8:	0785                	addi	a5,a5,1
   104ea:	0007c783          	lbu	a5,0(a5)
   104ee:	873e                	mv	a4,a5
   104f0:	06400793          	li	a5,100
   104f4:	3af71463          	bne	a4,a5,1089c <parse_cmd+0x5e2>
   104f8:	d0843783          	ld	a5,-760(s0)
   104fc:	0789                	addi	a5,a5,2
   104fe:	0007c783          	lbu	a5,0(a5)
   10502:	873e                	mv	a4,a5
   10504:	06900793          	li	a5,105
   10508:	38f71a63          	bne	a4,a5,1089c <parse_cmd+0x5e2>
   1050c:	d0843783          	ld	a5,-760(s0)
   10510:	078d                	addi	a5,a5,3
   10512:	0007c783          	lbu	a5,0(a5)
   10516:	873e                	mv	a4,a5
   10518:	07400793          	li	a5,116
   1051c:	38f71063          	bne	a4,a5,1089c <parse_cmd+0x5e2>
   10520:	878a                	mv	a5,sp
   10522:	84be                	mv	s1,a5
   10524:	d0843783          	ld	a5,-760(s0)
   10528:	0791                	addi	a5,a5,4
   1052a:	d0f43423          	sd	a5,-760(s0)
   1052e:	a031                	j	1053a <parse_cmd+0x280>
   10530:	d0843783          	ld	a5,-760(s0)
   10534:	0785                	addi	a5,a5,1
   10536:	d0f43423          	sd	a5,-760(s0)
   1053a:	d0843783          	ld	a5,-760(s0)
   1053e:	0007c783          	lbu	a5,0(a5)
   10542:	873e                	mv	a4,a5
   10544:	02000793          	li	a5,32
   10548:	00f71763          	bne	a4,a5,10556 <parse_cmd+0x29c>
   1054c:	d0843783          	ld	a5,-760(s0)
   10550:	0007c783          	lbu	a5,0(a5)
   10554:	fff1                	bnez	a5,10530 <parse_cmd+0x276>
   10556:	d0843503          	ld	a0,-760(s0)
   1055a:	c13ff0ef          	jal	ra,1016c <get_param>
   1055e:	f4a43c23          	sd	a0,-168(s0)
   10562:	f5843503          	ld	a0,-168(s0)
   10566:	152010ef          	jal	ra,116b8 <strlen>
   1056a:	87aa                	mv	a5,a0
   1056c:	f4f42a23          	sw	a5,-172(s0)
   10570:	f5442783          	lw	a5,-172(s0)
   10574:	2785                	addiw	a5,a5,1
   10576:	2781                	sext.w	a5,a5
   10578:	873e                	mv	a4,a5
   1057a:	177d                	addi	a4,a4,-1
   1057c:	f4e43423          	sd	a4,-184(s0)
   10580:	873e                	mv	a4,a5
   10582:	cee43823          	sd	a4,-784(s0)
   10586:	ce043c23          	sd	zero,-776(s0)
   1058a:	cf043703          	ld	a4,-784(s0)
   1058e:	9375                	srli	a4,a4,0x3d
   10590:	cf843683          	ld	a3,-776(s0)
   10594:	068e                	slli	a3,a3,0x3
   10596:	c8d43c23          	sd	a3,-872(s0)
   1059a:	c9843683          	ld	a3,-872(s0)
   1059e:	8f55                	or	a4,a4,a3
   105a0:	c8e43c23          	sd	a4,-872(s0)
   105a4:	cf043703          	ld	a4,-784(s0)
   105a8:	070e                	slli	a4,a4,0x3
   105aa:	c8e43823          	sd	a4,-880(s0)
   105ae:	873e                	mv	a4,a5
   105b0:	cee43023          	sd	a4,-800(s0)
   105b4:	ce043423          	sd	zero,-792(s0)
   105b8:	ce043703          	ld	a4,-800(s0)
   105bc:	9375                	srli	a4,a4,0x3d
   105be:	ce843683          	ld	a3,-792(s0)
   105c2:	00369d93          	slli	s11,a3,0x3
   105c6:	01b76db3          	or	s11,a4,s11
   105ca:	ce043703          	ld	a4,-800(s0)
   105ce:	00371d13          	slli	s10,a4,0x3
   105d2:	07bd                	addi	a5,a5,15
   105d4:	8391                	srli	a5,a5,0x4
   105d6:	0792                	slli	a5,a5,0x4
   105d8:	40f10133          	sub	sp,sp,a5
   105dc:	878a                	mv	a5,sp
   105de:	87be                	mv	a5,a5
   105e0:	f4f43023          	sd	a5,-192(s0)
   105e4:	f8042223          	sw	zero,-124(s0)
   105e8:	a025                	j	10610 <parse_cmd+0x356>
   105ea:	f8442783          	lw	a5,-124(s0)
   105ee:	f5843703          	ld	a4,-168(s0)
   105f2:	97ba                	add	a5,a5,a4
   105f4:	0007c703          	lbu	a4,0(a5)
   105f8:	f4043683          	ld	a3,-192(s0)
   105fc:	f8442783          	lw	a5,-124(s0)
   10600:	97b6                	add	a5,a5,a3
   10602:	00e78023          	sb	a4,0(a5)
   10606:	f8442783          	lw	a5,-124(s0)
   1060a:	2785                	addiw	a5,a5,1
   1060c:	f8f42223          	sw	a5,-124(s0)
   10610:	f8442783          	lw	a5,-124(s0)
   10614:	873e                	mv	a4,a5
   10616:	f5442783          	lw	a5,-172(s0)
   1061a:	2701                	sext.w	a4,a4
   1061c:	2781                	sext.w	a5,a5
   1061e:	fcf746e3          	blt	a4,a5,105ea <parse_cmd+0x330>
   10622:	f4043703          	ld	a4,-192(s0)
   10626:	f5442783          	lw	a5,-172(s0)
   1062a:	97ba                	add	a5,a5,a4
   1062c:	00078023          	sb	zero,0(a5)
   10630:	f5442783          	lw	a5,-172(s0)
   10634:	d0843703          	ld	a4,-760(s0)
   10638:	97ba                	add	a5,a5,a4
   1063a:	d0f43423          	sd	a5,-760(s0)
   1063e:	a031                	j	1064a <parse_cmd+0x390>
   10640:	d0843783          	ld	a5,-760(s0)
   10644:	0785                	addi	a5,a5,1
   10646:	d0f43423          	sd	a5,-760(s0)
   1064a:	d0843783          	ld	a5,-760(s0)
   1064e:	0007c783          	lbu	a5,0(a5)
   10652:	873e                	mv	a4,a5
   10654:	02000793          	li	a5,32
   10658:	00f71763          	bne	a4,a5,10666 <parse_cmd+0x3ac>
   1065c:	d0843783          	ld	a5,-760(s0)
   10660:	0007c783          	lbu	a5,0(a5)
   10664:	fff1                	bnez	a5,10640 <parse_cmd+0x386>
   10666:	d0843503          	ld	a0,-760(s0)
   1066a:	b03ff0ef          	jal	ra,1016c <get_param>
   1066e:	f4a43c23          	sd	a0,-168(s0)
   10672:	f5843503          	ld	a0,-168(s0)
   10676:	042010ef          	jal	ra,116b8 <strlen>
   1067a:	87aa                	mv	a5,a0
   1067c:	f4f42a23          	sw	a5,-172(s0)
   10680:	f5442783          	lw	a5,-172(s0)
   10684:	2785                	addiw	a5,a5,1
   10686:	2781                	sext.w	a5,a5
   10688:	873e                	mv	a4,a5
   1068a:	177d                	addi	a4,a4,-1
   1068c:	f2e43c23          	sd	a4,-200(s0)
   10690:	873e                	mv	a4,a5
   10692:	cce43823          	sd	a4,-816(s0)
   10696:	cc043c23          	sd	zero,-808(s0)
   1069a:	cd043703          	ld	a4,-816(s0)
   1069e:	9375                	srli	a4,a4,0x3d
   106a0:	cd843683          	ld	a3,-808(s0)
   106a4:	00369c93          	slli	s9,a3,0x3
   106a8:	01976cb3          	or	s9,a4,s9
   106ac:	cd043703          	ld	a4,-816(s0)
   106b0:	00371c13          	slli	s8,a4,0x3
   106b4:	873e                	mv	a4,a5
   106b6:	cce43023          	sd	a4,-832(s0)
   106ba:	cc043423          	sd	zero,-824(s0)
   106be:	cc043703          	ld	a4,-832(s0)
   106c2:	9375                	srli	a4,a4,0x3d
   106c4:	cc843683          	ld	a3,-824(s0)
   106c8:	00369b93          	slli	s7,a3,0x3
   106cc:	01776bb3          	or	s7,a4,s7
   106d0:	cc043703          	ld	a4,-832(s0)
   106d4:	00371b13          	slli	s6,a4,0x3
   106d8:	07bd                	addi	a5,a5,15
   106da:	8391                	srli	a5,a5,0x4
   106dc:	0792                	slli	a5,a5,0x4
   106de:	40f10133          	sub	sp,sp,a5
   106e2:	878a                	mv	a5,sp
   106e4:	87be                	mv	a5,a5
   106e6:	f2f43823          	sd	a5,-208(s0)
   106ea:	f8042023          	sw	zero,-128(s0)
   106ee:	a025                	j	10716 <parse_cmd+0x45c>
   106f0:	f8042783          	lw	a5,-128(s0)
   106f4:	f5843703          	ld	a4,-168(s0)
   106f8:	97ba                	add	a5,a5,a4
   106fa:	0007c703          	lbu	a4,0(a5)
   106fe:	f3043683          	ld	a3,-208(s0)
   10702:	f8042783          	lw	a5,-128(s0)
   10706:	97b6                	add	a5,a5,a3
   10708:	00e78023          	sb	a4,0(a5)
   1070c:	f8042783          	lw	a5,-128(s0)
   10710:	2785                	addiw	a5,a5,1
   10712:	f8f42023          	sw	a5,-128(s0)
   10716:	f8042783          	lw	a5,-128(s0)
   1071a:	873e                	mv	a4,a5
   1071c:	f5442783          	lw	a5,-172(s0)
   10720:	2701                	sext.w	a4,a4
   10722:	2781                	sext.w	a5,a5
   10724:	fcf746e3          	blt	a4,a5,106f0 <parse_cmd+0x436>
   10728:	f3043703          	ld	a4,-208(s0)
   1072c:	f5442783          	lw	a5,-172(s0)
   10730:	97ba                	add	a5,a5,a4
   10732:	00078023          	sb	zero,0(a5)
   10736:	f5442783          	lw	a5,-172(s0)
   1073a:	d0843703          	ld	a4,-760(s0)
   1073e:	97ba                	add	a5,a5,a4
   10740:	d0f43423          	sd	a5,-760(s0)
   10744:	a031                	j	10750 <parse_cmd+0x496>
   10746:	d0843783          	ld	a5,-760(s0)
   1074a:	0785                	addi	a5,a5,1
   1074c:	d0f43423          	sd	a5,-760(s0)
   10750:	d0843783          	ld	a5,-760(s0)
   10754:	0007c783          	lbu	a5,0(a5)
   10758:	873e                	mv	a4,a5
   1075a:	02000793          	li	a5,32
   1075e:	00f71763          	bne	a4,a5,1076c <parse_cmd+0x4b2>
   10762:	d0843783          	ld	a5,-760(s0)
   10766:	0007c783          	lbu	a5,0(a5)
   1076a:	fff1                	bnez	a5,10746 <parse_cmd+0x48c>
   1076c:	d0843503          	ld	a0,-760(s0)
   10770:	a93ff0ef          	jal	ra,10202 <get_string>
   10774:	f4a43c23          	sd	a0,-168(s0)
   10778:	f5843503          	ld	a0,-168(s0)
   1077c:	73d000ef          	jal	ra,116b8 <strlen>
   10780:	87aa                	mv	a5,a0
   10782:	f4f42a23          	sw	a5,-172(s0)
   10786:	f5442783          	lw	a5,-172(s0)
   1078a:	2785                	addiw	a5,a5,1
   1078c:	2781                	sext.w	a5,a5
   1078e:	873e                	mv	a4,a5
   10790:	177d                	addi	a4,a4,-1
   10792:	f2e43423          	sd	a4,-216(s0)
   10796:	873e                	mv	a4,a5
   10798:	cae43823          	sd	a4,-848(s0)
   1079c:	ca043c23          	sd	zero,-840(s0)
   107a0:	cb043703          	ld	a4,-848(s0)
   107a4:	9375                	srli	a4,a4,0x3d
   107a6:	cb843683          	ld	a3,-840(s0)
   107aa:	00369a93          	slli	s5,a3,0x3
   107ae:	01576ab3          	or	s5,a4,s5
   107b2:	cb043703          	ld	a4,-848(s0)
   107b6:	00371a13          	slli	s4,a4,0x3
   107ba:	873e                	mv	a4,a5
   107bc:	cae43023          	sd	a4,-864(s0)
   107c0:	ca043423          	sd	zero,-856(s0)
   107c4:	ca043703          	ld	a4,-864(s0)
   107c8:	9375                	srli	a4,a4,0x3d
   107ca:	ca843683          	ld	a3,-856(s0)
   107ce:	00369993          	slli	s3,a3,0x3
   107d2:	013769b3          	or	s3,a4,s3
   107d6:	ca043703          	ld	a4,-864(s0)
   107da:	00371913          	slli	s2,a4,0x3
   107de:	07bd                	addi	a5,a5,15
   107e0:	8391                	srli	a5,a5,0x4
   107e2:	0792                	slli	a5,a5,0x4
   107e4:	40f10133          	sub	sp,sp,a5
   107e8:	878a                	mv	a5,sp
   107ea:	87be                	mv	a5,a5
   107ec:	f2f43023          	sd	a5,-224(s0)
   107f0:	f6042e23          	sw	zero,-132(s0)
   107f4:	a025                	j	1081c <parse_cmd+0x562>
   107f6:	f7c42783          	lw	a5,-132(s0)
   107fa:	f5843703          	ld	a4,-168(s0)
   107fe:	97ba                	add	a5,a5,a4
   10800:	0007c703          	lbu	a4,0(a5)
   10804:	f2043683          	ld	a3,-224(s0)
   10808:	f7c42783          	lw	a5,-132(s0)
   1080c:	97b6                	add	a5,a5,a3
   1080e:	00e78023          	sb	a4,0(a5)
   10812:	f7c42783          	lw	a5,-132(s0)
   10816:	2785                	addiw	a5,a5,1
   10818:	f6f42e23          	sw	a5,-132(s0)
   1081c:	f7c42783          	lw	a5,-132(s0)
   10820:	873e                	mv	a4,a5
   10822:	f5442783          	lw	a5,-172(s0)
   10826:	2701                	sext.w	a4,a4
   10828:	2781                	sext.w	a5,a5
   1082a:	fcf746e3          	blt	a4,a5,107f6 <parse_cmd+0x53c>
   1082e:	f2043703          	ld	a4,-224(s0)
   10832:	f5442783          	lw	a5,-172(s0)
   10836:	97ba                	add	a5,a5,a4
   10838:	00078023          	sb	zero,0(a5)
   1083c:	f5442783          	lw	a5,-172(s0)
   10840:	d0843703          	ld	a4,-760(s0)
   10844:	97ba                	add	a5,a5,a4
   10846:	d0f43423          	sd	a5,-760(s0)
   1084a:	f3043503          	ld	a0,-208(s0)
   1084e:	89fff0ef          	jal	ra,100ec <atoi>
   10852:	87aa                	mv	a5,a0
   10854:	f0f42e23          	sw	a5,-228(s0)
   10858:	458d                	li	a1,3
   1085a:	f4043503          	ld	a0,-192(s0)
   1085e:	000010ef          	jal	ra,1185e <open>
   10862:	87aa                	mv	a5,a0
   10864:	f0f42c23          	sw	a5,-232(s0)
   10868:	f1c42703          	lw	a4,-228(s0)
   1086c:	f1842783          	lw	a5,-232(s0)
   10870:	4601                	li	a2,0
   10872:	85ba                	mv	a1,a4
   10874:	853e                	mv	a0,a5
   10876:	04a010ef          	jal	ra,118c0 <lseek>
   1087a:	f5442703          	lw	a4,-172(s0)
   1087e:	f1842783          	lw	a5,-232(s0)
   10882:	863a                	mv	a2,a4
   10884:	f2043583          	ld	a1,-224(s0)
   10888:	853e                	mv	a0,a5
   1088a:	667000ef          	jal	ra,116f0 <write>
   1088e:	f1842783          	lw	a5,-232(s0)
   10892:	853e                	mv	a0,a5
   10894:	7fb000ef          	jal	ra,1188e <close>
   10898:	8126                	mv	sp,s1
   1089a:	a809                	j	108ac <parse_cmd+0x5f2>
   1089c:	d0843583          	ld	a1,-760(s0)
   108a0:	00001517          	auipc	a0,0x1
   108a4:	0a050513          	addi	a0,a0,160 # 11940 <lseek+0x80>
   108a8:	547000ef          	jal	ra,115ee <printf>
   108ac:	c9040113          	addi	sp,s0,-880
   108b0:	36813083          	ld	ra,872(sp)
   108b4:	36013403          	ld	s0,864(sp)
   108b8:	35813483          	ld	s1,856(sp)
   108bc:	35013903          	ld	s2,848(sp)
   108c0:	34813983          	ld	s3,840(sp)
   108c4:	34013a03          	ld	s4,832(sp)
   108c8:	33813a83          	ld	s5,824(sp)
   108cc:	33013b03          	ld	s6,816(sp)
   108d0:	32813b83          	ld	s7,808(sp)
   108d4:	32013c03          	ld	s8,800(sp)
   108d8:	31813c83          	ld	s9,792(sp)
   108dc:	31013d03          	ld	s10,784(sp)
   108e0:	30813d83          	ld	s11,776(sp)
   108e4:	37010113          	addi	sp,sp,880
   108e8:	8082                	ret

00000000000108ea <main>:
   108ea:	7135                	addi	sp,sp,-160
   108ec:	ed06                	sd	ra,152(sp)
   108ee:	e922                	sd	s0,144(sp)
   108f0:	1100                	addi	s0,sp,160
   108f2:	463d                	li	a2,15
   108f4:	00001597          	auipc	a1,0x1
   108f8:	06458593          	addi	a1,a1,100 # 11958 <lseek+0x98>
   108fc:	4505                	li	a0,1
   108fe:	5f3000ef          	jal	ra,116f0 <write>
   10902:	463d                	li	a2,15
   10904:	00001597          	auipc	a1,0x1
   10908:	06458593          	addi	a1,a1,100 # 11968 <lseek+0xa8>
   1090c:	4509                	li	a0,2
   1090e:	5e3000ef          	jal	ra,116f0 <write>
   10912:	fe042623          	sw	zero,-20(s0)
   10916:	00001517          	auipc	a0,0x1
   1091a:	06250513          	addi	a0,a0,98 # 11978 <lseek+0xb8>
   1091e:	4d1000ef          	jal	ra,115ee <printf>
   10922:	fe840793          	addi	a5,s0,-24
   10926:	4605                	li	a2,1
   10928:	85be                	mv	a1,a5
   1092a:	4501                	li	a0,0
   1092c:	6a3000ef          	jal	ra,117ce <read>
   10930:	fe844783          	lbu	a5,-24(s0)
   10934:	873e                	mv	a4,a5
   10936:	47b5                	li	a5,13
   10938:	00f71b63          	bne	a4,a5,1094e <main+0x64>
   1093c:	4605                	li	a2,1
   1093e:	00001597          	auipc	a1,0x1
   10942:	fd258593          	addi	a1,a1,-46 # 11910 <lseek+0x50>
   10946:	4505                	li	a0,1
   10948:	5a9000ef          	jal	ra,116f0 <write>
   1094c:	a81d                	j	10982 <main+0x98>
   1094e:	fe844783          	lbu	a5,-24(s0)
   10952:	873e                	mv	a4,a5
   10954:	07f00793          	li	a5,127
   10958:	02f71563          	bne	a4,a5,10982 <main+0x98>
   1095c:	fec42783          	lw	a5,-20(s0)
   10960:	2781                	sext.w	a5,a5
   10962:	08f05163          	blez	a5,109e4 <main+0xfa>
   10966:	460d                	li	a2,3
   10968:	00001597          	auipc	a1,0x1
   1096c:	02858593          	addi	a1,a1,40 # 11990 <lseek+0xd0>
   10970:	4505                	li	a0,1
   10972:	57f000ef          	jal	ra,116f0 <write>
   10976:	fec42783          	lw	a5,-20(s0)
   1097a:	37fd                	addiw	a5,a5,-1
   1097c:	fef42623          	sw	a5,-20(s0)
   10980:	a095                	j	109e4 <main+0xfa>
   10982:	fe840793          	addi	a5,s0,-24
   10986:	4605                	li	a2,1
   10988:	85be                	mv	a1,a5
   1098a:	4505                	li	a0,1
   1098c:	565000ef          	jal	ra,116f0 <write>
   10990:	fe844783          	lbu	a5,-24(s0)
   10994:	873e                	mv	a4,a5
   10996:	47b5                	li	a5,13
   10998:	02f71963          	bne	a4,a5,109ca <main+0xe0>
   1099c:	fec42783          	lw	a5,-20(s0)
   109a0:	17c1                	addi	a5,a5,-16
   109a2:	97a2                	add	a5,a5,s0
   109a4:	f6078c23          	sb	zero,-136(a5)
   109a8:	fec42703          	lw	a4,-20(s0)
   109ac:	f6840793          	addi	a5,s0,-152
   109b0:	85ba                	mv	a1,a4
   109b2:	853e                	mv	a0,a5
   109b4:	907ff0ef          	jal	ra,102ba <parse_cmd>
   109b8:	fe042623          	sw	zero,-20(s0)
   109bc:	00001517          	auipc	a0,0x1
   109c0:	fbc50513          	addi	a0,a0,-68 # 11978 <lseek+0xb8>
   109c4:	42b000ef          	jal	ra,115ee <printf>
   109c8:	bfa9                	j	10922 <main+0x38>
   109ca:	fec42783          	lw	a5,-20(s0)
   109ce:	0017871b          	addiw	a4,a5,1
   109d2:	fee42623          	sw	a4,-20(s0)
   109d6:	fe844703          	lbu	a4,-24(s0)
   109da:	17c1                	addi	a5,a5,-16
   109dc:	97a2                	add	a5,a5,s0
   109de:	f6e78c23          	sb	a4,-136(a5)
   109e2:	b781                	j	10922 <main+0x38>
   109e4:	0001                	nop
   109e6:	bf35                	j	10922 <main+0x38>

00000000000109e8 <putc>:
   109e8:	1101                	addi	sp,sp,-32
   109ea:	ec22                	sd	s0,24(sp)
   109ec:	1000                	addi	s0,sp,32
   109ee:	87aa                	mv	a5,a0
   109f0:	fef42623          	sw	a5,-20(s0)
   109f4:	00003797          	auipc	a5,0x3
   109f8:	ff478793          	addi	a5,a5,-12 # 139e8 <tail>
   109fc:	439c                	lw	a5,0(a5)
   109fe:	0017871b          	addiw	a4,a5,1
   10a02:	0007069b          	sext.w	a3,a4
   10a06:	00003717          	auipc	a4,0x3
   10a0a:	fe270713          	addi	a4,a4,-30 # 139e8 <tail>
   10a0e:	c314                	sw	a3,0(a4)
   10a10:	fec42703          	lw	a4,-20(s0)
   10a14:	0ff77713          	zext.b	a4,a4
   10a18:	00003697          	auipc	a3,0x3
   10a1c:	fd868693          	addi	a3,a3,-40 # 139f0 <buffer>
   10a20:	97b6                	add	a5,a5,a3
   10a22:	00e78023          	sb	a4,0(a5)
   10a26:	fec42783          	lw	a5,-20(s0)
   10a2a:	0ff7f793          	zext.b	a5,a5
   10a2e:	2781                	sext.w	a5,a5
   10a30:	853e                	mv	a0,a5
   10a32:	6462                	ld	s0,24(sp)
   10a34:	6105                	addi	sp,sp,32
   10a36:	8082                	ret

0000000000010a38 <isspace>:
   10a38:	1101                	addi	sp,sp,-32
   10a3a:	ec22                	sd	s0,24(sp)
   10a3c:	1000                	addi	s0,sp,32
   10a3e:	87aa                	mv	a5,a0
   10a40:	fef42623          	sw	a5,-20(s0)
   10a44:	fec42783          	lw	a5,-20(s0)
   10a48:	0007871b          	sext.w	a4,a5
   10a4c:	02000793          	li	a5,32
   10a50:	02f70063          	beq	a4,a5,10a70 <isspace+0x38>
   10a54:	fec42783          	lw	a5,-20(s0)
   10a58:	0007871b          	sext.w	a4,a5
   10a5c:	47a1                	li	a5,8
   10a5e:	00e7db63          	bge	a5,a4,10a74 <isspace+0x3c>
   10a62:	fec42783          	lw	a5,-20(s0)
   10a66:	0007871b          	sext.w	a4,a5
   10a6a:	47b5                	li	a5,13
   10a6c:	00e7c463          	blt	a5,a4,10a74 <isspace+0x3c>
   10a70:	4785                	li	a5,1
   10a72:	a011                	j	10a76 <isspace+0x3e>
   10a74:	4781                	li	a5,0
   10a76:	853e                	mv	a0,a5
   10a78:	6462                	ld	s0,24(sp)
   10a7a:	6105                	addi	sp,sp,32
   10a7c:	8082                	ret

0000000000010a7e <strtol>:
   10a7e:	715d                	addi	sp,sp,-80
   10a80:	e486                	sd	ra,72(sp)
   10a82:	e0a2                	sd	s0,64(sp)
   10a84:	0880                	addi	s0,sp,80
   10a86:	fca43423          	sd	a0,-56(s0)
   10a8a:	fcb43023          	sd	a1,-64(s0)
   10a8e:	87b2                	mv	a5,a2
   10a90:	faf42e23          	sw	a5,-68(s0)
   10a94:	fe043423          	sd	zero,-24(s0)
   10a98:	fe0403a3          	sb	zero,-25(s0)
   10a9c:	fc843783          	ld	a5,-56(s0)
   10aa0:	fcf43c23          	sd	a5,-40(s0)
   10aa4:	a031                	j	10ab0 <strtol+0x32>
   10aa6:	fd843783          	ld	a5,-40(s0)
   10aaa:	0785                	addi	a5,a5,1
   10aac:	fcf43c23          	sd	a5,-40(s0)
   10ab0:	fd843783          	ld	a5,-40(s0)
   10ab4:	0007c783          	lbu	a5,0(a5)
   10ab8:	2781                	sext.w	a5,a5
   10aba:	853e                	mv	a0,a5
   10abc:	f7dff0ef          	jal	ra,10a38 <isspace>
   10ac0:	87aa                	mv	a5,a0
   10ac2:	f3f5                	bnez	a5,10aa6 <strtol+0x28>
   10ac4:	fd843783          	ld	a5,-40(s0)
   10ac8:	0007c783          	lbu	a5,0(a5)
   10acc:	873e                	mv	a4,a5
   10ace:	02d00793          	li	a5,45
   10ad2:	00f71b63          	bne	a4,a5,10ae8 <strtol+0x6a>
   10ad6:	4785                	li	a5,1
   10ad8:	fef403a3          	sb	a5,-25(s0)
   10adc:	fd843783          	ld	a5,-40(s0)
   10ae0:	0785                	addi	a5,a5,1
   10ae2:	fcf43c23          	sd	a5,-40(s0)
   10ae6:	a839                	j	10b04 <strtol+0x86>
   10ae8:	fd843783          	ld	a5,-40(s0)
   10aec:	0007c783          	lbu	a5,0(a5)
   10af0:	873e                	mv	a4,a5
   10af2:	02b00793          	li	a5,43
   10af6:	00f71763          	bne	a4,a5,10b04 <strtol+0x86>
   10afa:	fd843783          	ld	a5,-40(s0)
   10afe:	0785                	addi	a5,a5,1
   10b00:	fcf43c23          	sd	a5,-40(s0)
   10b04:	fbc42783          	lw	a5,-68(s0)
   10b08:	2781                	sext.w	a5,a5
   10b0a:	e3ad                	bnez	a5,10b6c <strtol+0xee>
   10b0c:	fd843783          	ld	a5,-40(s0)
   10b10:	0007c783          	lbu	a5,0(a5)
   10b14:	873e                	mv	a4,a5
   10b16:	03000793          	li	a5,48
   10b1a:	04f71663          	bne	a4,a5,10b66 <strtol+0xe8>
   10b1e:	fd843783          	ld	a5,-40(s0)
   10b22:	0785                	addi	a5,a5,1
   10b24:	fcf43c23          	sd	a5,-40(s0)
   10b28:	fd843783          	ld	a5,-40(s0)
   10b2c:	0007c783          	lbu	a5,0(a5)
   10b30:	873e                	mv	a4,a5
   10b32:	07800793          	li	a5,120
   10b36:	00f70b63          	beq	a4,a5,10b4c <strtol+0xce>
   10b3a:	fd843783          	ld	a5,-40(s0)
   10b3e:	0007c783          	lbu	a5,0(a5)
   10b42:	873e                	mv	a4,a5
   10b44:	05800793          	li	a5,88
   10b48:	00f71b63          	bne	a4,a5,10b5e <strtol+0xe0>
   10b4c:	47c1                	li	a5,16
   10b4e:	faf42e23          	sw	a5,-68(s0)
   10b52:	fd843783          	ld	a5,-40(s0)
   10b56:	0785                	addi	a5,a5,1
   10b58:	fcf43c23          	sd	a5,-40(s0)
   10b5c:	a801                	j	10b6c <strtol+0xee>
   10b5e:	47a1                	li	a5,8
   10b60:	faf42e23          	sw	a5,-68(s0)
   10b64:	a021                	j	10b6c <strtol+0xee>
   10b66:	47a9                	li	a5,10
   10b68:	faf42e23          	sw	a5,-68(s0)
   10b6c:	fd843783          	ld	a5,-40(s0)
   10b70:	0007c783          	lbu	a5,0(a5)
   10b74:	873e                	mv	a4,a5
   10b76:	02f00793          	li	a5,47
   10b7a:	02e7f563          	bgeu	a5,a4,10ba4 <strtol+0x126>
   10b7e:	fd843783          	ld	a5,-40(s0)
   10b82:	0007c783          	lbu	a5,0(a5)
   10b86:	873e                	mv	a4,a5
   10b88:	03900793          	li	a5,57
   10b8c:	00e7ec63          	bltu	a5,a4,10ba4 <strtol+0x126>
   10b90:	fd843783          	ld	a5,-40(s0)
   10b94:	0007c783          	lbu	a5,0(a5)
   10b98:	2781                	sext.w	a5,a5
   10b9a:	fd07879b          	addiw	a5,a5,-48
   10b9e:	fcf42a23          	sw	a5,-44(s0)
   10ba2:	a885                	j	10c12 <strtol+0x194>
   10ba4:	fd843783          	ld	a5,-40(s0)
   10ba8:	0007c783          	lbu	a5,0(a5)
   10bac:	873e                	mv	a4,a5
   10bae:	06000793          	li	a5,96
   10bb2:	02e7f563          	bgeu	a5,a4,10bdc <strtol+0x15e>
   10bb6:	fd843783          	ld	a5,-40(s0)
   10bba:	0007c783          	lbu	a5,0(a5)
   10bbe:	873e                	mv	a4,a5
   10bc0:	07a00793          	li	a5,122
   10bc4:	00e7ec63          	bltu	a5,a4,10bdc <strtol+0x15e>
   10bc8:	fd843783          	ld	a5,-40(s0)
   10bcc:	0007c783          	lbu	a5,0(a5)
   10bd0:	2781                	sext.w	a5,a5
   10bd2:	fa97879b          	addiw	a5,a5,-87
   10bd6:	fcf42a23          	sw	a5,-44(s0)
   10bda:	a825                	j	10c12 <strtol+0x194>
   10bdc:	fd843783          	ld	a5,-40(s0)
   10be0:	0007c783          	lbu	a5,0(a5)
   10be4:	873e                	mv	a4,a5
   10be6:	04000793          	li	a5,64
   10bea:	04e7ff63          	bgeu	a5,a4,10c48 <strtol+0x1ca>
   10bee:	fd843783          	ld	a5,-40(s0)
   10bf2:	0007c783          	lbu	a5,0(a5)
   10bf6:	873e                	mv	a4,a5
   10bf8:	05a00793          	li	a5,90
   10bfc:	04e7e663          	bltu	a5,a4,10c48 <strtol+0x1ca>
   10c00:	fd843783          	ld	a5,-40(s0)
   10c04:	0007c783          	lbu	a5,0(a5)
   10c08:	2781                	sext.w	a5,a5
   10c0a:	fc97879b          	addiw	a5,a5,-55
   10c0e:	fcf42a23          	sw	a5,-44(s0)
   10c12:	fd442783          	lw	a5,-44(s0)
   10c16:	873e                	mv	a4,a5
   10c18:	fbc42783          	lw	a5,-68(s0)
   10c1c:	2701                	sext.w	a4,a4
   10c1e:	2781                	sext.w	a5,a5
   10c20:	02f75363          	bge	a4,a5,10c46 <strtol+0x1c8>
   10c24:	fbc42703          	lw	a4,-68(s0)
   10c28:	fe843783          	ld	a5,-24(s0)
   10c2c:	02f70733          	mul	a4,a4,a5
   10c30:	fd442783          	lw	a5,-44(s0)
   10c34:	97ba                	add	a5,a5,a4
   10c36:	fef43423          	sd	a5,-24(s0)
   10c3a:	fd843783          	ld	a5,-40(s0)
   10c3e:	0785                	addi	a5,a5,1
   10c40:	fcf43c23          	sd	a5,-40(s0)
   10c44:	b725                	j	10b6c <strtol+0xee>
   10c46:	0001                	nop
   10c48:	fc043783          	ld	a5,-64(s0)
   10c4c:	c791                	beqz	a5,10c58 <strtol+0x1da>
   10c4e:	fc043783          	ld	a5,-64(s0)
   10c52:	fd843703          	ld	a4,-40(s0)
   10c56:	e398                	sd	a4,0(a5)
   10c58:	fe744783          	lbu	a5,-25(s0)
   10c5c:	0ff7f793          	zext.b	a5,a5
   10c60:	c791                	beqz	a5,10c6c <strtol+0x1ee>
   10c62:	fe843783          	ld	a5,-24(s0)
   10c66:	40f007b3          	neg	a5,a5
   10c6a:	a019                	j	10c70 <strtol+0x1f2>
   10c6c:	fe843783          	ld	a5,-24(s0)
   10c70:	853e                	mv	a0,a5
   10c72:	60a6                	ld	ra,72(sp)
   10c74:	6406                	ld	s0,64(sp)
   10c76:	6161                	addi	sp,sp,80
   10c78:	8082                	ret

0000000000010c7a <puts_wo_nl>:
   10c7a:	7179                	addi	sp,sp,-48
   10c7c:	f406                	sd	ra,40(sp)
   10c7e:	f022                	sd	s0,32(sp)
   10c80:	1800                	addi	s0,sp,48
   10c82:	fca43c23          	sd	a0,-40(s0)
   10c86:	fcb43823          	sd	a1,-48(s0)
   10c8a:	fd043783          	ld	a5,-48(s0)
   10c8e:	e799                	bnez	a5,10c9c <puts_wo_nl+0x22>
   10c90:	00001797          	auipc	a5,0x1
   10c94:	d0878793          	addi	a5,a5,-760 # 11998 <lseek+0xd8>
   10c98:	fcf43823          	sd	a5,-48(s0)
   10c9c:	fd043783          	ld	a5,-48(s0)
   10ca0:	fef43423          	sd	a5,-24(s0)
   10ca4:	a839                	j	10cc2 <puts_wo_nl+0x48>
   10ca6:	fe843783          	ld	a5,-24(s0)
   10caa:	00178713          	addi	a4,a5,1
   10cae:	fee43423          	sd	a4,-24(s0)
   10cb2:	0007c783          	lbu	a5,0(a5)
   10cb6:	0007871b          	sext.w	a4,a5
   10cba:	fd843783          	ld	a5,-40(s0)
   10cbe:	853a                	mv	a0,a4
   10cc0:	9782                	jalr	a5
   10cc2:	fe843783          	ld	a5,-24(s0)
   10cc6:	0007c783          	lbu	a5,0(a5)
   10cca:	fff1                	bnez	a5,10ca6 <puts_wo_nl+0x2c>
   10ccc:	fe843703          	ld	a4,-24(s0)
   10cd0:	fd043783          	ld	a5,-48(s0)
   10cd4:	40f707b3          	sub	a5,a4,a5
   10cd8:	2781                	sext.w	a5,a5
   10cda:	853e                	mv	a0,a5
   10cdc:	70a2                	ld	ra,40(sp)
   10cde:	7402                	ld	s0,32(sp)
   10ce0:	6145                	addi	sp,sp,48
   10ce2:	8082                	ret

0000000000010ce4 <print_dec_int>:
   10ce4:	7159                	addi	sp,sp,-112
   10ce6:	f486                	sd	ra,104(sp)
   10ce8:	f0a2                	sd	s0,96(sp)
   10cea:	1880                	addi	s0,sp,112
   10cec:	faa43423          	sd	a0,-88(s0)
   10cf0:	fab43023          	sd	a1,-96(s0)
   10cf4:	87b2                	mv	a5,a2
   10cf6:	f8d43823          	sd	a3,-112(s0)
   10cfa:	f8f40fa3          	sb	a5,-97(s0)
   10cfe:	f9f44783          	lbu	a5,-97(s0)
   10d02:	0ff7f793          	zext.b	a5,a5
   10d06:	c38d                	beqz	a5,10d28 <print_dec_int+0x44>
   10d08:	fa043703          	ld	a4,-96(s0)
   10d0c:	57fd                	li	a5,-1
   10d0e:	17fe                	slli	a5,a5,0x3f
   10d10:	00f71c63          	bne	a4,a5,10d28 <print_dec_int+0x44>
   10d14:	00001597          	auipc	a1,0x1
   10d18:	c8c58593          	addi	a1,a1,-884 # 119a0 <lseek+0xe0>
   10d1c:	fa843503          	ld	a0,-88(s0)
   10d20:	f5bff0ef          	jal	ra,10c7a <puts_wo_nl>
   10d24:	87aa                	mv	a5,a0
   10d26:	a415                	j	10f4a <print_dec_int+0x266>
   10d28:	f9043783          	ld	a5,-112(s0)
   10d2c:	47dc                	lw	a5,12(a5)
   10d2e:	e791                	bnez	a5,10d3a <print_dec_int+0x56>
   10d30:	fa043783          	ld	a5,-96(s0)
   10d34:	e399                	bnez	a5,10d3a <print_dec_int+0x56>
   10d36:	4781                	li	a5,0
   10d38:	ac09                	j	10f4a <print_dec_int+0x266>
   10d3a:	fe0407a3          	sb	zero,-17(s0)
   10d3e:	f9f44783          	lbu	a5,-97(s0)
   10d42:	0ff7f793          	zext.b	a5,a5
   10d46:	cf91                	beqz	a5,10d62 <print_dec_int+0x7e>
   10d48:	fa043783          	ld	a5,-96(s0)
   10d4c:	0007db63          	bgez	a5,10d62 <print_dec_int+0x7e>
   10d50:	4785                	li	a5,1
   10d52:	fef407a3          	sb	a5,-17(s0)
   10d56:	fa043783          	ld	a5,-96(s0)
   10d5a:	40f007b3          	neg	a5,a5
   10d5e:	faf43023          	sd	a5,-96(s0)
   10d62:	fe042423          	sw	zero,-24(s0)
   10d66:	f9f44783          	lbu	a5,-97(s0)
   10d6a:	0ff7f793          	zext.b	a5,a5
   10d6e:	c395                	beqz	a5,10d92 <print_dec_int+0xae>
   10d70:	fef44783          	lbu	a5,-17(s0)
   10d74:	0ff7f793          	zext.b	a5,a5
   10d78:	eb99                	bnez	a5,10d8e <print_dec_int+0xaa>
   10d7a:	f9043783          	ld	a5,-112(s0)
   10d7e:	0057c783          	lbu	a5,5(a5)
   10d82:	e791                	bnez	a5,10d8e <print_dec_int+0xaa>
   10d84:	f9043783          	ld	a5,-112(s0)
   10d88:	0047c783          	lbu	a5,4(a5)
   10d8c:	c399                	beqz	a5,10d92 <print_dec_int+0xae>
   10d8e:	4785                	li	a5,1
   10d90:	a011                	j	10d94 <print_dec_int+0xb0>
   10d92:	4781                	li	a5,0
   10d94:	fcf40ba3          	sb	a5,-41(s0)
   10d98:	fd744783          	lbu	a5,-41(s0)
   10d9c:	8b85                	andi	a5,a5,1
   10d9e:	fcf40ba3          	sb	a5,-41(s0)
   10da2:	fa043703          	ld	a4,-96(s0)
   10da6:	47a9                	li	a5,10
   10da8:	02f777b3          	remu	a5,a4,a5
   10dac:	0ff7f713          	zext.b	a4,a5
   10db0:	fe842783          	lw	a5,-24(s0)
   10db4:	0017869b          	addiw	a3,a5,1
   10db8:	fed42423          	sw	a3,-24(s0)
   10dbc:	0307071b          	addiw	a4,a4,48
   10dc0:	0ff77713          	zext.b	a4,a4
   10dc4:	17c1                	addi	a5,a5,-16
   10dc6:	97a2                	add	a5,a5,s0
   10dc8:	fce78423          	sb	a4,-56(a5)
   10dcc:	fa043703          	ld	a4,-96(s0)
   10dd0:	47a9                	li	a5,10
   10dd2:	02f757b3          	divu	a5,a4,a5
   10dd6:	faf43023          	sd	a5,-96(s0)
   10dda:	fa043783          	ld	a5,-96(s0)
   10dde:	f3f1                	bnez	a5,10da2 <print_dec_int+0xbe>
   10de0:	f9043783          	ld	a5,-112(s0)
   10de4:	47dc                	lw	a5,12(a5)
   10de6:	873e                	mv	a4,a5
   10de8:	57fd                	li	a5,-1
   10dea:	00f71d63          	bne	a4,a5,10e04 <print_dec_int+0x120>
   10dee:	f9043783          	ld	a5,-112(s0)
   10df2:	0037c783          	lbu	a5,3(a5)
   10df6:	c799                	beqz	a5,10e04 <print_dec_int+0x120>
   10df8:	f9043783          	ld	a5,-112(s0)
   10dfc:	4798                	lw	a4,8(a5)
   10dfe:	f9043783          	ld	a5,-112(s0)
   10e02:	c7d8                	sw	a4,12(a5)
   10e04:	fe042223          	sw	zero,-28(s0)
   10e08:	f9043783          	ld	a5,-112(s0)
   10e0c:	4798                	lw	a4,8(a5)
   10e0e:	fe842783          	lw	a5,-24(s0)
   10e12:	fcf42823          	sw	a5,-48(s0)
   10e16:	f9043783          	ld	a5,-112(s0)
   10e1a:	47dc                	lw	a5,12(a5)
   10e1c:	fcf42623          	sw	a5,-52(s0)
   10e20:	fd042783          	lw	a5,-48(s0)
   10e24:	85be                	mv	a1,a5
   10e26:	fcc42783          	lw	a5,-52(s0)
   10e2a:	863e                	mv	a2,a5
   10e2c:	0006069b          	sext.w	a3,a2
   10e30:	0005879b          	sext.w	a5,a1
   10e34:	00f6d363          	bge	a3,a5,10e3a <print_dec_int+0x156>
   10e38:	862e                	mv	a2,a1
   10e3a:	0006079b          	sext.w	a5,a2
   10e3e:	40f707bb          	subw	a5,a4,a5
   10e42:	0007871b          	sext.w	a4,a5
   10e46:	fd744783          	lbu	a5,-41(s0)
   10e4a:	2781                	sext.w	a5,a5
   10e4c:	40f707bb          	subw	a5,a4,a5
   10e50:	fef42023          	sw	a5,-32(s0)
   10e54:	a005                	j	10e74 <print_dec_int+0x190>
   10e56:	fa843783          	ld	a5,-88(s0)
   10e5a:	02000513          	li	a0,32
   10e5e:	9782                	jalr	a5
   10e60:	fe442783          	lw	a5,-28(s0)
   10e64:	2785                	addiw	a5,a5,1
   10e66:	fef42223          	sw	a5,-28(s0)
   10e6a:	fe042783          	lw	a5,-32(s0)
   10e6e:	37fd                	addiw	a5,a5,-1
   10e70:	fef42023          	sw	a5,-32(s0)
   10e74:	fe042783          	lw	a5,-32(s0)
   10e78:	2781                	sext.w	a5,a5
   10e7a:	fcf04ee3          	bgtz	a5,10e56 <print_dec_int+0x172>
   10e7e:	fd744783          	lbu	a5,-41(s0)
   10e82:	0ff7f793          	zext.b	a5,a5
   10e86:	cf85                	beqz	a5,10ebe <print_dec_int+0x1da>
   10e88:	fef44783          	lbu	a5,-17(s0)
   10e8c:	0ff7f793          	zext.b	a5,a5
   10e90:	c781                	beqz	a5,10e98 <print_dec_int+0x1b4>
   10e92:	02d00793          	li	a5,45
   10e96:	a819                	j	10eac <print_dec_int+0x1c8>
   10e98:	f9043783          	ld	a5,-112(s0)
   10e9c:	0057c783          	lbu	a5,5(a5)
   10ea0:	c781                	beqz	a5,10ea8 <print_dec_int+0x1c4>
   10ea2:	02b00793          	li	a5,43
   10ea6:	a019                	j	10eac <print_dec_int+0x1c8>
   10ea8:	02000793          	li	a5,32
   10eac:	fa843703          	ld	a4,-88(s0)
   10eb0:	853e                	mv	a0,a5
   10eb2:	9702                	jalr	a4
   10eb4:	fe442783          	lw	a5,-28(s0)
   10eb8:	2785                	addiw	a5,a5,1
   10eba:	fef42223          	sw	a5,-28(s0)
   10ebe:	fe842783          	lw	a5,-24(s0)
   10ec2:	fcf42e23          	sw	a5,-36(s0)
   10ec6:	a005                	j	10ee6 <print_dec_int+0x202>
   10ec8:	fa843783          	ld	a5,-88(s0)
   10ecc:	03000513          	li	a0,48
   10ed0:	9782                	jalr	a5
   10ed2:	fe442783          	lw	a5,-28(s0)
   10ed6:	2785                	addiw	a5,a5,1
   10ed8:	fef42223          	sw	a5,-28(s0)
   10edc:	fdc42783          	lw	a5,-36(s0)
   10ee0:	2785                	addiw	a5,a5,1
   10ee2:	fcf42e23          	sw	a5,-36(s0)
   10ee6:	f9043783          	ld	a5,-112(s0)
   10eea:	47d8                	lw	a4,12(a5)
   10eec:	fd744783          	lbu	a5,-41(s0)
   10ef0:	2781                	sext.w	a5,a5
   10ef2:	40f707bb          	subw	a5,a4,a5
   10ef6:	0007871b          	sext.w	a4,a5
   10efa:	fdc42783          	lw	a5,-36(s0)
   10efe:	2781                	sext.w	a5,a5
   10f00:	fce7c4e3          	blt	a5,a4,10ec8 <print_dec_int+0x1e4>
   10f04:	fe842783          	lw	a5,-24(s0)
   10f08:	37fd                	addiw	a5,a5,-1
   10f0a:	fcf42c23          	sw	a5,-40(s0)
   10f0e:	a03d                	j	10f3c <print_dec_int+0x258>
   10f10:	fd842783          	lw	a5,-40(s0)
   10f14:	17c1                	addi	a5,a5,-16
   10f16:	97a2                	add	a5,a5,s0
   10f18:	fc87c783          	lbu	a5,-56(a5)
   10f1c:	0007871b          	sext.w	a4,a5
   10f20:	fa843783          	ld	a5,-88(s0)
   10f24:	853a                	mv	a0,a4
   10f26:	9782                	jalr	a5
   10f28:	fe442783          	lw	a5,-28(s0)
   10f2c:	2785                	addiw	a5,a5,1
   10f2e:	fef42223          	sw	a5,-28(s0)
   10f32:	fd842783          	lw	a5,-40(s0)
   10f36:	37fd                	addiw	a5,a5,-1
   10f38:	fcf42c23          	sw	a5,-40(s0)
   10f3c:	fd842783          	lw	a5,-40(s0)
   10f40:	2781                	sext.w	a5,a5
   10f42:	fc07d7e3          	bgez	a5,10f10 <print_dec_int+0x22c>
   10f46:	fe442783          	lw	a5,-28(s0)
   10f4a:	853e                	mv	a0,a5
   10f4c:	70a6                	ld	ra,104(sp)
   10f4e:	7406                	ld	s0,96(sp)
   10f50:	6165                	addi	sp,sp,112
   10f52:	8082                	ret

0000000000010f54 <vprintfmt>:
   10f54:	7131                	addi	sp,sp,-192
   10f56:	fd06                	sd	ra,184(sp)
   10f58:	f922                	sd	s0,176(sp)
   10f5a:	0180                	addi	s0,sp,192
   10f5c:	f4a43c23          	sd	a0,-168(s0)
   10f60:	f4b43823          	sd	a1,-176(s0)
   10f64:	f4c43423          	sd	a2,-184(s0)
   10f68:	f8043023          	sd	zero,-128(s0)
   10f6c:	f8043423          	sd	zero,-120(s0)
   10f70:	fe042623          	sw	zero,-20(s0)
   10f74:	a585                	j	115d4 <vprintfmt+0x680>
   10f76:	f8044783          	lbu	a5,-128(s0)
   10f7a:	60078563          	beqz	a5,11584 <vprintfmt+0x630>
   10f7e:	f5043783          	ld	a5,-176(s0)
   10f82:	0007c783          	lbu	a5,0(a5)
   10f86:	873e                	mv	a4,a5
   10f88:	02300793          	li	a5,35
   10f8c:	00f71663          	bne	a4,a5,10f98 <vprintfmt+0x44>
   10f90:	4785                	li	a5,1
   10f92:	f8f40123          	sb	a5,-126(s0)
   10f96:	ad15                	j	115ca <vprintfmt+0x676>
   10f98:	f5043783          	ld	a5,-176(s0)
   10f9c:	0007c783          	lbu	a5,0(a5)
   10fa0:	873e                	mv	a4,a5
   10fa2:	03000793          	li	a5,48
   10fa6:	00f71663          	bne	a4,a5,10fb2 <vprintfmt+0x5e>
   10faa:	4785                	li	a5,1
   10fac:	f8f401a3          	sb	a5,-125(s0)
   10fb0:	ad29                	j	115ca <vprintfmt+0x676>
   10fb2:	f5043783          	ld	a5,-176(s0)
   10fb6:	0007c783          	lbu	a5,0(a5)
   10fba:	873e                	mv	a4,a5
   10fbc:	06c00793          	li	a5,108
   10fc0:	02f70d63          	beq	a4,a5,10ffa <vprintfmt+0xa6>
   10fc4:	f5043783          	ld	a5,-176(s0)
   10fc8:	0007c783          	lbu	a5,0(a5)
   10fcc:	873e                	mv	a4,a5
   10fce:	07a00793          	li	a5,122
   10fd2:	02f70463          	beq	a4,a5,10ffa <vprintfmt+0xa6>
   10fd6:	f5043783          	ld	a5,-176(s0)
   10fda:	0007c783          	lbu	a5,0(a5)
   10fde:	873e                	mv	a4,a5
   10fe0:	07400793          	li	a5,116
   10fe4:	00f70b63          	beq	a4,a5,10ffa <vprintfmt+0xa6>
   10fe8:	f5043783          	ld	a5,-176(s0)
   10fec:	0007c783          	lbu	a5,0(a5)
   10ff0:	873e                	mv	a4,a5
   10ff2:	06a00793          	li	a5,106
   10ff6:	00f71663          	bne	a4,a5,11002 <vprintfmt+0xae>
   10ffa:	4785                	li	a5,1
   10ffc:	f8f400a3          	sb	a5,-127(s0)
   11000:	a3e9                	j	115ca <vprintfmt+0x676>
   11002:	f5043783          	ld	a5,-176(s0)
   11006:	0007c783          	lbu	a5,0(a5)
   1100a:	873e                	mv	a4,a5
   1100c:	02b00793          	li	a5,43
   11010:	00f71663          	bne	a4,a5,1101c <vprintfmt+0xc8>
   11014:	4785                	li	a5,1
   11016:	f8f402a3          	sb	a5,-123(s0)
   1101a:	ab45                	j	115ca <vprintfmt+0x676>
   1101c:	f5043783          	ld	a5,-176(s0)
   11020:	0007c783          	lbu	a5,0(a5)
   11024:	873e                	mv	a4,a5
   11026:	02000793          	li	a5,32
   1102a:	00f71663          	bne	a4,a5,11036 <vprintfmt+0xe2>
   1102e:	4785                	li	a5,1
   11030:	f8f40223          	sb	a5,-124(s0)
   11034:	ab59                	j	115ca <vprintfmt+0x676>
   11036:	f5043783          	ld	a5,-176(s0)
   1103a:	0007c783          	lbu	a5,0(a5)
   1103e:	873e                	mv	a4,a5
   11040:	02a00793          	li	a5,42
   11044:	00f71c63          	bne	a4,a5,1105c <vprintfmt+0x108>
   11048:	f4843783          	ld	a5,-184(s0)
   1104c:	00878713          	addi	a4,a5,8
   11050:	f4e43423          	sd	a4,-184(s0)
   11054:	439c                	lw	a5,0(a5)
   11056:	f8f42423          	sw	a5,-120(s0)
   1105a:	ab85                	j	115ca <vprintfmt+0x676>
   1105c:	f5043783          	ld	a5,-176(s0)
   11060:	0007c783          	lbu	a5,0(a5)
   11064:	873e                	mv	a4,a5
   11066:	03000793          	li	a5,48
   1106a:	02e7fe63          	bgeu	a5,a4,110a6 <vprintfmt+0x152>
   1106e:	f5043783          	ld	a5,-176(s0)
   11072:	0007c783          	lbu	a5,0(a5)
   11076:	873e                	mv	a4,a5
   11078:	03900793          	li	a5,57
   1107c:	02e7e563          	bltu	a5,a4,110a6 <vprintfmt+0x152>
   11080:	f5043783          	ld	a5,-176(s0)
   11084:	f5040713          	addi	a4,s0,-176
   11088:	4629                	li	a2,10
   1108a:	85ba                	mv	a1,a4
   1108c:	853e                	mv	a0,a5
   1108e:	9f1ff0ef          	jal	ra,10a7e <strtol>
   11092:	87aa                	mv	a5,a0
   11094:	2781                	sext.w	a5,a5
   11096:	f8f42423          	sw	a5,-120(s0)
   1109a:	f5043783          	ld	a5,-176(s0)
   1109e:	17fd                	addi	a5,a5,-1
   110a0:	f4f43823          	sd	a5,-176(s0)
   110a4:	a31d                	j	115ca <vprintfmt+0x676>
   110a6:	f5043783          	ld	a5,-176(s0)
   110aa:	0007c783          	lbu	a5,0(a5)
   110ae:	873e                	mv	a4,a5
   110b0:	02e00793          	li	a5,46
   110b4:	04f71d63          	bne	a4,a5,1110e <vprintfmt+0x1ba>
   110b8:	f5043783          	ld	a5,-176(s0)
   110bc:	0785                	addi	a5,a5,1
   110be:	f4f43823          	sd	a5,-176(s0)
   110c2:	f5043783          	ld	a5,-176(s0)
   110c6:	0007c783          	lbu	a5,0(a5)
   110ca:	873e                	mv	a4,a5
   110cc:	02a00793          	li	a5,42
   110d0:	00f71c63          	bne	a4,a5,110e8 <vprintfmt+0x194>
   110d4:	f4843783          	ld	a5,-184(s0)
   110d8:	00878713          	addi	a4,a5,8
   110dc:	f4e43423          	sd	a4,-184(s0)
   110e0:	439c                	lw	a5,0(a5)
   110e2:	f8f42623          	sw	a5,-116(s0)
   110e6:	a1d5                	j	115ca <vprintfmt+0x676>
   110e8:	f5043783          	ld	a5,-176(s0)
   110ec:	f5040713          	addi	a4,s0,-176
   110f0:	4629                	li	a2,10
   110f2:	85ba                	mv	a1,a4
   110f4:	853e                	mv	a0,a5
   110f6:	989ff0ef          	jal	ra,10a7e <strtol>
   110fa:	87aa                	mv	a5,a0
   110fc:	2781                	sext.w	a5,a5
   110fe:	f8f42623          	sw	a5,-116(s0)
   11102:	f5043783          	ld	a5,-176(s0)
   11106:	17fd                	addi	a5,a5,-1
   11108:	f4f43823          	sd	a5,-176(s0)
   1110c:	a97d                	j	115ca <vprintfmt+0x676>
   1110e:	f5043783          	ld	a5,-176(s0)
   11112:	0007c783          	lbu	a5,0(a5)
   11116:	873e                	mv	a4,a5
   11118:	07800793          	li	a5,120
   1111c:	02f70463          	beq	a4,a5,11144 <vprintfmt+0x1f0>
   11120:	f5043783          	ld	a5,-176(s0)
   11124:	0007c783          	lbu	a5,0(a5)
   11128:	873e                	mv	a4,a5
   1112a:	05800793          	li	a5,88
   1112e:	00f70b63          	beq	a4,a5,11144 <vprintfmt+0x1f0>
   11132:	f5043783          	ld	a5,-176(s0)
   11136:	0007c783          	lbu	a5,0(a5)
   1113a:	873e                	mv	a4,a5
   1113c:	07000793          	li	a5,112
   11140:	26f71d63          	bne	a4,a5,113ba <vprintfmt+0x466>
   11144:	f5043783          	ld	a5,-176(s0)
   11148:	0007c783          	lbu	a5,0(a5)
   1114c:	873e                	mv	a4,a5
   1114e:	07000793          	li	a5,112
   11152:	00f70563          	beq	a4,a5,1115c <vprintfmt+0x208>
   11156:	f8144783          	lbu	a5,-127(s0)
   1115a:	c399                	beqz	a5,11160 <vprintfmt+0x20c>
   1115c:	4785                	li	a5,1
   1115e:	a011                	j	11162 <vprintfmt+0x20e>
   11160:	4781                	li	a5,0
   11162:	faf403a3          	sb	a5,-89(s0)
   11166:	fa744783          	lbu	a5,-89(s0)
   1116a:	8b85                	andi	a5,a5,1
   1116c:	faf403a3          	sb	a5,-89(s0)
   11170:	fa744783          	lbu	a5,-89(s0)
   11174:	0ff7f793          	zext.b	a5,a5
   11178:	cb89                	beqz	a5,1118a <vprintfmt+0x236>
   1117a:	f4843783          	ld	a5,-184(s0)
   1117e:	00878713          	addi	a4,a5,8
   11182:	f4e43423          	sd	a4,-184(s0)
   11186:	639c                	ld	a5,0(a5)
   11188:	a811                	j	1119c <vprintfmt+0x248>
   1118a:	f4843783          	ld	a5,-184(s0)
   1118e:	00878713          	addi	a4,a5,8
   11192:	f4e43423          	sd	a4,-184(s0)
   11196:	439c                	lw	a5,0(a5)
   11198:	1782                	slli	a5,a5,0x20
   1119a:	9381                	srli	a5,a5,0x20
   1119c:	fef43023          	sd	a5,-32(s0)
   111a0:	f8c42783          	lw	a5,-116(s0)
   111a4:	e385                	bnez	a5,111c4 <vprintfmt+0x270>
   111a6:	fe043783          	ld	a5,-32(s0)
   111aa:	ef89                	bnez	a5,111c4 <vprintfmt+0x270>
   111ac:	f5043783          	ld	a5,-176(s0)
   111b0:	0007c783          	lbu	a5,0(a5)
   111b4:	873e                	mv	a4,a5
   111b6:	07000793          	li	a5,112
   111ba:	00f70563          	beq	a4,a5,111c4 <vprintfmt+0x270>
   111be:	f8040023          	sb	zero,-128(s0)
   111c2:	a121                	j	115ca <vprintfmt+0x676>
   111c4:	f5043783          	ld	a5,-176(s0)
   111c8:	0007c783          	lbu	a5,0(a5)
   111cc:	873e                	mv	a4,a5
   111ce:	07000793          	li	a5,112
   111d2:	00f70863          	beq	a4,a5,111e2 <vprintfmt+0x28e>
   111d6:	f8244783          	lbu	a5,-126(s0)
   111da:	c791                	beqz	a5,111e6 <vprintfmt+0x292>
   111dc:	fe043783          	ld	a5,-32(s0)
   111e0:	c399                	beqz	a5,111e6 <vprintfmt+0x292>
   111e2:	4785                	li	a5,1
   111e4:	a011                	j	111e8 <vprintfmt+0x294>
   111e6:	4781                	li	a5,0
   111e8:	faf40323          	sb	a5,-90(s0)
   111ec:	fa644783          	lbu	a5,-90(s0)
   111f0:	8b85                	andi	a5,a5,1
   111f2:	faf40323          	sb	a5,-90(s0)
   111f6:	fc042e23          	sw	zero,-36(s0)
   111fa:	f5043783          	ld	a5,-176(s0)
   111fe:	0007c783          	lbu	a5,0(a5)
   11202:	873e                	mv	a4,a5
   11204:	05800793          	li	a5,88
   11208:	00f71763          	bne	a4,a5,11216 <vprintfmt+0x2c2>
   1120c:	00000797          	auipc	a5,0x0
   11210:	7ac78793          	addi	a5,a5,1964 # 119b8 <upperxdigits.1>
   11214:	a029                	j	1121e <vprintfmt+0x2ca>
   11216:	00000797          	auipc	a5,0x0
   1121a:	7ba78793          	addi	a5,a5,1978 # 119d0 <lowerxdigits.0>
   1121e:	f8f43c23          	sd	a5,-104(s0)
   11222:	fe043783          	ld	a5,-32(s0)
   11226:	8bbd                	andi	a5,a5,15
   11228:	f9843703          	ld	a4,-104(s0)
   1122c:	973e                	add	a4,a4,a5
   1122e:	fdc42783          	lw	a5,-36(s0)
   11232:	0017869b          	addiw	a3,a5,1
   11236:	fcd42e23          	sw	a3,-36(s0)
   1123a:	00074703          	lbu	a4,0(a4)
   1123e:	17c1                	addi	a5,a5,-16
   11240:	97a2                	add	a5,a5,s0
   11242:	f8e78023          	sb	a4,-128(a5)
   11246:	fe043783          	ld	a5,-32(s0)
   1124a:	8391                	srli	a5,a5,0x4
   1124c:	fef43023          	sd	a5,-32(s0)
   11250:	fe043783          	ld	a5,-32(s0)
   11254:	f7f9                	bnez	a5,11222 <vprintfmt+0x2ce>
   11256:	f8c42783          	lw	a5,-116(s0)
   1125a:	873e                	mv	a4,a5
   1125c:	57fd                	li	a5,-1
   1125e:	02f71263          	bne	a4,a5,11282 <vprintfmt+0x32e>
   11262:	f8344783          	lbu	a5,-125(s0)
   11266:	cf91                	beqz	a5,11282 <vprintfmt+0x32e>
   11268:	f8842703          	lw	a4,-120(s0)
   1126c:	fa644783          	lbu	a5,-90(s0)
   11270:	2781                	sext.w	a5,a5
   11272:	0017979b          	slliw	a5,a5,0x1
   11276:	2781                	sext.w	a5,a5
   11278:	40f707bb          	subw	a5,a4,a5
   1127c:	2781                	sext.w	a5,a5
   1127e:	f8f42623          	sw	a5,-116(s0)
   11282:	f8842703          	lw	a4,-120(s0)
   11286:	fa644783          	lbu	a5,-90(s0)
   1128a:	2781                	sext.w	a5,a5
   1128c:	0017979b          	slliw	a5,a5,0x1
   11290:	2781                	sext.w	a5,a5
   11292:	40f707bb          	subw	a5,a4,a5
   11296:	0007871b          	sext.w	a4,a5
   1129a:	fdc42783          	lw	a5,-36(s0)
   1129e:	f8f42a23          	sw	a5,-108(s0)
   112a2:	f8c42783          	lw	a5,-116(s0)
   112a6:	f8f42823          	sw	a5,-112(s0)
   112aa:	f9442783          	lw	a5,-108(s0)
   112ae:	85be                	mv	a1,a5
   112b0:	f9042783          	lw	a5,-112(s0)
   112b4:	863e                	mv	a2,a5
   112b6:	0006069b          	sext.w	a3,a2
   112ba:	0005879b          	sext.w	a5,a1
   112be:	00f6d363          	bge	a3,a5,112c4 <vprintfmt+0x370>
   112c2:	862e                	mv	a2,a1
   112c4:	0006079b          	sext.w	a5,a2
   112c8:	40f707bb          	subw	a5,a4,a5
   112cc:	fcf42c23          	sw	a5,-40(s0)
   112d0:	a005                	j	112f0 <vprintfmt+0x39c>
   112d2:	f5843783          	ld	a5,-168(s0)
   112d6:	02000513          	li	a0,32
   112da:	9782                	jalr	a5
   112dc:	fec42783          	lw	a5,-20(s0)
   112e0:	2785                	addiw	a5,a5,1
   112e2:	fef42623          	sw	a5,-20(s0)
   112e6:	fd842783          	lw	a5,-40(s0)
   112ea:	37fd                	addiw	a5,a5,-1
   112ec:	fcf42c23          	sw	a5,-40(s0)
   112f0:	fd842783          	lw	a5,-40(s0)
   112f4:	2781                	sext.w	a5,a5
   112f6:	fcf04ee3          	bgtz	a5,112d2 <vprintfmt+0x37e>
   112fa:	fa644783          	lbu	a5,-90(s0)
   112fe:	0ff7f793          	zext.b	a5,a5
   11302:	cf8d                	beqz	a5,1133c <vprintfmt+0x3e8>
   11304:	f5843783          	ld	a5,-168(s0)
   11308:	03000513          	li	a0,48
   1130c:	9782                	jalr	a5
   1130e:	f5043783          	ld	a5,-176(s0)
   11312:	0007c783          	lbu	a5,0(a5)
   11316:	873e                	mv	a4,a5
   11318:	05800793          	li	a5,88
   1131c:	00f71563          	bne	a4,a5,11326 <vprintfmt+0x3d2>
   11320:	05800793          	li	a5,88
   11324:	a019                	j	1132a <vprintfmt+0x3d6>
   11326:	07800793          	li	a5,120
   1132a:	f5843703          	ld	a4,-168(s0)
   1132e:	853e                	mv	a0,a5
   11330:	9702                	jalr	a4
   11332:	fec42783          	lw	a5,-20(s0)
   11336:	2789                	addiw	a5,a5,2
   11338:	fef42623          	sw	a5,-20(s0)
   1133c:	fdc42783          	lw	a5,-36(s0)
   11340:	fcf42a23          	sw	a5,-44(s0)
   11344:	a005                	j	11364 <vprintfmt+0x410>
   11346:	f5843783          	ld	a5,-168(s0)
   1134a:	03000513          	li	a0,48
   1134e:	9782                	jalr	a5
   11350:	fec42783          	lw	a5,-20(s0)
   11354:	2785                	addiw	a5,a5,1
   11356:	fef42623          	sw	a5,-20(s0)
   1135a:	fd442783          	lw	a5,-44(s0)
   1135e:	2785                	addiw	a5,a5,1
   11360:	fcf42a23          	sw	a5,-44(s0)
   11364:	f8c42703          	lw	a4,-116(s0)
   11368:	fd442783          	lw	a5,-44(s0)
   1136c:	2781                	sext.w	a5,a5
   1136e:	fce7cce3          	blt	a5,a4,11346 <vprintfmt+0x3f2>
   11372:	fdc42783          	lw	a5,-36(s0)
   11376:	37fd                	addiw	a5,a5,-1
   11378:	fcf42823          	sw	a5,-48(s0)
   1137c:	a03d                	j	113aa <vprintfmt+0x456>
   1137e:	fd042783          	lw	a5,-48(s0)
   11382:	17c1                	addi	a5,a5,-16
   11384:	97a2                	add	a5,a5,s0
   11386:	f807c783          	lbu	a5,-128(a5)
   1138a:	0007871b          	sext.w	a4,a5
   1138e:	f5843783          	ld	a5,-168(s0)
   11392:	853a                	mv	a0,a4
   11394:	9782                	jalr	a5
   11396:	fec42783          	lw	a5,-20(s0)
   1139a:	2785                	addiw	a5,a5,1
   1139c:	fef42623          	sw	a5,-20(s0)
   113a0:	fd042783          	lw	a5,-48(s0)
   113a4:	37fd                	addiw	a5,a5,-1
   113a6:	fcf42823          	sw	a5,-48(s0)
   113aa:	fd042783          	lw	a5,-48(s0)
   113ae:	2781                	sext.w	a5,a5
   113b0:	fc07d7e3          	bgez	a5,1137e <vprintfmt+0x42a>
   113b4:	f8040023          	sb	zero,-128(s0)
   113b8:	ac09                	j	115ca <vprintfmt+0x676>
   113ba:	f5043783          	ld	a5,-176(s0)
   113be:	0007c783          	lbu	a5,0(a5)
   113c2:	873e                	mv	a4,a5
   113c4:	06400793          	li	a5,100
   113c8:	02f70463          	beq	a4,a5,113f0 <vprintfmt+0x49c>
   113cc:	f5043783          	ld	a5,-176(s0)
   113d0:	0007c783          	lbu	a5,0(a5)
   113d4:	873e                	mv	a4,a5
   113d6:	06900793          	li	a5,105
   113da:	00f70b63          	beq	a4,a5,113f0 <vprintfmt+0x49c>
   113de:	f5043783          	ld	a5,-176(s0)
   113e2:	0007c783          	lbu	a5,0(a5)
   113e6:	873e                	mv	a4,a5
   113e8:	07500793          	li	a5,117
   113ec:	06f71763          	bne	a4,a5,1145a <vprintfmt+0x506>
   113f0:	f8144783          	lbu	a5,-127(s0)
   113f4:	cb89                	beqz	a5,11406 <vprintfmt+0x4b2>
   113f6:	f4843783          	ld	a5,-184(s0)
   113fa:	00878713          	addi	a4,a5,8
   113fe:	f4e43423          	sd	a4,-184(s0)
   11402:	639c                	ld	a5,0(a5)
   11404:	a801                	j	11414 <vprintfmt+0x4c0>
   11406:	f4843783          	ld	a5,-184(s0)
   1140a:	00878713          	addi	a4,a5,8
   1140e:	f4e43423          	sd	a4,-184(s0)
   11412:	439c                	lw	a5,0(a5)
   11414:	faf43423          	sd	a5,-88(s0)
   11418:	fa843583          	ld	a1,-88(s0)
   1141c:	f5043783          	ld	a5,-176(s0)
   11420:	0007c783          	lbu	a5,0(a5)
   11424:	0007871b          	sext.w	a4,a5
   11428:	07500793          	li	a5,117
   1142c:	40f707b3          	sub	a5,a4,a5
   11430:	00f037b3          	snez	a5,a5
   11434:	0ff7f793          	zext.b	a5,a5
   11438:	f8040713          	addi	a4,s0,-128
   1143c:	86ba                	mv	a3,a4
   1143e:	863e                	mv	a2,a5
   11440:	f5843503          	ld	a0,-168(s0)
   11444:	8a1ff0ef          	jal	ra,10ce4 <print_dec_int>
   11448:	87aa                	mv	a5,a0
   1144a:	fec42703          	lw	a4,-20(s0)
   1144e:	9fb9                	addw	a5,a5,a4
   11450:	fef42623          	sw	a5,-20(s0)
   11454:	f8040023          	sb	zero,-128(s0)
   11458:	aa8d                	j	115ca <vprintfmt+0x676>
   1145a:	f5043783          	ld	a5,-176(s0)
   1145e:	0007c783          	lbu	a5,0(a5)
   11462:	873e                	mv	a4,a5
   11464:	06e00793          	li	a5,110
   11468:	04f71563          	bne	a4,a5,114b2 <vprintfmt+0x55e>
   1146c:	f8144783          	lbu	a5,-127(s0)
   11470:	c385                	beqz	a5,11490 <vprintfmt+0x53c>
   11472:	f4843783          	ld	a5,-184(s0)
   11476:	00878713          	addi	a4,a5,8
   1147a:	f4e43423          	sd	a4,-184(s0)
   1147e:	639c                	ld	a5,0(a5)
   11480:	faf43823          	sd	a5,-80(s0)
   11484:	fec42703          	lw	a4,-20(s0)
   11488:	fb043783          	ld	a5,-80(s0)
   1148c:	e398                	sd	a4,0(a5)
   1148e:	a839                	j	114ac <vprintfmt+0x558>
   11490:	f4843783          	ld	a5,-184(s0)
   11494:	00878713          	addi	a4,a5,8
   11498:	f4e43423          	sd	a4,-184(s0)
   1149c:	639c                	ld	a5,0(a5)
   1149e:	faf43c23          	sd	a5,-72(s0)
   114a2:	fb843783          	ld	a5,-72(s0)
   114a6:	fec42703          	lw	a4,-20(s0)
   114aa:	c398                	sw	a4,0(a5)
   114ac:	f8040023          	sb	zero,-128(s0)
   114b0:	aa29                	j	115ca <vprintfmt+0x676>
   114b2:	f5043783          	ld	a5,-176(s0)
   114b6:	0007c783          	lbu	a5,0(a5)
   114ba:	873e                	mv	a4,a5
   114bc:	07300793          	li	a5,115
   114c0:	02f71a63          	bne	a4,a5,114f4 <vprintfmt+0x5a0>
   114c4:	f4843783          	ld	a5,-184(s0)
   114c8:	00878713          	addi	a4,a5,8
   114cc:	f4e43423          	sd	a4,-184(s0)
   114d0:	639c                	ld	a5,0(a5)
   114d2:	fcf43023          	sd	a5,-64(s0)
   114d6:	fc043583          	ld	a1,-64(s0)
   114da:	f5843503          	ld	a0,-168(s0)
   114de:	f9cff0ef          	jal	ra,10c7a <puts_wo_nl>
   114e2:	87aa                	mv	a5,a0
   114e4:	fec42703          	lw	a4,-20(s0)
   114e8:	9fb9                	addw	a5,a5,a4
   114ea:	fef42623          	sw	a5,-20(s0)
   114ee:	f8040023          	sb	zero,-128(s0)
   114f2:	a8e1                	j	115ca <vprintfmt+0x676>
   114f4:	f5043783          	ld	a5,-176(s0)
   114f8:	0007c783          	lbu	a5,0(a5)
   114fc:	873e                	mv	a4,a5
   114fe:	06300793          	li	a5,99
   11502:	02f71963          	bne	a4,a5,11534 <vprintfmt+0x5e0>
   11506:	f4843783          	ld	a5,-184(s0)
   1150a:	00878713          	addi	a4,a5,8
   1150e:	f4e43423          	sd	a4,-184(s0)
   11512:	439c                	lw	a5,0(a5)
   11514:	fcf42623          	sw	a5,-52(s0)
   11518:	fcc42703          	lw	a4,-52(s0)
   1151c:	f5843783          	ld	a5,-168(s0)
   11520:	853a                	mv	a0,a4
   11522:	9782                	jalr	a5
   11524:	fec42783          	lw	a5,-20(s0)
   11528:	2785                	addiw	a5,a5,1
   1152a:	fef42623          	sw	a5,-20(s0)
   1152e:	f8040023          	sb	zero,-128(s0)
   11532:	a861                	j	115ca <vprintfmt+0x676>
   11534:	f5043783          	ld	a5,-176(s0)
   11538:	0007c783          	lbu	a5,0(a5)
   1153c:	873e                	mv	a4,a5
   1153e:	02500793          	li	a5,37
   11542:	00f71f63          	bne	a4,a5,11560 <vprintfmt+0x60c>
   11546:	f5843783          	ld	a5,-168(s0)
   1154a:	02500513          	li	a0,37
   1154e:	9782                	jalr	a5
   11550:	fec42783          	lw	a5,-20(s0)
   11554:	2785                	addiw	a5,a5,1
   11556:	fef42623          	sw	a5,-20(s0)
   1155a:	f8040023          	sb	zero,-128(s0)
   1155e:	a0b5                	j	115ca <vprintfmt+0x676>
   11560:	f5043783          	ld	a5,-176(s0)
   11564:	0007c783          	lbu	a5,0(a5)
   11568:	0007871b          	sext.w	a4,a5
   1156c:	f5843783          	ld	a5,-168(s0)
   11570:	853a                	mv	a0,a4
   11572:	9782                	jalr	a5
   11574:	fec42783          	lw	a5,-20(s0)
   11578:	2785                	addiw	a5,a5,1
   1157a:	fef42623          	sw	a5,-20(s0)
   1157e:	f8040023          	sb	zero,-128(s0)
   11582:	a0a1                	j	115ca <vprintfmt+0x676>
   11584:	f5043783          	ld	a5,-176(s0)
   11588:	0007c783          	lbu	a5,0(a5)
   1158c:	873e                	mv	a4,a5
   1158e:	02500793          	li	a5,37
   11592:	00f71d63          	bne	a4,a5,115ac <vprintfmt+0x658>
   11596:	f8043023          	sd	zero,-128(s0)
   1159a:	f8043423          	sd	zero,-120(s0)
   1159e:	4785                	li	a5,1
   115a0:	f8f40023          	sb	a5,-128(s0)
   115a4:	57fd                	li	a5,-1
   115a6:	f8f42623          	sw	a5,-116(s0)
   115aa:	a005                	j	115ca <vprintfmt+0x676>
   115ac:	f5043783          	ld	a5,-176(s0)
   115b0:	0007c783          	lbu	a5,0(a5)
   115b4:	0007871b          	sext.w	a4,a5
   115b8:	f5843783          	ld	a5,-168(s0)
   115bc:	853a                	mv	a0,a4
   115be:	9782                	jalr	a5
   115c0:	fec42783          	lw	a5,-20(s0)
   115c4:	2785                	addiw	a5,a5,1
   115c6:	fef42623          	sw	a5,-20(s0)
   115ca:	f5043783          	ld	a5,-176(s0)
   115ce:	0785                	addi	a5,a5,1
   115d0:	f4f43823          	sd	a5,-176(s0)
   115d4:	f5043783          	ld	a5,-176(s0)
   115d8:	0007c783          	lbu	a5,0(a5)
   115dc:	98079de3          	bnez	a5,10f76 <vprintfmt+0x22>
   115e0:	fec42783          	lw	a5,-20(s0)
   115e4:	853e                	mv	a0,a5
   115e6:	70ea                	ld	ra,184(sp)
   115e8:	744a                	ld	s0,176(sp)
   115ea:	6129                	addi	sp,sp,192
   115ec:	8082                	ret

00000000000115ee <printf>:
   115ee:	7119                	addi	sp,sp,-128
   115f0:	fc06                	sd	ra,56(sp)
   115f2:	f822                	sd	s0,48(sp)
   115f4:	0080                	addi	s0,sp,64
   115f6:	fca43423          	sd	a0,-56(s0)
   115fa:	e40c                	sd	a1,8(s0)
   115fc:	e810                	sd	a2,16(s0)
   115fe:	ec14                	sd	a3,24(s0)
   11600:	f018                	sd	a4,32(s0)
   11602:	f41c                	sd	a5,40(s0)
   11604:	03043823          	sd	a6,48(s0)
   11608:	03143c23          	sd	a7,56(s0)
   1160c:	fe042623          	sw	zero,-20(s0)
   11610:	04040793          	addi	a5,s0,64
   11614:	fcf43023          	sd	a5,-64(s0)
   11618:	fc043783          	ld	a5,-64(s0)
   1161c:	fc878793          	addi	a5,a5,-56
   11620:	fcf43823          	sd	a5,-48(s0)
   11624:	fd043783          	ld	a5,-48(s0)
   11628:	863e                	mv	a2,a5
   1162a:	fc843583          	ld	a1,-56(s0)
   1162e:	fffff517          	auipc	a0,0xfffff
   11632:	3ba50513          	addi	a0,a0,954 # 109e8 <putc>
   11636:	91fff0ef          	jal	ra,10f54 <vprintfmt>
   1163a:	87aa                	mv	a5,a0
   1163c:	fef42623          	sw	a5,-20(s0)
   11640:	4785                	li	a5,1
   11642:	fef43023          	sd	a5,-32(s0)
   11646:	00002797          	auipc	a5,0x2
   1164a:	3a278793          	addi	a5,a5,930 # 139e8 <tail>
   1164e:	439c                	lw	a5,0(a5)
   11650:	0017871b          	addiw	a4,a5,1
   11654:	0007069b          	sext.w	a3,a4
   11658:	00002717          	auipc	a4,0x2
   1165c:	39070713          	addi	a4,a4,912 # 139e8 <tail>
   11660:	c314                	sw	a3,0(a4)
   11662:	00002717          	auipc	a4,0x2
   11666:	38e70713          	addi	a4,a4,910 # 139f0 <buffer>
   1166a:	97ba                	add	a5,a5,a4
   1166c:	00078023          	sb	zero,0(a5)
   11670:	00002797          	auipc	a5,0x2
   11674:	37878793          	addi	a5,a5,888 # 139e8 <tail>
   11678:	4390                	lw	a2,0(a5)
   1167a:	fe043703          	ld	a4,-32(s0)
   1167e:	00002697          	auipc	a3,0x2
   11682:	37268693          	addi	a3,a3,882 # 139f0 <buffer>
   11686:	fd843783          	ld	a5,-40(s0)
   1168a:	04000893          	li	a7,64
   1168e:	853a                	mv	a0,a4
   11690:	85b6                	mv	a1,a3
   11692:	8632                	mv	a2,a2
   11694:	00000073          	ecall
   11698:	87aa                	mv	a5,a0
   1169a:	fcf43c23          	sd	a5,-40(s0)
   1169e:	00002797          	auipc	a5,0x2
   116a2:	34a78793          	addi	a5,a5,842 # 139e8 <tail>
   116a6:	0007a023          	sw	zero,0(a5)
   116aa:	fec42783          	lw	a5,-20(s0)
   116ae:	853e                	mv	a0,a5
   116b0:	70e2                	ld	ra,56(sp)
   116b2:	7442                	ld	s0,48(sp)
   116b4:	6109                	addi	sp,sp,128
   116b6:	8082                	ret

00000000000116b8 <strlen>:
   116b8:	7179                	addi	sp,sp,-48
   116ba:	f422                	sd	s0,40(sp)
   116bc:	1800                	addi	s0,sp,48
   116be:	fca43c23          	sd	a0,-40(s0)
   116c2:	fe042623          	sw	zero,-20(s0)
   116c6:	a031                	j	116d2 <strlen+0x1a>
   116c8:	fec42783          	lw	a5,-20(s0)
   116cc:	2785                	addiw	a5,a5,1
   116ce:	fef42623          	sw	a5,-20(s0)
   116d2:	fd843783          	ld	a5,-40(s0)
   116d6:	00178713          	addi	a4,a5,1
   116da:	fce43c23          	sd	a4,-40(s0)
   116de:	0007c783          	lbu	a5,0(a5)
   116e2:	f3fd                	bnez	a5,116c8 <strlen+0x10>
   116e4:	fec42783          	lw	a5,-20(s0)
   116e8:	853e                	mv	a0,a5
   116ea:	7422                	ld	s0,40(sp)
   116ec:	6145                	addi	sp,sp,48
   116ee:	8082                	ret

00000000000116f0 <write>:
   116f0:	715d                	addi	sp,sp,-80
   116f2:	e4a2                	sd	s0,72(sp)
   116f4:	0880                	addi	s0,sp,80
   116f6:	86aa                	mv	a3,a0
   116f8:	fcb43023          	sd	a1,-64(s0)
   116fc:	fac43c23          	sd	a2,-72(s0)
   11700:	fcd42623          	sw	a3,-52(s0)
   11704:	868a                	mv	a3,sp
   11706:	85b6                	mv	a1,a3
   11708:	fb843683          	ld	a3,-72(s0)
   1170c:	0685                	addi	a3,a3,1
   1170e:	8636                	mv	a2,a3
   11710:	167d                	addi	a2,a2,-1
   11712:	fec43023          	sd	a2,-32(s0)
   11716:	8e36                	mv	t3,a3
   11718:	4e81                	li	t4,0
   1171a:	03de5613          	srli	a2,t3,0x3d
   1171e:	003e9893          	slli	a7,t4,0x3
   11722:	011668b3          	or	a7,a2,a7
   11726:	003e1813          	slli	a6,t3,0x3
   1172a:	8336                	mv	t1,a3
   1172c:	4381                	li	t2,0
   1172e:	03d35613          	srli	a2,t1,0x3d
   11732:	00339793          	slli	a5,t2,0x3
   11736:	8fd1                	or	a5,a5,a2
   11738:	00331713          	slli	a4,t1,0x3
   1173c:	00f68793          	addi	a5,a3,15
   11740:	8391                	srli	a5,a5,0x4
   11742:	0792                	slli	a5,a5,0x4
   11744:	40f10133          	sub	sp,sp,a5
   11748:	878a                	mv	a5,sp
   1174a:	87be                	mv	a5,a5
   1174c:	fcf43c23          	sd	a5,-40(s0)
   11750:	fe042623          	sw	zero,-20(s0)
   11754:	a025                	j	1177c <write+0x8c>
   11756:	fec42783          	lw	a5,-20(s0)
   1175a:	fc043703          	ld	a4,-64(s0)
   1175e:	97ba                	add	a5,a5,a4
   11760:	0007c703          	lbu	a4,0(a5)
   11764:	fd843683          	ld	a3,-40(s0)
   11768:	fec42783          	lw	a5,-20(s0)
   1176c:	97b6                	add	a5,a5,a3
   1176e:	00e78023          	sb	a4,0(a5)
   11772:	fec42783          	lw	a5,-20(s0)
   11776:	2785                	addiw	a5,a5,1
   11778:	fef42623          	sw	a5,-20(s0)
   1177c:	fec42783          	lw	a5,-20(s0)
   11780:	fb843703          	ld	a4,-72(s0)
   11784:	fce7e9e3          	bltu	a5,a4,11756 <write+0x66>
   11788:	fd843703          	ld	a4,-40(s0)
   1178c:	fb843783          	ld	a5,-72(s0)
   11790:	97ba                	add	a5,a5,a4
   11792:	00078023          	sb	zero,0(a5)
   11796:	fcc42703          	lw	a4,-52(s0)
   1179a:	fd843683          	ld	a3,-40(s0)
   1179e:	fb843603          	ld	a2,-72(s0)
   117a2:	fd043783          	ld	a5,-48(s0)
   117a6:	04000893          	li	a7,64
   117aa:	853a                	mv	a0,a4
   117ac:	85b6                	mv	a1,a3
   117ae:	8632                	mv	a2,a2
   117b0:	00000073          	ecall
   117b4:	87aa                	mv	a5,a0
   117b6:	fcf43823          	sd	a5,-48(s0)
   117ba:	fd043783          	ld	a5,-48(s0)
   117be:	2781                	sext.w	a5,a5
   117c0:	812e                	mv	sp,a1
   117c2:	853e                	mv	a0,a5
   117c4:	fb040113          	addi	sp,s0,-80
   117c8:	6426                	ld	s0,72(sp)
   117ca:	6161                	addi	sp,sp,80
   117cc:	8082                	ret

00000000000117ce <read>:
   117ce:	7139                	addi	sp,sp,-64
   117d0:	fc22                	sd	s0,56(sp)
   117d2:	0080                	addi	s0,sp,64
   117d4:	87aa                	mv	a5,a0
   117d6:	fcb43823          	sd	a1,-48(s0)
   117da:	fcc43423          	sd	a2,-56(s0)
   117de:	fcf42e23          	sw	a5,-36(s0)
   117e2:	fdc42703          	lw	a4,-36(s0)
   117e6:	fd043683          	ld	a3,-48(s0)
   117ea:	fc843603          	ld	a2,-56(s0)
   117ee:	fe843783          	ld	a5,-24(s0)
   117f2:	03f00893          	li	a7,63
   117f6:	853a                	mv	a0,a4
   117f8:	85b6                	mv	a1,a3
   117fa:	8632                	mv	a2,a2
   117fc:	00000073          	ecall
   11800:	87aa                	mv	a5,a0
   11802:	fef43423          	sd	a5,-24(s0)
   11806:	fe843783          	ld	a5,-24(s0)
   1180a:	2781                	sext.w	a5,a5
   1180c:	853e                	mv	a0,a5
   1180e:	7462                	ld	s0,56(sp)
   11810:	6121                	addi	sp,sp,64
   11812:	8082                	ret

0000000000011814 <sys_openat>:
   11814:	7179                	addi	sp,sp,-48
   11816:	f422                	sd	s0,40(sp)
   11818:	1800                	addi	s0,sp,48
   1181a:	87aa                	mv	a5,a0
   1181c:	fcb43823          	sd	a1,-48(s0)
   11820:	8732                	mv	a4,a2
   11822:	fcf42e23          	sw	a5,-36(s0)
   11826:	87ba                	mv	a5,a4
   11828:	fcf42c23          	sw	a5,-40(s0)
   1182c:	fdc42703          	lw	a4,-36(s0)
   11830:	fd842603          	lw	a2,-40(s0)
   11834:	fd043683          	ld	a3,-48(s0)
   11838:	fe843783          	ld	a5,-24(s0)
   1183c:	03800893          	li	a7,56
   11840:	853a                	mv	a0,a4
   11842:	85b6                	mv	a1,a3
   11844:	8632                	mv	a2,a2
   11846:	00000073          	ecall
   1184a:	87aa                	mv	a5,a0
   1184c:	fef43423          	sd	a5,-24(s0)
   11850:	fe843783          	ld	a5,-24(s0)
   11854:	2781                	sext.w	a5,a5
   11856:	853e                	mv	a0,a5
   11858:	7422                	ld	s0,40(sp)
   1185a:	6145                	addi	sp,sp,48
   1185c:	8082                	ret

000000000001185e <open>:
   1185e:	1101                	addi	sp,sp,-32
   11860:	ec06                	sd	ra,24(sp)
   11862:	e822                	sd	s0,16(sp)
   11864:	1000                	addi	s0,sp,32
   11866:	fea43423          	sd	a0,-24(s0)
   1186a:	87ae                	mv	a5,a1
   1186c:	fef42223          	sw	a5,-28(s0)
   11870:	fe442783          	lw	a5,-28(s0)
   11874:	863e                	mv	a2,a5
   11876:	fe843583          	ld	a1,-24(s0)
   1187a:	f9c00513          	li	a0,-100
   1187e:	f97ff0ef          	jal	ra,11814 <sys_openat>
   11882:	87aa                	mv	a5,a0
   11884:	853e                	mv	a0,a5
   11886:	60e2                	ld	ra,24(sp)
   11888:	6442                	ld	s0,16(sp)
   1188a:	6105                	addi	sp,sp,32
   1188c:	8082                	ret

000000000001188e <close>:
   1188e:	7179                	addi	sp,sp,-48
   11890:	f422                	sd	s0,40(sp)
   11892:	1800                	addi	s0,sp,48
   11894:	87aa                	mv	a5,a0
   11896:	fcf42e23          	sw	a5,-36(s0)
   1189a:	fdc42703          	lw	a4,-36(s0)
   1189e:	fe843783          	ld	a5,-24(s0)
   118a2:	03900893          	li	a7,57
   118a6:	853a                	mv	a0,a4
   118a8:	00000073          	ecall
   118ac:	87aa                	mv	a5,a0
   118ae:	fef43423          	sd	a5,-24(s0)
   118b2:	fe843783          	ld	a5,-24(s0)
   118b6:	2781                	sext.w	a5,a5
   118b8:	853e                	mv	a0,a5
   118ba:	7422                	ld	s0,40(sp)
   118bc:	6145                	addi	sp,sp,48
   118be:	8082                	ret

00000000000118c0 <lseek>:
   118c0:	7179                	addi	sp,sp,-48
   118c2:	f422                	sd	s0,40(sp)
   118c4:	1800                	addi	s0,sp,48
   118c6:	87aa                	mv	a5,a0
   118c8:	86ae                	mv	a3,a1
   118ca:	8732                	mv	a4,a2
   118cc:	fcf42e23          	sw	a5,-36(s0)
   118d0:	87b6                	mv	a5,a3
   118d2:	fcf42c23          	sw	a5,-40(s0)
   118d6:	87ba                	mv	a5,a4
   118d8:	fcf42a23          	sw	a5,-44(s0)
   118dc:	fdc42703          	lw	a4,-36(s0)
   118e0:	fd842683          	lw	a3,-40(s0)
   118e4:	fd442603          	lw	a2,-44(s0)
   118e8:	fe843783          	ld	a5,-24(s0)
   118ec:	03e00893          	li	a7,62
   118f0:	853a                	mv	a0,a4
   118f2:	85b6                	mv	a1,a3
   118f4:	8632                	mv	a2,a2
   118f6:	00000073          	ecall
   118fa:	87aa                	mv	a5,a0
   118fc:	fef43423          	sd	a5,-24(s0)
   11900:	fe843783          	ld	a5,-24(s0)
   11904:	2781                	sext.w	a5,a5
   11906:	853e                	mv	a0,a5
   11908:	7422                	ld	s0,40(sp)
   1190a:	6145                	addi	sp,sp,48
   1190c:	8082                	ret
