# El sonido

Tres voces, once números y diez sonidos: el 3 y el 4 son el mismo. Salen de ejecutar el motor del cartucho en nuestro emulador y sintetizar lo que escribe en el PSG (`tools/sonidos.py`). No están grabados de un MSX.

| | | |
|---|---|---|
| 5 | La primera salida | <audio controls src="../audio/salida.mp3"></audio> |
| 6 | Las demás salidas | <audio controls src="../audio/despegue.mp3"></audio> |
| 3 | El vuelo, que se repite; aquí, cuatro veces | <audio controls src="../audio/vuelo.mp3"></audio> |
| 2 | Cada diez segundos | <audio controls src="../audio/aviso.mp3"></audio> |
| 1 | Los nueve últimos segundos | <audio controls src="../audio/ultimos.mp3"></audio> |
| 7 | La llegada | <audio controls src="../audio/llegada.mp3"></audio> |
| 8 | En el edificio: una nota larga | <audio controls src="../audio/tierra.mp3"></audio> |
| 9 | Las 47 | <audio controls src="../audio/vuelta_completa.mp3"></audio> |
| 10 | El golpe | <audio controls src="../audio/golpe.mp3"></audio> |
| 11 | El final | <audio controls src="../audio/final.mp3"></audio> |

## Cómo están escritos

Cada voz es una lista de órdenes de un byte (`musica`, 0x97B3).

| orden | qué hace |
|---|---|
| 0n | una nota, de 1 a 12, o un silencio con el 0. Con el bit 7, lleva la duración en los bits 4 a 6 |
| 1n y dos bytes | la envolvente |
| 2n | la octava |
| 3n | el volumen |
| 4n, 5n | cuánto suena de lo que dura, en octavos |
| 6n y un byte | la duración |
| 7n | desde el principio. No la usa ninguna |

Los avisos del reloj usan la tercera voz, y el fondo del vuelo las otras dos, así que no se estorban. El fondo espera a que acabe lo que suena; los demás lo cortan (`empieza_sonido`, 0x938C).

Al noveno le falla una voz: está en [SECRETOS Y FALLOS](SECRETOS-Y-FALLOS.html).
