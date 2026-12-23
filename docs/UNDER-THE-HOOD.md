# Under the hood

## Rebuilding the ROM

The image is not distributed. With yours in the root as `karamaru.rom` (16,384 bytes, sha1 `223337db25c942ece732214aba5dd624b574e9c4`):

    make comprueba    # the dump's sha256
    make              # tracing, listing, byte-for-byte reassembly and checks
    make test         # the tests (the game ones need a Japanese MSX1 BIOS with its BASIC)
    make imagenes     # the site's pictures (needs PIL and the BIOS)
    make gif          # the GIFs (likewise; the full round takes over an hour)
    make musica       # the MP3s (needs lameenc and the BIOS)
    make web          # the pages, with Jekyll
    python3 tools/basic.py    # the BASIC program, as text

`make verify` reassembles `src/karamaru.asm` with pasmo and compares it with the ROM. `make sanity` checks what reassembly cannot see: that no data is read as code and that no byte is left unassigned. The listing is commented in Spanish.

## The figures

| | |
|---|---|
| bytes of machine code | 5,564 |
| bytes of data, named | 10,820 |
| of them, the BASIC program | 303 |
| of them, unused (FD) | 581 |
| unidentified bytes | 0 |
| instructions | 3,020 |
| commented instructions | 1,623 (53.7%) |
| routines and labels | 336 |

## The header

| | |
|---|---|
| 0x8000 | `AB` |
| 0x8002 | INIT: 0. There is nothing to start |
| 0x8004 | STATEMENT: 0x8010, the CALL routine |
| 0x8008 | TEXT: 0xBE00, the BASIC program |

## A table after every jump

The game goes in parts: choosing the start, drawing lots, taking off, flying, arriving and ending. Each has its steps. A single routine, `salta` (0x8DCA), jumps to the one in turn, and the list of addresses comes **right after the call itself**, in the middle of the program. The routine finds it because that is where it would have to return.

There are five: 0x814D, 0x8219, 0x857D, 0x894E and 0x8AF1.

## Two screens at once

The map and the landing page are in video memory at the same time, in two name tables: 0x3800 and 0x3C00. Going from one to the other means changing one VDP register. That is why the coloured prefectures are still there afterwards: BASIC painted them once and nobody touches them.

The addresses are not the ones the MSX uses. At start-up, `c_prgtop` changes SCREEN 2's in BASIC's memory (`t_tablas_vdp`, 0x9650), and BASIC draws where the game wants.

## The interrupt

Sixty times a second (`interrupcion`, 0x92D4) it notes a random number, the Z80's R register; keeps the clock; reads the controls; and plays the music. The game waits for it before doing each frame.

## Drawing lots

With R from 0 to 127, only numbers up to 46 are any good: if another comes up, or a prefecture already visited, it tries again in the next frame. After thirty tries (fifteen, for the first destination) it gives up and takes **the first one left**, in record order (`parte_sorteo`, 0x8479). Towards the end of the round that happens often, and the northern prefectures come first.

## The memory

| address | what is there |
|---|---|
| 0xE00C, 0xE01A, 0xE028 | the three voices |
| 0xE302 | the lives |
| 0xE304 to 0xE308 | the level's five bytes |
| 0xE310 to 0xE312 | the part of the game, the step and the step within the step |
| 0xE316 | the prefectures visited |
| 0xE31A to 0xE31C | the time, one digit per byte |
| 0xE320 | the destination's record |
| 0xE327, 0xE328 | how many frames per step, and which way |
| 0xE329, 0xE32B | where it is on the map, with decimals |
| 0xE332 | the life has been lost |
| 0xE396, 0xE3AE | the six eagles and the ten clouds |
| 0xE8A0 to 0xE8CE | one mark per prefecture, from 47 to 1 |

## The tools

- `tools/z80trace.py` follows the program from the entry points in `src/karamaru.entries`; `tools/mkasm.py` writes the listing with the notes in `src/karamaru.notes`.
- `tools/formatos.py` reads the ROM's data; `tools/pantallas.py` builds the title screen, the map and the 47 arrivals with it without running anything; `tests/test_juego.py` compares them with the cartridge.
- `tools/cartucho_run.py` turns an MSX on: it runs the whole BIOS and BASIC on a Z80 written in Python, and they find the cartridge.
- `tools/partida.py` plays: it goes straight for the destination and dodges what it sees coming. `tools/escenas.py` records the GIFs.
- `tools/traduce.py` holds the readings and translations.
