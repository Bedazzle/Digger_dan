; =============================================================================
; 644B-646F cls
; =============================================================================

; --- cls ----------------------------------------------------------
; @done
; Clear the display file and set border + attributes.
; In: a = border colour; attributes become a*8 (paper a, ink black).
cls:
	push hl
	push de
	push bc
	ld hl,SCREEN
	ld de,SCREEN+1
	ld bc,BITMAP_SIZE
	out ($FE),a
	ld (hl),$00
	ldir
	add a,a
	add a,a
	add a,a
	ld hl,ATTR
	ld de,ATTR+1
	ld bc,ATTR_SIZE
	ld (hl),a
	ldir
	pop bc
	pop de
	pop hl
	ret
