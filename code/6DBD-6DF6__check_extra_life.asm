; =============================================================================
; 6DBD-6DF6 check_extra_life
; =============================================================================

; --- check_extra_life ---------------------------------------------
; @done
; Award an extra life (max 8) whenever the thousands digit of the
; displayed score reaches 0 or 5 - i.e. every 5,000 points. The
; last awarded digit is latched in bonus_life_digit to fire once.
check_extra_life:
	ld ix,score_digits
	ld b,$04
.scan:
	ld a,(ix+0)
	cp $00
	jr nz,.nonzero
	inc ix
	djnz .scan
	ret

.nonzero:
	ld ix,score_digits
	ld hl,bonus_life_digit
	ld a,(ix+3)
	cp $00
	jr z,.compare
	cp $05
	ret nz
.compare:
	ld d,a
	ld a,(hl)
	cp d
	ret z
	ld a,d
	ld (hl),a
	ld a,(lives)
	inc a
	cp $09
	jr c,.store
	ld a,$08
.store:
	ld (lives),a
	call draw_lives
	ret
