; =============================================================================
; 6D7E-6D96 load_hiscore
; =============================================================================

; --- load_hiscore -------------------------------------------------
; @done
; Seed hiscore_digits from the hall-of-fame top entry ("0068500"),
; ASCII -> raw digits.
load_hiscore:
	push af
	push bc
	push de
	push hl
	ld de,hiscore_digits
	ld hl,hall_of_fame+4
	ld b,$07
.copy:
	ld a,(hl)
	sub $30
	ld (de),a
	inc hl
	inc de
	djnz .copy
	pop hl
	pop de
	pop bc
	pop af
	ret
