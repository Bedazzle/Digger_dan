; =============================================================================
; 6CF5-6D3D check_bottle_pickup
; =============================================================================

; --- check_bottle_pickup ------------------------------------------
; @done
; If a bottle cell ($4F) is directly beside Dan (one column left or
; two right): +15 oxygen units, erase the bottle from the map.
check_bottle_pickup:
	ld ix,man_pos
	ld d,(ix+POS.x)
	ld e,(ix+POS.y)
	push de
	dec d
	call read_map
	pop de
	res 7,a
	cp $4F
	jr z,.collect
	push de
	inc d
	inc d
	call read_map
	res 7,a
	cp $4F
	pop de
	ret nz
.collect:
	ld a,(oxygen)
	add a,$0F
	ld (oxygen),a
	ld ix,bottle_x
	ld d,(ix+POS.x)
	ld e,(ix+POS.y)
	ld a,$80
	call set_map_tile
	dec e
	ld a,$80
	call set_map_tile
	ld (ix+POS.x),$00
	ld (ix+POS.y),$00
	ret

	DB $1C
