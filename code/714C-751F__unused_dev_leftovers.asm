; =============================================================================
; 714C-751F unused_dev_leftovers -- DEAD development-system remnants
; =============================================================================
; Nothing in here is reachable (verified: no live refs, no computed jumps in
; the binary). It is the tail of the development environment's memory saved
; onto the tape: a keystroke recorder that saved to the TRS-80 disk file
; "FUNNY/CIM", plus stale earlier-build copies of a dozen game routines.
; Where a stale operand happens to equal a final-build label it is written
; symbolically; old-build addresses ($76xx buffers, $58xx/$59xx code) that no
; longer exist stay numeric. See docs/leftover_source.md for the full story.

; TRS-80 DOS entry vectors (dead code context - foreign machine)
TRS_ERROR	EQU $4409	; @ERROR: report DOS status in a
TRS_CLOSE	EQU $4428	; @CLOSE
TRS_READ	EQU $4436	; @READ
TRS_WRITE	EQU $4439	; @WRITE
TRS_REWIND	EQU $443F	; @REW (?)


; --- unused_recorder ----------------------------------------------
; @done
; DEAD dev leftover, entered mid-routine: a keystroke recorder from
; the development build. Tracks key press/release bits in (hl),
; encodes strokes into b and appends them to a buffer; special key
; codes $3C/$78 switch modes. All state lives in old-build variables
; at $76xx (that RAM now holds the sprite font). The stray
; "jr play_monster_sfx+$13	; stale old-build target" targets land in whatever the final build left there.
unused_recorder:
	jr nc,unused_append_move.write_part2
	jp .advance

	bit 6,(hl)
	jr z,.chk_pressed
	dec a
	jr nz,play_monster_sfx+$13	; = the final ret of the live sfx wrapper (stale old-build target)
	res 6,(hl)
	jr play_monster_sfx+$13	; stale old-build target

.chk_pressed:
	bit 1,(hl)
	jr z,.chk_release
	ld a,b
	cp $3C
	jr nz,.chk_key2
	res 1,(hl)
	set 2,(hl)
	ld b,$01
	jp .advance

.chk_key2:
	cp $78
	jr nz,.give_up
	ld a,$02
	ld b,a
	ld ($7630),a
	res 1,(hl)
	set 6,(hl)
	call unused_append_move
	ld b,$02
	jp .advance

.chk_release:
	bit 2,(hl)
	jr z,.give_up
	ld a,b
	add a,$02
	ld b,a
	jr z,.stroke_done
	cp $03
	jp c,.give_up
.stroke_done:
	res 2,(hl)
	set 7,(hl)
	jr play_monster_sfx+$13	; stale old-build target

.give_up:
	call unused_clear_sound
	ld hl,sprite_font+$2D
	jp $592B

.advance:
	call unused_append_move
	call restore_monster_tiles.next
	jp $6F3F

; --- unused_append_move -------------------------------------------
; @done
; Append the stroke in b to the record buffer at ($7658); when the
; write pointer reaches the buffer end ($765A), write the recording
; to the dev-system disk file "FUNNY/CIM:0" through the TRS-80 DOS
; vectors (TRS_WRITE etc.) - proof the game was developed on a
; TRS-80 with a disk system.
unused_append_move:
	ld hl,($7658)
	ld (hl),b
	inc hl
.store_ptr:
	ld ($7658),hl
	ld de,($765A)
	or a
	sbc hl,de
	ret nz
	ld de,unused_cim_filespec
	call TRS_WRITE
	jp nz,unused_dos_error
.write_part2:
	inc (ix+$04)
	call TRS_WRITE
	jp nz,unused_dos_error
	dec (ix+$04)
	ld hl,unused_old_buffer
	jr .store_ptr

; --- unused_replay_hook -------------------------------------------
; @done
; Per-frame hook of the recorder: when the record flag ($762C) is
; set, step the game and flush; jp z,$01F8 returns into dev-system
; ROM/monitor.
unused_replay_hook:
	ei
	ld a,($762C)
	or a
	jp z,$01F8
	call $6F34
	call unused_flush_close
	ret

