/* Hand-optimized remaining prototype.o routines:
 *   ArcadeLifeSound, FillGameAudio, TileSprite, DrawForeground, DrawScene,
 *   PrepareTutorial, ArcadeDrawActors, ArcadeInputFrame, ArcadeFrame,
 *   ArcadePublishCamera, main.
 * Preserves all runtime features: title difficulty selector (ArcadeTitleDrawDiff),
 * EEPROM load/save, level-skip cheat (X/R=+1, Y=+4, L=-1), gameplay idle sound ID 18,
 * 1P blink (ArcadeBlink1P), and ArcadeApplyRoundVisuals / ArcadeEntryTerrain. */

	.section .text.ArcadeLifeSound,"ax",@progbits
.global ArcadeLifeSound
	.type ArcadeLifeSound,@function
ArcadeLifeSound:
	cpi r24,4
	breq 1f
	cpi r24,8
	brne 2f
1:
	push r28
	mov r28,r24
	call ArcadeSoundClearRequests
	mov r24,r28
	pop r28
2:
	jmp ArcadeSoundRequest
	.size ArcadeLifeSound,.-ArcadeLifeSound

	.section .text.FillGameAudio,"ax",@progbits
	.type FillGameAudio,@function
FillGameAudio:
	lds r24,arcade_game_state+24
	sts arcade_sound_game_flags,r24
	lds r24,arcade_game_state+5
	sts arcade_sound_player_flags,r24
	lds r24,arcade_intro
	andi r24,0xf0
	breq 1f
	ldi r24,2
1:
	sts arcade_sound_mode,r24
	jmp NamcoFillQueue
	.size FillGameAudio,.-FillGameAudio

	.section .text.TileSprite,"ax",@progbits
	.type TileSprite,@function
TileSprite:
	lds r19,arcade_draw_closed
	tst r19
	brne 1f
	cpi r20,255
	breq 1f
	cpi r24,224
	cpc r25,r1
	brsh 1f
	cpi r22,lo8(288)
	ldi r19,hi8(288)
	cpc r23,r19
	brsh 1f
	jmp ArcadeBlitTile
1:
	ret
	.size TileSprite,.-TileSprite

	.section .text.DrawForeground,"ax",@progbits
	.type DrawForeground,@function
DrawForeground:
	lds r24,arcade_game_state+5
	sbrs r24,7
	rjmp .L_df_alive
	/* Death / team-wipe animation: render in P2 colors if P2 was last survivor. */
	lds r24,arcade_coop
	sbrc r24,4
	ori r24,8
	sts arcade_coop,r24
	call ArcadeDrawPlayer
	lds r24,arcade_coop
	andi r24,0xF7
	sts arcade_coop,r24
	rjmp .L_df_after_pl
.L_df_alive:
	lds r24,arcade_coop
	sbrc r24,1
	rjmp .L_df_p2
	call ArcadeDrawPlayer
	lds r24,arcade_draw_closed
	tst r24
	brne .L_df_ret
	rcall Hose
	lds r24,arcade_draw_closed
	tst r24
	brne .L_df_ret
.L_df_p2:
	lds r24,arcade_coop
	sbrs r24,0
	rjmp .L_df_after_pl
	sbrc r24,2
	rjmp .L_df_after_pl
	/* Skip P2 while Round 1 shaft entrance is masking the center room. */
	lds r24,arcade_intro
	cpi r24,1
	brne .L_df_p2_go
	lds r24,arcade_game_state+7
	cpi r24,1
	brne .L_df_p2_go
	lds r24,arcade_demo+1
	cpi r24,128
	brlo .L_df_after_pl
.L_df_p2_go:
	rcall CoopSwapPlayer
	call ArcadeDrawPlayer
	rcall Hose
	rcall CoopSwapPlayer
.L_df_after_pl:
	lds r24,arcade_draw_closed
	tst r24
	brne .L_df_ret
	lds r24,arcade_game_state+18
	swap r24
	andi r24,15
	breq .L_df_tail
	ldi r25,11
	mul r24,r25
	movw r30,r0
	clr r1
	subi r30,lo8(-(arcade_enemies-11))
	sbci r31,hi8(-(arcade_enemies-11))
	ld r25,Z
	andi r25,60
	breq .L_df_tail
	push r28
	mov r28,r24
	dec r24
	rcall Enemy
	mov r24,r28
	pop r28
.L_df_tail:
	rjmp DrawRocksAndEnemies
.L_df_ret:
	ret
	.size DrawForeground,.-DrawForeground

	.section .text.DrawScene,"ax",@progbits
	.type DrawScene,@function
