; =============================================================================
; 6743-6791 map_helpers
; =============================================================================

; --- map_addr -----------------------------------------------------
; @done
; hl = map_buffer + e*32 + d  (map cell address for column d, row e).
map_addr:
	push af
	push bc
	push de
	ld l,e
	ld h,$00
	DUP 5
		add hl,hl
	EDUP
	ld e,d
	ld d,$00
	add hl,de
	ld de,map_buffer
	add hl,de
	pop de
	pop bc
	pop af
	ret

; --- read_map -----------------------------------------------------
; @done
; a = map tile at (d,e).
read_map:
	push hl
	call map_addr
	ld a,(hl)
	pop hl
	ret

; --- draw_tile ----------------------------------------------------
; @done
; Print char a at (d,e) coloured from tile_attrs; l bit 0 = merge.
draw_tile:
	push af
	push bc
	push hl
	ld hl,tile_attrs
	ld c,a
	res 7,c
	ld b,$00
	add hl,bc
	ld c,(hl)
	pop hl
	ld h,c
	call print_char
	pop bc
	pop af
	ret

; --- set_map_tile -------------------------------------------------
; @done
; Write char a into the map at (d,e) AND draw it there.
set_map_tile:
	push hl
	ld l,$01
	call put_tile
	call map_addr
	ld (hl),a
	pop hl
	ret

; --- put_tile_over ------------------------------------------------
; @done
; Draw char a at (d,e) with its tile colour, OR-merged over what is
; on screen (map unchanged).
put_tile_over:
	push hl
	ld l,$01
	call draw_tile
	pop hl
	ret

; --- put_tile -----------------------------------------------------
; @done
; Draw char a at (d,e) with its tile colour, replacing the cell
; (map unchanged).
put_tile:
	push hl
	ld l,$00
	call draw_tile
	pop hl
	ret
