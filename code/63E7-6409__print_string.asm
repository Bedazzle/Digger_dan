; =============================================================================
; 63E7-6409 print_string
; =============================================================================

; --- print_string -------------------------------------------------
; @done
; Print a NUL-terminated string.
; In:  hl = text, d = column (0-31), e = row (0-21), b = attribute
; Note: wraps at column 32 and row 22; chars with bit 7 use sprite_font.
print_string:
	ld a,(hl)
	inc hl
	cp $00
	ret z
	push bc
	push af
	push hl
	ld h,b
	ld l,$00
	call print_char
	pop hl
	pop af
	pop bc
	inc d
	ld a,d
	cp $20
	jr nz,print_string
	ld d,$00
	inc e
	ld a,e
	cp $16
	jr nz,print_string
	ld e,$00
	jr print_string