DrawScene:
	rcall DrawSceneBackground
	rjmp DrawForeground
	.size DrawScene,.-DrawScene

	.section .text.PrepareTutorial,"ax",@progbits
	.type PrepareTutorial,@function
PrepareTutorial:
	lds r25,arcade_intro
	ldi r24,32
	sbrc r25,4
	rjmp 1f
	/* FRONT_TUTORIAL: pan smoothly 32 -> 56 over ticks 0..48 during curtain wipe
	 * so handoff from Entrance has zero jump and DIG DUG + namco both frame cleanly. */
	lds r25,arcade_game_state+1
	lds r18,arcade_game_state
	tst r25
	brne 2f
	cpi r18,48
	brsh 2f
	lsr r18
	add r24,r18
	rjmp 1f
2:
	ldi r24,56
1:
	sts arcade_next_camera_y,r24
	ldi r24,2
	sts arcade_render_scene,r24
	ret
	.size PrepareTutorial,.-PrepareTutorial

	.section .text.ArcadeDrawActors,"ax",@progbits
.global ArcadeDrawActors
	.type ArcadeDrawActors,@function
ArcadeDrawActors:
	lds r24,arcade_render_scene
	cpi r24,1
	brne 1f
	rjmp DrawScene
1:
	cpi r24,2
	brne 2f
	rjmp DrawTutorial
2:
	ret
	.size ArcadeDrawActors,.-ArcadeDrawActors

	.section .text.rodata.snd_ids,"a",@progbits
	.balign 2
.L_snd_ids:
	.byte 10,12,13,15,16,11

	.section .text.ArcadeInputFrame,"ax",@progbits
	.type ArcadeInputFrame,@function
ArcadeInputFrame:
	push r12
	push r13
	push r14
	push r15
	push r16
	push r17
	push r28
	push r29
	/* Read P2 joypad: r12 = p2_pressed_lo, r13 = p2_dir, r14 = p2_raw_pump. */
	ldi r24,1
	ldi r26,lo8(arcade_p2_old_pad)
	ldi r27,hi8(arcade_p2_old_pad)
	rcall .L_aif_read_pad
	mov r12,r18
	mov r13,r24
	mov r14,r25
	/* Read P1 joypad: r19:r18 = p1_pressed, r28 = p1_dir, r29 = p1_raw_pump. */
	ldi r24,0
	ldi r26,lo8(arcade_old_pad)
	ldi r27,hi8(arcade_old_pad)
	rcall .L_aif_read_pad
	mov r28,r24
	mov r29,r25
	lds r20,arcade_intro
	/* 1. Continue screen (arcade_intro bit 2) */
	sbrs r20,2
	rjmp .L_aif_title
	ldi r24,3
	sts arcade_render_scene,r24
	ldi r24,8
	sts arcade_next_camera_y,r24
	or r18,r12
	sbrc r18,2
	rjmp .L_aif_req1
	sbrs r18,3
	rjmp .L_aif_cont_tick
	mov r24,r29
	and r24,r14                  /* allow P1 or P2 pump held with START to continue */
	brne .L_aif_req1
	lds r24,arcade_game_state+7
	sts arcade_requested_round,r24
	ldi r24,9
	sts arcade_load_state,r24
	rjmp .L_aif_done
.L_aif_cont_tick:
	ldi r29,4
	ldi r30,lo8(gs(ArcadeContinueTick))
	ldi r31,hi8(gs(ArcadeContinueTick))
	rcall .L_aif_run_ticks
.L_aif_done_j:
	rjmp .L_aif_done
.L_aif_req1:
	ldi r24,1
	sts arcade_requested_round,r24
	rjmp .L_aif_done
	/* 2. Title screen (arcade_intro bit 7) */
.L_aif_title:
	sbrs r20,7
	rjmp .L_aif_entrance
	sts arcade_render_scene,r1
	ldi r24,8
	sts arcade_next_camera_y,r24
	/* Check active UzeNet connect/match/error state on Title screen. */
	lds r24,net_phase
	tst r24
	breq .L_aif_title_idle
	cpi r24,10                   /* NP_FAILED? */
	breq .L_aif_title_err
	cpi r24,8                    /* NP_RUN/NP_EXCH (during NetStop)/NP_STOP? */
	brsh .L_aif_title_hold
	cpi r24,7                    /* NP_ROOM: match ready! wait for TX drain */
	brne .L_aif_title_conn
	lds r24,net_tx_len
	tst r24
	brne .L_aif_title_hold
	rjmp .L_aif_req1
