; =============================================================================
; 695E-6CAB update_dan
; =============================================================================

; --- update_dan ---------------------------------------------------
; @done
; Dan's input + movement for one frame, ix = man_pos.
; While falling (man_state bit 3): keep falling until the cells
; below are solid, then land. Otherwise scan the keys:
;   Q=up (only in a dug shaft), A=down, O=left, P=right (row lanes
;   at y=2,6,10,14,18; vertical moves only on 4-aligned rows),
;   D=dig (turn earth ahead into tunnel), F=fill (rebuild earth
;   behind, can bury a monster below - dan_bury_monster).
; Sets direction/anim bits in man_state; draw_dan renders them.
update_dan:
	push af
	push bc
	push hl
	ld ix,man_pos
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	ld a,(man_state)
	bit 3,a
	jr z,dan_check_up
	inc e
	call read_map
	cp $80
	jr z,.chk_below_r
	cp $86
	jr c,.land
.chk_below_r:
	push de
	inc d
	call read_map
	pop de
	cp $80
	jr z,.keep_falling
	cp $86
	jr nc,.keep_falling
.land:
	ld a,(ix+MAN.state)
	and $44
	or $80
	ld (ix+MAN.state),a
	dec e
	jp dan_exit

.keep_falling:
	call step_walk_anim
	jp dan_exit

; --- dan_check_up -------------------------------------------------
; Q pressed: climb, only allowed when Dan stands in a dug shaft.
dan_check_up:
	ld bc,KB_Q_T
	in a,(c)
	bit 0,a
	jr nz,dan_check_down
	ld a,(man_cover+1)
	res 7,a
	cp $04
	jp nz,dan_exit
	ld a,(man_state)
	or $03
	ld (man_state),a
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	call check_can_climb
	call step_walk_anim
	jp dan_exit

; --- dan_check_down -----------------------------------------------
; A pressed: descend if the cell below is dug clear.
dan_check_down:
	ld bc,KB_A_G
	in a,(c)
	bit 0,a
	jr nz,dan_check_left
	ld a,(man_cover+1)
	res 7,a
	cp $04
	jr z,.do_down
	cp $06
	jp nz,dan_exit
.do_down:
	ld a,(man_state)
	or $03
	ld (man_state),a
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	call check_below_solid
	call step_walk_anim
	jp dan_exit

; --- dan_check_left -----------------------------------------------
; O pressed: walk left on the lane; blocked by undug earth edge.
dan_check_left:
	ld bc,KB_P_Y
	in a,(c)
	bit 1,a
	jr nz,dan_check_right
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	ld a,e
	sub $02
	srl a
	jp c,dan_exit
	srl a
	jp c,dan_exit
	push de
	inc e
	dec d
	call read_map
	pop de
	cp $83
	jr nz,.walk_left
	dec d
	jr .stop_left

.walk_left:
	ld a,(man_state)
	and $FC
	or $01
	ld (man_state),a
	dec d
	ld a,d
	or a
	call nz,step_walk_anim
	jp nz,dan_check_right.face_left
.stop_left:
	ld a,(man_state)
	and $FC
	or $80
	ld (man_state),a
	inc d
	jp dan_check_right.face_left

; --- dan_check_right ----------------------------------------------
; P pressed: walk right on the lane.
dan_check_right:
	bit 0,a
	jp nz,dan_check_dig
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	ld a,e
	sub $02
	srl a
	jp c,dan_exit
	srl a
	jp c,dan_exit
	push de
	inc e
	inc d
	inc d
	call read_map
	pop de
	cp $82
	jr nz,.walk_right
	inc d
	jr .stop_right

.walk_right:
	ld a,(man_state)
	and $FC
	or $02
	ld (man_state),a
	inc d
	ld a,d
	cp $1E
	call nz,step_walk_anim
	jp nz,.face_right
.stop_right:
	ld a,(man_state)
	and $FC
	or $80
	ld (man_state),a
	dec d
	jr .face_right

.face_left:
	ld a,(man_state)
	res 6,a
.store_state:
	ld (man_state),a
	jp dan_exit

.face_right:
	ld a,(man_state)
	set 6,a
	jr .store_state

; --- dan_check_dig ------------------------------------------------
; D pressed: dig the earth column ahead of Dan's facing direction
; (only on an aligned lane row, needs diggable tiles ahead).
dan_check_dig:
	ld bc,KB_A_G
	in a,(c)
	bit 2,a
	jp nz,dan_check_fill
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	ld a,e
	cp $12
	jp z,dan_stay
	inc e
	ld a,(ix+MAN.state)
	and $40
	jp nz,dan_dig_right
	ld a,d
	cp $03
	jp c,dan_stay
	dec d
	call read_map
	cp $80
	jr z,dan_blocked
	cp $82
	jr z,dan_blocked
	cp $84
	jr z,dan_blocked
	dec d
	ld h,d
	ld l,e
	call read_map
	cp $80
	jr z,dan_blocked
	cp $83
	jr nc,dan_blocked
	dec d
	call read_map
	cp $80
	jr z,dan_blocked
	cp $83
	jr nc,dan_blocked
	inc d
	dec e
	call read_map
	cp $83
	jr nc,dan_blocked
	inc d
	call read_map
	cp $83
	jr nc,dan_blocked

; --- dan_dig_common -----------------------------------------------
; Shared dig step: sound, then advance the tile one dig phase
; ($81 earth -> $83/$82 half-dug -> $80 tunnel).
dan_dig_common:
	call play_dig_sfx
	ex de,hl
	ld a,(ix+MAN.state)
	bit 4,a
	jr nz,.dig_phase
	and $FC
	ld c,a
	and $40
	rlca
	rlca
	inc a
	or c
	or $B0
	ld (ix+MAN.state),a
	jp dan_stay

