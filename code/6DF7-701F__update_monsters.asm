; =============================================================================
; 6DF7-701F update_monsters
; =============================================================================

; --- update_monsters ----------------------------------------------
; @done
; Per-monster state machine (record flags +2, bits 2-3):
;   b2+b3 (walking+digging) = burrowing up out of the ground:
;     countdown +3, then break the surface (earth -> tunnel + spoil)
;   b3 only = buried by Dan: sink, then die (+score, sound)
;   b2 only = walking: wander (mon_wander), fall over holes
;   none    = dying: countdown +3, then restore tiles, LIVMON-1.
update_monsters:
	push af
	push bc
	push de
	push hl
	ld ix,monster_table
	ld a,(monster_count)
	ld b,a
.each:
	ld a,(ix+MOB.flags)
	and $0C
	jp z,mon_dead
	bit 3,a
	jr nz,mon_digging
	jp mon_wander

; --- mon_move -----------------------------------------------------
mon_move:
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)

; --- mon_draw -----------------------------------------------------
mon_draw:
	call place_monster

; --- mon_next -----------------------------------------------------
; Advance to the next monster record.
mon_next:
	ld de,MOB	; next monster record
	add ix,de
	djnz update_monsters.each
	pop hl
	pop de
	pop bc
	pop af
	ret

; --- mon_digging --------------------------------------------------
; Burrow phase: count down, then surface: place the monster a row
; up, drop spoil ($81/earth) into its hole, monster sound.
mon_digging:
	cp $0C
	jr z,mon_falling
	dec (ix+MOB.timer)
	jr nz,mon_move
	ld a,(ix+MOB.flags)
	and $03
	cp $03
	jr z,.set_dir
	inc a
.set_dir:
	or $04
	ld (ix+MOB.flags),a
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	dec e
	call place_monster
	inc e
	ld a,$81
	call set_map_tile
	inc d
	call set_map_tile
	call play_monster_sfx
	jr mon_next

; --- mon_falling --------------------------------------------------
; Buried/falling: sink while the cells below are open, then squash:
; rock glyphs ($D1+) land, monster dies, score bonus by depth.
mon_falling:
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	inc e
	call read_map
	cp $80
	jr nz,.landed
	inc d
	call read_map
	dec d
	cp $80
	jr nz,.landed
	inc (ix+MOB.timer)
	jr mon_draw

.landed:
	ld a,(ix+MOB.flags)
	and $03
	cp $03
	jr nz,mon_walk_on
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	inc e
	call read_map
	cp $88
	jr nc,mon_walk_on
	inc d
	call read_map
	dec d
	cp $88
	jr nc,mon_walk_on
	ld a,(ix+MOB.timer)
	cp $06
	jr nc,mon_walk_on
	dec e
	ld (ix+MOB.flags),$07
	ld (ix+MOB.timer),$00
	jp mon_draw

; --- mon_walk_on --------------------------------------------------
; Resume walking after a fall/dig: restore walk flags + timer.
mon_walk_on:
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	ld a,(ix+MOB.flags)
	and $03
	ld (ix+MOB.flags),a
	ld (ix+MOB.timer),$10
	ld a,(ix+MOB.flags)
	and $03
	ld c,a
	add a,$D1
	call set_map_tile
	inc d
	ld a,$D0
	call set_map_tile
	ld e,c
	ld d,$00
	inc e
	push ix
	push bc
	call play_monster_sfx
	call add_points
	pop bc
	pop ix
	jp mon_next

; --- mon_dead -----------------------------------------------------
; Dying: when the countdown ends, put the saved tiles back and
; decrement monsters_alive.
mon_dead:
	ld a,(ix+MOB.timer)
	or a
	jp z,mon_next
	dec (ix+MOB.timer)
	jp nz,mon_next
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	ld a,(ix+MOB.tile_l)
	call set_map_tile
	ld a,(ix+MOB.tile_r)
	inc d
	call set_map_tile
	ld a,(monsters_alive)
	dec a
	ld (monsters_alive),a
	jp mon_next

