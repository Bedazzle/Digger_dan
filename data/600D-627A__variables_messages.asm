; =============================================================================
; 600D-627A variables, buffers and message texts
; =============================================================================
; Original names from the leftover dev source (see docs/): MANNUM, LIVMON,
; LEVEL, NMONS, ALIEND, MANTAB (MANXY/MANSTS/CVRUP), POSTAB, HOF, BONMES, MES1-4.
; Buffer bytes below marked "junk" hold leftover dev-system bytes in the
; pristine image; the game overwrites them before use.

saved_sp:
	DS 2,0	; entry SP saved here (restored by exit_to_basic)
oxygen:
	; oxygen units left (24 at level start)
	DB $00
	DB $00
oxygen_timer:
	; frames until next oxygen unit is consumed
	DB $00
	DB $00
bottle_x:
	; oxygen bottle map column (0 = none)
	DB $00
bottle_y:
	; oxygen bottle map row
	DB $00
alien_x:
	; scratch: current monster column (chase AI)
	DB $00
alien_y:
	; scratch: current monster row
	DB $00
bottle_active:
	; 1 = bottle already spawned this level
	DB $00
bonus_life_digit:
	; last 10000s digit an extra life was given at
	DB $00
	; unused
	DB $00,$00,$00,$00,$00
hi_label:
	DM "HI:"	; "HI:" (printed via print_scores)
hi_digits:
	DM "0060000"	; hi-score ASCII digits (6 used + fixed "0")
	; terminator + spare
	DB $00,$00
	; junk (leftover dev-system bytes)
	DB $39,$59,$23,$10,$F6,$C9,$FE
score_digits:
	; score, raw digits 0-9 (6 used + spare); junk until first game
	DB $0D,$20,$13,$06,$80,$CD,$25
hiscore_digits:
	; hi-score, raw digits (loaded from hall_of_fame+4)
	DB $60,$CD,$37,$59,$C1,$7B,$32
sc_label:
	DM "SC:"	; "SC:"
sc_digits:
	; score ASCII digits buffer + fixed "0" + terminator
	DB $60,$5C,$C3,$D6,$5E,$FE,$45,$28
lives:
	; MANNUM: lives left
	DB $00
monsters_alive:
	; LIVMON: monsters still alive this level
	DB $00
level:
	; LEVEL: current level (0-based)
	DB $00
monster_count:
	; NMONS: monsters spawned this level (3 + level/2, max 8)
	DB $00
monster_table:
	; ALIEND: 8 records x 8 bytes: +0 x, +1 y, +2 flags (b0-1 dir, b2 walk, b3 dig/fall, b6 last-dir, b7 redraw), +3 counter, +4 dx, +5 dy, +6/+7 tiles under sprite
	DB $17,$7E,$B7,$C8,$CD,$34,$58,$FE	; record 0 (junk until spawned)
	DB $09,$28,$04,$FE,$1A,$38,$F5,$77	; record 1 (junk until spawned)
	DB $CD,$39,$59,$23,$14,$10,$EA,$C9	; record 2 (junk until spawned)
	DB $FE,$44,$20,$09,$7E,$B7,$C8,$CD	; record 3 (junk until spawned)
	DB $A1,$60,$10,$F8,$C9,$FE,$51,$CA	; record 4 (junk until spawned)
	DB $D7,$58,$FE,$49,$28,$10,$FE,$58	; record 5 (junk until spawned)
	DB $28,$07,$FE,$48,$20,$56,$36,$00	; record 6 (junk until spawned)
	DB $5A,$06,$80,$CD,$25,$60,$CD,$34	; record 7 (junk until spawned)
man_pos:
	; MANXY: Dan column, row (of his feet cell)
	DB $58,$FE
man_state:
	; MANSTS: b0-1 dir (1=L 2=R 3=vert), b3 falling, b5 anim frame, b6 facing, b7 redraw
	DB $0D
man_cover:
	; CVRUP: map tiles under the 4x2 cells around Dan
	DB $28,$A1,$FE,$1B,$C8,$FE,$08,$20
	DB $00
blank_line:
	DZ "           "	; 11 spaces - blanks a menu row
txt_high_scores:
	DZ "High Scores"
	DB $00
monster_spawn_tab:
	; POSTAB: 17 x (column,row) monster spawn points
	DB  6, 2
	DB 15, 6
	DB  7,10
	DB 20, 6
	DB 11,14
	DB 21, 2
	DB 22,14
	DB 15, 2
	DB  7, 6
	DB  2,14
	DB 19,10
	DB 28,14
	DB  1,10
	DB 28, 2
	DB 18,14
	DB 28, 6
	DB 28,10
hall_of_fame:
	; HOF: 8 entries x 12 bytes: 3 initials + space + 7 digits + NUL (display only - the updater was never wired in)
	DM "DHS 0068500"
	DB 0
	DM "KDF 0055000"
	DB 0
	DM "STE 0050000"
	DB 0
	DM "ALI 0045000"
	DB 0
	DM "           "
	DB 0
	DM "           "
	DB 0
	DM "           "
	DB 0
	DM "           "
	DB 0
txt_game_over:
	DZ " Game over Player 1 "
txt_blank29:
	DZ "                                "	; MESS1S: blanks the message row
txt_bonus_points:
	DZ "500 BONUS POINTS"	; BONMES
txt_great_score:
	DZ "Great Score Player 1"	; MES2 (unreferenced in the shipped game)
txt_title:
	DZ "  -- DIGGER DAN --"	; MES3
logo_line1:
	; OXYGEN logo, custom glyphs $D5-$DB
	DB $D5,$D6,$D7,$D8,$D9,$DA,$DB,$00
logo_line2:
	; OXYGEN logo, custom glyphs $DC-$E2
	DB $DC,$DD,$DE,$DF,$E0,$E1,$E2,$00
	DB $00
txt_keys1:
	DZ " Q = Up   O = Left"
txt_keys2:
	DZ " A = Down P = Right"
txt_keys3:
	DZ " D = Dig  F = Fill"
txt_keys4:
	DZ " Space &  0 = Abort"
txt_press_enter:
	DZ "Press ENTER to start"
txt_oxygen:
	DZ "OXYGEN"	; oxygen gauge label
txt_software:
	DZ "Software"
txt_copyright:
	; $7F = (C): "(C) 1983."
	DB $7F,$20,$31,$39,$38,$33,$2E,$00
unused_icons:
	; unreferenced: sprite chars for an instructions line (monsters, rocks, bottle)
	DB $89,$90,$20,$D1,$D0,$20,$20,$91,$92,$20,$D2,$D0,$20,$20,$93,$94
	DB $20,$20,$D4,$D0,$20,$20,$20,$20,$CE,$CF,$32,$32
txt_oxygen_bottle:
	DZ "Oxygen Bottle"	; unreferenced
sfx_dig:
	; tone list: period-x, period-y, length; $FF = end
	DB $C0,$D0,$01
	DB $C0,$A0,$03
	DB $FF,$FF,$FF,$FF
sfx_death:
	DB $02,$FE,$80
	DB $FF,$FF,$FF,$FF
sfx_monster:
	DB $0A,$0A,$0A
	DB $32,$32,$0A
	DB $5A,$5A,$0A
	DB $D0,$D0,$0A
	DB $FF,$FF,$FF,$FF
