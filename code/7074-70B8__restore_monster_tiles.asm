; =============================================================================
; 7074-70B8 restore_monster_tiles
; =============================================================================

; --- restore_monster_tiles ----------------------------------------
; @done
; For every active monster, walked in reverse table order, put the
; two saved map tiles (+6/+7) back - erases the sprites before the
; AI recomputes positions.
restore_monster_tiles:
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
.each:
	ld a,(ix+MOB.flags)
	and $0C
	or a
	jr z,.next
	cp $08
	jr z,.next
	ld d,(ix+MOB.x)
	ld e,(ix+MOB.y)
	ld a,(ix+MOB.tile_l)
	call set_map_tile
	inc d
	ld a,(ix+MOB.tile_r)
	call set_map_tile
.next:
	ld de,-MOB	; walk the records backwards
	add ix,de
	djnz .each
	pop ix
	pop de
	pop bc
	pop af
	ret
