; =============================================================================
; 7A00-7CBF map_buffer
; =============================================================================
; WORK RAM: the 32x22 working tile map - load_level copies level_map over
; this buffer at the start of every level/life, before anything reads it.
; The pristine tape content below is dead: tokenised editor lines of the
; ORIGINAL SOURCE (record = line number word, length byte, text). The first
; record's line-number low byte ($3A -> line 570) ended dead_source_b.
; It carries the POSTAB monster-position table, the HOF hall-of-fame
; entries and the MES1-MES4 message definitions. Tabs are the 9 bytes.
map_buffer:
	DB $02,$0B,$09,$44,$45,$46,$57,$09,$30,$36,$31,$34,$48	; |...DEFW.0614H|
	DB $44,$02,$0B,9,"DEFW",9,"0E0BH"	; line 580
	DB $4E,$02,$0B,9,"DEFW",9,"0215H"	; line 590
	DB $58,$02,$0B,9,"DEFW",9,"0E16H"	; line 600
	DB $62,$02,$0B,9,"DEFW",9,"020FH"	; line 610
	DB $6C,$02,$0B,9,"DEFW",9,"0607H"	; line 620
	DB $76,$02,$0B,9,"DEFW",9,"0E02H"	; line 630
	DB $80,$02,$0B,9,"DEFW",9,"0A13H"	; line 640
	DB $8A,$02,$0B,9,"DEFW",9,"0E1CH"	; line 650
	DB $94,$02,$0B,9,"DEFW",9,"0A01H"	; line 660
	DB $9E,$02,$0B,9,"DEFW",9,"021CH"	; line 670
	DB $A8,$02,$0B,9,"DEFW",9,"0E12H"	; line 680
	DB $B2,$02,$0B,9,"DEFW",9,"061CH"	; line 690
	DB $BC,$02,$0B,9,"DEFW",9,"0A1CH"	; line 700
	DB $C6,$02,$16,"HOF",9,"DEFM",9,"'DHS 0068500'"	; line 710
	DB $D0,$02,$07,9,"DEFB",9,"0"	; line 720
	DB $DA,$02,$13,9,"DEFM",9,"'KDF 0055000'"	; line 730
	DB $E4,$02,$07,9,"DEFB",9,"0"	; line 740
	DB $EE,$02,$13,9,"DEFM",9,"'STE 0050000'"	; line 750
	DB $F8,$02,$07,9,"DEFB",9,"0"	; line 760
	DB $02,$03,$13,9,"DEFM",9,"'ALI 0045000'"	; line 770
	DB $0C,$03,$07,9,"DEFB",9,"0"	; line 780
	DB $16,$03,$13,9,"DEFM",9,"'           '"	; line 790
	DB $20,$03,$07,9,"DEFB",9,"0"	; line 800
	DB $2A,$03,$13,9,"DEFM",9,"'           '"	; line 810
	DB $34,$03,$07,9,"DEFB",9,"0"	; line 820
	DB $3E,$03,$13,9,"DEFM",9,"'           '"	; line 830
	DB $48,$03,$07,9,"DEFB",9,"0"	; line 840
	DB $52,$03,$13,9,"DEFM",9,"'           '"	; line 850
	DB $5C,$03,$07,9,"DEFB",9,"0"	; line 860
	DB $66,$03,$20,"MES1",9,"DEFM",9,"' Game over Player 1 '"	; line 870
	DB $70,$03,$07,9,"DEFB",9,"0"	; line 880
	DB $7A,$03,$2E,"MESS1S",9,"DEFM",9,"'                                '"	; line 890
	DB $84,$03,$07,9,"DEFB",9,"0"	; line 900
	DB $8E,$03,$1E,"BONMES",9,"DEFM",9,"'500 BONUS POINTS'"	; line 910
	DB $98,$03,$07,9,"DEFB",9,"0"	; line 920
	DB $A2,$03,$20,"MES2",9,"DEFM",9,"'Great Score Player 1'"	; line 930
	DB $AC,$03,$07,9,"DEFB",9,"0"	; line 940
	DB $B6,$03,$1E,"MES3",9,"DEFM",9,"'  -- DIGGER DAN --'"	; line 950
	DB $C0,$03,$07,9,"DEFB",9,"0"	; line 960
	DB $CA,$03,$10,"MES4",9,"DEFB",9,"85"	; line 970 (truncated)