.dig_phase:
	bit 5,a
	jr z,.finish
	call read_map
	cp $81
	jr z,.half_dig
	ld a,$80
	call set_map_tile
	inc d
	call set_map_tile
	jr .finish

.half_dig:
	ld a,$82
	call set_map_tile
	inc a
	inc d
	call set_map_tile
.finish:
	call step_walk_anim
	jp dan_stay

; --- dan_blocked --------------------------------------------------
; Movement/action denied: back to standing, force redraw.
dan_blocked:
	ld a,(ix+MAN.state)
	and $4C
	or $80
	ld (ix+MAN.state),a
	jp dan_stay

; --- dan_dig_right ------------------------------------------------
; D pressed while facing right: mirror of the left-dig checks two
; cells ahead to the right, then shares dan_dig_common.
dan_dig_right:
	ld a,d
	cp $1C
	jp nc,dan_stay
	add a,$02
	ld d,a
	ld h,d
	ld l,e
	call read_map
	cp $80
	jr z,dan_blocked
	cp $83
	jr nc,dan_blocked
	inc d
	call read_map
	cp $80
	jr z,dan_blocked
	cp $82
	jr z,dan_blocked
	cp $84
	jr nc,dan_blocked
	inc d
	call read_map
	cp $80
	jr z,dan_blocked
	cp $82
	jr nc,dan_blocked
	dec d
	dec e
	call read_map
	cp $80
	jr nz,dan_blocked
	dec d
	call read_map
	cp $80
	jr nz,dan_blocked
	jp dan_dig_common

; --- step_walk_anim -----------------------------------------------
; @done
; Toggle the walk animation frame (bit 5) + set redraw (bit 7).
step_walk_anim:
	push af
	ld a,(ix+MAN.state)
	or $80
	xor $20
	ld (ix+MAN.state),a
	pop af
	ret

; --- dan_check_fill -----------------------------------------------
; F pressed: fill the tunnel cell ahead/below back with earth
; (reverse of digging), possibly burying a monster.
dan_check_fill:
	bit 3,a
	jp nz,dan_idle
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	ld a,e
	sub $02
	srl a
	jr c,dan_blocked
	srl a
	jr c,dan_blocked
	inc e
	ld a,(ix+MAN.state)
	bit 6,a
	jr nz,.fill_right
	dec d
	ld h,d
	ld l,e
	call read_map
	cp $80
	jr z,.chk_under
	cp $83
	jr z,.do_fill
	cp $92
	jp c,dan_blocked
.chk_under:
	inc d
	call read_map
	cp $80
	jp z,dan_blocked
.do_fill:
	ex de,hl
	call play_dig_sfx
	ld a,(ix+MAN.state)
	bit 4,a
	jr nz,.fill_phase
	and $FC
	ld c,a
	and $40
	rlca
	rlca
	inc a
	or c
	or $B0
	ld (ix+MAN.state),a
	jp dan_stay

.fill_phase:
	bit 5,a
	jp z,dan_dig_common.finish
	call read_map
	cp $83
	jr z,.fill_full
	cp $92
	jr nc,dan_bury_monster
	ld a,$83
	call set_map_tile
	dec a
	dec d
	call set_map_tile
	jp dan_dig_common.finish

.fill_full:
	ld a,$81
	call set_map_tile
	dec d
	call set_map_tile
	jp dan_dig_common.finish

.fill_right:
	inc d
	inc d
	ld h,d
	ld l,e
	inc h
	call read_map
	cp $80
	jr z,.chk_under_r
	cp $82
	jr z,.do_fill
	cp $92
	jp c,dan_blocked
.chk_under_r:
	dec d
	call read_map
	cp $80
	jp z,dan_blocked
	jr .do_fill

; --- dan_bury_monster ---------------------------------------------
; A monster is in the cell being filled: push it one row down and
; switch it to the buried/dying state, then rebuild the earth.
dan_bury_monster:
	ld ix,monster_table
	ld a,(monster_count)
	ld b,a
.scan:
	ld a,(ix+MOB.y)
	cp e
	jr nz,.next
	ld a,(ix+MOB.x)
	cp d
	jr z,.found
	inc a
	cp d
	jr nz,.next
.found:
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	inc e
	ld (ix+MOB.y),e
	ld a,(ix+MOB.flags)
	and $03
	or $0C
	ld (ix+MOB.flags),a
	ld (ix+MOB.timer),$00
	call place_monster
	dec e
	ld a,$81
	call set_map_tile
	inc d
	call set_map_tile
	ld ix,man_pos
	jp dan_dig_common.finish

.next:
	push bc
	ld bc,MOB	; next monster record
	add ix,bc
	pop bc
	djnz .scan
	ld ix,man_pos

; --- dan_stay -----------------------------------------------------
; No move: reload Dan's position and exit.
dan_stay:
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	jr dan_exit

; --- dan_idle -----------------------------------------------------
; No action key pressed: if Dan was moving, stop him (keep facing
; and dig bits) and force a redraw.
dan_idle:
	ld a,(ix+MAN.state)
	and $03
	jr z,dan_exit
	ld a,(ix+MAN.state)
	and $4C
	or $80
	ld (ix+MAN.state),a

; --- dan_exit -----------------------------------------------------
dan_exit:
	pop hl
	pop bc
	pop af
	ret
