# Digger Dan (ZX Spectrum, 1983) — disassembly

Byte-exact, recompilable disassembly of **Digger Dan** by OXYGEN Software (1983),
from the original tape (`orig/Digger Dan.tzx`).

Dig tunnels, drop earth on the monsters burrowing up after you, watch your
oxygen (a bottle appears when you run low). Keys: **Q/A/O/P** move, **D** dig,
**F** fill, **SPACE/0** abort.

**A 16K-Spectrum title**: the loader does `CLEAR 24576`, the game lives in
`$6000-$7F87` with its stack in the free RAM after it (`ld sp,$8000`), and
nothing above `$7FFF` is ever read or written.

## What is built

**One artifact: the game binary.** The disassembly reassembles the tape's
`dan0` file (CODE 24576, 8072 bytes) to `recompile/dan0.bin`, verified
byte-exact against the payload inside `orig/Digger Dan.tzx` — the original
file is the ground truth, not a memory image, and no `.tzx`/`.tap` is built.

The other two tape files need no building: the loading screen is simply a
file (`data/screen_load.scr`, the tape payload as-is), and the BASIC loader
is just a loader — its listing is documented in `docs/basic_loader.md`.

The tap2sna snapshot used for the initial analysis is not kept (regenerate
any time with `tap2sna.py "Digger Dan.tzx" digger_dan.z80` from `orig/`);
its findings — including that its RAM carried a loader-mangled copy of the
screen — are recorded in `docs/snapshot_notes.md`.

## Build

```
compile_digger.bat
```

Needs SjASMPlus (`%SJASMPLUS%`, on `PATH`, or the relative fallback in the
script). Assembles `Digger_dan_loader.asm` → `recompile/dan0.bin`, then
`tools/verify_tape.py` diffs it against the tape's `dan0` payload.
The build is good only when it reads `OK "dan0" … == tape`.

The `orig/` directory is not committed (the game is not redistributed):
put your copy of `Digger Dan.tzx` there to verify the build.

## dan0 layout ($6000-$7F87)

| region | contents |
|---|---|
| `$6000-$714B` | game code — fully disassembled, `code/*.asm` |
| `$714C-$751F` | DEAD: TRS-80 dev-system leftovers (see below) |
| `$7520-$7837` | sprite font, 99 8×8 glyphs (`$80-$E2`), with pixel-art comments |
| `$7838-$7CBF` | DEAD: leftover original source text, interrupted by the live `tile_attrs` ($7920-$7974) and (at runtime) by `map_buffer` ($7A00) |
| `$7CC0-$7F7F` | 32×22 level map template, with row-art comments |

## The fun part — dev-system archaeology

The `dan0` tape file was saved with stale editor buffers still in memory
(see `docs/leftover_source.md`):

- The game was **cross-developed on a TRS-80**: dead code calls TRS-80 DOS
  vectors (`$44xx`) and the assembler banner reads
  `APPARAT MEATHEAD APPENDAGE , VERSION 3.0` (Apparat Inc. = NEWDOS).
- `$7838+` holds tokenised **original source lines** — they gave this
  disassembly the authors' own names: `MANNUM`, `LIVMON`, `NMONS`, `ALIEND`,
  `MANTAB`, `POSTAB`, `HOF`, `BONMES`…
- The tile colour table at `$7920` was **assembled right over the old source
  buffer** — the editor text is cut mid-record where the table starts and
  resumes mid-record behind it (`data/7975-79FF__dead_source_b.asm`).
- The hall-of-fame insert routine (`$6912`) exists but is **never called** —
  the high-score table is display-only.

## Status

- Byte-exact vs the tape: ✅ (`dan0` md5 `e36e3153ce1aedd322126c2304ff946b`)
- All live code carved, named and documented (33 routine files, headers with
  `@done`); data fully labelled; no `loc_`/`.lXXXX` auto names anywhere.
- Record accesses use `STRUCT`s (`MOB`/`MAN`/`POS`/`TONE`, see
  `Digger_constants.asm`) instead of raw `(ix+$NN)`.
- The dead dev blob is fully disassembled too
  (`code/714C-751F__unused_dev_leftovers.asm`): a keystroke recorder saving to
  the TRS-80 disk file `FUNNY/CIM` + stale earlier-build copies of a dozen
  game routines.