.L_aif_title_conn:
	/* Blink yellow arrow on UZENET row while connecting; B/Select cancels. */
	ldi r24,128
	lds r25,arcade_world_frame
	sbrc r25,3
	ldi r24,246
	sts vram+513,r24
	andi r18,5                   /* BTN_B or BTN_SELECT */
	breq .L_aif_title_hold
	ldi r24,11                   /* NP_STOP */
	sts net_phase,r24
	ldi r24,246
	sts vram+513,r24
.L_aif_title_hold:
	ldi r25,255
	sts arcade_demo+1,r25
	rjmp .L_aif_done
.L_aif_title_err:
	ldi r30,lo8(vram+513)
	ldi r31,hi8(vram+513)
	ldi r24,246
	st Z,r24
	ldi r24,225                  /* 'E' */
	std Z+9,r24
	ldi r24,229                  /* 'R' */
	std Z+10,r24
	std Z+11,r24
	mov r24,r18
	andi r24,0xfd                /* any D-pad / Start / Select / B clears error & resets ESP */
	breq .L_aif_title_idle
	ldi r24,11                   /* NP_STOP -> main() runs NetStop (clean PD3 reset) */
	sts net_phase,r24
	rcall ArcadeTitleDrawDiff
	rjmp .L_aif_title_hold
.L_aif_title_idle:
	clr r20                      /* redraw flag */
	or r18,r12                   /* accept P1 or P2 buttons on Title */
	mov r24,r18
	andi r24,12
	breq .L_aif_title_nav
	lds r24,arcade_coop
	sbrs r24,7                   /* UZENET (0x80) starts UART-v4 session */
	rjmp .L_aif_req1
	rcall NetStart
	inc r20
.L_aif_title_nav:
	mov r24,r18
	andi r24,0x30                /* UP/DOWN moves across LOCAL 1P / LOCAL 2P / UZENET */
	breq .L_aif_title_diff
	lds r25,arcade_coop
	andi r25,0xC0
	ldi r24,0x40
	sbrs r18,5
	ldi r24,0xC0                 /* -0x40 mod 256 */
	add r25,r24
	cpi r25,0xC0
	brne 2f
	clr r25
	sbrs r18,5
	ldi r25,0x80
2:
	sts arcade_coop,r25
	inc r20
.L_aif_title_diff:
	mov r24,r18
	andi r24,0xc2
	breq .L_aif_title_redraw
	lds r25,arcade_difficulty_dip
	inc r25
	sbrc r18,6
	subi r25,2
	andi r25,3
	sts arcade_difficulty_dip,r25
	inc r20
.L_aif_title_redraw:
	tst r20
	breq .L_aif_title_tick
	ldi r25,255
	sts arcade_demo+1,r25
	rcall ArcadeTitleDrawDiff
.L_aif_title_tick:
	ldi r29,7
	ldi r30,lo8(gs(ArcadeTitleTick))
	ldi r31,hi8(gs(ArcadeTitleTick))
	rcall .L_aif_run_ticks
	rjmp .L_aif_done
	/* 3. Entrance sequence (arcade_intro bit 4) */
.L_aif_entrance:
	sbrs r20,4
	rjmp .L_aif_tutorial
	lds r29,arcade_game_state+8
	or r18,r12
	andi r18,12
	breq .+2
	rjmp .L_aif_req1
	push r29
	ldi r29,6
	ldi r30,lo8(gs(ArcadeEntranceStep))
	ldi r31,hi8(gs(ArcadeEntranceStep))
	rcall .L_aif_run_ticks
	pop r29
	lds r24,arcade_game_state+8
	cp r29,r24
	brne .+2
	rjmp .L_aif_done
.L_aif_prep_tut:
	rcall PrepareTutorial
	rjmp .L_aif_done
	/* 4. Tutorial sequence (arcade_intro bit 5) */
.L_aif_tutorial:
	sbrs r20,5
	rjmp .L_aif_demo_chk
	lds r16,arcade_game_state+2
	lds r17,arcade_game_state+3
	or r18,r12
	andi r18,12
	breq 8f
	ldi r24,1
	sts arcade_requested_round,r24
	rjmp 10f
8:
	ldi r29,5
	ldi r30,lo8(gs(ArcadeTutorialStep))
	ldi r31,hi8(gs(ArcadeTutorialStep))
	rcall .L_aif_run_ticks
10:
	lds r24,arcade_game_state+2
	lds r25,arcade_game_state+3
	cp r16,r24
	cpc r17,r25
	breq .+2
	rjmp .L_aif_prep_tut
	lds r24,arcade_game_state+1
	tst r24
	breq .+2
	rjmp .L_aif_done
	lds r24,arcade_game_state
	cpi r24,52
	brsh .+2
	rjmp .L_aif_prep_tut
	rjmp .L_aif_done
	/* 5. Demo mode abort check (arcade_intro bit 6) */
