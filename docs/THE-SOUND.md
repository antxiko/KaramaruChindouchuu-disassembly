# The sound

Three voices, eleven numbers and ten sounds: 3 and 4 are the same. They come from running the cartridge's own player in our emulator and synthesising what it writes to the PSG (`tools/sonidos.py`). They are not recorded from an MSX.

| | | |
|---|---|---|
| 5 | The first take-off | <audio controls src="audio/salida.mp3"></audio> |
| 6 | The other take-offs | <audio controls src="audio/despegue.mp3"></audio> |
| 3 | The flight, which repeats; here, four times | <audio controls src="audio/vuelo.mp3"></audio> |
| 2 | Every ten seconds | <audio controls src="audio/aviso.mp3"></audio> |
| 1 | The last nine seconds | <audio controls src="audio/ultimos.mp3"></audio> |
| 7 | The arrival | <audio controls src="audio/llegada.mp3"></audio> |
| 8 | At the building: one long note | <audio controls src="audio/tierra.mp3"></audio> |
| 9 | All 47 | <audio controls src="audio/vuelta_completa.mp3"></audio> |
| 10 | The hit | <audio controls src="audio/golpe.mp3"></audio> |
| 11 | The end | <audio controls src="audio/final.mp3"></audio> |

## How they are written

Each voice is a list of one-byte commands (`musica`, 0x97B3).

| command | what it does |
|---|---|
| 0n | a note, from 1 to 12, or a rest with 0. With bit 7 set, the duration is in bits 4 to 6 |
| 1n and two bytes | the envelope |
| 2n | the octave |
| 3n | the volume |
| 4n, 5n | how much of its duration it sounds for, in eighths |
| 6n and a byte | the duration |
| 7n | back to the start. None of them uses it |

The clock's warnings use the third voice, and the flight tune the other two, so they do not get in each other's way. The flight tune waits for whatever is playing to finish; the others cut it off (`empieza_sonido`, 0x938C).

The ninth has something wrong with one voice: see [SECRETS AND BUGS](SECRETS-AND-BUGS.html).
