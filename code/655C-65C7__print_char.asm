; =============================================================================
; 655C-65C7 print_char
; =============================================================================

; --- print_char ---------------------------------------------------
; @done
; The character/tile blitter.
; In:  a = char code (bit 7 set -> sprite_font glyph, else ROM/CHARS
;          font), d = column, e = row, h = attribute,
;      l bit 0 = OR-merge with screen (sprite glyphs only)
; Out: 8 bitmap bytes + 1 attribute byte written.
print_char:
	push af
	push hl
	push de
	push bc
	push hl
	push de
	push af
	and $80
	or l
	and $81
	ld c,a
	ld a,e
	and $18
	ld h,a
	ld a,e
	and $07
	DUP 5
		sla a
	EDUP
	ld l,a
	ld e,d
	ld d,$00
	add hl,de
	set 6,h
	pop af
	push hl
	push af
	and $7F
	ld l,a
	ld h,$00
	add hl,hl
	add hl,hl
	add hl,hl
	pop af
	and $80
	jr z,.rom_font
	ld de,sprite_font
	jr .have_font

.rom_font:
	ld de,(CHARS)
.have_font:
	add hl,de
	ex de,hl
	pop hl
	ld b,$08
.glyph_row:
	ld a,(de)
	bit 7,c
	jr z,.plot
	bit 0,c
	jr z,.plot
	or (hl)
.plot:
	ld (hl),a
	inc h
	inc de
	djnz .glyph_row
	pop de
	ld l,e
	ld h,$00
	DUP 5
		add hl,hl
	EDUP
	ld e,d
	ld d,$00
	add hl,de
	ld de,ATTR
	add hl,de
	ex de,hl
	pop hl
	ld a,h
	ld (de),a
	pop bc
	pop de
	pop hl
	pop af
	ret