.L_aif_demo_chk:
	sbrs r20,6
	rjmp .L_aif_play_btns
	mov r20,r18
	or r20,r12
	andi r20,12
	breq .L_aif_play_btns
	sts arcade_render_scene,r1
	rjmp .L_aif_req1
	/* 6. Gameplay / Demo controls */
.L_aif_play_btns:
	/* UzeNet lockstep gate (net_phase >= NP_ROOM): confirmed pads drive both players! */
	lds r24,net_phase
	cpi r24,7
	brlo .L_aif_local_btns
	/* Local Start+Select or transport fault exits cleanly back to Title. */
	lds r25,joypad1_status_lo
	andi r25,12
	cpi r25,12
	breq .L_aif_net_abort
	cpi r24,10                   /* NP_FAILED or NP_STOP */
	brsh .L_aif_net_abort
	cpi r24,8                    /* NP_RUN? */
	breq .L_aif_net_run
	cpi r24,7                    /* NP_ROOM: submit first UM_EXCHANGE */
	brne .L_aif_net_hold
	rcall NetExchangeLocal
.L_aif_net_hold:
	rjmp .L_aif_post_ticks
.L_aif_net_abort:
	ldi r24,11                   /* NP_STOP -> main() runs NetStop */
	sts net_phase,r24
	ldi r24,4
	sts arcade_load_state,r24
	rjmp .L_aif_post_ticks
.L_aif_net_run:
	/* Decode confirmed seat 1 -> P2 and seat 0 -> P1 via CoopDecodePad. */
	lds r24,net_rx_buf+4
	ldi r26,lo8(arcade_p2_old_pad)
	ldi r27,hi8(arcade_p2_old_pad)
	rcall .L_aif_net_pad
	mov r12,r18
	mov r13,r24
	mov r14,r25
	lds r24,net_rx_buf+3
	ldi r26,lo8(arcade_old_pad)
	ldi r27,hi8(arcade_old_pad)
	rcall .L_aif_net_pad
	mov r28,r24
	mov r29,r25
	rjmp .L_aif_dir_done
.L_aif_local_btns:
	sbrs r18,3
	rjmp 11f
	lds r20,arcade_life
	cpi r20,6
	brlo 111f
	ldi r20,1
	sts arcade_requested_round,r20
	rjmp 11f
111:
	lds r21,arcade_game_state+19
	ldi r20,1
	eor r20,r21
	sts arcade_game_state+19,r20
11:
	sbrs r18,2
	rjmp 12f
	ldi r20,1
	sts arcade_requested_round,r20
12:
	/* Level-skip cheat: X/R=+1, Y=+4, L=-1. */
	clr r20
	sbrc r19,1
	ldi r20,1
	sbrc r19,3
	ldi r20,1
	sbrc r18,1
	ldi r20,4
	sbrc r19,2
	ldi r20,255
	tst r20
	breq .L_aif_dir_done
	lds r18,arcade_game_state+7
	add r18,r20
	brne 121f
	ldi r18,1
121:
	sts arcade_requested_round,r18
.L_aif_dir_done:
	lds r24,arcade_game_state+19
	tst r24
	breq .+2
	rjmp .L_aif_post_ticks
	call ArcadeGameTicks
	mov r16,r24
.L_aif_tick_loop:
	tst r16
	brne .+2
	rjmp .L_aif_post_ticks
	lds r19,arcade_intro
	sbrs r19,6
	rjmp .L_aif_latch
	/* Demo script feed */
	lds r24,arcade_game_state+5
	sbrs r24,7
	rjmp 14f
	lds r24,arcade_game_state+6
	cpi r24,50
	breq .L_aif_demo_end
	ldi r28,8
	ldi r29,48
	rjmp .L_aif_latch
14:
	call ArcadeDemoFinished
	tst r24
	brne .L_aif_demo_end
	call ArcadeDemoStep
	tst r24
	breq .L_aif_demo_end
	call ArcadeDemoCommand
	mov r28,r24
	andi r28,15
	mov r29,r24
	andi r29,48
	lds r19,arcade_intro
	rjmp .L_aif_latch
.L_aif_demo_end:
	ldi r24,4
	sts arcade_load_state,r24
	rjmp .L_aif_post_ticks
