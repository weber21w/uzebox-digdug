/* Manually optimized compiler-derived control flow: byte slot, three saved
 * registers, byte hook comparison and carry-safe animation indexing.
 * Retains the original branch/call order and reloads after combat helpers. */
	.section	.text.ArcadeEnemyUpdate,"ax",@progbits
.global	ArcadeEnemyUpdate
	.type	ArcadeEnemyUpdate, @function
ArcadeEnemyUpdate:
	push r16
	push r28
	push r29
/* prologue: function */
/* frame size = 0 */
/* stack size = 3 */
.L__stack_usage = 3
	mov r16,r24
	ldi r24,lo8(11)
	mul r16,r24
	movw r28,r0
	clr __zero_reg__
	subi r28,lo8(-(arcade_enemies))
	sbci r29,hi8(-(arcade_enemies))
	ld r24,Y
	mov r25,r24
	andi r25,lo8(-2)
	brne .L358
	lds r25,arcade_game_state+5
	sbrc r25,7
	rjmp .L358
	ldd r25,Y+9
	andi r25,lo8(7)
	cpi r25,lo8(2)
	brne .L359
	ldd r25,Y+2
	andi r25,lo8(-5)
	rjmp .L383
.L359:
	cpi r25,lo8(6)
	brne .L358
	ldd r25,Y+2
	ori r25,lo8(4)
.L383:
	std Y+2,r25
.L358:
	sbrs r24,7
	rjmp .L360
	sbrc r24,0
	rjmp .L373
	ldi r25,lo8(34)
	rjmp .L361
.L373:
	ldi r25,lo8(38)
.L361:
	std Y+8,r25
.L360:
	andi r24,lo8(124)
	breq .L362
	mov r24,r16
	rcall ArcadeEnemyInflationSprite
.L362:
	ld r24,Y
	sbrs r24,7
	rjmp .L363
	mov r24,r16
	inc r24
	call CoopUntetherSlot
.L363:
	ld r25,Y
	mov r24,r25
	andi r24,lo8(-4)
	brne .L364
	sbrs r25,1
	rjmp .L365
.LBB98:
	ldi r30,lo8(arcade_game_state+45)
	ldi r31,hi8(arcade_game_state+45)
	add r30,r16
	adc r31,r1
	ld r24,Z
	subi r24,lo8(-(1))
	st Z,r24
	sbrc r25,0
	rjmp .L374
	ldi r25,lo8(40)
	rjmp .L366
.L374:
	ldi r25,lo8(42)
.L366:
	andi r24,lo8(15)
	ldi r18,lo8(1)
	cpi r24,lo8(8)
	brlo .L367
	ldi r18,0
.L367:
	add r25,r18
	std Y+8,r25
.LBE98:
	rjmp .L364
.L365:
	lds r24,arcade_game_state+5
	sbrc r24,7
	rjmp .L364
	mov r18,r25
	andi r18,lo8(1)
	sbrs r25,0
	rjmp .L368
	ldd r24,Y+1
	sbrc r24,6
	rjmp .L364
.L368:
.LBB99:
	ldi r30,lo8(arcade_game_state+45)
	ldi r31,hi8(arcade_game_state+45)
	add r30,r16
	adc r31,r1
	ld r24,Z
	subi r24,lo8(-(1))
	st Z,r24
	tst r18
	breq .L369
	andi r24,lo8(7)
	cpi r24,lo8(4)
	brsh .L375
	ldi r24,lo8(36)
	rjmp .L371
.L375:
	ldi r24,lo8(37)
	rjmp .L371
.L369:
	andi r24,lo8(15)
	cpi r24,lo8(4)
	brsh .L376
	ldi r24,lo8(32)
	rjmp .L371
.L376:
	ldi r24,lo8(33)
.L371:
	std Y+8,r24
.L364:
.LBE99:
	lds r24,arcade_game_state+5
	sbrc r24,7
	rjmp .L357
	lds r24,arcade_coop
	sbrs r24,0
	rjmp .L_eu_step1p
	ldd r24,Y+1
	sbrc r24,6
	rjmp .L_eu_step1p
	lds r24,arcade_game_state+0
	lds r25,arcade_game_state+1
	push r24
	push r25
	ldd r24,Y+3
	ldd r22,Y+4
	call CoopNearestPlayer
	sts arcade_game_state+0,r24
	sts arcade_game_state+1,r22
	mov r24,r16
	rcall ArcadeEnemyStep
	pop r25
	pop r24
	sts arcade_game_state+1,r25
	sts arcade_game_state+0,r24
	rjmp .L357
.L_eu_step1p:
	mov r24,r16
/* epilogue start */
	pop r29
	pop r28
	pop r16
	rjmp ArcadeEnemyStep
.L357:
/* epilogue start */
	pop r29
	pop r28
	pop r16
	ret
	.size	ArcadeEnemyUpdate, .-ArcadeEnemyUpdate
