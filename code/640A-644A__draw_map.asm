; =============================================================================
; 640A-644A draw_map
; =============================================================================

; --- draw_map -----------------------------------------------------
; @done
; Redraw the whole 32x23 play field from map_buffer; $FF cells are
; skipped (the score row). Each tile gets its colour from tile_attrs.
draw_map:
	push af
	push ix
	push hl
	push bc
	push de
	ld ix,map_buffer
	ld e,$00
.row:
	ld d,$00
.cell:
	ld a,(ix+$00)
	cp $FF
	jr z,.next
	ld c,a
	res 7,c
	push af
	push ix
	ld ix,tile_attrs
	ld b,$00
	add ix,bc
	ld h,(ix+$00)
	pop ix
	pop af
	call print_char
.next:
	inc ix
	inc d
	ld a,d
	cp $20
	jr nz,.cell
	inc e
	ld a,e
	cp $17
	jr nz,.row
	pop de
	pop bc
	pop hl
	pop ix
	pop af
	ret