.L_aif_latch:
	mov r17,r29
	sbrc r19,6
	rjmp .L_aif_sim
	mov r24,r29
	ldi r26,lo8(arcade_old_pad+1)
	ldi r27,hi8(arcade_old_pad+1)
	rcall CoopLatchPump
	mov r17,r24
	lds r24,arcade_coop
	sbrs r24,0
	rjmp .L_aif_sim
	mov r24,r14
	ldi r26,lo8(arcade_p2_old_pad+1)
	ldi r27,hi8(arcade_p2_old_pad+1)
	rcall CoopLatchPump
	mov r12,r24
.L_aif_sim:
	sts arcade_game_state+8,r1
	sts arcade_game_state+17,r1
	cpi r19,1
	brne 17f
	ldi r24,1
	call ArcadeSoundPending
	cpse r24,r1
	rjmp 17f
	sts arcade_intro,r1
17:
	call ArcadeFruitScore
	ldi r24,8
	call ArcadeSoundPending
	call ArcadeRoundWait
	tst r24
	breq 18f
.L_aif_esc_fruit:
	call ArcadeEscapeFrame
	call ArcadeFruitFrame
	rjmp .L_aif_tick_next
18:
	call ArcadeBonusFrame
	lds r24,arcade_life
	tst r24
	brne 19f
	lds r24,arcade_game_state+5
	sbrs r24,7
	call ArcadeRoundTimers
19:
	lds r24,arcade_coop
	sbrs r24,1
	rcall CoopCrushTick
	lds r24,arcade_coop
	sbrs r24,0
	rjmp 20f
	sbrc r24,2
	rjmp 20f
	rcall CoopSwapPlayer
	rcall CoopCrushTick
	rcall CoopSwapPlayer
20:
	lds r15,arcade_life
	ldi r24,3
	call ArcadeSoundPending
	call ArcadeLifeFrame
	tst r24
	brne .L_aif_esc_fruit
	/* P1 movement & terrain */
	lds r24,arcade_coop
	sbrs r24,1
	rcall .L_aif_one_move_p1
	/* P2 movement & terrain */
	lds r24,arcade_coop
	sbrs r24,0
	rjmp 21f
	sbrc r24,2
	rjmp 21f
	lds r24,arcade_game_state+5
	sbrc r24,7
	rjmp 21f
	rcall CoopSwapPlayer
	mov r24,r13
	mov r20,r12
	rcall .L_aif_one_move
	rcall CoopSwapPlayer
21:
	call ArcadeEscapeFrame
	call ArcadeFruitFrame
	ldi r24,7
	call ArcadeSoundPending
	call ArcadeRoundClear
	tst r24
	breq .+2
	rjmp .L_aif_tick_next
	lds r24,arcade_game_state+5
	sbrs r24,7
	rjmp 22f
	lds r24,arcade_game_state+35
	sbrs r24,1
	rjmp 221f
22:
	call ArcadeRocksFrame
	call ArcadeEnemiesFrame
	rjmp 23f
221:
	lds r24,arcade_game_state+27
	inc r24
	sts arcade_game_state+27,r24
23:
	/* P1 harpoon & contact */
	lds r24,arcade_coop
	sbrs r24,1
	rcall .L_aif_one_harp_p1
	/* P2 harpoon & contact */
	lds r24,arcade_coop
	sbrs r24,0
	rjmp .L_aif_snds
	sbrc r24,2
	rjmp .L_aif_snds
	lds r24,arcade_game_state+5
	sbrc r24,7
	rjmp .L_aif_snds
	rcall CoopSwapPlayer
	mov r24,r12
	rcall .L_aif_one_harp
	rcall CoopSwapPlayer
.L_aif_snds:
	/* Sound triggers from arcade_game_state[17] (compact loop). */
	lds r15,arcade_game_state+17
	tst r15
	breq 25f
	ldi r26,lo8(.L_snd_ids)
	ldi r27,hi8(.L_snd_ids)
	ldi r19,6
241:
	lsr r15
	brcc 242f
	movw r30,r26
	lpm r24,Z
	push r26
	push r27
	push r19
	call ArcadeSoundRequest
	pop r19
	pop r27
	pop r26
242:
	adiw r26,1
	dec r19
	brne 241b
25:
	call ArcadeDirtScore
.L_aif_tick_next:
	dec r16
	rjmp .L_aif_tick_loop
.L_aif_post_ticks:
	/* If this frame ran a granted UzeNet lockstep step (NP_RUN), submit next pad! */
	lds r24,net_phase
	cpi r24,8
	brne 1f
	rcall NetExchangeLocal
