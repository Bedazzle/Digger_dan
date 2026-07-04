; =============================================================================
; 6D3E-6D7D move_checks
; =============================================================================

; --- check_below_solid --------------------------------------------
; @done
; Down move test: if the cell below Dan is undug earth ($81), clear
; his direction bits (can't descend).
check_below_solid:
	inc e
	call read_map
	cp $81
	ret nz
	dec e
	ld a,(man_state)

; --- clear_man_dir ------------------------------------------------
; @done
; Stop Dan: clear the direction bits in man_state.
clear_man_dir:
	and $FC
	ld (man_state),a
	ret

; --- check_can_climb ----------------------------------------------
; @done
; Up move test: climbing is only possible when the tile behind Dan
; is a shaft wall ($84), i.e. he is inside a dug shaft.
check_can_climb:
	ld a,(man_cover+1)
	dec e
	cp $84
	ret z
	inc e
	ld a,(man_state)
	jr clear_man_dir

; --- unused_clear_rows --------------------------------------------
; @done
; DEAD (unreferenced): blank rows 14-21 with blank_line + a
; position-compare fragment of an earlier build.
unused_clear_rows:
	ld e,$0E
.row:
	ld d,$00
	ld hl,txt_blank29
	ld b,$00
	push de
	call print_string
	pop de
	inc e
	ld a,e
	cp $16
	jr nz,.row
	ret

	push de
	ld a,d
	cp (ix+$00)
	jr nz,.done
	ld a,e
	cp (ix+$01)
.done:
	pop de
	ret
