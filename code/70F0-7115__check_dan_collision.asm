; =============================================================================
; 70F0-7115 check_dan_collision
; =============================================================================

; --- check_dan_collision ------------------------------------------
; @done
; ix = monster record. If it is within 1 cell of Dan on both axes:
; pop the caller and take lose_life.
check_dan_collision:
	push ix
	ld ix,man_pos
	ld h,(ix+MAN.x)
	ld l,(ix+MAN.y)
	pop ix
	ld a,h
	sub (ix+MOB.x)
	inc a
	cp $03
	jr nc,.miss
	ld a,l
	sub (ix+MOB.y)
	inc a
	cp $03
	jr nc,.miss
	pop hl
	pop hl
	jp lose_life

.miss:
	ret
