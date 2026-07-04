; =============================================================================
; 6684-66CB draw_lives
; =============================================================================

; --- draw_lives ---------------------------------------------------
; @done
; Draw the lives row at the top right (columns 24-31, row 0): one
; Dan-head glyph ($88) per life, space-padded to 8 cells.
draw_lives:
	ld a,(lives)
	ld l,a
	ld a,$08
	ld e,$00
	ld d,$18
	set 7,a
	push af
	ld a,$08
	sub l
	cp $00
	jr z,.icons
	ld b,a
	ld a,$20
	res 7,a
	ld h,$47
.pad_loop:
	push hl
	ld l,$00
	call print_char
	pop hl
	inc d
	djnz .pad_loop
.icons:
	pop af
	ld b,l
	push af
	ld a,l
	cp $00
	ret z
	pop af
	ld h,$47
.icon_loop:
	push hl
	ld l,$00
	call print_char
	pop hl
	inc d
	djnz .icon_loop
	ret

; --- unused_inc_lives ---------------------------------------------
; @done
; DEAD (unreferenced): lives+1 clamped to 8 - superseded by the
; inline copy in check_extra_life.
unused_inc_lives:
	ld a,(lives)
	inc a
.store:
	ld (lives),a
	cp $09
	ret nz
	ld a,$08
	jr .store
