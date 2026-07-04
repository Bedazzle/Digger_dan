; =============================================================================
; 6470-64D4 add_points
; =============================================================================

; --- add_points ---------------------------------------------------
; @done
; Add de score units (1 unit = 10 displayed points; the score line
; shows the 6 digits plus a fixed trailing "0"). Each pass bumps the
; digit chain, keeps the hi-score in step, refreshes the score line
; and checks the extra-life award.
add_points:
	ld ix,score_digits+5	; units digit of the score
	push ix
	call inc_score
	pop ix
	push de
	push de
	push hl
	push bc
	push af
	push ix
	call update_hiscore
	pop ix
	pop af
	pop bc
	pop hl
	pop de
	call check_score_wrap
	pop de
	push de
	call print_scores
	pop de
	push ix
	push af
	push bc
	push de
	push hl
	call check_extra_life
	pop hl
	pop de
	pop bc
	pop af
	pop ix
	dec de
	ld a,d
	or e
	ret z
	jr add_points

; --- inc_score ----------------------------------------------------
; @done
; +1 on the 6-digit chain ending at (ix), carrying leftwards.
inc_score:
	ld a,(ix+0)
	inc a
	ld (ix+0),a
	cp $0A
	ret nz
	xor a
	ld (ix+0),a
	dec ix
	jr inc_score

; --- check_score_wrap ---------------------------------------------
; @done
; If the most significant digit overflowed (=10), zero all 6 digits
; (score wraps at 10,000,000).
check_score_wrap:
	ld a,(ix+0)
	cp $0A
	ret nz
	xor a
	ld (ix+0),a
	ld (ix+1),a
	ld (ix+2),a
	ld (ix+3),a
	ld (ix+4),a
	ld (ix+5),a
	ret