; --- mon_wander ---------------------------------------------------
; Walking monster AI: keep/refresh a horizontal direction with
; random jitter (R register), clamp to columns 3-27, sometimes turn
; vertical at a shaft; then step and fall if over a hole.
; Note: stores alien_x/alien_y, which nothing reads (leftover).
mon_wander:
	ld a,(ix+MOB.flags)
	and $03
	cp $00
	jr z,.start
	cp $01
	jp z,.start
	cp $02
	jp z,.start
	jp .start

.start:
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	ld a,d
	ld (alien_x),a
	ld a,e
	ld (alien_y),a
	call mon_row_aligned
	jp c,.step
	call mon_pick_dir
	call mon_clamp_dir
	call mon_on_ladder
	jr nz,.try_down
	ld a,r
	bit 3,a
	jr z,.try_down
	ld (ix+MOB.dx),$00
	ld (ix+MOB.dy),$FF
	jr .step

.try_down:
	call mon_ladder_below
	jr nz,.step
	ld a,r
	bit 3,a
	jr z,.step
	ld (ix+MOB.dx),$00
	ld (ix+MOB.dy),$01
.step:
	ld a,(ix+MOB.dx)
	add a,(ix+MOB.x)
	ld d,a
	ld a,(ix+MOB.dy)
	add a,(ix+MOB.y)
	ld e,a
	call monster_gravity
	jp mon_draw

; --- mon_row_aligned ----------------------------------------------
; carry clear when (row-2) is divisible by 4, i.e. on a lane row.
mon_row_aligned:
	ld a,e
	sub $02
	srl a
	jr c,.done
	srl a
	jr c,.done
	or a
.done:
	ret

; --- mon_pick_dir -------------------------------------------------
; Pick/refresh dx (+4): random start direction, small chance (R) to
; reverse each frame.
mon_pick_dir:
	push af
	push bc
	ld a,(ix+MOB.dx)
	or a
	jr nz,.jitter
	ld c,$01
	ld a,r
	bit 4,a
	jr z,.store
	ld a,c
	xor $FE
	ld c,a
.store:
	ld (ix+MOB.dx),c
	ld (ix+MOB.dy),$00
	jr .done

.jitter:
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

; --- mon_clamp_dir ------------------------------------------------
; Bounce dx off the play-field edge columns (3 / 28).
mon_clamp_dir:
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

; --- mon_on_ladder ------------------------------------------------
; z when the monster's under-tile is a shaft wall ($84).
mon_on_ladder:
	ld a,(ix+MOB.tile_l)
	cp $84
	ret

; --- mon_ladder_below ---------------------------------------------
; z when a shaft wall is under the monster (or under-tile $86).
mon_ladder_below:
	push de
	ld a,(ix+MOB.tile_l)
	cp $86
	jr z,.done
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	inc e
	call read_map
	cp $84
.done:
	pop de
	ret

; --- unused_mon_gravity -------------------------------------------
; @done
; DEAD (unreferenced): a seek-toward-Dan helper from an earlier build
; (reads man_pos, sets the monster's dy toward him) - the shipped AI
; wanders randomly instead. A second stale copy sits in the $72EC
; leftovers. Stale address operands inside, kept byte-exact.
unused_mon_gravity:
	push hl
	push de
	push bc
	push ix
	ld a,(hi_digits+8)
	ld h,a
	sla a
	ld c,a
	ld e,(ix+MOB.x)
	ld ix,man_pos
	ld l,(ix+MAN.x)
	ld a,e
	sub l
	ld d,a
	add a,h
	cp c
	jr nc,.done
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
	ld (ix+MOB.dy),c	; NOTE: ix still = man_pos here - stale in this dead copy
	ld (ix+MOB.dx),$00
	scf
.done:
	pop ix
	pop bc
	pop de
	pop hl
	ret
