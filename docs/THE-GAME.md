# The game

Karamaru is a crow going all the way around Japan. There are 47 prefectures to visit, and the game says which one is next. It does not say where it is: you have to know, or learn.

![a flight](imagenes/vuelo.gif)

*The end of a flight: on arrival, the prefecture is coloured in. It is played by a program (`tools/partida.py`) with the cursor keys and the space bar. Nothing touched in memory.*

The map is on the right, and the crow is the blinking dot. On the left you see it flying from above. What moves is the sky.

## How to play

1. **Choose where to start.** The dot moves over the map with the cursor keys or the joystick. The button starts, as long as there is a prefecture underneath.
2. **A plane flies past** with the destination written behind it: *next is...*
3. **Off you go.** Karamaru does not stop. The arrows turn it in eight directions, and the button speeds it up bit by bit.
4. **On arrival**, a roller paints the name of the capital on a building, and under the name of the prefecture appears what it is famous for.

![the start](imagenes/salida.gif)

*The map is drawn by a BASIC program, line by line. Here Kyoto is chosen.*

![the take-off](imagenes/despegue.gif)

*The destination, and off it goes.*

![the arrival](imagenes/llegada.gif)

*Nagasaki. All 47 arrivals are in [THE PREFECTURES](THE-PREFECTURES.html).*

At the top left there are three numbers: the round, the prefectures visited and the seconds left. There is no score.

## The time

It is ten seconds plus half of how far the destination is, counting map points across and down. If that comes to 32 or more, ten extra (`vuelo_empieza`, 0x85D6). A warning sounds every ten seconds, and for the last nine, one per second.

## What is in the air

| | | |
|---|---|---|
| ![slow eagle](imagenes/aguila_lenta.gif) | light blue eagle | kills. It moves two points every eight frames |
| ![fast eagle](imagenes/aguila_rapida.gif) | white eagle | kills. Three points in the same time |
| ![cloud](imagenes/nube.png) ![small cloud](imagenes/nubecilla.png) | white clouds | nothing: you fly through them |
| ![angry cloud](imagenes/nube_enfadada.gif) | angry cloud | slows Karamaru almost to a halt. It recovers by itself |
| ![pink cloud](imagenes/nube_rosa.png) | pink cloud | gives you a guide |
| ![guide bird](imagenes/pajaro.gif) | guide bird | comes out of the cloud and heads straight for the destination on the map |

![a pink cloud](imagenes/guia.gif)

*A pink cloud: the bird, red and white, crosses the map to the prefecture in question.*

![an angry cloud](imagenes/enfadada.gif)

*An angry cloud. To record it, the prefecture counter was set to 16 in memory: that is level 5.*

![a hit](imagenes/golpe.gif)

*The last life. The crow goes up to heaven with its halo.*

You start with three lives. You lose one when an eagle touches you or when time runs out, and you try the same destination again. You win another by completing all 47, and never have more than six.

## The levels

They change every four prefectures. There are eight.

| Level | Prefectures | White eagles | Angry clouds | Faster eagles | Hidden letters | Sky |
|---|---|---|---|---|---|---|
| 1 | 1-4 | none | none | no | none | blue |
| 2 | 5-8 | half | none | no | the third | light red |
| 3 | 9-12 | 3 in 4 | none | no | the third | black |
| 4 | 13-16 | 3 in 4 | none | no | the second and third | black |
| 5 | 17-20 | half | half | yes | the second and third | blue |
| 6 | 21-24 | 3 in 4 | half | yes | the second and third | blue |
| 7 | 25-28 | 3 in 4 | 3 in 4 | yes | all three | light red |
| 8 | 29-32 | 3 in 4 | 7 in 8 | yes | all three | black |

![1](imagenes/nivel_01.png)

![2](imagenes/nivel_02.png)

![3](imagenes/nivel_03.png)

![4](imagenes/nivel_04.png)

![5](imagenes/nivel_05.png)

![6](imagenes/nivel_06.png)

![7](imagenes/nivel_07.png)

![8](imagenes/nivel_08.png)

*All eight, in order, in the full game.*

With the black sky, **you can hardly see Karamaru**: the crow is black too, and only the beak, the legs and the wing tips are left.

The hidden letters of the destination appear as clouds. **The capital's name is not hidden**, and it is right below.

From the 33rd on **it starts again from the first level**: the hardest ones are prefectures 29 to 32, and the last three are played at level 4.

## All the way around

![the full round](imagenes/vuelta_completa.gif)

*The last of the 47. Our program really plays them all, in a single game and without losing a life.*

![the coloured map](imagenes/mapa_pintado.png)

*The map, with all 47 coloured in.*

Fireworks, "congratulations, all the way around Japan" and an extra life. Then a blank map and another round, with whatever lives are left. The game has no other ending.

## The demo

![the demo](imagenes/demostracion.gif)

After 255 frames of title screen, Karamaru leaves Tokyo and flies at random: it changes direction about once a second, with the button pressed (`mueve_solo`, 0x9378). It ends as soon as it arrives or is hit. Pressing the button starts a game.