1:
	lds r24,arcade_intro
	lds r19,arcade_life
	tst r24
	brne 26f
	cpi r19,7
	brne 26f
	lds r24,arcade_progress
	sbrc r24,7
	rjmp .L_aif_snd_off
	ldi r24,8
	sts arcade_load_state,r24
	rjmp .L_aif_snd_off
26:
	tst r19
	breq .+2
	rjmp .L_aif_snd_off
	lds r24,arcade_progress
	sbrc r24,5
	rjmp .L_aif_snd_off
	lds r24,arcade_game_state+19
	tst r24
	breq .+2
	rjmp .L_aif_snd_off
	lds r24,arcade_game_state+5
	sbrc r24,7
	rjmp .L_aif_snd_off
	/* Walking/idle BGM: in 1P silenced if crushed; in 2P plays if either living player walks. */
	lds r18,arcade_coop
	sbrc r18,0
	rjmp .L_aif_snd_2p
	lds r24,arcade_game_state+24
	sbrc r24,0
	rjmp .L_aif_snd_off
.L_aif_snd_2p:
	ldi r25,1
	sbrc r18,1
	rjmp .L_aif_snd_p2
	mov r24,r28
	rcall .L_aif_chk_walk
	tst r24
	brne .L_aif_snd_wr
.L_aif_snd_p2:
	sbrs r18,0
	rjmp .L_aif_snd_idle
	sbrc r18,2
	rjmp .L_aif_snd_idle
	rcall CoopSwapPlayer
	mov r24,r13
	rcall .L_aif_chk_walk
	rcall CoopSwapPlayer
	tst r24
	brne .L_aif_snd_wr
	rjmp .L_aif_snd_idle
.L_aif_snd_off:
	ldi r25,0
.L_aif_snd_idle:
	ldi r24,0
.L_aif_snd_wr:
	sts arcade_sound_ram+17,r24
	sts arcade_sound_ram+18,r25
	/* Smooth camera follow: clamp(targetY - 80, 8, 72) slewed by +/-2 px/frame.
	 * In 2P: midpoint of living players, or lone survivor if one is down. */
	subi r19,3
	cpi r19,3
	brlo .L_aif_cam8
	lds r24,arcade_game_state+1
	lds r25,arcade_coop
	sbrs r25,0
	rjmp 261f
	sbrc r25,1
	rjmp 262f
	sbrc r25,2
	rjmp 261f
	lds r25,arcade_p2_state+1
	add r24,r25
	ror r24
	rjmp 261f
262:
	lds r24,arcade_p2_state+1
261:
	cpi r24,88
	brlo 27f
	cpi r24,152
	brsh 28f
	subi r24,80
	rjmp 29f
27:
	ldi r24,8
	rjmp 29f
28:
	ldi r24,72
29:
	lds r18,arcade_camera_y
	sub r24,r18
	cpi r24,3
	brge 30f
	cpi r24,lo8(-2)
	brge 31f
	ldi r24,lo8(-2)
	rjmp 31f
30:
	ldi r24,2
31:
	add r24,r18
	rjmp .L_aif_cam_wr
.L_aif_cam8:
	ldi r24,8
.L_aif_cam_wr:
	sts arcade_next_camera_y,r24
	ldi r24,1
	sts arcade_render_scene,r24
	pop r29
	pop r28
	pop r17
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	rjmp ArcadeBlink1P
.L_aif_done:
	pop r29
	pop r28
	pop r17
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	ret
/* Shared joypad reader + edge/old_pad update: r24=port, X=&old_pad.
 * Returns r19:r18=newly_pressed, r24=dir, r25=raw_pump. */
.L_aif_read_pad:
	push r26
	push r27
	call ReadJoypad
	pop r27
	pop r26
	movw r20,r24
.L_aif_pad_edge:
	andi r21,0x3f
	ld r22,X+
	ld r23,X
	movw r18,r22
	com r18
	com r19
	and r18,r20
	and r19,r21
	andi r23,0xc0
	or r21,r23
	st X,r21
	st -X,r20
	rjmp CoopDecodePad
.L_aif_net_pad:
	clr r25
	movw r20,r24
	rjmp .L_aif_pad_edge
/* Shared frontend tick loop: Z=gs(TickFn), r29=next_load_state. */
.L_aif_run_ticks:
	push r30
	push r31
	call ArcadeGameTicks
	mov r28,r24
	pop r31
	pop r30
1:
	tst r28
	breq 3f
	push r30
	push r31
	icall
	pop r31
	pop r30
	cpse r24,r1
	rjmp 2f
	sts arcade_load_state,r29
2:
	dec r28
	rjmp 1b
3:
	ret
