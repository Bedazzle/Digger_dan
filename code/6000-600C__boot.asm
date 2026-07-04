; =============================================================================
; 6000-600C boot
; =============================================================================

; --- game_entry -----------------------------------------------
; @done
; Entry from BASIC (RANDOMIZE USR 24576). Saves BASIC's SP, sets an
; own stack just above the game block, zeroes both score digit
; buffers and shows the title screen. Never returns (the unused
; exit_to_basic would undo it).
game_entry:
	ld (saved_sp),sp
	ld sp,$8000	; top of 16K RAM + 1: Digger Dan is a 16K-Spectrum title -
			; nothing above $7FFF is ever read or written
	call reset_scores
	jp title_screen
