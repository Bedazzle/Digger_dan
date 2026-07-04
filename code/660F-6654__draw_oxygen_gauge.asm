; =============================================================================
; 660F-6654 draw_oxygen_gauge
; =============================================================================

; --- draw_oxygen_gauge --------------------------------------------
; @done
; Draw the OXYGEN bar: label at (1,20), then one gauge glyph ($91)
; per remaining unit from column 7 on - yellow while >6 units,
; red when the bottle-spawn threshold is reached; blanks the rest.
draw_oxygen_gauge:
	ld hl,txt_oxygen
	ld d,$01
	ld e,$14
	ld b,$47
	call print_string
	ld a,(oxygen)
	ld b,a
	push bc
	ld e,$14
	ld d,$07
.seg_loop:
	ld a,$11
	set 7,a
	ld h,$46
	push af
	ld a,(oxygen)
	cp $07
	jr nc,.draw
	ld h,$42
.draw:
	pop af
	ld l,$00
	call print_char
	inc d
	djnz .seg_loop
	ld l,$18
	pop bc
	ld a,l
	sub b
	cp $00
	ret z
	ld b,a
.blank_loop:
	ld a,$20
	res 7,a
	ld h,$00
	ld l,$00
	call print_char
	inc d
	djnz .blank_loop
	ret
