; =============================================================================
; 64D5-653F print_scores
; =============================================================================

; --- print_scores -------------------------------------------------
; @done
; Convert both raw digit buffers to ASCII and print "SC:xxxxxx0" at
; (0,0) and "HI:xxxxxx0" at (13,0), attr $47 (bright white).
print_scores:
	ld hl,score_digits
	ld de,sc_digits
	ld bc,6
	ldir
	ld hl,hiscore_digits
	ld de,hi_digits
	ld bc,6
	ldir
	ld hl,sc_digits
	ld b,$06
.ascii_sc:
	ld a,(hl)
	or $30
	ld (hl),a
	inc hl
	djnz .ascii_sc
	ld hl,hi_digits
	ld b,$06
.ascii_hi:
	ld a,(hl)
	or $30
	ld (hl),a
	inc hl
	djnz .ascii_hi
	ld e,$00
	ld d,$00
	ld hl,sc_digits
	dec hl
	dec hl
	dec hl
	ld ix,sc_digits
	ld a,$30
	ld (ix+6),a
	xor a
	ld (ix+7),a
	ld b,$47
	nop
	nop
	call print_string
	ld e,$00
	ld d,$0D
	ld hl,hi_digits
	dec hl
	dec hl
	dec hl
	ld ix,hi_digits
	ld a,$30
	ld (ix+6),a
	xor a
	ld (ix+7),a
	ld b,$47
	nop
	nop
	call print_string
	ret