/* Shared helpers for P1/P2 movement, harpoon/contact, and walking-BGM checks. */
.L_aif_one_move_p1:
	mov r24,r28
	mov r20,r17
.L_aif_one_move:
	lds r25,arcade_game_state+24
	sbrc r25,0
	ret
	lds r25,arcade_game_state+5
	sbrc r25,7
	ret
	ldi r25,5
	cp r15,r25
	breq 1f
	ldi r22,1
	sbrc r20,5
	ldi r22,0
	call ArcadeCombatPlayer
1:
	call ArcadePlayerTerrain
	lds r24,arcade_coop
	sbrc r24,0
	jmp ArcadeDirtScore
	ret
.L_aif_one_harp_p1:
	mov r24,r17
.L_aif_one_harp:
	lds r25,arcade_game_state+24
	sbrs r25,0
	rjmp 1f
	jmp ArcadeHarpoonClearCable
1:
	call ArcadeHarpoonFrame
	lds r24,arcade_game_state+24
	sbrs r24,0
	jmp ArcadePlayerContact
	ret
.L_aif_chk_walk:
	cpi r24,8
	breq 2f
	lds r24,arcade_game_state+24
	sbrc r24,0
	rjmp 2f
	lds r24,arcade_game_state+5
	sbrc r24,3
	rjmp 2f
	lds r24,arcade_game_state+23
	sbrc r24,1
	rjmp 2f
	ldi r24,1
	ret
2:
	clr r24
	ret
	.size ArcadeInputFrame,.-ArcadeInputFrame

	.section .text.ArcadeFrame,"ax",@progbits
.global ArcadeFrame
	.type ArcadeFrame,@function
ArcadeFrame:
	lds r24,arcade_post_busy
	tst r24
	breq 1f
	lds r24,arcade_overruns
	inc r24
	sts arcade_overruns,r24
	ret
1:
	ldi r24,1
	sts arcade_post_busy,r24
	lds r24,arcade_load_state
	cpi r24,1
	breq 2f
	cpi r24,4
	brlo 3f
2:
	sts arcade_sound_ram+17,r1
	sts arcade_sound_ram+18,r1
	rcall FillGameAudio
	rcall NetPoll
	sts arcade_post_busy,r1
	ret
3:
	cpi r24,2
	brlo 5f
	lds r25,arcade_old_pad+1
	andi r25,0x3f
	sts arcade_old_pad+1,r25
	cpi r24,2
	brne 4f
	call ArcadeSoundInit
	lds r24,arcade_game_state+7
	cpi r24,1
	brne 4f
	call ArcadeIntroStart
4:
	rcall ArcadeApplyRoundVisuals
	ldi r24,1
	call SetSpriteVisibility
	sts arcade_load_state,r1
5:
	call ArcadeEntryTerrain
	rcall NetPoll
	rcall ArcadeInputFrame
	rcall FillGameAudio
	lds r24,arcade_world_frame
	lds r25,arcade_world_frame+1
	adiw r24,1
	sts arcade_world_frame,r24
	sts arcade_world_frame+1,r25
	sts arcade_post_busy,r1
	ret
	.size ArcadeFrame,.-ArcadeFrame

	.section .text.ArcadePublishCamera,"ax",@progbits
.global ArcadePublishCamera
	.type ArcadePublishCamera,@function
ArcadePublishCamera:
	call RestoreSceneTiles
	lds r24,arcade_post_busy
	tst r24
	breq 1f
	lds r24,arcade_overruns
	inc r24
	sts arcade_overruns,r24
	sts arcade_render_scene,r1
	ret
1:
	rcall ArcadeFrame
	lds r24,arcade_next_camera_y
	sts arcade_camera_y,r24
	ret
	.size ArcadePublishCamera,.-ArcadePublishCamera

	.section .text.startup.main,"ax",@progbits
.global main
	.type main,@function
main:
	rcall ArcadeStageCacheInit
	ldi r25,hi8(arcade_game_tiles)
	rcall .L_main_bank
	ldi r22,15
	ldi r24,lo8(arcade_round_palettes)
	ldi r25,hi8(arcade_round_palettes)
	call SetPalette
	rcall ArcadeEepromLoad
	ldi r24,0
	call ReadJoypad
	sts arcade_old_pad,r24
	sts arcade_old_pad+1,r25
	ldi r24,1
	call SetSpriteVisibility
	ldi r24,1
	rcall .L_main_init_game
	call ArcadeSoundInit
	rcall .L_main_title
	rcall ArcadeFrame
	ldi r24,1
	sts namco_countdown,r24
	sts namco_underruns,r1
	lds r24,arcade_next_camera_y
	sts arcade_camera_y,r24
	ldi r22,15
	ldi r24,lo8(arcade_intro_black_palette)
	ldi r25,hi8(arcade_intro_black_palette)
	call SetPalette
	ldi r24,lo8(gs(ArcadePublishCamera))
	ldi r25,hi8(gs(ArcadePublishCamera))
	call SetUserPreVsyncCallback
	ldi r17,1
	ldi r16,3
