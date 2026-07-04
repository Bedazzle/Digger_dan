; =============================================================================
; 70B9-70EF check_level_done
; =============================================================================

; --- check_level_done ---------------------------------------------
; @done
; When monsters_alive is 0: print "500 BONUS POINTS" on the bottom
; row, add 500 points, level+1, a long busy-wait pause, then jump
; out to start_level (discarding the caller's return).
check_level_done:
	ld a,(monsters_alive)
	cp $00
	ret nz
	ld hl,txt_bonus_points
	ld d,$08
	ld e,$17
	ld b,$C7
	call print_string
	ld de,$0032
	call add_points
	ld a,(level)
	inc a
	ld (level),a
	ld bc,$FFFF
.pause:
	dec bc
	push ix
	pop ix
	push ix
	pop ix
	push ix
	pop ix
	ld a,b
	or c
	jr nz,.pause
	pop hl
	jp start_level
