# El programa en BASIC

El cartucho arranca un **programa en BASIC** de 22 líneas. Dibuja el mapa de Japón, colorea las provincias y decide cuándo volver a la portada. El resto es código máquina, detrás de cuatro órdenes nuevas.

<style>pre{white-space:pre-wrap;overflow-wrap:anywhere;color:var(--oro);margin:1.6rem 0 .3rem}pre code{white-space:pre-wrap}</style>

Este es el programa entero, tal como sale de la ROM (`tools/basic.py`), con lo que hace cada línea.

    10 REM "20TH-APR-84"

La fecha que dejó puesta quien hizo el cartucho: 20 de abril de 1984.

    20 COLOR 15,4,7

Letras blancas, fondo azul y borde azul claro. Aquí se vuelve cuando se acaba la partida.

    30 CALL PRGTOP

Comprueba la ROM, prepara la pantalla y borra la memoria del juego.

    40 DEFINT A,B,C,D

A, B, C y D son números enteros: JPGET e IDLE dejan en ellas dos bytes.

    50 SCREEN 2

La pantalla de gráficos, en blanco.

    60 CALL TITLE

La portada. Vuelve cuando se pulsa el botón o cuando se acaba el tiempo.

    70 COLOR 15,5,7

Ahora el fondo es azul claro: el mar.

    80 SCREEN 2

Pantalla limpia para el mapa.

    90 CALL JPGET (;A,B)

El primer punto de una línea.

    100 CALL JPGET (;C,D)

Y el siguiente.

    110 IF C<2 THEN 160

Si no es un punto, ha acabado la línea.

    120 LINE (A,B)-(C,D)

Une los dos.

    130 A=C

El segundo pasa a ser el primero.

    140 B=D

y también su altura.

    150 GOTO 100

A por otro.

    160 IF C<>1 THEN 90

Con un 0 empieza otra línea; con un 1 está el mapa entero.

    170 CALL IDLE (;A,B)

El juego. Vuelve con un punto dentro de la provincia que se acaba de visitar, o con un 0 o un 1 en A.

    180 IF A=1 THEN 20

1: se acabó la partida, o la demostración. A la portada.

    190 IF A=0 THEN 80

0: visitadas las 47. Un mapa en blanco y otra vuelta.

    200 PAINT (A,B)

Colorea la provincia visitada, hasta donde llegan las líneas.

    210 GOTO 170

Y sigue el juego donde estaba.

    220 REM "BOTTOM"

El final del programa.


## Las cuatro órdenes

| orden | dirección | |
|---|---|---|
| `CALL PRGTOP` | 0x80B1 | comprueba la ROM y lo prepara todo |
| `CALL TITLE` | 0x8129 | la portada |
| `CALL JPGET (;X,Y)` | 0x810D | el siguiente punto del mapa |
| `CALL IDLE (;A,B)` | 0x81F5 | el juego |

Cuando el BASIC encuentra un CALL, le pregunta al cartucho si es suyo (`llamada`, 0x8010). Lo que va detrás del punto y coma son las variables donde deja el resultado.

`IDLE` es el juego entero, pero no sabe pintar una provincia. Cuando Karamaru llega a una, **vuelve al BASIC** con un punto de dentro, el BASIC hace `PAINT` y llama a `IDLE` otra vez, que sigue donde estaba.

## El mapa

![el mapa](../imagenes/mapa.png)

Son 30 líneas quebradas, guardadas como parejas de X e Y (`contorno`, 0xAC8E). Una pareja `0,0` levanta el lápiz y una `1,0` acaba. En total, 482 bytes.

El LINE del BASIC está reescrito en `tools/pantallas.py`, y el mapa que sale es igual, punto por punto, que el que dibuja el cartucho. Los tests lo comprueban.
