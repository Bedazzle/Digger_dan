; =============================================================================
; 6912-695D unused_hof_insert
; =============================================================================

; --- unused_hof_insert --------------------------------------------
; @done
; DEAD (unreferenced): find the score's rank in the hall of fame and
; shift-insert the new entry. The shipped game never calls it, so
; the high-score table is display-only.
unused_hof_insert:
	ld de,sc_digits
	ld hl,hall_of_fame+$5B
	ld b,$08
.entry_loop:
	push bc
	push hl
	ld a,(hl)
	cp $20
	scf
	jr z,.next_entry
	ld b,$06
.cmp_digits:
	ld a,(de)
	cp (hl)
	jr z,.next_entry
	inc hl
	inc de
	djnz .cmp_digits
.next_entry:
	pop hl
	pop bc
	jr nc,.insert
	ld de,$000C
	or a
	sbc hl,de
	djnz .entry_loop
	ld a,b
	cp $08
	ret z
.insert:
	ld de,hall_of_fame+4
	push hl
	or a
	sbc hl,de
	ex de,hl
	ld hl,$0054
	or a
	sbc hl,de
	ld b,h
	ld c,l
	ld hl,txt_game_over+1
	ld de,hall_of_fame+$55
	lddr
	pop hl
	ld de,sc_digits
	ld bc,$0007
	ldir
	ret
