; =============================================================================
; ZX_constants.asm — ZX Spectrum hardware constants (canonical skill copy)
; =============================================================================
; Copy this file into every new disassembly project (coding-style.md §12) and
; extend the SKILL copy when a new genuinely-universal constant earns its
; place — so projects stop reinventing these.
; Only EXTERNALS belong here (hardware, ROM, sysvars): anything inside the
; game's own image must be a label at its location, never an equate (§13).

; --- display -----------------------------------------------------------------
SCREEN		EQU $4000		; display file bitmap base
BITMAP_SIZE	EQU 6144		; display bitmap bytes ($1800)
ATTR		EQU $5800		; attribute map base
ATTR_SIZE	EQU 768			; attribute bytes (32x24)
SCREEN_END	EQU $5B00		; first byte after the display file
SCR_SIZE	EQU $1B00		; 6912 — full SCR (bitmap + attrs)

; --- I/O ports -----------------------------------------------------------------
ULA_PORT	EQU $FE			; border / speaker / keyboard
KEMPSTON	EQU $1F			; Kempston joystick (000FUDLR, active-high)
PORT_7FFD	EQU $7FFD		; 128K memory paging (b0-2 bank at $C000,
					; b3 shadow screen, b4 ROM, b5 lock)
PORT_FFFD	EQU $FFFD		; AY register select
PORT_BFFD	EQU $BFFD		; AY register write

; --- keyboard half-row ports ---------------------------------------------------
; IN A,(port) returns the five keys of that half-row in bits 0-4, active-low
; (0 = pressed). The listed keys map to bit0..bit4 in order.
KB_CAPS_V	EQU $FEFE		; CAPS-SHIFT Z X C V
KB_A_G		EQU $FDFE		; A S D F G
KB_Q_T		EQU $FBFE		; Q W E R T
KB_1_5		EQU $F7FE		; 1 2 3 4 5
KB_0_6		EQU $EFFE		; 0 9 8 7 6
KB_P_Y		EQU $DFFE		; P O I U Y
KB_ENTER_H	EQU $BFFE		; ENTER L K J H
KB_SPACE_B	EQU $7FFE		; SPACE SYM-SHIFT M N B

; --- commonly-referenced system variables ---------------------------------------
; (only the ones games actually poke/peek; the full table lives in the ROM docs)
LAST_K		EQU $5C08		; last key pressed
REPDEL		EQU $5C09		; key repeat delay
REPPER		EQU $5C0A		; key repeat period
CHARS		EQU $5C36		; character set pointer (font - 32*8; ROM: $3C00)
BORDCR		EQU $5C48		; border colour * 8
DF_SZ		EQU $5C6B		; lower-screen line count (0/2 loading trick)
SEED		EQU $5C76		; RANDOMIZE seed
FRAMES		EQU $5C78		; 50Hz frame counter (3 bytes)
UDG		EQU $5C7B		; user-defined graphics pointer
ATTR_P		EQU $5C8D		; permanent attribute
RAMTOP		EQU $5CB2		; BASIC RAM top (CLEAR address)
