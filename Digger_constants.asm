; =============================================================================
; Digger_constants.asm — game-specific constants and record layouts
; =============================================================================

MAP_SIZE	EQU 32*22	; working tile map bytes (map_buffer / level_map)

; --- monster record (monster_table, orig. ALIEND — 8 records) ----------------
	STRUCT MOB
x	BYTE		; map column of the left half (monsters are 2 cells wide)
y	BYTE		; map row
flags	BYTE		; b0-1 direction, b2 walking, b3 digging/falling/buried,
			; b6 last horizontal dir, b7 needs redraw
timer	BYTE		; state countdown (burrow/die), $A0 = falling
dx	BYTE		; horizontal step: 1 / -1 ($FF) / 0
dy	BYTE		; vertical step: 1 / -1 ($FF) / 0
tile_l	BYTE		; map tile saved under the left half
tile_r	BYTE		; map tile saved under the right half
	ENDS

; --- Dan's record (man_pos, orig. MANTAB) -------------------------------------
; The 8-byte cover buffer that follows (man_cover, orig. CVRUP) is addressed
; through its own label, not via ix.
	STRUCT MAN
x	BYTE		; map column of his feet cell
y	BYTE		; map row
state	BYTE		; = man_state: b0-1 dir (1=L 2=R 3=vert), b3 falling,
			; b5 anim frame, b6 facing, b7 needs redraw
	ENDS

; --- 2-byte map position (oxygen bottle) --------------------------------------
	STRUCT POS
x	BYTE		; map column (0 = no bottle)
y	BYTE		; map row
	ENDS

; --- beeper tone record (play_sfx lists, $FF-terminated) -----------------------
	STRUCT TONE
p1	BYTE		; half-period counter 1
p2	BYTE		; half-period counter 2
len	BYTE		; repeat count
	ENDS
