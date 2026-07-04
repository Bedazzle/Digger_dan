; =============================================================================
; 6709-6742 place_monster
; =============================================================================

; --- place_monster ------------------------------------------------
; @done
; Put a monster on the map at (d,e): store the position in its
; record (ix), pick its two glyphs from the direction bits (+2 b0-1,
; +9 more when b3 set), save the two map tiles under it into +6/+7
; and draw both halves (monsters are 2 cells wide), OR-merged.
place_monster:
	push af
	push bc
	push de
	ld (ix+MOB.x),d
	ld (ix+MOB.y),e
	ld a,(ix+MOB.flags)
	and $03
	add a,a
	add a,$09
	ld c,a
	ld a,(ix+MOB.flags)
	and $08
	jr z,.have_glyph
	ld a,$09
	add a,c
	ld c,a
.have_glyph:
	set 7,c
	call read_map
	ld (ix+MOB.tile_l),a
	inc d
	call read_map
	ld (ix+MOB.tile_r),a
	dec d
	ld a,c
	call set_map_tile
	inc d
	inc a
	call set_map_tile
	pop de
	pop bc
	pop af
	ret
