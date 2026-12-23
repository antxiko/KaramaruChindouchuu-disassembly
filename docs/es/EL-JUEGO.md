# El juego

Karamaru es un cuervo que da la vuelta a Japón. Hay que visitar las 47 provincias, y el juego dice cuál toca. No dice dónde está: eso hay que saberlo, o aprenderlo.

![un vuelo](../imagenes/vuelo.gif)

*El final de un vuelo: al llegar, la provincia se colorea. Lo juega un programa (`tools/partida.py`) con las teclas del cursor y la barra. Nada tocado en la memoria.*

El mapa está a la derecha, y el cuervo es el punto que parpadea. A la izquierda se le ve volar desde arriba. Lo que se mueve es el cielo.

## Cómo se juega

1. **Se elige la salida.** El punto se mueve por el mapa con los cursores o el mando. El botón empieza, siempre que haya una provincia debajo.
2. **Pasa un avión** con el destino escrito: *la siguiente es...*
3. **A volar.** Karamaru no se para. Las flechas lo giran en ocho direcciones, y el botón lo acelera poco a poco.
4. **Al llegar**, un rodillo pinta el nombre de la capital en un edificio, y debajo del nombre de la provincia sale lo que la hace famosa.

![la salida](../imagenes/salida.gif)

*El mapa lo dibuja un programa en BASIC, línea a línea. Aquí se elige Kioto.*

![el despegue](../imagenes/despegue.gif)

*El destino, y a volar.*

![la llegada](../imagenes/llegada.gif)

*Nagasaki. Las 47 llegadas están en [LAS PROVINCIAS](LAS-PROVINCIAS.html).*

Arriba a la izquierda hay tres números: la vuelta, las provincias visitadas y los segundos que quedan. No hay puntos.

## El tiempo

Son diez segundos más la mitad de lo lejos que está el destino, contando los puntos del mapa a lo ancho y a lo alto. Si salen 32 o más, diez de regalo (`vuelo_empieza`, 0x85D6). Cada diez segundos suena un aviso, y en los nueve últimos, uno por segundo.

## Lo que hay por el aire

| | | |
|---|---|---|
| ![águila lenta](../imagenes/aguila_lenta.gif) | águila azul claro | mata. Avanza dos puntos cada ocho cuadros |
| ![águila rápida](../imagenes/aguila_rapida.gif) | águila blanca | mata. Tres puntos en ese tiempo |
| ![nube](../imagenes/nube.png) ![nube pequeña](../imagenes/nubecilla.png) | nubes blancas | nada: se atraviesan |
| ![nube enfadada](../imagenes/nube_enfadada.gif) | nube enfadada | frena a Karamaru casi del todo. Se recupera solo |
| ![nube rosa](../imagenes/nube_rosa.png) | nube rosa | da un guía |
| ![pájaro guía](../imagenes/pajaro.gif) | pájaro guía | sale de la nube y va derecho al destino en el mapa |

![una nube rosa](../imagenes/guia.gif)

*Una nube rosa: el pájaro, rojo y blanco, cruza el mapa hasta la provincia que toca.*

![una nube enfadada](../imagenes/enfadada.gif)

*Una nube enfadada. Para grabarla se ha puesto en la memoria el contador de provincias en 16: es el nivel 5.*

![un golpe](../imagenes/golpe.gif)

*La última vida. El cuervo sube al cielo con su aureola.*

Se empieza con tres vidas. Se pierde una cuando toca un águila o cuando se acaba el tiempo, y se vuelve a intentar el mismo destino. Se gana otra al completar las 47, y no se pasa de seis.

## Los niveles

Cambian cada cuatro provincias. Son ocho.

| Nivel | Provincias | Águilas blancas | Nubes enfadadas | Águilas más rápidas | Letras tapadas | Cielo |
|---|---|---|---|---|---|---|
| 1 | 1-4 | ninguna | ninguna | no | ninguna | azul |
| 2 | 5-8 | la mitad | ninguna | no | la tercera | rojo claro |
| 3 | 9-12 | 3 de cada 4 | ninguna | no | la tercera | negro |
| 4 | 13-16 | 3 de cada 4 | ninguna | no | la segunda y la tercera | negro |
| 5 | 17-20 | la mitad | la mitad | sí | la segunda y la tercera | azul |
| 6 | 21-24 | 3 de cada 4 | la mitad | sí | la segunda y la tercera | azul |
| 7 | 25-28 | 3 de cada 4 | 3 de cada 4 | sí | las tres | rojo claro |
| 8 | 29-32 | 3 de cada 4 | 7 de cada 8 | sí | las tres | negro |

![1](../imagenes/nivel_01.png)

![2](../imagenes/nivel_02.png)

![3](../imagenes/nivel_03.png)

![4](../imagenes/nivel_04.png)

![5](../imagenes/nivel_05.png)

![6](../imagenes/nivel_06.png)

![7](../imagenes/nivel_07.png)

![8](../imagenes/nivel_08.png)

*Los ocho, por orden, en la partida entera.*

Con el cielo negro, **Karamaru casi no se ve**: el cuervo también es negro, y solo quedan el pico, las patas y las puntas de las alas.

Las letras del destino que se tapan salen como nubes. **El nombre de la capital no se tapa**, y está justo debajo.

Del 33 en adelante **vuelve a empezar por el primero**: lo más difícil son las provincias 29 a 32, y las tres últimas se juegan en el nivel 4.

## La vuelta entera

![la vuelta completa](../imagenes/vuelta_completa.gif)

*La última de las 47. Las juega de verdad nuestro programa, en una sola partida y sin perder ninguna vida.*

![el mapa pintado](../imagenes/mapa_pintado.png)

*El mapa, con las 47 pintadas.*

Fuegos artificiales, «enhorabuena, la vuelta a Japón» y una vida más. Después, un mapa en blanco y otra vuelta, con las vidas que queden. El juego no tiene otro final.

## La demostración

![la demostración](../imagenes/demostracion.gif)

A los 255 cuadros de portada, Karamaru sale de Tokio y vuela al azar: cambia de dirección cada segundo, más o menos, con el botón pulsado (`mueve_solo`, 0x9378). Acaba en cuanto llega o le dan. Si se pulsa el botón, empieza la partida.
