# Por dentro

## Rehacer la ROM

La imagen no se distribuye. Con la tuya en la raíz como `karamaru.rom` (16.384 bytes, sha1 `223337db25c942ece732214aba5dd624b574e9c4`):

    make comprueba    # el sha256 del volcado
    make              # trazado, listado, reensamblado byte a byte y comprobaciones
    make test         # las pruebas (las del juego necesitan una BIOS japonesa de MSX1 con su BASIC)
    make imagenes     # las imágenes de la web (necesita PIL y la BIOS)
    make gif          # los GIF (lo mismo; la vuelta entera tarda más de una hora)
    make musica       # los MP3 (necesita lameenc y la BIOS)
    make web          # las páginas, con Jekyll
    python3 tools/basic.py    # el programa en BASIC, en texto

`make verify` reensambla `src/karamaru.asm` con pasmo y lo compara con la ROM. `make sanity` comprueba lo que el reensamblado no ve: que ningún dato se lee como código y que no queda un byte sin asignar.

## Las cifras

| | |
|---|---|
| bytes de código máquina | 5.564 |
| bytes de datos, con nombre | 10.820 |
| de ellos, el programa en BASIC | 303 |
| de ellos, sin usar (FD) | 581 |
| bytes sin identificar | 0 |
| instrucciones | 3.020 |
| instrucciones comentadas | 1.623 (53,7 %) |
| rutinas y etiquetas | 336 |

## La cabecera

| | |
|---|---|
| 0x8000 | `AB` |
| 0x8002 | INIT: 0. No hay nada que arrancar |
| 0x8004 | STATEMENT: 0x8010, la rutina de los CALL |
| 0x8008 | TEXT: 0xBE00, el programa en BASIC |

## Una tabla detrás de cada salto

El juego va por partes: elegir la salida, sortear, despegar, volar, llegar y acabar. Cada una tiene sus pasos. Para saltar a la que toca hay una sola rutina, `salta` (0x8DCA), y la lista de direcciones va **detrás de la propia llamada**, en medio del programa. La rutina la encuentra porque es ahí donde tendría que volver.

Son cinco: 0x814D, 0x8219, 0x857D, 0x894E y 0x8AF1.

## Dos pantallas a la vez

El mapa y la página de tierra están en la memoria de vídeo a la vez, en dos tablas de nombres: 0x3800 y 0x3C00. Pasar de una a otra es cambiar un registro del VDP. Por eso las provincias pintadas siguen ahí al volver: el BASIC las pintó una vez y nadie las toca.

Las direcciones no son las que usa el MSX. Al arrancar, `c_prgtop` cambia las del SCREEN 2 en la memoria del BASIC (`t_tablas_vdp`, 0x9650), y el BASIC dibuja donde el juego quiere.

## La interrupción

Sesenta veces por segundo (`interrupcion`, 0x92D4) apunta un número al azar, el registro R del Z80; lleva el reloj; lee los mandos; y toca la música. El juego espera a que pase para hacer un cuadro.

## El sorteo

Con R de 0 a 127, solo valen los números hasta el 46: si sale otro, o una provincia ya visitada, prueba en el cuadro siguiente. A los treinta intentos (quince, en el primer destino) se rinde y coge **la primera que quede**, por orden de ficha (`parte_sorteo`, 0x8479). Hacia el final de la vuelta eso pasa a menudo, y las provincias del norte van antes.

## La memoria

| dirección | qué hay |
|---|---|
| 0xE00C, 0xE01A, 0xE028 | las tres voces |
| 0xE302 | las vidas |
| 0xE304 a 0xE308 | los cinco bytes del nivel |
| 0xE310 a 0xE312 | la parte del juego, el paso y el paso del paso |
| 0xE316 | las provincias visitadas |
| 0xE31A a 0xE31C | el tiempo, una cifra por byte |
| 0xE320 | la ficha del destino |
| 0xE327, 0xE328 | cada cuántos cuadros avanza, y hacia dónde |
| 0xE329, 0xE32B | dónde está en el mapa, con decimales |
| 0xE332 | ha perdido la vida |
| 0xE396, 0xE3AE | las seis águilas y las diez nubes |
| 0xE8A0 a 0xE8CE | una marca por provincia, de la 47 a la 1 |

## Las herramientas

- `tools/z80trace.py` sigue el programa desde las entradas de `src/karamaru.entries`; `tools/mkasm.py` escribe el listado con las notas de `src/karamaru.notes`.
- `tools/formatos.py` lee los datos de la ROM; `tools/pantallas.py` monta con ellos la portada, el mapa y las 47 llegadas sin ejecutar nada; `tests/test_juego.py` las compara con el cartucho.
- `tools/cartucho_run.py` enciende un MSX: ejecuta la BIOS y el BASIC enteros en un Z80 escrito en Python, y ellos encuentran el cartucho.
- `tools/partida.py` juega: va derecho al destino y esquiva lo que ve venir. `tools/escenas.py` graba los GIF.
- `tools/traduce.py` tiene las lecturas y las traducciones.
