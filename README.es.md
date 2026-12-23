# Karamaru Chindou-chuu - desensamblado comentado

*(Also [in English](README.md).)*

El desensamblado comentado de **Karamaru Chindou-chuu** (`KARA丸 珍道中`, HAL Laboratory, 1984) para MSX, un cartucho de 16 KB: un cuervo da la vuelta a Japón, provincia a provincia.

- **100 %** del binario explicado: 5.564 bytes de código y 10.820 de datos con nombre; ni un byte sin asignar.
- **53,7 %** de las instrucciones comentadas, 336 rutinas y etiquetas.
- El listado reensambla en el volcado **byte a byte** (`make verify`).
- Las 47 provincias, con su pantalla y sus textos traducidos: [LAS PROVINCIAS](docs/es/LAS-PROVINCIAS.md). El programa en BASIC que dibuja el mapa, línea a línea: [EL PROGRAMA](docs/es/EL-PROGRAMA.md).
- La visita que cuenta dos veces, la voz que no acaba y otros hallazgos están en [SECRETOS Y FALLOS](docs/es/SECRETOS-Y-FALLOS.md).
- Cada imagen y cada sonido sale de leer la ROM o de ejecutarla en un Z80 escrito en Python.

La web: <https://antxiko.github.io/KaramaruChindouchuu-disassembly/es/>
(en inglés: <https://antxiko.github.io/KaramaruChindouchuu-disassembly/>).

## Rehacerlo

La imagen de la ROM no se distribuye. Pon la tuya en la raíz como `karamaru.rom` (sha1 `223337db...`) y ejecuta `make`. Los detalles están en [POR DENTRO](docs/es/POR-DENTRO.md).

## Legal

El juego es de HAL Laboratory y de sus titulares. La licencia de `LICENSE` cubre solo las herramientas, los comentarios, el análisis y la documentación. Lee [AVISO-LEGAL.md](AVISO-LEGAL.md).
