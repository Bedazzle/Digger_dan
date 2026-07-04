; =============================================================================
; 6655-6683 reset_scores
; =============================================================================

; --- reset_scores -------------------------------------------------
; @done
; Zero the hi-score digit buffer, then fall through into
; reset_score to zero the score digits too (boot/title path).
reset_scores:
	ld ix,hiscore_digits
	xor a
	ld (ix+0),a
	ld (ix+1),a
	ld (ix+2),a
	ld (ix+3),a
	ld (ix+4),a
	ld (ix+5),a

; --- reset_score --------------------------------------------------
; @done
; Zero the 6 raw score digits (new game).
reset_score:
	ld ix,score_digits
	xor a
	ld (ix+0),a
	ld (ix+1),a
	ld (ix+2),a
	ld (ix+3),a
	ld (ix+4),a
	ld (ix+5),a
	ret
