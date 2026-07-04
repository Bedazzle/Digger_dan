; =============================================================================
; Digger Dan (16K) — disassembly build entry
; =============================================================================
; Builds the game binary exactly as it exists on the original tape:
;   "dan0" CODE 24576, 8072 bytes -> recompile/dan0.bin ($6000-$7F87)
; verified byte-exact against the tape payload by tools/verify_tape.py.
; The loading screen is just a file (data/screen_load.scr, the tape payload);
; the tape's BASIC loader is documentation only (docs/basic_loader.md).
; (The tap2sna snapshot used for the initial analysis is not kept - it is
; regenerable from the tape; see docs/snapshot_notes.md for what it held.)
;
; Build via compile_digger.bat (never Digger_dan_main.asm directly).
; =============================================================================

; ZX-M8XXX helpers
; @main
; @entry game_entry

	device zxspectrum48

	include "ZX_constants.asm"
	include "Digger_constants.asm"

	org $6000
	include "Digger_dan_main.asm"

	savebin "recompile/dan0.bin", $6000, $1F88	; md5 check: e36e3153ce1aedd322126c2304ff946b
