# The tape's BASIC loader (documentation only — not rebuilt)

The first tape file, `Digger` (138 bytes, auto-runs from line 5), only loads
the other two files and starts the game — so it is not part of the build,
just documented here:

```basic
 5 CLEAR 24576
10 BORDER 1: PAPER 1: CLS : POKE 23659,0: LOAD ""CODE
20 PRINT AT 22,0;;: LOAD ""CODE
40 POKE 23659,2: CLS : RANDOMIZE USR 24576
```

Notes:

- `CLEAR 24576` parks RAMTOP exactly at the game's entry (`$6000`) — a 16K
  Spectrum fits it wall-to-wall.
- `POKE 23659,0` (DF_SZ = 0) is the classic trick that stops the ROM's
  loading messages/scroll from disturbing the loading screen; `POKE 23659,2`
  restores it before starting.
- Both `LOAD ""CODE` load to the addresses in the tape headers
  (`scr` → 16384, `dan0` → 24576).