.L_main_loop:
	ldi r24,1
	ldi r25,0
	call WaitVsync
	lds r24,net_phase
	cpi r24,11                   /* NP_STOP requested by Title or Gameplay? */
	brne 0f
	rcall NetStop
0:
	lds r24,arcade_requested_round
	tst r24
	brne 1f
	lds r24,arcade_progress
	sbrs r24,6
	rjmp 2f
1:
	lds r24,arcade_load_state
	tst r24
	breq 3f
2:
	lds r24,arcade_load_state
	cpi r24,4
	brlo .L_main_loop
3:
	lds r28,arcade_load_state
	lds r24,arcade_requested_round
	ldi r29,0
	tst r24
	brne 4f
	cpi r28,4
	brsh 4f
	ldi r29,1
4:
	sts arcade_load_state,r17
	ldi r24,0
	call SetSpriteVisibility
	call RestoreBackground
	call RestoreSceneTiles
	sts arcade_render_scene,r1
	sts free_tile_index,r1
	ldi r30,lo8(palette)
	ldi r31,hi8(palette)
	ldi r24,226
5:
	st Z+,r1
	dec r24
	brne 5b
	rcall ArcadeEepromSave
	cpi r28,8
	brne 6f
	rcall NetStop
	ldi r25,hi8(arcade_game_tiles)
	rcall .L_main_bank
	call ArcadeContinueInit
	call ArcadeSoundInit
	sts arcade_render_scene,r16
	sts arcade_next_camera_y,r28
	rjmp .L_main_done
6:
	cpi r28,4
	brne 7f
	rcall NetStop
	lds r24,arcade_coop
	andi r24,0xC0                /* deactivate 2P during Title/Entrance/Tutorial/Demo */
	sts arcade_coop,r24
	rcall .L_main_title
	rjmp .L_main_snd
7:
	cpi r28,7
	brne 8f
	ldi r25,hi8(arcade_title_tiles)
	rcall .L_main_bank
	call ArcadeEntranceInit
.L_main_tut:
	rcall PrepareTutorial
.L_main_snd:
	call ArcadeSoundInit
	rjmp .L_main_done
8:
	cpi r28,6
	brne 9f
	ldi r25,hi8(arcade_tutorial_tiles)
	rcall .L_main_bank
	call ArcadeTutorialInit
	rjmp .L_main_tut
9:
	tst r29
	breq 10f
	call ArcadeLoadNextRound
	rjmp .L_main_done
10:
	ldi r25,hi8(arcade_game_tiles)
	rcall .L_main_bank
	/* Activate 2P iff LOCAL 2P (0x40) or active UzeNet (NP_ROOM), and not Attract Demo. */
	lds r25,arcade_coop
	andi r25,0xC0
	ldi r24,3
	cpi r28,5
	breq 11f
	sbrc r25,6
	ori r25,1
	lds r24,net_phase
	cpi r24,7
	brne 101f
	ori r25,1
101:
	lds r24,arcade_requested_round
11:
	sts arcade_coop,r25
	rcall .L_main_init_game
	cpi r28,5
	brne 12f
	ldi r24,2
	call ArcadeEnemyDifficulty
	lds r24,arcade_intro
	andi r24,2
	call ArcadeDemoInit
	rjmp .L_main_snd
12:
	sts arcade_intro,r1
	cpi r28,9
	brne .L_main_done
	call ArcadeSoundInit
	call ArcadeIntroStart
.L_main_done:
	sts arcade_requested_round,r1
	ldi r24,3
	tst r29
	brne 13f
	cpi r28,4
	brsh 13f
	ldi r24,2
13:
	sts arcade_load_state,r24
	rjmp .L_main_loop
.L_main_title:
	ldi r25,hi8(arcade_title_tiles)
	rcall .L_main_bank
	call ArcadeTitleInit
	rjmp ArcadeTitleDrawDiff
.L_main_bank:
	clr r24
	jmp SetTileTable
.L_main_init_game:
	call ArcadeInitStage
	call ArcadeEnemiesInit
	call ArcadeRocksInit
	call ArcadeCombatInit
	call ArcadeLifeInit
	call ArcadeProgressInit
	jmp ArcadeFruitInit
	.size main,.-main
