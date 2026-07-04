; =============================================================================
; 6CAC-6CF4 spawn_bottle
; =============================================================================

; --- spawn_bottle -------------------------------------------------
; @done
; When oxygen is down to exactly 6 units and no bottle appeared yet
; this level: place the 2-cell-tall oxygen bottle ($CE over $CF) at
; a random edge spot (column 0 or 31, row 2 or 10; R register).
spawn_bottle:
	ld a,(oxygen)
	cp $06
	ret nz
	ld a,(bottle_active)
	cp $01
	ret z
	ld a,$01
	ld (bottle_active),a
	ld ix,bottle_x
	ld a,(ix+POS.x)
	or (ix+POS.y)
	ret nz
	ld a,r
	and $02
	sla a
	sla a
	add a,$02
	ld e,a
	ld a,r
	and $01
	ld d,$00
	cp $01
	jr z,.place
	ld d,$1F
.place:
	ld (ix+POS.x),d
	ld (ix+POS.y),e
	ld a,$4F
	set 7,a
	call set_map_tile
	dec e
	ld a,$4E
	set 7,a
	call set_map_tile
	ret
