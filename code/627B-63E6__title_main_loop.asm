; =============================================================================
; 627B-63E6 title_main_loop
; =============================================================================

; --- title_reset ------------------------------------------------
; @done
; Return-to-title entry (abort key / game over): zero the score
; buffers and reload the hi-score from the hall-of-fame top entry,
; then fall into title_screen.
title_reset:
	call reset_scores
	call load_hiscore

; --- title_screen -----------------------------------------------
; @done
; Draw the title page: banner, OXYGEN logo + credit, key list,
; hall of fame, "Press ENTER to start"; wait for ENTER, then start
; a new game (4 lives, level 0) at start_level.
title_screen:
	ld a,$07
	call load_hiscore
	call cls
	ld hl,txt_title
	ld d,$00
	ld e,d
	ld b,$3A
	call print_string
	ld hl,logo_line1
	ld e,$02
	ld d,$02
	ld b,$39
	call print_string
	ld hl,logo_line2
	ld e,$03
	ld d,$02
	ld b,$39
	call print_string
	ld hl,txt_software
	ld d,$0A
	ld e,$02
	ld b,$39
	call print_string
	ld hl,txt_copyright
	ld d,$0A
	ld e,$03
	ld b,$39
	call print_string
	ld hl,txt_keys1
	ld e,$06
	ld d,$00
	ld b,$3B
	call print_string
	ld hl,txt_keys2
	ld e,$07
	ld d,$00
	call print_string
	ld hl,txt_keys3
	ld e,$08
	ld d,$00
	call print_string
	ld hl,txt_keys4
	ld e,$09
	ld d,$00
	call print_string
	ld e,$00
	ld d,$15
	ld b,$00
	ld hl,blank_line
.menu_rows:
	push de
	call print_string
	pop de
	ld d,$15
	ld hl,blank_line
	ld b,$00
	inc e
	ld a,e
	cp $0E
	jr nz,.menu_rows
	ld e,$00
	ld d,$15
	ld hl,txt_high_scores
	ld b,$06
	call print_string
	ld hl,hall_of_fame
	ld d,$15
	ld b,$08
	ld e,$02
.hof_loop:
	push bc
	push de
	ld b,$06
	call print_string
	pop de
	pop bc
	inc e
	djnz .hof_loop
	ld e,$0C
	ld d,$00
	ld b,$BC
	ld hl,txt_press_enter
	call print_string
	ld b,$00
.pause:
	djnz .pause
	ld bc,KB_ENTER_H
.wait_enter:
	in a,(c)
	and $01
	jr nz,.wait_enter
	call reset_score
	ld a,$04
	ld (lives),a
	ld a,$00
	ld (level),a

; --- start_level --------------------------------------------------
; @done
; Begin a level (or re-begin after losing a life): black screen,
; copy the level template into the working map, spawn Dan + the
; monsters, oxygen = 24 units, draw gauge and map.
start_level:
	ld a,$00
	call cls
	call load_level
	call init_level_actors
	ld a,$18
	ld (oxygen),a
	ld a,$18
	ld (oxygen_timer),a
	call draw_oxygen_gauge
	call draw_map

; --- main_loop ----------------------------------------------------
; @done
; One frame: print scores, move Dan (keys), check his fall, draw
; him, restore map under monsters, run the monster state machine,
; Dan-vs-monster collision, bottle spawn/pickup, oxygen tick.
; Oxygen empty -> lose_life. SPACE or 0 -> back to the title.
; check_level_done (called from the collision loop path) jumps out
; to start_level when all monsters are dead.
main_loop:
	call print_scores
	call update_dan
	call check_dan_fall
	call draw_dan
	call restore_monster_tiles
	call update_monsters
	ld a,(monster_count)
	ld b,a
	ld ix,monster_table
.coll_loop:
	ld a,(ix+MOB.flags)
	and $0C
	jr z,.coll_next
	push bc
	call check_dan_collision
	pop bc
.coll_next:
	ld de,MOB	; next monster record
	add ix,de
	djnz .coll_loop
	call spawn_bottle
	call check_bottle_pickup
	call oxygen_tick
	ld a,(oxygen)
	cp $00
	jp z,lose_life
	call draw_lives
	ld bc,KB_0_6
	in a,(c)
	and $01
	ld e,a
	ld bc,KB_SPACE_B
	in a,(c)
	and $01
	or e
	jp z,title_reset
	ld h,$00
	ld b,$1F
.frame_delay:
	ld a,$00
.delay_inner:
	push af
	pop af
	dec a
	jr nz,.delay_inner
	djnz .frame_delay
	call check_level_done
	jr main_loop

; --- lose_life ----------------------------------------------------
; @done
; Dan died (monster touch or oxygen out): death sound, lives-1;
; restart the level, or return to the title when no lives remain.
lose_life:
	ld a,(lives)
	call play_death_sfx
	dec a
	ld (lives),a
	jr z,.game_over
	call draw_lives
	jp start_level

.game_over:
	nop
	jp title_screen
