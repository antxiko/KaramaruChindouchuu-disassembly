# Los textos

Hay tres clases de letra. Los nombres y los letreros grandes son dibujos de 16 × 16 de la propia ROM. Lo que está en inglés usa las letras del MSX. Y lo famoso de cada provincia, también, pero las japonesas.

| Dirección | En pantalla | Se lee | En castellano |
|---|---|---|---|
| 0x94EA | KARA丸 | Karamaru | Karamaru, el nombre del cuervo |
| 0x9517 | 珍道中 | chindōchū | un viaje lleno de percances |
| 0x9532 | © HAL  1984 |  | © HAL 1984 |
| 0x953D | BY KATSUHIKO.K / NORICO.Y / ISAO.D |  | por Katsuhiko K., Norico Y. e Isao D. |
| 0x9559 | 1 PLAYER ONLY |  | solo un jugador |
| 0x95C8 | TARGET |  | destino |
| 0x95CE | 1 PLAY ONLY |  | no sale nunca en pantalla: ninguna instrucción lo escribe |
| 0x95D9 | START POINT / SELECT |  | elige dónde empezar |
| 0x95EA | USE JOY STICK / OR CURSOL |  | con el mando o los cursores (CURSOL, por CURSOR) |
| 0x95FF | GAME START / ATTACK OR SPACE |  | para empezar, el botón de disparo o la barra |
| 0x9618 | PLAYER READY |  | jugador, preparado |
| 0x9624 | GAME  OVER |  | fin de la partida |
| 0xAB6E | 次は | tsugi wa | la siguiente es... |
| 0x9D12 | ようこそ | yōkoso | bienvenido a... |
| 0xABAE | 祝 | shuku | enhorabuena |
| 0xAC0E | 日本一周 | nihon isshū | la vuelta a Japón |
| 0x9D15 | 市 都 道 府 県 | shi, to, dō, fu, ken | ciudad, y las cuatro clases de provincia |

Los nombres de las 47 provincias, sus capitales y lo que las hace famosas están en [LAS PROVINCIAS](LAS-PROVINCIAS.html), en japonés y traducidos.

## El título

![la portada](../imagenes/titulo.png)

`KARA` va en letras latinas y `丸` es el kanji de *maru*. Es un final de nombre de niño o de barco. Que *kara* venga de *karasu*, cuervo, es una suposición: el cartucho no lo explica, pero el protagonista es un cuervo.

*Chindōchū* se escribe `珍道中`: *raro* y *camino*. Es un viaje en el que pasa de todo. El primer kanji está muy estilizado; lo leemos así por el conjunto.

## Quién lo hizo

La portada dice `© HAL 1984` y `BY KATSUHIKO.K NORICO.Y ISAO.D`. Nada más: ni los apellidos ni qué hizo cada uno.

## Las letras grandes

![las letras](../imagenes/letras.png)

*Los 106 dibujos, en su orden: los kanji de los nombres, un hueco, dos nubes y «bienvenido» en tres trozos.*

Están comprimidos (`letras_grandes`, 0x9D15). Delante de cada ocho filas va un byte de control: un 1 trae una fila nueva y un 0 repite la anterior. De 32 bytes pasan a unos 26.
