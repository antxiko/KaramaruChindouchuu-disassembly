# Los dibujos

Todo está dibujado desde la ROM, con sus colores.

## Karamaru

![Karamaru volando](../imagenes/karamaru.gif)

*Las ocho direcciones, con las dos posturas de las alas.*

![todas las posturas](../imagenes/karamaru.png)

En la ROM solo hay tres direcciones: arriba, en diagonal y de lado. Las otras cinco se hacen al arrancar, dándoles la vuelta (`del_reves`, 0x9186, y `en_espejo`, 0x919D).

El cuerpo negro no es un sprite, sino cuatro casillas del fondo. El sprite es solo lo blanco: el pico, las patas y las puntas. Así el protagonista gasta uno de los cuatro que caben por línea, y deja sitio a las águilas.

![posado](../imagenes/posado.png)

![estrellado](../imagenes/estrellado.png)

![al cielo](../imagenes/alma.png)

![las vidas](../imagenes/vida.png)

*Posado, estrellado, camino del cielo y el de las vidas.*

## Las águilas

![las águilas](../imagenes/aguilas.png)

*Cuatro direcciones y dos posturas. Abajo y derecha también salen de darles la vuelta.*

## Lo demás

![el avión](../imagenes/avion.png)

![el rodillo](../imagenes/rodillo.png)

![un fuego](../imagenes/fuego.gif)

![una persona](../imagenes/persona.gif)

*El avión que escribe el destino, el rodillo que pinta la capital, un fuego artificial y la gente que saluda.*

![las cifras](../imagenes/cifras.png)

## Los cuatro paisajes

![montes](../imagenes/paisaje_montes.png)

*Montes. Es también el de la primera salida y el de los golpes.*

![un puerto](../imagenes/paisaje_puerto.png)

*Un puerto: 22 provincias.*

![una ciudad](../imagenes/paisaje_ciudad.png)

*Una ciudad: 9.*

![la gran ciudad](../imagenes/paisaje_gran_ciudad.png)

*La gran ciudad: solo Tokio y Osaka.*

El cielo cambia con el nivel: azul, rojo claro o negro, como si fuera de noche. Los colores de los paisajes están guardados sin el del fondo, y se pone al dibujarlos (`color_comprimido`, 0x9004).
