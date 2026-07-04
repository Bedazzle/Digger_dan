; =============================================================================
; 6540-655B load_level
; =============================================================================

; --- load_level ---------------------------------------------------
; @done
; Copy the 32x22 level template over the working map and clear the
; oxygen-bottle state. Every level reuses the same template - only
; the monster count grows.
load_level:
	ld de,map_buffer
	ld hl,level_map
	ld bc,MAP_SIZE
	ldir
	ld ix,bottle_x
	ld (ix+POS.x),$00
	ld (ix+POS.y),$00
	xor a
	ld (bottle_active),a
	ret
