; =============================================================================
; 7975-79FF dead_source_b
; =============================================================================
; DEAD: the old source editor buffer resumes behind the tile_attrs table
; that was assembled over it: first overwrite debris ($81 fill and the
; "FB<tab>0" tail of a cut "DEFB 0" line), then intact records again -
; the MANXY/MANSTS/CVRUP equates and the start of the POSTAB DEFW table,
; which continues into map_buffer (the trailing $3A is line 570's number
; low byte).
dead_source_b:
	DB $81,$81,$81,$81,$81,$81,$81,$81,$81,$81,$81,$81,$81,$81,$46,$42	; |..............FB|
	DB $09,$30	; |.0|
	DB $F4,$01,$07,9,"DEFB",9,"0"	; line 500
	DB $FE,$01,$10,"MANXY",9,"EQU",9,"MANTAB"	; line 510
	DB $08,$02,$13,"MANSTS",9,"EQU",9,"MANTAB+2"	; line 520
	DB $12,$02,$12,"CVRUP",9,"EQU",9,"MANTAB+3"	; line 530
	DB $1C,$02,$11,"POSTAB",9,"DEFW",9,"0206H"	; line 540
	DB $26,$02,$0B,9,"DEFW",9,"060FH"	; line 550
	DB $30,$02,$0B,9,"DEFW",9,"0A07H"	; line 560
	DB $3A	; |:|
