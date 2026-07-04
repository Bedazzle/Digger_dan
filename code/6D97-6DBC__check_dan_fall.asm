; =============================================================================
; 6D97-6DBC check_dan_fall
; =============================================================================

; --- check_dan_fall -----------------------------------------------
; @done
; If both cells under Dan are open tunnel ($80): set falling (bit 3)
; + redraw in man_state.
check_dan_fall:
	push af
	push bc
	push hl
	inc e
	call read_map
	dec e
	cp $80
	jr nz,.done
	inc d
	inc e
	call read_map
	dec d
	dec e
	cp $80
	jr nz,.done
	inc e
	ld a,(man_state)
	and $44
	or $88
	ld (man_state),a
.done:
	pop hl
	pop bc
	pop af
	ret