; --- unused_flush_close -------------------------------------------
; @done
; Flush the partial record buffer to "FUNNY/CIM", rewind/verify by
; reading until an end-of-file style code ($1C/$1D), then close the
; file. Any DOS status error goes to unused_dos_error.
unused_flush_close:
	ld a,($762E)
	or a
	jr nz,.reset_flags
	ld a,($762D)
	or a
	jr z,.reset_flags
	ld de,unused_cim_filespec
	ld hl,($7658)
	ld bc,unused_old_buffer
	or a
	sbc hl,bc
	jr z,.rewind
	dec h
	jr nz,.set_len
	dec l
	inc l
	jr z,.set_len
	call TRS_WRITE
	jp nz,unused_dos_error
	inc (ix+$04)
.set_len:
	ld (ix+$05),l
	call TRS_WRITE
	jp nz,unused_dos_error
.rewind:
	call TRS_REWIND
	jp nz,unused_dos_error
.read_loop:
	call TRS_READ
	jr z,.read_loop
	cp $1C
	jr z,.close
	cp $1D
	jp nz,unused_dos_error
.close:
	call TRS_CLOSE
	jp nz,unused_dos_error
.reset_flags:
	xor a
	ld ($762C),a
	ld ($762E),a
	jp $6F3F

; --- unused_save_prompt -------------------------------------------
; @done
; Dev save/load menu: prompts (text pointers now land inside the
; final build's sprite_font - stale) and waits for T (tape?) or
; D (disk?); D re-prompts with a second message and sets up a
; 7-stroke replay. Reads old-build flags at $587A/$76xx.
unused_save_prompt:
	ld a,$02
	ld ($762D),a
	ld a,($587A)
	or a
	jp nz,$6F3F
.ask:
	ld hl,unused_banner_text+$2B
	ld bc,unused_cim_filespec
	call unused_prompt_key
	cp $54
	jp z,$6F3F
	cp $44
	jr nz,.ask
	ld hl,sprite_font+$1B
	ld bc,unused_cim_filespec
	call unused_prompt_key
	ld a,$07
	ld ($7630),a
	ld a,$01
	ld ($762F),a
	jp $6FF4

; --- unused_dos_error ---------------------------------------------
; @done
; Store the DOS status, then display it via the TRS-80 @ERROR
; vector and bail into old-build code at $58DA.
unused_dos_error:
	ld ($762E),a
	or $C0
	call TRS_ERROR
	jp $58DA

; --- unused_prompt_key --------------------------------------------
; @done
; Print the message at hl via the old-build print routine ($592F),
; then wait for a key via a dev-ROM call ($0040); returns the key
; under the old-build cursor in a.
unused_prompt_key:
	push de
	push bc
	call $592F
	pop hl
	ld b,$1F
	call $0040
	jp c,$58D7
	pop de
	ld a,(hl)
	ret

; --- unused_fragments ---------------------------------------------
; @done
; Orphan tails of overwritten routines. The second one gates on an
; old sound flag ($53C0) and jumps into what is now the middle of
; dan_dig_common - a stale target that only lined up in the old
; build.
unused_fragments:
	xor d
	ld d,e
	ld (hl),$00
	pop hl
	ld a,(hl)
	ret

	ret z
	ld b,a
	ld a,($53C0)
	cp $02
	jp z,dan_dig_common.finish
	ld a,b
	jp $6B30

; --- unused_clear_sound -------------------------------------------
; @done
; Clear an old-build sound/flag byte at $53BA.
unused_clear_sound:
	push af
	xor a
	ld ($53BA),a
	pop af
	ret

; --- unused_show_banner -------------------------------------------
; @done
; One-shot (latched via $7632): print the Apparat assembler banner
; at unused_banner_text with the old-build print routine.
unused_show_banner:
	ld a,($7632)
	or a
	ret nz
	inc a
	ld ($7632),a
	ld hl,unused_banner_text
	jp $592F

; --- unused_cim_filespec ------------------------------------------
; @done
; TRS-80 DOS file spec of the keystroke recording ("FUNNY" was the
; dev-system name of the game), $03-terminated, plus the recorder's
; default header bytes and fill.
unused_cim_filespec:
	DM "FUNNY/CIM:0"
	DB $03
	DB $11,$00,$20,$03
	DS 16,$FF
	DS 18,0

; --- unused_old_buffer --------------------------------------------
; @done
; The recorder's buffer base ($72E8) - in the old build this was
; free RAM; the final build left a 5-byte tail of a mon_ladder_below
; copy here.
unused_old_buffer:
	ld h,a
	cp $84
	pop de
	ret

; --- unused_seek_dan2 ---------------------------------------------
; @done
; Second stale copy of the seek-toward-Dan helper (see
; unused_mon_gravity); this one decays into garbage at the end
; (ld bc,$1982 / ld (hl),b) where the next build overwrote it.
unused_seek_dan2:
	push hl
	push de
	push bc
	push ix
	ld a,(hi_digits+8)
	ld h,a
	sla a
	ld c,a
	ld e,(ix+$00)
	ld ix,man_pos
	ld l,(ix+MAN.x)
	ld a,e
	sub l
	ld d,a
	add a,h
	cp c
	jr nc,unused_seek_dan2+$35	; lands mid-instruction (copy is corrupt)
	ld a,e
	ld c,$01
	bit 7,a
	jr z,.store_dy
	ld a,c
	bit 7,a
	jr z,.store_dy
	ld a,c
	xor $FE
	ld c,a
.store_dy:
	ld (ix+MOB.dy),c
	ld (ix+MOB.dx),$00
	ld bc,$1982
	ld (hl),b
	scf
	pop ix
	pop bc
	pop de
	pop hl
	ret

; --- unused_mon_gravity2 ------------------------------------------
; @done
; Stale earlier-build copy of monster_gravity - identical logic,
; still calls the live read_map.
unused_mon_gravity2:
	push de
	inc e
	call read_map
	cp $80
	jr z,.chk_right
	cp $93
	jr nc,.bounce
	jr .done

.chk_right:
	inc d
	call read_map
	cp $80
	jr z,.fall
	cp $93
	jr nc,.bounce
.done:
	pop de
	ret

.fall:
	pop de
	inc e
	push de
	ld (ix+MOB.timer),$A0
	ld (ix+MOB.dx),$00
	ld (ix+MOB.dy),$00
	ld a,(ix+MAN.state)
	and $03
	or $08
	ld (ix+MAN.state),a
	jr .done

.bounce:
	ld a,(ix+MOB.dx)
	xor $FE
	ld (ix+MOB.dx),a
	jr .done

; --- unused_oxy_add2 ----------------------------------------------
; @done
; Stale copy: +10 to an old oxygen/seek byte, then the dead seek
; helper. Pairs with unused_oxy_sub2 (-18, i.e. $EE).
unused_oxy_add2:
	ld a,$0A
	ld (hi_digits+8),a
	call unused_mon_gravity
	ret

; --- unused_oxy_sub2 ----------------------------------------------
; @done
unused_oxy_sub2:
	ld a,$EE
	ld (hi_digits+8),a
	call unused_mon_gravity
	ret

; --- unused_restore_tiles2 ----------------------------------------
; @done
; Stale copy of restore_monster_tiles, partially overwritten: two
; garbage bytes replace a branch (ld bc,$9982 / ld (hl),b) and the
; djnz falls mid-instruction. Kept byte-exact.
unused_restore_tiles2:
	push af
	push bc
	push de
	push ix
	ld ix,monster_table
	ld a,(monster_count)
	ld b,a
	dec a
	sla a
	sla a
	sla a
	ld e,a
	ld d,$00
	add ix,de
	ld a,(ix+MOB.flags)
	and $0C
	or a
	jr z,unused_restore_tiles2+$38	; lands mid-instruction (copy is corrupt)
	cp $08
	jr z,unused_restore_tiles2+$38	; lands mid-instruction (copy is corrupt)
	ld bc,$9982
	ld (hl),b
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	ld a,(ix+MOB.tile_l)
	call $6776
	inc d
	ld a,(ix+MOB.tile_r)
	call $6776
	ld de,$FFF8
	add ix,de
	djnz unused_restore_tiles2+$1D	; lands mid-instruction (copy is corrupt)
	pop ix
	pop de
	pop bc
	pop af
	ret

; --- unused_level_done2 -------------------------------------------
; @done
; Stale copy of check_level_done - still calls the live
; print_string/add_points and jumps to the live start_level.
unused_level_done2:
	ld a,(monsters_alive)
	cp $00
	ret nz
	ld hl,txt_bonus_points
	ld d,$08
	ld e,$17
	ld b,$C7
	call print_string
	ld de,$0032
	call add_points
	ld a,(level)
	inc a
	ld (level),a
	ld bc,$FFFF
.pause:
	dec bc
	push ix
	pop ix
	push ix
	pop ix
	push ix
	pop ix
	ld a,b
	or c
	jr nz,.pause
	pop hl
	jp start_level

; --- unused_collision2 --------------------------------------------
; @done
; Stale copy of check_dan_collision, still targeting the live
; lose_life.
unused_collision2:
	push ix
	ld ix,man_pos
	ld h,(ix+MAN.x)
	ld l,(ix+MAN.y)
	pop ix
	ld a,h
	sub (ix+MAN.x)
	inc a
	cp $03
	jr nc,.miss
	ld a,l
	sub (ix+MAN.y)
	inc a
	cp $03
	jr nc,.miss
	pop hl
	pop hl
	jp lose_life

.miss:
	ret

; --- unused_dig_sfx2 ----------------------------------------------
; @done
; Stale copies of the three play_*_sfx wrappers; this first one has
; two corrupt bytes (ld bc,$1935 / ld (hl),c) where the final build
; overwrote the push sequence.
unused_dig_sfx2:
	push ix
	push af
	ld bc,$1935
	ld (hl),c
	push bc
	push de
	push hl
	ld ix,sfx_dig
	call play_sfx
	pop hl
	pop de
	pop bc
	pop af
	pop ix
	ret

; --- unused_death_sfx2 --------------------------------------------
; @done
unused_death_sfx2:
	push ix
	push af
	ld ix,sfx_death
	call play_sfx
	pop af
	pop ix
	ret

; --- unused_monster_sfx2 ------------------------------------------
; @done
unused_monster_sfx2:
	push ix
	push af
	push bc
	push de
	push hl
	ld ix,sfx_monster
	call play_sfx
	pop hl
	pop de
	pop bc
	pop af
	pop ix
	ret

; --- unused_step_tail ---------------------------------------------
; @done
; Corrupt head + tail of mon_wander's .step: applies dx/dy and
; jumps into the live update_monsters (mon_draw).
unused_step_tail:
	ld (bc),a
	ld (bc),a
	nop
	ld h,b
	ld a,(hl)
	inc b
	add a,(ix+MOB.x)
	ld d,a
	ld a,(ix+MOB.dy)
	add a,(ix+MOB.y)
	ld e,a
	call monster_gravity
	jp mon_draw

; --- unused_row_aligned2 ------------------------------------------
; @done
; Stale copies of the five mon_* helpers follow, matching the live
; ones at $6F73-$6FE4 (pick_dir2 has a corrupt middle; ladder_below2
; is truncated by the banner text).
unused_row_aligned2:
	ld a,e
	sub $02
	srl a
	jr c,.done
	srl a
	jr c,.done
	or a
.done:
	ret

; --- unused_pick_dir2 ---------------------------------------------
; @done
unused_pick_dir2:
	push af
	push bc
	ld a,(ix+MOB.dx)
	or a
	jr nz,.corrupt
	ld c,$01
	ld a,r
	bit 4,a
	jr z,.store
	ld a,c
	xor $FE
	ld c,a
.store:
	ld (ix+MOB.dx),c
	ld (ix+MOB.y),$82
	sbc a,c
	ld l,a
.corrupt:
	dec b
	nop
	jr .done

	ld a,r
	cp $DC
	jr c,.done
	ld a,(ix+MOB.dx)
	xor $FE
	ld (ix+MOB.dx),a
.done:
	pop bc
	pop af
	ret

; --- unused_clamp_dir2 --------------------------------------------
; @done
unused_clamp_dir2:
	push af
	ld a,(ix+MOB.x)
	add a,(ix+MOB.dx)
	cp $03
	jr nc,.chk_right
	ld (ix+MOB.dx),$01
	jr .done

.chk_right:
	cp $1C
	jr c,.done
	ld (ix+MOB.dx),$FF
.done:
	pop af
	ret

; --- unused_on_ladder2 --------------------------------------------
; @done
unused_on_ladder2:
	ld a,(ix+MOB.tile_l)
	cp $84
	ret

; --- unused_ladder_below2 -----------------------------------------
; @done
; Truncated: the banner text overwrote its tail.
unused_ladder_below2:
	push de
	ld a,(ix+MOB.tile_l)
	cp $86
	jr z,unused_banner_text+3	; the banner overwrote this copy's tail
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	inc e

	DB $CD,$5A	; last 2 bytes of the truncated copy above

; --- unused_banner_text -------------------------------------------
; @done
; The dev assembler's banner, printed once by unused_show_banner.
; "T" is where the final build's sprite font cut it off ("...FILE TO"?).
unused_banner_text:
	DB $0D
	DM "APPARAT MEATHEAD APPENDAGE , VERSION 3.0"
	DB $0D,$A0
	DM "OBJECT FILE T"
