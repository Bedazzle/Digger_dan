# Snapshot archaeology (the tap2sna snapshot, since deleted)

The build reproduces the **tape files** (see `tools/verify_tape.py`); the
tap2sna snapshot was only analysis scaffolding and is no longer kept —
regenerate with `tap2sna.py "Digger Dan.tzx" digger_dan.z80` if ever needed.
Its machine-state wrapper held a few nice details, recorded here:

- **`RAMTOP` = `$6000` = `game_entry`** — the BASIC loader does `CLEAR 24576`,
  so BASIC's RAM top is literally the game's entry point. The BASIC/GO SUB
  stack ended at `$5FD7-$5FFF` (ROM return addresses of the `LOAD ""`/`USR`
  chain visible as words).
- **The edit line still contained `LOAD ""`** (`$EF,$22,$22,$0D,$80` at
  E_LINE) — the very command typed to start the tape.
- **The ROM's tape-header workspace** held the header of the last load:
  type 3, name `dan0`, length `$1F88`, start `$6000`.
- **`$FF18-$FF57`**: machine-stack remnants from *before* the `CLEAR`
  (boot-time RAMTOP was `$FF57`); `$FF58-$FFFF` the standard 48K power-up UDG
  copy (font glyphs A–U). A 16K machine — which this game targets — has no RAM
  there at all; those values existed only because tap2sna simulates a 48K
  Spectrum.
- **The snapshot's screen was NOT the tape screen**: 1486 bytes differ — all
  768 attributes were reset to `$08` (the loader's `BORDER 1: PAPER 1` clear
  path) and bitmap rows 6–17 damaged by loader-time printing. That mangled
  version was shipped as `screen_load.scr` until 2026-07-04, when the build
  was re-based onto the tape payloads and the authentic artwork restored.
- Sysvars at the stop moment: `PPC=40/SUBPPC=3` (stopped in line 40 statement 3
  = `RANDOMIZE USR 24576`), `BORDCR=$0F`, `FRAMES=12` — a 0.24 s simulated boot.
