; =============================================================================
; 6792-683A init_level_actors
; =============================================================================

; --- init_level_actors --------------------------------------------
; @done
; Level population: monster_count = 3 + level/2 (max 8). Fill the
; monster records from monster_spawn_tab starting at a pseudo-random
; entry (R register), two monsters per pair-index; init Dan at
; (1,18) with an all-tunnel cover; then reveal: place each monster
; with a short delay and a full map redraw between them.
init_level_actors:
	push af
	push bc
	push de
	push hl
	ld a,(level)
	srl a
	add a,$03
	cp $08
	jr c,.count_ok
	ld a,$08
.count_ok:
	ld (monster_count),a
	ld (monsters_alive),a
	ld b,a
	ld ix,monster_table
	ld a,r
	and $0F
	inc a
	ld c,$02
	ld d,a
	ld e,$00
.spawn_loop:
	push bc
	ld c,d
	sla c
	ld b,$00
	ld hl,monster_spawn_tab
	add hl,bc
	pop bc
	ld a,(hl)
	ld (ix+MOB.x),a
	inc hl
	ld a,(hl)
	ld (ix+MOB.y),a
	inc d
	ld a,d
	cp $10
	jr c,.store_flags
	ld d,$01
.store_flags:
	ld a,e
	or $04
	ld (ix+MOB.flags),a
	dec c
	jr nz,.clear_rest
	inc e
	ld c,$02
.clear_rest:
	ld (ix+MOB.timer),$00
	ld (ix+MOB.dx),$00
	ld (ix+MOB.dy),$00
	ld (ix+MOB.tile_l),$80
	ld (ix+MOB.tile_r),$80
	push de
	ld de,MOB	; next monster record
	add ix,de
	pop de
	djnz .spawn_loop
	ld hl,man_pos
	ld (hl),$01
	inc hl
	ld (hl),$12
	inc hl
	ld (hl),$84
	inc hl
	ld (hl),$80
	ld d,h
	ld e,l
	inc de
	ld bc,8		; fill the 8-byte cover with $80
	ldir
	ld a,(monster_count)
	ld b,a
	ld ix,monster_table
.reveal_loop:
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	call place_monster
	call draw_map
	push bc
	ld b,$80
.delay:
	push af
	pop af
	djnz .delay
	ld de,MOB	; next monster record
	add ix,de
	pop bc
	djnz .reveal_loop
	pop hl
	pop de
	pop bc
	pop af
	ret
