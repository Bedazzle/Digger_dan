# Digger Dan — recovered original source fragments

The `dan0` tape block was saved from the development system with stale editor
buffers still in memory. `$7838-$7CBF` holds tokenised editor lines (2-byte line
number + length + text) of the **original assembler source** — the tail of the
data/variables section, numbered 290?–970 in steps of 10.

**The canonical reconstruction now lives in the source tree itself** — the
regions are emitted one editor record per `DB` line with the text inline:
`data/7838-791F__dead_source_a.asm` (variables: `NX` … `ALIEND`),
`data/79A0-79FF__dead_source_b.asm` (`MANSTS`/`CVRUP` equates, `POSTAB` start),
`data/7A00-7CBF__map_buffer.asm` (`POSTAB` table, `HOF` entries, `MES1`–`MES4`).
The raw dump below is kept for reference (tabs shown as `→`).

Also in the image:

- `$74E0`-ish: `APPARAT MEATHEAD APPENDAGE , VERSION 3.0 / OBJECT FILE T…` —
  the assembler banner (Apparat Inc., of TRS-80 NEWDOS fame: the game was
  cross-developed on a TRS-80; dead code at `$714C+` calls TRS-80 DOS vectors
  in the `$44xx` range).
- `$72B5`: `FUNNY/CIM:0` — the dev-system object file name ("core image").
- The tile attribute table (`$7920-$7974`, a real assembled table — tunnel
  black, earth green, Dan bright cyan, monsters in four colour pairs) was
  written **over** this text buffer: the editor line at `$791F` is cut
  mid-record, and the text resumes mid-record at `$7975`
  (`data/7975-79FF__dead_source_b.asm`). The working map buffer at `$7A00`
  also lies inside the text and is overwritten at each level load.

## Recovered lines

```
NX → DEFB → 0,
DA2 → DEFM → 'HI:'6
HIBF1 → DEFM → '0060000'@
 → DEFB → 0J
ALRNY → DEFB → 0T
HOFTES → DEFS → 7^
SCRBUF → DEFS → 7h
HIBUFF → DEFS → 7r
DA1 → DEFM → 'SC:'|
SCRBF1 → DEFS → 8
MANNUM → DEFB → 0
LIVMON → DEFB → 0
LEVEL → DEFB → 0
NMONS → DEFB → 0
ALIEND → DEFS → 
CCBBFFGGFCCBBFFGGEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEEGGGGGGFFFFF
FB → 0
 → DEFB → 0
MANXY → EQU → MANTAB
MANSTS → EQU → MANTAB+2
CVRUP → EQU → MANTAB+3
POSTAB → DEFW → 0206H&
 → DEFW → 060FH0
 → DEFW → 0A07H:
 → DEFW → 0614HD
 → DEFW → 0E0BHN
 → DEFW → 0215HX
 → DEFW → 0E16Hb
 → DEFW → 020FHl
 → DEFW → 0607Hv
 → DEFW → 0E02H
 → DEFW → 0A13H
 → DEFW → 0E1CH
 → DEFW → 0A01H
 → DEFW → 021CH
 → DEFW → 0E12H
 → DEFW → 061CH
 → DEFW → 0A1CH
HOF → DEFM → 'DHS 0068500'
 → DEFB → 0
 → DEFM → 'KDF 0055000'
 → DEFB → 0
 → DEFM → 'STE 0050000'
 → DEFB → 0
 → DEFM → 'ALI 0045000'
 → DEFB → 0
 → DEFM → '           ' 
 → DEFB → 0*
 → DEFM → '           '4
 → DEFB → 0>
 → DEFM → '           'H
 → DEFB → 0R
 → DEFM → '           '\
 → DEFB → 0f
 MES1 → DEFM → ' Game over Player 1 'p
 → DEFB → 0z
.MESS1S → DEFM → '                                '
 → DEFB → 0
BONMES → DEFM → '500 BONUS POINTS'
 → DEFB → 0
 MES2 → DEFM → 'Great Score Player 1'
 → DEFB → 0
MES3 → DEFM → '  -- DIGGER DAN --'
 → DEFB → 0
MES4 → DEFB → 85
```

Original variable names recovered (used to name the disassembly):

| original | disassembly | address |
|---|---|---|
| `NX/DA2/HIBF1` | `hi_label/hi_digits` | `$601E/$6021` |
| `SCRBUF/HIBUFF/SCRBF1` | `score_digits/hiscore_digits/sc_digits` | `$6031/$6038/$6042` |
| `MANNUM` | `lives` | `$604A` |
| `LIVMON` | `monsters_alive` | `$604B` |
| `LEVEL` | `level` | `$604C` |
| `NMONS` | `monster_count` | `$604D` |
| `ALIEND` | `monster_table` | `$604E` |
| `MANTAB/MANXY/MANSTS/CVRUP` | `man_pos/man_state/man_cover` | `$608E/$6090/$6091` |
| `POSTAB` | `monster_spawn_tab` | `$60B3` |
| `HOF` | `hall_of_fame` | `$60D5` |
| `MES1/MESS1S/BONMES/MES2/MES3/MES4` | `txt_game_over/txt_blank29/txt_bonus_points/txt_great_score/txt_title` | `$6135+` |
