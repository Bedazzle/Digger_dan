; =============================================================================
; 7116-714B sfx_wrappers
; =============================================================================

; --- play_dig_sfx -------------------------------------------------
; @done
; Dig/step blip (sfx_dig list).
play_dig_sfx:
	push ix
	push af
	push bc
	push de
	push hl
	ld ix,sfx_dig
	call play_sfx
	pop hl
	pop de
	pop bc
	pop af
	pop ix
	ret

; --- play_death_sfx -----------------------------------------------
; @done
; Dan's death jingle (sfx_death list).
play_death_sfx:
	push ix
	push af
	ld ix,sfx_death
	call play_sfx
	pop af
	pop ix
	ret

; --- play_monster_sfx ---------------------------------------------
; @done
; Monster surfacing/dying rumble (sfx_monster list).
play_monster_sfx:
	push ix
	push af
	push bc
	push de
	push hl
	ld ix,sfx_monster
	call play_sfx
	pop hl
	pop de
	pop bc
	pop af
	pop ix
	ret
