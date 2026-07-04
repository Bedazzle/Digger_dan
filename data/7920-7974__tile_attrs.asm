; =============================================================================
; 7920-7974 tile attribute table (indexed by glyph code & $7F)
; =============================================================================
; --- tile_attrs ---------------------------------------------------
; @done
; draw_tile colours glyph N with tile_attrs+N (black paper throughout).
; This IS a real assembled table - it was written over the old source
; editor buffer, which resumes mid-record right after it (see
; dead_source_b). Only indexes $00-$54 (glyphs $80-$D4) are ever used,
; hence the table ends at $7974.
tile_attrs:
	DB $00			; $80 tunnel - black
	DB $04			; $81 earth - green
	DB $04,$04		; $82/$83 half-dug - green
	DB $45,$45		; $84/$85 shaft - bright cyan
	DB $05,$05		; $86/$87 shaft-top marker - cyan
	DB $06			; $88 Dan head - yellow (lives row uses white directly)
	DB $43,$43,$42,$42,$46,$46,$47,$47	; $89-$90 monsters walking:
				; variant pairs bright magenta / red / yellow / white
	DB $46			; $91 gauge segment - bright yellow (drawn directly too)
	DB $43,$43,$42,$42,$46,$46,$47,$47	; $92-$99 monsters burrowing:
				; same four variant colours
	DS 48,$45		; $9A-$C9 Dan, all directions/frames - bright cyan
	DB $47,$47,$47,$47	; $CA-$CD dig/fill arm - bright white
	DB $47,$47		; $CE/$CF oxygen bottle - bright white
	DB $46,$46,$46,$46,$46	; $D0-$D4 rocks - bright yellow
