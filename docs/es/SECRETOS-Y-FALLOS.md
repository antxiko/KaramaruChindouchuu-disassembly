# Secretos y fallos

## En un MSX europeo no se lee

![la misma línea en dos MSX](../imagenes/letra_europea.png)

*Kioto. Arriba, con las letras de un MSX japonés: `きよみず でら`, el templo Kiyomizu-dera. Debajo, con las de uno europeo.*

Los nombres de las provincias son dibujos del cartucho, pero lo famoso de cada una está escrito con las letras del ordenador. Un MSX europeo tiene otras en esos números. El juego va igual; solo se pierde esa línea.

## Llegar y chocar a la vez

Si un águila toca a Karamaru **en el mismo cuadro** en que entra en la provincia, pasan las dos cosas. La provincia cuenta como visitada, pero se pierde la vida y se repite el destino. Al llegar otra vez, **cuenta de nuevo**.

El programa apunta la visita en `que_hay_debajo` (0x8CD0) y después, en el mismo cuadro, mira los golpes (`golpes`, 0x8D31) sin comprobar si ya había llegado. Con una de más en la cuenta, la vuelta se da por completa cuando aún queda una provincia sin visitar.

Comprobado poniendo un águila encima en la memoria justo al llegar: una sola provincia, y el marcador en 2. En una partida normal hace falta mucha casualidad.

## Las vueltas que solo se ven al morir

Al llegar a una provincia, Karamaru tendría que dar vueltas sobre ella durante un rato. La rutina está (`golpe_vueltas`, 0x8994), pero al llegar no se ve.

La culpa es de `deja_byte` (0x898A), que devuelve la X y la Y al BASIC. Se usa dos veces seguidas, y al final de cada una pasa al paso siguiente. Son dos pasos en vez de uno, y el que se salta es el de las vueltas. Solo aparece cuando le da un águila, que va por otro camino. Que fuera un descuido es una suposición: el tiempo de espera que deja puesto, 48, sí se usa después.

## La voz que no acaba

La música de las 47 provincias tiene tres voces de 13, 11 y 9 órdenes. A la primera le han apuntado un largo de **231** (0x978A). Cuando se le acaban las notas, sigue leyendo las de otras músicas. Si nada la parase, acabaría tocando las fichas de las primeras provincias.

No se oye. Lo primero que encuentra son tres silencios, y para entonces el juego ya está dibujando el mapa siguiente, que lo calla todo. Comprobado: llega a la orden 16.

## Un trackball en el puerto 2

El juego dice que se use el mando o los cursores. Pero al arrancar mira si en el puerto 2 hay un trackball (`hay_bola`, 0x94AA). Si lo hay, deja de mirar el teclado y el mando 1, y hace caso solo a ese puerto. No se dice en ninguna parte.

Probado en nuestro emulador con lo que el programa espera de él: lo detecta y mueve el punto. No se ha probado con uno de verdad.

## 128 pitidos

Al arrancar suma los 16.384 bytes de la ROM (`c_prgtop`, 0x80B1). Tienen que dar 0, y para eso el último es C3. Si no, da 128 pitidos y sigue adelante. Comprobado cambiando un byte.

## Lo más difícil está en medio

Los niveles son ocho y cambian cada cuatro provincias. A las 32 se acaban, y el juego vuelve al primero: águilas lentas, ninguna nube enfadada y el nombre a la vista.

## La pista que no se tapa

En los niveles altos el nombre del destino sale tapado por nubes, pero el de la capital sigue debajo. Con saber que Matsue está en Shimane, basta.

## La vuelta diez es la cero

El número de vuelta tiene una sola cifra: después de la 9 viene la 0. No es un límite, solo se ve mal.

## Lo que se quedó dentro

- **Una fecha.** El programa en BASIC empieza por `REM "20TH-APR-84"`, y acaba por `REM "BOTTOM"`.
- **`1 PLAY ONLY`** (0x95CE). No lo escribe ninguna instrucción. En la portada pone `1 PLAYER ONLY`.
- **`OR CURSOL`**, por *cursor*. Ese sí sale.
- **Seis personas invisibles.** La gente que saluda son dieciséis, pero seis tienen una dirección de la otra pantalla (`t_gente`, 0x970C), y ahí no se ven.
- **Un sprite de basura.** Copia 32 bytes de los dibujos de Karamaru sin descomprimirlos (0x82EE). Ese sprite no se usa.
- **96 colores** que descomprime y no copia a la pantalla (0x82B6).
- **Otros ocho pasos**, un punto más largos que los que usa (0x966A), y **un trozo repetido** de la tabla de tonos (0xBC31).
