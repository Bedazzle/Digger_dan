; =============================================================================
; 66CC-6708 update_hiscore
; =============================================================================

; --- update_hiscore -----------------------------------------------
; @done
; Compare score vs hi-score digit-by-digit from the most significant
; end; copy the score over as soon as it wins.
update_hiscore:
	ld hl,score_digits
	ld de,hiscore_digits
	ld b,$06
.cmp_loop:
	ld a,(de)
	cp (hl)
	jr z,.next
	ret nc
	call copy_score_to_hiscore
	ret

.next:
	inc hl
	inc de
	djnz .cmp_loop
	ret

; --- copy_score_to_hiscore ----------------------------------------
; @done
copy_score_to_hiscore:
	ld bc,6
	ld hl,score_digits
	ld de,hiscore_digits
	ldir
	ret

; --- oxygen_tick --------------------------------------------------
; @done
; Every 24 frames consume one oxygen unit and redraw the gauge.
; Out: main_loop reads oxygen afterwards; 0 = Dan suffocates.
oxygen_tick:
	ld a,(oxygen_timer)
	dec a
	cp $00
	ld (oxygen_timer),a
	ret nz
	ld a,(oxygen)
	dec a
	ld (oxygen),a
	ret z
	call draw_oxygen_gauge
	ld a,$18
	ld (oxygen_timer),a
	ret
