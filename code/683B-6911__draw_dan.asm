; =============================================================================
; 683B-6911 draw_dan
; =============================================================================

; --- draw_dan -----------------------------------------------------
; @done
; If Dan's redraw flag (man_state bit 7) is set: put back the 4+4
; map tiles around his old position from man_cover, store the new
; position, compute the sprite base = dir*8 + $1A (+4 when the
; walk-anim bit is set, +$18 walk frame when moving horizontally),
; save the new cover, draw the 2x2 sprite OR-merged, and add the
; digging-arm glyph ($CA+) when digging/filling sideways.
draw_dan:
	push af
	push de
	push bc
	ld ix,man_pos
	ld a,(ix+MAN.state)
	and $80
	jp z,.done
	ld a,(ix+MAN.state)
	and $7F
	ld (ix+MAN.state),a
	push de
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	dec d
	push de
	ld b,$04
	ld hl,man_cover
.restore_row1:
	ld a,(hl)
	call put_tile
	inc hl
	inc d
	djnz .restore_row1
	pop de
	dec e
	ld b,$04
.restore_row2:
	ld a,(hl)
	call put_tile
	inc hl
	inc d
	djnz .restore_row2
	pop de
	ld (ix+MAN.x),d
	ld (ix+MAN.y),e
	ld a,(ix+MAN.state)
	and $03
	add a,a
	add a,a
	add a,a
	ld c,a
	set 7,c
	ld a,(ix+MAN.state)
	and $20
	jr z,.chk_walk
	ld a,c
	add a,$04
	ld c,a
.chk_walk:
	ld a,(ix+MAN.state)
	and $10
	jr z,.base_ok
	ld a,(ix+MAN.state)
	and $03
	jr z,.base_ok
	cp $03
	jr z,.base_ok
	ld a,$18
	add a,c
	ld c,a
.base_ok:
	ld a,$1A
	add a,c
	ld c,a
	push de
	dec d
	push de
	ld hl,man_cover
	ld b,$04
.save_row1:
	call read_map
	ld (hl),a
	inc d
	inc hl
	djnz .save_row1
	pop de
	dec e
	ld b,$04
.save_row2:
	call read_map
	ld (hl),a
	inc d
	inc hl
	djnz .save_row2
	pop de
	ld a,c
	call put_tile_over
	inc a
	inc d
	call put_tile_over
	dec e
	inc a
	call put_tile_over
	inc a
	dec d
	call put_tile_over
	ld a,(ix+MAN.state)
	and $10
	jr z,.done
	ld a,(ix+MAN.state)
	and $03
	jr z,.done
	cp $03
	jr z,.done
	dec a
	ld c,a
	add a,a
	ld b,a
	ld d,(ix+MAN.x)
	ld e,(ix+MAN.y)
	dec d
	ld a,(ix+MAN.state)
	and $20
	jr z,.arm_pos
	inc b
	dec e
.arm_pos:
	ld a,c
	add a,a
	add a,c
	add a,d
	ld d,a
	ld a,$4A
	add a,b
	or $80
	call put_tile_over
.done:
	pop bc
	pop de
	pop af
	ret
