; =============================================================================
; 7838-791F dead_source_a
; =============================================================================
; DEAD: tokenised editor lines of the original source - the variables
; section: NX, DA2/HIBF1 ("HI:" display), ALRNY, HOFTES, SCRBUF, HIBUFF,
; DA1/SCRBF1 ("SC:"), MANNUM, LIVMON, LEVEL, NMONS, ALIEND. The tail is
; cut off mid-record where the final build overwrote it.
; See docs/leftover_source.md for the full story.
dead_source_a:
	DB $4E,$58,$09,$44,$45,$46,$42,$09,$30	; |NX.DEFB.0|
	DB $2C,$01,$0E,"DA2",9,"DEFM",9,"'HI:'"	; line 300
	DB $36,$01,$14,"HIBF1",9,"DEFM",9,"'0060000'"	; line 310
	DB $40,$01,$07,9,"DEFB",9,"0"	; line 320
	DB $4A,$01,$0C,"ALRNY",9,"DEFB",9,"0"	; line 330
	DB $54,$01,$0D,"HOFTES",9,"DEFS",9,"7"	; line 340
	DB $5E,$01,$0D,"SCRBUF",9,"DEFS",9,"7"	; line 350
	DB $68,$01,$0D,"HIBUFF",9,"DEFS",9,"7"	; line 360
	DB $72,$01,$0E,"DA1",9,"DEFM",9,"'SC:'"	; line 370
	DB $7C,$01,$0D,"SCRBF1",9,"DEFS",9,"8"	; line 380
	DB $86,$01,$0D,"MANNUM",9,"DEFB",9,"0"	; line 390
	DB $90,$01,$0D,"LIVMON",9,"DEFB",9,"0"	; line 400
	DB $9A,$01,$0C,"LEVEL",9,"DEFB",9,"0"	; line 410
	DB $A4,$01,$0C,"NMONS",9,"DEFB",9,"0"	; line 420
	DB $AE,$01,$0E,"ALIEND",9,"DEFS",9	; line 430 (truncated)
