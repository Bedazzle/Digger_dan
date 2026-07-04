; =============================================================================
; 7020-7073 monster_gravity
; =============================================================================

; --- monster_gravity ----------------------------------------------
; @done
; Monster at (d,e): if the cells below are open tunnel, switch to
; falling ($A0 countdown, flag b3); if blocked ahead by a sprite
; ($93+), reverse dx instead.
monster_gravity:
	push de
	inc e
	call read_map
	cp $80
	jr z,.chk_right
	cp $93
	jr nc,.bounce
	jr .done

.chk_right:
	inc d
	call read_map
	cp $80
	jr z,.fall
	cp $93
	jr nc,.bounce
.done:
	pop de
	ret

.fall:
	pop de
	inc e
	push de
	ld (ix+MOB.timer),$A0
	ld (ix+MOB.dx),$00
	ld (ix+MOB.dy),$00
	ld a,(ix+MOB.flags)
	and $03
	or $08
	ld (ix+MOB.flags),a
	jr .done

.bounce:
	ld a,(ix+MOB.dx)
	xor $FE
	ld (ix+MOB.dx),a
	jr .done

; --- unused_oxygen_helpers ----------------------------------------
; @done
; DEAD (unreferenced): +10 / -18 oxygen adjusters that call the dead
; gravity copy - remnants of an earlier oxygen scheme.
unused_oxygen_helpers:
	ld a,$0A
	ld (hi_digits+8),a
	call unused_mon_gravity
	ret

	ld a,$EE
	ld (hi_digits+8),a
	call unused_mon_gravity
	ret
